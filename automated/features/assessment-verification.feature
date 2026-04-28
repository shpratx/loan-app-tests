@epic-EP03 @regression @sprint2
Feature: Assessment and Verification
  As a credit assessor
  I want automated CITC, geolocation, and SIMAH checks with decision engine evaluation
  So that applications are assessed consistently and within regulatory requirements

  Background:
    Given the assessment service API is running
    And I am authenticated with a valid access token
    And I set header "Idempotency-Key" to a new UUID
    And I have a submitted application "${applicationId}" with status "UNDER_ASSESSMENT"

  # --- CITC Verification (US-023) ---

  @story-US023 @priority-high @smoke
  Scenario: CITC identity match passes verification
    When I POST to "/api/v1/applications/${applicationId}/verify/citc" with body:
      """
      {
        "nationalId": "1234567890",
        "fullNameAr": "محمد أحمد"
      }
      """
    Then the response status should be 200
    And the response body at "data.citcStatus" should be "MATCH"
    And the response body at "data.verified" should be true

  @story-US023 @priority-high
  Scenario: CITC identity mismatch fails verification
    When I POST to "/api/v1/applications/${applicationId}/verify/citc" with body:
      """
      {
        "nationalId": "1234567890",
        "fullNameAr": "علي خالد"
      }
      """
    Then the response status should be 200
    And the response body at "data.citcStatus" should be "MISMATCH"
    And the response body at "data.verified" should be false
    And the response body at "data.rejectionReason" should be "CITC_MISMATCH"

  @story-US023 @priority-high
  Scenario: CITC service failure returns graceful error
    Given the CITC external service is unavailable
    When I POST to "/api/v1/applications/${applicationId}/verify/citc" with body:
      """
      {
        "nationalId": "1234567890",
        "fullNameAr": "محمد أحمد"
      }
      """
    Then the response status should be 502
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "upstream-service-unavailable"

  # --- Geolocation Verification (US-024) ---

  @story-US024 @priority-high
  Scenario: Geolocation within Saudi Arabia passes verification
    When I POST to "/api/v1/applications/${applicationId}/verify/geolocation" with body:
      """
      {
        "latitude": 24.7136,
        "longitude": 46.6753,
        "accuracy": 15.0
      }
      """
    Then the response status should be 200
    And the response body at "data.withinServiceArea" should be true
    And the response body at "data.country" should be "SA"

  @story-US024 @priority-high
  Scenario: Geolocation outside Saudi Arabia fails verification
    When I POST to "/api/v1/applications/${applicationId}/verify/geolocation" with body:
      """
      {
        "latitude": 51.5074,
        "longitude": -0.1278,
        "accuracy": 10.0
      }
      """
    Then the response status should be 200
    And the response body at "data.withinServiceArea" should be false
    And the response body at "data.rejectionReason" should be "OUTSIDE_SERVICE_AREA"

  @story-US024 @priority-medium
  Scenario: Geolocation permission denied returns error
    When I POST to "/api/v1/applications/${applicationId}/verify/geolocation" with body:
      """
      {
        "permissionGranted": false
      }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "geolocation-permission-denied"

  # --- SIMAH Credit Check (US-025) ---

  @story-US025 @priority-high @smoke
  Scenario: SIMAH credit score above 500 passes check
    When I POST to "/api/v1/applications/${applicationId}/verify/simah" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 200
    And the response body at "data.creditScore" should be greater than 500
    And the response body at "data.simahStatus" should be "PASS"
    And the response body at "data.existingObligations" should exist

  @story-US025 @priority-high
  Scenario: SIMAH credit score below 500 fails check
    Given the SIMAH service returns a credit score of 420
    When I POST to "/api/v1/applications/${applicationId}/verify/simah" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 200
    And the response body at "data.creditScore" should be 420
    And the response body at "data.simahStatus" should be "FAIL"
    And the response body at "data.rejectionReason" should be "CREDIT_SCORE_BELOW_THRESHOLD"

  @story-US025 @priority-high
  Scenario: SIMAH service failure returns graceful error
    Given the SIMAH external service is unavailable
    When I POST to "/api/v1/applications/${applicationId}/verify/simah" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 502
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "upstream-service-unavailable"

  # --- Circuit Breaker (US-026) ---

  @story-US026 @priority-high
  Scenario: Circuit breaker opens after consecutive failures
    Given the SIMAH external service has failed 5 consecutive times
    When I POST to "/api/v1/applications/${applicationId}/verify/simah" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 503
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "circuit-breaker-open"
    And the response header "Retry-After" should exist

  @story-US026 @priority-medium
  Scenario: Circuit breaker transitions to half-open after timeout
    Given the circuit breaker for SIMAH is in OPEN state
    And the circuit breaker timeout has elapsed
    When I POST to "/api/v1/applications/${applicationId}/verify/simah" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 200
    And the circuit breaker state should be "HALF_OPEN"

  @story-US026 @priority-medium
  Scenario: Circuit breaker closes after successful half-open request
    Given the circuit breaker for SIMAH is in HALF_OPEN state
    And the SIMAH service responds successfully
    When I POST to "/api/v1/applications/${applicationId}/verify/simah" with body:
      """
      {
        "nationalId": "1234567890",
        "consentGranted": true
      }
      """
    Then the response status should be 200
    And the circuit breaker state should be "CLOSED"

  # --- Decision Engine: CITC + SIMAH Evaluation (US-027) ---

  @story-US027 @priority-high @smoke
  Scenario: Decision engine passes when both CITC and SIMAH pass
    Given CITC verification returned "MATCH" for application "${applicationId}"
    And SIMAH verification returned "PASS" with score 650 for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/assess" with body:
      """
      {}
      """
    Then the response status should be 200
    And the response body at "data.decision" should be "APPROVED_FOR_OFFER"

  @story-US027 @priority-high
  Scenario: Decision engine rejects when CITC fails
    Given CITC verification returned "MISMATCH" for application "${applicationId}"
    And SIMAH verification returned "PASS" with score 650 for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/assess" with body:
      """
      {}
      """
    Then the response status should be 200
    And the response body at "data.decision" should be "REJECTED"
    And the response body at "data.rejectionReasons[0]" should be "CITC_MISMATCH"

  @story-US027 @priority-high
  Scenario: Decision engine rejects when SIMAH fails
    Given CITC verification returned "MATCH" for application "${applicationId}"
    And SIMAH verification returned "FAIL" with score 420 for application "${applicationId}"
    When I POST to "/api/v1/applications/${applicationId}/assess" with body:
      """
      {}
      """
    Then the response status should be 200
    And the response body at "data.decision" should be "REJECTED"
    And the response body at "data.rejectionReasons[0]" should be "CREDIT_SCORE_BELOW_THRESHOLD"

  # --- Decision Engine: DBR Calculation (US-028) ---

  @story-US028 @priority-high @smoke
  Scenario Outline: DBR within 33% threshold approves the application
    Given the applicant has net salary <salary> and existing obligations <obligations>
    And the requested loan monthly payment is <payment>
    When I POST to "/api/v1/applications/${applicationId}/assess/dbr" with body:
      """
      {
        "netSalary": <salary>,
        "existingObligations": <obligations>,
        "requestedPayment": <payment>
      }
      """
    Then the response status should be 200
    And the response body at "data.dbrPercent" should be <dbr>
    And the response body at "data.withinThreshold" should be true

    Examples:
      | salary   | obligations | payment | dbr   |
      | 15000.00 | 2000.00     | 2950.00 | 33.00 |
      | 20000.00 | 1000.00     | 5600.00 | 33.00 |
      | 10000.00 | 0.00        | 3300.00 | 33.00 |

  @story-US028 @priority-high
  Scenario: DBR exceeds 33% threshold flags application
    When I POST to "/api/v1/applications/${applicationId}/assess/dbr" with body:
      """
      {
        "netSalary": 10000.00,
        "existingObligations": 2000.00,
        "requestedPayment": 2500.00
      }
      """
    Then the response status should be 200
    And the response body at "data.dbrPercent" should be 45.00
    And the response body at "data.withinThreshold" should be false

  @story-US028 @priority-high
  Scenario: Offer amount reduced to meet DBR 33% cap
    When I POST to "/api/v1/applications/${applicationId}/assess/dbr" with body:
      """
      {
        "netSalary": 12000.00,
        "existingObligations": 1500.00,
        "requestedPayment": 3500.00
      }
      """
    Then the response status should be 200
    And the response body at "data.withinThreshold" should be false
    And the response body at "data.reducedPayment" should be 2460.00
    And the response body at "data.reducedOfferAmount" should exist

  @story-US028 @priority-high
  Scenario: Application rejected when reduced offer falls below minimum
    When I POST to "/api/v1/applications/${applicationId}/assess/dbr" with body:
      """
      {
        "netSalary": 5000.00,
        "existingObligations": 1200.00,
        "requestedPayment": 2000.00
      }
      """
    Then the response status should be 200
    And the response body at "data.withinThreshold" should be false
    And the response body at "data.decision" should be "REJECTED"
    And the response body at "data.rejectionReason" should be "REDUCED_OFFER_BELOW_MINIMUM"

  @story-US028 @priority-medium
  Scenario: Existing BridgeNow exposure included in DBR calculation
    Given the applicant has an existing BridgeNow loan with monthly payment 1000.00
    When I POST to "/api/v1/applications/${applicationId}/assess/dbr" with body:
      """
      {
        "netSalary": 15000.00,
        "existingObligations": 2000.00,
        "existingBridgeNowPayment": 1000.00,
        "requestedPayment": 2000.00
      }
      """
    Then the response status should be 200
    And the response body at "data.totalObligations" should be 3000.00
    And the response body at "data.dbrPercent" should be 33.33
