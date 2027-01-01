# Pilot Results, Benefits Model and Go or No-Go Decision

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Document owner | Chikeziri Nnodum, Business Analyst |
| Version | 0.1 |
| Pilot period | Consents set up in January 2027, collections February to April 2027 (simulated) |
| Related documents | [Case study brief](../case-study.md), [Data analysis](../06-data/data.md), [UAT plan and results](../07-testing/uat-plan-and-results.md) |

## 1. Purpose

This document compares the pilot with the objectives in the [case study brief](../case-study.md), estimates what a full rollout would be worth, and recommends whether to go ahead.

**Read with care:** the pilot figures come from the synthetic data in [06-data](../06-data/), and the money figures are built on assumptions, each listed in section 4. They show how the analysis would be done and which decisions depend on which numbers. They are not forecasts for a real supplier.

## 2. Pilot at a glance

| Measure | Result | Source |
|---|---|---|
| Customers invited | 796 | SQL Q1 |
| Set up Pay by Bank | 365 (45.9%) | SQL Q2 |
| Collections requested | 1,096 payment requests over 3 months | SQL Q10 |
| First-attempt failures | 16 of 1,078 (1.48%) | SQL Q3 |
| Recovered by the retry | 10 of 16 (62.5%) | SQL Q4 |
| Consents revoked at the bank | 11 of 365 (3.0%) | SQL Q10 |
| Payments matched the same day | 1,072 of 1,072 (100%) | SQL Q5 |
| Payments with an unknown reference | 3 of 1,075 received (0.28%) | SQL Q6 |
| Collected against billed | 99.0% February, 96.6% March, 95.4% April | SQL Q7 |

## 3. Results against the objectives

| Objective | Baseline | Target | Pilot result | Status |
|---|---|---|---|---|
| OBJ-01 Failed collections | 3.1% | 1.5% or lower | 1.48% | Met, but only just. 16 failures is a small sample |
| OBJ-02 Recovery time | 9 days | 3 days or fewer | 3 working days (4.0 calendar days on average) for the 10 recovered | Partly met. Met in working days, not in calendar days |
| OBJ-03 Amount complaints | 18% of billing complaints | 10% or lower | Not measured. The pilot data has no complaints | Not measured |
| OBJ-04 Pay-on-receipt switching | 0% | 15% | Not measured. The data does not keep a customer's previous payment method (gap G-05) | Not measured |
| OBJ-05 Same-day reconciliation | Not applicable (3-day batch, 1.5% unmatched) | 99.5% | 100% matched the same day, 0.28% unknown references | Met |
| OBJ-06 Vulnerable customers | Not applicable | Zero upheld complaints or incidents | 0 retries for flagged customers. 1 agent contact, payment plan agreed | Met on the evidence available |
| OBJ-07 Query resolution | 5 working days | 1 working day | Not measured. Single payment history delivered (FR-12) with known issue DEF-03 | Not measured |

### What the results say

- **OBJ-01 is met by a narrow margin.** 1.48% against a 1.5% target rests on 16 failures. A few more failures would have missed it, so a larger phase is needed before the figure can be trusted.
- **Not every failure was recovered.** 6 of 16 failures (37.5%) were not recovered by the retry: 5 went to collections and 1 went to an agreed payment plan. The baseline says 22% of failed Direct Debits are never recovered. These figures are not like for like, because the pilot's 6 can still pay through collections, but the rate needs watching.
- **Revocations cost money.** Collection fell from 99.0% to 95.4% of the amount billed over three months, mainly because 11 customers revoked their consent at the bank and then paid nothing until they chose a new method.
- **Three objectives cannot be judged yet.** OBJ-03 and OBJ-07 need complaint and contact-centre data. OBJ-04 needs a history of payment methods, which the data model does not hold.

## 4. Benefits model (full rollout, per year)

### Assumptions

| ID | Assumption | Value | Basis |
|---|---|---|---|
| A-01 | Domestic accounts | 600,000 | Brief |
| A-02 | Monthly Direct Debit collections | 372,000 (62% of accounts) | Brief |
| A-03 | Direct Debit customers who switch to Pay by Bank at rollout | 30% | Assumption, below the pilot's 45.9% because pilot customers were invited |
| A-04 | Failure rate | 3.1% Direct Debit, 1.48% Pay by Bank | Brief and pilot |
| A-05 | Cost to handle one failed collection | £8.00 (about 20 minutes of agent time) | Assumption |
| A-06 | Average monthly bill | £120 | Pilot example customer |
| A-07 | Interest rate for cash received earlier | 4% a year | Assumption |
| A-08 | Days earlier that Pay by Bank money arrives | 3 days for Direct Debit switchers, 21 days for pay-on-receipt switchers | Bacs cycle and brief (D4) |
| A-09 | Unmatched payments | 1.5% today, 0.28% with Pay by Bank | Brief (D5) and pilot |
| A-10 | Cost to match one payment by hand | £5.00 | Assumption |
| A-11 | Pay-on-receipt customers who switch | 15% of 168,000 = 25,200 | OBJ-04 target |
| A-12 | Cost per payment | £0.20 Pay by Bank, £0.05 Direct Debit, £0.30 card | Assumption. The real provider fee is not known |
| A-13 | One-off cost to build and launch | £250,000 | Assumption |

### Calculation

| Line | How it is worked out | £ a year |
|---|---|---|
| B-01 Fewer failed collections | 111,600 switched collections a month × (3.1% − 1.48%) × 12 = 21,695 failures avoided × £8 | 173,560 |
| B-02 Direct Debit money received sooner | 111,600 × £120 × 12 × 4% × 3/365 | 52,834 |
| B-03 Fewer payments to match by hand | 111,600 × (1.5% − 0.28%) × 12 = 16,351 × £5 | 81,753 |
| B-04 Pay-on-receipt money received sooner | 25,200 × £120 × 12 × 4% × 21/365 | 83,512 |
| **Total benefits** | | **391,660** |
| C-01 Higher fee for Direct Debit switchers | 111,600 × 12 × (£0.20 − £0.05) | 200,880 |
| C-02 Lower fee for pay-on-receipt switchers | 25,200 × 12 × (£0.20 − £0.30) | −30,240 |
| **Total running costs** | | **170,640** |
| **Net benefit a year** | | **221,020** |
| **Payback on £250,000** | | **About 1.1 years** |

Customers gain too. Under RUL-20, pay-on-receipt customers who switch would pay the Direct Debit tariff. On the brief's standing charges of £240 against £209 a year for electricity, 25,200 switchers would save about £31 each, or about £781,000 a year between them. This is a customer benefit and is not included in the supplier's figures above.

### Sensitivity

Net benefit a year in £, for different take-up rates (A-03) and Pay by Bank fees (A-12):

| Take-up of Direct Debit customers | Fee £0.10 | Fee £0.20 | Fee £0.30 |
|---|---|---|---|
| 15% | 264,586 | 167,386 | 70,186 |
| 30% | 385,180 | 221,020 | 56,860 |
| 45% | 505,774 | 274,654 | 43,534 |

The case stays positive in every cell, but **the provider fee matters more than take-up.** At £0.30 a payment, more take-up makes the case worse, because each Direct Debit switcher costs more in fees than they save in failures. The break-even fee at 30% take-up is about £0.34 a payment.

## 5. Risks and issues found

| ID | Risk or issue | Impact | Action | Owner |
|---|---|---|---|---|
| R-P1 | OBJ-01 met by a narrow margin on a small sample | The benefits case may be overstated | Measure again in phase 2 with a larger group | Product Owner |
| R-P2 | Customers who revoke consent stop paying until they choose a new method | Collection fell to 95.4% by April | Send a prompt to set up a new method before the next bill | Collections lead |
| R-P3 | Provider fee not yet known | Net benefit ranges from about £43,000 to £506,000 a year | Agree a fee at or below £0.20 a payment before rollout | Payments lead |
| G-05 | Data model does not keep a customer's previous payment method | OBJ-04 cannot be measured | Add a payment method history table before phase 2 | Business Analyst, Data |
| DEF-03 | Technical errors show as Failed in the agent payment history | Agent confusion, may slow queries (OBJ-07) | Fix the label before phase 2 | Tech lead |
| R-P4 | Results come from synthetic data | Figures are illustrative | Repeat this analysis on real pilot data | Business Analyst |

## 6. Go or no-go

| Criterion | Required | Result |
|---|---|---|
| OBJ-01 failure rate at or below 1.5% | Yes | Met (1.48%) |
| OBJ-05 same-day reconciliation at least 99.5% | Yes | Met (100%) |
| OBJ-06 no incidents with vulnerable customers | Yes | Met |
| No open Critical or High defects | Yes | Met (DEF-03 is Low) |
| Positive net benefit at the agreed fee | Yes | Met at £0.20 or lower. Fee not yet agreed |
| OBJ-02, OBJ-03, OBJ-04, OBJ-07 measured | No, needed before full rollout | Not yet |

### Recommendation: conditional go to phase 2

Expand Pay by Bank to 25% of eligible Direct Debit and pay-on-receipt customers, not to everyone yet. The pilot met every required criterion, but on a small sample and with four objectives still unmeasured.

**Conditions for phase 2:**

| ID | Condition | Owner |
|---|---|---|
| C-01 | Provider fee agreed at £0.20 a payment or less | Payments lead |
| C-02 | Payment method history added to the data model (G-05), so OBJ-04 can be measured | Business Analyst, Data |
| C-03 | Prompt sent to customers who revoke consent before their next bill (R-P2) | Collections lead |
| C-04 | Complaint and contact-centre data collected so OBJ-03 and OBJ-07 can be measured | Product Owner |
| C-05 | Compliance confirms that charging Pay by Bank customers the Direct Debit tariff is cost-reflective (OP-04) | Compliance |
| C-06 | DEF-03 fixed | Tech lead |

**Decision needed from:** Head of Billing and Payments (sponsor), with Product Owner, Compliance and Vulnerability lead (simulated).
