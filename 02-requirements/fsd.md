# Functional Specification

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Document owner | Chikeziri Nnodum, Business Analyst |
| Version | 0.1 (draft) |
| Status | Pending review by Billing Platform Owner, Digital lead, QA lead and Compliance (simulated) |
| Related documents | [BRD](brd.md), [Business rules](business-rules.md) |

## 1. Purpose

This document describes what the system must do to meet the requirements in the BRD. Each functional requirement (FR) links back to a business requirement (BR) and the business rules (RUL) it applies. The acceptance criteria use Given / When / Then so they can be turned straight into test cases.

## 2. Systems involved

| System | Role |
|---|---|
| Customer web account and app | Where the customer sets up and manages Pay by Bank |
| Pay by Bank provider (PISP) | Sends the consent and payment requests to the customer's bank and returns results. Holds the consent token |
| Customer's bank | Approves consent, applies the limits, and makes the payment by Faster Payments |
| Billing platform | Holds accounts, bills, payment method and collection schedule |
| Payments and reconciliation service | Matches payments to accounts and runs the exceptions queue |
| Collections system | Manages arrears, payment plans and agent contact |
| Customer notifications service | Sends email, app notifications and SMS |
| Agent desktop | Where staff see the customer's payment history |

## 3. Example customer used in this document

| Item | Value |
|---|---|
| Account | ACC-100245 |
| Average monthly bill over the last 12 months | £120 |
| Suggested maximum per payment (150%, rounded up to nearest £10) | £180 |
| Collection date | 1st of each month |
| Vulnerability flag | None |

## 4. Functional requirements

### FR-01: Check eligibility before offering Pay by Bank

**Links:** BR-13, BR-09, RUL-19

The system checks the account before showing the Pay by Bank option. The option is only shown if the customer is not on the Priority Services Register, has no vulnerability flag, is not a prepayment or business customer, and the account is in the pilot group.

**Acceptance criteria**

- **Given** a customer is in the pilot group with no vulnerability flag, **when** they open "Payment method" in their account, **then** Pay by Bank is shown as an option.
- **Given** a customer is on the Priority Services Register, **when** they open "Payment method", **then** Pay by Bank is not shown and their current method stays as it is.
- **Given** a customer chooses a bank that does not support commercial VRP, **when** they try to continue, **then** the system tells them their bank is not supported yet and keeps their Direct Debit.

### FR-02: Suggest payment limits

**Links:** BR-02, RUL-02, RUL-03

The system calculates a suggested maximum per payment from the last 12 months of bills and shows it before the customer goes to their bank.

**Acceptance criteria**

- **Given** account ACC-100245 has an average monthly bill of £120, **when** the customer starts setup, **then** the system suggests a maximum per payment of £180 and one payment per month plus one retry.
- **Given** an account has less than 12 months of bills, **when** the customer starts setup, **then** the system uses the average of the bills available.
- **Given** the suggested limits are shown, **when** the customer reads them, **then** the screen explains in plain English that they can change the limits in their banking app.

### FR-03: Set up and authorise Pay by Bank

**Links:** BR-01, RUL-01, RUL-04, RUL-06, NFR-01, NFR-04

The customer logs in, chooses their bank and is sent to their banking app to approve the consent. The supplier never sees or stores bank login details.

**Acceptance criteria**

- **Given** a logged-in eligible customer, **when** they choose their bank and confirm, **then** they are sent to their banking app with the suggested limits and a validity of 3 years.
- **Given** the customer approves the consent in their banking app, **when** they return to the supplier's site, **then** the account shows Pay by Bank as active, the Direct Debit is cancelled, and a confirmation email is sent.
- **Given** the customer cancels in their banking app, **when** they return, **then** the account keeps its current payment method and the customer is told nothing has changed.
- **Given** setup is complete, **when** the consent is stored, **then** only the provider's consent ID is saved in the billing platform, not any bank details.

### FR-04: View, change, pause and cancel

**Links:** BR-03, RUL-04, RUL-05

**Acceptance criteria**

- **Given** Pay by Bank is active, **when** the customer opens "Payment method", **then** they see the bank name, the limits, the next collection date and amount, and the consent end date.
- **Given** the customer chooses "Change limits", **when** they confirm, **then** they are sent to their banking app to approve the new limits.
- **Given** the customer chooses "Cancel Pay by Bank", **when** they confirm, **then** the consent is revoked through the provider, the account moves to pay on receipt, and the customer is told how to set up a new method.
- **Given** a consent will expire in 30 days, **when** the daily check runs, **then** the customer is sent a reminder to renew it.

### FR-05: Detect consent changes made at the bank

**Links:** BR-04, RUL-05, NFR-04

**Acceptance criteria**

- **Given** the customer revokes consent in their banking app, **when** the provider reports the change, **then** the billing platform updates the account within 5 minutes and moves it to pay on receipt.
- **Given** a consent has been revoked, **when** the next collection date arrives, **then** no payment is requested.

### FR-06: Send notice before each collection

**Links:** BR-05, BR-12, RUL-07

**Acceptance criteria**

- **Given** a collection of £120 is due on 1 February, **when** it is 5 working days before, **then** the customer is sent the amount and date by email and app notification.
- **Given** the account has no email address, **when** the notice is due, **then** it is sent by SMS.
- **Given** any Pay by Bank message, **when** it is sent, **then** it uses a template approved by Compliance.

### FR-07: Request a collection within the limits

**Links:** BR-06, RUL-08, RUL-11, DT-01

**Acceptance criteria**

- **Given** an active consent, a bill of £120 and a limit of £180, **when** the collection date arrives, **then** the system requests £120 through the provider.
- **Given** the bank confirms the payment, **when** the confirmation is received, **then** the payment status, consent ID, amount and time are stored.
- **Given** this month's payment has already been taken, **when** another collection is triggered, **then** no request is made and the case goes to the Billing exceptions list.

### FR-08: Handle a bill above the limit

**Links:** BR-06, RUL-09, DT-03

**Acceptance criteria**

- **Given** a bill of £210 and a limit of £180, **when** the notice is sent, **then** it tells the customer £180 will be collected and asks them to approve a higher limit or pay the £30 another way.
- **Given** the customer approves a higher limit before the collection date, **when** the date arrives, **then** the full £210 is requested.
- **Given** the customer does nothing, **when** the date arrives, **then** £180 is requested and the £30 balance moves to collections after 14 days if unpaid.
- **Given** any bill, **when** a payment is requested, **then** the amount is never more than the customer's maximum per payment.

### FR-09: Handle a failed payment

**Links:** BR-07, RUL-12 to RUL-16, DT-02, NFR-07

**Acceptance criteria**

- **Given** a payment fails for insufficient funds on the first attempt, **when** the result is received, **then** the customer is told by email and SMS the same day and one retry is scheduled 3 working days later.
- **Given** the retry also fails, **when** the result is received, **then** no more attempts are made, the account moves to collections, and the customer is sent a card payment link and an offer of a payment plan.
- **Given** a payment fails because consent was revoked or expired, **when** the result is received, **then** no retry is scheduled and the account moves to pay on receipt.
- **Given** the provider or bank is unavailable, **when** a request cannot be sent, **then** it is retried the same day once the service is back, it does not count as an attempt, and an alert is raised to the Payments team.
- **Given** any failed payment, **when** it is processed, **then** no failed payment fee is charged.

### FR-10: Check for vulnerability before any retry or contact

**Links:** BR-08, RUL-17, RUL-18

**Acceptance criteria**

- **Given** a customer was flagged as vulnerable after joining the pilot, **when** their payment fails, **then** no retry is scheduled and a task is created for a trained agent to contact them.
- **Given** the agent has spoken to the customer, **when** a payment plan is agreed, **then** further collections follow the plan.

### FR-11: Match payments to accounts

**Links:** BR-10, RUL-10, RUL-11

**Acceptance criteria**

- **Given** a successful payment with a known consent ID, **when** it is received, **then** it is matched to the account the same day and the balance is updated.
- **Given** a payment cannot be matched, **when** the daily reconciliation runs, **then** it is placed in the exceptions queue for Finance and no arrears letter is sent for that account until it is resolved.

### FR-12: One payment history for staff

**Links:** BR-11

**Acceptance criteria**

- **Given** an agent opens a customer account, **when** they view payments, **then** Direct Debit, card and Pay by Bank payments appear in one list with date, method, amount and status.
- **Given** a Pay by Bank payment failed, **when** the agent views it, **then** they see the failure reason and whether a retry is scheduled.

### FR-13: Refunds by Faster Payments

**Links:** BR-14

**Acceptance criteria**

- **Given** a Pay by Bank customer is owed a refund, **when** the refund is approved, **then** it is paid back to the same bank account by Faster Payments and the customer is notified.

### FR-14: Daily pilot report

**Links:** BR-16, BR-17

**Acceptance criteria**

- **Given** the end of each day, **when** the report runs, **then** it shows new consents, revoked consents, collections requested, collections paid, failures by reason, retries, and unmatched payments.

### FR-15: Offer Pay by Bank to pay-on-receipt customers

**Links:** BR-15, BR-12, RUL-19, FR-01, FR-02, FR-03

The system adds a Pay by Bank prompt to bills and payment reminders for eligible customers who pay on receipt, with a link to set it up.

**Acceptance criteria**

- **Given** an eligible customer who pays on receipt, **when** their bill or payment reminder is created, **then** it includes a short Pay by Bank message and a link to set it up.
- **Given** a customer who is not eligible under RUL-19, **when** their bill or payment reminder is created, **then** no Pay by Bank prompt is included.
- **Given** the customer clicks the link, **when** they log in, **then** they land on the Pay by Bank setup page with their suggested limits shown (FR-02, FR-03).
- **Given** any Pay by Bank prompt, **when** it is added to a bill or reminder, **then** it uses wording approved by Compliance.

## 5. Customer notifications

| ID | Trigger | Channel | Linked FR |
|---|---|---|---|
| N-01 | Pay by Bank set up | Email | FR-03 |
| N-02 | Collection notice, 5 working days before | Email and app (SMS if no email) | FR-06 |
| N-03 | Bill above limit | Email and app | FR-08 |
| N-04 | Payment failed | Email and SMS | FR-09 |
| N-05 | Consent revoked or cancelled | Email | FR-04, FR-05 |
| N-06 | Consent expires in 30 days | Email and app | FR-04 |
| N-07 | Refund paid | Email | FR-13 |
| N-08 | Pay by Bank prompt on bill or payment reminder | Bill and reminder (email or post) | FR-15 |

## 6. Out of scope

- Prepayment, business and card-on-file customers (BR-19)
- Customer choice of collection date (BR-18, Could, later phase)
- Bank-specific screens, which are controlled by each bank