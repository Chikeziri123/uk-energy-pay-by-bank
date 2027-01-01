# Business Rules and Decision Tables

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Document owner | Chikeziri Nnodum, Business Analyst |
| Version | 0.1 (draft) |
| Status | Pending review by Billing, Collections, Compliance and Vulnerability leads (simulated) |
| Related documents | [BRD](brd.md), [Stakeholder register](../01-discovery/stakeholder-register.md), [As-is process](../01-discovery/as-is-process.md) |

## 1. Purpose

The BRD says what the business needs. This document says exactly how the system must behave in each situation. Each rule has an ID so it can be traced to requirements, user stories and test cases.

Figures marked **(assumption)** are project assumptions for this case study. They would be confirmed with the named owner before build.

## 2. Consent rules

| ID | Rule | Owner | BRD link |
|---|---|---|---|
| RUL-01 | A customer can only set up Pay by Bank from their online account or the app, after logging in. | Digital | BR-01 |
| RUL-02 | The supplier suggests a maximum per payment of 150% of the customer's average monthly bill over the last 12 months, rounded up to the nearest £10 (assumption). The customer can change it in their banking app. | Billing | BR-02, R-03 |
| RUL-03 | The suggested periodic limit is one maximum payment per calendar month, plus one retry (see section 4). | Billing | BR-02 |
| RUL-04 | Consent is requested with a validity of 3 years (assumption). The customer is reminded 30 days before it expires. | Digital | BR-03 |
| RUL-05 | If the customer revokes consent in their banking app, the account moves to "pay on receipt" status the same day and the customer is told how to set up a new payment method. | Billing | BR-04 |
| RUL-06 | A customer cannot hold an active Direct Debit and an active Pay by Bank consent for the same account at the same time. Setting up one ends the other. | Billing | BR-09 |

## 3. Collection rules

| ID | Rule | Owner | BRD link |
|---|---|---|---|
| RUL-07 | The customer is told the amount and date of each collection at least 5 working days before it is taken (assumption, in line with Direct Debit practice). Working days are Monday to Friday, excluding England and Wales bank holidays. Notice is sent by email and app notification, or by SMS if there is no email address on the account. All wording is approved by Compliance. | Billing | BR-05, BR-12 |
| RUL-08 | If the bill amount is within the consent limits, the payment is requested on the agreed collection date. | Billing | BR-06 |
| RUL-09 | If the bill amount is above the maximum per payment, a payment is requested up to the limit only. The customer is asked to approve a higher limit or pay the difference another way. | Billing | BR-06 |
| RUL-10 | A successful payment is matched to the customer's account the same day. Payments that cannot be matched go to an exceptions queue for Finance to review. | Finance | BR-10, R-06 |
| RUL-11 | Every payment request and bank response is stored with the consent ID, amount, timestamp and status for reconciliation and audit. | Finance | NFR-06 |

## 4. Failure and retry rules

| ID | Rule | Owner | BRD link |
|---|---|---|---|
| RUL-12 | If a payment fails for insufficient funds, the system retries once, 3 working days later (assumption). Working days are Monday to Friday, excluding England and Wales bank holidays (added after UAT defect DEF-02). | Collections | BR-07 |
| RUL-13 | No payment is retried if the failure reason is "consent revoked", "consent expired" or "account closed". | Collections | BR-07 |
| RUL-14 | After a second failure, no further automatic attempt is made. The account moves to the existing collections journey and the customer is offered a card payment link and a payment plan. | Collections | BR-07 |
| RUL-15 | The customer is told about every failed payment by email and SMS on the same day, with what happens next. | Collections | BR-07 |
| RUL-16 | No failed payment fee is charged for Pay by Bank failures during the pilot. | Finance | BR-07 |

## 5. Vulnerability, eligibility and pricing rules

| ID | Rule | Owner | BRD link |
|---|---|---|---|
| RUL-17 | If a customer is flagged as vulnerable after joining the pilot (added to the Priority Services Register or given a financial vulnerability flag), no automatic retry is made. A trained agent contacts them first. | Vulnerability lead | BR-08 |
| RUL-18 | If a customer is flagged as vulnerable after joining the pilot, they are offered a payment plan based on their ability to pay before any further collection attempt. | Vulnerability lead | BR-08 |
| RUL-19 | The pilot excludes customers on the Priority Services Register or with a vulnerability flag, prepayment customers, business customers, and customers whose bank does not support commercial VRP. These customers keep their current payment method, including Direct Debit. | Product | BR-09, BR-13, BR-19 |
| RUL-20 | During the pilot, Pay by Bank customers pay the same tariff as Direct Debit customers. Compliance confirms this is cost-reflective before launch. | Compliance | R-05 |

## 6. Decision tables

### DT-01: Should a payment be requested on the collection date?

| Consent active? | Bill within max per payment? | Monthly limit left? | Outcome | Rules |
|---|---|---|---|---|
| No | Any | Any | Do not request. Move to pay on receipt and notify the customer | RUL-05 |
| Yes | Yes | Yes | Request payment | RUL-08 |
| Yes | No | Yes | Request up to the limit. Ask the customer for a higher limit or to pay the difference another way | RUL-09 |
| Yes | Yes | No | Do not request. Collect next period or ask the customer to pay manually | RUL-03 |

### DT-02: What happens after a failed payment?

| Failure reason | Attempt number | Flagged vulnerable after joining? | Outcome | Rules |
|---|---|---|---|---|
| Insufficient funds | 1 | No | Retry in 3 working days and notify the customer | RUL-12, RUL-15 |
| Insufficient funds | 1 | Yes | No retry. Agent contacts the customer | RUL-17 |
| Insufficient funds | 2 | Any | No retry. Move to collections and offer card link and payment plan | RUL-14 |
| Consent revoked or expired | Any | Any | No retry. Move to pay on receipt and notify the customer | RUL-05, RUL-13 |
| Account closed | Any | Any | No retry. Move to collections | RUL-13, RUL-14 |
| Technical error (bank or provider) | Any | Any | Retry the same day once the service is back. Does not count as an attempt | RUL-11 |

### DT-03: The bill is higher than the customer's limit

| Customer approves a higher limit before the collection date? | Customer pays the difference another way? | Outcome | Rules |
|---|---|---|---|
| Yes | Not needed | Request the full amount on the collection date | RUL-08, RUL-09 |
| No | Yes | Request the amount up to the limit and record the separate payment | RUL-09, RUL-11 |
| No | No | Request up to the limit. Balance goes to collections after 14 days (assumption) | RUL-09, RUL-14 |

## 7. Open points

| ID | Point | Owner |
|---|---|---|
| OP-01 | Confirm the 150% suggested limit with Billing using real bill variation data | Billing |
| OP-02 | Confirm with Compliance that the 5 working day notice meets Ofgem's requirements | Compliance |
| OP-03 | Confirm how technical errors are reported by the Pay by Bank provider | Payments |
| OP-04 | Compliance to confirm that charging Pay by Bank customers the Direct Debit tariff is cost-reflective under Ofgem's payment method rules (R-05) | Compliance |

## 8. BRD open questions answered

| BRD question | Answered by | Answer in short |
|---|---|---|
| Q-01: Notice before each collection, and channel | RUL-07 | 5 working days, by email and app notification, SMS if no email |
| Q-02: Bills above the limit | RUL-09, DT-03 | Collect up to the limit, ask for a higher limit or the difference |
| Q-03: Retries for a rejected payment | RUL-12 to RUL-14, DT-02 | One retry after 3 working days, then collections |
| Q-04: Same price as Direct Debit | RUL-20, OP-04 | Yes during the pilot, subject to Compliance check |
| Q-05: Who is excluded from the pilot | RUL-19 | Vulnerable, prepayment, business and non-cVRP bank customers |