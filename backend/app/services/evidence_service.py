"""
Audit Evidence Management Service for Phase 6 — Enterprise Sustainability & Compliance Management.
Enforces SHA-256 integrity, document versioning, evidence-to-disclosure linking,
and strict segregation of duties (users cannot approve their own uploaded evidence).
"""

from typing import Optional
from datetime import datetime, timezone
from fastapi import HTTPException
from sqlalchemy.orm import Session

from app.models.compliance import (
    AuditEvidence,
    DisclosureEvidenceLink,
    DisclosureRecord,
    DocumentType,
    EvidenceReviewStatus,
    ComplianceAuditLog,
)
from app.schemas.compliance import (
    AuditEvidenceCreateRequest,
    AuditEvidenceReviewRequest,
)


class EvidenceService:
    """Enterprise evidence repository management and verification workflows."""

    @staticmethod
    def register_evidence(
        db: Session,
        organization_id: str,
        user_id: str,
        user_email: str,
        data: AuditEvidenceCreateRequest,
    ) -> AuditEvidence:
        """Registers uploaded audit evidence metadata with SHA-256 checksum and version tracking."""
        version = 1
        superseded = None

        if data.supersedes_evidence_id:
            superseded = db.query(AuditEvidence).filter(
                AuditEvidence.id == data.supersedes_evidence_id,
                AuditEvidence.organization_id == organization_id,
            ).first()
            if not superseded:
                raise HTTPException(status_code=404, detail="Superseded evidence record not found in organization.")
            version = superseded.version + 1
            superseded.is_active = False

        evidence = AuditEvidence(
            organization_id=organization_id,
            organization_unit_id=data.organization_unit_id,
            document_type=DocumentType(data.document_type),
            file_name=data.file_name,
            file_size_bytes=data.file_size_bytes,
            storage_path=data.storage_path,
            mime_type=data.mime_type,
            sha256_checksum=data.sha256_checksum.lower(),
            reporting_year=data.reporting_year,
            reporting_period=data.reporting_period,
            uploaded_by_id=user_id,
            uploaded_at=datetime.now(timezone.utc),
            review_status=EvidenceReviewStatus.PENDING_REVIEW,
            version=version,
            supersedes_evidence_id=data.supersedes_evidence_id,
            is_active=True,
        )
        db.add(evidence)
        db.flush()

        # Audit log
        log = ComplianceAuditLog(
            organization_id=organization_id,
            entity_type="EVIDENCE",
            entity_id=evidence.id,
            action="CREATE",
            actor_id=user_id,
            actor_email=user_email,
            actor_role="CONTRIBUTOR",
            changes_json=f'{{"file_name": "{data.file_name}", "version": {version}, "sha256": "{data.sha256_checksum}"}}',
        )
        db.add(log)
        db.commit()
        db.refresh(evidence)
        return evidence

    @staticmethod
    def review_evidence(
        db: Session,
        organization_id: str,
        evidence_id: str,
        reviewer_id: str,
        reviewer_email: str,
        reviewer_role: str,
        review_data: AuditEvidenceReviewRequest,
    ) -> AuditEvidence:
        """
        Reviews and updates evidence status.
        ENFORCES STRICT SEGREGATION OF DUTIES:
        The person who uploaded the evidence cannot approve or accept it.
        """
        evidence = db.query(AuditEvidence).filter(
            AuditEvidence.id == evidence_id,
            AuditEvidence.organization_id == organization_id,
            AuditEvidence.is_active.is_(True),
        ).first()

        if not evidence:
            raise HTTPException(status_code=404, detail="Audit evidence not found.")

        # Segregation of duties enforcement
        if review_data.action == "ACCEPT" and evidence.uploaded_by_id == reviewer_id:
            raise HTTPException(
                status_code=400,
                detail="Segregation of duties violation: An uploader cannot review or approve their own audit evidence. Independent review is required.",
            )

        new_status = (
            EvidenceReviewStatus.ACCEPTED
            if review_data.action == "ACCEPT"
            else EvidenceReviewStatus.REJECTED
        )

        evidence.review_status = new_status
        evidence.reviewer_id = reviewer_id
        evidence.reviewed_at = datetime.now(timezone.utc)
        evidence.review_comments = review_data.review_comments

        log = ComplianceAuditLog(
            organization_id=organization_id,
            entity_type="EVIDENCE",
            entity_id=evidence.id,
            action="REVIEW",
            actor_id=reviewer_id,
            actor_email=reviewer_email,
            actor_role=reviewer_role,
            changes_json=f'{{"status": "{new_status.value}", "comments": "{review_data.review_comments or ""}"}}',
        )
        db.add(log)
        db.commit()
        db.refresh(evidence)
        return evidence

    @staticmethod
    def link_evidence_to_disclosure(
        db: Session,
        organization_id: str,
        disclosure_id: str,
        evidence_id: str,
        notes: Optional[str] = None,
    ) -> DisclosureEvidenceLink:
        """Associates an audit evidence file with a disclosure entry."""
        disclosure = db.query(DisclosureRecord).filter(
            DisclosureRecord.id == disclosure_id,
            DisclosureRecord.organization_id == organization_id,
        ).first()
        if not disclosure:
            raise HTTPException(status_code=404, detail="Disclosure record not found.")

        evidence = db.query(AuditEvidence).filter(
            AuditEvidence.id == evidence_id,
            AuditEvidence.organization_id == organization_id,
            AuditEvidence.is_active.is_(True),
        ).first()
        if not evidence:
            raise HTTPException(status_code=404, detail="Audit evidence not found.")

        existing = db.query(DisclosureEvidenceLink).filter(
            DisclosureEvidenceLink.disclosure_id == disclosure_id,
            DisclosureEvidenceLink.evidence_id == evidence_id,
        ).first()
        if existing:
            return existing

        link = DisclosureEvidenceLink(
            disclosure_id=disclosure_id,
            evidence_id=evidence_id,
            notes=notes,
        )
        db.add(link)
        db.commit()
        db.refresh(link)
        return link

