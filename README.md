# Pay by Bank for Energy Bills: Business and Systems Analysis Case Study

Independent case study by **Chikeziri Nnodum**, Business Analyst. All organisations, customers and data are fictional.

![To-be Pay by Bank collections process](images/to-be-collections.png)

## The problem

A UK energy supplier with 600,000 domestic accounts collects most bills by Direct Debit. 3.1% of monthly collections fail, failed payments take 9 days to recover, pay-on-receipt customers pay 21 days late, and payments are matched in a 3-day batch. Commercial Variable Recurring Payments (cVRP) let customers approve a Pay by Bank mandate with their own limits in their banking app, with payments settling instantly.

**Project Bridge** is a pilot to offer Pay by Bank alongside Direct Debit. This repository takes it from discovery to a go or no-go decision. The full brief and sources are in [case-study.md](case-study.md).

## The outcome

| Measure | Result |
|---|---|
| Requirements | 19 business requirements, 20 business rules, 15 functional requirements, all traced to tests in an [RTM](02-requirements/rtm.md) |
| API | 8 endpoints in OpenAPI 3.0, with 34 of 34 Postman tests passing against a mock server |
| Data | 9 PostgreSQL tables with a trigger enforcing the payment limit, 2,000 synthetic accounts, 11 analysis queries |
| Testing | 19 UAT test cases, 18 error scenarios, 3 defects logged and triaged |
| Pilot (synthetic) | First-attempt failures 1.48% against a 3.1% baseline, 100% same-day matching |
| Benefits (assumption-based) | About £221,000 net a year, payback in about 1.1 years, most sensitive to the provider fee |
| Decision | Conditional go to phase 2, with six conditions |

## Walk through the project

| Stage | Artefact | What it shows |
|---|---|---|
| **1 Discovery** | [Stakeholder register and map](01-discovery/stakeholder-register.md) | 12 stakeholders, their interests and influence (Miro) |
| | [As-is process](01-discovery/as-is-process.md) | Today's collections journey and 5 pain points (draw.io, BPMN) |
| **2 Requirements** | [Business requirements document](02-requirements/brd.md) | Objectives, requirements, risks and open questions, also published in Confluence |
| | [Business rules and decision tables](02-requirements/business-rules.md) | Limits, notice, retries, vulnerability and eligibility, with 3 decision tables |
| | [Functional specification](02-requirements/fsd.md) | 15 functional requirements with Given / When / Then acceptance criteria |
| | [Requirements traceability matrix](02-requirements/rtm.md) | Every requirement traced to rules, functions and tests. Found and closed one gap (BR-15) |
| **3 Design** | [To-be process](03-design/to-be-process.md) | The new journey and 5 improvements (draw.io, BPMN) |
| | [Data flow diagrams](03-design/data-flow-diagram.md) | Context diagram and level 1 with 6 processes and 5 data stores |
| | [Data model](03-design/data-model.md) | ERD and data dictionary, version 0.2 after gaps found in later stages |
| | [Sequence and state diagrams](03-design/sequence-and-state.md) | Setup and monthly collection sequences, consent states |
| **4 Backlog** | [Product backlog](04-backlog/backlog.md) | 5 epics, 17 user stories, 66 points in 3 sprints, imported into Jira |
| **5 API** | [OpenAPI specification](05-api/openapi.yaml) | Consents, payments, refunds and webhooks (Swagger Editor) |
| | [API-to-database mapping and Postman tests](05-api/api-to-database-mapping.md) | Field-level mapping, error handling, and the Postman run results |
| **6 Data** | [PostgreSQL schema, synthetic data and SQL analysis](06-data/data.md) | Tables, rule enforcement, pilot selection, reconciliation and data quality checks |
| **7 Testing** | [Error-handling matrix](07-testing/error-handling-matrix.md) | 18 failure scenarios, each with detection, action and test |
| | [UAT plan and results](07-testing/uat-plan-and-results.md) | 19 test cases with evidence, exit criteria and defect log |
| **8 Pilot** | [Pilot results, benefits model and decision](08-pilot/pilot-results-and-benefits.md) | Results against 7 objectives, benefits model with sensitivity, and the go or no-go recommendation |

## Issues the analysis found

A large part of business analysis is finding problems before they are built. Along the way this project found:

| Found in | Issue | Resolution |
|---|---|---|
| Traceability matrix | BR-15 (offer Pay by Bank on bills) had no functional requirement | FR-15 added |
| API-to-database mapping | No table for refunds, and a missing allowed value for provider events | Data model version 0.2 |
| Building the database | No value for prepayment customers, and unmatched payments could not be stored | Data model version 0.2 |
| UAT | A retry could be scheduled on a bank holiday | "Working days" defined in RUL-07 and RUL-12 |
| Pilot analysis | The data does not keep a customer's previous payment method, so switching cannot be measured | Condition for phase 2 |

## Tools used

| Tool | Used for |
|---|---|
| Miro | Stakeholder map |
| draw.io | BPMN processes, data flow diagrams, ERD, sequence and state diagrams |
| Confluence | Publishing the BRD |
| Jira | Epics, user stories and sprints (imported from CSV) |
| Swagger Editor | Writing and checking the OpenAPI specification |
| Postman | Collection, mock server and automated tests |
| PostgreSQL and pgAdmin | Tables, rules, data and SQL analysis |
| Python | Generating the synthetic data |
| VS Code, Git and GitHub | Writing Markdown and version control |

## Notes

- **Data:** all customer and payment data is synthetic, made by [generate_data.py](06-data/generate_data.py). Results show the method works, not how a real pilot would perform.
- **Approvals:** sign-offs and stakeholder reviews are simulated.
- **Provider API:** the Pay by Bank provider API is simulated and does not belong to any real company.
- **AI assistance:** I used an AI assistant (Claude) to help draft documents, generate the synthetic data and diagram files, and check consistency. I made the analysis decisions, did the work in each tool, reviewed the content and own the result.

## About me

Business Analyst based in Newcastle upon Tyne with experience in banking, PropTech and digital transformation, and an MSc in Business Analytics.
