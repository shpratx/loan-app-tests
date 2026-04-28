# EP-01 Manual Test Cases — BridgeNow Finance (Sprint 1)

| Field | Value |
|-------|-------|
| **Epic** | EP-01: Platform Foundation & Authentication |
| **Sprint** | Sprint 1 |
| **Version** | 1.0 |
| **Created** | 2026-04-27 |
| **Format** | XRay-compatible |
| **Stories Covered** | US-001 through US-014 |
| **Total Test Cases** | 30 |

---

## Synthetic Test Personas

| Persona ID | Name | Phone | Role | Notes |
|------------|------|-------|------|-------|
| P-001 | Fahad Al-Rashid | +966501234567 | New applicant | First-time registration |
| P-002 | Noura Al-Qahtani | +966559876543 | Returning user | Biometric enrolled |
| P-003 | Omar Al-Dosari | +966541112233 | Rate-limited user | Triggers OTP rate limit |
| P-004 | Sara Al-Harbi | +966570004455 | Accessibility tester | Uses TalkBack |
| P-005 | Khalid Al-Mutairi | +966588887777 | Expired session user | Token refresh scenarios |

---

## F-01.1: Mobile App Scaffold & Design System

### TC-001: Verify app launches with Tasheel Finance branding

| Field | Value |
|-------|-------|
| **Summary** | Verify the app launches successfully displaying Tasheel Finance branding elements (logo, app name, splash screen) |
| **Priority** | Critical |
| **Component** | Mobile App / Scaffold |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.1` |
| **Story** | US-001 |
| **AC Covered** | US-001-AC-1, US-001-AC-2 |

**Preconditions:**
- Android device/emulator with API 26+ configured
- App APK installed from latest Sprint 1 build
- Device connected to test network

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Install the app on the test device | Latest Sprint 1 APK | App installs without errors |
| 2 | Tap the app icon to launch | — | Splash screen displays with Tasheel Finance logo and branding colors |
| 3 | Wait for app initialization | — | App navigates to the start destination (Login screen) within 3 seconds |
| 4 | Verify the app bar / header branding | — | Tasheel Finance name/logo visible in the app header |

**Test Data:** Device: Pixel 7 emulator, API 33

**Postconditions:**
- App is running on the start destination screen
- No crash logs in Logcat

---

### TC-002: Verify design system tokens (primary #4F6EF7, spacing 4dp grid, 48dp touch targets)

| Field | Value |
|-------|-------|
| **Summary** | Verify Material Design 3 theme tokens are correctly applied: primary color #4F6EF7, 4dp spacing grid, and minimum 48dp touch targets |
| **Priority** | High |
| **Component** | Mobile App / Design System |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.1` |
| **Story** | US-002 |
| **AC Covered** | US-002-AC-1, US-002-AC-4 |

**Preconditions:**
- App installed and launched
- Layout Inspector / UI Automator available
- Device in light mode

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Open any screen with a primary-colored element (e.g., Button) | — | Primary color renders as #4F6EF7 (verified via Layout Inspector or screenshot pixel check) |
| 2 | Inspect spacing between UI elements using Layout Inspector | — | All spacing values are multiples of 4dp (4, 8, 12, 16, 24, 32…) |
| 3 | Measure touch target size of a Button component | — | Touch target is at minimum 48dp × 48dp |
| 4 | Measure touch target size of a TextField component | — | Touch target height is at minimum 48dp |
| 5 | Verify color contrast ratio of primary text on background | — | Contrast ratio meets WCAG 2.1 AA (≥ 4.5:1 for normal text) |

**Test Data:** Use Android Studio Layout Inspector on Pixel 7 emulator

**Postconditions:**
- All token values match the design system specification

---

### TC-003: Verify all atom components render correctly (Button, TextField, Card, Badge, Skeleton, ErrorState)

| Field | Value |
|-------|-------|
| **Summary** | Verify all six atomic design system components render correctly with theme tokens and have proper accessibility semantics |
| **Priority** | High |
| **Component** | Mobile App / Design System |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.1` |
| **Story** | US-002 |
| **AC Covered** | US-002-AC-2, US-002-AC-3 |

**Preconditions:**
- App installed and launched
- TalkBack enabled for accessibility verification
- Navigate to a screen exercising each component (or component preview/catalog screen)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Locate a Button component on screen | — | Button renders with primary color fill, correct typography, and rounded corners per theme |
| 2 | Activate TalkBack and focus on the Button | — | TalkBack announces the button label and role ("Button") |
| 3 | Locate a TextField component | — | TextField renders with outlined style, label, and placeholder per theme |
| 4 | Focus TextField with TalkBack | — | TalkBack announces the field label and "Edit box" role |
| 5 | Locate a Card component | — | Card renders with elevation, rounded corners, and correct background per theme |
| 6 | Locate a Badge component | — | Badge renders with correct background color, text, and pill shape |
| 7 | Trigger a loading state to display Skeleton | — | Skeleton placeholder renders with shimmer animation in place of content |
| 8 | Trigger an error state to display ErrorState | — | ErrorState shows error icon, descriptive message, and Retry button |
| 9 | Focus ErrorState with TalkBack | — | TalkBack announces error message and Retry button is focusable |

**Test Data:** Navigate through Login → OTP → Product List to exercise all components

**Postconditions:**
- All six atom components verified for visual rendering and accessibility

---

### TC-004: Verify light and dark theme support

| Field | Value |
|-------|-------|
| **Summary** | Verify the app correctly applies Material Design 3 theme tokens in both light and dark modes |
| **Priority** | Medium |
| **Component** | Mobile App / Design System |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.1` |
| **Story** | US-002 |
| **AC Covered** | US-002-AC-1 |

**Preconditions:**
- App installed and launched
- Device supports light/dark mode toggle (Settings → Display)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Set device to Light mode | Settings → Display → Light | App renders with light theme colors; primary #4F6EF7 applied |
| 2 | Navigate through Login, OTP, and Product List screens | — | All screens use light theme backgrounds, text colors, and component styles |
| 3 | Switch device to Dark mode | Settings → Display → Dark | App immediately switches to dark theme |
| 4 | Verify primary color in dark mode | — | Primary color #4F6EF7 is applied in dark mode theme tokens |
| 5 | Verify text readability in dark mode | — | Text contrast meets WCAG 2.1 AA (≥ 4.5:1) against dark backgrounds |
| 6 | Verify all atom components in dark mode | — | Button, TextField, Card, Badge, Skeleton, ErrorState render correctly with dark theme |

**Test Data:** Pixel 7 emulator, API 33

**Postconditions:**
- App displays correctly in both light and dark modes without visual artifacts


---

## F-01.2: API Scaffold & Health

### TC-005: Verify GET /health returns Healthy for auth-service

| Field | Value |
|-------|-------|
| **Summary** | Verify the auth-service health endpoint returns HTTP 200 with status "Healthy" including database connectivity check |
| **Priority** | Critical |
| **Component** | Backend / auth-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.2` |
| **Story** | US-004 |
| **AC Covered** | US-004-AC-1 |

**Preconditions:**
- auth-service deployed to test environment
- Database (PostgreSQL) is running and accessible
- API base URL configured (e.g., `https://api-test.tasheel.sa`)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Send GET request to auth-service health endpoint | `GET /health` | HTTP 200 OK returned |
| 2 | Inspect response body | — | JSON body contains `"status": "Healthy"` |
| 3 | Verify database check in response | — | Response includes database connectivity check with status "Healthy" |
| 4 | Stop the database and resend GET /health | — | HTTP 503 returned with `"status": "Unhealthy"` and database check shows failure |

**Test Data:** Use Postman or curl against test environment

**Postconditions:**
- Health endpoint remains accessible; restart database if stopped in step 4

---

### TC-006: Verify GET /health/ready returns dependency checks for auth-service

| Field | Value |
|-------|-------|
| **Summary** | Verify the auth-service readiness endpoint returns detailed dependency health checks |
| **Priority** | High |
| **Component** | Backend / auth-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.2` |
| **Story** | US-004 |
| **AC Covered** | US-004-AC-1 |

**Preconditions:**
- auth-service deployed to test environment
- All dependencies (database, OTP provider) accessible

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Send GET request to readiness endpoint | `GET /health/ready` | HTTP 200 OK returned |
| 2 | Inspect response body for dependency list | — | Response lists each dependency (database, cache) with individual status |
| 3 | Verify all dependencies show "Healthy" | — | Each dependency entry has `"status": "Healthy"` |

**Test Data:** Use Postman or curl against test environment

**Postconditions:**
- Readiness endpoint confirms all dependencies are healthy

---

### TC-007: Verify GET /health for products-service

| Field | Value |
|-------|-------|
| **Summary** | Verify the products-service health endpoint returns HTTP 200 with status "Healthy" |
| **Priority** | Critical |
| **Component** | Backend / products-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.2` |
| **Story** | US-004 |
| **AC Covered** | US-004-AC-1 |

**Preconditions:**
- products-service deployed to test environment
- Database is running and seeded with product data

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Send GET request to products-service health endpoint | `GET /health` | HTTP 200 OK returned |
| 2 | Inspect response body | — | JSON body contains `"status": "Healthy"` |
| 3 | Verify database connectivity check | — | Response includes database check with status "Healthy" |

**Test Data:** Use Postman or curl against test environment

**Postconditions:**
- products-service health endpoint is confirmed operational

---

### TC-008: Verify Swagger UI accessible at /swagger

| Field | Value |
|-------|-------|
| **Summary** | Verify Swagger UI renders at /swagger with all available API endpoints documented |
| **Priority** | High |
| **Component** | Backend / API Documentation |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.2` |
| **Story** | US-004 |
| **AC Covered** | US-004-AC-2 |

**Preconditions:**
- API services deployed to test environment
- Browser available for UI verification

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Open browser and navigate to Swagger URL | `https://api-test.tasheel.sa/swagger` | Swagger UI page loads without errors |
| 2 | Verify API endpoints are listed | — | All available endpoints (health, auth, products) are documented |
| 3 | Expand an endpoint (e.g., POST /api/auth/register) | — | Request/response schemas, parameters, and example payloads are displayed |
| 4 | Execute a test request via Swagger "Try it out" | `GET /health` | Request executes and response is displayed inline |

**Test Data:** Browser: Chrome latest

**Postconditions:**
- Swagger UI is accessible and functional

---

### TC-009: Verify RFC 7807 error format on invalid request

| Field | Value |
|-------|-------|
| **Summary** | Verify all API error responses conform to RFC 7807 Problem Details format with field-level validation errors |
| **Priority** | Critical |
| **Component** | Backend / Error Handling |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.2` |
| **Story** | US-013 |
| **AC Covered** | US-013-AC-1, US-013-AC-4 |

**Preconditions:**
- auth-service deployed to test environment
- Postman or equivalent HTTP client available

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Send POST /api/auth/register with empty body | `{}` | HTTP 400 returned |
| 2 | Inspect response Content-Type header | — | `application/problem+json` |
| 3 | Verify RFC 7807 required fields | — | Response contains `type`, `title`, `status`, `detail`, and `instance` fields |
| 4 | Verify `status` field matches HTTP status | — | `"status": 400` |
| 5 | Verify field-level validation errors | — | Response contains `errors` object with field names (e.g., `"phone_number"`) and validation messages |
| 6 | Send POST /api/auth/register with invalid phone format | `{"phone_number": "123"}` | HTTP 400 with RFC 7807 format and `errors.phone_number` validation message |

**Test Data:** Invalid payloads as specified in steps

**Postconditions:**
- Error responses consistently follow RFC 7807 format

---

### TC-010: Verify X-Correlation-Id auto-generated and echoed

| Field | Value |
|-------|-------|
| **Summary** | Verify X-Correlation-ID header is echoed when provided and auto-generated when absent |
| **Priority** | High |
| **Component** | Backend / Middleware |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.2` |
| **Story** | US-013 |
| **AC Covered** | US-013-AC-2, US-013-AC-3 |

**Preconditions:**
- API service deployed to test environment
- Postman or curl available

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Send GET /health with X-Correlation-ID header | Header: `X-Correlation-ID: test-corr-001` | Response includes header `X-Correlation-ID: test-corr-001` (same value echoed) |
| 2 | Verify correlation ID in application logs | — | Log entries for this request contain `correlation_id: test-corr-001` |
| 3 | Send GET /health without X-Correlation-ID header | No custom headers | Response includes `X-Correlation-ID` header with an auto-generated UUID value |
| 4 | Verify auto-generated ID format | — | Value is a valid UUID (e.g., `550e8400-e29b-41d4-a716-446655440000`) |
| 5 | Verify auto-generated ID in logs | — | Log entries contain the same auto-generated correlation ID |

**Test Data:** Custom header value: `test-corr-001`

**Postconditions:**
- Correlation ID propagation verified for both provided and auto-generated scenarios


---

## F-01.3: Customer Registration & Authentication

### TC-011: Verify registration with valid Saudi phone (+966) sends OTP

| Field | Value |
|-------|-------|
| **Summary** | Verify a new user can register with a valid Saudi phone number (+966XXXXXXXXX) and receive a 6-digit OTP |
| **Priority** | Critical |
| **Component** | Mobile App / Registration, Backend / auth-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-005 |
| **AC Covered** | US-005-AC-1 |

**Preconditions:**
- App installed on test device
- User P-001 (Fahad Al-Rashid) phone number not previously registered
- OTP service (mock/sandbox) configured in test environment

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Launch the app and navigate to Registration screen | — | Registration screen displays with phone number input field |
| 2 | Enter a valid Saudi phone number | `+966501234567` (P-001) | Phone number accepted; no inline validation errors |
| 3 | Tap "Send OTP" / "Register" button | — | Loading indicator appears briefly |
| 4 | Verify OTP screen is displayed | — | OTP input screen appears with 6-digit code entry fields |
| 5 | Verify OTP was sent (check mock OTP service logs) | — | 6-digit OTP generated and dispatched to +966501234567 |

**Test Data:** Persona P-001: Fahad Al-Rashid, +966501234567

**Postconditions:**
- OTP is pending verification for the given phone number
- User record created in pending state

---

### TC-012: Verify invalid phone format shows inline error

| Field | Value |
|-------|-------|
| **Summary** | Verify inline validation error is displayed when user enters an invalid phone number format |
| **Priority** | High |
| **Component** | Mobile App / Registration |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-005 |
| **AC Covered** | US-005-AC-1, US-005-AC-4 |

**Preconditions:**
- App launched on Registration screen

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Enter a phone number without country code | `0501234567` | Inline error: "Please enter a valid Saudi phone number starting with +966" |
| 2 | Enter a phone number with wrong country code | `+1501234567` | Inline error displayed |
| 3 | Enter a phone number that is too short | `+96650` | Inline error displayed |
| 4 | Enter a phone number with letters | `+966ABCDEFGH` | Inline error displayed |
| 5 | Enable TalkBack and repeat step 1 | `0501234567` | Error message is announced by TalkBack via live region |
| 6 | Verify "Send OTP" button state | — | Button remains disabled or shows error on tap; no API call made |

**Test Data:** Various invalid phone formats as listed in steps

**Postconditions:**
- No OTP sent; no user record created

---

### TC-013: Verify OTP screen shows masked phone and 6-digit input

| Field | Value |
|-------|-------|
| **Summary** | Verify OTP verification screen displays masked phone number and provides 6-digit code input |
| **Priority** | High |
| **Component** | Mobile App / OTP Verification |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-005 |
| **AC Covered** | US-005-AC-1, US-005-AC-4 |

**Preconditions:**
- User P-001 has submitted a valid phone number and OTP has been sent
- OTP screen is displayed

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify masked phone number is displayed | — | Phone shown as `+966 5XX XXX 567` (partially masked) |
| 2 | Verify OTP input field configuration | — | 6 individual digit input boxes displayed |
| 3 | Verify keyboard type | — | Numeric keyboard is presented automatically |
| 4 | Verify countdown timer is displayed | — | Timer shows remaining seconds (starting from 90s) |
| 5 | Enable TalkBack and navigate OTP screen | — | Masked phone number, OTP input fields, and timer are announced in logical order |

**Test Data:** Persona P-001 phone: +966501234567

**Postconditions:**
- OTP screen is ready for code entry

---

### TC-014: Verify correct OTP navigates to Product List

| Field | Value |
|-------|-------|
| **Summary** | Verify entering the correct 6-digit OTP within 90 seconds creates the account and navigates to Product List |
| **Priority** | Critical |
| **Component** | Mobile App / OTP Verification, Backend / auth-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-005 |
| **AC Covered** | US-005-AC-2 |

**Preconditions:**
- User P-001 is on the OTP screen
- Valid OTP has been sent (retrieve from mock OTP service)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Retrieve the OTP from mock service | — | 6-digit code obtained (e.g., `123456`) |
| 2 | Enter the correct OTP within 90 seconds | `123456` | OTP accepted; loading indicator shown briefly |
| 3 | Verify navigation to Product List screen | — | Product List screen is displayed with product cards |
| 4 | Verify JWT tokens are issued (inspect network/storage) | — | Access token (15min expiry) and refresh token (24hr expiry) stored in EncryptedSharedPreferences |
| 5 | Verify user account created in backend | — | User record exists in database with verified phone number |

**Test Data:** Persona P-001, OTP from mock service

**Postconditions:**
- User is authenticated and on the Product List screen
- JWT token pair stored securely on device

---

### TC-015: Verify wrong OTP shows 'X attempts remaining'

| Field | Value |
|-------|-------|
| **Summary** | Verify entering an incorrect OTP displays remaining attempts and invalidates after max failures |
| **Priority** | Critical |
| **Component** | Mobile App / OTP Verification, Backend / auth-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-006 |
| **AC Covered** | US-006-AC-2 |

**Preconditions:**
- User P-003 is on the OTP screen with a valid OTP pending

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Enter an incorrect OTP (attempt 1) | `000001` | Error message: "Incorrect code. 2 attempts remaining" |
| 2 | Enter an incorrect OTP (attempt 2) | `000002` | Error message: "Incorrect code. 1 attempt remaining" |
| 3 | Enter an incorrect OTP (attempt 3) | `000003` | Error message: "Too many incorrect attempts. Please request a new code" |
| 4 | Verify OTP is invalidated | — | Original OTP no longer accepted even if entered correctly |
| 5 | Verify "Resend OTP" option is available | — | User can request a new OTP |
| 6 | Enable TalkBack and repeat step 1 | `000001` | Error message with remaining attempts is announced via live region |

**Test Data:** Persona P-003: Omar Al-Dosari, incorrect OTPs: 000001, 000002, 000003

**Postconditions:**
- Original OTP invalidated; user must request a new one

---

### TC-016: Verify expired OTP shows 'Code expired'

| Field | Value |
|-------|-------|
| **Summary** | Verify that an OTP entered after 90 seconds shows an expiry message |
| **Priority** | Critical |
| **Component** | Mobile App / OTP Verification, Backend / auth-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-005 |
| **AC Covered** | US-005-AC-3 |

**Preconditions:**
- User P-001 is on the OTP screen with a valid OTP pending
- Timer is visible counting down from 90 seconds

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Wait for the 90-second countdown to reach 0 | — | Timer displays "00:00" or "Expired" |
| 2 | Enter the originally sent OTP | Original 6-digit code | Error message: "Code expired. Please request a new one" |
| 3 | Verify "Resend OTP" button is enabled | — | "Resend" button is active and tappable |
| 4 | Tap "Resend OTP" | — | New OTP is sent; timer resets to 90 seconds |

**Test Data:** Persona P-001, wait 90+ seconds before entry

**Postconditions:**
- Expired OTP is invalidated; new OTP can be requested


---

### TC-017: Verify rate limit after 3 OTPs in 10 minutes

| Field | Value |
|-------|-------|
| **Summary** | Verify the system enforces rate limiting after 3 OTP requests within a 10-minute window |
| **Priority** | Critical |
| **Component** | Backend / auth-service, Mobile App / Registration |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-006 |
| **AC Covered** | US-006-AC-1, US-006-AC-4 |

**Preconditions:**
- User P-003 (Omar Al-Dosari) has not requested any OTPs in the last 10 minutes
- App on Registration screen

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Submit registration with valid phone (OTP request 1) | `+966541112233` (P-003) | OTP sent successfully; OTP screen displayed |
| 2 | Tap "Resend OTP" (OTP request 2) | — | New OTP sent successfully |
| 3 | Tap "Resend OTP" (OTP request 3) | — | New OTP sent successfully |
| 4 | Tap "Resend OTP" (OTP request 4) | — | HTTP 429 returned; app displays "Too many requests. Please wait X minutes before trying again" |
| 5 | Verify the wait time is displayed | — | Message includes remaining minutes until next allowed request |
| 6 | Enable TalkBack and trigger rate limit | — | Rate limit error message is announced via live region |
| 7 | Wait for rate limit window to expire and retry | Wait 10 minutes | OTP request succeeds |

**Test Data:** Persona P-003: Omar Al-Dosari, +966541112233

**Postconditions:**
- Rate limit counter resets after the 10-minute window

---

### TC-018: Verify biometric login (if enrolled)

| Field | Value |
|-------|-------|
| **Summary** | Verify a user with enrolled biometrics can log in via fingerprint/face without OTP |
| **Priority** | High |
| **Component** | Mobile App / Authentication |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-008 |
| **AC Covered** | US-008-AC-1, US-008-AC-2, US-008-AC-3, US-008-AC-4 |

**Preconditions:**
- User P-002 (Noura Al-Qahtani) has completed registration and enrolled biometrics
- Device has fingerprint/face biometric hardware and at least one biometric registered
- App is closed (cold start scenario)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Launch the app | — | BiometricPrompt dialog appears with device-supported biometric options |
| 2 | Authenticate with enrolled biometric (fingerprint/face) | Valid biometric | Authentication succeeds; user navigated to Product List screen |
| 3 | Verify JWT tokens are refreshed/valid | — | Valid access token present in EncryptedSharedPreferences |
| 4 | Force close app and relaunch on a device without biometric hardware | — | Biometric option is hidden; OTP login screen displayed instead |
| 5 | Launch app on biometric device and fail biometric 3 times | Invalid fingerprint ×3 | App falls back to OTP login with error message "Biometric authentication failed. Please log in with OTP" |
| 6 | Verify fallback error is accessible | — | TalkBack announces the fallback error message |

**Test Data:** Persona P-002: Noura Al-Qahtani, +966559876543, biometric enrolled

**Postconditions:**
- User authenticated via biometric or gracefully fallen back to OTP

---

### TC-019: Verify JWT token refresh (silent, no user action)

| Field | Value |
|-------|-------|
| **Summary** | Verify the app silently refreshes an expired access token using the refresh token without user intervention |
| **Priority** | Critical |
| **Component** | Mobile App / Auth Interceptor, Backend / auth-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-007 |
| **AC Covered** | US-007-AC-1, US-007-AC-2 |

**Preconditions:**
- User P-005 (Khalid Al-Mutairi) is authenticated
- Access token has 15-minute expiry; refresh token has 24-hour expiry
- Ability to manipulate token expiry (e.g., set access token expiry to 1 minute in test env)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Authenticate user and note access token expiry | — | Access token issued with 15-min (or shortened test) expiry |
| 2 | Wait for access token to expire | Wait beyond expiry time | Access token is now expired |
| 3 | Trigger an API call (e.g., navigate to Product List) | — | App automatically calls refresh endpoint with refresh token |
| 4 | Verify new access token is obtained | — | New access token stored in EncryptedSharedPreferences with fresh 15-min expiry |
| 5 | Verify the API call succeeds | — | Product List loads successfully; no login prompt shown |
| 6 | Verify no user-visible interruption | — | No loading dialogs, error messages, or redirects to login during refresh |

**Test Data:** Persona P-005: Khalid Al-Mutairi, +966588887777

**Postconditions:**
- User session continues seamlessly with new access token

---

### TC-020: Verify session expiry redirects to login

| Field | Value |
|-------|-------|
| **Summary** | Verify that when both access and refresh tokens expire, the user is redirected to the login screen |
| **Priority** | Critical |
| **Component** | Mobile App / Auth Interceptor, Backend / auth-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-007, US-014 |
| **AC Covered** | US-007-AC-3, US-014-AC-2 |

**Preconditions:**
- User P-005 is authenticated
- Ability to expire both tokens in test environment (or wait 24 hours)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Expire both access token and refresh token | Set both tokens to expired in test env | Tokens are expired |
| 2 | Trigger an API call (e.g., pull-to-refresh on Product List) | — | App attempts token refresh; refresh fails (401) |
| 3 | Verify session-expired dialog appears | — | Dialog displays "Your session has expired. Please log in again" |
| 4 | Tap "OK" / "Log In" on the dialog | — | User is redirected to the Login screen |
| 5 | Verify protected screens are inaccessible | Attempt to navigate back | Cannot access Product List or other protected screens without re-authentication |

**Test Data:** Persona P-005: Khalid Al-Mutairi, expired tokens

**Postconditions:**
- User must re-authenticate to access the app

---

### TC-021: Verify FLAG_SECURE on Login and OTP screens (no screenshots)

| Field | Value |
|-------|-------|
| **Summary** | Verify FLAG_SECURE is set on Login and OTP screens to prevent screenshots and screen recording |
| **Priority** | High |
| **Component** | Mobile App / Security |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.3` |
| **Story** | US-014 |
| **AC Covered** | US-014-AC-4 |

**Preconditions:**
- App installed on physical device or emulator
- User on Login screen

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Navigate to the Login screen | — | Login screen is displayed |
| 2 | Attempt to take a screenshot (Power + Volume Down) | — | Screenshot is blocked; black/blank image captured or system shows "Can't take screenshot" |
| 3 | Attempt screen recording while on Login screen | Start screen recorder | Recording shows black/blank content for the Login screen |
| 4 | Navigate to the OTP screen | Enter valid phone, tap Send OTP | OTP screen displayed |
| 5 | Attempt to take a screenshot on OTP screen | Power + Volume Down | Screenshot is blocked |
| 6 | Navigate to Product List screen (non-secure) | Complete OTP verification | Product List displayed |
| 7 | Attempt to take a screenshot on Product List | Power + Volume Down | Screenshot succeeds (FLAG_SECURE not set on this screen) |

**Test Data:** Any test persona

**Postconditions:**
- FLAG_SECURE confirmed on sensitive screens only


---

## F-01.4: Product Catalogue & BridgeNow Configuration

### TC-022: Verify Product List shows 3 products (BridgeNow highlighted first)

| Field | Value |
|-------|-------|
| **Summary** | Verify the Product List screen displays all 3 seeded products with BridgeNow highlighted and listed first |
| **Priority** | Critical |
| **Component** | Mobile App / Product List, Backend / products-service |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4` |
| **Story** | US-010 |
| **AC Covered** | US-010-AC-1, US-010-AC-3 |

**Preconditions:**
- User P-001 is authenticated and on the Product List screen
- Database seeded with 3 products (BridgeNow, Cash, Combo) per US-009

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Navigate to the Product List screen | — | Screen loads and displays product cards |
| 2 | Count the number of product cards | — | Exactly 3 product cards displayed |
| 3 | Verify first product card | — | BridgeNow is the first card, visually highlighted/prominent |
| 4 | Verify BridgeNow card has Badge | — | Badge component shows "BridgeNow" card type tag |
| 5 | Verify second product card | — | Cash product card with "Cash" badge |
| 6 | Verify third product card | — | Combo product card with "Combo" badge |
| 7 | Verify product names are displayed | — | Each card shows the product name clearly |

**Test Data:** Seeded products: BridgeNow, Cash, Combo

**Postconditions:**
- All 3 products visible and correctly tagged

---

### TC-023: Verify BridgeNow card shows 'No Early Closure Charges' badge

| Field | Value |
|-------|-------|
| **Summary** | Verify the BridgeNow product card prominently displays a "No Early Closure Charges" badge |
| **Priority** | High |
| **Component** | Mobile App / Product List |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4` |
| **Story** | US-011 |
| **AC Covered** | US-011-AC-2 |

**Preconditions:**
- User authenticated and on Product List screen
- BridgeNow product seeded with early_closure_fee = 0

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Locate the BridgeNow product card on Product List | — | BridgeNow card is visible as the first item |
| 2 | Verify "No Early Closure Charges" badge | — | Badge/banner is visually prominent on the BridgeNow card |
| 3 | Verify badge styling | — | Badge uses a distinct color/style that differentiates it from other badges |
| 4 | Enable TalkBack and focus on BridgeNow card | — | TalkBack announces "BridgeNow" and "No Early Closure Charges" |

**Test Data:** BridgeNow product with early_closure_fee = 0%

**Postconditions:**
- Badge confirmed visible and accessible

---

### TC-024: Verify BridgeNow Landing shows all product params (24mo, 27%, SAR 4k-30k, 0% early, 0.5% admin)

| Field | Value |
|-------|-------|
| **Summary** | Verify BridgeNow Landing page displays all product parameters accurately |
| **Priority** | Critical |
| **Component** | Mobile App / BridgeNow Landing |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4` |
| **Story** | US-011 |
| **AC Covered** | US-011-AC-1, US-011-AC-3 |

**Preconditions:**
- User authenticated and on Product List screen
- BridgeNow product seeded with: tenure=24mo, profit_rate=27%, early_closure_fee=0%, admin_fee=0.5%, range=SAR 4,000–30,000

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Tap the BridgeNow product card | — | BridgeNow Landing page loads |
| 2 | Verify tenure display | — | "24 months" displayed |
| 3 | Verify profit rate display | — | "27%" profit rate displayed |
| 4 | Verify financing range | — | "SAR 4,000 – SAR 30,000" displayed |
| 5 | Verify early closure fee | — | "0%" or "No Early Closure Charges" prominently displayed above the fold |
| 6 | Verify admin fee | — | "0.5%" admin fee displayed |
| 7 | Verify "No Early Closure Charges" banner position | — | Banner/badge is above the fold and visually prominent |
| 8 | Enable TalkBack and navigate the landing page | — | All product details read in logical order; "No Early Closure Charges" announced as key benefit |

**Test Data:** BridgeNow seed data: 24mo, 27%, SAR 4k-30k, 0% early, 0.5% admin

**Postconditions:**
- All product parameters verified against seed data

---

### TC-025: Verify 'Apply Now' button on BridgeNow Landing (navigates to Sprint 2 placeholder)

| Field | Value |
|-------|-------|
| **Summary** | Verify the "Apply Now" CTA button on BridgeNow Landing navigates to a Sprint 2 placeholder screen |
| **Priority** | High |
| **Component** | Mobile App / BridgeNow Landing |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4` |
| **Story** | US-011 |
| **AC Covered** | US-011-AC-4 |

**Preconditions:**
- User on BridgeNow Landing page

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Scroll to the "Apply Now" button on BridgeNow Landing | — | Primary CTA button is visible and styled with primary color (#4F6EF7) |
| 2 | Verify button touch target | — | Button meets minimum 48dp touch target |
| 3 | Tap "Apply Now" | — | Navigation occurs to a placeholder screen (Sprint 2 application flow) |
| 4 | Verify placeholder screen content | — | Screen indicates "Coming Soon" or placeholder message for loan application |
| 5 | Navigate back | Tap back button | Returns to BridgeNow Landing page |

**Test Data:** N/A

**Postconditions:**
- Navigation to placeholder and back works correctly

---

### TC-026: Verify loading skeleton while products load

| Field | Value |
|-------|-------|
| **Summary** | Verify Skeleton loading placeholders are displayed while the product list API call is in progress |
| **Priority** | Medium |
| **Component** | Mobile App / Product List |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4` |
| **Story** | US-010 |
| **AC Covered** | US-010-AC-2 |

**Preconditions:**
- User authenticated
- Network throttled or API response delayed (use Charles Proxy or test environment delay) to observe loading state

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Configure network delay (e.g., 3-second API response delay) | Charles Proxy: 3000ms latency on /api/products | Delay configured |
| 2 | Navigate to Product List screen | — | Skeleton loading placeholders appear immediately |
| 3 | Verify skeleton layout | — | Skeleton shapes match the product card layout (card-shaped placeholders) |
| 4 | Verify shimmer animation | — | Skeleton placeholders show shimmer/pulse animation |
| 5 | Wait for API response | — | Skeleton placeholders replaced by actual product cards |
| 6 | Verify transition | — | Smooth transition from skeleton to content; no layout jumps |

**Test Data:** Network delay: 3000ms on product API endpoint

**Postconditions:**
- Products displayed after loading completes


---

### TC-027: Verify error state with retry on API failure

| Field | Value |
|-------|-------|
| **Summary** | Verify ErrorState component is displayed with retry functionality when the product API fails |
| **Priority** | High |
| **Component** | Mobile App / Product List |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4` |
| **Story** | US-012 |
| **AC Covered** | US-012-AC-1, US-012-AC-2, US-012-AC-3 |

**Preconditions:**
- User authenticated
- products-service is stopped or returning HTTP 500 (simulate API failure)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Stop the products-service or configure it to return 500 | — | API unavailable |
| 2 | Navigate to Product List screen | — | ErrorState component displayed with descriptive error message |
| 3 | Verify error message content | — | Message indicates a temporary issue (e.g., "Unable to load products. Please try again") |
| 4 | Verify "Retry" button is present | — | Retry button is visible and styled per design system |
| 5 | Restart the products-service | — | API becomes available |
| 6 | Tap "Retry" button | — | Product list loads successfully, replacing the error state |
| 7 | Enable TalkBack and repeat steps 2-4 | — | Error message and Retry button are announced and focusable |

**Test Data:** Simulated API failure (service stopped or 500 response)

**Postconditions:**
- Product list displays correctly after retry succeeds

---

### TC-028: Verify bottom navigation (Home/Products/Profile tabs)

| Field | Value |
|-------|-------|
| **Summary** | Verify bottom navigation bar displays Home, Products, and Profile tabs with correct navigation |
| **Priority** | High |
| **Component** | Mobile App / Navigation |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4` |
| **Story** | US-010 |
| **AC Covered** | US-010-AC-1 |

**Preconditions:**
- User authenticated and on any main screen

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify bottom navigation bar is visible | — | Bottom nav bar displayed with 3 tabs: Home, Products, Profile |
| 2 | Tap "Home" tab | — | Home screen/dashboard is displayed; Home tab is highlighted |
| 3 | Tap "Products" tab | — | Product List screen is displayed; Products tab is highlighted |
| 4 | Tap "Profile" tab | — | Profile screen (or placeholder) is displayed; Profile tab is highlighted |
| 5 | Verify tab icons and labels | — | Each tab has an icon and text label |
| 6 | Verify active tab indicator | — | Selected tab has visual indicator (color change, underline, or bold) |
| 7 | Verify touch targets on tabs | — | Each tab meets minimum 48dp touch target |

**Test Data:** N/A

**Postconditions:**
- Navigation between tabs works correctly

---

### TC-029: Verify TalkBack navigation order on Product List

| Field | Value |
|-------|-------|
| **Summary** | Verify TalkBack reads Product List elements in logical order and all cards are navigable via swipe |
| **Priority** | Medium |
| **Component** | Mobile App / Accessibility |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4` |
| **Story** | US-010 |
| **AC Covered** | US-010-AC-4 |

**Preconditions:**
- User P-004 (Sara Al-Harbi) authenticated and on Product List screen
- TalkBack enabled on device

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Enable TalkBack and navigate to Product List | — | TalkBack announces screen title |
| 2 | Swipe right to move to first element | — | TalkBack announces BridgeNow product card with name and card type |
| 3 | Continue swiping right through the list | — | Each product card is announced in order: BridgeNow → Cash → Combo |
| 4 | Verify each card announcement includes product name and type | — | Announcement includes product name and badge text |
| 5 | Swipe to bottom navigation | — | TalkBack announces each tab (Home, Products, Profile) |
| 6 | Double-tap on a product card | — | Navigation to product landing page; TalkBack announces new screen |

**Test Data:** Persona P-004: Sara Al-Harbi (accessibility tester)

**Postconditions:**
- All elements navigable and announced in logical order

---

### TC-030: Verify 48dp touch targets on all interactive elements

| Field | Value |
|-------|-------|
| **Summary** | Verify all interactive elements across the app meet the minimum 48dp × 48dp touch target requirement |
| **Priority** | Medium |
| **Component** | Mobile App / Accessibility |
| **Labels** | `regression`, `sprint1`, `EP-01`, `F-01.4`, `F-01.1` |
| **Story** | US-002 |
| **AC Covered** | US-002-AC-4 |

**Preconditions:**
- App installed with Layout Inspector / Accessibility Scanner available
- User authenticated

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Run Android Accessibility Scanner on Login screen | — | No touch target violations reported (all ≥ 48dp) |
| 2 | Run Accessibility Scanner on OTP screen | — | No touch target violations |
| 3 | Run Accessibility Scanner on Product List screen | — | No touch target violations; product cards, badges, and nav tabs all ≥ 48dp |
| 4 | Run Accessibility Scanner on BridgeNow Landing page | — | No touch target violations; "Apply Now" button ≥ 48dp |
| 5 | Manually verify smallest interactive element using Layout Inspector | — | Smallest interactive element is at least 48dp × 48dp |
| 6 | Verify bottom navigation tab touch targets | — | Each tab touch target ≥ 48dp × 48dp |

**Test Data:** Android Accessibility Scanner tool

**Postconditions:**
- All interactive elements confirmed compliant with 48dp minimum

---

*End of EP-01 Manual Test Cases*