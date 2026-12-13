import { api, authenticate, clearSession, defaultApiBase, getApiBase, hasSession, setApiBase } from './api.js';
import { loadCampaignForm, loadCampaigns, loadOutcomes } from './campaigns.js';
import { loadCustomer, loadCustomerForm, loadCustomers, loadExplanation } from './customers.js';
import {
  byId, empty, escapeHtml as esc, formatNumber, kpi, message, money,
  onSubmit, percent, reportError, runAction, table,
} from './ui.js';

const routes = {
  'index': loadDashboard,
  'customers': loadCustomers,
  'customer': loadCustomer,
  'edit-customer': loadCustomerForm,
  'explain': loadExplanation,
  'import': loadImport,
  'campaigns': loadCampaigns,
  'new-campaign': loadCampaignForm,
  'outcomes': loadOutcomes,
  'reports': loadReports,
  'settings': loadSettings,
};

const legacyRoutes = {
  '#/app/overview': 'index',
  '#/app/customers': 'customers',
  '#/app/customers/selected': 'customer',
  '#/app/customers/selected/explain': 'explain',
  '#/app/import': 'import',
  '#/app/campaigns': 'campaigns',
  '#/app/campaigns/new': 'new-campaign',
  '#/app/outcomes': 'outcomes',
  '#/app/reports': 'reports',
  '#/app/settings/models': 'settings',
  '#/login': 'login',
};

function signInUrl() {
  return `login.html?next=${encodeURIComponent(`${document.body.dataset.page}.html${location.search}${location.hash}`)}`;
}

function afterLogin() {
  const next = new URLSearchParams(location.search).get('next') || '';
  const match = next.match(/^([a-z-]+)\.html(?:[?#]|$)/);
  return match && Object.hasOwn(routes, match[1]) ? next : 'index.html';
}

function endSession(reason, returnToPage) {
  clearSession();
  if (reason) sessionStorage.setItem('retenscope-feedback', reason);
  location.replace(returnToPage ? signInUrl() : 'login.html');
}

function loadLogin() {
  const form = byId('authForm');
  form.elements.apiBase.value = getApiBase();
  onSubmit(form, async (data, submitter) => {
    setApiBase(data.get('apiBase'));
    const register = submitter?.value === 'register';
    await authenticate(data.get('email').trim(), data.get('password'), register);
    location.replace(afterLogin());
  });
}

function statusBadge(healthy) {
  return healthy ? '<span class="badge low">Healthy</span>' : '<span class="badge high">Unavailable</span>';
}

async function loadHealth() {
  const [backend, model] = await Promise.allSettled([
    api('/health', { public: true }),
    api('/api/ml/health', { public: true }),
  ]);
  const ml = model.status === 'fulfilled' ? model.value : null;
  const checks = `<div><dt>ASP.NET Core API</dt><dd>${statusBadge(backend.value?.status === 'healthy')}</dd></div>
    <div><dt>FastAPI ML</dt><dd>${statusBadge(ml?.status === 'healthy')}</dd></div>`;
  const metadata = ml?.activeModel ? `<div><dt>Active model</dt><dd>${esc(ml.activeModel)}</dd></div>
    <div><dt>Model version</dt><dd>${esc(ml.modelVersion)}</dd></div>
    <div><dt>Decision threshold</dt><dd>${percent(ml.threshold)}</dd></div>` : '';
  byId('health').innerHTML = `<dl class="details">${checks}${metadata}</dl>`;
}

async function loadDashboard() {
  await Promise.all([
    loadHealth(),
    (async () => {
      const summary = byId('summary');
      try {
        const data = await api('/api/dashboard/summary');
        summary.innerHTML = [
          kpi('Customers', formatNumber(data.totalCustomers), 'Customer records'),
          kpi('Observed churn', percent(data.churnRatePercent / 100), `${formatNumber(data.knownChurnedCustomers)} confirmed churned`),
          kpi('Predictions', formatNumber(data.totalPredictions), `${formatNumber(data.highRiskCustomers)} high-risk predictions`),
          kpi('Active campaigns', formatNumber(data.activeCampaigns), 'Retention campaigns'),
        ].join('');
        const highRiskShare = data.totalPredictions
          ? Math.min(100, Math.max(0, data.highRiskCustomers / data.totalPredictions * 100))
          : null;
        byId('activity').innerHTML = `<dl class="details">
          <div><dt>Average monthly charges</dt><dd>${money(data.averageMonthlyCharges)}</dd></div>
        </dl>${highRiskShare === null ? empty('No saved predictions.') : `
          <div class="bar-label"><span>High-risk share of saved predictions</span><strong>${percent(highRiskShare / 100)}</strong></div>
          <div class="bar" aria-hidden="true"><span class="bar-fill red" style="width:${highRiskShare}%"></span></div>`}`;
      } catch (error) {
        summary.innerHTML = empty('Portfolio statistics could not be loaded.');
        reportError(error);
      } finally {
        summary.removeAttribute('aria-busy');
      }
    })(),
  ]);
}

function loadImport() {
  const form = byId('importForm');
  onSubmit(form, async data => {
    const file = data.get('file');
    if (!file?.size) throw new Error('Choose a non-empty CSV file.');
    if (!file.name.toLowerCase().endsWith('.csv')) throw new Error('Choose a .csv file.');
    const { imported, skipped, errors } = await api('/api/imports/customers/csv', { method: 'POST', form: data });
    byId('importResult').innerHTML = `<h2>Import results</h2><dl class="details">
      <div><dt>Imported</dt><dd>${formatNumber(imported)}</dd></div><div><dt>Skipped</dt><dd>${formatNumber(skipped)}</dd></div>
    </dl>${errors?.length ? `<ul class="clean-list">${errors.map(error => `<li>${esc(error)}</li>`).join('')}</ul>` : ''}
    <a href="customers.html" class="button">View customers</a>`;
    form.reset();
    message('Import complete.');
  });
}

async function loadReports() {
  const data = await api('/api/ml/models');
  const registry = data.registry;
  const policy = registry?.threshold_selection;
  const active = policy?.best_model_by_training_oof_cost;
  const model = registry?.models?.[active];
  byId('registry').innerHTML = registry ? `<dl class="details">
    <div><dt>Active model</dt><dd>${esc(active || '—')}</dd></div>
    <div><dt>Model version</dt><dd>${esc(registry.model_version || '—')}</dd></div>
    <div><dt>Selected threshold</dt><dd>${percent(model?.chosen_threshold)}</dd></div>
    <div><dt>False-negative / false-positive cost</dt><dd>${formatNumber(policy?.false_negative_cost)} / ${formatNumber(policy?.false_positive_cost)}</dd></div>
  </dl>` : empty('Model registry unavailable.');

  const select = byId('thresholdPolicy');
  const comparison = data.evaluation_comparison || [];
  const metrics = ['recall', 'precision', 'f1_score', 'roc_auc', 'pr_auc', 'accuracy', 'chosen_threshold'];
  function renderEvaluation() {
    const rows = comparison.filter(row => row.threshold_policy === select.value).map(row => [
      esc(row.model), ...metrics.map(key => row[key] == null ? '—' : Number(row[key]).toFixed(4)),
      ...['tp', 'fp', 'tn', 'fn'].map(key => formatNumber(row[key])),
    ]);
    byId('evaluation').innerHTML = rows.length
      ? table(['Model', 'Recall', 'Precision', 'F1', 'ROC-AUC', 'PR-AUC', 'Accuracy', 'Threshold', 'TP', 'FP', 'TN', 'FN'], rows)
      : empty('No evaluation data for this policy.');
  }
  select.disabled = false;
  select.addEventListener('change', renderEvaluation);
  renderEvaluation();
}

async function loadSettings() {
  const form = byId('settingsForm');
  form.elements.apiBase.value = getApiBase();
  function save(value) {
    if (setApiBase(value)) endSession('API connection updated. Sign in to the new address.', false);
    else message('API address saved.');
  }
  onSubmit(form, data => save(data.get('apiBase')));
  const reset = byId('resetApi');
  reset.addEventListener('click', () => runAction(reset, () => {
    form.elements.apiBase.value = defaultApiBase;
    save(defaultApiBase);
  }));
  const refresh = byId('refreshHealth');
  refresh.addEventListener('click', () => runAction(refresh, loadHealth));
  await loadHealth();
}

async function initialize() {
  const page = document.body.dataset.page;
  if (page === 'index' && Object.hasOwn(legacyRoutes, location.hash)) {
    location.replace(`${legacyRoutes[location.hash]}.html`);
    return;
  }
  if (page === 'login' && hasSession()) {
    location.replace(afterLogin());
    return;
  }
  if (page !== 'login' && !hasSession()) {
    location.replace(signInUrl());
    return;
  }

  const body = byId('pageBody');
  body.hidden = false;
  const feedback = sessionStorage.getItem('retenscope-feedback');
  sessionStorage.removeItem('retenscope-feedback');
  if (feedback) message(feedback);

  if (page === 'login') {
    loadLogin();
    return;
  }

  document.addEventListener('sessionexpired', () => endSession('Your session expired. Sign in to continue.', true), { once: true });
  byId('account').hidden = false;
  byId('signOut').addEventListener('click', () => endSession('Signed out.', false));
  window.addEventListener('pageshow', event => {
    if (event.persisted && !hasSession()) location.replace(signInUrl());
  });

  const results = await Promise.allSettled([
    api('/api/auth/me').then(user => { byId('accountEmail').textContent = user.email || ''; }),
    routes[page](),
  ]);
  for (const result of results) {
    if (result.status === 'rejected') {
      body.querySelectorAll('#customerContent, #explanation, #registry, #evaluation, #outcomeList, #audienceList')
        .forEach(element => {
          if (element.textContent.trim().startsWith('Loading')) element.textContent = 'Could not load this section.';
        });
      if (page === 'customers' && byId('customerTable').tBodies[0].textContent.includes('Loading customers')) {
        byId('customerTable').tBodies[0].innerHTML = '<tr><td colspan="6">Customers could not be loaded.</td></tr>';
      }
      if (page === 'campaigns' && byId('campaignBoard').textContent.includes('Loading campaigns')) {
        byId('campaignBoard').innerHTML = empty('Campaigns could not be loaded.');
      }
      reportError(result.reason);
    }
  }
}

initialize().catch(reportError);
