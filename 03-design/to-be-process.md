# To-Be Process: Pay by Bank Collections

Project Bridge: Pay by Bank for Energy Bills

![To-be Pay by Bank collections process](../images/to-be-collections.png)

Source file: [to-be-collections.drawio](to-be-collections.drawio). Compare with the [as-is process](../01-discovery/as-is-process.md).

## 1. What the process shows

The monthly collection journey for a customer paying by Pay by Bank, from the bill run to the payment being matched to their account, including what happens when a payment fails.

## 2. Process steps

| Step | Lane | What happens | Rule or FR |
|---|---|---|---|
| 1 | Billing platform | The bill run calculates the amount due | FR-07 |
| 2 | Billing platform | Checks the consent is still active. If not, the account moves to pay on receipt and the customer is told | RUL-05, FR-05 |
| 3 | Billing platform | Sends notice of the amount and date 5 working days before collection | RUL-07, FR-06 |
| 4 | Customer | Gets the notice by email or app, or SMS if there is no email. Can raise the limit or pay the rest if the bill is above it | RUL-07, RUL-09 |
| 5 | Billing platform | Checks the bill against the maximum per payment. If it is above, caps the amount at the limit | RUL-09, FR-08 |
| 6 | Pay by Bank provider and bank | Requests the payment. The bank checks the limits and funds and pays instantly by Faster Payments | RUL-08, FR-07 |
| 7 | Billing platform | If the payment succeeds, matches it to the account the same day | RUL-10, FR-11 |
| 8 | Billing platform | If it fails, checks whether the customer was flagged as vulnerable after joining. If so, an agent contacts them and agrees a payment plan | RUL-17, RUL-18, FR-10 |
| 9 | Billing platform | If not vulnerable and it was the first attempt, the customer is told and one retry is scheduled in 3 working days | RUL-12, RUL-15, FR-09 |
| 10 | Collections team | If the retry also fails, the account moves to collections with a card payment link and a payment plan offer | RUL-14, FR-09 |

## 3. Improvements against the as-is process

| No. | Improvement | Rule |
|---|---|---|
| 1 | Notice before every collection, with amount and date | RUL-07 |
| 2 | The bank applies the limits and checks funds before paying, and settles instantly instead of the 3 working day Bacs cycle | RUL-08, RUL-09 |
| 3 | Payments matched the same day, with exceptions going to a queue instead of an overnight batch | RUL-10 |
| 4 | Vulnerability checked before any retry or contact | RUL-17 |
| 5 | One controlled retry, then collections, instead of repeated failed attempts | RUL-12 to RUL-14 |

## 4. Not shown in this diagram

- Setting up Pay by Bank and choosing limits (FR-01 to FR-03), which will be shown in the sequence diagram
- Technical errors from the provider, which are retried the same day and do not count as an attempt (DT-02)