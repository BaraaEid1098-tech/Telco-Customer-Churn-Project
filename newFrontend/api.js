const connectionKey = 'retenscope-api-base';
const sessionKey = 'retenscope-session';
export const defaultApiBase = location.port === '5500'
  ? `${location.protocol}//${location.hostname}:8080`
  : location.origin;

function normalizeBase(value) {
  const url = new URL(value.trim());
  if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password || url.search || url.hash) {
    throw new Error('Enter an HTTP or HTTPS API base URL without credentials, a query, or a fragment.');
  }
  return url.href.replace(/\/+$/, '');
}

export function getApiBase() {
  const saved = localStorage.getItem(connectionKey);
  return saved ? normalizeBase(saved) : defaultApiBase;
}

export function setApiBase(value) {
  const base = normalizeBase(value);
  const changed = base !== getApiBase();
  if (changed) clearSession();
  if (base === defaultApiBase) localStorage.removeItem(connectionKey);
  else localStorage.setItem(connectionKey, base);
  return changed;
}

function getSession() {
  const session = JSON.parse(sessionStorage.getItem(sessionKey) || 'null');
  return session?.base === getApiBase() ? session : null;
}

export function hasSession() {
  return Boolean(getSession()?.accessToken);
}

export function clearSession() {
  sessionStorage.removeItem(sessionKey);
  sessionStorage.removeItem('retenscope-access-token');
  sessionStorage.removeItem('retenscope-selected-customer');
}

export class ApiError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

async function send(base, path, { method = 'GET', json, form, token } = {}) {
  const headers = new Headers({ Accept: 'application/json' });
  if (token) headers.set('Authorization', `Bearer ${token}`);
  if (json !== undefined) headers.set('Content-Type', 'application/json');
  let response;
  try {
    response = await fetch(`${base}${path}`, {
      method,
      headers,
      body: json === undefined ? form : JSON.stringify(json),
      cache: 'no-store',
      signal: AbortSignal.timeout(110_000),
    });
  } catch (error) {
    if (error.name === 'TimeoutError') throw new Error('The request timed out. Check the result before retrying.');
    throw new Error('Could not reach the API. Check the API address, network, and allowed origins.');
  }

  const payload = response.headers.get('content-type')?.includes('json')
    ? await response.json()
    : null;
  if (!response.ok) {
    const errors = Object.values(payload?.errors || {}).flat();
    const fallback = {
      401: 'Invalid credentials or an expired session.',
      403: 'You do not have access to this action.',
      404: 'The requested record or API endpoint was not found.',
      413: 'The selected file is too large.',
      502: 'The upstream service is unavailable.',
    };
    const message = errors.join(' ') || payload?.detail || payload?.message || fallback[response.status] || payload?.title;
    throw new ApiError(response.status, message || `The API returned HTTP ${response.status}.`);
  }
  if (payload === null && (method === 'GET' || path.startsWith('/login') || path === '/refresh')) {
    throw new Error('The configured address did not return an API response.');
  }
  return payload;
}

function storeTokens(base, tokens) {
  if (!tokens?.accessToken) throw new Error('The API did not return an access token.');
  sessionStorage.setItem(sessionKey, JSON.stringify({
    base,
    accessToken: tokens.accessToken,
    refreshToken: tokens.refreshToken,
  }));
}

let refreshRequest;

async function refreshSession(base, rejectedToken) {
  const session = getSession();
  if (session?.accessToken && session.accessToken !== rejectedToken) return session.accessToken;
  if (!session?.refreshToken || session.base !== base) throw new ApiError(401, 'Your session has expired.');

  refreshRequest ??= send(base, '/refresh', {
    method: 'POST',
    json: { refreshToken: session.refreshToken },
  }).then(tokens => {
    if (getSession()?.accessToken !== rejectedToken) throw new ApiError(401, 'Your session has ended.');
    storeTokens(base, tokens);
    return tokens.accessToken;
  }).catch(error => {
    if ([400, 401, 403].includes(error.status)) throw new ApiError(401, 'Your session has expired.');
    throw error;
  }).finally(() => {
    refreshRequest = undefined;
  });
  return refreshRequest;
}

export async function api(path, options = {}) {
  const base = getApiBase();
  if (options.public) return send(base, path, options);
  const token = getSession()?.accessToken;
  if (!token) throw new ApiError(401, 'Sign in to continue.');
  try {
    return await send(base, path, { ...options, token });
  } catch (error) {
    if (error.status !== 401) throw error;
    const freshToken = await refreshSession(base, token);
    return send(base, path, { ...options, token: freshToken });
  }
}

export async function authenticate(email, password, register) {
  const base = getApiBase();
  const json = { email, password };
  if (register) await send(base, '/register', { method: 'POST', json });
  const tokens = await send(base, '/login?useCookies=false', { method: 'POST', json });
  storeTokens(base, tokens);
}
