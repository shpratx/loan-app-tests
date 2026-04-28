/**
 * Common / shared step definitions for BridgeNow BDD tests.
 * Covers: API readiness, correlation IDs, RFC 7807 validation, camelCase checks.
 */
const { ctx, request, resolvePath, allKeysCamelCase, isRfc7807, uuidv4 } = require('../support/test-helper');

// ── Background / Setup ──

function givenAuthServiceRunning() {
  // Assumes service is up; health check can be added as pre-flight
  ctx.reset();
  ctx.headers['Idempotency-Key'] = uuidv4();
}

function givenProductsServiceRunning() {
  ctx.reset();
}

function setHeaderToUUID(name) {
  ctx.headers[name] = uuidv4();
}

function setHeader(name, value) {
  ctx.headers[name] = value;
}

function removeHeader(name) {
  delete ctx.headers[name];
}

// ── Request steps ──

async function getPath(path, service = 'auth') {
  await request('GET', path, { service });
}

async function postWithBody(path, body) {
  await request('POST', path, { body });
}

// ── Response assertions ──

function responseStatusShouldBe(expected) {
  expect(ctx.response.status).toBe(Number(expected));
}

function responseBodyAtShouldBe(jsonPath, expected) {
  const actual = resolvePath(ctx.responseBody, jsonPath);
  // coerce for numeric / boolean comparisons
  if (expected === 'true' || expected === 'false') {
    expect(actual).toBe(expected === 'true');
  } else if (!isNaN(Number(expected)) && expected !== '') {
    expect(actual).toBe(Number(expected));
  } else {
    expect(actual).toBe(expected);
  }
}

function responseBodyAtShouldExist(jsonPath) {
  expect(resolvePath(ctx.responseBody, jsonPath)).toBeDefined();
}

function responseBodyAtShouldContain(jsonPath, substring) {
  expect(resolvePath(ctx.responseBody, jsonPath)).toEqual(expect.stringContaining(substring));
}

function responseBodyAtShouldMatch(jsonPath, pattern) {
  const actual = resolvePath(ctx.responseBody, jsonPath);
  expect(actual).toBeDefined();
  expect(actual).toMatch(new RegExp(pattern.replace(/X/g, '\\d')));
}

function responseBodyShouldBeRfc7807() {
  expect(isRfc7807(ctx.responseBody)).toBe(true);
}

function responseHeaderShouldExist(name) {
  expect(ctx.response.headers.get(name)).not.toBeNull();
}

function responseHeaderShouldBe(name, value) {
  expect(ctx.response.headers.get(name)).toBe(value);
}

function responseHeaderShouldBeUUID(name) {
  const val = ctx.response.headers.get(name);
  expect(val).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i);
}

function responseBodyAtShouldBeNonEmptyArray(jsonPath) {
  const arr = resolvePath(ctx.responseBody, jsonPath);
  expect(Array.isArray(arr)).toBe(true);
  expect(arr.length).toBeGreaterThan(0);
}

function allJsonPropertiesShouldBeCamelCase() {
  expect(allKeysCamelCase(ctx.responseBody)).toBe(true);
}

function responseBodyShouldNotContain(text) {
  const raw = JSON.stringify(ctx.responseBody);
  expect(raw).not.toContain(text);
}

module.exports = {
  givenAuthServiceRunning,
  givenProductsServiceRunning,
  setHeaderToUUID,
  setHeader,
  removeHeader,
  getPath,
  postWithBody,
  responseStatusShouldBe,
  responseBodyAtShouldBe,
  responseBodyAtShouldExist,
  responseBodyAtShouldContain,
  responseBodyAtShouldMatch,
  responseBodyShouldBeRfc7807,
  responseHeaderShouldExist,
  responseHeaderShouldBe,
  responseHeaderShouldBeUUID,
  responseBodyAtShouldBeNonEmptyArray,
  allJsonPropertiesShouldBeCamelCase,
  responseBodyShouldNotContain,
};
