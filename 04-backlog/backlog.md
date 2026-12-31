# Product Backlog

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Owner | Chikeziri Nnodum, Business Analyst, with the Product Owner (simulated) |
| Version | 0.1 |
| Tool | Jira, project key PB (screenshots in [images](../images/)) |
| Related documents | [Functional specification](../02-requirements/fsd.md), [RTM](../02-requirements/rtm.md), [Business rules](../02-requirements/business-rules.md) |

## 1. Purpose

The backlog breaks the functional requirements into epics and user stories the delivery team can build and test. Each story links to its FR and rules, so it can be traced through the [RTM](../02-requirements/rtm.md). Full acceptance criteria are in the FSD. The criteria below are the ones each story must pass.

## 2. Epics

| Epic | Name | Goal | Covers | Stories | Points |
|---|---|---|---|---|---|
| EP-1 | Eligibility and setup | Customers in the pilot can set up Pay by Bank with suggested limits | FR-01, FR-02, FR-03 | US-01, US-02, US-03 | 14 |
| EP-2 | Manage consent | Customers can view, change and cancel Pay by Bank, and bank-side changes are picked up | FR-04, FR-05 | US-04, US-05, US-06 | 13 |
| EP-3 | Collections and notices | Bills are collected within the consent limits with notice before each collection | FR-06, FR-07, FR-08, FR-15 | US-07, US-08, US-09, US-10 | 15 |
| EP-4 | Failed payments and vulnerability | Failed payments follow the retry rules, with vulnerable customers protected | FR-09, FR-10 | US-11, US-12, US-13 | 10 |
| EP-5 | Reconciliation, staff view and reporting | Payments are matched the same day and staff and managers can see what is happening | FR-11, FR-12, FR-13, FR-14 | US-14, US-15, US-16, US-17 | 14 |

## 3. User stories

### EP-1: Eligibility and setup

#### US-01: Only show Pay by Bank to eligible customers

As a customer in the pilot, I want to see Pay by Bank only if my account and bank can use it, so that I do not start a setup that will fail.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 3 | 1 | FR-01 | RUL-19 |

**Acceptance criteria**

- **Given** I am in the pilot with no vulnerability flag, **when** I open Payment method, **then** Pay by Bank is shown.
- **Given** I am on the Priority Services Register, **when** I open Payment method, **then** Pay by Bank is not shown.
- **Given** my bank does not support commercial VRP, **when** I choose it, **then** I am told it is not supported yet and my Direct Debit stays.

#### US-02: Suggest payment limits from bill history

As a customer, I want a suggested maximum payment based on my last 12 months of bills, so that my limit is high enough for winter bills.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 3 | 1 | FR-02 | RUL-02, RUL-03 |

**Acceptance criteria**

- **Given** my average monthly bill is £120, **when** I start setup, **then** a maximum of £180 is suggested.
- **Given** I have less than 12 months of bills, **when** I start setup, **then** the average of the bills I have is used.

#### US-03: Approve Pay by Bank in my banking app

As a customer, I want to approve Pay by Bank in my own banking app, so that I stay in control and never share my bank login with the supplier.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 8 | 1 | FR-03 | RUL-01, RUL-04, RUL-06, NFR-01 |

**Acceptance criteria**

- **Given** I approve the consent in my banking app, **when** I return, **then** Pay by Bank shows as active, my Direct Debit is cancelled and I get email N-01.
- **Given** I cancel in my banking app, **when** I return, **then** my current payment method is unchanged.
- **Given** setup is complete, **when** the consent is stored, **then** only the provider consent ID is saved.

### EP-2: Manage consent

#### US-04: View and change my Pay by Bank details

As a customer, I want to see my bank, limits, next collection and consent end date, and change my limits, so that I know what will be taken.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 5 | 2 | FR-04 | RUL-04 |

**Acceptance criteria**

- **Given** Pay by Bank is active, **when** I open Payment method, **then** I see bank, limits, next collection amount and date, and end date.
- **Given** I choose Change limits, **when** I confirm, **then** I am sent to my banking app to approve them.
- **Given** my consent ends in 30 days, **when** the daily check runs, **then** I am sent a renewal reminder N-06.

#### US-05: Cancel Pay by Bank

As a customer, I want to cancel Pay by Bank from my account, so that no more payments are taken.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 3 | 2 | FR-04 | RUL-05 |

**Acceptance criteria**

- **Given** I choose Cancel Pay by Bank, **when** I confirm, **then** the consent is revoked, my account moves to pay on receipt and I am told how to set up a new method.

#### US-06: Pick up cancellations made at the bank

As the Billing team, we want consent changes made in the customer's bank to update the account within 5 minutes, so that we never request a payment that will be refused.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 5 | 2 | FR-05 | RUL-05, NFR-04 |

**Acceptance criteria**

- **Given** the customer revokes consent in their bank, **when** the provider reports it, **then** the account updates within 5 minutes and moves to pay on receipt.
- **Given** a consent is revoked, **when** the collection date arrives, **then** no payment is requested.

### EP-3: Collections and notices

#### US-07: Notice before each collection

As a customer, I want to be told the amount and date 5 working days before each collection, so that I can make sure the money is there.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 3 | 2 | FR-06 | RUL-07, BR-12 |

**Acceptance criteria**

- **Given** a collection of £120 is due on 1 February, **when** it is 5 working days before, **then** I get notice N-02 by email and app.
- **Given** I have no email address, **when** the notice is due, **then** it is sent by SMS.

#### US-08: Request collections within the consent limits

As the Billing team, we want payments requested only within the consent limits, so that payments are not refused and customers are not overcharged.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 5 | 2 | FR-07 | RUL-08, RUL-11, DT-01 |

**Acceptance criteria**

- **Given** an active consent, a £120 bill and a £180 limit, **when** the collection date arrives, **then** £120 is requested.
- **Given** the bank confirms payment, **when** the result arrives, **then** status, consent ID, amount and time are stored.

#### US-09: Handle a bill above my limit

As a customer whose bill is above my limit, I want to be told before collection and given options, so that I am not surprised by a part payment.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 5 | 3 | FR-08 | RUL-09, DT-03 |

**Acceptance criteria**

- **Given** a £210 bill and a £180 limit, **when** notice is sent, **then** I am told £180 will be collected and offered a higher limit or another way to pay £30.
- **Given** I do nothing, **when** the date arrives, **then** £180 is requested and never more than my limit.

#### US-10: Offer Pay by Bank on bills and reminders

As an eligible pay-on-receipt customer, I want to see a Pay by Bank offer on my bill, so that I can switch easily.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Should | 2 | 3 | FR-15 | RUL-19, BR-15 |

**Acceptance criteria**

- **Given** I am eligible and pay on receipt, **when** my bill is created, **then** it has a Pay by Bank message and setup link.
- **Given** I am not eligible, **when** my bill is created, **then** no offer is shown.

### EP-4: Failed payments and vulnerability

#### US-11: One controlled retry after insufficient funds

As the Collections team, we want one retry 3 working days after a failure for insufficient funds, then a handover to collections, so that customers are not hit with repeated attempts.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 5 | 3 | FR-09 | RUL-12, RUL-13, RUL-14, DT-02 |

**Acceptance criteria**

- **Given** a first attempt fails for insufficient funds, **when** the result arrives, **then** one retry is scheduled in 3 working days.
- **Given** the retry fails, **when** the result arrives, **then** the account moves to collections with a card link and payment plan offer.
- **Given** consent was revoked or expired, **when** the payment fails, **then** no retry is scheduled.

#### US-12: Tell the customer the same day a payment fails

As a customer, I want to be told the same day if a payment fails and what happens next, so that I can act before the retry.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 2 | 3 | FR-09 | RUL-15, RUL-16 |

**Acceptance criteria**

- **Given** a payment fails, **when** it is processed, **then** I get N-04 by email and SMS the same day and no fee is charged.

#### US-13: Protect vulnerable customers before any retry

As the Vulnerability lead, I want customers flagged as vulnerable after joining to be contacted by an agent before any retry, so that we meet our duty of care.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 3 | 3 | FR-10 | RUL-17, RUL-18 |

**Acceptance criteria**

- **Given** a customer was flagged vulnerable after joining, **when** their payment fails, **then** no retry is scheduled and an agent task is created.
- **Given** a payment plan is agreed, **when** the next collection is due, **then** it follows the plan.

### EP-5: Reconciliation, staff view and reporting

#### US-14: Match payments the same day

As Finance, we want payments matched to accounts the same day and unmatched ones held in a queue, so that no customer gets a wrong arrears letter.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 5 | 1 | FR-11 | RUL-10, RUL-11 |

**Acceptance criteria**

- **Given** a successful payment with a known consent ID, **when** it arrives, **then** it is matched the same day.
- **Given** a payment cannot be matched, **when** reconciliation runs, **then** it goes to the exceptions queue and no arrears letter is sent.

#### US-15: One payment history for agents

As a contact centre agent, I want to see Direct Debit, card and Pay by Bank payments in one list, so that I can answer payment questions on the first call.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Must | 3 | 3 | FR-12 | BR-11 |

**Acceptance criteria**

- **Given** I open an account, **when** I view payments, **then** all methods show in one list with date, method, amount and status.
- **Given** a Pay by Bank payment failed, **when** I view it, **then** I see the reason and whether a retry is scheduled.

#### US-16: Refunds by Faster Payments

As a Pay by Bank customer, I want refunds paid back to my bank by Faster Payments, so that I get my money quickly.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Should | 3 | 3 | FR-13 | BR-14 |

**Acceptance criteria**

- **Given** I am owed a refund, **when** it is approved, **then** it is paid to the same bank account by Faster Payments and I get N-07.

#### US-17: Daily pilot report

As the Product Owner, I want a daily report on consents, collections, failures and exceptions, so that I can track the pilot against its objectives.

| Priority | Points | Sprint | FR | Rules |
|---|---|---|---|---|
| Should | 3 | 3 | FR-14 | BR-16, BR-17 |

**Acceptance criteria**

- **Given** the end of the day, **when** the report runs, **then** it shows new and revoked consents, collections requested and paid, failures by reason, retries and unmatched payments.

## 4. Sprint plan

Two-week sprints, assuming a team velocity of about 25 points (assumption).

| Sprint | Goal | Stories | Points |
|---|---|---|---|
| 1 | A customer can set up Pay by Bank and payments can be matched | US-01, US-02, US-03, US-14 | 19 |
| 2 | Customers can manage consent and collections run within limits | US-04, US-05, US-06, US-07, US-08 | 21 |
| 3 | Failures, vulnerability, staff view and reporting are handled | US-09, US-10, US-11, US-12, US-13, US-15, US-16, US-17 | 26 |
| Total | | 17 stories | 66 |

## 5. Definition of Ready

- The story has a clear user, need and reason
- Acceptance criteria are written in Given / When / Then
- It links to an FR and the business rules that apply
- It is estimated and small enough to finish in one sprint
- Any open question with Compliance or Vulnerability is answered

## 6. Definition of Done

- All acceptance criteria pass
- Test cases in the RTM are run and passed
- Customer wording is approved by Compliance (BR-12)
- Screens meet WCAG 2.2 AA (NFR-05)
- Consent and payment events are logged (NFR-06)
- The Product Owner has accepted the story

## 7. Jira

The backlog was imported into Jira (project key PB) using [jira-import.csv](jira-import.csv). Epics are PB-1 to PB-5 and stories are PB-6 to PB-22, linked to their epics.

### Backlog with sprints

![Jira backlog, Sprints 1 and 2](../images/jira-backlog-1.png)

![Jira backlog, Sprint 3](../images/jira-backlog-2.png)

### Backlog ID to Jira key

| Backlog ID | Jira key | Backlog ID | Jira key |
|---|---|---|---|
| EP-1 | PB-1 | US-07 | PB-12 |
| EP-2 | PB-2 | US-08 | PB-13 |
| EP-3 | PB-3 | US-09 | PB-14 |
| EP-4 | PB-4 | US-10 | PB-15 |
| EP-5 | PB-5 | US-11 | PB-16 |
| US-01 | PB-6 | US-12 | PB-17 |
| US-02 | PB-7 | US-13 | PB-18 |
| US-03 | PB-8 | US-14 | PB-19 |
| US-04 | PB-9 | US-15 | PB-20 |
| US-05 | PB-10 | US-16 | PB-21 |
| US-06 | PB-11 | US-17 | PB-22 |