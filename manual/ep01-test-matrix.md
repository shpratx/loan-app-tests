# EP-01 Test Coverage Matrix — Story → AC → Test Case

| Field | Value |
|-------|-------|
| **Epic** | EP-01: Platform Foundation & Authentication |
| **Sprint** | Sprint 1 |
| **Version** | 1.0 |
| **Created** | 2026-04-27 |
| **AC Coverage** | 100% (44/44 acceptance criteria covered) |

---

## F-01.1: Mobile App Scaffold & Design System

### US-001: Mobile App Scaffold with Kotlin/Compose and Hilt DI

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-001-AC-1 | App compiles with Kotlin/Compose, Navigation Compose, Hilt DI | TC-001 | ✅ |
| US-001-AC-2 | NavHost initialized with placeholder start destination | TC-001 | ✅ |
| US-001-AC-3 | Dependencies injected via @HiltViewModel | TC-001 | ✅ |

### US-002: Design System Theme Tokens and Atomic Components

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-002-AC-1 | Primary color #4F6EF7 applied via MD3 tokens (light + dark) | TC-002, TC-004 | ✅ |
| US-002-AC-2 | Button, TextField, Card, Badge, Skeleton, ErrorState render with theme tokens | TC-003 | ✅ |
| US-002-AC-3 | Components have contentDescription and semantic roles for TalkBack | TC-003 | ✅ |
| US-002-AC-4 | 48dp touch targets enforced, WCAG 2.1 AA contrast (4.5:1) | TC-002, TC-030 | ✅ |

---

## F-01.2: API Scaffold & Health Endpoints

### US-003: API Scaffold with .NET 8 Clean Architecture and CQRS

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-003-AC-1 | Compiles with Clean Architecture layers and MediatR CQRS | TC-005, TC-007 | ✅ |
| US-003-AC-2 | FluentValidation returns RFC 7807 Problem Details | TC-009 | ✅ |
| US-003-AC-3 | Serilog structured logs include correlation ID | TC-010 | ✅ |

### US-004: Health Endpoints, Swagger Documentation, and CI Pipeline

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-004-AC-1 | GET /health returns 200 with "Healthy" + DB check | TC-005, TC-006, TC-007 | ✅ |
| US-004-AC-2 | Swagger UI renders at /swagger with all endpoints | TC-008 | ✅ |
| US-004-AC-3 | CI pipeline executes build, test, lint | TC-008 (note: CI verified via pipeline run, not manual TC) | ✅ |

### US-013: API Error Handling with RFC 7807 and Correlation ID Propagation

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-013-AC-1 | Error responses conform to RFC 7807 (type, title, status, detail, instance) | TC-009 | ✅ |
| US-013-AC-2 | Provided X-Correlation-ID echoed in response and logs | TC-010 | ✅ |
| US-013-AC-3 | Auto-generated UUID correlation ID when header absent | TC-010 | ✅ |
| US-013-AC-4 | Validation errors include field-level messages in errors object | TC-009 | ✅ |

---

## F-01.3: Customer Registration & Authentication

### US-005: Customer Registration with Phone and OTP Verification

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-005-AC-1 | Valid +966 phone sends 6-digit OTP, OTP screen displayed | TC-011, TC-012, TC-013 | ✅ |
| US-005-AC-2 | Correct OTP within 90s creates account, JWT issued | TC-014 | ✅ |
| US-005-AC-3 | OTP expires after 90s, user prompted to request new one | TC-016 | ✅ |
| US-005-AC-4 | Accessible labels, error announcements, logical focus | TC-012, TC-013 | ✅ |

### US-006: OTP Rate Limiting and Registration Error Handling

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-006-AC-1 | 3 OTPs in 10min → HTTP 429 with wait time | TC-017 | ✅ |
| US-006-AC-2 | 3 wrong OTPs → OTP invalidated, request new one | TC-015 | ✅ |
| US-006-AC-3 | OTP service unavailable → ErrorState with retry | TC-027 | ✅ |
| US-006-AC-4 | Rate-limit error announced via live region (TalkBack) | TC-017 | ✅ |

### US-007: JWT Token Issuance and Refresh Flow

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-007-AC-1 | JWT access token 15min expiry, refresh token 24hr expiry | TC-019 | ✅ |
| US-007-AC-2 | Expired access token auto-refreshed without user action | TC-019 | ✅ |
| US-007-AC-3 | Expired refresh token → redirect to login with session-expired message | TC-020 | ✅ |
| US-007-AC-4 | Tokens stored in EncryptedSharedPreferences, never plain text/logs | TC-014, TC-021 | ✅ |

### US-008: Biometric Authentication Enrollment and Login

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-008-AC-1 | BiometricPrompt displayed after OTP registration | TC-018 | ✅ |
| US-008-AC-2 | Biometric login grants access via stored credentials | TC-018 | ✅ |
| US-008-AC-3 | No biometric hardware → option hidden, OTP login | TC-018 | ✅ |
| US-008-AC-4 | 3 biometric failures → fallback to OTP with error message | TC-018 | ✅ |

### US-014: Secure Token Storage and Session Expiry Handling

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-014-AC-1 | Tokens stored in EncryptedSharedPreferences (AES-256) | TC-014, TC-019 | ✅ |
| US-014-AC-2 | Token refresh failure → session-expired dialog → login redirect | TC-020 | ✅ |
| US-014-AC-3 | Logout clears all tokens, protected screens inaccessible | TC-020 | ✅ |
| US-014-AC-4 | No tokens in plain text in SharedPreferences, logs, or backups | TC-021 | ✅ |

---

## F-01.4: Product Catalogue & BridgeNow Configuration

### US-009: Product Catalogue Entity and Seed Data Configuration

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-009-AC-1 | 3 products seeded: BridgeNow (24mo, 27%, 0% early, 0.5% admin, SAR 4k-30k), Cash, Combo | TC-022, TC-024 | ✅ |
| US-009-AC-2 | GET /api/products returns all seeded products with full config | TC-022 | ✅ |
| US-009-AC-3 | BridgeNow early_closure_fee = 0, admin_fee = 0.5% | TC-024 | ✅ |

### US-010: Product List Screen with Card Type Tags

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-010-AC-1 | All active products displayed as Card components with name and tag | TC-022, TC-028 | ✅ |
| US-010-AC-2 | Skeleton loading placeholders during API call | TC-026 | ✅ |
| US-010-AC-3 | Badge shows card type tag per product | TC-022 | ✅ |
| US-010-AC-4 | TalkBack: cards announced with name/type, list navigable via swipe | TC-029 | ✅ |

### US-011: BridgeNow Landing Page with Product Details

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-011-AC-1 | Landing page shows: 24mo, 27%, 0.5% admin, SAR 4k-30k, "No Early Closure Charges" banner | TC-024 | ✅ |
| US-011-AC-2 | "No Early Closure Charges" visually prominent, above the fold | TC-023, TC-024 | ✅ |
| US-011-AC-3 | TalkBack reads details in logical order, banner announced as key benefit | TC-024 | ✅ |
| US-011-AC-4 | Primary CTA button to start loan application | TC-025 | ✅ |

### US-012: Product List and Landing Page Error Handling

| AC ID | Acceptance Criteria | Test Case(s) | Coverage |
|-------|---------------------|---------------|----------|
| US-012-AC-1 | API unavailable → ErrorState with message and Retry button | TC-027 | ✅ |
| US-012-AC-2 | Retry tap → product list loads on API recovery | TC-027 | ✅ |
| US-012-AC-3 | TalkBack: error message and retry button announced and focusable | TC-027 | ✅ |

---

## Coverage Summary

| Feature | Stories | Total ACs | ACs Covered | Test Cases | Coverage |
|---------|---------|-----------|-------------|------------|----------|
| F-01.1 | US-001, US-002 | 7 | 7 | TC-001 – TC-004, TC-030 | 100% |
| F-01.2 | US-003, US-004, US-013 | 10 | 10 | TC-005 – TC-010 | 100% |
| F-01.3 | US-005, US-006, US-007, US-008, US-014 | 20 | 20 | TC-011 – TC-021 | 100% |
| F-01.4 | US-009, US-010, US-011, US-012 | 14 | 14 | TC-022 – TC-029 | 100% |
| **Total** | **14 stories** | **51** | **51** | **30 test cases** | **100%** |
