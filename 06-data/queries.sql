-- Project Bridge: analysis, reconciliation and data quality queries
-- Run after schema.sql and seed-data.sql. Each query is numbered to match data.md.
SET search_path TO project_bridge;

-- Q1 Pilot cohort selection (RUL-19): why each domestic account is in or out
SELECT
    CASE
        WHEN customer_type <> 'domestic'          THEN '1 Excluded: ' || customer_type
        WHEN psr_flag                              THEN '2 Excluded: Priority Services Register'
        WHEN vulnerability_flag AND NOT in_pilot   THEN '3 Excluded: vulnerability flag'
        WHEN in_pilot                              THEN '5 Selected for pilot'
        ELSE                                            '4 Eligible, not selected'
    END AS cohort_group,
    count(*) AS accounts
FROM customer_account
GROUP BY 1
ORDER BY 1;

-- Q2 Take-up: how many pilot customers set up Pay by Bank
SELECT
    count(*) FILTER (WHERE a.in_pilot)                              AS pilot_customers,
    count(DISTINCT c.account_id)                                     AS set_up_pay_by_bank,
    round(100.0 * count(DISTINCT c.account_id) / count(*) FILTER (WHERE a.in_pilot), 1) AS take_up_pct
FROM customer_account a
LEFT JOIN consent c ON c.account_id = a.account_id;

-- Q3 First-attempt failure rate against the client's Direct Debit baseline of 3.1% and the OBJ-01 target of 1.5% or lower
--    Technical errors are excluded because they do not count as an attempt (DT-02)
SELECT
    count(*)                                                        AS first_attempts,
    count(*) FILTER (WHERE status = 'failed')                       AS failed,
    round(100.0 * count(*) FILTER (WHERE status = 'failed') / count(*), 2) AS failure_pct,
    3.10                                                            AS client_dd_baseline_pct,
    1.50                                                            AS obj01_target_pct
FROM payment_request
WHERE attempt_number = 1
  AND coalesce(failure_reason, '') <> 'technical_error';

-- Q4 Retry outcome (RUL-12 to RUL-14)
SELECT status AS retry_result, count(*) AS retries
FROM payment_request
WHERE attempt_number = 2
GROUP BY status;

-- Q5 Same-day matching rate (RUL-10, BR-10)
SELECT
    count(*)                                                                   AS paid_payments,
    count(*) FILTER (WHERE matched_at::date = settled_at::date)                AS matched_same_day,
    round(100.0 * count(*) FILTER (WHERE matched_at::date = settled_at::date) / count(*), 1) AS same_day_pct
FROM payment_request
WHERE status = 'paid';

-- Q6 Reconciliation: open items in the exceptions queue (FR-11)
SELECT provider_payment_ref, amount, reason, opened_at
FROM reconciliation_exception
WHERE status = 'open'
ORDER BY opened_at;

-- Q7 Reconciliation: bill totals against payments received, by collection month
SELECT
    b.collection_date                                       AS collection_month,
    count(*)                                                AS bills,
    sum(b.amount_due)                                       AS billed,
    coalesce(sum(p.paid), 0)                                AS collected,
    sum(b.amount_due) - coalesce(sum(p.paid), 0)            AS outstanding,
    round(100.0 * coalesce(sum(p.paid), 0) / sum(b.amount_due), 1) AS collected_pct
FROM bill b
LEFT JOIN (
    SELECT bill_id, sum(amount_requested) AS paid
    FROM payment_request WHERE status = 'paid' GROUP BY bill_id
) p ON p.bill_id = b.bill_id
GROUP BY b.collection_date
ORDER BY 1;

-- Q8 Bills above the customer's limit and how they were handled (DT-03)
SELECT
    b.collection_date                                   AS collection_month,
    count(*)                                            AS bills_above_limit,
    sum(b.amount_due)                                   AS billed,
    sum(p.amount_requested)                             AS collected_up_to_limit,
    sum(b.amount_due - p.amount_requested)              AS balance_to_pay_another_way,
    count(*) FILTER (WHERE b.status = 'part_paid')      AS marked_part_paid
FROM bill b
JOIN consent c          ON c.account_id = b.account_id
JOIN payment_request p  ON p.bill_id = b.bill_id AND p.status = 'paid'
WHERE b.amount_due > c.max_per_payment
GROUP BY b.collection_date
ORDER BY 1;

-- Q9 Data quality checks: every row should show 0
SELECT 'Payments above consent limit (RUL-09)' AS check_name, count(*) AS breaches
FROM payment_request p JOIN consent c USING (consent_id)
WHERE p.amount_requested > c.max_per_payment
UNION ALL
SELECT 'Retries for customers flagged vulnerable (RUL-17)', count(*)
FROM payment_request p
JOIN consent c USING (consent_id)
JOIN customer_account a ON a.account_id = c.account_id
WHERE p.attempt_number = 2 AND a.vulnerability_flag
UNION ALL
SELECT 'Payments requested after consent revoked (RUL-05)', count(*)
FROM payment_request p JOIN consent c USING (consent_id)
WHERE c.revoked_at IS NOT NULL AND p.requested_at > c.revoked_at
UNION ALL
SELECT 'More than 2 paid or failed attempts per bill (RUL-03)', count(*)
FROM (SELECT bill_id FROM payment_request
      WHERE coalesce(failure_reason, '') <> 'technical_error'
      GROUP BY bill_id HAVING count(*) > 2) x
UNION ALL
SELECT 'Accounts with more than one active consent (RUL-06)', count(*)
FROM (SELECT account_id FROM consent WHERE status = 'active' GROUP BY account_id HAVING count(*) > 1) y
UNION ALL
SELECT 'Pay by Bank accounts without an active consent', count(*)
FROM customer_account a
WHERE a.payment_method = 'pay_by_bank'
  AND NOT EXISTS (SELECT 1 FROM consent c WHERE c.account_id = a.account_id AND c.status = 'active');

-- Q10 Daily pilot report (FR-14, BR-16)
CREATE OR REPLACE VIEW daily_pilot_report AS
SELECT
    d::date                                                                            AS report_date,
    (SELECT count(*) FROM consent c WHERE c.created_at::date = d::date)                AS new_consents,
    (SELECT count(*) FROM consent c WHERE c.revoked_at::date = d::date)                AS revoked_consents,
    (SELECT count(*) FROM payment_request p WHERE p.requested_at::date = d::date)      AS collections_requested,
    (SELECT count(*) FROM payment_request p WHERE p.requested_at::date = d::date AND p.status = 'paid') AS collections_paid,
    (SELECT count(*) FROM payment_request p WHERE p.requested_at::date = d::date AND p.failure_reason = 'insufficient_funds') AS failed_insufficient_funds,
    (SELECT count(*) FROM payment_request p WHERE p.requested_at::date = d::date AND p.failure_reason = 'technical_error') AS technical_errors,
    (SELECT count(*) FROM payment_request p WHERE p.requested_at::date = d::date AND p.attempt_number = 2) AS retries,
    (SELECT count(*) FROM reconciliation_exception e WHERE e.opened_at::date = d::date) AS new_exceptions
FROM generate_series(date '2027-01-04', date '2027-04-30', interval '1 day') AS d;

SELECT * FROM daily_pilot_report
WHERE collections_requested > 0 OR new_exceptions > 0 OR revoked_consents > 0
ORDER BY report_date;

-- Q11 Rule test: the database itself blocks a payment above the limit (RUL-09)
--     Expected result: an error starting "RUL-09: amount ... is above the consent maximum"
-- INSERT INTO payment_request (bill_id, consent_id, attempt_number, amount_requested, status, requested_at)
-- SELECT b.bill_id, c.consent_id, 1, c.max_per_payment + 50, 'pending', now()
-- FROM consent c JOIN bill b ON b.account_id = c.account_id
-- LIMIT 1;
