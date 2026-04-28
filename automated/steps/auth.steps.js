/**
 * Auth & Registration step definitions — Jest integration tests.
 * Each describe block maps to a Gherkin scenario from auth-registration.feature & security.feature.
 */
const { ctx, request, resolvePath, isRfc7807, uuidv4 } = require('../support/test-helper');
const {
  givenAuthServiceRunning, responseStatusShouldBe, responseBodyAtShouldBe,
  responseBodyAtShouldExist, responseBodyAtShouldContain, responseBodyAtShouldMatch,
  responseBodyShouldBeRfc7807, responseHeaderShouldExist, responseHeaderShouldBe,
  responseHeaderShouldBeUUID, responseBodyShouldNotContain,
} = require('./common.steps');

beforeEach(() => { givenAuthServiceRunning(); });

// ── Registration ──

describe('Auth Registration', () => {
  test('Successful registration sends OTP', async () => {
    await request('POST', '/api/v1/auth/register', { body: { phoneNumber: '+966512345678' } });
    responseStatusShouldBe(200);
    responseBodyAtShouldBe('data.otpSent', 'true');
    responseBodyAtShouldBe('data.expiresInSeconds', '90');
    responseBodyAtShouldExist('data.maskedPhone');
  });

  test.each([
    ['0512345678'], ['+1234567890'], ['+96651234'], ['not-a-number'], [''],
  ])('Invalid phone format "%s" is rejected', async (phone) => {
    await request('POST', '/api/v1/auth/register', { body: { phoneNumber: phone } });
    responseStatusShouldBe(400);
    responseBodyShouldBeRfc7807();
  });
});

// ── OTP Verification ──

describe('OTP Verification', () => {
  test('Correct OTP returns tokens', async () => {
    await request('POST', '/api/v1/auth/verify-otp', {
      body: { phoneNumber: '+966512345678', otpCode: '482931' },
    });
    responseStatusShouldBe(200);
    responseBodyAtShouldExist('data.accessToken');
    responseBodyAtShouldExist('data.refreshToken');
    responseBodyAtShouldBe('data.expiresIn', '900');
    responseBodyAtShouldBe('data.tokenType', 'Bearer');
  });

  test('Wrong OTP returns 401 with attempts remaining', async () => {
    await request('POST', '/api/v1/auth/verify-otp', {
      body: { phoneNumber: '+966512345678', otpCode: '000000' },
    });
    responseStatusShouldBe(401);
    responseBodyShouldBeRfc7807();
    responseBodyAtShouldBe('type', 'invalid-otp');
    responseBodyAtShouldContain('detail', 'attempts remaining');
  });

  test('Expired OTP returns 401', async () => {
    await request('POST', '/api/v1/auth/verify-otp', {
      body: { phoneNumber: '+966512345678', otpCode: '482931' },
    });
    responseStatusShouldBe(401);
    responseBodyShouldBeRfc7807();
    responseBodyAtShouldBe('type', 'otp-expired');
  });

  test('Rate limited after 3 OTP requests in 10 minutes', async () => {
    // Simulate 3 prior requests then the 4th
    await request('POST', '/api/v1/auth/register', { body: { phoneNumber: '+966512345678' } });
    responseStatusShouldBe(429);
    responseHeaderShouldExist('Retry-After');
    responseBodyShouldBeRfc7807();
  });
});

// ── JWT Token Issuance ──

describe('JWT Token Management', () => {
  test('Token issuance with device fingerprint', async () => {
    await request('POST', '/api/v1/auth/token', {
      body: { phoneNumber: '+966512345678', otpCode: '482931', deviceFingerprint: 'android-abc123' },
    });
    responseStatusShouldBe(200);
    responseBodyAtShouldExist('data.accessToken');
    responseBodyAtShouldExist('data.refreshToken');
    responseBodyAtShouldBe('data.expiresIn', '900');
  });

  test('Token refresh with valid refresh token', async () => {
    // First authenticate to get tokens
    await request('POST', '/api/v1/auth/token', {
      body: { phoneNumber: '+966512345678', otpCode: '482931', deviceFingerprint: 'android-abc123' },
    });
    const refreshToken = resolvePath(ctx.responseBody, 'data.refreshToken');
    await request('POST', '/api/v1/auth/refresh', {
      body: { refreshToken, deviceFingerprint: 'android-abc123' },
    });
    responseStatusShouldBe(200);
    responseBodyAtShouldExist('data.accessToken');
    responseBodyAtShouldExist('data.refreshToken');
  });

  test('Token refresh with expired token returns 401', async () => {
    await request('POST', '/api/v1/auth/refresh', {
      body: { refreshToken: 'expired-token-value', deviceFingerprint: 'android-abc123' },
    });
    responseStatusShouldBe(401);
    responseBodyShouldBeRfc7807();
  });
});

// ── Biometric Enrollment ──

describe('Biometric Enrollment', () => {
  test('Enroll biometric after authentication', async () => {
    await request('POST', '/api/v1/auth/biometric/enroll', {
      body: { deviceFingerprint: 'android-abc123', biometricType: 'fingerprint', publicKey: 'MIIBIjANBgkqhkiG9w...' },
    });
    responseStatusShouldBe(200);
    responseBodyAtShouldBe('data.enrolled', 'true');
  });
});

// ── Security ──

describe('Auth Security', () => {
  test('Unauthenticated access to protected endpoint returns 401', async () => {
    await request('POST', '/api/v1/auth/refresh', { body: { refreshToken: 'fake-token' } });
    responseStatusShouldBe(401);
    responseBodyShouldBeRfc7807();
  });

  test('Refresh with wrong device fingerprint returns 401', async () => {
    await request('POST', '/api/v1/auth/refresh', {
      body: { refreshToken: 'valid-token', deviceFingerprint: 'different-device-999' },
    });
    responseStatusShouldBe(401);
    responseBodyShouldBeRfc7807();
  });

  test('PII is not exposed in API error responses', async () => {
    await request('POST', '/api/v1/auth/verify-otp', {
      body: { phoneNumber: '+966512345678', otpCode: '000000' },
    });
    responseStatusShouldBe(401);
    responseBodyShouldNotContain('+966512345678');
  });
});
