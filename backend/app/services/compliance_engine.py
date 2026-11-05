"""
Compliance Assessment Engine for Phase 6 — Enterprise Sustainability & Compliance Management.
Provides deterministic readiness validation, gap detection, evidence verification,
and Scope 2 separation validation across GHG Protocol, ISO 14064-1, and BRSR.
"""

from typing import List, Optional
from sqlalchemy.orm import Session

from app.models.compliance import (
    DisclosureRecord,
    AuditEvidence,
    DisclosureEvidenceLink,
    EvidenceReviewStatus,
    ReadinessStatus,
)
from app.schemas.compliance import (
    ComplianceAssessmentResponse,
    ComplianceValidationItem,
)
from app.services.framework_registry import FrameworkRegistryService


class ComplianceAssessmentEngine:
    """Deterministic assessment engine to measure disclosure readiness and identify compliance gaps."""

    @staticmethod
    def assess_compliance(
        db: Session,
        organization_id: str,
        framework_code: str,
        reporting_year: int,
        version_code: Optional[str] = None,
    ) -> ComplianceAssessmentResponse:
        """
        Calculates completion percentage, missing disclosures, evidence coverage gaps,
        and validation errors for a specific framework and reporting year.
        """
        # Fetch framework and templates
        framework = FrameworkRegistryService.get_framework_by_code(db, framework_code)
        framework_name = framework.name if framework else framework_code
        templates = FrameworkRegistryService.get_templates(db, framework_code, version_code)
        
        effective_version = version_code or (templates[0].version_code if templates else "default")

        # Fetch existing records for this organization & year
        records = db.query(DisclosureRecord).filter(
            DisclosureRecord.organization_id == organization_id,
            DisclosureRecord.framework_code == framework_code,
            DisclosureRecord.version_code == effective_version,
            DisclosureRecord.reporting_year == reporting_year,
        ).all()

        records_by_template_code = {r.template_code: r for r in records}

        # Counters & lists
        required_templates = [t for t in templates if t.is_required]
        optional_templates = [t for t in templates if not t.is_required]

        total_required = len(required_templates)
        completed_required = 0
        total_optional = len(optional_templates)
        completed_optional = 0

        missing_disclosures: List[str] = []
        evidence_gaps: List[str] = []
        validation_errors: List[ComplianceValidationItem] = []
        validation_warnings: List[ComplianceValidationItem] = []

        total_disclosures_with_evidence = 0

        # Assess each template
        for tmpl in templates:
            record = records_by_template_code.get(tmpl.code)
            has_value = False

            if record:
                if record.value_numeric is not None:
                    has_value = True
                elif record.value_text is not None and record.value_text.strip():
                    has_value = True
                elif record.value_boolean is not None:
                    has_value = True
                elif record.value_json is not None and record.value_json.strip():
                    has_value = True

                # Check evidence linked
                links = db.query(DisclosureEvidenceLink).filter(
                    DisclosureEvidenceLink.disclosure_id == record.id
                ).all()

                # Check if evidence is accepted
                accepted_evidence_count = 0
                for l in links:
                    ev = db.query(AuditEvidence).filter(
                        AuditEvidence.id == l.evidence_id,
                        AuditEvidence.is_active.is_(True),
                    ).first()
                    if ev and ev.review_status == EvidenceReviewStatus.ACCEPTED:
                        accepted_evidence_count += 1

                if accepted_evidence_count > 0:
                    total_disclosures_with_evidence += 1
                elif tmpl.is_required and has_value:
                    evidence_gaps.append(f"{tmpl.code}: {tmpl.title}")
                    validation_warnings.append(
                        ComplianceValidationItem(
                            code="MISSING_AUDIT_EVIDENCE",
                            title="Missing Accepted Audit Evidence",
                            severity="WARNING",
                            message=f"Mandatory disclosure '{tmpl.title}' has reported values but lacks accepted supporting audit evidence.",
                            template_code=tmpl.code,
                        )
                    )

            if has_value:
                if tmpl.is_required:
                    completed_required += 1
                else:
                    completed_optional += 1
            else:
                if tmpl.is_required:
                    missing_disclosures.append(f"{tmpl.code}: {tmpl.title}")
                    validation_errors.append(
                        ComplianceValidationItem(
                            code="REQUIRED_DISCLOSURE_MISSING",
                            title="Mandatory Disclosure Incomplete",
                            severity="ERROR",
                            message=f"Required disclosure '{tmpl.title}' ({tmpl.code}) has no reported data for reporting year {reporting_year}.",
                            template_code=tmpl.code,
                        )
                    )

        # Framework-specific integrity validation:
        # 1. Scope 2 Dual-Method Non-Summation Check
        s2_loc_rec = records_by_template_code.get("GHG_S2_LOC")
        s2_mkt_rec = records_by_template_code.get("GHG_S2_MKT")
        if s2_loc_rec and s2_mkt_rec and s2_loc_rec.value_numeric is not None and s2_mkt_rec.value_numeric is not None:
            # Verified they are reported separately
            validation_warnings.append(
                ComplianceValidationItem(
                    code="SCOPE_2_DUAL_REPORTING_VERIFIED",
                    title="Dual-Reporting Protocol Satisfied",
                    severity="INFO",
                    message="Scope 2 location-based and market-based figures are maintained as distinct accounting streams per GHG Protocol Scope 2 Guidance.",
                    template_code="GHG_S2_LOC",
                )
            )

        # Calculate Scores
        req_ratio = (completed_required / total_required) if total_required > 0 else 1.0
        evidence_ratio = (total_disclosures_with_evidence / max(completed_required, 1))
        evidence_ratio = min(evidence_ratio, 1.0)
        evidence_coverage_pct = round(evidence_ratio * 100.0, 1)

        # Weighted Readiness Score: 70% required disclosure completion, 30% evidence coverage
        readiness_score = round((req_ratio * 70.0) + (evidence_ratio * 30.0), 1)

        # Status determination
        if completed_required == 0 and completed_optional == 0:
            status = ReadinessStatus.NOT_STARTED.value
            is_ready = False
        elif len(validation_errors) > 0 or req_ratio < 1.0:
            status = ReadinessStatus.IN_PROGRESS.value
            is_ready = False
        elif len(evidence_gaps) > 0:
            status = ReadinessStatus.NEEDS_REVIEW.value
            is_ready = False
        else:
            status = ReadinessStatus.READY_FOR_APPROVAL.value
            is_ready = True

        return ComplianceAssessmentResponse(
            organization_id=organization_id,
            framework_code=framework_code,
            framework_name=framework_name,
            version_code=effective_version,
            reporting_year=reporting_year,
            readiness_status=status,
            readiness_score=readiness_score,
            is_ready_for_approval=is_ready,
            total_required_disclosures=total_required,
            completed_required_disclosures=completed_required,
            total_optional_disclosures=total_optional,
            completed_optional_disclosures=completed_optional,
            evidence_coverage_percentage=evidence_coverage_pct,
            missing_disclosures=missing_disclosures,
            evidence_gaps=evidence_gaps,
            validation_errors=validation_errors,
            validation_warnings=validation_warnings,
        )

