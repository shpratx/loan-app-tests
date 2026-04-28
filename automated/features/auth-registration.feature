@epic-EP01 @regression @sprint1
Feature: Customer Registration and OTP Authentication
  As a loan applicant
  I want to register using my phone number and verify with OTP
  So that I can create a secure account quickly

  Background:
    Given the auth service API is running
    And I set header "Idempotency-Key" to a new UUID

  # --- Registration ---

  @story-US005 @priority-high
  Scenario: OTP code must be exactly 6 digits
    Given the auth service is running
    When I send a POST request to "/auth/verify-otp" with body:
      """
      { "phoneNumber": "+966512345678", "otpCode": "123" }
      """
    Then the response status should be 400
    And the response body at "errors[0].message" should contain "6"

  @story-US005 @priority-high @smoke
  Scenario: Successful registration sends OTP
    When I POST to "/api/v1/auth/register" with body:
      """
      { "phoneNumber": "+966512345678" }
      """
    Then the response status should be 200
    And the response body at "data.otpSent" should be true
    And the response body at "data.expiresInSeconds" should be 90
    And the response body at "data.maskedPhone" should match "+966 5XX XXX XX78"

  @story-US005 @priority-high
  Scenario Outline: Invalid phone format is rejected
    When I POST to "/api/v1/auth/register" with body:
      """
      { "phoneNumber": "<phone>" }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "errors[0].field" should be "phoneNumber"

    Examples:
      | phone          |
      | 0512345678     |
      | +1234567890    |
      | +96651234      |
      | not-a-number   |
      |                |

  # --- OTP Verification ---

  @story-US005 @priority-high @smoke
  Scenario: OTP verification success returns tokens
    Given a registered user with phone "+966512345678" and a valid OTP
    When I POST to "/api/v1/auth/verify-otp" with body:
      """
      { "phoneNumber": "+966512345678", "otpCode": "482931" }
      """
    Then the response status should be 200
    And the response body at "data.accessToken" should exist
    And the response body at "data.refreshToken" should exist
    And the response body at "data.expiresIn" should be 900
    And the response body at "data.tokenType" should be "Bearer"

  @story-US006 @priority-high
  Scenario: Wrong OTP returns 401 with attempts remaining
    Given a registered user with phone "+966512345678" and a valid OTP
    When I POST to "/api/v1/auth/verify-otp" with body:
      """
      { "phoneNumber": "+966512345678", "otpCode": "000000" }
      """
    Then the response status should be 401
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "invalid-otp"
    And the response body at "detail" should contain "attempts remaining"

  @story-US006 @priority-high
  Scenario: Expired OTP returns 401
    Given a registered user with phone "+966512345678" and an expired OTP
    When I POST to "/api/v1/auth/verify-otp" with body:
      """
      { "phoneNumber": "+966512345678", "otpCode": "482931" }
      """
    Then the response status should be 401
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "otp-expired"
    And the response body at "detail" should contain "expired"

  @story-US006 @priority-medium
  Scenario: OTP rate limited after 3 requests in 10 minutes
    Given a registered user with phone "+966512345678"
    And the user has requested 3 OTPs within 10 minutes
    When I POST to "/api/v1/auth/register" with body:
      """
      { "phoneNumber": "+966512345678" }
      """
    Then the response status should be 429
    And the response header "Retry-After" should exist
    And the response body should be RFC 7807 compliant

  # --- JWT Token Issuance ---

  @story-US007 @priority-high
  Scenario: JWT token issuance with device fingerprint
    When I POST to "/api/v1/auth/token" with body:
      """
      {
        "phoneNumber": "+966512345678",
        "otpCode": "482931",
        "deviceFingerprint": "android-abc123"
      }
      """
    Then the response status should be 200
    And the response body at "data.accessToken" should exist
    And the response body at "data.refreshToken" should exist
    And the response body at "data.expiresIn" should be 900

  # --- Token Refresh ---

  @story-US007 @priority-high
  Scenario: Token refresh with valid refresh token
    Given I am authenticated with device "android-abc123"
    When I POST to "/api/v1/auth/refresh" with body:
      """
      {
        "refreshToken": "${refreshToken}",
        "deviceFingerprint": "android-abc123"
      }
      """
    Then the response status should be 200
    And the response body at "data.accessToken" should exist
    And the response body at "data.refreshToken" should exist

  @story-US007 @priority-high
  Scenario: Token refresh with expired refresh token returns 401
    Given I have an expired refresh token
    When I POST to "/api/v1/auth/refresh" with body:
      """
      {
        "refreshToken": "${expiredRefreshToken}",
        "deviceFingerprint": "android-abc123"
      }
      """
    Then the response status should be 401
    And the response body should be RFC 7807 compliant

  # --- Biometric Enrollment ---

  @story-US008 @priority-medium
  Scenario: Biometric enrollment after OTP registration
    Given I am authenticated with device "android-abc123"
    When I POST to "/api/v1/auth/biometric/enroll" with body:
      """
      {
        "deviceFingerprint": "android-abc123",
        "biometricType": "fingerprint",
        "publicKey": "MIIBIjANBgkqhkiG9w..."
      }
      """
    Then the response status should be 200
    And the response body at "data.enrolled" should be true
