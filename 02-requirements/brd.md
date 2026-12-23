# Business Requirements Document

Project Bridge: Pay by Bank for Energy Bills

## 1. Document control

| Item | Detail |
|---|---|
| Version | 0.1 (draft) |
| Author | Chikeziri Nnodum, Business Analyst |
| Date | December 2026 |
| Status | Draft for review |

| Approver | Role | Status |
|---|---|---|
| Head of Billing and Payments | Sponsor | Pending |
| Product Owner, Digital Payments | Product owner | Pending |
| Compliance and Regulatory Manager | Compliance | Pending |

Approvals are simulated for this case study. No sign-offs are invented.

## 2. Purpose

This document sets out the business requirements for offering commercial Variable Recurring Payments (cVRP), branded "Pay by Bank", alongside Direct Debit. It covers what the business needs, not how it will be built. Functional detail is in the Functional Specification.

## 3. Background

Background, scope, stakeholders and baselines are set out in the [case study](../case-study.md), the [stakeholder register](../01-discovery/stakeholder-register.md) and the [as-is process](../01-discovery/as-is-process.md).

## 4. Business objectives

| ID | Objective | Target |
|---|---|---|
| OBJ-01 | Fewer failed collections | 1.5% or lower |
| OBJ-02 | Faster recovery of failed payments | 3 days or fewer |
| OBJ-03 | Fewer complaints about payment amounts | 10% of billing complaints or lower |
| OBJ-04 | Move pay-on-receipt customers to automatic payment | 15% of that group |
| OBJ-05 | Same-day reconciliation | 99.5% matched on the day |
| OBJ-06 | No harm to customers in vulnerable circumstances | Zero upheld complaints |
| OBJ-07 | Faster payment query resolution | 1 working day |

## 5. Business requirements

Priority uses MoSCoW: Must, Should, Could, Won't (this phase).

| ID | Requirement | Priority | Objective | Source |
|---|---|---|---|---|
| BR-01 | Customers must be able to set up Pay by Bank on the website and app, and authorise it in their own banking app. | Must | OBJ-01, OBJ-04 | SH-02 |
| BR-02 | Customers must be able to choose their payment limits, with a suggested limit based on their last 12 months of bills. | Must | OBJ-01, OBJ-03 | SH-02, SH-04 |
| BR-03 | Customers must be able to view, change, pause and cancel their Pay by Bank arrangement on the website and app. | Must | OBJ-03 | SH-03 |
| BR-04 | The supplier must detect when a customer cancels Pay by Bank from their bank and update the account before the next collection. | Must | OBJ-01 | SH-05 |
| BR-05 | Customers must be told the amount and date of each collection before it is taken. | Must | OBJ-03 | SH-03 |
| BR-06 | When a bill is higher than the customer's limit, the supplier must not collect above the limit, and must ask the customer to approve a higher limit or choose another way to pay. | Must | OBJ-01, OBJ-03 | SH-03, SH-04 |
| BR-07 | Rejected payments (not enough money, over the limit, cancelled, bank unavailable) must follow defined retry and contact rules. | Must | OBJ-02 | SH-04 |
| BR-08 | Customers in payment difficulty or on the Priority Services Register must be identified before any retry or contact and handled under vulnerability rules. | Must | OBJ-06 | SH-06 |
| BR-09 | Direct Debit must stay available for customers whose bank does not support cVRP or who choose not to switch. | Must | OBJ-01 | SH-01 |
| BR-10 | Pay by Bank payments must be matched to customer accounts on the day they are received, with unmatched items sent to an exceptions queue. | Must | OBJ-05 | SH-07 |
| BR-11 | Staff must see one payment history per customer across Direct Debit, card and Pay by Bank. | Must | OBJ-07 | SH-10 |
| BR-12 | All customer communications about Pay by Bank must be approved by Compliance before use. | Must | OBJ-06 | SH-03 |
| BR-13 | The pilot must invite customers selected by defined eligibility rules, and exclude customers who need extra support first. | Must | OBJ-04, OBJ-06 | SH-01, SH-06 |
| BR-14 | Credit balance refunds for Pay by Bank customers should be paid by Faster Payments to the customer's account. | Should | OBJ-07 | SH-07 |
| BR-15 | Pay-on-receipt customers should be offered Pay by Bank on their bill and in payment reminders. | Should | OBJ-04 | SH-02 |
| BR-16 | The business should receive a daily report on consents, collections, rejections, retries and reconciliation. | Should | OBJ-01, OBJ-02, OBJ-05 | SH-01, SH-07 |
| BR-17 | Pilot results should be tracked against the baselines for every objective. | Should | All | SH-01 |
| BR-18 | Customers could choose their preferred collection date. | Could | OBJ-03 | SH-02 |
| BR-19 | Card-on-file payments, business customers and prepayment customers are not part of this phase. | Won't | None | SH-01 |

## 6. Non-functional requirements

| ID | Category | Requirement | Priority |
|---|---|---|---|
| NFR-01 | Security | The supplier must never see or store customer bank login details. Consent tokens are held by the payment provider. | Must |
| NFR-02 | Data protection | Only the data needed for each purpose is shared with the payment provider, and a data protection impact assessment is completed before the pilot. | Must |
| NFR-03 | Availability | The Pay by Bank journey is available 99.5% of the time during the pilot. | Must |
| NFR-04 | Performance | 90% of customers complete the setup journey in under 2 minutes, and a consent change from the bank reaches the customer's account within 5 minutes. | Should |
| NFR-05 | Accessibility | The setup and management journeys meet the supplier's accessibility standard (WCAG 2.2 AA). | Must |
| NFR-06 | Audit | Every consent change, collection and rejection is logged with its time and source, and kept in line with the retention policy. | Must |
| NFR-07 | Resilience | If the payment provider is unavailable, collections are retried under the retry rules and do not fail silently. | Must |
| NFR-08 | Usability | All wording is in plain English and tested with customers, including customers in vulnerable circumstances. | Should |

## 7. Assumptions, constraints and dependencies

See sections 7 and 8 of the [case study](../case-study.md).

## 8. Risks

| ID | Risk | Impact | Likelihood | Mitigation | Owner |
|---|---|---|---|---|---|
| R-01 | Few customers switch to Pay by Bank | High | Medium | Clear benefits message, offer on bills and reminders (BR-15) | Product Owner |
| R-02 | Some customers' banks do not support cVRP | Medium | High | Keep Direct Debit available (BR-09) | Billing Platform Owner |
| R-03 | Customers set limits too low and collections fail in winter | High | Medium | Suggested limit from 12 months of bills (BR-02), limit-raise request (BR-06) | Collections and Debt Manager |
| R-04 | Payment provider outage | High | Low | Retry rules and alerting (NFR-07) | Billing Platform Owner |
| R-05 | Pricing for Pay by Bank is not cost-reflective | High | Low | Compliance review before launch | Compliance and Regulatory Manager |
| R-06 | Reconciliation errors create wrong arrears letters | High | Medium | Same-day matching and exceptions queue (BR-10) | Finance and Treasury |

## 9. Open questions

| ID | Question | Owner | Status |
|---|---|---|---|
| Q-01 | How much notice should customers get before each collection, and through which channel? | Compliance | Open |
| Q-02 | When a bill is higher than the limit, do we ask for a higher limit, collect up to the limit, or fall back to another method? | Product Owner | Open |
| Q-03 | How many times, and how often, should a rejected payment be retried? | Collections | Open |
| Q-04 | Should Pay by Bank customers get the same price as Direct Debit customers? | Compliance | Open |
| Q-05 | Which customers are excluded from the pilot? | Vulnerability Lead | Open |

**Update (23 December 2026):** All five open questions are now answered in [Business rules and decision tables](business-rules.md#8-brd-open-questions-answered), section 8. Q-04 still needs a Compliance check (OP-04).

## 10. Glossary

| Term | Meaning |
|---|---|
| cVRP | Commercial Variable Recurring Payments, an open banking payment where a customer gives a business standing permission to collect payments within set limits |
| Consent | The customer's permission for Pay by Bank, including their limits, set and managed in their banking app |
| PISP | Payment Initiation Service Provider, the open banking provider that sends payment instructions to the customer's bank |
| Bacs | The UK system that processes Direct Debits, on a three-working-day cycle |
| PSR | Priority Services Register, the list of customers who need extra support |
| MoSCoW | Prioritisation method: Must, Should, Could, Won't |

## Confluence

This document is also published as a page in the Project Bridge Confluence space. A full export of the Confluence page is available here: [BRD Confluence export (PDF)](brd-confluence.pdf)