# API Specification and API-to-Database Mapping

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Document owner | Chikeziri Nnodum, Business Analyst |
| Version | 0.1 (draft) |
| Specification | [openapi.yaml](openapi.yaml) (OpenAPI 3.0.3) |
| Related documents | [Functional specification](../02-requirements/fsd.md), [Business rules](../02-requirements/business-rules.md), [Data model](../03-design/data-model.md), [Sequence diagrams](../03-design/sequence-and-state.md) |

![OpenAPI specification in Swagger Editor, part 1](../images/swagger-editor-1.png)

![OpenAPI specification in Swagger Editor, part 2](../images/swagger-editor-2.png)

![OpenAPI specification in Swagger Editor, part 3](../images/swagger-editor-3.png)

## 1. Purpose

The specification describes how the billing platform talks to the Pay by Bank provider. The mapping below shows where each API field is stored in the database, so developers, testers and data analysts agree on what every field means.

The provider API is simulated for this case study. It is not the API of any real provider.

## 2. Endpoints

| Method | Path | Called by | What it does | FR |
|---|---|---|---|---|
| POST | /consents | Billing platform | Creates a consent request and returns the bank link | FR-03 |
| GET | /consents/{consentId} | Billing platform | Gets a consent's status and limits | FR-04 |
| DELETE | /consents/{consentId} | Billing platform | Revokes a consent when the customer cancels | FR-04 |
| POST | /payments | Billing platform | Requests a payment under a consent | FR-07, FR-08 |
| GET | /payments/{paymentId} | Billing platform | Checks a payment result if a webhook is missed | FR-09, NFR-07 |
| POST | /refunds | Billing platform | Refunds a payment by Faster Payments | FR-13 |
| POST | /webhooks/consent-events | Provider | Tells the billing platform a consent was approved, changed, revoked or expired | FR-05 |
| POST | /webhooks/payment-events | Provider | Tells the billing platform a payment was paid or failed | FR-09, FR-11 |

## 3. Design decisions

| Decision | Reason |
|---|---|
| Money sent as text with two decimals, for example "120.00" | Avoids rounding errors. Stored as numeric(10,2) |
| Idempotency-Key header on every POST | A repeated call after a timeout must not take a payment twice |
| Results sent by webhook, with GET as a back-up | Payments settle in seconds, but a missed webhook must never leave a payment unknown (NFR-07) |
| Webhooks signed with X-Signature | The billing platform only trusts events that really came from the provider |
| Provider checks limits and returns 422 before sending | Matches RUL-09: never request more than the customer's maximum |
| Only provider references stored, never bank details | NFR-01 and NFR-02 |

## 4. API-to-database mapping

### 4.1 POST /consents (request) and Consent (response)

| API field | Direction | Table.column | Transformation | Rule or FR |
|---|---|---|---|---|
| account_reference | Out | customer_account.account_id | None | FR-03 |
| max_per_payment.amount | Out | consent.max_per_payment | Text "180.00" to numeric 180.00 | RUL-02 |
| max_per_payment.currency | Out | Not stored | Always GBP | |
| payments_per_month | Out | consent.payments_per_month | None | RUL-03 |
| valid_from | Out | consent.valid_from | None | RUL-04 |
| valid_to | Out | consent.valid_to | valid_from plus 3 years minus 1 day | RUL-04 |
| redirect_url | Out | Not stored | Configuration value | |
| consent_id | In | consent.provider_consent_ref | None. Must be unique | NFR-01 |
| status | In | consent.status | pending is not stored (no record until approved). active, revoked, expired stored as they are. rejected means no record is created | FR-03 |
| bank_name | In | consent.bank_name | None | FR-04 |
| authorisation_url | In | Not stored | Used once to send the customer to their bank | FR-03 |
| revoked_at | In | consent.revoked_at | None | RUL-05 |
| created_at | In | consent.created_at | None | |

### 4.2 Consent webhook

| API field | Table.column | Transformation | Rule or FR |
|---|---|---|---|
| consent_id | consent_event.consent_id | Look up consent.consent_id using provider_consent_ref | NFR-06 |
| event_type | consent_event.event_type | approved stored as created. rejected not stored, because no consent record exists. Others stored as they are | FR-05 |
| source | consent_event.event_source | None | NFR-06 |
| occurred_at | consent_event.event_at | None | NFR-04 |
| event_type = revoked or expired | consent.status, customer_account.payment_method | Set consent.status. Set payment_method to pay_on_receipt | RUL-05 |
| event_type = approved | customer_account.payment_method | Set to pay_by_bank and end the Direct Debit | RUL-06 |

### 4.3 POST /payments (request) and Payment (response)

| API field | Direction | Table.column | Transformation | Rule or FR |
|---|---|---|---|---|
| consent_id | Out | consent.provider_consent_ref | Read from the active consent | FR-07 |
| amount.amount | Out | payment_request.amount_requested | Lower of bill.amount_due and consent.max_per_payment | RUL-08, RUL-09 |
| reference | Out | bill.bill_id | None | FR-11 |
| Idempotency-Key | Out | Not stored | New UUID per attempt | |
| payment_id | In | payment_request.provider_payment_ref | None | FR-11 |
| status | In | payment_request.status | None | FR-07 |
| created_at | In | payment_request.requested_at | None | NFR-06 |
| Not in API | | payment_request.attempt_number | 1 for first attempt, 2 for retry. Technical errors keep the same number | RUL-12, DT-02 |

### 4.4 Payment webhook

| API field | Table.column | Transformation | Rule or FR |
|---|---|---|---|
| payment_id | payment_request.provider_payment_ref | Used to find the row | FR-11 |
| status | payment_request.status | None | FR-07 |
| failure_reason | payment_request.failure_reason | None. Values match the data model | RUL-13, DT-02 |
| settled_at | payment_request.settled_at | None | |
| status = paid | payment_request.matched_at, customer_account.current_balance, bill.status | Set matched_at, reduce the balance, set bill to paid or part_paid | RUL-10 |
| payment_id not found | reconciliation_exception | Create an exception with reason "unknown payment reference" | FR-11 |
| status = failed | notification, collections_case | Send N-04. Open a case if it is the second failure or the customer is vulnerable | RUL-14, RUL-15, RUL-17 |

### 4.5 POST /refunds

| API field | Direction | Table.column | Transformation | Rule or FR |
|---|---|---|---|---|
| payment_id | Out | payment_request.provider_payment_ref | None | FR-13 |
| amount.amount | Out | Not in current data model | Refund amount from the billing platform | FR-13 |
| refund_id, status | In | Not in current data model | See gap G-01 | FR-13 |

## 5. Error handling

| HTTP code | Meaning | What the billing platform does | Rule |
|---|---|---|---|
| 400 | Bad request | Log and alert the Payments team. Do not retry | NFR-06 |
| 401 | Token or signature invalid | Refresh the token and try once. Reject unsigned webhooks | |
| 404 | Consent or payment not found | Raise an exception for review | FR-11 |
| 409 | Idempotency-Key reused | Use GET to read the original result | |
| 422 | Breaks a consent rule | Do not retry. Follow DT-01 or DT-03 | RUL-09 |
| 503 | Provider or bank unavailable | Retry the same day. Does not count as an attempt | DT-02, NFR-07 |

## 6. Gaps found

| ID | Gap | Proposed fix | Owner |
|---|---|---|---|
| G-01 | The data model has no table for refunds, so refund_id and refund status from the API cannot be stored | Add a refund table (refund_id, payment_id, amount, status, requested_at) in the next data model version | Business Analyst, Data |
| G-02 | consent_event.event_source allows customer_web and system, but the provider sends provider. The values do not match | Add provider to the allowed values of event_source | Business Analyst, Data |

## 7. Postman tests

The collection [postman-collection.json](postman-collection.json) calls every endpoint in the specification against a Postman mock server built from the saved examples. Each test name shows the rule or requirement it checks.

![Postman run results, part 1](../images/postman-run-1.png)

![Postman run results, part 2](../images/postman-run-2.png)

![Postman run results, part 3](../images/postman-run-3.png)

| Measure | Result |
|---|---|
| Requests | 9 |
| Tests | 34 |
| Passed | 34 |
| Failed | 0 |
| Errors | 0 |
| Average response time | 337 ms (mock server) |
| Run date | 1 January 2027 |

| Request | What the tests check | Rule or FR |
|---|---|---|
| 01 Create consent | 201, consent pending, £180 limit, 2 payments a month, no bank details returned | FR-03, RUL-02, RUL-03, NFR-01 |
| 02 Get consent after approval | 200, consent active, valid for 3 years | FR-04, RUL-04 |
| 03 Request payment within limit | 201, £120 in the right format, not above the £180 limit | FR-07, RUL-09 |
| 04 Request payment above limit | 422 AMOUNT_ABOVE_LIMIT for £210 | RUL-09 |
| 05 Get payment result | 200, paid, settlement time recorded | NFR-07 |
| 06 Refund a payment | 201, linked to the original payment | FR-13 |
| 07 Revoke consent | 204 | FR-04, RUL-05 |
| 08 Consent webhook | 204, allowed event type, signed | FR-05 |
| 09 Payment webhook | 204, failure reason handled by DT-02, signed | FR-09 |

To run it yourself: import the collection into Postman, create a mock server from it, paste the mock URL into the collection variable `baseUrl`, then run the collection.