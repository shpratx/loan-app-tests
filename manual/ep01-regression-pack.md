# EP-01 Regression Pack — Sprint 1

| Field | Value |
|-------|-------|
| **Epic** | EP-01: Platform Foundation & Authentication |
| **Sprint** | Sprint 1 |
| **Version** | 1.0 |
| **Created** | 2026-04-27 |
| **Total Regression Cases** | 30 |
| **Estimated Execution Time** | ~4 hours (1 tester) |

All test cases in EP-01 are tagged `@regression`. The execution priority order below ensures critical paths are validated first, followed by supporting functionality.

---

## Execution Priority Order

### Priority 1 — Critical Path (Execute First)

These test cases cover core authentication, API health, and primary product flows. Failures here block all other testing.

| Order | Test Case | Summary | Priority | Feature | Est. Time |
|-------|-----------|---------|----------|---------|-----------|
| 1 | TC-005 | GET /health returns Healthy (auth-service) | Critical | F-01.2 | 3 min |
| 2 | TC-007 | GET /health for products-service | Critical | F-01.2 | 3 min |
| 3 | TC-009 | RFC 7807 error format on invalid request | Critical | F-01.2 | 5 min |
| 4 | TC-001 | App launches with Tasheel Finance branding | Critical | F-01.1 | 5 min |
| 5 | TC-011 | Registration with valid Saudi phone sends OTP | Critical | F-01.3 | 5 min |
| 6 | TC-014 | Correct OTP navigates to Product List | Critical | F-01.3 | 5 min |
| 7 | TC-015 | Wrong OTP shows attempts remaining | Critical | F-01.3 | 8 min |
| 8 | TC-016 | Expired OTP shows "Code expired" | Critical | F-01.3 | 5 min |
| 9 | TC-017 | Rate limit after 3 OTPs in 10 minutes | Critical | F-01.3 | 15 min |
| 10 | TC-019 | JWT token refresh (silent) | Critical | F-01.3 | 10 min |
| 11 | TC-020 | Session expiry redirects to login | Critical | F-01.3 | 8 min |
| 12 | TC-022 | Product List shows 3 products (BridgeNow first) | Critical | F-01.4 | 5 min |
| 13 | TC-024 | BridgeNow Landing shows all product params | Critical | F-01.4 | 8 min |

**Subtotal: 13 cases, ~85 min**

---

### Priority 2 — High (Execute Second)

These test cases cover important supporting features: validation, error handling, biometrics, documentation, and navigation.

| Order | Test Case | Summary | Priority | Feature | Est. Time |
|-------|-----------|---------|----------|---------|-----------|
| 14 | TC-002 | Design system tokens (color, spacing, touch targets) | High | F-01.1 | 10 min |
| 15 | TC-003 | All atom components render correctly | High | F-01.1 | 15 min |
| 16 | TC-006 | GET /health/ready dependency checks (auth-service) | High | F-01.2 | 5 min |
| 17 | TC-008 | Swagger UI accessible at /swagger | High | F-01.2 | 5 min |
| 18 | TC-010 | X-Correlation-Id auto-generated and echoed | High | F-01.2 | 8 min |
| 19 | TC-012 | Invalid phone format shows inline error | High | F-01.3 | 5 min |
| 20 | TC-013 | OTP screen shows masked phone and 6-digit input | High | F-01.3 | 5 min |
| 21 | TC-018 | Biometric login (if enrolled) | High | F-01.3 | 10 min |
| 22 | TC-021 | FLAG_SECURE on Login and OTP screens | High | F-01.3 | 8 min |
| 23 | TC-023 | BridgeNow card shows "No Early Closure Charges" badge | High | F-01.4 | 3 min |
| 24 | TC-025 | "Apply Now" button navigates to Sprint 2 placeholder | High | F-01.4 | 3 min |
| 25 | TC-027 | Error state with retry on API failure | High | F-01.4 | 8 min |
| 26 | TC-028 | Bottom navigation (Home/Products/Profile) | High | F-01.4 | 5 min |

**Subtotal: 13 cases, ~90 min**

---

### Priority 3 — Medium (Execute Last)

These test cases cover theme variants, accessibility scanning, and loading states. Important but non-blocking.

| Order | Test Case | Summary | Priority | Feature | Est. Time |
|-------|-----------|---------|----------|---------|-----------|
| 27 | TC-004 | Light and dark theme support | Medium | F-01.1 | 10 min |
| 28 | TC-026 | Loading skeleton while products load | Medium | F-01.4 | 8 min |
| 29 | TC-029 | TalkBack navigation order on Product List | Medium | F-01.4 | 10 min |
| 30 | TC-030 | 48dp touch targets on all interactive elements | Medium | F-01.4 | 10 min |

**Subtotal: 4 cases, ~38 min**

---

## Regression Execution Summary

| Priority | Count | Est. Time | Cumulative |
|----------|-------|-----------|------------|
| Critical | 13 | ~85 min | 85 min |
| High | 13 | ~90 min | 175 min |
| Medium | 4 | ~38 min | 213 min |
| **Total** | **30** | **~3.5 hrs** | — |

## Quick Smoke Test (Top 5)

For rapid validation (e.g., hotfix verification), execute these 5 cases in order:

| Order | Test Case | Summary | Time |
|-------|-----------|---------|------|
| 1 | TC-005 | API health check (auth-service) | 3 min |
| 2 | TC-001 | App launches with branding | 5 min |
| 3 | TC-011 | Registration sends OTP | 5 min |
| 4 | TC-014 | Correct OTP → Product List | 5 min |
| 5 | TC-022 | Product List shows 3 products | 5 min |

**Smoke test total: ~23 min**

---

## Labels Reference

All test cases carry the following labels:
- `@regression` — included in regression pack
- `@sprint1` — Sprint 1 scope
- `@EP-01` — Epic 01 scope
- `@F-01.X` — Feature-specific label (F-01.1, F-01.2, F-01.3, F-01.4)

## Environment Requirements

| Requirement | Details |
|-------------|---------|
| **Device** | Pixel 7 emulator (API 33) + physical device with biometrics |
| **Backend** | Test environment with auth-service and products-service deployed |
| **Database** | PostgreSQL seeded with 3 products |
| **Tools** | Postman, Android Studio Layout Inspector, Accessibility Scanner, Charles Proxy |
| **TalkBack** | Enabled on test device for accessibility test cases |
