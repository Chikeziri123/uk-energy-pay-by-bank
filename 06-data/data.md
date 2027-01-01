# Data: PostgreSQL Tables, Synthetic Data and SQL Analysis

Project Bridge: Pay by Bank for Energy Bills

| Item | Detail |
|---|---|
| Document owner | Chikeziri Nnodum, Business Analyst |
| Version | 0.1 |
| Database | PostgreSQL 16 |
| Related documents | [Data model](../03-design/data-model.md), [Business rules](../02-requirements/business-rules.md), [API-to-database mapping](../05-api/api-to-database-mapping.md) |

## 1. Purpose

This folder turns the data model into working PostgreSQL tables, fills them with synthetic data for a three-month pilot (February to April 2027), and answers the questions the business needs answered: who is in the pilot, how many payments fail, whether payments are matched the same day, and whether the business rules hold in the data.

**All data is synthetic.** There are no real customers, accounts or banks. The results show that the tables, rules and queries work. They are not evidence of how a real pilot would perform.

## 2. Files

| File | What it is |
|---|---|
| [schema.sql](schema.sql) | Creates the schema project_bridge with 9 tables, keys, check constraints, indexes and a trigger that blocks payments above the limit |
| [seed-data.sql](seed-data.sql) | Inserts the synthetic data. Run after schema.sql |
| [queries.sql](queries.sql) | 11 numbered queries for pilot selection, performance, reconciliation and data quality |
| [generate_data.py](generate_data.py) | Python script that creates the synthetic data. Fixed random seed, so it gives the same data every time |
| [csv](csv/) | The same data as one CSV file per table, for Excel or Power BI |

To run: create a database, then run schema.sql, seed-data.sql and queries.sql in that order (for example in the pgAdmin Query Tool).

## 3. Changes to the data model (version 0.2)

Building the tables and the data found four gaps in data model version 0.1. They are fixed in schema.sql.

| ID | Gap | Fix in schema.sql | Found by |
|---|---|---|---|
| G-01 | No table to store refunds returned by the API | refund table added | API-to-database mapping |
| G-02 | consent_event.event_source had no value for events sent by the provider | 'provider' added | API-to-database mapping |
| G-03 | customer_account.payment_method had no value for prepayment meter customers | 'prepayment' added | Building synthetic data |
| G-04 | reconciliation_exception required a payment_id, but an unknown payment has no matching payment_request | payment_id made optional, provider_payment_ref and amount added | Building synthetic data |

## 4. Business rules enforced by the database

| Rule | How the database enforces it |
|---|---|
| RUL-09 Never collect above the limit | Trigger payment_within_limit rejects any payment_request above consent.max_per_payment |
| RUL-06 One active consent per account | Unique index on consent(account_id) where status is active |
| RUL-19 Pilot eligibility | Check constraint: only domestic, non-PSR accounts can be in the pilot |
| RUL-05 Revoked consents | Check constraint: a revoked consent must have revoked_at |
| DT-02 Failure reasons | failure_reason must be one of the five agreed values, and only failed payments can have one |

## 5. How the synthetic data was built

| Item | Assumption |
|---|---|
| Accounts | 2,000. Mix follows the brief: about 62% Direct Debit, 28% pay on receipt, 10% prepayment, plus 2% business |
| Priority Services Register | About 20% of accounts |
| Vulnerability flag | About 5% of accounts |
| Pilot selection | 60% of eligible accounts invited |
| Take-up | About 45% of the pilot group set up Pay by Bank in January 2027 |
| Limits | 150% of average bill, rounded up to the nearest £10 (RUL-02) |
| Bills | One a month for February, March and April, with February higher for winter usage |
| Bills above limit | About 5% |
| First-attempt failures | About 1.6% for insufficient funds. One retry 3 working days later, about 60% succeed |
| Revocations | About 3% of consents revoked at the bank during the pilot |
| Exceptions | 3 payments with unknown references, 2 resolved |

## 6. Results

| Query | Question | Result |
|---|---|---|
| Q1 | Who is in the pilot? | 796 selected. Excluded: 38 business, 182 prepayment, 360 PSR, 70 vulnerability flag. 554 eligible but not selected |
| Q2 | How many set up Pay by Bank? | 365 of 796, a take-up of 45.9% |
| Q3 | First-attempt failure rate | 16 of 1,078, or 1.48%, against the client's Direct Debit baseline of 3.1% and the OBJ-01 target of 1.5% or lower. The UK market-wide rate of 2.29% is shown for context only |
| Q4 | Retry outcome | 15 retries: 10 paid, 5 failed and moved to collections |
| Q5 | Same-day matching | 1,072 of 1,072 paid payments matched the same day (100%) |
| Q6 | Open exceptions | 1 open item of £118.20 with an unknown reference |
| Q7 | Collected against billed | February 99.0%, March 96.6%, April 95.4%. The gap grows as revoked consents stop collecting |
| Q8 | Bills above the limit | 42 bills. £8,690 collected up to the limit, £1,416 left for customers to pay another way |
| Q9 | Business rules in the data | All six checks show 0 breaches |
| Q10 | Daily pilot report | View daily_pilot_report gives consents, collections, failures, retries and exceptions per day |
| Q11 | Rule test | Inserting a payment £50 above the limit is rejected with "RUL-09: amount … is above the consent maximum" |

Q7 points to a real design question for the pilot review: customers whose consent was revoked stop paying until they choose a new payment method. The Collections team should be asked whether these accounts need a prompt before the next bill.

## 7. Screenshots

Queries run in pgAdmin against the loaded data.

### Q1 Pilot cohort selection

![Q1 pilot cohort selection in pgAdmin](../images/sql-cohort.png)

### Q3 First-attempt failure rate

![Q3 failure rate in pgAdmin](../images/sql-failure-rate.png)

### Q7 Collected against billed

![Q7 reconciliation in pgAdmin](../images/sql-reconciliation.png)

### Q9 Data quality checks

![Q9 data quality checks in pgAdmin](../images/sql-data-quality.png)
