@epic-EP01 @regression @sprint1
Feature: API Standards and Cross-Cutting Concerns
  As an operations agent
  I want all APIs to follow consistent standards
  So that integration and debugging are predictable

  Background:
    Given the auth service API is running

  @story-US013 @priority-high
  @story-US012 @story-US013
  Scenario Outline: RFC 7807 error format on error responses
    When I trigger a <status> error on the auth service
    Then the response status should be <status>
    And the response body at "type" should exist
    And the response body at "title" should exist
    And the response body at "status" should be <status>

    Examples:
      | status |
      | 400    |
      | 401    |
      | 404    |

  @story-US013 @priority-high
  Scenario: X-Correlation-Id is auto-generated when not provided
    When I POST to "/api/v1/auth/register" with body:
      """
      { "phoneNumber": "+966512345678" }
      """
    Then the response header "X-Correlation-Id" should exist
    And the response header "X-Correlation-Id" should be a valid UUID

  @story-US013 @priority-high
  Scenario: X-Correlation-Id is echoed when provided
    Given I set header "X-Correlation-Id" to "550e8400-e29b-41d4-a716-446655440000"
    When I POST to "/api/v1/auth/register" with body:
      """
      { "phoneNumber": "+966512345678" }
      """
    Then the response header "X-Correlation-Id" should be "550e8400-e29b-41d4-a716-446655440000"

  @story-US013 @priority-high
  Scenario: Idempotency-Key required on POST requests
    Given I remove header "Idempotency-Key"
    When I POST to "/api/v1/auth/register" with body:
      """
      { "phoneNumber": "+966512345678" }
      """
    Then the response status should be 400
    And the response body should be RFC 7807 compliant

  @story-US006 @priority-high
  Scenario: Rate limiting returns 429 with Retry-After header
    Given a registered user with phone "+966512345678"
    And the user has exceeded the rate limit
    When I POST to "/api/v1/auth/register" with body:
      """
      { "phoneNumber": "+966512345678" }
      """
    Then the response status should be 429
    And the response header "Retry-After" should exist
    And the response body should be RFC 7807 compliant

  @story-US013 @priority-medium
  Scenario: All JSON response properties use camelCase
    When I GET "/api/v1/products" on the products service
    Then the response status should be 200
    And all JSON property names should be camelCase
