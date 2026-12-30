# SaaS & Cloud FinOps Waste Audit

Read-only portfolio case study (synthetic data): Reconciles SaaS vendor invoices, identity-provider (IdP) user logs, HR offboarding dates, and cost-center mappings using Google Colab (Python + DuckDB SQL).

> Access note: Source notebooks, transformation queries, and threshold parameters are intentionally excluded from this public repository. Reviewers can inspect the design, reconciliation logic, and synthetic before/after evidence below. A live walkthrough in Google Colab is available during interviews.

## 1. Business Problem

Recurring software invoices are often approved at header level without checking seat assignment or employee status. Three recurring defects create silent spend leakage:

- Orphaned licenses: departed employees keep paid seats weeks or months after HR offboarding.
- Duplicate accounts: one person holds two paid seats under an alias or secondary email domain.
- Unnoticed auto-renewals: annual uplift clauses trigger before procurement or IT reviews utilization.

## 2. Conceptual Workflow

1. Raw intake: load four synthetic CSV exports (vendor billing, IdP active seats, HR roster, cost centers) into isolated DuckDB staging tables without altering source keys or amounts.
2. Identity & period alignment: normalize email aliases to a canonical employee key, convert amounts to EUR, and align billing cycles to contract renewal windows.
3. Exception tagging: flag post-offboarding seats, duplicate paid accounts, inactive licenses, and missing cost-center allocations before aggregation.
4. Decision view: publish one monthly spend-reconciliation table by vendor, license tier, and cost center.

## 3. Sample Before / After Evidence (Synthetic Data)

| Subscription ID | Billed Amount | Naive Status | Defect Isolated | Recoverable Spend | Audit Flag |
| :--- | ---: | :--- | :--- | ---: | :--- |
| SUB-2014 | 480.00 EUR | Active seat | Assigned to user offboarded 64 days earlier | 480.00 EUR | ORPHAN_OFFBOARDED_SEAT |
| SUB-2029 | 360.00 EUR | Active seat | Secondary alias mapped to an already licensed employee | 360.00 EUR | DUPLICATE_EMPLOYEE_SEAT |
| SUB-2041 | 1,450.00 EUR | Scheduled renewal | Zero logins in 90 days; notice window closes in 18 days | 1,450.00 EUR | RENEWAL_AT_RISK |

## 4. Operational Decision Enabled

IT and finance teams can reclaim orphaned seats immediately and halt low-usage annual renewals before the vendor notice deadline passes.

## 5. Repository Contents

- README.md — case overview, synthetic before/after evidence, and business decision enabled.
- audit-rules.md — read-only validation matrix (F-01 to F-05).
- logic-preview.sql — selected non-runnable DuckDB SQL excerpt.
