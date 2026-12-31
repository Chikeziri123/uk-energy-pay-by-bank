# Sequence and State Diagrams

Project Bridge: Pay by Bank for Energy Bills

Source file: [sequence-and-state.drawio](sequence-and-state.drawio) (three pages). Related: [Functional specification](../02-requirements/fsd.md), [Data model](data-model.md).

## 1. Sequence diagram 1: Setting up Pay by Bank

![Setup sequence diagram](../images/sequence-setup.png)

Shows the messages between the customer, the web account or app, the billing platform, the Pay by Bank provider and the customer's bank when a customer sets up Pay by Bank. Covers FR-01 to FR-03.

| Steps | What happens | Rule or FR |
|---|---|---|
| 1 to 4 | Eligibility is checked and the suggested limit of £180 is shown | FR-01, FR-02, RUL-02 |
| 5 to 8 | The consent is created with the provider and the customer is sent to their banking app | FR-03, RUL-04 |
| 9 to 13 | Customer approves. The billing platform stores the consent ID, cancels the Direct Debit and sends N-01 | RUL-06, NFR-01 |
| 14 to 16 | Customer cancels. Nothing changes and the current payment method is kept | FR-03 |

## 2. Sequence diagram 2: Monthly collection

![Collection sequence diagram](../images/sequence-collection.png)

Shows one monthly collection for example customer ACC-100245 (bill £120, maximum per payment £180). Covers FR-06, FR-07, FR-09 and FR-11.

| Steps | What happens | Rule or FR |
|---|---|---|
| 1 to 3 | Bill run checks consent and limits, then notice N-02 is sent 5 working days before | DT-01, RUL-07 |
| 4 to 6 | Payment requested through the provider. The bank checks the limits and funds | RUL-08 |
| 7 to 9 | Paid. The payment is matched to the account the same day | RUL-10 |
| 10 to 15 | Failed for insufficient funds. Customer told the same day, one retry scheduled, and a case opened if the retry fails or the customer is vulnerable | RUL-12, RUL-14, RUL-15, RUL-17 |

## 3. Consent state diagram

![Consent state diagram](../images/consent-states.png)

| State | Meaning | Payments allowed? | Rule |
|---|---|---|---|
| Pending approval | Customer has started setup but not approved it in their banking app. Held by the provider, no consent record yet | No | FR-03 |
| Active | Approved and within its validity period | Yes, within the limits | RUL-08, RUL-09 |
| Revoked | Cancelled by the customer in the web account, app or banking app | No. Account moves to pay on receipt | RUL-05 |
| Expired | 3 years passed without renewal | No. Customer reminded 30 days before | RUL-04 |

These states match the `status` values in the consent table (active, revoked, expired). Every change is recorded in `consent_event`.