import { api } from './api.js';
import {
  byId, empty, escapeHtml as esc, getId, go, latestPredictions,
  localDateTime, message, onSubmit, options, reportError, runAction, table,
} from './ui.js';

const statuses = ['Draft', 'Active', 'Completed', 'Cancelled'];
const contactStatuses = ['Pending', 'Contacted', 'Responded', 'Failed'];
const outcomes = ['Unknown', 'Retained', 'Churned', 'NotInterested'];

function dateRange(campaign) {
  return `${esc(campaign.startDate.slice(0, 10))} – ${esc(campaign.endDate.slice(0, 10))}`;
}

function memberName(member, customers) {
  return esc(customers.get(member.customerId)?.customerCode || `Customer #${member.customerId}`);
}

async function optionalData(path, fallback, errorMessage) {
  try {
    return await api(path);
  } catch (error) {
    if (error.status === 401) throw error;
    message(`${errorMessage} ${error.message}`, true);
    return fallback;
  }
}

export async function loadCampaigns() {
  const campaigns = await api('/api/campaigns');
  byId('campaignBoard').innerHTML = statuses.map(status => {
    const cards = campaigns.filter(campaign => campaign.status === status).map(campaign => `<article class="campaign-card">
      <strong>${esc(campaign.name)}</strong><p>${esc(campaign.campaignType)}<br>${dateRange(campaign)}</p>
      ${campaign.description ? `<p>${esc(campaign.description)}</p>` : ''}
      <div class="actions"><a class="text-link" href="campaigns.html?id=${encodeURIComponent(campaign.id)}#campaignAudience">Audience</a>
      <a class="text-link" href="new-campaign.html?id=${encodeURIComponent(campaign.id)}">Edit</a></div>
    </article>`).join('');
    return `<div class="campaign-column"><h2>${status}</h2>${cards || empty('No campaigns.')}</div>`;
  }).join('');

  const id = getId('id');
  if (!id) return;
  const campaign = campaigns.find(item => item.id === id);
  if (!campaign) throw new Error('The selected campaign was not found.');
  byId('campaignAudience').hidden = false;
  byId('audienceTitle').textContent = `${campaign.name} audience`;
  byId('audienceOutcomes').href = `outcomes.html?id=${id}`;
  if (location.hash === '#campaignAudience') byId('campaignAudience').scrollIntoView();
  const audiencePath = `/api/campaigns/${id}/customers`;
  const [audience, customerList, predictions] = await Promise.all([
    api(audiencePath),
    optionalData('/api/customers', [], 'Customer records could not be loaded.'),
    optionalData('/api/predictions', [], 'Saved predictions could not be loaded.'),
  ]);
  const customers = new Map(customerList.map(customer => [customer.id, customer]));
  const latest = latestPredictions(predictions);
  const form = byId('enrollForm');
  const select = form.elements.customerId;

  function render() {
    byId('audienceList').innerHTML = audience.length ? table(['Customer', 'Offer', 'Contact', 'Outcome'],
      audience.map(member => [
        `<a class="text-link" href="customer.html?id=${encodeURIComponent(member.customerId)}">${memberName(member, customers)}</a>`,
        esc(member.offerDetails || '—'), esc(member.contactStatus), esc(member.campaignOutcome),
      ])) : empty('No customers are enrolled in this campaign.');
    const enrolled = new Set(audience.map(member => member.customerId));
    const available = customerList.filter(customer => !enrolled.has(customer.id));
    select.innerHTML = '<option value="">Choose a customer</option>' + available.map(customer =>
      `<option value="${esc(customer.id)}">${esc(customer.customerCode)}</option>`).join('');
    form.hidden = available.length === 0;
  }

  onSubmit(form, async data => {
    const customerId = Number(data.get('customerId'));
    const member = await api(audiencePath, {
      method: 'POST',
      json: {
        customerId,
        predictionId: latest.get(customerId)?.id ?? null,
        offerDetails: data.get('offerDetails').trim() || null,
      },
    });
    audience.push(member);
    form.reset();
    render();
    message('Customer enrolled.');
  });
  render();
}

export async function loadCampaignForm() {
  const id = getId('id');
  const campaign = id ? await api(`/api/campaigns/${id}`) : null;
  const form = byId('campaignForm');
  if (campaign) {
    document.querySelector('h1').textContent = 'Edit campaign';
    document.title = 'Edit campaign | RetenScope';
    byId('campaignStatus').hidden = false;
    for (const field of ['name', 'campaignType', 'description', 'budget', 'status']) {
      form.elements[field].value = campaign[field] ?? '';
    }
    form.elements.startDate.value = campaign.startDate.slice(0, 10);
    form.elements.endDate.value = campaign.endDate.slice(0, 10);
    const remove = byId('deleteCampaign');
    remove.hidden = false;
    remove.addEventListener('click', () => {
      if (!confirm(`Delete campaign ${campaign.name} and its recorded outcomes?`)) return;
      runAction(form, async () => {
        await api(`/api/campaigns/${id}`, { method: 'DELETE' });
        go('campaigns.html', 'Campaign deleted.');
      });
    });
  }
  form.hidden = false;

  onSubmit(form, async data => {
    const startDate = data.get('startDate');
    const endDate = data.get('endDate');
    if (endDate < startDate) throw new Error('End date must be on or after the start date.');
    const json = {
      name: data.get('name').trim(),
      campaignType: data.get('campaignType').trim(),
      startDate: campaign?.startDate.startsWith(startDate) ? campaign.startDate : `${startDate}T00:00:00Z`,
      endDate: campaign?.endDate.startsWith(endDate) ? campaign.endDate : `${endDate}T23:59:59Z`,
      budget: data.get('budget') === '' ? null : Number(data.get('budget')),
      description: data.get('description').trim() || null,
    };
    if (campaign) json.status = data.get('status');

    await api(id ? `/api/campaigns/${id}` : '/api/campaigns', {
      method: id ? 'PUT' : 'POST',
      json,
    });
    go('campaigns.html', id ? 'Campaign updated.' : 'Campaign created.');
  });
}

export async function loadOutcomes() {
  const container = byId('outcomeList');
  const select = byId('outcomeCampaign');
  const [campaigns, customerList] = await Promise.all([
    api('/api/campaigns'),
    optionalData('/api/customers', [], 'Customer names could not be loaded.'),
  ]);
  if (!campaigns.length) {
    select.innerHTML = '<option>No campaigns</option>';
    container.innerHTML = empty('Create a campaign and enroll customers to track outcomes.');
    return;
  }
  const customers = new Map(customerList.map(customer => [customer.id, customer]));
  const selected = getId('id') ?? campaigns[0].id;
  select.innerHTML = campaigns.map(campaign => `<option value="${esc(campaign.id)}"${campaign.id === selected ? ' selected' : ''}>${esc(campaign.name)}</option>`).join('');
  select.disabled = false;
  let requestVersion = 0;

  async function showAudience(campaignId) {
    const version = ++requestVersion;
    const path = `/api/campaigns/${campaignId}/customers`;
    container.textContent = 'Loading outcomes…';
    let members;
    try {
      members = await api(path);
    } catch (error) {
      if (version !== requestVersion) return;
      container.innerHTML = empty('Outcomes could not be loaded.');
      reportError(error);
      return;
    }
    if (version !== requestVersion) return;
    container.innerHTML = members.map(member => `<form class="outcome-form section-space" data-member="${esc(member.id)}">
      <h2>${memberName(member, customers)}</h2>
      <p class="subtext">Offer · ${esc(member.offerDetails || '—')}</p>
      <div class="form-grid">
        <label>Contact status<select name="contactStatus">${options(contactStatuses, member.contactStatus)}</select></label>
        <label>Outcome<select name="campaignOutcome">${options(outcomes, member.campaignOutcome)}</select></label>
        <label>Contact date<input type="datetime-local" name="contactDate" value="${localDateTime(member.contactDate)}"></label>
        <label class="full-width">Notes<textarea name="notes" maxlength="500">${esc(member.notes)}</textarea></label>
      </div>
      <button type="submit" class="button primary">Save outcome</button>
    </form>`).join('') || empty('No customers are enrolled in this campaign.');
    for (const form of container.querySelectorAll('form')) {
      const member = members.find(item => item.id === Number(form.dataset.member));
      onSubmit(form, async data => {
        const contactDate = data.get('contactDate');
        const saved = await api(`${path}/${member.id}`, {
          method: 'PUT',
          json: {
            contactStatus: data.get('contactStatus'),
            campaignOutcome: data.get('campaignOutcome'),
            contactDate: contactDate === localDateTime(member.contactDate)
              ? member.contactDate : contactDate ? new Date(contactDate).toISOString() : null,
            notes: data.get('notes').trim() || null,
          },
        });
        Object.assign(member, saved);
        if (version === requestVersion) message(`Outcome saved for ${customers.get(member.customerId)?.customerCode || `customer #${member.customerId}`}.`);
      });
    }
  }

  select.addEventListener('change', () => {
    const url = new URL(location.href);
    url.searchParams.set('id', select.value);
    history.replaceState(null, '', url);
    message('');
    showAudience(Number(select.value));
  });
  if (!campaigns.some(campaign => campaign.id === selected)) {
    select.selectedIndex = -1;
    container.innerHTML = empty('The selected campaign was not found. Choose another campaign.');
    return;
  }
  await showAudience(selected);
}
