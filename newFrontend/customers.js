import { api } from './api.js';
import {
  byId, dateTime, empty, escapeHtml as esc, getId, go, latestPredictions,
  money, newestFirst, onSubmit, options, percent, runAction, message, table,
} from './ui.js';

const customerSelection = 'retenscope-selected-customer';
const pageSize = 25;

function riskBadge(prediction, showScore = true) {
  if (!prediction) return '<span class="badge">Unscored</span>';
  const colors = { High: 'high', Medium: 'medium', Low: 'low' };
  return `<span class="badge ${colors[prediction.riskLevel] || ''}">${showScore ? percent(prediction.churnProbability) + ' · ' : ''}${esc(prediction.riskLevel)}</span>`;
}

function getCustomerId() {
  const id = getId('id') ?? Number(sessionStorage.getItem(customerSelection));
  if (id > 0) {
    sessionStorage.setItem(customerSelection, id);
    return id;
  }
  return null;
}

export async function loadCustomers() {
  const [customers, predictions] = await Promise.all([
    api('/api/customers'),
    api('/api/predictions').catch(error => {
      if (error.status === 401) throw error;
      message(`Saved predictions could not be loaded. ${error.message}`, true);
      return null;
    }),
  ]);
  const latest = latestPredictions(predictions || []);
  const search = byId('searchCustomers');
  const risk = byId('riskFilter');
  const previous = byId('previousCustomers');
  const next = byId('nextCustomers');
  const tbody = byId('customerTable').tBodies[0];
  let page = 0;
  risk.disabled = predictions === null;

  function render() {
    const query = search.value.trim().toLowerCase();
    const matches = customers.filter(customer => {
      const level = latest.get(customer.id)?.riskLevel ?? 'Unscored';
      const searchable = `${customer.customerCode} ${customer.contract} ${customer.gender}`.toLowerCase();
      return (!risk.value || risk.value === level) && searchable.includes(query);
    });
    const start = page * pageSize;
    tbody.innerHTML = matches.slice(start, start + pageSize).map(customer => `<tr>
      <td>${esc(customer.customerCode)}</td><td>${esc(customer.contract)}</td><td>${esc(customer.tenure)} months</td>
      <td>${money(customer.monthlyCharges)}</td><td>${predictions ? riskBadge(latest.get(customer.id)) : 'Unavailable'}</td>
      <td><a class="text-link" href="customer.html?id=${encodeURIComponent(customer.id)}" aria-label="Details for ${esc(customer.customerCode)}">Details</a></td>
    </tr>`).join('') || '<tr><td colspan="6">No customers match your filters.</td></tr>';
    byId('customerCount').textContent = matches.length
      ? `Showing ${start + 1}–${Math.min(start + pageSize, matches.length)} of ${matches.length} customers`
      : '0 customers';
    previous.disabled = page === 0;
    next.disabled = start + pageSize >= matches.length;
  }

  function resetPage() {
    page = 0;
    render();
  }

  search.addEventListener('input', resetPage);
  risk.addEventListener('change', resetPage);
  previous.addEventListener('click', () => { page -= 1; render(); });
  next.addEventListener('click', () => { page += 1; render(); });
  render();
}

export async function loadCustomer() {
  const target = byId('customerContent');
  const id = getCustomerId();
  if (!id) {
    target.innerHTML = `<section class="card">Choose a customer to open their profile. <a class="text-link" href="customers.html">Browse customers</a></section>`;
    return;
  }

  const customer = await api(`/api/customers/${id}`);
  const defaultDetails = [
    ['Customer code', customer.customerCode], ['Contract', customer.contract],
    ['Tenure', `${customer.tenure} months`], ['Internet service', customer.internetService],
    ['Payment method', customer.paymentMethod], ['Monthly charges', money(customer.monthlyCharges)],
    ['Total charges', money(customer.totalCharges)], ['Observed churn', customer.actualChurn == null ? 'Unknown' : customer.actualChurn ? 'Yes' : 'No'],
  ];
  target.innerHTML = `<section class="two-columns">
    <article class="card"><h2>${esc(customer.customerCode)}</h2>
      <dl class="details">${defaultDetails.map(([label, value]) => `<div><dt>${label}</dt><dd>${esc(value)}</dd></div>`).join('')}</dl>
      <div class="actions"><a href="edit-customer.html?id=${id}" class="button">Edit customer</a>
        <button id="deleteCustomer" class="button danger" type="button">Delete customer</button></div>
    </article>
    <article class="card risk-panel"><h2>Churn risk</h2><div id="latestPrediction">Loading saved predictions…</div>
      <button id="runPrediction" class="button primary" type="button" disabled>Run live prediction</button>
    </article>
  </section><section class="card section-space"><h2>Prediction history</h2><div id="predictionHistory"></div></section>`;

  let predictions = [];
  function renderPredictions() {
    const latest = predictions[0];
    byId('latestPrediction').innerHTML = latest
      ? `<p class="risk-number">${percent(latest.churnProbability)}</p>${riskBadge(latest, false)}
        <p class="subtext">Model ${esc(latest.modelVersion)} · ${esc(dateTime(latest.createdAt))}</p>
        <a href="explain.html?id=${id}&amp;prediction=${encodeURIComponent(latest.id)}" class="text-link">Explain prediction</a>`
      : empty('Run a live prediction to generate a score and explanation.');
    byId('predictionHistory').innerHTML = predictions.length
      ? table(['Scored at', 'Model version', 'Risk', 'Explanation'], predictions.map(prediction => [
        esc(dateTime(prediction.createdAt)), esc(prediction.modelVersion), riskBadge(prediction),
        `<a class="text-link" href="explain.html?id=${id}&amp;prediction=${encodeURIComponent(prediction.id)}">View SHAP</a>`,
      ]))
      : empty('No saved predictions.');
  }

  const predictButton = byId('runPrediction');
  predictButton.addEventListener('click', () => runAction(predictButton, async () => {
    const prediction = await api(`/api/predictions/${id}`, { method: 'POST' });
    predictions = [prediction, ...predictions.filter(item => item.id !== prediction.id)];
    renderPredictions();
    message('Prediction saved.');
  }));

  const deleteButton = byId('deleteCustomer');
  deleteButton.addEventListener('click', () => {
    if (!confirm(`Delete customer ${customer.customerCode} and their associated records?`)) return;
    runAction(deleteButton, async () => {
      await api(`/api/customers/${id}`, { method: 'DELETE' });
      sessionStorage.removeItem(customerSelection);
      go('customers.html', 'Customer deleted.');
    });
  });

  try {
    predictions = (await api('/api/predictions')).filter(item => item.customerId === id).sort(newestFirst);
    renderPredictions();
  } catch (error) {
    byId('latestPrediction').textContent = 'Could not load saved predictions.';
    throw error;
  } finally {
    predictButton.disabled = false;
  }
}

export async function loadExplanation() {
  const target = byId('explanation');
  const id = getCustomerId();
  const predictionId = getId('prediction');
  if (!id) {
    target.innerHTML = '<section class="card">Choose a customer to open their explanation. <a class="text-link" href="customers.html">Browse customers</a></section>';
    return;
  }

  const [customer, prediction] = await Promise.all([
    api(`/api/customers/${id}`),
    predictionId
      ? api(`/api/predictions/${predictionId}`)
      : api('/api/predictions').then(items => latestPredictions(items).get(id)),
  ]);
  const profile = `<a class="button" href="customer.html?id=${id}">Customer profile</a>`;
  if (!prediction) {
    target.innerHTML = `<section class="card"><h2>${esc(customer.customerCode)}</h2><p>Run a live prediction to generate a SHAP explanation.</p>${profile}</section>`;
    return;
  }
  if (prediction.customerId !== id) throw new Error('This prediction belongs to a different customer.');

  const factors = prediction.topFactors || [];
  const amounts = factors.map(factor => Number(String(factor.impact).match(/[-+]?(?:\d*\.)?\d+(?:e[-+]?\d+)?/i)?.[0]) || 0);
  const max = Math.max(...amounts.map(Math.abs), 0.000001);
  const list = factors.map((factor, index) => {
    const amount = amounts[index];
    const color = amount < 0 ? 'green' : 'red';
    return `<div class="bar-label"><span>${esc(factor.feature)}</span><strong>${esc(factor.impact)}</strong></div>
      <div class="bar" aria-hidden="true"><span class="bar-fill ${color}" style="width:${Math.abs(amount) / max * 100}%"></span></div>`;
  }).join('');
  target.innerHTML = `<section class="two-columns">
    <article class="card dark-card"><p class="label">${esc(customer.customerCode)} · Prediction #${esc(prediction.id)}</p>
      <strong class="large-score">${percent(prediction.churnProbability)}</strong>
      ${riskBadge(prediction, false)}<p>Model ${esc(prediction.modelVersion)} · ${esc(dateTime(prediction.createdAt))}</p>${profile}</article>
    <article class="card"><h2>SHAP feature contributions</h2>
      ${list || empty('No feature contributions were saved for this prediction.')}</article>
  </section>`;
}

const yesNo = ['No', 'Yes'];
const internetAddOn = ['No', 'Yes', 'No internet service'];
const customerFields = [
  ['customerCode', 'Customer code', 'text', ' maxlength="20" required'],
  ['gender', 'Gender', ['Female', 'Male']],
  ['tenure', 'Tenure in months', 'number', ' min="0" max="1200" step="1" required'],
  ['contract', 'Contract', ['Month-to-month', 'One year', 'Two year']],
  ['seniorCitizen', 'Senior citizen', yesNo],
  ['partner', 'Partner', yesNo],
  ['dependents', 'Dependents', yesNo],
  ['phoneService', 'Phone service', yesNo],
  ['multipleLines', 'Multiple lines', ['No', 'Yes', 'No phone service']],
  ['internetService', 'Internet service', ['DSL', 'Fiber optic', 'No']],
  ['onlineSecurity', 'Online security', internetAddOn],
  ['onlineBackup', 'Online backup', internetAddOn],
  ['deviceProtection', 'Device protection', internetAddOn],
  ['techSupport', 'Tech support', internetAddOn],
  ['streamingTV', 'Streaming TV', internetAddOn],
  ['streamingMovies', 'Streaming movies', internetAddOn],
  ['paperlessBilling', 'Paperless billing', yesNo],
  ['paymentMethod', 'Payment method', ['Electronic check', 'Mailed check', 'Bank transfer (automatic)', 'Credit card (automatic)']],
  ['monthlyCharges', 'Monthly charges', 'number', ' min="0" max="99999999.99" step="0.01" required'],
  ['totalCharges', 'Total charges', 'number', ' min="0" max="99999999.99" step="0.01"'],
  ['actualChurn', 'Observed churn', ['Unknown', ...yesNo]],
];

export async function loadCustomerForm() {
  const id = getId('id');
  const customer = id ? await api(`/api/customers/${id}`) : {};
  if (id) {
    document.querySelector('h1').textContent = 'Edit customer';
    document.title = 'Edit customer | RetenScope';
    byId('cancelCustomer').href = `customer.html?id=${id}`;
  }
  const form = byId('customerForm');
  byId('customerFields').innerHTML = customerFields.map(([key, label, values, attributes = '']) => {
    const raw = customer[key];
    const value = typeof raw === 'boolean' ? (raw ? 'Yes' : 'No') : raw;
    if (Array.isArray(values)) {
      const choices = value != null && !values.includes(value) ? [...values, value] : values;
      return `<label>${label}<select name="${key}">${options(choices, value)}</select></label>`;
    }
    return `<label>${label}<input type="${values}" name="${key}" value="${esc(value)}"${attributes}${id && key === 'customerCode' ? ' readonly' : ''}></label>`;
  }).join('');

  const updateServiceFields = (fields, requiresService, absent) => {
    for (const key of fields) {
      const field = form.elements[key];
      if (!requiresService) field.value = absent;
      else if (field.value === absent) field.value = 'No';
    }
  };
  form.elements.phoneService.addEventListener('change', event => {
    updateServiceFields(['multipleLines'], event.target.value === 'Yes', 'No phone service');
  });
  const internetFields = ['onlineSecurity', 'onlineBackup', 'deviceProtection', 'techSupport', 'streamingTV', 'streamingMovies'];
  form.elements.internetService.addEventListener('change', event => {
    updateServiceFields(internetFields, event.target.value !== 'No', 'No internet service');
  });
  if (!id) form.elements.multipleLines.value = 'No phone service';
  form.hidden = false;

  onSubmit(form, async data => {
    const customerData = Object.fromEntries(data);
    for (const key of ['tenure', 'monthlyCharges']) customerData[key] = Number(customerData[key]);
    customerData.totalCharges = customerData.totalCharges === '' ? null : Number(customerData.totalCharges);
    for (const key of ['seniorCitizen', 'partner', 'dependents', 'phoneService', 'paperlessBilling']) {
      customerData[key] = customerData[key] === 'Yes';
    }
    customerData.actualChurn = customerData.actualChurn === 'Unknown' ? null : customerData.actualChurn === 'Yes';
    customerData.customerCode = customerData.customerCode.trim();
    if (id) delete customerData.customerCode;

    const result = await api(id ? `/api/customers/${id}` : '/api/customers', {
      method: id ? 'PUT' : 'POST',
      json: customerData,
    });
    go(`customer.html?id=${encodeURIComponent(result.id)}`, id ? 'Customer updated.' : 'Customer created.');
  });
}
