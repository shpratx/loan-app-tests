@epic-EP01 @regression @sprint1
Feature: Product Catalogue
  As a loan applicant
  I want to browse available finance products
  So that I can compare offerings before applying

  Background:
    Given the products service API is running

  @story-US009 @priority-high @smoke
  Scenario: List all active products with BridgeNow first
    When I GET "/api/v1/products"
    Then the response status should be 200
    And the response body at "data" should be a non-empty array
    And the first product name should be "BridgeNow Finance"

  @story-US009 @priority-high
  Scenario: BridgeNow Finance has correct product parameters
    When I GET "/api/v1/products?type=BridgeNow"
    Then the response status should be 200
    And the response body at "data[0].name" should be "BridgeNow Finance"
    And the response body at "data[0].type" should be "BridgeNow"
    And the response body at "data[0].minTenureMonths" should be 24
    And the response body at "data[0].maxTenureMonths" should be 24
    And the response body at "data[0].profitRatePercent" should be 27
    And the response body at "data[0].earlyClosureFeePercent" should be 0
    And the response body at "data[0].adminFeePercent" should be 0.5
    And the response body at "data[0].minAmount" should be 4000
    And the response body at "data[0].maxAmount" should be 30000

  @story-US009 @priority-high
  Scenario: Cash Finance has correct product parameters
    When I GET "/api/v1/products?type=Cash"
    Then the response status should be 200
    And the response body at "data[0].name" should be "Cash Finance"
    And the response body at "data[0].type" should be "Cash"
    And the response body at "data[0].minAmount" should be 5000
    And the response body at "data[0].maxAmount" should be 250000
    And the response body at "data[0].minTenureMonths" should be 3
    And the response body at "data[0].maxTenureMonths" should be 60
    And the response body at "data[0].profitRatePercent" should be 20
    And the response body at "data[0].earlyClosureFeePercent" should be 1
    And the response body at "data[0].adminFeePercent" should be 1.5

  @story-US009 @priority-medium
  Scenario: Combo Finance has correct product parameters
    When I GET "/api/v1/products?type=Combo"
    Then the response status should be 200
    And the response body at "data[0].name" should contain "Combo"
    And the response body at "data[0].type" should be "Combo"

  @story-US010 @priority-high
  Scenario: Get product by ID
    Given I know the product ID for "BridgeNow Finance"
    When I GET "/api/v1/products/${productId}"
    Then the response status should be 200
    And the response body at "data.name" should be "BridgeNow Finance"
    And the response body at "data.id" should exist

  @story-US010 @priority-medium
  @story-US012
  Scenario: Product not found returns 404
    When I GET "/api/v1/products/00000000-0000-0000-0000-000000000000"
    Then the response status should be 404
    And the response body should be RFC 7807 compliant
    And the response body at "type" should be "not-found"

  @story-US010 @priority-medium
  Scenario Outline: Filter products by type
    When I GET "/api/v1/products?type=<type>"
    Then the response status should be 200
    And all products in response should have type "<type>"

    Examples:
      | type      |
      | BridgeNow |
      | Cash      |
      | Combo     |

  @story-US011 @priority-high
  Scenario: BridgeNow landing page data includes key selling point
    When I GET "/api/v1/products?type=BridgeNow"
    Then the response status should be 200
    And the response body at "data[0].keySellingPoint" should be "No Early Closure Charges"
    And the response body at "data[0].description" should be "Easy Salary Advance for your immediate needs"
