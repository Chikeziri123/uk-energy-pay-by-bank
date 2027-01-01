"""
Project Bridge synthetic data generator.
Creates fictional accounts, consents, bills and payments for the Pay by Bank pilot
(February to April 2027) and writes seed-data.sql plus one CSV per table.
All data is made up. No real people, accounts or banks.
Run:  python generate_data.py
"""
import csv, os, random, uuid
from datetime import date, datetime, timedelta, timezone
from decimal import Decimal, ROUND_UP, ROUND_HALF_UP

random.seed(2027)
NS = uuid.UUID("6f1b6a2e-8c1d-4f5e-9a3b-2b7c0d4e5f60")
def uid(*parts): return str(uuid.uuid5(NS, "-".join(map(str, parts))))
def money(x): return Decimal(x).quantize(Decimal("0.01"), ROUND_HALF_UP)
def ts(d, h=9, m=0, s=0): return datetime(d.year, d.month, d.day, h, m, s, tzinfo=timezone.utc)
UTC = timezone.utc

N_ACCOUNTS = 2000
BANKS = ["Northgate Bank", "Riverside Building Society", "Crown Street Bank", "Harbour Mutual", "Pennine Bank", "Oakfield Bank"]
PILOT_MONTHS = [date(2027, 2, 1), date(2027, 3, 1), date(2027, 4, 1)]

accounts, consents, events, bills, payments = [], [], [], [], []
exceptions, notifications, cases, refunds = [], [], [], []

# ---- accounts: mix from the brief (62% DD, 28% pay on receipt, 10% prepayment), plus a few business accounts
for i in range(1, N_ACCOUNTS + 1):
    aid = f"ACC-{100000 + i:06d}"
    r = random.random()
    if r < 0.02:
        ctype, method = "business", random.choice(["direct_debit", "pay_on_receipt"])
    elif r < 0.12:
        ctype, method = "prepayment", "prepayment"
    elif r < 0.12 + 0.88 * 0.70:
        ctype, method = "domestic", "direct_debit"
    else:
        ctype, method = "domestic", "pay_on_receipt"
    psr = ctype != "business" and random.random() < 0.20
    vuln = random.random() < 0.05
    has_email = random.random() < 0.92
    accounts.append(dict(account_id=aid, email=f"customer{i}@example.com" if has_email else None,
        mobile=f"07700 9{i:05d}"[:13], customer_type=ctype, payment_method=method, current_balance=money(0),
        psr_flag=psr, vulnerability_flag=vuln, in_pilot=False,
        created_at=ts(date(2019, 1, 1) + timedelta(days=random.randint(0, 2500)))))

# ---- pilot selection (RUL-19): domestic, not PSR, no vulnerability flag; 60% of eligible invited
eligible = [a for a in accounts if a["customer_type"] == "domestic" and not a["psr_flag"] and not a["vulnerability_flag"]]
for a in eligible:
    if random.random() < 0.60:
        a["in_pilot"] = True
pilot = [a for a in accounts if a["in_pilot"]]

# ---- consents: 45% of the pilot group take up Pay by Bank in January 2027
takers = [a for a in pilot if random.random() < 0.45]
for n, a in enumerate(takers, 1):
    avg_bill = money(random.triangular(45, 260, 110))
    suggested = (avg_bill * Decimal("1.5") / 10).to_integral_value(ROUND_UP) * 10   # RUL-02
    cdate = date(2027, 1, 4) + timedelta(days=random.randint(0, 24))
    cid = uid("consent", a["account_id"])
    c = dict(consent_id=cid, account_id=a["account_id"], provider_consent_ref=f"cns_{cid[:8]}",
             bank_name=random.choice(BANKS), max_per_payment=money(suggested), payments_per_month=2,
             status="active", valid_from=cdate, valid_to=date(cdate.year + 3, cdate.month, cdate.day) - timedelta(days=1),
             revoked_at=None, created_at=ts(cdate, random.randint(8, 21), random.randint(0, 59)), _avg=avg_bill)
    consents.append(c)
    a["payment_method"] = "pay_by_bank"          # RUL-06: Direct Debit ends
    events.append(dict(consent_id=cid, event_type="created", event_source=random.choice(["customer_web", "customer_app"]), event_at=c["created_at"]))
    notifications.append(dict(account_id=a["account_id"], template_code="N-01", channel="email" if a["email"] else "sms", sent_at=c["created_at"] + timedelta(minutes=1)))

acct = {a["account_id"]: a for a in accounts}
# 3% of consents are revoked at the bank during the pilot
revoke_dates = {}
for c in random.sample(consents, max(1, round(len(consents) * 0.03))):
    rd = date(2027, random.choice([2, 3]), random.randint(8, 25))
    revoke_dates[c["consent_id"]] = rd
# two customers are flagged as vulnerable after joining (RUL-17)
late_vuln = set(c["account_id"] for c in random.sample([c for c in consents if c["consent_id"] not in revoke_dates], 2))

pay_seq = 0
def new_payment(bill, c, attempt, amount, status, reason, req_at, key):
    global pay_seq
    pay_seq += 1
    pid = uid("payment", key)
    p = dict(payment_id=pid, bill_id=bill["bill_id"], consent_id=c["consent_id"], attempt_number=attempt,
             amount_requested=amount, status=status, failure_reason=reason,
             provider_payment_ref=f"pay_{pid[:8]}" if status != "pending" else None,
             requested_at=req_at, settled_at=None, matched_at=None)
    if status == "paid":
        p["settled_at"] = req_at + timedelta(seconds=random.randint(2, 9))
        p["matched_at"] = p["settled_at"] + timedelta(minutes=random.randint(5, 240))   # RUL-10 same day
    payments.append(p)
    return p

def add_working_days(d, n):
    while n:
        d += timedelta(days=1)
        if d.weekday() < 5: n -= 1
    return d

force_tech = 3; force_above = 0
for c in consents:
    a = acct[c["account_id"]]
    for m, month in enumerate(PILOT_MONTHS):
        bid = f"BL{month:%y%m}-{c['account_id'][4:]}"
        season = Decimal("1.15") if month.month == 2 else (Decimal("1.0") if month.month == 3 else Decimal("0.85"))
        amount = money(c["_avg"] * season * Decimal(random.uniform(0.85, 1.15)))
        if random.random() < 0.05:                    # some bills come in above the limit (DT-03)
            amount = money(c["max_per_payment"] + Decimal(random.randint(8, 60)))
        bill_date = month - timedelta(days=14)
        b = dict(bill_id=bid, account_id=a["account_id"], bill_date=bill_date, amount_due=amount,
                 collection_date=month, status="open")
        bills.append(b)
        rd = revoke_dates.get(c["consent_id"])
        if rd and rd < month:
            b["status"] = "overdue" if random.random() < 0.5 else "open"
            continue                                   # DT-01: consent not active, no payment
        notice_at = ts(add_working_days(month - timedelta(days=9), 0), 7, 30)
        notifications.append(dict(account_id=a["account_id"], template_code="N-02", channel="email" if a["email"] else "sms", sent_at=notice_at))
        request = min(amount, c["max_per_payment"])    # RUL-09
        if amount > c["max_per_payment"]:
            notifications.append(dict(account_id=a["account_id"], template_code="N-03", channel="email" if a["email"] else "sms", sent_at=notice_at + timedelta(minutes=2)))
        req_at = ts(month, 6, random.randint(0, 59), random.randint(0, 59))
        r = random.random()
        if force_tech > 0 and r < 0.02:
            force_tech -= 1
            new_payment(b, c, 1, request, "failed", "technical_error", req_at, (bid, "t"))
            req_at = req_at + timedelta(hours=3)        # DT-02: retried same day, same attempt number
            r = 1.0
        if r < 0.016:
            p1 = new_payment(b, c, 1, request, "failed", "insufficient_funds", req_at, (bid, 1))
            notifications.append(dict(account_id=a["account_id"], template_code="N-04", channel="sms", sent_at=req_at + timedelta(minutes=20)))
            if a["account_id"] in late_vuln:            # RUL-17: no retry, agent contact
                a["vulnerability_flag"] = True
                cases.append(dict(account_id=a["account_id"], payment_id=p1["payment_id"], case_type="agent_contact",
                                  payment_plan_agreed=True, status="closed", opened_at=req_at + timedelta(minutes=25),
                                  closed_at=req_at + timedelta(days=2)))
                b["status"] = "overdue"
                continue
            retry_at = ts(add_working_days(month, 3), 6, random.randint(0, 59))   # RUL-12
            if random.random() < 0.6:
                new_payment(b, c, 2, request, "paid", None, retry_at, (bid, 2))
                b["status"] = "paid" if request == amount else "part_paid"
            else:
                p2 = new_payment(b, c, 2, request, "failed", "insufficient_funds", retry_at, (bid, 2))
                notifications.append(dict(account_id=a["account_id"], template_code="N-04", channel="sms", sent_at=retry_at + timedelta(minutes=20)))
                cases.append(dict(account_id=a["account_id"], payment_id=p2["payment_id"], case_type="collections",   # RUL-14
                                  payment_plan_agreed=random.random() < 0.5, status="open", opened_at=retry_at + timedelta(hours=1), closed_at=None))
                b["status"] = "overdue"
        else:
            new_payment(b, c, 1, request, "paid", None, req_at, (bid, 1))
            b["status"] = "paid" if request == amount else "part_paid"
    if c["consent_id"] in revoke_dates:
        rd = revoke_dates[c["consent_id"]]
        c["status"] = "revoked"; c["revoked_at"] = ts(rd, 19, 42)
        a["payment_method"] = "pay_on_receipt"       # RUL-05
        events.append(dict(consent_id=c["consent_id"], event_type="revoked", event_source="bank", event_at=c["revoked_at"]))
        notifications.append(dict(account_id=a["account_id"], template_code="N-05", channel="email" if a["email"] else "sms", sent_at=c["revoked_at"] + timedelta(hours=14)))

# ---- balances: amount still owed on pilot bills
paid_by_bill = {}
for p in payments:
    if p["status"] == "paid": paid_by_bill[p["bill_id"]] = paid_by_bill.get(p["bill_id"], 0) + p["amount_requested"]
for b in bills:
    owed = b["amount_due"] - paid_by_bill.get(b["bill_id"], 0)
    acct[b["account_id"]]["current_balance"] += owed
# ---- reconciliation exceptions: 3 payments arrive with a reference we do not recognise
for k, (amt, d, resolved) in enumerate([("96.40", date(2027, 2, 1), True), ("142.75", date(2027, 3, 1), True), ("118.20", date(2027, 4, 1), False)]):
    exceptions.append(dict(payment_id=None, provider_payment_ref=f"pay_unk{k+1:05d}", amount=money(amt), reason="unknown payment reference",
                           status="resolved" if resolved else "open", opened_at=ts(d, 18, 5),
                           resolved_at=ts(d + timedelta(days=1), 11, 20) if resolved else None, resolved_by="finance.analyst" if resolved else None))
# ---- refunds: 5 credit balances refunded
for k, p in enumerate(random.sample([p for p in payments if p["status"] == "paid"], 5)):
    refunds.append(dict(refund_id=f"ref_{uid('refund', k)[:8]}", payment_id=p["payment_id"], amount=money(random.uniform(12, 60)),
                        status="paid", requested_at=p["settled_at"] + timedelta(days=random.randint(10, 20))))

# ---- write files
TABLES = [
 ("customer_account", accounts, ["account_id","email","mobile","customer_type","payment_method","current_balance","psr_flag","vulnerability_flag","in_pilot","created_at"]),
 ("consent", consents, ["consent_id","account_id","provider_consent_ref","bank_name","max_per_payment","payments_per_month","status","valid_from","valid_to","revoked_at","created_at"]),
 ("consent_event", events, ["consent_id","event_type","event_source","event_at"]),
 ("bill", bills, ["bill_id","account_id","bill_date","amount_due","collection_date","status"]),
 ("payment_request", payments, ["payment_id","bill_id","consent_id","attempt_number","amount_requested","status","failure_reason","provider_payment_ref","requested_at","settled_at","matched_at"]),
 ("reconciliation_exception", exceptions, ["payment_id","provider_payment_ref","amount","reason","status","opened_at","resolved_at","resolved_by"]),
 ("notification", notifications, ["account_id","template_code","channel","sent_at"]),
 ("collections_case", cases, ["account_id","payment_id","case_type","payment_plan_agreed","status","opened_at","closed_at"]),
 ("refund", refunds, ["refund_id","payment_id","amount","status","requested_at"]),
]
def sql(v):
    if v is None: return "NULL"
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, (int, Decimal)): return str(v)
    if isinstance(v, datetime): return "'" + v.strftime("%Y-%m-%d %H:%M:%S+00") + "'"
    if isinstance(v, date): return "'" + v.isoformat() + "'"
    return "'" + str(v).replace("'", "''") + "'"
def csvv(v):
    if v is None: return ""
    if isinstance(v, datetime): return v.strftime("%Y-%m-%d %H:%M:%S+00")
    return str(v).lower() if isinstance(v, bool) else str(v)

os.makedirs("csv", exist_ok=True)
with open("seed-data.sql", "w", encoding="utf-8") as f:
    f.write("-- Project Bridge synthetic data (made up, no real customers). Generated by generate_data.py\n")
    f.write("-- Run schema.sql first.\nSET search_path TO project_bridge;\nBEGIN;\n")
    for name, rows, cols in TABLES:
        with open(f"csv/{name}.csv", "w", newline="", encoding="utf-8") as cf:
            w = csv.writer(cf); w.writerow(cols)
            for r in rows: w.writerow([csvv(r[c]) for c in cols])
        for i in range(0, len(rows), 500):
            chunk = rows[i:i+500]
            f.write(f"\nINSERT INTO {name} ({', '.join(cols)}) VALUES\n")
            f.write(",\n".join("(" + ", ".join(sql(r[c]) for c in cols) + ")" for r in chunk) + ";\n")
    f.write("\nCOMMIT;\n")
for name, rows, _ in TABLES: print(f"{name:26s}{len(rows):6d}")
