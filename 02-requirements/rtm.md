# Requirements Traceability Matrix

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Document owner | Chikeziri Nnodum, Business Analyst |
| Version | 0.1 (draft) |
| Related documents | [BRD](brd.md), [Business rules](business-rules.md), [Functional specification](fsd.md) |

## 1. Purpose

This matrix traces each business requirement to the business rules, functional requirements and test cases that deliver it. It shows that nothing has been missed and that every requirement can be tested. Test case IDs are planned and will be written in [07-testing](../07-testing/).

## 2. Business requirements

| BR | Priority | Requirement in short | Business rules | Functional requirements | Test cases | Status |
|---|---|---|---|---|---|---|
| BR-01 | Must | Set up and authorise on web and app | RUL-01 | FR-03 | TC-03 | Specified |
| BR-02 | Must | Customer chooses limits, with a suggestion | RUL-02, RUL-03 | FR-02 | TC-02 | Specified |
| BR-03 | Must | View, change, pause and cancel | RUL-04, RUL-05 | FR-04 | TC-04 | Specified |
| BR-04 | Must | Detect cancellations made at the bank | RUL-05 | FR-05 | TC-05 | Specified |
| BR-05 | Must | Notice of amount and date before collection | RUL-07 | FR-06 | TC-06 | Specified |
| BR-06 | Must | Never collect above the limit | RUL-08, RUL-09, DT-01, DT-03 | FR-07, FR-08 | TC-07, TC-08 | Specified |
| BR-07 | Must | Retry and contact rules for failed payments | RUL-12 to RUL-16, DT-02 | FR-09 | TC-09 | Specified |
| BR-08 | Must | Check vulnerability before retry or contact | RUL-17, RUL-18 | FR-10 | TC-10 | Specified |
| BR-09 | Must | Keep Direct Debit for unsupported banks or customers who decline | RUL-06, RUL-19 | FR-01, FR-03 | TC-01, TC-03 | Specified |
| BR-10 | Must | Match payments the same day, exceptions queue | RUL-10, RUL-11 | FR-11 | TC-11 | Specified |
| BR-11 | Must | One payment history for staff | None | FR-12 | TC-12 | Specified |
| BR-12 | Must | Compliance approves all communications | RUL-07 | FR-06 | TC-06 | Specified |
| BR-13 | Must | Pilot eligibility rules and exclusions | RUL-19 | FR-01 | TC-01 | Specified |
| BR-14 | Should | Refunds by Faster Payments | None | FR-13 | TC-13 | Specified |
| BR-15 | Should | Offer Pay by Bank to pay-on-receipt customers on bills and reminders | RUL-19 | FR-15 | TC-19 | Specified |
| BR-16 | Should | Daily report on consents, collections and reconciliation | None | FR-14 | TC-14 | Specified |
| BR-17 | Should | Track pilot results against baselines | None | FR-14 | TC-14 | Specified, benefits tracked in [08-pilot](../08-pilot/) |
| BR-18 | Could | Customer chooses collection date | None | None | None | Out of scope this phase |
| BR-19 | Won't | Card-on-file, business and prepayment customers | RUL-19 | FR-01 | TC-01 | Excluded, exclusion tested |

## 3. Non-functional requirements

| NFR | Requirement in short | Delivered by | Test cases | Status |
|---|---|---|---|---|
| NFR-01 | Supplier never stores bank login details | FR-03 | TC-03 | Specified |
| NFR-02 | Share only necessary data, DPIA before pilot | DPIA (Compliance) | TC-15 (DPIA sign-off check) | Planned |
| NFR-03 | 99.5% availability during the pilot | Provider and platform monitoring | TC-16 (availability monitoring) | Planned |
| NFR-04 | 90% of setups within 2 minutes, consent sync within 5 minutes | FR-03, FR-05 | TC-03, TC-05 | Specified |
| NFR-05 | WCAG 2.2 AA | All customer screens | TC-17 (accessibility audit) | Planned |
| NFR-06 | Log every consent change, collection and rejection | RUL-11, FR-07 | TC-07 | Specified |
| NFR-07 | Retry if provider is down, never fail silently | FR-09 | TC-09 | Specified |
| NFR-08 | Plain English wording, tested with customers | FR-06 and notifications N-01 to N-08 | TC-18 (content testing) | Planned |

## 4. Rules not tied to a single BR

| Rule | Why it exists | Linked to |
|---|---|---|
| RUL-20 | Same tariff as Direct Debit during the pilot, subject to Compliance check | Risk R-05, open point OP-04 |

## 5. Coverage summary

| Measure | Count |
|---|---|
| Business requirements in scope (BR-01 to BR-17) | 17 |
| Traced to at least one FR and test case | 17 |
| Gaps | 0 (BR-15 closed by FR-15, see A-01) |
| Out of scope or excluded | 2 (BR-18, BR-19) |

## 6. Actions

| ID | Action | Owner | Status |
|---|---|---|---|
| A-01 | Add a functional requirement for BR-15 to the FSD and a test case TC-19 | Business Analyst | Done, 23 December 2026 (FR-15 added) |