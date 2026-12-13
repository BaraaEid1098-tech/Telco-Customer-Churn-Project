export const byId = id => document.getElementById(id);

export function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>"']/g, character => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
  })[character]);
}

export function message(text, error = false) {
  const status = byId('status');
  status.textContent = text;
  status.classList.toggle('error', error);
  status.hidden = !text;
}

export function reportError(error) {
  if (error.status === 401 && document.body.dataset.page !== 'login') {
    document.dispatchEvent(new Event('sessionexpired'));
    return;
  }
  message(error.message, true);
}

export function onSubmit(form, action) {
  form.addEventListener('submit', event => {
    event.preventDefault();
    runAction(form, () => action(new FormData(form), event.submitter));
  });
}

export async function runAction(element, action) {
  if (element.getAttribute('aria-busy') === 'true') return;
  const buttons = element.matches('button')
    ? [element]
    : [...element.querySelectorAll('button:not(:disabled)')];
  buttons.forEach(button => { button.disabled = true; });
  element.setAttribute('aria-busy', 'true');
  message('');
  try {
    await action();
  } catch (error) {
    reportError(error);
  } finally {
    buttons.forEach(button => { button.disabled = false; });
    element.removeAttribute('aria-busy');
  }
}

export function go(url, feedback) {
  if (feedback) sessionStorage.setItem('retenscope-feedback', feedback);
  location.assign(url);
}

export function getId(name) {
  const value = new URLSearchParams(location.search).get(name);
  if (value === null) return null;
  if (!/^[1-9]\d*$/.test(value) || Number(value) > 2147483647) throw new Error('This link contains an invalid record ID.');
  return Number(value);
}

export function options(values, current) {
  return values.map(value => `<option value="${escapeHtml(value)}"${value === current ? ' selected' : ''}>${escapeHtml(value)}</option>`).join('');
}

export function empty(message) {
  return `<p class="subtext">${escapeHtml(message)}</p>`;
}

export function table(headers, rows) {
  return `<div class="table-wrapper"><table>
    <thead><tr>${headers.map(label => `<th scope="col">${escapeHtml(label)}</th>`).join('')}</tr></thead>
    <tbody>${rows.map(cells => `<tr>${cells.map(cell => `<td>${cell}</td>`).join('')}</tr>`).join('')}</tbody>
  </table></div>`;
}

export const formatNumber = value => value == null ? '—' : Number(value).toLocaleString();
export const money = value => value == null ? '—' : Number(value).toLocaleString('en-US', { style: 'currency', currency: 'USD' });
export const percent = value => value == null ? '—' : `${(Number(value) * 100).toFixed(2)}%`;

export function utcDate(value) {
  return new Date(/[zZ]$|[+-]\d{2}:\d{2}$/.test(value) ? value : `${value}Z`);
}

export function dateTime(value) {
  return value ? utcDate(value).toLocaleString() : '—';
}

export function localDateTime(value) {
  if (!value) return '';
  const date = utcDate(value);
  return new Date(date.getTime() - date.getTimezoneOffset() * 60_000).toISOString().slice(0, 16);
}

export function kpi(label, value, detail) {
  return `<article class="card kpi"><p>${escapeHtml(label)}</p><strong>${escapeHtml(value)}</strong><small>${escapeHtml(detail)}</small></article>`;
}

export function newestFirst(left, right) {
  return utcDate(right.createdAt) - utcDate(left.createdAt) || right.id - left.id;
}

export function latestPredictions(predictions) {
  const latest = new Map();
  for (const prediction of predictions) {
    const previous = latest.get(prediction.customerId);
    if (!previous || newestFirst(prediction, previous) < 0) latest.set(prediction.customerId, prediction);
  }
  return latest;
}
