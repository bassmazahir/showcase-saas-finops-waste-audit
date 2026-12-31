"""Public data contract for the SaaS & Cloud FinOps Waste Audit workflow.

Production identity-to-spend matching, seat-inactivity rules, and renewal
alerts are maintained in a private repository and omitted from this preview.
"""

from dataclasses import dataclass
from datetime import date
from typing import Literal

WasteCategory = Literal[
    "DUPLICATE_SEAT",
    "INACTIVE_LICENSE",
    "AUTO_RENEWAL_RISK",
    "UNALLOCATED_COST_CENTER",
]


@dataclass(frozen=True)
class FinOpsWasteFinding:
    vendor_name: str
    cost_center: str | None
    waste_category: WasteCategory
    affected_seats: int
    monthly_waste_eur: float
    annualized_waste_eur: float
    next_renewal_date: date | None
    audit_ref: str


def run_saas_finops_audit(
    billing_export_path: str,
    identity_export_path: str,
) -> list[FinOpsWasteFinding]:
    """Identify recurring SaaS and cloud spend waste across billing and user lists."""
    raise NotImplementedError(
        "Private commercial engine. Request a sample report or internal license."
    )
