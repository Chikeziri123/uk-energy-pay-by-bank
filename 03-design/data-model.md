# Data Model: ERD and Data Dictionary

Project Bridge: Pay by Bank for Energy Bills

Version 0.2 (January 2027). Changes from 0.1 are listed in section 6.

![Entity relationship diagram](../images/erd.png)

Source file: [erd.drawio](erd.drawio). Related: [Data flow diagrams](data-flow-diagram.md), [Business rules](../02-requirements/business-rules.md), [Functional specification](../02-requirements/fsd.md), [PostgreSQL schema](../06-data/schema.sql).

## 1. Purpose

This model turns the data stores in the DFD into database tables. It is the design for the PostgreSQL tables and the synthetic data in [06-data](../06-data/). Types are PostgreSQL types.

## 2. Tables and where they come from

| Table | DFD store | What one row is |
|---|---|---|
| customer_account | D1 Customer accounts | One energy account |
| consent | D2 Consents | One Pay by Bank consent given by a customer |
| consent_event | D2 Consents | One change to a consent (audit trail) |
| bill | D3 Bills and collection schedule | One monthly bill and its collection date |
| payment_request | D4 Payments | One attempt to collect a bill |
| reconciliation_exception | D5 Exceptions queue | One payment that could not be matched |
| notification | Not a store in the DFD, needed for N-01 to N-08 | One message sent to a customer |
| collections_case | Not a store in the DFD, needed for FR-09 and FR-10 | One case handed to the Collections team |
| refund | D4 Payments | One refund of a payment, from the API's POST /refunds (FR-13) |

## 3. Relationships

| Relationship | Type | Why |
|---|---|---|
| customer_account to consent | One to zero or many | A customer can have past consents as well as the active one |
| customer_account to bill | One to zero or many | One bill per month |
| customer_account to notification | One to zero or many | Many messages over time |
| customer_account to collections_case | One to zero or many | An account may go to collections more than once |
| consent to consent_event | One to zero or many | Every change is logged (NFR-06) |
| consent to payment_request | One to zero or many | Every collection uses the consent active at the time |
| bill to payment_request | One to zero or many | A bill can have a first attempt and a retry (RUL-12) |
| payment_request to reconciliation_exception | One to zero or one | Only unmatched payments get an exception. A payment with an unknown reference has no payment_request at all (G-04) |
| payment_request to collections_case | One to zero or one | A case is opened from the failed payment that triggered it |
| payment_request to refund | One to zero or many | A payment can be partly refunded more than once |

## 4. Data dictionary

### customer_account

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| account_id | varchar(12) | PK | No | Account number, for example ACC-100245 | |
| email | varchar(254) | | Yes | Customer email. If empty, notices go by SMS | RUL-07 |
| mobile | varchar(20) | | Yes | Mobile number for SMS | RUL-07, RUL-15 |
| customer_type | varchar(20) | | No | domestic, business or prepayment | RUL-19 |
| payment_method | varchar(20) | | No | direct_debit, pay_by_bank, pay_on_receipt or prepayment | RUL-05, RUL-06 |
| current_balance | numeric(10,2) | | No | Balance in pounds. Positive means the customer owes money | FR-11 |
| psr_flag | boolean | | No | On the Priority Services Register | RUL-19 |
| vulnerability_flag | boolean | | No | Financial vulnerability flag | RUL-17, RUL-19 |
| in_pilot | boolean | | No | Selected for the pilot group | FR-01 |
| created_at | timestamptz | | No | When the account was created | |

### consent

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| consent_id | uuid | PK | No | Internal consent ID | |
| account_id | varchar(12) | FK | No | The account the consent belongs to | |
| provider_consent_ref | varchar(64) | UQ | No | Reference from the Pay by Bank provider. No bank login details are stored | NFR-01 |
| bank_name | varchar(80) | | No | Customer's bank | FR-04 |
| max_per_payment | numeric(10,2) | | No | Maximum per payment set by the customer | RUL-02 |
| payments_per_month | smallint | | No | Periodic limit, normally 2 (one payment plus one retry) | RUL-03 |
| status | varchar(12) | | No | active, revoked or expired | RUL-05 |
| valid_from | date | | No | Start of consent | |
| valid_to | date | | No | End of consent, 3 years after start | RUL-04 |
| revoked_at | timestamptz | | Yes | When the consent was revoked, if it was | RUL-05 |
| created_at | timestamptz | | No | When the record was created | |

### consent_event

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| event_id | bigint | PK | No | Event ID | |
| consent_id | uuid | FK | No | The consent that changed | |
| event_type | varchar(20) | | No | created, limits_changed, revoked, expired or renewed | FR-04, FR-05 |
| event_source | varchar(20) | | No | customer_web, customer_app, bank, system or provider | NFR-06 |
| event_at | timestamptz | | No | When it happened | NFR-04, NFR-06 |

### bill

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| bill_id | varchar(14) | PK | No | Bill reference in the format BLyymm-nnnnnn, for example BL2702-100245 (collection month, then the account number). The API examples show a longer illustrative reference, BILL-2027-01-0245 | |
| account_id | varchar(12) | FK | No | The account billed | |
| bill_date | date | | No | Date the bill was issued | |
| amount_due | numeric(10,2) | | No | Amount due in pounds | FR-07, FR-08 |
| collection_date | date | | No | Date the payment will be collected | RUL-07 |
| status | varchar(12) | | No | open, part_paid, paid or overdue | FR-08 |

### payment_request

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| payment_id | uuid | PK | No | Payment attempt ID | |
| bill_id | varchar(14) | FK | No | The bill being collected | |
| consent_id | uuid | FK | No | The consent used | |
| attempt_number | smallint | | No | 1 for the first attempt, 2 for the retry. Technical errors do not add an attempt | RUL-12, DT-02 |
| amount_requested | numeric(10,2) | | No | Amount asked for. Never more than max_per_payment | RUL-09, FR-08 |
| status | varchar(12) | | No | pending, paid or failed | FR-07 |
| failure_reason | varchar(30) | | Yes | insufficient_funds, consent_revoked, consent_expired, account_closed or technical_error | RUL-13, DT-02 |
| provider_payment_ref | varchar(64) | | Yes | Payment reference from the provider | FR-11 |
| requested_at | timestamptz | | No | When the request was sent | NFR-06 |
| settled_at | timestamptz | | Yes | When the bank confirmed payment | |
| matched_at | timestamptz | | Yes | When it was matched to the account | RUL-10 |

### reconciliation_exception

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| exception_id | bigint | PK | No | Exception ID | |
| payment_id | uuid | FK | Yes | The payment request, if one matches. Empty when the payment reference is unknown | FR-11 |
| provider_payment_ref | varchar(64) | | No | Payment reference received from the provider | FR-11 |
| amount | numeric(10,2) | | No | Amount received in pounds | FR-11 |
| reason | varchar(40) | | No | Why it could not be matched | FR-11 |
| status | varchar(12) | | No | open or resolved | |
| opened_at | timestamptz | | No | When it entered the queue | |
| resolved_at | timestamptz | | Yes | When Finance resolved it | |
| resolved_by | varchar(40) | | Yes | Finance user who resolved it | |

### notification

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| notification_id | bigint | PK | No | Notification ID | |
| account_id | varchar(12) | FK | No | The account messaged | |
| template_code | varchar(5) | | No | N-01 to N-08, each approved by Compliance | BR-12 |
| channel | varchar(10) | | No | email, app, sms or post | RUL-07 |
| sent_at | timestamptz | | No | When it was sent | |

### collections_case

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| case_id | bigint | PK | No | Case ID | |
| account_id | varchar(12) | FK | No | The account | |
| payment_id | uuid | FK | No | The failed payment that opened the case | |
| case_type | varchar(20) | | No | agent_contact (vulnerable customer) or collections (second failure) | RUL-14, RUL-17 |
| payment_plan_agreed | boolean | | No | Whether a payment plan was agreed | RUL-18 |
| status | varchar(12) | | No | open or closed | |
| opened_at | timestamptz | | No | When the case was opened | |
| closed_at | timestamptz | | Yes | When it was closed | |

### refund

| Column | Type | Key | Null | Description | Rule or FR |
|---|---|---|---|---|---|
| refund_id | varchar(32) | PK | No | Refund reference from the provider | FR-13 |
| payment_id | uuid | FK | No | The payment being refunded | FR-13 |
| amount | numeric(10,2) | | No | Refund amount in pounds | FR-13 |
| status | varchar(12) | | No | pending, paid or failed | FR-13 |
| requested_at | timestamptz | | No | When the refund was requested | |

## 5. Design notes

- No bank account numbers, sort codes or login details are stored. The provider holds them and the supplier keeps only the provider's references (NFR-01, NFR-02).
- Money is stored as numeric(10,2) in pounds, never as a floating point number, so totals reconcile exactly.
- Allowed values (status, channel and so on) are enforced with check constraints in [schema.sql](../06-data/schema.sql).

## 6. Change history

| Version | ID | Change | Found by |
|---|---|---|---|
| 0.2 | G-01 | refund table added | API-to-database mapping |
| 0.2 | G-02 | 'provider' added to consent_event.event_source | API-to-database mapping |
| 0.2 | G-03 | 'prepayment' added to customer_account.payment_method | Building the synthetic data |
| 0.2 | G-04 | reconciliation_exception.payment_id made optional, provider_payment_ref and amount added | Building the synthetic data |
| 0.1 | | First version | |
