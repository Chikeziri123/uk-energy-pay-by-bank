# Case Study: Pay by Bank for Energy Bills

> Independent case study. The client, baseline figures and stakeholders are illustrative. UK facts about commercial VRP, Direct Debit and Ofgem rules are real and sourced at the end.

## 1. Background

A mid-sized UK energy supplier with 600,000 domestic customers collects most of its money by Direct Debit, while a large group of customers pay only when they receive a bill. Failed Direct Debits, late payments and complaints about changing Direct Debit amounts are pushing up collection costs and customer debt. Payment queries are also slow to answer, because payment records sit in three separate systems. In June 2026 the UK launched commercial Variable Recurring Payments (cVRP), and regulated utilities were among the first sectors allowed to use them. This lets a customer give the supplier permission to collect bill amounts straight from their bank account, within limits the customer sets and controls in their banking app. The supplier wants to offer this as "Pay by Bank" alongside Direct Debit, starting with a pilot, and I am the Business Analyst on the project.

## 2. The client

| Item | Detail |
|---|---|
| Client | A mid-sized UK domestic energy supplier |
| Customers | 600,000 domestic electricity and gas accounts in Great Britain |
| Payment mix | 62% monthly Direct Debit, 28% pay on receipt of bill (standard credit), 10% prepayment (out of scope) |
| Main systems | Billing and CRM platform, Direct Debit bureau (Bacs), card payments gateway, finance ledger, new open banking payment provider for cVRP |
| Project name | Project Bridge |
| My role | Business Analyst, working with a Product Owner, two engineers, a QA analyst and the payment provider's integration team |

## 3. The business problem

### 3.1 UK context

- **cVRP is live.** Wave 1 of commercial VRP launched in the UK on 2 June 2026, with regulated utilities among the first sectors in scope.
- **Direct Debit failures are rising.** UK Direct Debit failure averaged 2.29% in May 2025 and was trending up year on year.
- **Energy debt is high.** Domestic electricity and gas debt and arrears in Great Britain reached £5bn in Q2 2026.
- **Not every bank supports cVRP yet,** so a supplier needs to offer it alongside Direct Debit, not instead of it.
- **Payment method pricing is regulated.** Ofgem allows different prices for different payment methods only where they reflect the cost of serving them. In April to June 2026, standard credit customers paid a higher average electricity standing charge than Direct Debit customers (£240 against £209 a year).

### 3.2 The supplier's pain points

All figures below are illustrative scenario baselines.

| ID | Problem | Baseline | Evidence source |
|---|---|---|---|
| D1 | Failed Direct Debits create avoidable collections work | 3.1% of monthly collections fail (about 11,500 a month), and 35% of collections agent time goes on chasing them | Bacs bureau returns report, workforce data |
| D2 | Failed payments are slow to recover | 9 days on average from failure to money received, and 22% are never recovered and roll into arrears | Billing ledger, arrears ageing report |
| D3 | Direct Debit amount changes cause complaints | 18% of billing complaints are about a Direct Debit amount being changed or reviewed | Complaints register |
| D4 | Pay-on-receipt customers pay late | 21 days late on average, and this group carries 48% of arrears | Debtor days report by payment method |
| D5 | Reconciliation is slow and manual | Payments are matched to accounts in a 3-day batch cycle, with 1.5% left unmatched | Finance reconciliation logs |
| D6 | Payment queries are slow to resolve | Payment records sit in three systems, so a payment query takes 5 working days on average | Contact centre case data, complaints register |

## 4. Objectives and success measures

| ID | Objective | Measure | Baseline | Target (12 months after pilot) |
|---|---|---|---|---|
| OBJ-01 | Fewer failed collections | Failed collections as % of attempts, Pay by Bank customers | 3.1% (Direct Debit) | 1.5% or lower |
| OBJ-02 | Faster recovery of failed payments | Days from failure to recovery | 9 days | 3 days or fewer |
| OBJ-03 | Fewer complaints about payment amounts | % of billing complaints about collection amounts | 18% | 10% or lower |
| OBJ-04 | Move pay-on-receipt customers to automatic payment | % of pay-on-receipt customers who switch to Pay by Bank | 0% | 15% |
| OBJ-05 | Same-day reconciliation | % of Pay by Bank payments matched to an account on the day | Not applicable | 99.5% |
| OBJ-06 | No harm to customers in vulnerable circumstances | Upheld complaints or incidents from Priority Services Register customers linked to Pay by Bank | Not applicable | Zero |
| OBJ-07 | Faster payment query resolution | Working days to resolve a payment query | 5 days | 1 working day |

## 5. Scope

### 5.1 In scope

- Customer journey to set up Pay by Bank on the website and app, including choosing limits and authorising in their banking app
- Consent management: view, change limits, pause and cancel, and keeping the supplier's records in step when a customer cancels from their bank
- Turning a bill into a payment request, with notice to the customer before each collection
- Handling rejected payments: over the limit, not enough money, consent cancelled or expired, bank unavailable
- Fallback to Direct Debit or a manual payment when Pay by Bank cannot be used
- Refunds of credit balances by Faster Payments
- Same-day reconciliation of Pay by Bank payments into billing and finance
- A single view of each customer's payment history across Direct Debit, card and Pay by Bank
- A pilot group of existing customers invited to switch, and the data rules for selecting and moving them
- Safeguards for customers in vulnerable circumstances and in payment difficulty
- Operational reporting and benefits tracking to judge the pilot

### 5.2 Out of scope

- Prepayment and smart pay as you go customers
- Business (non-domestic) customers
- Replacing the billing platform or the Direct Debit bureau
- Card-on-file payments and later cVRP waves
- Setting tariffs. The project records the pricing question for Compliance but does not decide prices

## 6. Stakeholders

| Stakeholder | Role in the project | Main concern |
|---|---|---|
| Head of Billing and Payments | Sponsor | Lower collections cost and debt, delivered safely |
| Product Owner, Digital Payments | Owns the backlog and priorities | A simple journey customers actually complete |
| Collections and Debt Manager | Owns failed payment and arrears processes | Clear rules for retries and customer contact |
| Customer Operations Manager | Runs the contact centre | Fewer calls and clear answers to new questions |
| Vulnerability and Priority Services Lead | Represents customers in vulnerable circumstances | Nobody is pushed into a payment method that harms them |
| Compliance and Regulatory Manager | Ofgem licence and consumer rules | Fair treatment, pricing rules, clear communications |
| Finance and Treasury | Reconciliation and cash | Every payment matched to an account on the day |
| Billing Platform Owner (IT) | Owns billing and CRM changes | Integration effort and protecting the existing Direct Debit run |
| Data Protection Officer and Information Security | Data and security | Lawful data sharing and secure handling of payment data |
| Open banking payment provider | External partner | Correct use of its consent and payment APIs |
| Customers | End users | Direct Debit payers, pay-on-receipt payers, customers in arrears, customers in vulnerable circumstances |

Approvals in this project show the approver's role and the status "pending" or "simulated review". No sign-offs are invented.

## 7. Constraints and rules

- **How cVRP consent works.** The customer sets a maximum per payment, a limit per period (for example per month) and how long the consent lasts. Their bank rejects any payment outside those limits, and the customer can cancel at any time.
- **Variable bills against fixed limits.** The supplier can collect any amount up to the customer's limit, but needs the customer to agree a higher limit to go above it. Winter bills and catch-up bills make this the central design problem.
- **Instant settlement.** Payments settle through Faster Payments and the bank checks funds before paying, which changes how retries and reconciliation work compared with Bacs.
- **Bank coverage.** Not every bank supports cVRP, so Direct Debit must stay available.
- **Ofgem rules.** Fair treatment of customers, clear payment notices, extra care for customers in vulnerable circumstances and in payment difficulty, and cost-reflective payment method pricing.
- **UK GDPR.** Data shared with the payment provider is limited to what the purpose needs.
- **Timeline.** Six months to deliver the pilot.

## 8. Assumptions and dependencies

- The payment provider offers a cVRP sandbox from the start of design
- The billing platform can send an event when a bill is finalised and receive a payment result back
- Compliance reviews all customer communications before the pilot
- Pilot customers are invited and choose to switch. Nobody is moved without their action
- All data in this repository is synthetic

## 9. My role on the project

As Business Analyst I:

- Map the current collections process and the target Pay by Bank process
- Elicit and document business and functional requirements, business rules and acceptance criteria
- Keep requirements traceable from objectives through to stories, design and tests
- Model the data, data flows, sequences and consent lifecycle
- Write the API specification and map it to the data model with the engineers
- Write epics and user stories and support backlog refinement in Jira
- Build synthetic data and SQL checks for reconciliation and pilot selection
- Define and run UAT test cases and the error-handling matrix
- Set the pilot's benefits measures and go/no-go criteria

## Sources

- Plaid, Variable Recurring Payments UK: https://plaid.com/en-eu/resources/banking/variable-recurring-payments-uk/
- Yapily, Wave 1 cVRP first mover advantage: https://www.yapily.com/blog/wave-1-cvrp-first-mover-advantage
- Ofgem, energy debt circuit breaker strategy: https://www.ofgem.gov.uk/press-release/new-circuit-breaker-strategy-launched-help-households-get-out-energy-debt
- Ofgem, standing charges by payment type: https://www.ofgem.gov.uk/standing-charge-electricity-and-gas
- Ofgem, price differences between payment methods: https://www.ofgem.gov.uk/press-release/ofgem-publishes-analysis-price-differences-between-payment-methods
- Modulr, creating a cVRP consent: https://modulr.readme.io/docs/creating-a-cvrp-consent
- Open Banking, the commercial model for cVRP Wave 1: https://www.openbanking.org.uk/wp-content/uploads/The-commercial-model-for-cVRP-Wave-1.pdf
- Modulr, Commercial VRP Wave 1 guide: https://www.modulrfinance.com/blog-insights/commercial-vrp-wave-1-guide-eligible-businesses