# EP-02 & EP-03 Manual Test Cases — BridgeNow Finance (Sprint 2)

| Field | Value |
|-------|-------|
| **Epic** | EP-02 & EP-03 |
| **Sprint** | Sprint 2 |
| **Version** | 1.0 |
| **Created** | 2026-04-27 |
| **Format** | XRay-compatible |
| **Stories Covered** | US-015 through US-037 |
| **Total Test Cases** | 60 |

---

## Synthetic Test Personas

| Persona ID | Name | Phone | Role | Notes |
|------------|------|-------|------|-------|
| P-006 | Mohammed Al-Rashid | +966512345678 | Listed employer applicant | Saudi Aramco, SAR 12,000/mo |
| P-007 | Fatima Al-Qahtani | +966598765432 | Unlisted employer applicant | Unlisted employer, SAR 8,000/mo |
| P-008 | Ahmed Al-Dosari | +966555111222 | Low income applicant | SAR 3,500/mo (below minimum) |
| P-009 | Sara Al-Harbi | +966544333444 | High DBR applicant | Existing loans, SAR 15,000/mo |
| P-010 | Khalid Al-Otaibi | +966533222111 | Good profile applicant | Clean profile, SAR 25,000/mo |

---

## F-02.1: Application Form

### TC-031: Verify personal details form accepts valid data

| Field | Value |
|-------|-------|
| **Summary** | Verify the personal details step accepts valid National ID, name, date of birth, and contact information |
| **Priority** | Critical |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-015 |
| **AC Covered** | US-015-AC-1, US-015-AC-2 |

**Preconditions:**
- User P-006 (Mohammed Al-Rashid) is authenticated
- User has tapped "Apply Now" on BridgeNow Landing page
- Application form Step 1 (Personal Details) is displayed

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Enter valid National ID | `1088888888` | Field accepted; no inline validation error |
| 2 | Enter full name in Arabic | `محمد الراشد` | Name field accepted |
| 3 | Enter date of birth | `1990-05-15` | Date accepted; age ≥ 18 validated |
| 4 | Enter email address | `mohammed@example.com` | Email accepted |
| 5 | Verify phone is pre-populated from registration | — | Phone shows `+966512345678` (read-only) |
| 6 | Tap "Next" to proceed | — | Navigates to Step 2 (Employment Details) |

**Test Data:** Persona P-006: Mohammed Al-Rashid, National ID: 1088888888

**Postconditions:**
- Personal details saved; user on Employment Details step

---

### TC-032: Verify invalid National ID shows inline error

| Field | Value |
|-------|-------|
| **Summary** | Verify inline validation error when user enters an invalid National ID format |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-015 |
| **AC Covered** | US-015-AC-3 |

**Preconditions:**
- User on Personal Details step of application form

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Enter National ID with letters | `ABC1234567` | Inline error: "Please enter a valid 10-digit National ID" |
| 2 | Enter National ID too short | `12345` | Inline error displayed |
| 3 | Enter National ID too long | `12345678901` | Input limited to 10 digits or inline error displayed |
| 4 | Enter National ID not starting with 1 or 2 | `3088888888` | Inline error: "National ID must start with 1 or 2" |
| 5 | Clear the field and tap "Next" | Empty field | Inline error: "National ID is required" |
| 6 | Enable TalkBack and repeat step 1 | `ABC1234567` | Error message announced via live region |

**Test Data:** Various invalid National IDs as listed

**Postconditions:**
- User remains on Personal Details step; no data submitted

---

### TC-033: Verify missing required fields prevent form submission

| Field | Value |
|-------|-------|
| **Summary** | Verify all required fields on Personal Details show validation errors when left empty |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-015 |
| **AC Covered** | US-015-AC-3, US-015-AC-4 |

**Preconditions:**
- User on Personal Details step with all fields empty

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Tap "Next" without filling any fields | All fields empty | Inline validation errors appear on all required fields |
| 2 | Verify National ID error | — | "National ID is required" displayed |
| 3 | Verify full name error | — | "Full name is required" displayed |
| 4 | Verify date of birth error | — | "Date of birth is required" displayed |
| 5 | Scroll to first error field | — | Screen scrolls to the first field with an error |
| 6 | Enable TalkBack | — | First error is announced; user can navigate through all errors |

**Test Data:** All fields left empty

**Postconditions:**
- User remains on Personal Details step

---

### TC-034: Verify employment details with listed employer

| Field | Value |
|-------|-------|
| **Summary** | Verify employment details step accepts a listed employer from the dropdown and salary information |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-016 |
| **AC Covered** | US-016-AC-1, US-016-AC-2 |

**Preconditions:**
- User P-006 has completed Personal Details step
- User is on Step 2 (Employment Details)
- Employer list API returns seeded employers including Saudi Aramco

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Tap the employer dropdown/search field | — | Employer list or search input displayed |
| 2 | Search for employer | `Saudi Aramco` | Saudi Aramco appears in search results |
| 3 | Select Saudi Aramco | — | Employer field populated with "Saudi Aramco"; flagged as listed employer |
| 4 | Enter employment start date | `2018-03-01` | Date accepted |
| 5 | Enter monthly salary | `SAR 12,000` | Salary accepted |
| 6 | Tap "Next" to proceed | — | Navigates to next step |

**Test Data:** Persona P-006: Saudi Aramco, SAR 12,000/mo, employed since 2018

**Postconditions:**
- Employment details saved; user on next step

---

### TC-035: Verify unlisted employer triggers flagging

| Field | Value |
|-------|-------|
| **Summary** | Verify selecting or entering an unlisted employer flags the application for additional review |
| **Priority** | High |
| **Component** | Mobile App / Application Form, Backend / application-service |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-016 |
| **AC Covered** | US-016-AC-3 |

**Preconditions:**
- User P-007 (Fatima Al-Qahtani) on Employment Details step
- Employer list does not contain P-007's employer

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Search for employer not in the list | `Al-Qahtani Trading LLC` | No results found in employer dropdown |
| 2 | Select "Other / Not Listed" option | — | Free-text employer name field appears |
| 3 | Enter employer name manually | `Al-Qahtani Trading LLC` | Employer name accepted |
| 4 | Complete remaining employment fields and tap "Next" | SAR 8,000/mo | Navigates to next step |
| 5 | Verify backend flags the application | Check application record | Application flagged with `unlisted_employer: true` |

**Test Data:** Persona P-007: Fatima Al-Qahtani, unlisted employer, SAR 8,000/mo

**Postconditions:**
- Application flagged for unlisted employer review

---

### TC-036: Verify back navigation from Employment to Personal Details

| Field | Value |
|-------|-------|
| **Summary** | Verify user can navigate back from Employment Details to Personal Details with data preserved |
| **Priority** | Medium |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-017 |
| **AC Covered** | US-017-AC-3 |

**Preconditions:**
- User P-006 has completed Personal Details and is on Employment Details step

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Enter some employment data | Employer: Saudi Aramco | Data entered |
| 2 | Tap the "Back" button or stepper Step 1 | — | Navigates back to Personal Details step |
| 3 | Verify Personal Details data is preserved | — | All previously entered fields (National ID, name, DOB) retain their values |
| 4 | Tap "Next" to return to Employment Details | — | Employment Details step displayed |
| 5 | Verify Employment data is preserved | — | Employer field still shows "Saudi Aramco" |

**Test Data:** Persona P-006 data from TC-031 and TC-034

**Postconditions:**
- Data preserved across forward/back navigation

---

### TC-037: Verify stepper progress bar percentages

| Field | Value |
|-------|-------|
| **Summary** | Verify the stepper/progress bar updates correctly as user advances through application form steps |
| **Priority** | Medium |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-017 |
| **AC Covered** | US-017-AC-1, US-017-AC-2 |

**Preconditions:**
- User P-006 on Step 1 of application form
- Stepper/progress bar visible at top of form

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify progress on Step 1 (Personal Details) | — | Progress bar shows ~25% (Step 1 of 4) |
| 2 | Complete Step 1 and advance to Step 2 | Valid personal details | Progress bar updates to ~50% (Step 2 of 4) |
| 3 | Complete Step 2 and advance to Step 3 | Valid employment details | Progress bar updates to ~75% (Step 3 of 4) |
| 4 | Complete Step 3 and advance to Step 4 | Valid income data | Progress bar updates to ~100% (Step 4 of 4) |
| 5 | Navigate back to Step 2 | Tap back or stepper | Progress bar reverts to ~50% |
| 6 | Enable TalkBack and verify progress announcement | — | TalkBack announces current step and total steps (e.g., "Step 2 of 4") |

**Test Data:** Persona P-006 completing each step

**Postconditions:**
- Progress bar accurately reflects current step

---

### TC-038: Verify stepper prevents skipping steps

| Field | Value |
|-------|-------|
| **Summary** | Verify user cannot skip ahead to a future step without completing the current step |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-017 |
| **AC Covered** | US-017-AC-4 |

**Preconditions:**
- User P-006 on Step 1 (Personal Details) with fields empty

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Tap Step 3 on the stepper directly | — | Step 3 is not navigable; tap has no effect or shows tooltip "Complete previous steps first" |
| 2 | Tap Step 2 on the stepper directly | — | Step 2 is not navigable without completing Step 1 |
| 3 | Complete Step 1 and tap Step 3 | Valid personal details | Step 3 still not navigable; must complete Step 2 first |
| 4 | Complete Step 2 and tap Step 3 | Valid employment details | Step 3 is now navigable |

**Test Data:** Persona P-006

**Postconditions:**
- Sequential step completion enforced

---

### TC-039: Verify auto-save triggers after 30 seconds of inactivity

| Field | Value |
|-------|-------|
| **Summary** | Verify the application form auto-saves draft data after 30 seconds of user inactivity |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-018 |
| **AC Covered** | US-018-AC-1 |

**Preconditions:**
- User P-006 on Personal Details step
- Network monitor active to observe API calls

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Enter National ID | `1088888888` | Field populated |
| 2 | Enter full name | `محمد الراشد` | Field populated |
| 3 | Stop interacting and wait 30 seconds | — | Auto-save triggers; network call to save draft observed |
| 4 | Verify auto-save indicator | — | Subtle "Draft saved" indicator or toast appears briefly |
| 5 | Enter additional data and wait another 30 seconds | DOB: `1990-05-15` | Second auto-save triggers with updated data |

**Test Data:** Persona P-006, 30-second idle timer

**Postconditions:**
- Draft data persisted on backend

---

### TC-040: Verify crash recovery restores draft data

| Field | Value |
|-------|-------|
| **Summary** | Verify that after an app crash, the user can resume the application form from the last auto-saved state |
| **Priority** | Critical |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-018 |
| **AC Covered** | US-018-AC-2 |

**Preconditions:**
- User P-006 has partially filled the application form
- Auto-save has triggered at least once (draft exists on backend)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Fill Personal Details and wait for auto-save | National ID, name, DOB | "Draft saved" indicator shown |
| 2 | Force-kill the app | Swipe away from recents or `adb shell am force-stop` | App terminated |
| 3 | Relaunch the app and authenticate | — | User authenticated |
| 4 | Navigate to BridgeNow "Apply Now" | — | App detects existing draft |
| 5 | Verify draft recovery prompt | — | Dialog: "You have a saved draft. Resume?" with Resume and Start Over options |
| 6 | Tap "Resume" | — | Application form loads at last saved step with all previously entered data restored |
| 7 | Verify restored data | — | National ID, name, DOB match previously entered values |

**Test Data:** Persona P-006, draft data from auto-save

**Postconditions:**
- User resumes application from saved draft

---

### TC-041: Verify draft deletion on explicit discard

| Field | Value |
|-------|-------|
| **Summary** | Verify that choosing "Start Over" on draft recovery deletes the saved draft |
| **Priority** | Medium |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-018 |
| **AC Covered** | US-018-AC-3 |

**Preconditions:**
- User P-006 has a saved draft from a previous session

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Navigate to BridgeNow "Apply Now" | — | Draft recovery dialog appears |
| 2 | Tap "Start Over" | — | Confirmation dialog: "Are you sure? Your saved progress will be lost" |
| 3 | Confirm discard | Tap "Yes, Start Over" | Draft deleted; empty application form displayed at Step 1 |
| 4 | Verify draft is deleted on backend | Check API/database | No draft record exists for this user |
| 5 | Force-kill and relaunch app, navigate to Apply Now | — | No draft recovery dialog; fresh form displayed |

**Test Data:** Persona P-006, existing draft

**Postconditions:**
- Draft permanently deleted; fresh form available

---

### TC-042: Verify successful application form submission

| Field | Value |
|-------|-------|
| **Summary** | Verify a fully completed application form submits successfully and returns a confirmation |
| **Priority** | Critical |
| **Component** | Mobile App / Application Form, Backend / application-service |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-019 |
| **AC Covered** | US-019-AC-1, US-019-AC-2 |

**Preconditions:**
- User P-006 has completed all form steps (Personal Details, Employment, Income, Review)
- All validations pass

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Complete all form steps with valid data | P-006 full profile | All steps show green checkmarks on stepper |
| 2 | On the final Review step, tap "Submit Application" | — | Loading indicator displayed |
| 3 | Verify success response | — | Success screen/message: "Application submitted successfully" |
| 4 | Verify application ID is displayed | — | Unique application reference number shown |
| 5 | Verify backend record | Check application-service DB | Application record created with status "submitted" and all form data |
| 6 | Verify draft is deleted after successful submission | — | No draft record remains for this user |

**Test Data:** Persona P-006: complete valid application

**Postconditions:**
- Application submitted and recorded; draft cleaned up

---

### TC-043: Verify submission blocked with validation errors

| Field | Value |
|-------|-------|
| **Summary** | Verify application cannot be submitted when validation errors exist on any step |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-019 |
| **AC Covered** | US-019-AC-3 |

**Preconditions:**
- User P-007 on Review step with an invalid field (e.g., missing employer details)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Navigate to Review step with incomplete Employment data | Missing employer name | Review step highlights incomplete section |
| 2 | Tap "Submit Application" | — | Submission blocked; error message indicates which step has issues |
| 3 | Verify error directs user to the problematic step | — | Message: "Please complete Employment Details" or similar |
| 4 | Tap the error link or navigate to Employment step | — | Employment Details step displayed with validation errors highlighted |
| 5 | Fix the errors and return to Review | Enter valid employer | Review step shows all sections complete |
| 6 | Tap "Submit Application" | — | Submission proceeds successfully |

**Test Data:** Persona P-007 with intentionally incomplete employment data

**Postconditions:**
- Application submitted only after all validations pass

---

### TC-044: Verify network retry on submission failure

| Field | Value |
|-------|-------|
| **Summary** | Verify the app handles network failure during submission with retry capability |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-019 |
| **AC Covered** | US-019-AC-4 |

**Preconditions:**
- User P-006 on Review step with all data valid
- Network configured to fail on first submission attempt (Charles Proxy or airplane mode)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Enable airplane mode or block API endpoint | — | Network unavailable |
| 2 | Tap "Submit Application" | — | Loading indicator appears, then error: "Submission failed. Please check your connection and try again" |
| 3 | Verify "Retry" button is displayed | — | Retry button visible |
| 4 | Restore network connectivity | Disable airplane mode | Network available |
| 5 | Tap "Retry" | — | Submission succeeds; success screen displayed |
| 6 | Verify no duplicate submissions | Check backend | Only one application record created |

**Test Data:** Persona P-006, simulated network failure

**Postconditions:**
- Single application submitted after retry

---

### TC-045: Verify form field accessibility with TalkBack

| Field | Value |
|-------|-------|
| **Summary** | Verify all application form fields are accessible via TalkBack with proper labels and error announcements |
| **Priority** | Medium |
| **Component** | Mobile App / Application Form / Accessibility |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.1` |
| **Story** | US-015, US-016 |
| **AC Covered** | US-015-AC-4, US-016-AC-4 |

**Preconditions:**
- TalkBack enabled on device
- User on Personal Details step

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Swipe through Personal Details fields with TalkBack | — | Each field label announced (National ID, Full Name, Date of Birth, Email) |
| 2 | Focus on National ID field | — | TalkBack announces "National ID, Edit box" |
| 3 | Enter invalid data and trigger validation | `ABC` | TalkBack announces error message via live region |
| 4 | Navigate to Employment Details step | — | TalkBack announces step change and new field labels |
| 5 | Focus on employer dropdown | — | TalkBack announces "Employer, Dropdown" or equivalent role |
| 6 | Verify stepper is accessible | — | TalkBack announces current step number and total steps |

**Test Data:** TalkBack enabled, various form fields

**Postconditions:**
- All form elements confirmed accessible


---

## F-02.2: Income & Review

### TC-046: Verify API income fetch displays read-only salary data

| Field | Value |
|-------|-------|
| **Summary** | Verify the income step fetches salary data from the employer API and displays it as read-only |
| **Priority** | Critical |
| **Component** | Mobile App / Income Verification, Backend / application-service |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-020 |
| **AC Covered** | US-020-AC-1, US-020-AC-2 |

**Preconditions:**
- User P-006 (Mohammed Al-Rashid) has completed Personal Details and Employment steps
- User is on Income Verification step
- Employer API (Saudi Aramco) returns salary data for P-006

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Navigate to Income Verification step | — | Loading indicator while fetching income data |
| 2 | Verify salary data is displayed | — | Monthly salary shows "SAR 12,000" |
| 3 | Verify salary field is read-only | — | Field is not editable; no cursor or keyboard appears on tap |
| 4 | Verify employer name displayed | — | "Saudi Aramco" shown as income source |
| 5 | Verify data source label | — | Label indicates "Verified via employer records" or similar |

**Test Data:** Persona P-006: Saudi Aramco, SAR 12,000/mo

**Postconditions:**
- Income data displayed and locked for review

---

### TC-047: Verify income below minimum threshold shows rejection

| Field | Value |
|-------|-------|
| **Summary** | Verify that an applicant with income below the minimum threshold is shown a rejection message |
| **Priority** | Critical |
| **Component** | Mobile App / Income Verification, Backend / application-service |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-020 |
| **AC Covered** | US-020-AC-3, US-020-AC-4 |

**Preconditions:**
- User P-008 (Ahmed Al-Dosari) on Income Verification step
- API returns salary SAR 3,500/mo (below minimum threshold)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Navigate to Income Verification step | — | Income data fetched: SAR 3,500/mo |
| 2 | Verify rejection message is displayed | — | Message: "Unfortunately, your income does not meet the minimum requirement for this product" |
| 3 | Verify "Next" button is disabled or hidden | — | User cannot proceed to the next step |
| 4 | Verify application status updated | Check backend | Application status set to "rejected_income" |
| 5 | Verify user can return to Product List | — | "Back to Products" or similar navigation available |
| 6 | Enable TalkBack | — | Rejection message announced clearly |

**Test Data:** Persona P-008: Ahmed Al-Dosari, SAR 3,500/mo

**Postconditions:**
- Application rejected; user cannot proceed

---

### TC-048: Verify Open Banking consent flow initiation

| Field | Value |
|-------|-------|
| **Summary** | Verify the Open Banking consent flow is presented and user can grant consent for income verification |
| **Priority** | High |
| **Component** | Mobile App / Income Verification |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-021 |
| **AC Covered** | US-021-AC-1, US-021-AC-2 |

**Preconditions:**
- User P-007 (Fatima Al-Qahtani) on Income Verification step
- Unlisted employer; Open Banking is the income verification method

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Navigate to Income Verification step | — | Open Banking consent screen displayed |
| 2 | Verify consent explanation text | — | Clear explanation of what data will be accessed and why |
| 3 | Verify bank selection options | — | List of supported Saudi banks displayed |
| 4 | Select a bank | `Al Rajhi Bank` | Bank selected; "Grant Consent" button enabled |
| 5 | Tap "Grant Consent" | — | Redirected to bank's Open Banking authorization page |
| 6 | Complete bank authorization | Approve on bank page | Redirected back to app with success status |

**Test Data:** Persona P-007: Fatima Al-Qahtani, Al Rajhi Bank

**Postconditions:**
- Open Banking consent granted; income data retrieval initiated

---

### TC-049: Verify Open Banking income fetch success

| Field | Value |
|-------|-------|
| **Summary** | Verify income data is successfully retrieved and displayed after Open Banking consent is granted |
| **Priority** | High |
| **Component** | Mobile App / Income Verification, Backend / application-service |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-021 |
| **AC Covered** | US-021-AC-3 |

**Preconditions:**
- User P-007 has completed Open Banking consent flow
- Bank API returns income data

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Return from bank authorization | — | App shows loading indicator while fetching income |
| 2 | Verify income data displayed | — | Monthly income shows "SAR 8,000" |
| 3 | Verify income source label | — | Label indicates "Verified via Open Banking" |
| 4 | Verify data is read-only | — | Income fields not editable |
| 5 | Tap "Next" to proceed | — | Navigates to Review step |

**Test Data:** Persona P-007: SAR 8,000/mo via Open Banking

**Postconditions:**
- Income verified; user proceeds to Review

---

### TC-050: Verify Open Banking consent denial handling

| Field | Value |
|-------|-------|
| **Summary** | Verify the app handles Open Banking consent denial gracefully with retry option |
| **Priority** | High |
| **Component** | Mobile App / Income Verification |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-021 |
| **AC Covered** | US-021-AC-4 |

**Preconditions:**
- User P-007 on Open Banking consent screen

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Tap "Grant Consent" and redirect to bank | — | Bank authorization page displayed |
| 2 | Deny consent on bank page | Tap "Deny" or "Cancel" | Redirected back to app |
| 3 | Verify failure message | — | Message: "Open Banking consent was not granted. Please try again or contact support" |
| 4 | Verify "Try Again" button is available | — | Retry button displayed |
| 5 | Tap "Try Again" | — | Open Banking consent flow restarts |

**Test Data:** Persona P-007, consent denied

**Postconditions:**
- User can retry Open Banking consent

---

### TC-051: Verify Review screen displays complete application summary

| Field | Value |
|-------|-------|
| **Summary** | Verify the Review step displays a complete summary of all entered application data |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-022 |
| **AC Covered** | US-022-AC-1 |

**Preconditions:**
- User P-006 has completed all form steps
- User is on the Review step

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify Personal Details section | — | National ID, full name, DOB, email, phone displayed correctly |
| 2 | Verify Employment Details section | — | Employer (Saudi Aramco), start date, salary displayed |
| 3 | Verify Income section | — | Monthly income SAR 12,000 displayed with verification source |
| 4 | Verify all data matches previously entered values | — | No discrepancies between entered data and review summary |
| 5 | Scroll through entire review | — | All sections visible and readable |

**Test Data:** Persona P-006: complete application data

**Postconditions:**
- Review summary confirmed accurate

---

### TC-052: Verify Review screen edit buttons navigate to correct steps

| Field | Value |
|-------|-------|
| **Summary** | Verify each section on the Review screen has an "Edit" button that navigates to the corresponding form step |
| **Priority** | High |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-022 |
| **AC Covered** | US-022-AC-2 |

**Preconditions:**
- User P-006 on Review step

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Tap "Edit" on Personal Details section | — | Navigates to Personal Details step with data pre-filled |
| 2 | Modify full name | Change to `محمد أحمد الراشد` | Name updated |
| 3 | Tap "Next" to return through steps to Review | — | Review step shows updated name |
| 4 | Tap "Edit" on Employment Details section | — | Navigates to Employment Details step with data pre-filled |
| 5 | Navigate back to Review without changes | — | Employment data unchanged |
| 6 | Verify all edit buttons are accessible via TalkBack | — | TalkBack announces "Edit Personal Details", "Edit Employment Details" etc. |

**Test Data:** Persona P-006

**Postconditions:**
- Edits reflected in Review summary

---

### TC-053: Verify Terms & Conditions checkbox required before submission

| Field | Value |
|-------|-------|
| **Summary** | Verify the T&C checkbox must be checked before the application can be submitted |
| **Priority** | Critical |
| **Component** | Mobile App / Application Form |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-022 |
| **AC Covered** | US-022-AC-3 |

**Preconditions:**
- User P-006 on Review step with all data valid
- T&C checkbox is unchecked

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify T&C checkbox is present | — | Checkbox with "I agree to the Terms & Conditions" text displayed |
| 2 | Verify T&C link is tappable | — | Tapping "Terms & Conditions" text opens T&C document |
| 3 | Tap "Submit Application" without checking T&C | — | Submission blocked; error: "Please accept the Terms & Conditions to proceed" |
| 4 | Check the T&C checkbox | — | Checkbox marked; "Submit Application" button becomes active |
| 5 | Tap "Submit Application" | — | Submission proceeds |
| 6 | Enable TalkBack and verify checkbox | — | TalkBack announces "I agree to the Terms & Conditions, checkbox, not checked" |

**Test Data:** Persona P-006

**Postconditions:**
- Application submitted only after T&C acceptance

---

### TC-054: Verify Review step submit triggers application processing

| Field | Value |
|-------|-------|
| **Summary** | Verify submitting from the Review step triggers backend application processing pipeline |
| **Priority** | Critical |
| **Component** | Mobile App / Application Form, Backend / application-service |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-022 |
| **AC Covered** | US-022-AC-4 |

**Preconditions:**
- User P-010 (Khalid Al-Otaibi) on Review step with all data valid and T&C checked

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Tap "Submit Application" | — | Loading indicator displayed |
| 2 | Verify success confirmation | — | "Application submitted" confirmation with reference number |
| 3 | Verify backend processing initiated | Check application-service logs | Application status transitions to "processing" |
| 4 | Verify verification pipeline triggered | Check service logs | CITC, Geolocation, and SIMAH checks queued |

**Test Data:** Persona P-010: Khalid Al-Otaibi, SAR 25,000/mo, good profile

**Postconditions:**
- Application in processing state; verification pipeline running

---

### TC-055: Verify income step loading and error states

| Field | Value |
|-------|-------|
| **Summary** | Verify proper loading skeleton and error handling when income API is slow or fails |
| **Priority** | Medium |
| **Component** | Mobile App / Income Verification |
| **Labels** | `regression`, `sprint2`, `EP-02`, `F-02.2` |
| **Story** | US-020 |
| **AC Covered** | US-020-AC-5 |

**Preconditions:**
- User P-006 on Income Verification step
- Network delay or API failure configured

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Configure 5-second API delay | Charles Proxy: 5000ms latency | Delay active |
| 2 | Navigate to Income step | — | Skeleton loading placeholder displayed |
| 3 | Wait for data to load | — | Skeleton replaced by income data |
| 4 | Configure API to return 500 error | — | Error configured |
| 5 | Navigate to Income step | — | ErrorState displayed: "Unable to fetch income data" with Retry button |
| 6 | Restore API and tap "Retry" | — | Income data loads successfully |

**Test Data:** Persona P-006, simulated API delay and failure

**Postconditions:**
- Income data displayed after retry


---

## F-03.1: Verifications

### TC-056: Verify CITC phone-to-ID match succeeds

| Field | Value |
|-------|-------|
| **Summary** | Verify CITC verification passes when phone number matches the National ID on record |
| **Priority** | Critical |
| **Component** | Backend / verification-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.1` |
| **Story** | US-023 |
| **AC Covered** | US-023-AC-1, US-023-AC-2 |

**Preconditions:**
- User P-006 (Mohammed Al-Rashid) application submitted and in processing
- CITC mock API configured to return match for P-006's phone and National ID

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Trigger CITC verification for P-006's application | Phone: +966512345678, NID: 1088888888 | CITC API called with phone and National ID |
| 2 | Verify CITC returns match | — | API response: `match: true` |
| 3 | Verify application status updated | Check verification-service DB | CITC verification status: "passed" |
| 4 | Verify next verification step triggered | Check service logs | Geolocation verification queued |
| 5 | Verify mobile app status update | — | Application status shows "Verifying..." or progress indicator |

**Test Data:** Persona P-006: +966512345678, NID: 1088888888, CITC mock: match

**Postconditions:**
- CITC verification passed; pipeline continues to Geolocation

---

### TC-057: Verify CITC phone-to-ID mismatch rejects application

| Field | Value |
|-------|-------|
| **Summary** | Verify application is rejected when CITC reports phone number does not match National ID |
| **Priority** | Critical |
| **Component** | Backend / verification-service, Mobile App / Status |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.1` |
| **Story** | US-023 |
| **AC Covered** | US-023-AC-3 |

**Preconditions:**
- Application submitted with mismatched phone/NID combination
- CITC mock configured to return mismatch

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Trigger CITC verification with mismatched data | Phone: +966512345678, NID: 2099999999 | CITC API called |
| 2 | Verify CITC returns mismatch | — | API response: `match: false` |
| 3 | Verify application status updated | Check DB | Application status: "rejected_citc" |
| 4 | Verify rejection notification sent to user | Check app | User sees "Application could not be verified. Phone number does not match records" |
| 5 | Verify pipeline stops | Check logs | No further verifications (Geolocation, SIMAH) triggered |

**Test Data:** Mismatched phone/NID pair, CITC mock: mismatch

**Postconditions:**
- Application rejected; verification pipeline halted

---

### TC-058: Verify CITC API failure triggers retry and graceful handling

| Field | Value |
|-------|-------|
| **Summary** | Verify the system retries CITC verification on API failure and handles persistent failure gracefully |
| **Priority** | High |
| **Component** | Backend / verification-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.1` |
| **Story** | US-023 |
| **AC Covered** | US-023-AC-4 |

**Preconditions:**
- User P-010 application in processing
- CITC mock configured to return HTTP 500

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Trigger CITC verification | P-010 data | CITC API returns 500 |
| 2 | Verify retry logic | Check service logs | System retries up to configured max (e.g., 3 retries with exponential backoff) |
| 3 | Keep CITC mock returning 500 for all retries | — | All retries fail |
| 4 | Verify application status | Check DB | Application status: "verification_pending" or "manual_review" |
| 5 | Verify user notification | Check app | User sees "Verification in progress. We'll notify you when complete" |

**Test Data:** Persona P-010, CITC mock: persistent 500 error

**Postconditions:**
- Application queued for manual review or retry

---

### TC-059: Verify Geolocation match within Saudi Arabia

| Field | Value |
|-------|-------|
| **Summary** | Verify geolocation check passes when user's device location is within Saudi Arabia |
| **Priority** | Critical |
| **Component** | Mobile App / Verification, Backend / verification-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.1` |
| **Story** | US-024 |
| **AC Covered** | US-024-AC-1, US-024-AC-2 |

**Preconditions:**
- User P-006 application has passed CITC verification
- Device location services enabled
- Device location set to Riyadh, Saudi Arabia (mock location or emulator GPS)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | App requests location permission | — | Location permission dialog displayed |
| 2 | Grant location permission | Tap "Allow" | Permission granted |
| 3 | Verify location captured | GPS: 24.7136°N, 46.6753°E (Riyadh) | Location coordinates sent to backend |
| 4 | Verify geolocation check passes | — | Backend confirms location within Saudi Arabia |
| 5 | Verify application status updated | Check DB | Geolocation verification: "passed" |
| 6 | Verify next verification triggered | Check logs | SIMAH check queued |

**Test Data:** Persona P-006, GPS: Riyadh (24.7136, 46.6753)

**Postconditions:**
- Geolocation passed; pipeline continues to SIMAH

---

### TC-060: Verify Geolocation outside Saudi Arabia rejects application

| Field | Value |
|-------|-------|
| **Summary** | Verify application is rejected when device location is outside Saudi Arabia |
| **Priority** | Critical |
| **Component** | Mobile App / Verification, Backend / verification-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.1` |
| **Story** | US-024 |
| **AC Covered** | US-024-AC-3 |

**Preconditions:**
- Application in geolocation verification stage
- Device location set to outside Saudi Arabia (e.g., Dubai, UAE)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Set device location to Dubai | GPS: 25.2048°N, 55.2708°E | Location set |
| 2 | App captures location | — | Coordinates sent to backend |
| 3 | Verify geolocation check fails | — | Backend determines location outside Saudi Arabia |
| 4 | Verify rejection message | Check app | "This service is only available within Saudi Arabia" |
| 5 | Verify application status | Check DB | Application status: "rejected_geolocation" |

**Test Data:** GPS: Dubai (25.2048, 55.2708)

**Postconditions:**
- Application rejected; pipeline halted

---

### TC-061: Verify Geolocation permission denied handling

| Field | Value |
|-------|-------|
| **Summary** | Verify the app handles location permission denial with explanation and retry |
| **Priority** | High |
| **Component** | Mobile App / Verification |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.1` |
| **Story** | US-024 |
| **AC Covered** | US-024-AC-4 |

**Preconditions:**
- Application in geolocation verification stage
- Location permission not yet granted

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | App requests location permission | — | Permission dialog displayed |
| 2 | Deny location permission | Tap "Deny" | Permission denied |
| 3 | Verify explanation message | — | "Location access is required to verify your eligibility. Please enable location in Settings" |
| 4 | Verify "Open Settings" button | — | Button to navigate to app settings displayed |
| 5 | Tap "Open Settings" and grant permission | — | Returns to app; location verification retries automatically |
| 6 | Verify geolocation proceeds | — | Location captured and verification continues |

**Test Data:** Location permission denied then granted

**Postconditions:**
- Geolocation verification completed after permission granted

---

### TC-062: Verify SIMAH credit score check passes (score ≥ 500)

| Field | Value |
|-------|-------|
| **Summary** | Verify SIMAH credit check passes when applicant's credit score is at or above the minimum threshold |
| **Priority** | Critical |
| **Component** | Backend / verification-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.1` |
| **Story** | US-025 |
| **AC Covered** | US-025-AC-1, US-025-AC-2 |

**Preconditions:**
- User P-010 (Khalid Al-Otaibi) application has passed CITC and Geolocation
- SIMAH mock configured to return credit score 720 for P-010

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Trigger SIMAH credit check | P-010 NID | SIMAH API called |
| 2 | Verify SIMAH returns score | — | Credit score: 720 |
| 3 | Verify score meets threshold (≥ 500) | — | Score passes minimum check |
| 4 | Verify existing obligations retrieved | — | SIMAH returns list of existing loans/obligations |
| 5 | Verify application status updated | Check DB | SIMAH verification: "passed", score stored |
| 6 | Verify pipeline continues to Decision Engine | Check logs | Decision engine processing triggered |

**Test Data:** Persona P-010: Khalid Al-Otaibi, SIMAH mock: score 720

**Postconditions:**
- SIMAH passed; application moves to Decision Engine

---

### TC-063: Verify SIMAH credit score below 500 rejects application

| Field | Value |
|-------|-------|
| **Summary** | Verify application is rejected when SIMAH credit score is below the minimum threshold of 500 |
| **Priority** | Critical |
| **Component** | Backend / verification-service, Mobile App / Status |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.1` |
| **Story** | US-025 |
| **AC Covered** | US-025-AC-3, US-025-AC-4 |

**Preconditions:**
- Application has passed CITC and Geolocation
- SIMAH mock configured to return credit score 380

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Trigger SIMAH credit check | Applicant NID | SIMAH API called |
| 2 | Verify SIMAH returns low score | — | Credit score: 380 |
| 3 | Verify score fails threshold (< 500) | — | Score below minimum |
| 4 | Verify application rejected | Check DB | Application status: "rejected_credit_score" |
| 5 | Verify user notification | Check app | "Unfortunately, your application could not be approved at this time based on credit assessment" |
| 6 | Verify no further pipeline steps | Check logs | Decision Engine not triggered |

**Test Data:** SIMAH mock: score 380 (below 500 threshold)

**Postconditions:**
- Application rejected; pipeline halted


---

## F-03.2: Decision Engine

### TC-064: Verify DBR calculation within 33% threshold approves full amount

| Field | Value |
|-------|-------|
| **Summary** | Verify the decision engine approves the full requested amount when DBR is within the 33% SAMA threshold |
| **Priority** | Critical |
| **Component** | Backend / decision-engine |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.2` |
| **Story** | US-026 |
| **AC Covered** | US-026-AC-1, US-026-AC-2 |

**Preconditions:**
- User P-010 (Khalid Al-Otaibi) has passed all verifications (CITC, Geolocation, SIMAH)
- Monthly income: SAR 25,000; existing obligations: SAR 2,000/mo
- Requested amount results in EMI that keeps total DBR ≤ 33%

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Decision engine receives application | Income: SAR 25,000, existing obligations: SAR 2,000 | Processing initiated |
| 2 | Verify DBR calculation | Max DBR = 25,000 × 33% = SAR 8,250; available = 8,250 − 2,000 = SAR 6,250/mo | DBR calculated correctly |
| 3 | Verify requested EMI fits within available DBR | Requested amount EMI: SAR 1,500/mo | EMI (1,500) ≤ available (6,250) |
| 4 | Verify full amount approved | — | Decision: "approved", approved amount = requested amount |
| 5 | Verify decision stored | Check DB | Decision record with approved amount, DBR percentage, and rationale |

**Test Data:** Persona P-010: SAR 25,000/mo, obligations SAR 2,000, requested EMI SAR 1,500

**Postconditions:**
- Application approved for full requested amount; offer generation triggered

---

### TC-065: Verify DBR exceeding 33% triggers reduced offer

| Field | Value |
|-------|-------|
| **Summary** | Verify the decision engine reduces the offer amount when the requested amount would exceed the 33% DBR limit |
| **Priority** | Critical |
| **Component** | Backend / decision-engine |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.2` |
| **Story** | US-026 |
| **AC Covered** | US-026-AC-3 |

**Preconditions:**
- User P-009 (Sara Al-Harbi) has passed all verifications
- Monthly income: SAR 15,000; existing obligations: SAR 3,500/mo
- Requested amount would result in EMI exceeding available DBR

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Decision engine receives application | Income: SAR 15,000, existing obligations: SAR 3,500 | Processing initiated |
| 2 | Verify DBR calculation | Max DBR = 15,000 × 33% = SAR 4,950; available = 4,950 − 3,500 = SAR 1,450/mo | DBR calculated correctly |
| 3 | Verify requested EMI exceeds available | Requested amount EMI: SAR 2,500/mo | EMI (2,500) > available (1,450) |
| 4 | Verify reduced offer calculated | — | System calculates maximum affordable amount based on SAR 1,450/mo EMI capacity |
| 5 | Verify decision is "approved_reduced" | Check DB | Decision: "approved_reduced" with reduced amount and explanation |
| 6 | Verify reduced amount is within product range | — | Reduced amount ≥ SAR 4,000 (minimum product range) |

**Test Data:** Persona P-009: SAR 15,000/mo, obligations SAR 3,500, high requested amount

**Postconditions:**
- Reduced offer generated; user will see reduced amount in offer screen

---

### TC-066: Verify DBR reduction below minimum product amount rejects application

| Field | Value |
|-------|-------|
| **Summary** | Verify application is rejected when the DBR-adjusted amount falls below the minimum product financing amount |
| **Priority** | Critical |
| **Component** | Backend / decision-engine |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.2` |
| **Story** | US-026 |
| **AC Covered** | US-026-AC-4 |

**Preconditions:**
- Applicant with high existing obligations leaving very low available DBR
- Available EMI capacity results in financing amount below SAR 4,000 minimum

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Decision engine receives application | Income: SAR 8,000, existing obligations: SAR 2,400/mo | Processing initiated |
| 2 | Verify DBR calculation | Max DBR = 8,000 × 33% = SAR 2,640; available = 2,640 − 2,400 = SAR 240/mo | Available EMI very low |
| 3 | Verify maximum affordable amount | — | Calculated amount < SAR 4,000 (product minimum) |
| 4 | Verify application rejected | Check DB | Decision: "rejected_insufficient_capacity" |
| 5 | Verify user notification | Check app | "Based on your current obligations, we are unable to offer financing at this time" |

**Test Data:** Income SAR 8,000, obligations SAR 2,400, available EMI SAR 240

**Postconditions:**
- Application rejected; no offer generated

---

### TC-067: Verify existing BridgeNow exposure check

| Field | Value |
|-------|-------|
| **Summary** | Verify the decision engine checks for existing BridgeNow loans and factors them into the decision |
| **Priority** | High |
| **Component** | Backend / decision-engine |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.2` |
| **Story** | US-027 |
| **AC Covered** | US-027-AC-1, US-027-AC-2 |

**Preconditions:**
- Applicant has an existing active BridgeNow loan in the system
- Application submitted for a second BridgeNow loan

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Decision engine queries existing BridgeNow exposure | Applicant NID | Query returns existing active loan |
| 2 | Verify existing loan details retrieved | — | Outstanding balance, EMI, and remaining tenure retrieved |
| 3 | Verify existing BridgeNow EMI included in DBR | — | Existing BridgeNow EMI added to total obligations for DBR calculation |
| 4 | Verify policy check for multiple BridgeNow loans | — | System applies policy (e.g., max 1 active BridgeNow loan) |
| 5 | Verify decision based on policy | — | Application rejected if policy prohibits multiple active loans, or approved with combined exposure check |

**Test Data:** Applicant with existing active BridgeNow loan, EMI SAR 1,200/mo

**Postconditions:**
- Decision reflects existing BridgeNow exposure

---

### TC-068: Verify decision engine with no existing obligations (clean profile)

| Field | Value |
|-------|-------|
| **Summary** | Verify the decision engine correctly processes an applicant with no existing financial obligations |
| **Priority** | High |
| **Component** | Backend / decision-engine |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.2` |
| **Story** | US-026 |
| **AC Covered** | US-026-AC-1 |

**Preconditions:**
- User P-010 (Khalid Al-Otaibi) has passed all verifications
- SIMAH returns no existing obligations

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Decision engine receives application | Income: SAR 25,000, existing obligations: SAR 0 | Processing initiated |
| 2 | Verify DBR calculation | Max DBR = 25,000 × 33% = SAR 8,250; available = SAR 8,250/mo | Full DBR capacity available |
| 3 | Verify full amount approved | Requested amount within range | Decision: "approved" for full requested amount |
| 4 | Verify maximum eligible amount calculated | — | Max eligible amount based on SAR 8,250/mo EMI capacity stored |

**Test Data:** Persona P-010: SAR 25,000/mo, zero obligations

**Postconditions:**
- Full amount approved; offer generation triggered

---

### TC-069: Verify circuit breaker activates on repeated external service failures

| Field | Value |
|-------|-------|
| **Summary** | Verify the circuit breaker pattern activates when external services (SIMAH, CITC) fail repeatedly |
| **Priority** | High |
| **Component** | Backend / verification-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.2` |
| **Story** | US-028 |
| **AC Covered** | US-028-AC-1, US-028-AC-2 |

**Preconditions:**
- External service mock (e.g., SIMAH) configured to return 500 errors
- Circuit breaker threshold configured (e.g., 5 failures in 60 seconds)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Submit 5 applications in rapid succession with SIMAH failing | — | Each call to SIMAH returns 500 |
| 2 | Verify circuit breaker opens | Check service logs | Circuit breaker state transitions to "open" after threshold reached |
| 3 | Submit another application | — | SIMAH call is not made; circuit breaker returns fallback immediately |
| 4 | Verify fallback behavior | Check logs | Application queued for retry with message "Service temporarily unavailable" |
| 5 | Wait for circuit breaker half-open period | Wait configured timeout (e.g., 30 seconds) | Circuit breaker transitions to "half-open" |
| 6 | Restore SIMAH mock to return 200 | — | SIMAH healthy |
| 7 | Submit application | — | SIMAH call succeeds; circuit breaker closes |

**Test Data:** SIMAH mock: 500 errors, circuit breaker threshold: 5 failures/60s

**Postconditions:**
- Circuit breaker closed; normal processing resumed

---

### TC-070: Verify decision engine audit trail logging

| Field | Value |
|-------|-------|
| **Summary** | Verify all decision engine calculations and outcomes are logged for audit compliance |
| **Priority** | High |
| **Component** | Backend / decision-engine |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.2` |
| **Story** | US-028 |
| **AC Covered** | US-028-AC-3 |

**Preconditions:**
- User P-010 application processed through decision engine
- Logging/audit system accessible

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Process application through decision engine | P-010 data | Decision made |
| 2 | Query audit logs for application ID | — | Audit record found |
| 3 | Verify income data logged | — | Log contains income amount and source |
| 4 | Verify DBR calculation logged | — | Log contains DBR percentage, available capacity, and threshold |
| 5 | Verify decision outcome logged | — | Log contains decision (approved/rejected), amount, and rationale |
| 6 | Verify timestamp and correlation ID | — | Each log entry has timestamp and X-Correlation-ID |

**Test Data:** Persona P-010 application, audit log query

**Postconditions:**
- Complete audit trail available for compliance review


---

## F-03.3: Offer & Contract

### TC-071: Verify offer generation with correct financial terms

| Field | Value |
|-------|-------|
| **Summary** | Verify the system generates a financing offer with correct principal, profit rate, tenure, EMI, and total repayment |
| **Priority** | Critical |
| **Component** | Backend / offer-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-029 |
| **AC Covered** | US-029-AC-1, US-029-AC-2 |

**Preconditions:**
- User P-010 (Khalid Al-Otaibi) application approved by decision engine
- Approved amount: SAR 20,000, tenure: 24 months, profit rate: 27%

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify offer generated after decision approval | — | Offer record created in database |
| 2 | Verify principal amount | — | SAR 20,000 |
| 3 | Verify profit rate | — | 27% annual |
| 4 | Verify tenure | — | 24 months |
| 5 | Verify EMI calculation | — | EMI calculated correctly based on reducing balance or flat rate per product config |
| 6 | Verify total repayment amount | — | Principal + total profit calculated correctly |
| 7 | Verify admin fee | — | 0.5% of principal = SAR 100 |

**Test Data:** Persona P-010: SAR 20,000, 24mo, 27%, admin fee 0.5%

**Postconditions:**
- Offer generated and ready for display

---

### TC-072: Verify offer display shows all PCCI fields

| Field | Value |
|-------|-------|
| **Summary** | Verify the offer screen displays all Pre-Contractual Credit Information (PCCI) fields as required by SAMA |
| **Priority** | Critical |
| **Component** | Mobile App / Offer Screen |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-029 |
| **AC Covered** | US-029-AC-3, US-029-AC-4 |

**Preconditions:**
- User P-010 has an approved offer
- Offer screen is displayed

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify financing amount displayed | — | "SAR 20,000" prominently shown |
| 2 | Verify profit rate displayed | — | "27% per annum" |
| 3 | Verify APR/total cost of credit | — | APR or equivalent total cost percentage displayed |
| 4 | Verify monthly installment (EMI) | — | EMI amount in SAR displayed |
| 5 | Verify tenure | — | "24 months" |
| 6 | Verify total repayment amount | — | Total amount (principal + profit) displayed |
| 7 | Verify admin fee | — | "SAR 100 (0.5%)" |
| 8 | Verify early closure fee | — | "SAR 0 (0%)" or "No Early Closure Charges" |
| 9 | Scroll through all PCCI fields | — | All fields visible and readable |
| 10 | Enable TalkBack and navigate offer | — | All PCCI fields announced in logical order |

**Test Data:** Persona P-010 offer details

**Postconditions:**
- All PCCI fields verified on offer screen

---

### TC-073: Verify 'No Early Closure Charges' banner on offer screen

| Field | Value |
|-------|-------|
| **Summary** | Verify the "No Early Closure Charges" banner is prominently displayed on the BridgeNow offer screen |
| **Priority** | High |
| **Component** | Mobile App / Offer Screen |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-029 |
| **AC Covered** | US-029-AC-5 |

**Preconditions:**
- User P-010 on offer screen
- BridgeNow product has early_closure_fee = 0%

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify "No Early Closure Charges" banner position | — | Banner displayed above the fold, visually prominent |
| 2 | Verify banner styling | — | Distinct color/style differentiating it as a key benefit |
| 3 | Verify banner is not dismissible | — | Banner remains visible on scroll |
| 4 | Enable TalkBack | — | TalkBack announces "No Early Closure Charges" as a key benefit |

**Test Data:** BridgeNow offer with early_closure_fee = 0%

**Postconditions:**
- Banner confirmed visible and accessible

---

### TC-074: Verify offer acceptance flow

| Field | Value |
|-------|-------|
| **Summary** | Verify user can accept the financing offer and proceed to contract generation |
| **Priority** | Critical |
| **Component** | Mobile App / Offer Screen, Backend / offer-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-030 |
| **AC Covered** | US-030-AC-1, US-030-AC-2 |

**Preconditions:**
- User P-010 on offer screen with all PCCI fields displayed

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify "Accept Offer" button is displayed | — | Primary CTA button visible |
| 2 | Verify "Decline Offer" option is available | — | Secondary action to decline is present |
| 3 | Tap "Accept Offer" | — | Confirmation dialog: "Are you sure you want to accept this offer?" |
| 4 | Confirm acceptance | Tap "Yes, Accept" | Loading indicator; offer status updated to "accepted" |
| 5 | Verify contract generation triggered | Check backend logs | Contract generation initiated |
| 6 | Verify navigation to contract screen | — | Contract display screen loaded |

**Test Data:** Persona P-010 accepting offer

**Postconditions:**
- Offer accepted; contract generated and displayed

---

### TC-075: Verify contract display with all terms

| Field | Value |
|-------|-------|
| **Summary** | Verify the contract screen displays the complete financing agreement with all terms and conditions |
| **Priority** | Critical |
| **Component** | Mobile App / Contract Screen |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-031 |
| **AC Covered** | US-031-AC-1, US-031-AC-2 |

**Preconditions:**
- User P-010 has accepted the offer
- Contract screen is displayed

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify contract header | — | "Financing Agreement" or equivalent title displayed |
| 2 | Verify borrower details | — | P-010's name, National ID, and contact info displayed |
| 3 | Verify financing terms | — | Amount, tenure, profit rate, EMI, total repayment match offer |
| 4 | Verify repayment schedule summary | — | First and last payment dates, total number of installments |
| 5 | Verify terms and conditions section | — | Full T&C text scrollable and readable |
| 6 | Verify contract is scrollable to the end | — | User can scroll through entire contract |
| 7 | Verify e-signature section at bottom | — | "Sign Contract" button visible after scrolling to end |

**Test Data:** Persona P-010 contract details

**Postconditions:**
- Contract fully displayed and ready for signature

---

### TC-076: Verify e-signature on contract

| Field | Value |
|-------|-------|
| **Summary** | Verify user can electronically sign the contract to finalize the financing agreement |
| **Priority** | Critical |
| **Component** | Mobile App / Contract Screen, Backend / contract-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-031 |
| **AC Covered** | US-031-AC-3, US-031-AC-4 |

**Preconditions:**
- User P-010 on contract screen, scrolled to the bottom
- "Sign Contract" button visible

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Tap "Sign Contract" | — | E-signature capture screen or OTP confirmation displayed |
| 2 | Complete e-signature (draw signature or confirm via OTP) | Signature or OTP | Signature captured |
| 3 | Verify contract signed confirmation | — | "Contract signed successfully" message displayed |
| 4 | Verify contract status in backend | Check DB | Contract status: "signed", signature timestamp recorded |
| 5 | Verify signed contract PDF generated | — | PDF with embedded signature available for download |
| 6 | Verify cooling-off period initiated | Check DB | Cooling-off timer started |

**Test Data:** Persona P-010 signing contract

**Postconditions:**
- Contract signed; cooling-off period active

---

### TC-077: Verify cooling-off period cancellation

| Field | Value |
|-------|-------|
| **Summary** | Verify user can cancel the contract during the cooling-off period and receive full reversal |
| **Priority** | Critical |
| **Component** | Mobile App / Cooling-Off, Backend / contract-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-032 |
| **AC Covered** | US-032-AC-1, US-032-AC-2 |

**Preconditions:**
- User P-010 has signed the contract
- Cooling-off period is active (within allowed timeframe)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify cooling-off status screen | — | Screen shows remaining cooling-off time and "Cancel Contract" option |
| 2 | Tap "Cancel Contract" | — | Confirmation dialog: "Are you sure? This will cancel your financing agreement" |
| 3 | Confirm cancellation | Tap "Yes, Cancel" | Loading indicator |
| 4 | Verify cancellation confirmation | — | "Contract cancelled successfully. No charges will be applied" |
| 5 | Verify contract status in backend | Check DB | Contract status: "cancelled_cooling_off" |
| 6 | Verify no charges applied | Check financial records | No fees, no disbursement, no obligations created |
| 7 | Verify user returned to Product List | — | User can browse products and apply again |

**Test Data:** Persona P-010, within cooling-off period

**Postconditions:**
- Contract cancelled; no financial impact on user

---

### TC-078: Verify cooling-off timer resumes after app restart

| Field | Value |
|-------|-------|
| **Summary** | Verify the cooling-off countdown timer continues correctly after app is closed and reopened |
| **Priority** | High |
| **Component** | Mobile App / Cooling-Off |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-032 |
| **AC Covered** | US-032-AC-3 |

**Preconditions:**
- User P-010 has signed contract; cooling-off period active
- Cooling-off timer visible on screen

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Note current cooling-off remaining time | — | e.g., "23 hours 45 minutes remaining" |
| 2 | Force-close the app | Swipe away from recents | App terminated |
| 3 | Wait 15 minutes | — | Time passes |
| 4 | Relaunch app and authenticate | — | App opens |
| 5 | Navigate to cooling-off status | — | Timer shows approximately "23 hours 30 minutes remaining" (15 min less) |
| 6 | Verify timer is server-driven | — | Timer syncs with backend timestamp, not local device clock |

**Test Data:** Persona P-010, cooling-off timer

**Postconditions:**
- Timer accurately reflects elapsed time

---

### TC-079: Verify cooling-off auto-proceed after expiry

| Field | Value |
|-------|-------|
| **Summary** | Verify the system automatically proceeds with disbursement after the cooling-off period expires |
| **Priority** | Critical |
| **Component** | Backend / contract-service, Backend / disbursement-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-032 |
| **AC Covered** | US-032-AC-4 |

**Preconditions:**
- User P-010 has signed contract
- Cooling-off period configured to short duration in test environment (e.g., 5 minutes)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify cooling-off timer is active | — | Timer counting down |
| 2 | Wait for cooling-off period to expire | Wait for timer to reach 0 | Cooling-off period ends |
| 3 | Verify contract status auto-updated | Check DB | Contract status: "active" (transitioned from "cooling_off") |
| 4 | Verify disbursement process triggered | Check disbursement-service logs | Disbursement initiated automatically |
| 5 | Verify user notification | Check app/push notification | "Your cooling-off period has ended. Disbursement is being processed" |

**Test Data:** Persona P-010, shortened cooling-off period (test env)

**Postconditions:**
- Contract active; disbursement in progress

---

### TC-080: Verify reduced offer display for high-DBR applicant

| Field | Value |
|-------|-------|
| **Summary** | Verify the offer screen correctly displays a reduced financing amount for applicants with high DBR |
| **Priority** | High |
| **Component** | Mobile App / Offer Screen |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.3` |
| **Story** | US-029 |
| **AC Covered** | US-029-AC-6 |

**Preconditions:**
- User P-009 (Sara Al-Harbi) application approved with reduced amount
- Decision engine returned "approved_reduced"

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Navigate to offer screen | — | Offer displayed with reduced amount |
| 2 | Verify reduced amount is clearly indicated | — | "You are eligible for SAR X,XXX" (less than originally requested) |
| 3 | Verify explanation for reduction | — | Message: "Based on your current financial obligations, the maximum amount we can offer is SAR X,XXX" |
| 4 | Verify all PCCI fields reflect reduced amount | — | EMI, total repayment, admin fee recalculated for reduced amount |
| 5 | Verify user can accept or decline | — | Both "Accept" and "Decline" options available |
| 6 | Tap "Accept" | — | Reduced offer accepted; contract generated for reduced amount |

**Test Data:** Persona P-009: Sara Al-Harbi, reduced offer amount

**Postconditions:**
- Reduced offer accepted or declined by user


---

## F-03.4: Card & Disbursement

### TC-081: Verify card capture via hosted fields

| Field | Value |
|-------|-------|
| **Summary** | Verify the card capture screen uses hosted/iframe fields for PCI-compliant card data entry |
| **Priority** | Critical |
| **Component** | Mobile App / Card Capture |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-033 |
| **AC Covered** | US-033-AC-1, US-033-AC-2 |

**Preconditions:**
- User P-010 (Khalid Al-Otaibi) contract is active (cooling-off expired)
- Card capture screen is displayed
- Payment gateway sandbox configured

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify card capture screen loads | — | Hosted fields rendered (card number, expiry, CVV) |
| 2 | Verify fields are hosted/iframe (not native) | Inspect DOM/network | Card fields loaded from payment gateway domain, not app domain |
| 3 | Enter valid card number | `4111 1111 1111 1111` | Card number accepted; card brand (Visa) icon displayed |
| 4 | Enter expiry date | `12/28` | Expiry accepted |
| 5 | Enter CVV | `123` | CVV accepted (masked) |
| 6 | Tap "Submit Card" | — | Card tokenized via payment gateway; token returned to backend |
| 7 | Verify card data never touches app backend | Check network logs | Raw card data sent only to payment gateway; app receives token only |

**Test Data:** Persona P-010, test card: 4111111111111111, 12/28, 123

**Postconditions:**
- Card tokenized; token stored for auto-debit setup

---

### TC-082: Verify 3DS authentication success

| Field | Value |
|-------|-------|
| **Summary** | Verify 3D Secure authentication completes successfully during card verification |
| **Priority** | Critical |
| **Component** | Mobile App / Card Capture, Backend / payment-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-033 |
| **AC Covered** | US-033-AC-3 |

**Preconditions:**
- User P-010 has submitted card details
- Payment gateway sandbox configured for 3DS challenge

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Submit card details | Test card requiring 3DS | 3DS challenge screen displayed (WebView/in-app browser) |
| 2 | Complete 3DS challenge | Enter OTP or approve on 3DS page | 3DS authentication successful |
| 3 | Verify return to app | — | App shows "Card verified successfully" |
| 4 | Verify card token stored with 3DS proof | Check backend | Token stored with 3DS authentication result (ECI, CAVV) |
| 5 | Verify auto-debit setup proceeds | — | Next step (salary date selection) displayed |

**Test Data:** Persona P-010, 3DS test card from payment gateway sandbox

**Postconditions:**
- Card verified with 3DS; auto-debit setup continues

---

### TC-083: Verify 3DS authentication failure handling

| Field | Value |
|-------|-------|
| **Summary** | Verify the app handles 3DS authentication failure gracefully with retry option |
| **Priority** | Critical |
| **Component** | Mobile App / Card Capture |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-033 |
| **AC Covered** | US-033-AC-4 |

**Preconditions:**
- User P-010 has submitted card details
- 3DS challenge displayed

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Fail the 3DS challenge | Enter wrong OTP or cancel 3DS | 3DS authentication fails |
| 2 | Verify failure message | — | "Card verification failed. Please try again or use a different card" |
| 3 | Verify "Try Again" option | — | Button to retry card entry displayed |
| 4 | Verify "Use Different Card" option | — | Option to enter new card details available |
| 5 | Tap "Try Again" | — | Card capture screen reloaded with hosted fields |
| 6 | Complete with valid 3DS | Approve 3DS challenge | Card verified successfully |

**Test Data:** Persona P-010, 3DS failure then success

**Postconditions:**
- Card verified after retry

---

### TC-084: Verify salary date selection

| Field | Value |
|-------|-------|
| **Summary** | Verify user can select their salary credit date for auto-debit scheduling |
| **Priority** | High |
| **Component** | Mobile App / Disbursement Setup |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-034 |
| **AC Covered** | US-034-AC-1, US-034-AC-2 |

**Preconditions:**
- User P-010 card verified
- Salary date selection screen displayed

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify salary date picker is displayed | — | Date picker or dropdown with day-of-month options (1-28) |
| 2 | Select salary date | Day 25 | Date selected |
| 3 | Verify auto-debit date calculated | — | Auto-debit date shown as day 27 (salary date + 2 days) |
| 4 | Verify explanation text | — | "Your installment will be debited 2 days after your salary date" |
| 5 | Tap "Confirm" | — | Salary date and auto-debit date saved |

**Test Data:** Persona P-010, salary date: 25th of month

**Postconditions:**
- Salary date and auto-debit schedule configured

---

### TC-085: Verify dual auto-debit calculation

| Field | Value |
|-------|-------|
| **Summary** | Verify the system calculates dual auto-debit dates correctly (primary and backup) |
| **Priority** | Critical |
| **Component** | Backend / payment-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-034 |
| **AC Covered** | US-034-AC-3 |

**Preconditions:**
- User P-010 salary date set to 25th
- Auto-debit configuration in progress

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify primary auto-debit date | Salary date: 25th | Primary debit: 27th of each month (salary + 2 days) |
| 2 | Verify backup auto-debit date | — | Backup debit: 2nd of following month (5 days after primary if failed) |
| 3 | Verify both dates displayed to user | — | "Primary debit: 27th | Backup debit: 2nd of next month" |
| 4 | Verify repayment schedule generated | — | 24-month schedule with primary and backup dates for each installment |
| 5 | Verify first installment date | — | First debit date calculated from disbursement date |

**Test Data:** Persona P-010, salary date 25th, 24-month tenure

**Postconditions:**
- Dual auto-debit schedule configured and stored

---

### TC-086: Verify month-end salary date wrapping

| Field | Value |
|-------|-------|
| **Summary** | Verify auto-debit dates wrap correctly for months with fewer days (e.g., February) |
| **Priority** | High |
| **Component** | Backend / payment-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-034 |
| **AC Covered** | US-034-AC-4 |

**Preconditions:**
- Salary date set to 28th
- Repayment schedule includes February

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Set salary date to 28th | Day 28 | Date accepted |
| 2 | Verify auto-debit for a 31-day month (e.g., January) | — | Primary debit: 30th January |
| 3 | Verify auto-debit for February (non-leap year) | — | Primary debit: 28th February (last day or wrapped correctly) |
| 4 | Verify auto-debit for February (leap year) | — | Primary debit: 28th or 29th February as appropriate |
| 5 | Verify backup dates also wrap correctly | — | Backup dates adjusted for short months |

**Test Data:** Salary date 28th, schedule spanning February

**Postconditions:**
- All month-end dates handled correctly in schedule

---

### TC-087: Verify 2nd SIMAH check passes before disbursement

| Field | Value |
|-------|-------|
| **Summary** | Verify a second SIMAH credit check is performed before disbursement and passes |
| **Priority** | Critical |
| **Component** | Backend / verification-service, Backend / disbursement-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-035 |
| **AC Covered** | US-035-AC-1, US-035-AC-2 |

**Preconditions:**
- User P-010 contract active, card verified, auto-debit configured
- Cooling-off period expired
- SIMAH mock still returns score ≥ 500 and no new adverse obligations

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify 2nd SIMAH check triggered before disbursement | Check logs | SIMAH API called for P-010's NID |
| 2 | Verify SIMAH returns passing score | — | Credit score: 720 (unchanged) |
| 3 | Verify no new adverse obligations | — | No significant new obligations since first check |
| 4 | Verify 2nd SIMAH check passes | Check DB | Second SIMAH verification: "passed" |
| 5 | Verify disbursement proceeds | Check logs | Disbursement process initiated |

**Test Data:** Persona P-010, SIMAH mock: score 720, no new obligations

**Postconditions:**
- 2nd SIMAH passed; disbursement proceeds

---

### TC-088: Verify 2nd SIMAH check failure blocks disbursement

| Field | Value |
|-------|-------|
| **Summary** | Verify disbursement is blocked when the 2nd SIMAH check reveals adverse changes |
| **Priority** | Critical |
| **Component** | Backend / verification-service, Backend / disbursement-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-035 |
| **AC Covered** | US-035-AC-3 |

**Preconditions:**
- Contract active, ready for disbursement
- SIMAH mock updated to return score below 500 or significant new obligations

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Trigger 2nd SIMAH check | — | SIMAH API called |
| 2 | Verify SIMAH returns failing score | — | Credit score: 420 (dropped below 500) |
| 3 | Verify disbursement blocked | Check DB | Disbursement status: "blocked_credit_change" |
| 4 | Verify contract status updated | Check DB | Contract status: "suspended" or "under_review" |
| 5 | Verify user notification | Check app | "Your application is under review due to updated credit information" |

**Test Data:** SIMAH mock: score dropped to 420

**Postconditions:**
- Disbursement blocked; application under review

---

### TC-089: Verify disbursement net amount calculation and success

| Field | Value |
|-------|-------|
| **Summary** | Verify the disbursement calculates the correct net amount (principal minus admin fee) and completes successfully |
| **Priority** | Critical |
| **Component** | Backend / disbursement-service |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-036 |
| **AC Covered** | US-036-AC-1, US-036-AC-2, US-036-AC-3 |

**Preconditions:**
- User P-010 has passed 2nd SIMAH check
- Approved amount: SAR 20,000, admin fee: 0.5% (SAR 100)

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Verify net disbursement calculation | Principal: SAR 20,000, admin fee: SAR 100 | Net amount: SAR 19,900 |
| 2 | Verify disbursement initiated to user's bank account | — | Transfer of SAR 19,900 initiated |
| 3 | Verify disbursement confirmation | Check DB | Disbursement status: "completed", amount: SAR 19,900 |
| 4 | Verify user notification | Check app | "SAR 19,900 has been transferred to your bank account" |
| 5 | Verify success screen in app | — | Confirmation screen with amount, reference number, and expected arrival time |
| 6 | Verify loan account activated | Check DB | Loan account status: "active", first EMI date set |

**Test Data:** Persona P-010: SAR 20,000 principal, SAR 100 admin fee, net SAR 19,900

**Postconditions:**
- Funds disbursed; loan account active

---

### TC-090: Verify disbursement failure handling

| Field | Value |
|-------|-------|
| **Summary** | Verify the system handles disbursement transfer failure with retry and user notification |
| **Priority** | Critical |
| **Component** | Backend / disbursement-service, Mobile App / Status |
| **Labels** | `regression`, `sprint2`, `EP-03`, `F-03.4` |
| **Story** | US-037 |
| **AC Covered** | US-037-AC-1, US-037-AC-2 |

**Preconditions:**
- User P-010 disbursement initiated
- Bank transfer API configured to fail

**Test Steps:**

| # | Action | Data | Expected Result |
|---|--------|------|-----------------|
| 1 | Trigger disbursement with bank API failing | — | Transfer attempt fails |
| 2 | Verify automatic retry | Check logs | System retries transfer (up to configured max retries) |
| 3 | Verify all retries fail | Keep bank API failing | All retry attempts exhausted |
| 4 | Verify disbursement status | Check DB | Disbursement status: "failed" |
| 5 | Verify user notification | Check app | "We encountered an issue processing your disbursement. Our team is looking into it" |
| 6 | Verify no loan activation | Check DB | Loan account remains in "pending_disbursement" state |
| 7 | Manually trigger retry after fixing bank API | Restore bank API | Disbursement succeeds on manual retry |

**Test Data:** Persona P-010, simulated bank transfer failure

**Postconditions:**
- Disbursement completed after issue resolution; loan activated

---

*End of EP-02 & EP-03 Manual Test Cases*