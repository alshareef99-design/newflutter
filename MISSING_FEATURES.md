# Missing Features Analysis (from FEATURES2.md)

This document outlines the key features and API endpoints discovered in `FEATURES2.md` that have not yet been implemented in the Flutter application. This serves as a supplement to the `TODO.md` file for future development planning.

---

## 1. Enhanced Profile & User Management

This is the largest area of unimplemented features, focusing on expanding the user's profile beyond basic data.

*   **Family Data Management:**
    *   **Description:** Users should be able to add, view, and update information for their family members.
    *   **Missing API Calls:**
        *   `GET /lsc_api.lsc_api.get_profile_data.get_family_data`
        *   `POST /lsc_api.lsc_api.update_user_data.upsert_family_data`

*   **Power of Attorney:**
    *   **Description:** A dedicated feature for users to fill out and submit a Power of Attorney form.
    *   **Missing API Calls:**
        *   `GET /lsc_api.lsc_api.get_power_of_attorny.get_power_of_attorny`
        *   `POST /lsc_api.lsc_api.create_power_of_attorny.create_power_of_attorny`

*   **User Document Library:**
    *   **Description:** A section where users can view a library of their personal legal documents.
    *   **Missing API Calls:**
        *   `GET /lsc_api.lsc_api.lib_docs.get_lib_docs`
        *   `POST /lsc_api.lsc_api.lib_docs.get_doc_content`

*   **View User Signature:**
    *   **Description:** The ability for a user to view their saved signature within their profile.
    *   **Missing API Calls:**
        *   `GET /lsc_api.lsc_api.get_signature.get_signature`

*   **Account Disabling:**
    *   **Description:** A user-initiated process to disable their own account.
    *   **Missing API Calls:**
        *   `POST /lsc_api.lsc_api.disable_user.disable_user`

---

## 2. Deeper Referral System

The existing `TODO.md` has a general item for referrals, but `FEATURES2.md` outlines a more detailed system.

*   **Referral Summary & User List:**
    *   **Description:** Users should have a dashboard to see their referral statistics (total referrals, rewards) and a list of users who have used their code.
    *   **Missing API Calls:**
        *   `GET /lsc_api.lsc_api.referral_code.get_referral_summary`
        *   `GET /lsc_api.lsc_api.referral_code.get_referral_users_list`

---

## 3. Service Request Details and Management

While the creation and listing of requests are done, the detailed interaction is incomplete.

*   **Transaction Commenting:**
    *   **Description:** A core feature allowing users to view a detailed history of a service request and see all associated comments.
    *   **Missing API Calls:**
        *   `POST /lsc_api.lsc_api.get_transactions.get_transaction_comments`

*   **Re-opening Transactions:**
    *   **Description:** Functionality to reopen a service request that was previously marked as "Done" or "Cancelled".
    *   **Missing API Calls:**
        *   `POST /lsc_api.lsc_api.upsert_transaction.reopen_transaction`

---

## 4. Miscellaneous Features

This section covers various smaller features discovered in the documentation.

*   **Legal Documents & Terms:**
    *   **Description:** Pages to display legal documents like "Terms and Conditions" or a general "Contract Template".
    *   **Missing API Calls:**
        *   `GET /lsc_api.lsc_api.get_terms.get_terms`
        *   `GET /lsc_api.lsc_api.get_terms.get_contract_template`

*   **Service Ratings:**
    *   **Description:** A system for users to rate a completed service, which involves first fetching the specific rating criteria.
    *   **Missing API Calls:**
        *   `GET /api/method/get_rating_items`
        *   `POST /lsc_api.lsc_api.client_rating.set_client_rating` (and/or `/submit_client_ratings`)

*   **Manual Payment Status Check:**
    *   **Description:** A mechanism to check the status of a payment, which could be useful if the automatic callback fails.
    *   **Missing API Calls:**
        *   `GET /lsc_api.lsc_api.get_payment_status.get_payment_status`

*   **Refunds:**
    *   **Description:** A feature to request or check the status of a refund.
    *   **Missing API Calls:**
        *   `GET /lsc_api.lsc_api.get_payment_status.refund` 