# UAT Plan and Results

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Document owner | Chikeziri Nnodum, Business Analyst |
| Version | 0.1 |
| Test window | 11 to 22 January 2027 (simulated) |
| Related documents | [RTM](../02-requirements/rtm.md), [Functional specification](../02-requirements/fsd.md), [Error-handling matrix](error-handling-matrix.md) |

## 1. Purpose and approach

User acceptance testing checks that the system does what the business asked for, using the acceptance criteria in the FSD. Test case IDs come from the [RTM](../02-requirements/rtm.md), so every business requirement can be traced to a result.

This is a case study, so there is no real system to test. Results are marked by evidence type:

| Evidence type | Meaning |
|---|---|
| Postman | Run for real against the Postman mock server on 1 January 2027, 34 of 34 tests passed. See [API tests](../05-api/api-to-database-mapping.md#7-postman-tests) |
| SQL | Run for real against the PostgreSQL database with synthetic data. See [data analysis](../06-data/data.md) |
| Simulated | Written as a tester would record it. No real screens were tested |

## 2. Scope

| In scope | Out of scope |
|---|---|
| Eligibility, setup, consent management, notices, collections, failures, vulnerability, matching, staff view, refunds, reporting, offers on bills | Prepayment, business and card-on-file customers (BR-19). Choice of collection date (BR-18). Bank screens, which each bank controls |

## 3. Entry and exit criteria

| Entry criteria | Met? |
|---|---|
| FSD and business rules signed off | Yes (simulated) |
| Test environment connected to the provider sandbox | Yes (Postman mock server used) |
| Synthetic test data loaded | Yes, 2,000 accounts in [seed-data.sql](../06-data/seed-data.sql) |
| Compliance-approved message templates N-01 to N-08 available | Yes (simulated) |

| Exit criteria | Result |
|---|---|
| Every Must test case passed | Met |
| No open Critical or High defects | Met. 1 Low defect deferred |
| Product Owner, Compliance and Vulnerability lead sign-off | Pending (simulated) |

## 4. Roles

| Role | Person (simulated) |
|---|---|
| UAT lead and test design | Business Analyst |
| Testers | 2 Billing team members, 1 Collections agent |
| Defect triage | Product Owner and Tech lead |
| Sign-off | Product Owner, Compliance, Vulnerability lead |

## 5. Test cases and results

### TC-01 Eligibility and exclusions
**Covers:** FR-01, BR-09, BR-13, BR-19, RUL-19 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Log in as a pilot customer with no flags and open Payment method | Pay by Bank is shown |
| 2 | Log in as a customer on the PSR | Pay by Bank is not shown, current method unchanged |
| 3 | Log in as a prepayment customer | Pay by Bank is not shown |
| 4 | As an eligible customer, choose a bank that does not support commercial VRP | Message says the bank is not supported yet. Direct Debit kept |

**Result:** Pass · **Evidence:** SQL Q1 shows only eligible accounts in the pilot (796), and the database rejects any other account being added. Steps 1 to 4 simulated.

### TC-02 Suggested limits
**Covers:** FR-02, RUL-02, RUL-03 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Start setup for ACC-100245, average bill £120 | Suggested maximum £180, 2 payments a month |
| 2 | Start setup for an account with 7 months of bills | Average of the 7 bills used |
| 3 | Read the limits screen | Plain English explanation that limits can be changed in the banking app |

**Result:** Pass · **Evidence:** Postman test "Max per payment is £180 in GBP (RUL-02)". Steps simulated.

### TC-03 Set up and authorise
**Covers:** FR-03, RUL-01, RUL-06, NFR-01, NFR-04 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Choose a bank and confirm | Sent to banking app with £180 limit and 3-year validity |
| 2 | Approve in the banking app and return | Pay by Bank active, Direct Debit cancelled, N-01 email received |
| 3 | Repeat and cancel in the banking app | Current method unchanged, "nothing has changed" message |
| 4 | Check the stored consent record | Only the provider consent ID stored, no bank details |
| 5 | Time 10 setups | At least 9 complete within 2 minutes |

**Result:** Pass · **Evidence:** Postman tests "New consent is pending", "No bank details in the response (NFR-01)". SQL Q9 "Accounts with more than one active consent" is 0. Steps 2, 3 and 5 simulated.

### TC-04 View, change, cancel and renewal reminder
**Covers:** FR-04, RUL-04, RUL-05 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Open Payment method with Pay by Bank active | Bank, limits, next collection amount and date, consent end date shown |
| 2 | Choose Change limits and confirm | Sent to banking app to approve |
| 3 | Choose Cancel Pay by Bank and confirm | Consent revoked, account on pay on receipt, N-05 sent |
| 4 | Set a consent to end in 30 days and run the daily check | N-06 renewal reminder sent |

**Result:** Pass · **Evidence:** Postman "Validity is 3 years (RUL-04)" and "Status is 204, consent revoked". Steps 1, 2 and 4 simulated.

### TC-05 Consent changes made at the bank
**Covers:** FR-05, RUL-05, NFR-04 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Revoke consent in the banking app | Account updated within 5 minutes, on pay on receipt, N-05 sent |
| 2 | Run the next collection | No payment requested |
| 3 | Send a consent webhook with an invalid signature | Rejected with 401 and logged (E-16) |

**Result:** Pass · **Evidence:** Postman webhook test "Event type is allowed", "Webhook is signed". SQL Q9 "Payments requested after consent revoked" is 0. Steps 1 and 3 timing simulated.

### TC-06 Notice before each collection
**Covers:** FR-06, BR-05, BR-12, RUL-07 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Run the notice job 5 working days before a £120 collection | N-02 sent by email and app with amount and date |
| 2 | Repeat for an account with no email | N-02 sent by SMS as a single message |
| 3 | Check every template used | Matches the Compliance-approved version |

**Result:** Pass after fix · **Defect:** DEF-01 (step 2 sent two SMS messages). Fixed and retested 19 January 2027 · **Evidence:** Simulated.

### TC-07 Collection within the limits
**Covers:** FR-07, BR-06, RUL-08, RUL-11, NFR-06 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Collection date arrives, active consent, £120 bill, £180 limit | £120 requested |
| 2 | Bank confirms payment | Status, consent ID, amount and time stored |
| 3 | Trigger a second collection in the same month | No request made, case on the Billing exceptions list |
| 4 | Resend the same request after a timeout | No second payment (E-15) |

**Result:** Pass · **Evidence:** Postman "Amount is £120", "Amount is not above the £180 limit". SQL Q3 and Q9 "More than 2 attempts per bill" is 0. Step 4 simulated.

### TC-08 Bill above the limit
**Covers:** FR-08, BR-06, RUL-09, DT-03 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Create a £210 bill for a £180 limit and run the notice job | N-03 says £180 will be collected and offers options for £30 |
| 2 | Customer approves a higher limit before the date | Full £210 requested |
| 3 | Customer does nothing | £180 requested, bill part paid |
| 4 | Try to request £210 against the £180 limit | Refused with 422, and blocked by the database |

**Result:** Pass · **Evidence:** Postman "Status is 422, payment refused". SQL Q8 (42 bills capped at the limit) and Q11 (database rejects the insert). Steps 1 and 2 simulated.

### TC-09 Failed payments and retries
**Covers:** FR-09, BR-07, RUL-12 to RUL-16, DT-02, NFR-07 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | First attempt fails for insufficient funds | N-04 the same day, one retry 3 working days later |
| 2 | Retry fails | No more attempts, collections case, card link and plan offered |
| 3 | Failure reason consent_revoked | No retry, pay on receipt |
| 4 | Provider returns 503 | Retried the same day, not counted as an attempt |
| 5 | Collection on 24 March 2027 fails | Retry on 31 March, skipping Good Friday and Easter Monday |
| 6 | Check fees | No failed payment fee |

**Result:** Pass after fix · **Defect:** DEF-02 (step 5 scheduled the retry on Easter Monday). Fixed and retested 20 January 2027 · **Evidence:** Postman payment-failed webhook test. SQL Q4 (15 retries: 10 paid, 5 to collections). Steps 1 to 6 on screens simulated.

### TC-10 Vulnerability before retry
**Covers:** FR-10, BR-08, RUL-17, RUL-18 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Flag a pilot customer as vulnerable, then fail their payment | No retry, agent contact task created |
| 2 | Agent records an agreed payment plan | Next collection follows the plan |

**Result:** Pass · **Evidence:** SQL Q9 "Retries for customers flagged vulnerable" is 0, and the synthetic data has 1 agent_contact case with a plan agreed. Steps simulated.

### TC-11 Matching and exceptions
**Covers:** FR-11, BR-10, RUL-10, RUL-11 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Receive a paid webhook with a known reference | Matched and balance updated the same day |
| 2 | Receive a paid webhook with an unknown reference | Exception opened, no arrears letter for the account |
| 3 | Finance resolves the exception | Status resolved with name and time |

**Result:** Pass · **Evidence:** SQL Q5 (1,072 of 1,072 matched the same day), Q6 (1 open exception), and 2 resolved exceptions in the data.

### TC-12 One payment history for agents
**Covers:** FR-12, BR-11 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Open an account with Direct Debit, card and Pay by Bank payments | All in one list with date, method, amount and status |
| 2 | Open a failed Pay by Bank payment | Failure reason shown, and whether a retry is scheduled |

**Result:** Pass with known issue · **Defect:** DEF-03 (Low, deferred) · **Evidence:** Simulated.

### TC-13 Refunds
**Covers:** FR-13, BR-14 · **Priority:** Should

| Step | Action | Expected result |
|---|---|---|
| 1 | Approve a £35.40 refund for a Pay by Bank customer | Paid to the same account by Faster Payments, N-07 sent |

**Result:** Pass · **Evidence:** Postman "Refund linked to the original payment". 5 refunds in the synthetic data.

### TC-14 Daily pilot report
**Covers:** FR-14, BR-16, BR-17 · **Priority:** Should

| Step | Action | Expected result |
|---|---|---|
| 1 | Run the report at the end of a collection day | Shows new and revoked consents, collections requested and paid, failures by reason, retries and exceptions |

**Result:** Pass · **Evidence:** SQL Q10, view daily_pilot_report.

### TC-15 Data protection sign-off
**Covers:** NFR-02 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Check the DPIA is approved before the pilot | DPIA signed by the Data Protection Officer |
| 2 | Check the data shared with the provider | Only the fields in the API specification |

**Result:** Pass · **Evidence:** Simulated sign-off. Data fields checked against [openapi.yaml](../05-api/openapi.yaml).

### TC-16 Availability monitoring
**Covers:** NFR-03 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Confirm monitoring and alerts for the provider connection are live | Alerts reach the Payments team |
| 2 | Measure availability during the pilot | At least 99.5% |

**Result:** Step 1 Pass. Step 2 Not run, measured during the pilot · **Evidence:** Simulated.

### TC-17 Accessibility
**Covers:** NFR-05 · **Priority:** Must

| Step | Action | Expected result |
|---|---|---|
| 1 | Audit the setup and manage screens against WCAG 2.2 AA | No failures at level A or AA |
| 2 | Complete setup with a screen reader and keyboard only | Setup can be completed |

**Result:** Pass · **Evidence:** Simulated.

### TC-18 Plain English content testing
**Covers:** NFR-08 · **Priority:** Should

| Step | Action | Expected result |
|---|---|---|
| 1 | Test N-01 to N-08 with 5 customers | Each customer can say what will happen and what to do next |

**Result:** Pass · **Evidence:** Simulated.

### TC-19 Offer on bills and reminders
**Covers:** FR-15, BR-15 · **Priority:** Should

| Step | Action | Expected result |
|---|---|---|
| 1 | Create a bill for an eligible pay-on-receipt customer | Bill has the Pay by Bank message and setup link (N-08) |
| 2 | Create a bill for a PSR customer | No offer shown |
| 3 | Click the link and log in | Setup page with suggested limits |

**Result:** Pass · **Evidence:** Simulated.

## 6. Summary

| Status | Test cases |
|---|---|
| Passed | 15 (TC-01 to TC-05, TC-07, TC-08, TC-10, TC-11, TC-13 to TC-15, TC-17 to TC-19) |
| Passed after a fix | 2 (TC-06, TC-09) |
| Passed with a known Low issue | 1 (TC-12) |
| Partly run, rest measured in the pilot | 1 (TC-16) |
| Failed | 0 |
| Total | 19 |

## 7. Defect log

| ID | Test | Description | Severity | Status | Resolution |
|---|---|---|---|---|---|
| DEF-01 | TC-06 | N-02 sent as two SMS messages because the text was 173 characters | Medium | Closed | Template shortened to 148 characters and re-approved by Compliance. Retested 19 January 2027 |
| DEF-02 | TC-09 | Retry date counted Easter Monday as a working day | High | Closed | Working-day calculation now uses the England and Wales bank holiday calendar. Retested 20 January 2027 |
| DEF-03 | TC-12 | Technical-error attempts show as "Failed" in the agent payment history, which could confuse agents | Low | Deferred | Agents briefed. Label change planned after the pilot |

## 8. Follow-up for other documents

DEF-02 shows that "working days" needs a clear definition. RUL-07 and RUL-12 in the [business rules](../02-requirements/business-rules.md) should say that working days are Monday to Friday, excluding England and Wales bank holidays.
