-- Core FinOps Audit Logic (Read-Only Excerpt)
-- Selected DuckDB SQL excerpt illustrating canonical identity matching and
-- recurring SaaS waste flagging. Upstream ingestion, alias resolution, notice-window
-- calendars, and inactivity thresholds are maintained outside this repository.

WITH canonical_seats AS (
    SELECT
        s.subscription_id,
        s.vendor_code,
        {{ resolve_employee_id }}(s.seat_email) AS employee_id,
        s.billed_amount_eur,
        s.last_login_date,
        h.offboard_date,
        c.days_to_notice_cutoff
    FROM {{ stage_vendor_seats }} s
    LEFT JOIN {{ stage_hr_roster }} h
        ON {{ resolve_employee_id }}(s.seat_email) = h.employee_id
    LEFT JOIN {{ stage_contract_calendar }} c
        USING (vendor_code)
),
ranked_seats AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY vendor_code, employee_id
            ORDER BY last_login_date DESC NULLS LAST, subscription_id
        ) AS vendor_seat_rank
    FROM canonical_seats
)
SELECT
    subscription_id,
    vendor_code,
    billed_amount_eur,
    CASE
        WHEN offboard_date < {{ billing_period_start }}
            THEN 'ORPHAN_OFFBOARDED_SEAT'
        WHEN employee_id IS NOT NULL AND vendor_seat_rank > 1
            THEN 'DUPLICATE_EMPLOYEE_SEAT'
        WHEN days_to_notice_cutoff <= {{ notice_alert_days }}
             AND COALESCE(last_login_date, DATE '1900-01-01') < {{ inactivity_cutoff_date }}
            THEN 'RENEWAL_AT_RISK'
        ELSE 'RECONCILED_OK'
    END AS audit_flag
FROM ranked_seats;
