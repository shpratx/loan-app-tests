# EP-01 Automated Integration Tests

## Coverage Notes
- **US-001, US-002, US-003** (scaffold stories): Verified implicitly — if tests run, scaffolds work.
  These are infrastructure stories not testable via API integration tests.
- **US-004 to US-014**: Explicitly covered by feature file scenarios with @story-USXXX tags.
- **US-012** (error handling): Covered by api-standards.feature and products-catalogue.feature (404).

## Run
```bash
npm install
npm test
```

## Regression
All scenarios tagged @regression run on every deployment.
@smoke scenarios run on every dev build.
