@epic-EP01 @regression @security @sprint1
Feature: Security Controls
  As a security engineer
  I want authentication and data protection enforced
  So that customer data and sessions are secure

  Background:
    Given the auth service API is running

  @story-US007 @priority-critical @security
  Scenario: Unauthenticated access to protected endpoint returns 401
    When I POST to "/api/v1/auth/refresh" without authentication with body:
      """
      { "refreshToken": "fake-token" }
      """
    Then the response status should be 401
    And the response body should be RFC 7807 compliant

  @story-US007 @priority-critical @security
  Scenario: Expired JWT returns 401
    Given I have an expired access token
    When I POST to "/api/v1/auth/refresh" with the expired token and body:
      """
      { "refreshToken": "some-refresh-token" }
      """
    Then the response status should be 401
    And the response body should be RFC 7807 compliant

  @story-US007 @priority-high @security
  Scenario: Refresh with wrong device fingerprint returns 401
    Given I am authenticated with device "android-abc123"
    When I POST to "/api/v1/auth/refresh" with body:
      """
      {
        "refreshToken": "${refreshToken}",
        "deviceFingerprint": "different-device-999"
      }
      """
    Then the response status should be 401
    And the response body should be RFC 7807 compliant

  @story-US014 @priority-critical @security
  Scenario: OTP hash is not stored in plain text
    Given a registered user with phone "+966512345678" and a valid OTP
    When I inspect the OTP storage for "+966512345678"
    Then the stored OTP should be hashed and not plain text "482931"

  @story-US014 @priority-high @security
  Scenario: PII is not exposed in API error responses
    When I POST to "/api/v1/auth/verify-otp" with body:
      """
      { "phoneNumber": "+966512345678", "otpCode": "000000" }
      """
    Then the response status should be 401
    And the response body should not contain "+966512345678"
    And the response body should not contain any full phone number

  @story-US014 @priority-high @security
  Scenario: PII is not present in application logs
    Given a registered user with phone "+966512345678" and a valid OTP
    When I POST to "/api/v1/auth/verify-otp" with body:
      """
      { "phoneNumber": "+966512345678", "otpCode": "482931" }
      """
    Then the application logs should not contain "+966512345678"
    And the application logs should not contain the OTP code "482931"
