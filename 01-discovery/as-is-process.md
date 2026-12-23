# As-Is Process: Direct Debit Collections

How the supplier collects monthly Direct Debit payments today, before Pay by Bank. Simplified BPMN, built in draw.io. The editable source is `as-is-collections.drawio` in this folder.

![As-is Direct Debit collections process](../images/as-is-collections.png)

## Process steps

1. The monthly bill run calculates each bill and sets or reviews the customer's Direct Debit amount.
2. The customer receives the bill and an advance notice of the Direct Debit amount and date.
3. The billing system sends a daily collection file to the Direct Debit bureau.
4. The bureau submits collections through Bacs, which takes three working days.
5. If the collection is paid, the payment is posted to the account in an overnight batch.
6. If it is not paid, a failure report arrives the next working day and the account goes to the collections queue.
7. A collections agent contacts the customer by phone, letter or email.
8. The customer pays by card through a separate gateway, the Direct Debit is retried, or the debt moves to the arrears process.

## Pain points

| ID | Pain point | Where it happens | Effect | Driver |
|---|---|---|---|---|
| P1 | Failures are found late | Bacs cycle and failure report | The supplier learns a payment failed around four working days after starting the collection | D2 |
| P2 | Chasing is manual | Collections team | Agents spend a large share of their time chasing failed payments one by one | D1 |
| P3 | The supplier sets the amount | Bill run | Customers have no control over amount changes, which drives complaints | D3 |
| P4 | Payment records are split | Card payment, retry or arrears | Direct Debit, card and billing records sit in three systems, so payment queries are slow | D6 |
| P5 | Posting is batch based | Posts payment | Payments are matched overnight and some are left unmatched for manual work | D5 |

Driver D4, late payment by pay-on-receipt customers, is a separate journey with no automatic collection, so it is not on this map.

## Systems involved

- Billing and CRM platform
- Direct Debit bureau and Bacs
- Card payments gateway
- Finance ledger

## Notes

The process and figures are illustrative. The Bacs three-working-day cycle and next-day failure reporting reflect how Direct Debit generally works in the UK.