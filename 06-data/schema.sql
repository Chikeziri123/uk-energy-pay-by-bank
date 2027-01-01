-- Project Bridge: Pay by Bank for Energy Bills
-- PostgreSQL schema, built from 03-design/data-model.md (ERD and data dictionary)
-- Author: Chikeziri Nnodum, Business Analyst. Synthetic case study data only.
-- Tested on PostgreSQL 16.
--
-- Version 0.2 of the data model. Changes from version 0.1 (see data.md, section 3):
--   G-01 refund table added
--   G-02 'provider' added to consent_event.event_source
--   G-03 'prepayment' added to customer_account.payment_method
--   G-04 reconciliation_exception can hold a payment that matches no payment_request

DROP SCHEMA IF EXISTS project_bridge CASCADE;
CREATE SCHEMA project_bridge;
SET search_path TO project_bridge;

-- D1 Customer accounts
CREATE TABLE customer_account (
    account_id          varchar(12)   PRIMARY KEY CHECK (account_id ~ '^ACC-[0-9]{6}$'),
    email               varchar(254),
    mobile              varchar(20),
    customer_type       varchar(20)   NOT NULL CHECK (customer_type IN ('domestic', 'business', 'prepayment')),
    payment_method      varchar(20)   NOT NULL CHECK (payment_method IN ('direct_debit', 'pay_by_bank', 'pay_on_receipt', 'prepayment')),
    current_balance     numeric(10,2) NOT NULL DEFAULT 0,
    psr_flag            boolean       NOT NULL DEFAULT false,
    vulnerability_flag  boolean       NOT NULL DEFAULT false,
    in_pilot            boolean       NOT NULL DEFAULT false,
    created_at          timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT pilot_only_eligible CHECK (
        NOT in_pilot OR (customer_type = 'domestic' AND NOT psr_flag)
    )
);

-- D2 Consents
CREATE TABLE consent (
    consent_id            uuid          PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id            varchar(12)   NOT NULL REFERENCES customer_account (account_id),
    provider_consent_ref  varchar(64)   NOT NULL UNIQUE,
    bank_name             varchar(80)   NOT NULL,
    max_per_payment       numeric(10,2) NOT NULL CHECK (max_per_payment > 0),
    payments_per_month    smallint      NOT NULL CHECK (payments_per_month BETWEEN 1 AND 4),
    status                varchar(12)   NOT NULL CHECK (status IN ('active', 'revoked', 'expired')),
    valid_from            date          NOT NULL,
    valid_to              date          NOT NULL,
    revoked_at            timestamptz,
    created_at            timestamptz   NOT NULL DEFAULT now(),
    CHECK (valid_to > valid_from),
    CHECK (status <> 'revoked' OR revoked_at IS NOT NULL)
);
-- RUL-06: only one active consent per account
CREATE UNIQUE INDEX one_active_consent_per_account ON consent (account_id) WHERE status = 'active';

CREATE TABLE consent_event (
    event_id      bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    consent_id    uuid         NOT NULL REFERENCES consent (consent_id),
    event_type    varchar(20)  NOT NULL CHECK (event_type IN ('created', 'limits_changed', 'revoked', 'expired', 'renewed')),
    event_source  varchar(20)  NOT NULL CHECK (event_source IN ('customer_web', 'customer_app', 'bank', 'system', 'provider')),
    event_at      timestamptz  NOT NULL
);

-- D3 Bills and collection schedule
CREATE TABLE bill (
    bill_id          varchar(14)   PRIMARY KEY,
    account_id       varchar(12)   NOT NULL REFERENCES customer_account (account_id),
    bill_date        date          NOT NULL,
    amount_due       numeric(10,2) NOT NULL CHECK (amount_due >= 0),
    collection_date  date          NOT NULL,
    status           varchar(12)   NOT NULL CHECK (status IN ('open', 'part_paid', 'paid', 'overdue')),
    CHECK (collection_date >= bill_date)
);

-- D4 Payments
CREATE TABLE payment_request (
    payment_id            uuid          PRIMARY KEY DEFAULT gen_random_uuid(),
    bill_id               varchar(14)   NOT NULL REFERENCES bill (bill_id),
    consent_id            uuid          NOT NULL REFERENCES consent (consent_id),
    attempt_number        smallint      NOT NULL CHECK (attempt_number IN (1, 2)),
    amount_requested      numeric(10,2) NOT NULL CHECK (amount_requested > 0),
    status                varchar(12)   NOT NULL CHECK (status IN ('pending', 'paid', 'failed')),
    failure_reason        varchar(30)   CHECK (failure_reason IN ('insufficient_funds', 'consent_revoked', 'consent_expired', 'account_closed', 'technical_error')),
    provider_payment_ref  varchar(64)   UNIQUE,
    requested_at          timestamptz   NOT NULL,
    settled_at            timestamptz,
    matched_at            timestamptz,
    CHECK ((status = 'failed') = (failure_reason IS NOT NULL)),
    CHECK (status = 'paid' OR (settled_at IS NULL AND matched_at IS NULL))
);

-- RUL-09: never request more than the consent's maximum per payment
CREATE FUNCTION check_amount_within_limit() RETURNS trigger AS $$
DECLARE
    v_max numeric(10,2);
BEGIN
    SELECT max_per_payment INTO v_max FROM consent WHERE consent_id = NEW.consent_id;
    IF NEW.amount_requested > v_max THEN
        RAISE EXCEPTION 'RUL-09: amount % is above the consent maximum of %', NEW.amount_requested, v_max;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER payment_within_limit
    BEFORE INSERT OR UPDATE OF amount_requested, consent_id ON payment_request
    FOR EACH ROW EXECUTE FUNCTION check_amount_within_limit();

-- D5 Exceptions queue
CREATE TABLE reconciliation_exception (
    exception_id          bigint        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_id            uuid          REFERENCES payment_request (payment_id),
    provider_payment_ref  varchar(64)   NOT NULL,
    amount                numeric(10,2) NOT NULL,
    reason                varchar(40)   NOT NULL,
    status                varchar(12)   NOT NULL CHECK (status IN ('open', 'resolved')),
    opened_at             timestamptz   NOT NULL,
    resolved_at           timestamptz,
    resolved_by           varchar(40),
    CHECK (status = 'open' OR resolved_at IS NOT NULL)
);

CREATE TABLE notification (
    notification_id  bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id       varchar(12)  NOT NULL REFERENCES customer_account (account_id),
    template_code    varchar(5)   NOT NULL CHECK (template_code ~ '^N-0[1-8]$'),
    channel          varchar(10)  NOT NULL CHECK (channel IN ('email', 'app', 'sms', 'post')),
    sent_at          timestamptz  NOT NULL
);

CREATE TABLE collections_case (
    case_id              bigint       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id           varchar(12)  NOT NULL REFERENCES customer_account (account_id),
    payment_id           uuid         NOT NULL REFERENCES payment_request (payment_id),
    case_type            varchar(20)  NOT NULL CHECK (case_type IN ('agent_contact', 'collections')),
    payment_plan_agreed  boolean      NOT NULL DEFAULT false,
    status               varchar(12)  NOT NULL CHECK (status IN ('open', 'closed')),
    opened_at            timestamptz  NOT NULL,
    closed_at            timestamptz
);

-- G-01 refunds
CREATE TABLE refund (
    refund_id     varchar(32)   PRIMARY KEY,
    payment_id    uuid          NOT NULL REFERENCES payment_request (payment_id),
    amount        numeric(10,2) NOT NULL CHECK (amount > 0),
    status        varchar(12)   NOT NULL CHECK (status IN ('pending', 'paid', 'failed')),
    requested_at  timestamptz   NOT NULL
);

CREATE INDEX ON consent (account_id);
CREATE INDEX ON bill (account_id);
CREATE INDEX ON payment_request (bill_id);
CREATE INDEX ON payment_request (consent_id);
CREATE INDEX ON notification (account_id);
