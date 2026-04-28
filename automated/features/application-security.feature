@epic-EP02 @epic-EP03 @regression @security @sprint2
Feature: Application Security Controls for Sprint 2
  As a security engineer
  I want cross-cutting security controls enforced across all Sprint 2 features
  So that customer data is protected throughout the loan application lifecycle

  Background:
    Given the application service API is running
    And I am authenticated with a valid access token
    And I set header "Idempotency-Key" to a new UUID

  @story-US033 @priority-critical @security
  Scenario: FLAG_SECURE enforced on all PII screens
    When I GET "/api/v1/screen-config?screens=personalDetails,cardCapture,incomeVerification"
    Then the response status should be 200
    And the response body at "data.personalDetails.flagSecure" should be true
    And the response body at "data.cardCapture.flagSecure" should be true
    And the response body at "data.incomeVerification.flagSecure" should be true

  @story-US019 @priority-critical @security
  Scenario: Unauthenticated request to application endpoint returns 401
    Given I remove the authorization header
    When I POST to "/api/v1/applications" with body:
      """
      {
        "step": "personalDetails",
        "nationalId": "1234567890"
      }
      """
    Then the response status should be 401
    And the response body should be RFC 7807 compliant

  @story-US015 @priority-critical @security
  Scenario: PII is not present in application logs
    Given I have a submitted application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/income/fetch" with body:
      """
      {
        "nationalId": "1234567890",
        "employerCode": "EMP001"
      }
      """
    Then the response status should be 200
    And the application logs should not contain "1234567890"
    And the application logs should not contain any national ID in plain text

  @story-US025 @priority-high @security
  Scenario: Sensitive data encrypted at rest
    Given I have a submitted application "${applicationId}"
    When I inspect the database record for application "${applicationId}"
    Then the field "nationalId" should be encrypted
    And the field "cardToken" should be encrypted
    And the field "incomeData" should be encrypted

  @story-US019 @priority-high @security
  Scenario: Idempotency-Key required on all write operations
    Given I remove header "Idempotency-Key"
    When I POST to "/api/v1/applications" with body:
      """
      {
        "step": "personalDetails",
        "nationalId": "1234567890",
        "fullNameAr": "محمد أحمد",
        "fullNameEn": "Mohammed Ahmed",
        "dateOfBirth": "1990-05-15",
        "email": "m.ahmed@example.com"
      }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "missing-idempotency-key"

  @story-US037 @priority-high @security
  Scenario: Duplicate Idempotency-Key returns same response without side effects
    Given I set header "Idempotency-Key" to "fixed-key-550e8400-e29b-41d4-a716-446655440000"
    And I have a complete application ready for disbursement
    When I POST to "/api/v1/applications/${applicationId}/disburse" with body:
      """
      {
        "approvedAmount": 20000.00,
        "adminFeePercent": 0.5
      }
      """
    Then the response status should be 200
    When I POST to "/api/v1/applications/${applicationId}/disburse" with the same Idempotency-Key
    Then the response status should be 200
    And only one disbursement record should be created
