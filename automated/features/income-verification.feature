@epic-EP02 @regression @sprint2
Feature: Income Verification
  As a loan applicant
  I want my income verified through employer API and Open Banking
  So that the lender can confirm my repayment capacity

  Background:
    Given the application service API is running
    And I am authenticated with a valid access token
    And I set header "Idempotency-Key" to a new UUID
    And I have a submitted application "${applicationId}"

  # --- API Income Fetch (US-020) ---

  @story-US020 @priority-high @smoke
  Scenario: Successful income fetch returns read-only salary data
    When I POST to "/api/v1/applications/${applicationId}/income/fetch" with body:
      """
      {
        "nationalId": "1234567890",
        "employerCode": "EMP001"
      }
      """
    Then the response status should be 200
    And the response body at "data.basicSalary" should be 15000.00
    And the response body at "data.totalAllowances" should exist
    And the response body at "data.netSalary" should exist
    And the response body at "data.readOnly" should be true

  @story-US020 @priority-high
  Scenario: Income below minimum threshold triggers rejection
    Given the employer API returns a net salary of 3500.00
    When I POST to "/api/v1/applications/${applicationId}/income/fetch" with body:
      """
      {
        "nationalId": "1234567890",
        "employerCode": "EMP001"
      }
      """
    Then the response status should be 200
    And the response body at "data.eligible" should be false
    And the response body at "data.rejectionReason" should be "INCOME_BELOW_MINIMUM"

  @story-US020 @priority-medium
  Scenario: Loading skeleton displayed while income fetch is in progress
    When I POST to "/api/v1/applications/${applicationId}/income/fetch" with body:
      """
      {
        "nationalId": "1234567890",
        "employerCode": "EMP001"
      }
      """
    Then the response status should be 200
    And the response header "X-Request-Duration-Ms" should exist

  # --- Open Banking (US-021) ---

  @story-US021 @priority-high
  Scenario: Open Banking consent redirect URL is generated
    When I POST to "/api/v1/applications/${applicationId}/income/open-banking/initiate" with body:
      """
      {
        "bankCode": "SABB",
        "consentScope": ["accounts", "transactions"]
      }
      """
    Then the response status should be 200
    And the response body at "data.redirectUrl" should contain "open-banking"
    And the response body at "data.consentId" should exist

  @story-US021 @priority-high @smoke
  Scenario: Open Banking auth success returns income data
    Given an Open Banking consent "${consentId}" has been authorized
    When I POST to "/api/v1/applications/${applicationId}/income/open-banking/callback" with body:
      """
      {
        "consentId": "${consentId}",
        "authCode": "ob-auth-success-token-xyz"
      }
      """
    Then the response status should be 200
    And the response body at "data.averageMonthlyIncome" should exist
    And the response body at "data.transactionMonths" should be 3
    And the response body at "data.source" should be "OPEN_BANKING"

  @story-US021 @priority-high
  Scenario: Open Banking auth failure returns error
    When I POST to "/api/v1/applications/${applicationId}/income/open-banking/callback" with body:
      """
      {
        "consentId": "${consentId}",
        "authCode": "ob-auth-failure"
      }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "open-banking-auth-failed"

  @story-US021 @priority-high
  Scenario: Open Banking consent is recorded for audit
    Given an Open Banking consent "${consentId}" has been authorized
    When I GET "/api/v1/applications/${applicationId}/income/consents"
    Then the response status should be 200
    And the response body at "data[0].consentId" should be "${consentId}"
    And the response body at "data[0].grantedAt" should exist
    And the response body at "data[0].scope" should contain "accounts"

  # --- Review Step (US-022) ---

  @story-US022 @priority-high
  Scenario: Review step displays full application summary
    Given income verification is complete for application "${applicationId}"
    When I GET "/api/v1/applications/${applicationId}/review"
    Then the response status should be 200
    And the response body at "data.personalDetails" should exist
    And the response body at "data.employmentDetails" should exist
    And the response body at "data.incomeDetails" should exist
    And the response body at "data.incomeDetails.netSalary" should exist

  @story-US022 @priority-medium
  Scenario: Edit navigation from review returns to correct step
    Given income verification is complete for application "${applicationId}"
    When I GET "/api/v1/applications/${applicationId}/review/edit?step=employment"
    Then the response status should be 200
    And the response body at "data.step" should be "employment"
    And the response body at "data.editable" should be true

  @story-US022 @priority-high
  Scenario: Terms and conditions checkbox required before submit
    Given income verification is complete for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/review/confirm" with body:
      """
      {
        "termsAccepted": false
      }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "errors[0].field" should be "termsAccepted"

  @story-US022 @priority-high @smoke
  Scenario: Submit application after review with T&C accepted
    Given income verification is complete for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/review/confirm" with body:
      """
      {
        "termsAccepted": true,
        "acceptedAt": "2026-04-27T12:00:00Z"
      }
      """
    Then the response status should be 201
    And the response body at "data.status" should be "UNDER_ASSESSMENT"
    And the response body at "data.applicationId" should exist
