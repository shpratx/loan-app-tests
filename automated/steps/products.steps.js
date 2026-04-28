/**
 * Products Catalogue step definitions — Jest integration tests.
 * Maps to products-catalogue.feature scenarios.
 */
const { ctx, request, resolvePath, isRfc7807, allKeysCamelCase } = require('../support/test-helper');
const {
  givenProductsServiceRunning, responseStatusShouldBe, responseBodyAtShouldBe,
  responseBodyAtShouldExist, responseBodyAtShouldBeNonEmptyArray,
  responseBodyShouldBeRfc7807, allJsonPropertiesShouldBeCamelCase,
  responseHeaderShouldExist, responseHeaderShouldBeUUID,
} = require('./common.steps');

beforeEach(() => { givenProductsServiceRunning(); });

describe('Product Listing', () => {
  test('List all active products with BridgeNow first', async () => {
    await request('GET', '/api/v1/products', { service: 'products' });
    responseStatusShouldBe(200);
    responseBodyAtShouldBeNonEmptyArray('data');
    expect(resolvePath(ctx.responseBody, 'data[0].name')).toBe('BridgeNow Finance');
  });

  test('BridgeNow Finance has correct product parameters', async () => {
    await request('GET', '/api/v1/products?type=BridgeNow', { service: 'products' });
    responseStatusShouldBe(200);
    const p = resolvePath(ctx.responseBody, 'data[0]');
    expect(p.name).toBe('BridgeNow Finance');
    expect(p.type).toBe('BridgeNow');
    expect(p.minTenureMonths).toBe(24);
    expect(p.maxTenureMonths).toBe(24);
    expect(p.profitRatePercent).toBe(27);
    expect(p.earlyClosureFeePercent).toBe(0);
    expect(p.adminFeePercent).toBe(0.5);
    expect(p.minAmount).toBe(4000);
    expect(p.maxAmount).toBe(30000);
  });

  test('Cash Finance has correct product parameters', async () => {
    await request('GET', '/api/v1/products?type=Cash', { service: 'products' });
    responseStatusShouldBe(200);
    const p = resolvePath(ctx.responseBody, 'data[0]');
    expect(p.name).toBe('Cash Finance');
    expect(p.type).toBe('Cash');
    expect(p.minAmount).toBe(5000);
    expect(p.maxAmount).toBe(250000);
    expect(p.minTenureMonths).toBe(3);
    expect(p.maxTenureMonths).toBe(60);
    expect(p.profitRatePercent).toBe(20);
    expect(p.earlyClosureFeePercent).toBe(1);
    expect(p.adminFeePercent).toBe(1.5);
  });

  test('Combo Finance has correct product parameters', async () => {
    await request('GET', '/api/v1/products?type=Combo', { service: 'products' });
    responseStatusShouldBe(200);
    const p = resolvePath(ctx.responseBody, 'data[0]');
    expect(p.type).toBe('Combo');
  });
});

describe('Product by ID', () => {
  test('Get product by ID', async () => {
    // First get the list to find a real ID
    await request('GET', '/api/v1/products?type=BridgeNow', { service: 'products' });
    const id = resolvePath(ctx.responseBody, 'data[0].id');
    await request('GET', `/api/v1/products/${id}`, { service: 'products' });
    responseStatusShouldBe(200);
    responseBodyAtShouldBe('data.name', 'BridgeNow Finance');
    responseBodyAtShouldExist('data.id');
  });

  test('Product not found returns 404', async () => {
    await request('GET', '/api/v1/products/00000000-0000-0000-0000-000000000000', { service: 'products' });
    responseStatusShouldBe(404);
    responseBodyShouldBeRfc7807();
    responseBodyAtShouldBe('type', 'not-found');
  });
});

describe('Product Filtering', () => {
  test.each([['BridgeNow'], ['Cash'], ['Combo']])('Filter products by type "%s"', async (type) => {
    await request('GET', `/api/v1/products?type=${type}`, { service: 'products' });
    responseStatusShouldBe(200);
    const products = resolvePath(ctx.responseBody, 'data');
    products.forEach(p => expect(p.type).toBe(type));
  });
});

describe('BridgeNow Landing Page Data', () => {
  test('BridgeNow includes key selling point', async () => {
    await request('GET', '/api/v1/products?type=BridgeNow', { service: 'products' });
    responseStatusShouldBe(200);
    responseBodyAtShouldBe('data[0].keySellingPoint', 'No Early Closure Charges');
    responseBodyAtShouldBe('data[0].description', 'Easy Salary Advance for your immediate needs');
  });
});

describe('Health Endpoints', () => {
  test('Products service /health returns Healthy', async () => {
    await request('GET', '/health', { service: 'products' });
    responseStatusShouldBe(200);
    responseBodyAtShouldBe('status', 'Healthy');
    responseBodyAtShouldBe('service', 'products-service');
  });

  test('Products service /health/ready checks DB and cache', async () => {
    await request('GET', '/health/ready', { service: 'products' });
    responseStatusShouldBe(200);
    responseBodyAtShouldBe('checks.database', 'Healthy');
    responseBodyAtShouldBe('checks.cache', 'Healthy');
  });
});

describe('API Standards - Products', () => {
  test('All JSON properties use camelCase', async () => {
    await request('GET', '/api/v1/products', { service: 'products' });
    responseStatusShouldBe(200);
    allJsonPropertiesShouldBeCamelCase();
  });

  test('X-Correlation-Id is returned', async () => {
    await request('GET', '/api/v1/products', { service: 'products' });
    responseHeaderShouldExist('X-Correlation-Id');
  });
});
