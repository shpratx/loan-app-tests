@epic-EP01 @smoke @sprint1
Feature: Health Check Endpoints
  As a system administrator
  I want health check endpoints on all services
  So that I can monitor service availability and readiness

  @story-US004 @priority-critical @smoke
  Scenario: Auth service liveness probe returns Healthy
    Given the auth service API is running
    When I GET "/health" on the auth service
    Then the response status should be 200
    And the response body at "status" should be "Healthy"
    And the response body at "service" should be "auth-service"

  @story-US004 @priority-critical @smoke
  Scenario: Auth service readiness probe checks DB and SMS gateway
    Given the auth service API is running
    When I GET "/health/ready" on the auth service
    Then the response status should be 200
    And the response body at "status" should be "Healthy"
    And the response body at "checks.database" should be "Healthy"
    And the response body at "checks.smsGateway" should be "Healthy"

  @story-US004 @priority-critical @smoke
  Scenario: Products service liveness probe returns Healthy
    Given the products service API is running
    When I GET "/health" on the products service
    Then the response status should be 200
    And the response body at "status" should be "Healthy"
    And the response body at "service" should be "products-service"

  @story-US004 @priority-critical @smoke
  Scenario: Products service readiness probe checks DB and cache
    Given the products service API is running
    When I GET "/health/ready" on the products service
    Then the response status should be 200
    And the response body at "status" should be "Healthy"
    And the response body at "checks.database" should be "Healthy"
    And the response body at "checks.cache" should be "Healthy"
