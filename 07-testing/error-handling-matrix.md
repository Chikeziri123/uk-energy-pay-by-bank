# Error-Handling Matrix

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Document owner | Chikeziri Nnodum, Business Analyst |
| Version | 0.1 |
| Related documents | [Business rules](../02-requirements/business-rules.md), [Functional specification](../02-requirements/fsd.md), [API-to-database mapping](../05-api/api-to-database-mapping.md), [UAT plan and results](uat-plan-and-results.md) |

## 1. Purpose

This matrix lists what can go wrong in the Pay by Bank journey, how the system notices, what it does, what the customer and staff see, and which test proves it. It joins the business rules, the API error codes and the data model in one place.

## 2. Customer journey errors

| ID | Scenario | How it is detected | System action | Customer told | Staff action | Rule or FR | Test |
|---|---|---|---|---|---|---|---|
| E-01 | Customer not eligible (PSR, prepayment, business) | Eligibility check on customer_account | Pay by Bank option not shown | Nothing. Current method shown as normal | None | RUL-19, FR-01 | TC-01 |
| E-02 | Customer's bank does not support commercial VRP | Provider returns no supported bank | Setup stops, Direct Debit kept | "Your bank does not support Pay by Bank yet" | None | BR-09, FR-01 | TC-01 |
| E-03 | Customer cancels or does not approve in banking app | Consent webhook with event_type rejected, or customer returns without approval | No consent record created, current method kept | "Nothing has changed" | None | FR-03 | TC-03 |
| E-04 | Customer revokes consent in banking app | Consent webhook, event_type revoked, source bank | consent.status set to revoked, account moved to pay on receipt within 5 minutes | N-05 with how to set up a new method | None | RUL-05, FR-05, NFR-04 | TC-05 |
| E-05 | Consent expires | Consent webhook, event_type expired | consent.status set to expired, account moved to pay on receipt | N-06 sent 30 days before, N-05 on expiry | None | RUL-04, FR-04 | TC-04 |
| E-06 | Bill is above the customer's maximum | Bill run compares amount_due with max_per_payment | Request capped at the limit | N-03 asking for a higher limit or the balance another way | Balance to collections after 14 days if unpaid | RUL-09, DT-03, FR-08 | TC-08 |

## 3. Payment errors

| ID | Scenario | How it is detected | System action | Customer told | Staff action | Rule or FR | Test |
|---|---|---|---|---|---|---|---|
| E-07 | Insufficient funds, first attempt | Payment webhook, failure_reason insufficient_funds, attempt 1 | One retry scheduled 3 working days later | N-04 by email and SMS the same day | None | RUL-12, RUL-15, FR-09 | TC-09 |
| E-08 | Insufficient funds, retry | Payment webhook, attempt 2 failed | No more attempts. collections_case opened | N-04 with card link and payment plan offer | Collections team contacts customer | RUL-14, FR-09 | TC-09 |
| E-09 | Payment fails for a customer flagged vulnerable after joining | vulnerability_flag checked before any retry | No retry. agent_contact case opened | Contact from a trained agent | Agent agrees a payment plan | RUL-17, RUL-18, FR-10 | TC-10 |
| E-10 | Payment fails because consent was revoked or expired | failure_reason consent_revoked or consent_expired | No retry. Account moved to pay on receipt | N-05 | None | RUL-13, DT-02 | TC-09 |
| E-11 | Account closed at the bank | failure_reason account_closed | No retry. collections_case opened | N-04 | Collections team contacts customer | RUL-13, RUL-14 | TC-09 |
| E-12 | Request above the limit reaches the provider | Provider returns 422 AMOUNT_ABOVE_LIMIT. Database trigger also blocks it | Request not sent, logged, alert to Payments team | Nothing until resolved | Payments team investigates the bill run | RUL-09 | TC-08 |

## 4. Technical errors

| ID | Scenario | How it is detected | System action | Customer told | Staff action | Rule or FR | Test |
|---|---|---|---|---|---|---|---|
| E-13 | Provider or bank unavailable | HTTP 503 from the provider | Retried the same day once the service is back. Not counted as an attempt | Nothing | Payments team alerted | DT-02, NFR-07 | TC-09 |
| E-14 | Payment webhook not received | No webhook 1 hour after the request (assumption) | Billing platform calls GET /payments/{paymentId} | Nothing | None unless GET also fails | NFR-07 | TC-09 |
| E-15 | Same request sent twice after a timeout | Idempotency-Key already used | Provider returns the original result (409 if the body differs). No second payment | Nothing | None | NFR-07 | TC-07 |
| E-16 | Webhook signature invalid | X-Signature check fails | Webhook rejected with 401 and logged | Nothing | Security and Payments teams alerted | NFR-02 | TC-05 |
| E-17 | Payment received with an unknown reference | No payment_request matches provider_payment_ref | reconciliation_exception opened. No arrears letter for that account | Nothing | Finance resolves the exception | FR-11 | TC-11 |
| E-18 | Token expired | HTTP 401 from the provider | Token refreshed and the request tried once more | Nothing | Alert if the second try fails | NFR-07 | TC-07 |

## 5. Coverage

All 18 scenarios are covered by at least one UAT test case. E-12 is also enforced by the database trigger in [schema.sql](../06-data/schema.sql), and E-12, E-15 and the webhook scenarios were exercised against the mock server in the [Postman run](../05-api/api-to-database-mapping.md#7-postman-tests).
