# FinOps Reconciliation & Audit Rules (Read-Only Specification)

This document lists the validation checks applied to synthetic SaaS billing and identity exports. Executable scripts and threshold parameters remain private.

## Check Matrix

| Rule ID | Input Scope | Condition Checked | Assigned Flag | Business Action |
| :--- | :--- | :--- | :--- | :--- |
| F-01 | Vendor seats vs. HR roster | Active paid seat assigned to an employee with offboard_date < billing_period_start | ORPHAN_OFFBOARDED_SEAT | Revoke seat and request credit note where eligible |
| F-02 | IdP directory vs. vendor seats | Multiple paid seats resolving to the same canonical employee_id on one vendor | DUPLICATE_EMPLOYEE_SEAT | Consolidate alias account into primary license |
| F-03 | Usage telemetry vs. contracts | Zero recorded logins across the trailing inactivity window | INACTIVE_LICENSE | Downgrade tier or reassign seat before next cycle |
| F-04 | Contract calendar vs. usage | Upcoming auto-renewal within notice window with inactive seats attached | RENEWAL_AT_RISK | Freeze renewal and reduce committed seat count |
| F-05 | Billing lines vs. cost centers | Missing or retired cost_center_code on approved vendor invoice | UNALLOCATED_COST_CENTER | Assign budget owner before monthly close |
