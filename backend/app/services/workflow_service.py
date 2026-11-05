"""
Review and Approval Workflow Service for Phase 6 — Enterprise Sustainability & Compliance Management.
Manages multi-stage workflows (Submit -> Review -> Approve), immutable ReportingSnapshots,
and controlled reopening with audit trails.
"""

import json
from typing import Optional
from datetime import datetime, timezone
from fastapi import HTTPException
from sqlalchemy.orm import Session

from app.models.compliance import (
    DisclosureRecord,
    AuditEvidence,
    DisclosureEvidenceLink,
    ReportingSnapshot,
    ComplianceAuditLog,
    SnapshotStatus,
    DisclosureReviewStatus,
)
from app.models.organization import Organization
from app.services.compliance_engine import ComplianceAssessmentEngine


class WorkflowService:
    """Enterprise multi-stage approval workflow and frozen reporting snapshot service."""

    @staticmethod
    def submit_package(
        db: Session,
        organization_id: str,
        framework_code: str,
        version_code: str,
        reporting_year: int,
        user_id: str,
        user_email: str,
        notes: Optional[str] = None,
    ) -> ReportingSnapshot:
        """Transitions reporting disclosures to SUBMITTED and establishes a working snapshot."""
        disclosures = db.query(DisclosureRecord).filter(
            DisclosureRecord.organization_id == organization_id,
            DisclosureRecord.framework_code == framework_code,
            DisclosureRecord.version_code == version_code,
            DisclosureRecord.reporting_year == reporting_year,
        ).all()

        if not disclosures:
            raise HTTPException(status_code=400, detail="No disclosures found for framework and reporting year to submit.")

        for d in disclosures:
            d.review_status = DisclosureReviewStatus.SUBMITTED

        # Evaluate compliance readiness
        assessment = ComplianceAssessmentEngine.assess_compliance(
            db, organization_id, framework_code, reporting_year, version_code
        )

        # Find or create latest snapshot
        snapshot = db.query(ReportingSnapshot).filter(
            ReportingSnapshot.organization_id == organization_id,
            ReportingSnapshot.framework_code == framework_code,
            ReportingSnapshot.reporting_year == reporting_year,
            ReportingSnapshot.status.in_([SnapshotStatus.DRAFT, SnapshotStatus.SUBMITTED, SnapshotStatus.REJECTED]),
        ).order_by(ReportingSnapshot.version.desc()).first()

        if not snapshot:
            snapshot = ReportingSnapshot(
                organization_id=organization_id,
                framework_code=framework_code,
                version_code=version_code,
                reporting_year=reporting_year,
                version=1,
                status=SnapshotStatus.SUBMITTED,
                readiness_score=assessment.readiness_score,
                disclosures_count=len(disclosures),
                snapshot_data_json="{}",
                submitted_by_id=user_id,
                submitted_at=datetime.now(timezone.utc),
            )
            db.add(snapshot)
            db.flush()
        else:
            snapshot.status = SnapshotStatus.SUBMITTED
            snapshot.readiness_score = assessment.readiness_score
            snapshot.disclosures_count = len(disclosures)
            snapshot.submitted_by_id = user_id
            snapshot.submitted_at = datetime.now(timezone.utc)
            db.flush()

        log = ComplianceAuditLog(
            organization_id=organization_id,
            entity_type="SNAPSHOT",
            entity_id=snapshot.id,
            action="SUBMIT",
            actor_id=user_id,
            actor_email=user_email,
            actor_role="CONTRIBUTOR",
            changes_json=f'{{"status": "SUBMITTED", "readiness_score": {assessment.readiness_score}, "notes": "{notes or ""}"}}',
        )
        db.add(log)
        db.commit()
        db.refresh(snapshot)
        return snapshot

    @staticmethod
    def review_package(
        db: Session,
        organization_id: str,
        framework_code: str,
        version_code: str,
        reporting_year: int,
        reviewer_id: str,
        reviewer_email: str,
        reviewer_role: str,
        action: str,  # APPROVE_FOR_FINAL or REJECT
        review_comments: str,
    ) -> ReportingSnapshot:
        """Manager / Reviewer evaluates the submitted disclosures and advances or rejects package."""
        snapshot = db.query(ReportingSnapshot).filter(
            ReportingSnapshot.organization_id == organization_id,
            ReportingSnapshot.framework_code == framework_code,
            ReportingSnapshot.reporting_year == reporting_year,
            ReportingSnapshot.status.in_([SnapshotStatus.SUBMITTED, SnapshotStatus.UNDER_REVIEW]),
        ).order_by(ReportingSnapshot.version.desc()).first()

        if not snapshot:
            raise HTTPException(status_code=404, detail="No submitted reporting package awaiting review.")

        disclosures = db.query(DisclosureRecord).filter(
            DisclosureRecord.organization_id == organization_id,
            DisclosureRecord.framework_code == framework_code,
            DisclosureRecord.version_code == version_code,
            DisclosureRecord.reporting_year == reporting_year,
        ).all()

        if action == "APPROVE_FOR_FINAL":
            snapshot.status = SnapshotStatus.READY_FOR_APPROVAL
            for d in disclosures:
                d.review_status = DisclosureReviewStatus.ACCEPTED
                d.reviewer_id = reviewer_id
                d.reviewed_at = datetime.now(timezone.utc)
        else:
            snapshot.status = SnapshotStatus.REJECTED
            for d in disclosures:
                d.review_status = DisclosureReviewStatus.REJECTED
                d.reviewer_id = reviewer_id
                d.reviewed_at = datetime.now(timezone.utc)
                d.review_comments = review_comments

        snapshot.reviewed_by_id = reviewer_id
        snapshot.reviewed_at = datetime.now(timezone.utc)

        log = ComplianceAuditLog(
            organization_id=organization_id,
            entity_type="SNAPSHOT",
            entity_id=snapshot.id,
            action="REVIEW",
            actor_id=reviewer_id,
            actor_email=reviewer_email,
            actor_role=reviewer_role,
            changes_json=f'{{"status": "{snapshot.status.value}", "comments": "{review_comments}"}}',
        )
        db.add(log)
        db.commit()
        db.refresh(snapshot)
        return snapshot

    @staticmethod
    def approve_snapshot(
        db: Session,
        organization_id: str,
        framework_code: str,
        version_code: str,
        reporting_year: int,
        approver_id: str,
        approver_email: str,
        approver_role: str,
        approval_notes: Optional[str] = None,
    ) -> ReportingSnapshot:
        """
        Final authorization by Organization Administrator.
        FREEZES complete reporting snapshot state (disclosures, evidence hashes, metadata).
        Approved snapshot is completely immutable.
        """
        snapshot = db.query(ReportingSnapshot).filter(
            ReportingSnapshot.organization_id == organization_id,
            ReportingSnapshot.framework_code == framework_code,
            ReportingSnapshot.reporting_year == reporting_year,
            ReportingSnapshot.status == SnapshotStatus.READY_FOR_APPROVAL,
        ).order_by(ReportingSnapshot.version.desc()).first()

        if not snapshot:
            raise HTTPException(
                status_code=400,
                detail="Reporting package is not in READY_FOR_APPROVAL state. Must be submitted and reviewed first.",
            )

        # Gather complete freeze data
        disclosures = db.query(DisclosureRecord).filter(
            DisclosureRecord.organization_id == organization_id,
            DisclosureRecord.framework_code == framework_code,
            DisclosureRecord.version_code == version_code,
            DisclosureRecord.reporting_year == reporting_year,
        ).all()

        disc_payload = []
        evidence_ids = set()

        for d in disclosures:
            links = db.query(DisclosureEvidenceLink).filter(DisclosureEvidenceLink.disclosure_id == d.id).all()
            linked_ev_ids = [l.evidence_id for l in links]
            evidence_ids.update(linked_ev_ids)

            disc_payload.append({
                "template_code": d.template_code,
                "value_numeric": d.value_numeric,
                "value_text": d.value_text,
                "value_boolean": d.value_boolean,
                "unit": d.unit,
                "data_source": d.data_source,
                "source_reference": d.source_reference,
                "calculation_methodology": d.calculation_methodology,
                "linked_evidence_ids": linked_ev_ids,
            })

        evidence_records = db.query(AuditEvidence).filter(AuditEvidence.id.in_(list(evidence_ids))).all() if evidence_ids else []
        ev_payload = [
            {
                "id": e.id,
                "file_name": e.file_name,
                "document_type": e.document_type.value,
                "sha256_checksum": e.sha256_checksum,
                "file_size_bytes": e.file_size_bytes,
                "review_status": e.review_status.value,
            }
            for e in evidence_records
        ]

        org = db.query(Organization).filter(Organization.id == organization_id).first()

        frozen_dict = {
            "organization": {
                "id": organization_id,
                "name": org.name if org else "",
                "consolidation_method": org.consolidation_method.value if org else "OPERATIONAL_CONTROL",
                "country": org.country if org else "India",
            },
            "framework": {
                "code": framework_code,
                "version": version_code,
                "reporting_year": reporting_year,
            },
            "approval_metadata": {
                "approver_id": approver_id,
                "approver_email": approver_email,
                "approved_at": datetime.now(timezone.utc).isoformat(),
                "approval_notes": approval_notes,
            },
            "disclosures": disc_payload,
            "evidence": ev_payload,
        }

        snapshot.status = SnapshotStatus.APPROVED
        snapshot.snapshot_data_json = json.dumps(frozen_dict)
        snapshot.disclosures_count = len(disc_payload)
        snapshot.evidence_count = len(ev_payload)
        snapshot.approved_by_id = approver_id
        snapshot.approved_at = datetime.now(timezone.utc)

        log = ComplianceAuditLog(
            organization_id=organization_id,
            entity_type="SNAPSHOT",
            entity_id=snapshot.id,
            action="APPROVE",
            actor_id=approver_id,
            actor_email=approver_email,
            actor_role=approver_role,
            changes_json=f'{{"status": "APPROVED", "disclosures": {len(disc_payload)}, "evidence": {len(ev_payload)}}}',
        )
        db.add(log)
        db.commit()
        db.refresh(snapshot)
        return snapshot

    @staticmethod
    def reopen_package(
        db: Session,
        organization_id: str,
        framework_code: str,
        version_code: str,
        reporting_year: int,
        user_id: str,
        user_email: str,
        user_role: str,
        reopen_justification: str,
    ) -> ReportingSnapshot:
        """
        Controlled reopening of an APPROVED reporting package.
        Preserves previous approved snapshot as immutable historical record,
        and provisions a new snapshot version (version + 1) in REOPENED/DRAFT state.
        """
        if not reopen_justification or not reopen_justification.strip():
            raise HTTPException(status_code=400, detail="Formal justification is strictly required to reopen an approved compliance report.")

        approved_snapshot = db.query(ReportingSnapshot).filter(
            ReportingSnapshot.organization_id == organization_id,
            ReportingSnapshot.framework_code == framework_code,
            ReportingSnapshot.reporting_year == reporting_year,
            ReportingSnapshot.status == SnapshotStatus.APPROVED,
        ).order_by(ReportingSnapshot.version.desc()).first()

        if not approved_snapshot:
            raise HTTPException(status_code=404, detail="No approved reporting snapshot found to reopen.")

        # Mark current snapshot as reopened
        approved_snapshot.status = SnapshotStatus.REOPENED
        approved_snapshot.reopen_justification = reopen_justification
        approved_snapshot.reopened_by_id = user_id
        approved_snapshot.reopened_at = datetime.now(timezone.utc)

        # Create new version in DRAFT
        new_version = approved_snapshot.version + 1
        new_snapshot = ReportingSnapshot(
            organization_id=organization_id,
            framework_code=framework_code,
            version_code=version_code,
            reporting_year=reporting_year,
            version=new_version,
            parent_snapshot_id=approved_snapshot.id,
            status=SnapshotStatus.DRAFT,
            readiness_score=approved_snapshot.readiness_score,
            disclosures_count=approved_snapshot.disclosures_count,
            evidence_count=approved_snapshot.evidence_count,
            snapshot_data_json="{}",
        )
        db.add(new_snapshot)
        db.flush()

        # Reset disclosure review status to DRAFT for corrections
        disclosures = db.query(DisclosureRecord).filter(
            DisclosureRecord.organization_id == organization_id,
            DisclosureRecord.framework_code == framework_code,
            DisclosureRecord.version_code == version_code,
            DisclosureRecord.reporting_year == reporting_year,
        ).all()
        for d in disclosures:
            d.review_status = DisclosureReviewStatus.DRAFT

        log = ComplianceAuditLog(
            organization_id=organization_id,
            entity_type="SNAPSHOT",
            entity_id=new_snapshot.id,
            action="REOPEN",
            actor_id=user_id,
            actor_email=user_email,
            actor_role=user_role,
            changes_json=f'{{"reopened_version": {approved_snapshot.version}, "new_version": {new_version}, "justification": "{reopen_justification}"}}',
        )
        db.add(log)
        db.commit()
        db.refresh(new_snapshot)
        return new_snapshot

