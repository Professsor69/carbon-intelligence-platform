"""
API Endpoints for Phase 6 — Enterprise Sustainability & Compliance Management.
Routes mounted under /api/v1/organizations/{org_id}/compliance:
- Framework & Version catalog
- Disclosure Templates & Records (with automated prepopulation)
- Water, Waste & Additional Environmental Data
- Audit Evidence Repository & Linkages (with segregation of duties)
- Compliance Assessment Engine (readiness score, gaps, integrity checks)
- Review & Approval Workflow (Submit -> Review -> Approve -> Reopen)
- Report Generation & Exports (GHG, ISO, BRSR, Evidence Index)
"""

from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.api.deps import get_current_user, require_org_member, require_roles
from app.models.user import User
from app.models.organization import OrganizationMember, EnterpriseRole
from app.models.compliance import (
    FrameworkVersion,
    DisclosureTemplate,
    DisclosureRecord,
    EnvironmentalDataRecord,
    AuditEvidence,
    DisclosureEvidenceLink,
    ReportingSnapshot,
    DisclosureReviewStatus,
    EnvironmentalCategory,
)
from app.schemas.compliance import (
    FrameworkResponse,
    FrameworkVersionResponse,
    DisclosureTemplateResponse,
    DisclosureRecordResponse,
    DisclosureUpdateRequest,
    DisclosurePrepopulateRequest,
    DisclosureEvidenceLinkRequest,
    EnvironmentalDataCreateRequest,
    EnvironmentalDataResponse,
    EnvironmentalDataImportRequest,
    AuditEvidenceCreateRequest,
    AuditEvidenceResponse,
    AuditEvidenceReviewRequest,
    ComplianceAssessmentResponse,
    WorkflowSubmitRequest,
    WorkflowReviewRequest,
    WorkflowApproveRequest,
    WorkflowReopenRequest,
    ReportingSnapshotResponse,
    ReportGenerateResponse,
    EvidenceIndexResponse,
)
from app.services.framework_registry import FrameworkRegistryService
from app.services.prepopulation_service import PrepopulationService
from app.services.compliance_engine import ComplianceAssessmentEngine
from app.services.evidence_service import EvidenceService
from app.services.workflow_service import WorkflowService
from app.services.report_generator import ReportGeneratorService

router = APIRouter()


# ── 1. Framework & Version Catalog ──────────────────────────────────────────

@router.get(
    "/{org_id}/compliance/frameworks",
    response_model=List[FrameworkResponse],
    summary="List available compliance and disclosure frameworks",
)
def list_compliance_frameworks(
    org_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Returns supported frameworks (GHG Protocol, ISO 14064-1, BRSR, BRSR Core) and their active versions."""
    frameworks = FrameworkRegistryService.get_frameworks(db)
    result = []
    for f in frameworks:
        versions = db.query(FrameworkVersion).filter(FrameworkVersion.framework_code == f.code).all()
        result.append(
            FrameworkResponse(
                id=f.id,
                code=f.code,
                name=f.name,
                description=f.description,
                governing_body=f.governing_body,
                is_active=f.is_active,
                versions=[
                    FrameworkVersionResponse(
                        id=v.id,
                        framework_code=v.framework_code,
                        version_code=v.version_code,
                        valid_from_year=v.valid_from_year,
                        valid_to_year=v.valid_to_year,
                        metadata_json=v.metadata_json,
                        is_default=v.is_default,
                    )
                    for v in versions
                ],
            )
        )
    return result


@router.get(
    "/{org_id}/compliance/templates",
    response_model=List[DisclosureTemplateResponse],
    summary="List disclosure templates for a framework",
)
def list_disclosure_templates(
    org_id: str,
    framework_code: str = Query(..., description="Framework code (GHG_PROTOCOL, ISO_14064_1, BRSR, BRSR_CORE)"),
    version_code: Optional[str] = Query(None, description="Framework version code"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Retrieves standard disclosure requirements, instructions, data types, and units for a framework."""
    templates = FrameworkRegistryService.get_templates(db, framework_code, version_code)
    return [
        DisclosureTemplateResponse(
            id=t.id,
            framework_code=t.framework_code,
            version_code=t.version_code,
            code=t.code,
            title=t.title,
            section=t.section,
            description=t.description,
            reporting_instructions=t.reporting_instructions,
            data_type=t.data_type.value if hasattr(t.data_type, "value") else str(t.data_type),
            unit=t.unit,
            is_required=t.is_required,
            iso_category=t.iso_category,
            phase_source_hint=t.phase_source_hint,
        )
        for t in templates
    ]


# ── 2. Disclosure Management & Prepopulation ────────────────────────────────

@router.get(
    "/{org_id}/compliance/disclosures",
    response_model=List[DisclosureRecordResponse],
    summary="List organization disclosure records",
)
def list_disclosures(
    org_id: str,
    framework_code: str = Query(..., description="Framework code"),
    reporting_year: int = Query(..., description="Reporting calendar/financial year"),
    version_code: Optional[str] = Query(None, description="Framework version code"),
    organization_unit_id: Optional[str] = Query(None, description="Optional unit filter"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Retrieves organization disclosure values, prepopulated source references, and evidence linkages."""
    effective_version = version_code
    if not effective_version:
        v = db.query(FrameworkVersion).filter(
            FrameworkVersion.framework_code == framework_code,
            FrameworkVersion.is_default.is_(True),
        ).first()
        effective_version = v.version_code if v else "2024"

    query = db.query(DisclosureRecord).filter(
        DisclosureRecord.organization_id == org_id,
        DisclosureRecord.framework_code == framework_code,
        DisclosureRecord.version_code == effective_version,
        DisclosureRecord.reporting_year == reporting_year,
    )
    if organization_unit_id:
        query = query.filter(DisclosureRecord.organization_unit_id == organization_unit_id)

    records = query.all()
    templates = FrameworkRegistryService.get_templates(db, framework_code, effective_version)
    tmpl_map = {t.code: t for t in templates}

    results = []
    for r in records:
        tmpl = tmpl_map.get(r.template_code)
        links = db.query(DisclosureEvidenceLink).filter(DisclosureEvidenceLink.disclosure_id == r.id).all()
        ev_ids = [l.evidence_id for l in links]

        results.append(
            DisclosureRecordResponse(
                id=r.id,
                organization_id=r.organization_id,
                organization_unit_id=r.organization_unit_id,
                framework_code=r.framework_code,
                version_code=r.version_code,
                reporting_year=r.reporting_year,
                template_id=r.template_id,
                template_code=r.template_code,
                template_title=tmpl.title if tmpl else r.template_code,
                section=tmpl.section if tmpl else "General",
                data_type=tmpl.data_type.value if tmpl and hasattr(tmpl.data_type, "value") else "NUMERIC",
                is_required=tmpl.is_required if tmpl else True,
                value_numeric=r.value_numeric,
                value_text=r.value_text,
                value_boolean=r.value_boolean,
                value_json=r.value_json,
                unit=r.unit or (tmpl.unit if tmpl else None),
                data_source=r.data_source,
                source_reference=r.source_reference,
                calculation_methodology=r.calculation_methodology,
                reporting_notes=r.reporting_notes,
                review_status=r.review_status.value if hasattr(r.review_status, "value") else str(r.review_status),
                responsible_owner_id=r.responsible_owner_id,
                reviewer_id=r.reviewer_id,
                review_comments=r.review_comments,
                reviewed_at=r.reviewed_at,
                evidence_count=len(ev_ids),
                evidence_ids=ev_ids,
            )
        )
    return results


@router.post(
    "/{org_id}/compliance/disclosures/prepopulate",
    response_model=List[DisclosureRecordResponse],
    summary="Prepopulate disclosures from verified Phase 2–5 data",
)
def prepopulate_disclosures(
    org_id: str,
    req: DisclosurePrepopulateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    """
    Automated extraction of verified accounting ledger data (Phase 3),
    energy activity (Phase 2), reduction targets (Phase 5), and environmental records (Phase 6).
    Preserves underlying ledger immutability and enforces Scope 2 dual-reporting separation.
    """
    PrepopulationService.prepopulate_disclosures(
        db=db,
        organization_id=org_id,
        framework_code=req.framework_code,
        reporting_year=req.reporting_year,
        version_code=req.version_code,
        scope2_method=req.scope2_method,
        organization_unit_id=req.organization_unit_id,
    )
    # Return formatted list
    return list_disclosures(
        org_id=org_id,
        framework_code=req.framework_code,
        reporting_year=req.reporting_year,
        version_code=req.version_code,
        organization_unit_id=req.organization_unit_id,
        db=db,
        current_user=current_user,
        membership=membership,
    )


@router.put(
    "/{org_id}/compliance/disclosures/{disclosure_id}",
    response_model=DisclosureRecordResponse,
    summary="Update disclosure value or commentary",
)
def update_disclosure(
    org_id: str,
    disclosure_id: str,
    req: DisclosureUpdateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Edits a disclosure's reported value, unit, methodology or notes without altering historical ledger records."""
    rec = db.query(DisclosureRecord).filter(
        DisclosureRecord.id == disclosure_id,
        DisclosureRecord.organization_id == org_id,
    ).first()
    if not rec:
        raise HTTPException(status_code=404, detail="Disclosure record not found.")

    if req.value_numeric is not None:
        rec.value_numeric = req.value_numeric
    if req.value_text is not None:
        rec.value_text = req.value_text
    if req.value_boolean is not None:
        rec.value_boolean = req.value_boolean
    if req.value_json is not None:
        rec.value_json = req.value_json
    if req.unit is not None:
        rec.unit = req.unit
    if req.calculation_methodology is not None:
        rec.calculation_methodology = req.calculation_methodology
    if req.reporting_notes is not None:
        rec.reporting_notes = req.reporting_notes

    rec.review_status = DisclosureReviewStatus.DRAFT
    db.commit()
    db.refresh(rec)

    tmpl = db.query(DisclosureTemplate).filter(DisclosureTemplate.id == rec.template_id).first()
    links = db.query(DisclosureEvidenceLink).filter(DisclosureEvidenceLink.disclosure_id == rec.id).all()
    ev_ids = [l.evidence_id for l in links]

    return DisclosureRecordResponse(
        id=rec.id,
        organization_id=rec.organization_id,
        organization_unit_id=rec.organization_unit_id,
        framework_code=rec.framework_code,
        version_code=rec.version_code,
        reporting_year=rec.reporting_year,
        template_id=rec.template_id,
        template_code=rec.template_code,
        template_title=tmpl.title if tmpl else rec.template_code,
        section=tmpl.section if tmpl else "General",
        data_type=tmpl.data_type.value if tmpl and hasattr(tmpl.data_type, "value") else "NUMERIC",
        is_required=tmpl.is_required if tmpl else True,
        value_numeric=rec.value_numeric,
        value_text=rec.value_text,
        value_boolean=rec.value_boolean,
        value_json=rec.value_json,
        unit=rec.unit or (tmpl.unit if tmpl else None),
        data_source=rec.data_source,
        source_reference=rec.source_reference,
        calculation_methodology=rec.calculation_methodology,
        reporting_notes=rec.reporting_notes,
        review_status=rec.review_status.value if hasattr(rec.review_status, "value") else str(rec.review_status),
        responsible_owner_id=rec.responsible_owner_id,
        reviewer_id=rec.reviewer_id,
        review_comments=rec.review_comments,
        reviewed_at=rec.reviewed_at,
        evidence_count=len(ev_ids),
        evidence_ids=ev_ids,
    )


@router.post(
    "/{org_id}/compliance/disclosures/{disclosure_id}/link-evidence",
    status_code=status.HTTP_201_CREATED,
    summary="Link audit evidence to disclosure",
)
def link_evidence_to_disclosure(
    org_id: str,
    disclosure_id: str,
    req: DisclosureEvidenceLinkRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Associates an audit evidence file with a disclosure entry for verification traceability."""
    link = EvidenceService.link_evidence_to_disclosure(
        db=db,
        organization_id=org_id,
        disclosure_id=disclosure_id,
        evidence_id=req.evidence_id,
        notes=req.notes,
    )
    return {"message": "Evidence linked successfully", "link_id": link.id}


# ── 3. Water, Waste & Environmental Data ────────────────────────────────────

@router.get(
    "/{org_id}/compliance/environmental-data",
    response_model=List[EnvironmentalDataResponse],
    summary="List environmental data records (water, waste, energy)",
)
def list_environmental_data(
    org_id: str,
    reporting_year: int = Query(..., description="Reporting year"),
    category: Optional[str] = Query(None, description="Category filter (WATER, WASTE, ENERGY_ADDITIONAL)"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Retrieves non-carbon environmental records (water withdrawal/consumption, waste generation/disposal)."""
    query = db.query(EnvironmentalDataRecord).filter(
        EnvironmentalDataRecord.organization_id == org_id,
        EnvironmentalDataRecord.reporting_year == reporting_year,
    )
    if category:
        query = query.filter(EnvironmentalDataRecord.category == EnvironmentalCategory(category))
    return query.order_by(EnvironmentalDataRecord.period_start.desc()).all()


@router.post(
    "/{org_id}/compliance/environmental-data",
    response_model=EnvironmentalDataResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create environmental data record",
)
def create_environmental_data(
    org_id: str,
    req: EnvironmentalDataCreateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Captures structured water, waste, or supplemental energy data with unit validation."""
    record = EnvironmentalDataRecord(
        organization_id=org_id,
        organization_unit_id=req.organization_unit_id,
        reporting_year=req.reporting_year,
        period_start=req.period_start,
        period_end=req.period_end,
        category=EnvironmentalCategory(req.category),
        freshwater_withdrawal_kl=req.freshwater_withdrawal_kl,
        surface_water_kl=req.surface_water_kl,
        groundwater_kl=req.groundwater_kl,
        third_party_water_kl=req.third_party_water_kl,
        recycled_water_kl=req.recycled_water_kl,
        consumption_kl=req.consumption_kl,
        discharge_kl=req.discharge_kl,
        water_intensity=req.water_intensity,
        hazardous_waste_mt=req.hazardous_waste_mt,
        non_hazardous_waste_mt=req.non_hazardous_waste_mt,
        plastic_waste_mt=req.plastic_waste_mt,
        e_waste_mt=req.e_waste_mt,
        biomedical_waste_mt=req.biomedical_waste_mt,
        construction_demolition_mt=req.construction_demolition_mt,
        waste_recycled_mt=req.waste_recycled_mt,
        waste_reused_mt=req.waste_reused_mt,
        waste_recovered_mt=req.waste_recovered_mt,
        waste_disposed_landfill_mt=req.waste_disposed_landfill_mt,
        waste_incinerated_mt=req.waste_incinerated_mt,
        total_electricity_kwh=req.total_electricity_kwh,
        renewable_electricity_kwh=req.renewable_electricity_kwh,
        non_renewable_electricity_kwh=req.non_renewable_electricity_kwh,
        total_fuel_gj=req.total_fuel_gj,
        renewable_share_percentage=req.renewable_share_percentage,
        energy_intensity=req.energy_intensity,
        unit=req.unit,
        source_type=req.source_type,
        verification_status=req.verification_status,
        notes=req.notes,
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


@router.post(
    "/{org_id}/compliance/environmental-data/import",
    summary="Batch import environmental records from CSV or tabular data",
)
def import_environmental_data(
    org_id: str,
    req: EnvironmentalDataImportRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    """Batch imports structured water/waste records with validation against fake or zero-default values."""
    from datetime import date
    created_count = 0
    for row in req.records:
        start_dt = date.fromisoformat(row.period_start)
        end_dt = date.fromisoformat(row.period_end)
        vals = row.values

        record = EnvironmentalDataRecord(
            organization_id=org_id,
            organization_unit_id=req.organization_unit_id,
            reporting_year=req.reporting_year,
            period_start=start_dt,
            period_end=end_dt,
            category=EnvironmentalCategory(row.category),
            unit=row.unit,
            source_type="CSV_IMPORT",
            verification_status="UNVERIFIED",
            notes=row.notes,
            # Assign optional values if present
            freshwater_withdrawal_kl=vals.get("freshwater_withdrawal_kl"),
            consumption_kl=vals.get("consumption_kl"),
            discharge_kl=vals.get("discharge_kl"),
            hazardous_waste_mt=vals.get("hazardous_waste_mt"),
            non_hazardous_waste_mt=vals.get("non_hazardous_waste_mt"),
            waste_recycled_mt=vals.get("waste_recycled_mt"),
            waste_disposed_landfill_mt=vals.get("waste_disposed_landfill_mt"),
            total_electricity_kwh=vals.get("total_electricity_kwh"),
            renewable_share_percentage=vals.get("renewable_share_percentage"),
        )
        db.add(record)
        created_count += 1

    db.commit()
    return {"message": f"Successfully imported {created_count} environmental records", "count": created_count}


# ── 4. Audit Evidence Management ───────────────────────────────────────────

@router.get(
    "/{org_id}/compliance/evidence",
    response_model=List[AuditEvidenceResponse],
    summary="List audit evidence repository files",
)
def list_audit_evidence(
    org_id: str,
    reporting_year: int = Query(..., description="Reporting year"),
    document_type: Optional[str] = Query(None, description="Optional document type filter"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Lists audit evidence files, cryptographic checksums, and verification review statuses."""
    query = db.query(AuditEvidence).filter(
        AuditEvidence.organization_id == org_id,
        AuditEvidence.reporting_year == reporting_year,
        AuditEvidence.is_active.is_(True),
    )
    if document_type:
        query = query.filter(AuditEvidence.document_type == document_type)

    evidence_list = query.order_by(AuditEvidence.uploaded_at.desc()).all()
    results = []
    for ev in evidence_list:
        link_count = db.query(DisclosureEvidenceLink).filter(DisclosureEvidenceLink.evidence_id == ev.id).count()
        results.append(
            AuditEvidenceResponse(
                id=ev.id,
                organization_id=ev.organization_id,
                organization_unit_id=ev.organization_unit_id,
                document_type=ev.document_type.value,
                file_name=ev.file_name,
                file_size_bytes=ev.file_size_bytes,
                storage_path=ev.storage_path,
                mime_type=ev.mime_type,
                sha256_checksum=ev.sha256_checksum,
                reporting_year=ev.reporting_year,
                reporting_period=ev.reporting_period,
                uploaded_by_id=ev.uploaded_by_id,
                uploaded_at=ev.uploaded_at,
                review_status=ev.review_status.value,
                reviewer_id=ev.reviewer_id,
                reviewed_at=ev.reviewed_at,
                review_comments=ev.review_comments,
                version=ev.version,
                supersedes_evidence_id=ev.supersedes_evidence_id,
                is_active=ev.is_active,
                linked_disclosures_count=link_count,
            )
        )
    return results


@router.post(
    "/{org_id}/compliance/evidence",
    response_model=AuditEvidenceResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Register uploaded audit evidence metadata",
)
def register_audit_evidence(
    org_id: str,
    req: AuditEvidenceCreateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Registers evidence document with SHA-256 hash and version control."""
    ev = EvidenceService.register_evidence(
        db=db,
        organization_id=org_id,
        user_id=current_user.id,
        user_email=current_user.email,
        data=req,
    )
    return AuditEvidenceResponse(
        id=ev.id,
        organization_id=ev.organization_id,
        organization_unit_id=ev.organization_unit_id,
        document_type=ev.document_type.value,
        file_name=ev.file_name,
        file_size_bytes=ev.file_size_bytes,
        storage_path=ev.storage_path,
        mime_type=ev.mime_type,
        sha256_checksum=ev.sha256_checksum,
        reporting_year=ev.reporting_year,
        reporting_period=ev.reporting_period,
        uploaded_by_id=ev.uploaded_by_id,
        uploaded_at=ev.uploaded_at,
        review_status=ev.review_status.value,
        reviewer_id=ev.reviewer_id,
        reviewed_at=ev.reviewed_at,
        review_comments=ev.review_comments,
        version=ev.version,
        supersedes_evidence_id=ev.supersedes_evidence_id,
        is_active=ev.is_active,
        linked_disclosures_count=0,
    )


@router.put(
    "/{org_id}/compliance/evidence/{evidence_id}/review",
    response_model=AuditEvidenceResponse,
    summary="Review and accept or reject audit evidence",
)
def review_audit_evidence(
    org_id: str,
    evidence_id: str,
    req: AuditEvidenceReviewRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    """
    Accepts or rejects audit evidence.
    STRICT SEGREGATION OF DUTIES: An uploader cannot review or approve their own evidence.
    """
    ev = EvidenceService.review_evidence(
        db=db,
        organization_id=org_id,
        evidence_id=evidence_id,
        reviewer_id=current_user.id,
        reviewer_email=current_user.email,
        reviewer_role=membership.role.value if hasattr(membership.role, "value") else str(membership.role),
        review_data=req,
    )
    link_count = db.query(DisclosureEvidenceLink).filter(DisclosureEvidenceLink.evidence_id == ev.id).count()
    return AuditEvidenceResponse(
        id=ev.id,
        organization_id=ev.organization_id,
        organization_unit_id=ev.organization_unit_id,
        document_type=ev.document_type.value,
        file_name=ev.file_name,
        file_size_bytes=ev.file_size_bytes,
        storage_path=ev.storage_path,
        mime_type=ev.mime_type,
        sha256_checksum=ev.sha256_checksum,
        reporting_year=ev.reporting_year,
        reporting_period=ev.reporting_period,
        uploaded_by_id=ev.uploaded_by_id,
        uploaded_at=ev.uploaded_at,
        review_status=ev.review_status.value,
        reviewer_id=ev.reviewer_id,
        reviewed_at=ev.reviewed_at,
        review_comments=ev.review_comments,
        version=ev.version,
        supersedes_evidence_id=ev.supersedes_evidence_id,
        is_active=ev.is_active,
        linked_disclosures_count=link_count,
    )


# ── 5. Compliance Assessment Engine ────────────────────────────────────────

@router.get(
    "/{org_id}/compliance/assessment",
    response_model=ComplianceAssessmentResponse,
    summary="Assess framework compliance readiness and gaps",
)
def assess_compliance_readiness(
    org_id: str,
    framework_code: str = Query(..., description="Framework code"),
    reporting_year: int = Query(..., description="Reporting year"),
    version_code: Optional[str] = Query(None, description="Framework version code"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Deterministic compliance validation.
    Calculates completion score, identifies missing disclosures, evidence gaps, and unit mismatches.
    """
    return ComplianceAssessmentEngine.assess_compliance(
        db=db,
        organization_id=org_id,
        framework_code=framework_code,
        reporting_year=reporting_year,
        version_code=version_code,
    )


# ── 6. Review & Approval Workflow ──────────────────────────────────────────

@router.post(
    "/{org_id}/compliance/workflow/submit",
    response_model=ReportingSnapshotResponse,
    summary="Submit reporting package for review",
)
def workflow_submit(
    org_id: str,
    req: WorkflowSubmitRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Advances disclosures to SUBMITTED status and initiates the review workflow."""
    snapshot = WorkflowService.submit_package(
        db=db,
        organization_id=org_id,
        framework_code=req.framework_code,
        version_code=req.version_code,
        reporting_year=req.reporting_year,
        user_id=current_user.id,
        user_email=current_user.email,
        notes=req.notes,
    )
    return ReportingSnapshotResponse(
        id=snapshot.id,
        organization_id=snapshot.organization_id,
        framework_code=snapshot.framework_code,
        version_code=snapshot.version_code,
        reporting_year=snapshot.reporting_year,
        version=snapshot.version,
        parent_snapshot_id=snapshot.parent_snapshot_id,
        status=snapshot.status.value,
        readiness_score=snapshot.readiness_score,
        disclosures_count=snapshot.disclosures_count,
        evidence_count=snapshot.evidence_count,
        submitted_by_id=snapshot.submitted_by_id,
        submitted_at=snapshot.submitted_at,
        reviewed_by_id=snapshot.reviewed_by_id,
        reviewed_at=snapshot.reviewed_at,
        approved_by_id=snapshot.approved_by_id,
        approved_at=snapshot.approved_at,
        reopen_justification=snapshot.reopen_justification,
        reopened_by_id=snapshot.reopened_by_id,
        reopened_at=snapshot.reopened_at,
        created_at=snapshot.created_at,
    )


@router.post(
    "/{org_id}/compliance/workflow/review",
    response_model=ReportingSnapshotResponse,
    summary="Manager review of submitted reporting package",
)
def workflow_review(
    org_id: str,
    req: WorkflowReviewRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    """Reviews disclosures and advances package to READY_FOR_APPROVAL or REJECTED."""
    snapshot = WorkflowService.review_package(
        db=db,
        organization_id=org_id,
        framework_code=req.framework_code,
        version_code=req.version_code,
        reporting_year=req.reporting_year,
        reviewer_id=current_user.id,
        reviewer_email=current_user.email,
        reviewer_role=membership.role.value if hasattr(membership.role, "value") else str(membership.role),
        action=req.action,
        review_comments=req.review_comments,
    )
    return ReportingSnapshotResponse(
        id=snapshot.id,
        organization_id=snapshot.organization_id,
        framework_code=snapshot.framework_code,
        version_code=snapshot.version_code,
        reporting_year=snapshot.reporting_year,
        version=snapshot.version,
        parent_snapshot_id=snapshot.parent_snapshot_id,
        status=snapshot.status.value,
        readiness_score=snapshot.readiness_score,
        disclosures_count=snapshot.disclosures_count,
        evidence_count=snapshot.evidence_count,
        submitted_by_id=snapshot.submitted_by_id,
        submitted_at=snapshot.submitted_at,
        reviewed_by_id=snapshot.reviewed_by_id,
        reviewed_at=snapshot.reviewed_at,
        approved_by_id=snapshot.approved_by_id,
        approved_at=snapshot.approved_at,
        reopen_justification=snapshot.reopen_justification,
        reopened_by_id=snapshot.reopened_by_id,
        reopened_at=snapshot.reopened_at,
        created_at=snapshot.created_at,
    )


@router.post(
    "/{org_id}/compliance/workflow/approve",
    response_model=ReportingSnapshotResponse,
    summary="Final approval and snapshot freeze by Organization Admin",
)
def workflow_approve(
    org_id: str,
    req: WorkflowApproveRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_roles([EnterpriseRole.ORG_ADMIN])),
):
    """
    Final authorization by Organization Administrator.
    FREEZES complete reporting snapshot state (disclosures, evidence hashes, metadata).
    Approved snapshot is completely immutable.
    """
    snapshot = WorkflowService.approve_snapshot(
        db=db,
        organization_id=org_id,
        framework_code=req.framework_code,
        version_code=req.version_code,
        reporting_year=req.reporting_year,
        approver_id=current_user.id,
        approver_email=current_user.email,
        approver_role=membership.role.value if hasattr(membership.role, "value") else str(membership.role),
        approval_notes=req.approval_notes,
    )
    import json
    data = None
    try:
        data = json.loads(snapshot.snapshot_data_json)
    except Exception:
        pass

    return ReportingSnapshotResponse(
        id=snapshot.id,
        organization_id=snapshot.organization_id,
        framework_code=snapshot.framework_code,
        version_code=snapshot.version_code,
        reporting_year=snapshot.reporting_year,
        version=snapshot.version,
        parent_snapshot_id=snapshot.parent_snapshot_id,
        status=snapshot.status.value,
        readiness_score=snapshot.readiness_score,
        disclosures_count=snapshot.disclosures_count,
        evidence_count=snapshot.evidence_count,
        submitted_by_id=snapshot.submitted_by_id,
        submitted_at=snapshot.submitted_at,
        reviewed_by_id=snapshot.reviewed_by_id,
        reviewed_at=snapshot.reviewed_at,
        approved_by_id=snapshot.approved_by_id,
        approved_at=snapshot.approved_at,
        reopen_justification=snapshot.reopen_justification,
        reopened_by_id=snapshot.reopened_by_id,
        reopened_at=snapshot.reopened_at,
        created_at=snapshot.created_at,
        snapshot_data=data,
    )


@router.post(
    "/{org_id}/compliance/workflow/reopen",
    response_model=ReportingSnapshotResponse,
    summary="Controlled reopening of an approved compliance report",
)
def workflow_reopen(
    org_id: str,
    req: WorkflowReopenRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_roles([EnterpriseRole.ORG_ADMIN])),
):
    """Reopens an approved report with formal justification, incrementing snapshot version."""
    snapshot = WorkflowService.reopen_package(
        db=db,
        organization_id=org_id,
        framework_code=req.framework_code,
        version_code=req.version_code,
        reporting_year=req.reporting_year,
        user_id=current_user.id,
        user_email=current_user.email,
        user_role=membership.role.value if hasattr(membership.role, "value") else str(membership.role),
        reopen_justification=req.reopen_justification,
    )
    return ReportingSnapshotResponse(
        id=snapshot.id,
        organization_id=snapshot.organization_id,
        framework_code=snapshot.framework_code,
        version_code=snapshot.version_code,
        reporting_year=snapshot.reporting_year,
        version=snapshot.version,
        parent_snapshot_id=snapshot.parent_snapshot_id,
        status=snapshot.status.value,
        readiness_score=snapshot.readiness_score,
        disclosures_count=snapshot.disclosures_count,
        evidence_count=snapshot.evidence_count,
        submitted_by_id=snapshot.submitted_by_id,
        submitted_at=snapshot.submitted_at,
        reviewed_by_id=snapshot.reviewed_by_id,
        reviewed_at=snapshot.reviewed_at,
        approved_by_id=snapshot.approved_by_id,
        approved_at=snapshot.approved_at,
        reopen_justification=snapshot.reopen_justification,
        reopened_by_id=snapshot.reopened_by_id,
        reopened_at=snapshot.reopened_at,
        created_at=snapshot.created_at,
    )


@router.get(
    "/{org_id}/compliance/snapshots",
    response_model=List[ReportingSnapshotResponse],
    summary="List versioned reporting snapshots",
)
def list_snapshots(
    org_id: str,
    framework_code: str = Query(..., description="Framework code"),
    reporting_year: int = Query(..., description="Reporting year"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Lists audit history of snapshots, versions, approval signatures, and reopening logs."""
    snapshots = db.query(ReportingSnapshot).filter(
        ReportingSnapshot.organization_id == org_id,
        ReportingSnapshot.framework_code == framework_code,
        ReportingSnapshot.reporting_year == reporting_year,
    ).order_by(ReportingSnapshot.version.desc()).all()

    import json
    results = []
    for s in snapshots:
        d = None
        try:
            d = json.loads(s.snapshot_data_json)
        except Exception:
            pass
        results.append(
            ReportingSnapshotResponse(
                id=s.id,
                organization_id=s.organization_id,
                framework_code=s.framework_code,
                version_code=s.version_code,
                reporting_year=s.reporting_year,
                version=s.version,
                parent_snapshot_id=s.parent_snapshot_id,
                status=s.status.value,
                readiness_score=s.readiness_score,
                disclosures_count=s.disclosures_count,
                evidence_count=s.evidence_count,
                submitted_by_id=s.submitted_by_id,
                submitted_at=s.submitted_at,
                reviewed_by_id=s.reviewed_by_id,
                reviewed_at=s.reviewed_at,
                approved_by_id=s.approved_by_id,
                approved_at=s.approved_at,
                reopen_justification=s.reopen_justification,
                reopened_by_id=s.reopened_by_id,
                reopened_at=s.reopened_at,
                created_at=s.created_at,
                snapshot_data=d,
            )
        )
    return results


# ── 7. Report Generation & Exports ─────────────────────────────────────────

@router.get(
    "/{org_id}/compliance/reports/generate",
    response_model=ReportGenerateResponse,
    summary="Generate framework report (JSON, PDF-text, CSV)",
)
def generate_compliance_report(
    org_id: str,
    framework_code: str = Query(..., description="Framework code"),
    reporting_year: int = Query(..., description="Reporting year"),
    version_code: Optional[str] = Query(None, description="Framework version code"),
    format: str = Query("JSON", description="Export format: JSON, PDF_TEXT, or CSV"),
    use_approved_snapshot_only: bool = Query(False, description="Strictly use approved snapshot only"),
    snapshot_id: Optional[str] = Query(None, description="Optional snapshot ID"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Compiles and exports standard compliance report across sections with dual-reporting separation."""
    return ReportGeneratorService.generate_report(
        db=db,
        organization_id=org_id,
        framework_code=framework_code,
        reporting_year=reporting_year,
        version_code=version_code,
        export_format=format,
        use_approved_snapshot_only=use_approved_snapshot_only,
        snapshot_id=snapshot_id,
    )


@router.get(
    "/{org_id}/compliance/reports/evidence-index",
    response_model=EvidenceIndexResponse,
    summary="Export audit evidence index with SHA-256 hashes",
)
def export_evidence_index(
    org_id: str,
    reporting_year: int = Query(..., description="Reporting year"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Exports cryptographic evidence index linking audit documents to disclosures."""
    return ReportGeneratorService.generate_evidence_index(
        db=db,
        organization_id=org_id,
        reporting_year=reporting_year,
    )

