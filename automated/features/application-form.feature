@epic-EP02 @regression @sprint2
Feature: Loan Application Form
  As a loan applicant
  I want to fill in my personal and employment details in a guided multi-step form
  So that I can submit a complete loan application

  Background:
    Given the application service API is running
    And I am authenticated with a valid access token
    And I set header "Idempotency-Key" to a new UUID

  # --- Personal Details Validation (US-015) ---

  @story-US015 @priority-high @smoke
  Scenario: Valid personal details are accepted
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
    Then the response status should be 200
    And the response body at "data.stepComplete" should be true
    And the response body at "data.currentStep" should be "personalDetails"

  @story-US015 @priority-high
  Scenario: Invalid national ID format is rejected
    When I POST to "/api/v1/applications" with body:
      """
      {
        "step": "personalDetails",
        "nationalId": "ABC123",
        "fullNameAr": "محمد أحمد",
        "fullNameEn": "Mohammed Ahmed",
        "dateOfBirth": "1990-05-15",
        "email": "m.ahmed@example.com"
      }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "errors[0].field" should be "nationalId"

  @story-US015 @priority-high
  Scenario: Missing required fields returns validation errors
    When I POST to "/api/v1/applications" with body:
      """
      {
        "step": "personalDetails",
        "nationalId": "1234567890"
      }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "errors" should be a non-empty array

  # --- Employment Step (US-016) ---

  @story-US016 @priority-high
  Scenario: Valid employment details are accepted
    Given I have a draft application with personal details complete
    When I PUT to "/api/v1/applications/${applicationId}/steps/employment" with body:
      """
      {
        "employerName": "Saudi Aramco",
        "employerCode": "EMP001",
        "sector": "Energy",
        "employmentStartDate": "2018-03-01",
        "monthlySalary": 15000.00
      }
      """
    Then the response status should be 200
    And the response body at "data.stepComplete" should be true

  @story-US016 @priority-medium
  Scenario: Unlisted employer triggers manual review flag
    Given I have a draft application with personal details complete
    When I PUT to "/api/v1/applications/${applicationId}/steps/employment" with body:
      """
      {
        "employerName": "Unknown Startup LLC",
        "employerCode": "UNLISTED",
        "sector": "Technology",
        "employmentStartDate": "2022-01-15",
        "monthlySalary": 8000.00
      }
      """
    Then the response status should be 200
    And the response body at "data.manualReviewRequired" should be true

  # --- Stepper Navigation (US-017) ---

  @story-US017 @priority-high
  Scenario: Navigate forward to next step after completing current step
    Given I have a draft application with personal details complete
    When I GET "/api/v1/applications/${applicationId}/steps/next"
    Then the response status should be 200
    And the response body at "data.nextStep" should be "employment"

  @story-US017 @priority-high
  Scenario: Navigate back to previous step
    Given I have a draft application with employment step complete
    When I GET "/api/v1/applications/${applicationId}/steps/previous"
    Then the response status should be 200
    And the response body at "data.previousStep" should be "personalDetails"
    And the response body at "data.editable" should be true

  @story-US017 @priority-high
  Scenario: Cannot skip to a future step without completing current
    Given I have a draft application with personal details complete
    When I PUT to "/api/v1/applications/${applicationId}/steps/review" with body:
      """
      {}
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "step-not-accessible"

  # --- Auto-Save (US-018) ---

  @story-US018 @priority-high
  Scenario: Auto-save triggers after 30 seconds of inactivity
    Given I have a draft application in progress
    When the client sends an auto-save PATCH to "/api/v1/applications/${applicationId}/draft" with body:
      """
      {
        "step": "personalDetails",
        "partialData": {
          "nationalId": "1234567890",
          "fullNameAr": "محمد"
        }
      }
      """
    Then the response status should be 200
    And the response body at "data.savedAt" should exist

  @story-US018 @priority-high
  Scenario: Crash recovery restores last auto-saved draft
    Given I have a draft application with auto-saved partial data
    When I GET "/api/v1/applications/${applicationId}/draft"
    Then the response status should be 200
    And the response body at "data.step" should be "personalDetails"
    And the response body at "data.partialData.nationalId" should be "1234567890"

  @story-US018 @priority-medium
  Scenario: Draft is deleted after successful submission
    Given I have a draft application with all steps complete
    When I POST to "/api/v1/applications/${applicationId}/submit" with body:
      """
      {}
      """
    Then the response status should be 201
    When I GET "/api/v1/applications/${applicationId}/draft"
    Then the response status should be 404

  # --- Form Submission (US-019) ---

  @story-US019 @priority-high @smoke
  Scenario: Successful form submission returns 201
    Given I have a complete application with all steps validated
    When I POST to "/api/v1/applications/${applicationId}/submit" with body:
      """
      {}
      """
    Then the response status should be 201
    And the response body at "data.applicationId" should exist
    And the response body at "data.status" should be "SUBMITTED"
    And the response header "X-Correlation-Id" should exist

  @story-US019 @priority-high
  Scenario: Submission with incomplete steps returns 400
    Given I have a draft application with personal details complete
    When I POST to "/api/v1/applications/${applicationId}/submit" with body:
      """
      {}
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "incomplete-application"

  @story-US019 @priority-medium
  Scenario: Network failure on submission triggers retry with same Idempotency-Key
    Given I have a complete application with all steps validated
    And the server will fail on the first request and succeed on retry
    When I POST to "/api/v1/applications/${applicationId}/submit" with the same Idempotency-Key twice
    Then the final response status should be 201
    And the response body at "data.applicationId" should exist
    And only one application record should be created
