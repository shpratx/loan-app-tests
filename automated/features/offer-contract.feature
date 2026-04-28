@epic-EP03 @regression @sprint2
Feature: Offer Generation and Contract Signing
  As a loan applicant
  I want to receive a finance offer with accurate terms and sign the contract digitally
  So that I can proceed with the loan disbursement

  Background:
    Given the offer service API is running
    And I am authenticated with a valid access token
    And I set header "Idempotency-Key" to a new UUID
    And I have an assessed application "${applicationId}" with decision "APPROVED_FOR_OFFER"

  # --- Offer Generation (US-029) ---

  @story-US029 @priority-high @smoke
  Scenario: Offer generated with correct calculation
    When I POST to "/api/v1/applications/${applicationId}/offer/generate" with body:
      """
      {
        "productType": "BridgeNow",
        "requestedAmount": 20000.00,
        "tenureMonths": 24
      }
      """
    Then the response status should be 200
    And the response body at "data.principalAmount" should be 20000.00
    And the response body at "data.profitRate" should be 27.00
    And the response body at "data.tenureMonths" should be 24
    And the response body at "data.totalRepayment" should exist
    And the response body at "data.adminFee" should be 100.00

  @story-US029 @priority-critical
  Scenario: Monthly payment is penny-accurate
    When I POST to "/api/v1/applications/${applicationId}/offer/generate" with body:
      """
      {
        "productType": "BridgeNow",
        "requestedAmount": 15000.00,
        "tenureMonths": 24
      }
      """
    Then the response status should be 200
    And the response body at "data.monthlyPayment" should be 635.00
    And the response body at "data.totalRepayment" should be 15240.00

  @story-US029 @priority-high
  Scenario: Offer generation failure returns error
    Given the offer engine is unavailable
    When I POST to "/api/v1/applications/${applicationId}/offer/generate" with body:
      """
      {
        "productType": "BridgeNow",
        "requestedAmount": 20000.00,
        "tenureMonths": 24
      }
      """
    Then the response status should be 502
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "offer-generation-failed"

  # --- Offer Display (US-030) ---

  @story-US030 @priority-high @smoke
  Scenario: Offer displays all PCCI fields
    Given an offer "${offerId}" has been generated for application "${applicationId}"
    When I GET "/api/v1/applications/${applicationId}/offer/${offerId}"
    Then the response status should be 200
    And the response body at "data.pcci.lenderName" should exist
    And the response body at "data.pcci.productType" should be "BridgeNow"
    And the response body at "data.pcci.principalAmount" should exist
    And the response body at "data.pcci.profitRate" should exist
    And the response body at "data.pcci.apr" should exist
    And the response body at "data.pcci.tenureMonths" should exist
    And the response body at "data.pcci.monthlyPayment" should exist
    And the response body at "data.pcci.totalRepayment" should exist
    And the response body at "data.pcci.adminFee" should exist
    And the response body at "data.pcci.earlyClosureFee" should be 0

  @story-US030 @priority-high
  Scenario: BridgeNow offer displays No Early Closure banner
    Given an offer "${offerId}" has been generated for application "${applicationId}"
    When I GET "/api/v1/applications/${applicationId}/offer/${offerId}"
    Then the response status should be 200
    And the response body at "data.banners[0].type" should be "NO_EARLY_CLOSURE_FEE"
    And the response body at "data.banners[0].message" should contain "No Early Closure"

  @story-US030 @priority-medium
  Scenario: Offer screen is accessible via TalkBack
    Given an offer "${offerId}" has been generated for application "${applicationId}"
    When I GET "/api/v1/applications/${applicationId}/offer/${offerId}"
    Then the response status should be 200
    And the response body at "data.accessibility.screenReaderLabels" should be a non-empty array

  # --- Accept and Contract (US-031) ---

  @story-US031 @priority-high
  Scenario: Contract displayed after offer acceptance
    Given an offer "${offerId}" has been generated for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/offer/${offerId}/accept" with body:
      """
      {
        "accepted": true
      }
      """
    Then the response status should be 200
    And the response body at "data.contractId" should exist
    And the response body at "data.contractPdfUrl" should exist
    And the response body at "data.status" should be "PENDING_SIGNATURE"

  @story-US031 @priority-high @smoke
  Scenario: E-signature completes contract and starts cooling-off
    Given a contract "${contractId}" is pending signature for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/contract/${contractId}/sign" with body:
      """
      {
        "signatureData": "base64-encoded-signature-data",
        "signedAt": "2026-04-27T14:00:00Z"
      }
      """
    Then the response status should be 200
    And the response body at "data.status" should be "SIGNED"
    And the response body at "data.coolingOffEndsAt" should exist
    And the response body at "data.coolingOffHours" should be 24

  # --- Cooling-Off Period (US-032) ---

  @story-US032 @priority-high
  Scenario: Cancel application during cooling-off period
    Given a signed contract "${contractId}" within cooling-off period for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/contract/${contractId}/cancel" with body:
      """
      {
        "reason": "CHANGED_MIND"
      }
      """
    Then the response status should be 200
    And the response body at "data.status" should be "CANCELLED"
    And the response body at "data.refundInitiated" should be true

  @story-US032 @priority-high
  Scenario: Cancel after cooling-off period expired is rejected
    Given a signed contract "${contractId}" with expired cooling-off for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/contract/${contractId}/cancel" with body:
      """
      {
        "reason": "CHANGED_MIND"
      }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "cooling-off-expired"

  @story-US032 @priority-medium
  Scenario: Cooling-off timer resumes correctly on app reopen
    Given a signed contract "${contractId}" within cooling-off period for application "${applicationId}"
    And 12 hours have elapsed since signing
    When I GET "/api/v1/applications/${applicationId}/contract/${contractId}/cooling-off"
    Then the response status should be 200
    And the response body at "data.remainingHours" should be 12
    And the response body at "data.canCancel" should be true

  @story-US032 @priority-high
  Scenario: Auto-proceed to disbursement after 24h cooling-off
    Given a signed contract "${contractId}" for application "${applicationId}"
    And 24 hours have elapsed since signing
    When I GET "/api/v1/applications/${applicationId}/status"
    Then the response status should be 200
    And the response body at "data.status" should be "READY_FOR_DISBURSEMENT"
    And the response body at "data.coolingOffCompleted" should be true
