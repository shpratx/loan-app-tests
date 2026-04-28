@epic-EP03 @regression @sprint2
Feature: Card Capture and Loan Disbursement
  As a loan applicant
  I want to securely provide my card details and receive the loan amount
  So that the funds are disbursed to my account after all checks pass

  Background:
    Given the disbursement service API is running
    And I am authenticated with a valid access token
    And I set header "Idempotency-Key" to a new UUID
    And I have an application "${applicationId}" with status "READY_FOR_DISBURSEMENT"

  # --- Card Capture (US-033) ---

  @story-US033 @priority-high @smoke
  Scenario: Card details captured via hosted fields and tokenized
    When I POST to "/api/v1/applications/${applicationId}/card/tokenize" with body:
      """
      {
        "hostedFieldsToken": "hf-session-token-abc123",
        "cardLast4": "4532",
        "expiryMonth": 12,
        "expiryYear": 2028
      }
      """
    Then the response status should be 200
    And the response body at "data.cardToken" should exist
    And the response body at "data.cardLast4" should be "4532"
    And the response body at "data.tokenStored" should be true

  @story-US033 @priority-high
  Scenario: Card token is stored securely and not returned in plain text
    Given a card token has been stored for application "${applicationId}"
    When I GET "/api/v1/applications/${applicationId}/card"
    Then the response status should be 200
    And the response body at "data.cardLast4" should be "4532"
    And the response body should not contain "cardNumber"
    And the response body at "data.tokenMasked" should be true

  @story-US033 @priority-critical @security
  Scenario: FLAG_SECURE is enforced on card capture screen
    When I GET "/api/v1/applications/${applicationId}/card/screen-config"
    Then the response status should be 200
    And the response body at "data.flagSecure" should be true
    And the response body at "data.screenshotPrevention" should be true

  # --- 3D Secure (US-034) ---

  @story-US034 @priority-high @smoke
  Scenario: 3DS authentication succeeds
    Given a card token exists for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/card/3ds/authenticate" with body:
      """
      {
        "cardToken": "${cardToken}",
        "amount": 20000.00,
        "currency": "SAR"
      }
      """
    Then the response status should be 200
    And the response body at "data.threeDsStatus" should be "AUTHENTICATED"
    And the response body at "data.eci" should exist

  @story-US034 @priority-high
  Scenario: 3DS authentication failure blocks disbursement
    Given a card token exists for application "${applicationId}"
    And the 3DS service will return authentication failure
    When I POST to "/api/v1/applications/${applicationId}/card/3ds/authenticate" with body:
      """
      {
        "cardToken": "${cardToken}",
        "amount": 20000.00,
        "currency": "SAR"
      }
      """
    Then the response status should be 200
    And the response body at "data.threeDsStatus" should be "FAILED"
    And the response body at "data.disbursementBlocked" should be true

  @story-US034 @priority-medium
  Scenario: 3DS fallback when service is unavailable
    Given a card token exists for application "${applicationId}"
    And the 3DS service is unavailable
    When I POST to "/api/v1/applications/${applicationId}/card/3ds/authenticate" with body:
      """
      {
        "cardToken": "${cardToken}",
        "amount": 20000.00,
        "currency": "SAR"
      }
      """
    Then the response status should be 200
    And the response body at "data.threeDsStatus" should be "FALLBACK"
    And the response body at "data.manualReviewRequired" should be true

  # --- Salary Date Selection (US-035) ---

  @story-US035 @priority-high
  Scenario Outline: Valid salary date between 1 and 28 is accepted
    When I PUT to "/api/v1/applications/${applicationId}/salary-date" with body:
      """
      {
        "salaryDay": <day>
      }
      """
    Then the response status should be 200
    And the response body at "data.salaryDay" should be <day>
    And the response body at "data.firstDebitDate" should exist
    And the response body at "data.secondDebitDate" should exist

    Examples:
      | day |
      | 1   |
      | 10  |
      | 15  |
      | 25  |
      | 28  |

  @story-US035 @priority-high
  Scenario: Dual debit dates calculated correctly
    When I PUT to "/api/v1/applications/${applicationId}/salary-date" with body:
      """
      {
        "salaryDay": 25
      }
      """
    Then the response status should be 200
    And the response body at "data.salaryDay" should be 25
    And the response body at "data.firstDebitDate" should exist
    And the response body at "data.secondDebitDate" should exist
    And the first debit date should be after the salary day
    And the second debit date should be 14 days after the first

  @story-US035 @priority-medium
  Scenario: Month-end salary date wraps correctly for short months
    When I PUT to "/api/v1/applications/${applicationId}/salary-date" with body:
      """
      {
        "salaryDay": 28
      }
      """
    Then the response status should be 200
    And the response body at "data.februaryHandling" should be "LAST_BUSINESS_DAY"

  # --- 2nd SIMAH Check (US-036) ---

  @story-US036 @priority-high @smoke
  Scenario: Second SIMAH check passes before disbursement
    When I POST to "/api/v1/applications/${applicationId}/verify/simah-final" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 200
    And the response body at "data.simahStatus" should be "PASS"
    And the response body at "data.creditScore" should be greater than 500
    And the response body at "data.clearedForDisbursement" should be true

  @story-US036 @priority-high
  Scenario: Second SIMAH score drop below threshold declines disbursement
    Given the SIMAH service returns a credit score of 480
    When I POST to "/api/v1/applications/${applicationId}/verify/simah-final" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 200
    And the response body at "data.simahStatus" should be "FAIL"
    And the response body at "data.creditScore" should be 480
    And the response body at "data.clearedForDisbursement" should be false
    And the response body at "data.rejectionReason" should be "CREDIT_SCORE_DETERIORATED"

  @story-US036 @priority-high
  Scenario: Second SIMAH failure places application on hold
    Given the SIMAH external service is unavailable
    When I POST to "/api/v1/applications/${applicationId}/verify/simah-final" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 502
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "upstream-service-unavailable"
    When I GET "/api/v1/applications/${applicationId}/status"
    Then the response body at "data.status" should be "ON_HOLD"

  # --- Disbursement (US-037) ---

  @story-US037 @priority-critical
  Scenario: Net disbursement amount calculated correctly after fees
    Given all pre-disbursement checks have passed for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/disburse" with body:
      """
      {
        "approvedAmount": 20000.00,
        "adminFeePercent": 0.5
      }
      """
    Then the response status should be 200
    And the response body at "data.grossAmount" should be 20000.00
    And the response body at "data.adminFee" should be 100.00
    And the response body at "data.netDisbursement" should be 19900.00

  @story-US037 @priority-high @smoke
  Scenario: Successful disbursement confirmation
    Given all pre-disbursement checks have passed for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/disburse" with body:
      """
      {
        "approvedAmount": 20000.00,
        "adminFeePercent": 0.5
      }
      """
    Then the response status should be 200
    And the response body at "data.disbursementId" should exist
    And the response body at "data.status" should be "DISBURSED"
    And the response body at "data.disbursedAt" should exist
    And the response body at "data.reference" should exist

  @story-US037 @priority-high
  Scenario: Disbursement failure triggers alert
    Given all pre-disbursement checks have passed for application "${applicationId}"
    And the payment gateway will return a failure
    When I POST to "/api/v1/applications/${applicationId}/disburse" with body:
      """
      {
        "approvedAmount": 20000.00,
        "adminFeePercent": 0.5
      }
      """
    Then the response status should be 502
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "disbursement-failed"
    When I GET "/api/v1/applications/${applicationId}/status"
    Then the response body at "data.status" should be "DISBURSEMENT_FAILED"
    And the response body at "data.alertRaised" should be true
