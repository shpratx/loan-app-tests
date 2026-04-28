const { v4: uuidv4 } = require('uuid');

const AUTH_BASE = process.env.AUTH_SERVICE_URL || 'http://localhost:5001';
const PRODUCTS_BASE = process.env.PRODUCTS_SERVICE_URL || 'http://localhost:5002';

/** Shared state across steps within a single scenario */
class TestContext {
  constructor() { this.reset(); }
  reset() {
    this.headers = {};
    this.response = null;
    this.responseBody = null;
    this.tokens = {};
    this.productId = null;
  }
}

const ctx = new TestContext();

/** Make an HTTP request and store result in shared context */
async function request(method, path, { body, service = 'auth' } = {}) {
  const base = service === 'products' ? PRODUCTS_BASE : AUTH_BASE;
  const url = `${base}${path}`;
  const opts = {
    method,
    headers: { 'Content-Type': 'application/json', ...ctx.headers },
  };
  if (body) opts.body = typeof body === 'string' ? body : JSON.stringify(body);

  ctx.response = await fetch(url, opts);
  const text = await ctx.response.text();
  try { ctx.responseBody = JSON.parse(text); } catch { ctx.responseBody = text; }
  return { status: ctx.response.status, body: ctx.responseBody, headers: ctx.response.headers };
}

/** Resolve a dot-path like "data.accessToken" or "data[0].name" on an object */
function resolvePath(obj, path) {
  return path.replace(/\[(\d+)]/g, '.$1').split('.').reduce((o, k) => o?.[k], obj);
}

/** Check if every key in an object (recursively) is camelCase */
function allKeysCamelCase(obj) {
  if (Array.isArray(obj)) return obj.every(allKeysCamelCase);
  if (obj && typeof obj === 'object') {
    return Object.keys(obj).every(k => /^[a-z][a-zA-Z0-9]*$/.test(k) && allKeysCamelCase(obj[k]));
  }
  return true;
}

/** Validate RFC 7807 Problem Details shape */
function isRfc7807(body) {
  return body && typeof body.type === 'string' && typeof body.title === 'string' && typeof body.status === 'number';
}

module.exports = { ctx, request, resolvePath, allKeysCamelCase, isRfc7807, uuidv4, AUTH_BASE, PRODUCTS_BASE };
