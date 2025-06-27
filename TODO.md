# LSC Flutter App - TODO List

This file tracks the development tasks for building the LSC Flutter application.

## Phase 1: Refactoring and Setup

- [x] **Unify API Layer:**
  - [x] Create a central `ApiHelper` class to handle all HTTP requests (GET, POST, multipart).
  - [x] Implement standardized response and error handling using a custom `ApiException`.
  - [x] Refactor `auth.dart` to use the new `ApiHelper`.
  - [x] Refactor `other_apis.dart` to use the new `ApiHelper`.
  - [x] Refactor `services_apis.dart` to use the new `ApiHelper`.
- [x] **Implement Public Content API Calls:**
  - [x] Implement `get_countries` in `other_apis.dart`.
  - [x] Implement `get_branches` in `other_apis.dart`.
  - [x] Implement `get_work_cities` in `other_apis.dart`.
  - [ ] Create a page/widget to display terms (`get_terms`).

## Phase 2: Core Feature Implementation

- [x] **Authentication:**
  - [x] Connect `LoginForm` UI to the `login` method.
  - [x] Implement the full Sign-Up flow, including `sms_api` and `register` calls.
  - [x] Implement the password strength indicator UI.
  - [x] Implement the Forgot Password flow.
  - [ ] Implement the Nafath verification flow.
  - [x] Implement `update_user_data` in the profile section.

- [x] **Services & Subscriptions:**
  - [x] Implement dynamic category selection logic in `insert_new_service.dart`.
  - [x] Implement appointment booking logic (date/time selection, availability check).
  - [x] Implement subscription entitlement checks (`have_balance` logic).
  - [x] Implement transaction/request creation (`upsert_transaction`).
  - [x] Implement viewing transaction list and details, including comments.
  - [x] Implement the full subscription purchase flow.

- [x] **Meetings:**
  - [x] Create UI for listing and viewing meetings.
  - [x] Implement API calls for `get_meetings` and `join_meeting`.
  - [ ] Implement API call for `create_meeting`.
  - [ ] Integrate a video conferencing SDK (e.g., LiveKit).

- [ ] **Other Features:**
  - [ ] Implement Referral code generation and viewing.
  - [ ] Implement Service Rating submission.
  - [ ] Implement Support Ticket (Issue) creation and viewing. 