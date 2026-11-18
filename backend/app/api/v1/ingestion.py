from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, UploadFile, File, status
from sqlalchemy.orm import Session
from sqlalchemy import select, and_, desc

from app.core.database import get_db
from app.api.deps import get_current_user, require_org_member, require_roles
from app.models.user import User
from app.models.organization import OrganizationMember, EnterpriseRole
from app.models.import_batch import ImportBatch
from app.schemas.activity import (
    ImportUploadResponse,
    ColumnMappingRequest,
    ValidationReportResponse,
    CommitImportRequest,
    ImportBatchResponse,
)
from app.services.file_parser import parse_tabular_file
from app.services.ingestion_service import IngestionService

router = APIRouter()


@router.post(
    "/ingestion/upload",
    response_model=ImportUploadResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Upload CSV or XLSX activity file for ingestion"
)
@router.post(
    "/{org_id}/ingestion/upload",
    response_model=ImportUploadResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Upload CSV or XLSX activity file for ingestion"
)
async def upload_ingestion_file(
    file: UploadFile = File(...),
    org_id: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
    _: OrganizationMember = Depends(
        require_roles(
            EnterpriseRole.ORG_ADMIN,
            EnterpriseRole.SUSTAINABILITY_MANAGER,
            EnterpriseRole.FACILITY_MANAGER,
        )
    ),
):
    """Parses tabular file, detects headers, suggests column mappings, and creates an ImportBatch in PREVIEW status."""
    target_org = membership.organization_id
    content_bytes = await file.read()
    try:
        headers, rows, file_type = parse_tabular_file(file.filename or "upload.csv", content_bytes)
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    if not headers or not rows:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File is empty or contains no data rows."
        )

    batch = IngestionService.create_batch_from_file(
        db=db,
        organization_id=target_org,
        user_id=current_user.id,
        filename=file.filename or f"upload.{file_type.lower()}",
        file_type=file_type,
        file_size=len(content_bytes),
        headers=headers,
        raw_rows=rows,
    )

    return ImportUploadResponse(
        batch_id=batch.id,
        filename=batch.filename,
        file_type=batch.file_type,
        file_size_bytes=batch.file_size_bytes or len(content_bytes),
        total_rows=batch.total_rows,
        headers=headers,
        suggested_mapping=batch.column_mapping or {},
        preview_rows=rows[:10],
    )


@router.post(
    "/ingestion/{batch_id}/validate",
    response_model=ValidationReportResponse,
    summary="Validate column mappings and detect row errors/duplicates"
)
@router.post(
    "/{org_id}/ingestion/{batch_id}/validate",
    response_model=ValidationReportResponse,
    summary="Validate column mappings and detect row errors/duplicates"
)
def validate_ingestion_batch(
    batch_id: str,
    payload: ColumnMappingRequest,
    org_id: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
    _: OrganizationMember = Depends(
        require_roles(
            EnterpriseRole.ORG_ADMIN,
            EnterpriseRole.SUSTAINABILITY_MANAGER,
            EnterpriseRole.FACILITY_MANAGER,
        )
    ),
):
    """Executes validation rules on mapped columns and checks for duplicates."""
    target_org = membership.organization_id
    batch = db.execute(
        select(ImportBatch).where(
            and_(
                ImportBatch.id == batch_id,
                ImportBatch.organization_id == target_org
            )
        )
    ).scalars().first()

    if not batch:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Import batch not found.")

    raw_rows = IngestionService.get_cached_rows(batch_id)
    if not raw_rows and batch.preview_data:
        raw_rows = batch.preview_data.get("rows", [])

    if not raw_rows:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Batch data rows are not found in session cache. Please re-upload the file."
        )

    try:
        report = IngestionService.validate_batch(
            db=db,
            batch=batch,
            raw_rows=raw_rows,
            mapping=payload.mapping,
            selected_unit_id=payload.unit_id,
        )
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    return ValidationReportResponse(
        batch_id=batch.id,
        summary=report["summary"],
        errors=report["errors"],
        valid_preview=report["valid_preview"],
        duplicate_count=report["duplicate_count"],
    )


@router.post(
    "/ingestion/{batch_id}/commit",
    summary="Review and confirm commitment of valid activity records"
)
@router.post(
    "/{org_id}/ingestion/{batch_id}/commit",
    summary="Review and confirm commitment of valid activity records"
)
def commit_ingestion_batch(
    batch_id: str,
    org_id: Optional[str] = None,
    payload: Optional[CommitImportRequest] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
    _: OrganizationMember = Depends(
        require_roles(
            EnterpriseRole.ORG_ADMIN,
            EnterpriseRole.SUSTAINABILITY_MANAGER,
        )
    ),
):
    """Atomically commits all validated records from the batch into canonical ActivityRecord entities."""
    target_org = membership.organization_id
    batch = db.execute(
        select(ImportBatch).where(
            and_(
                ImportBatch.id == batch_id,
                ImportBatch.organization_id == target_org
            )
        )
    ).scalars().first()

    if not batch:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Import batch not found.")

    valid_rows = IngestionService.get_validated_rows(batch_id)
    if not valid_rows:
        # If cache expired, re-validate
        raw_rows = IngestionService.get_cached_rows(batch_id)
        if not raw_rows and batch.preview_data:
            raw_rows = batch.preview_data.get("rows", [])
        if raw_rows and batch.column_mapping:
            IngestionService.validate_batch(db, batch, raw_rows, batch.column_mapping)
            valid_rows = IngestionService.get_validated_rows(batch_id)

    if not valid_rows:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No valid activity rows to commit. Please validate column mappings first."
        )

    unit_id = payload.unit_id if payload else None
    auto_verify = payload.auto_verify if payload and payload.auto_verify is not None else True
    try:
        created = IngestionService.commit_batch(
            db=db,
            batch=batch,
            valid_rows=valid_rows,
            unit_id=unit_id,
            user_id=current_user.id,
            auto_verify=auto_verify,
        )

        if auto_verify and created:
            try:
                from app.services.accounting_engine import CarbonAccountingEngine
                CarbonAccountingEngine.process_organization_activities(
                    db=db,
                    organization_id=target_org,
                    reporting_period="ALL",
                    include_unverified=False,
                    user_id=current_user.id,
                    execution_notes=f"Auto-calculated upon commit of batch {batch.id}",
                )
            except Exception:
                pass
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    return {
        "batch_id": batch.id,
        "status": batch.status,
        "committed_records_count": len(created),
        "committed_at": batch.committed_at,
        "message": f"Successfully ingested {len(created)} canonical activity records.",
    }


@router.post(
    "/ingestion/{batch_id}/cancel",
    summary="Cancel or reject uncommitted import batch"
)
@router.post(
    "/{org_id}/ingestion/{batch_id}/cancel",
    summary="Cancel or reject uncommitted import batch"
)
def cancel_ingestion_batch(
    batch_id: str,
    org_id: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
    _: OrganizationMember = Depends(
        require_roles(
            EnterpriseRole.ORG_ADMIN,
            EnterpriseRole.SUSTAINABILITY_MANAGER,
        )
    ),
):
    target_org = membership.organization_id
    batch = db.execute(
        select(ImportBatch).where(
            and_(
                ImportBatch.id == batch_id,
                ImportBatch.organization_id == target_org
            )
        )
    ).scalars().first()

    if not batch:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Import batch not found.")

    try:
        IngestionService.cancel_batch(db, batch)
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    return {"batch_id": batch.id, "status": batch.status, "message": "Import batch cancelled."}


@router.get(
    "/ingestion/history",
    response_model=List[ImportBatchResponse],
    summary="List data ingestion import history"
)
@router.get(
    "/{org_id}/ingestion/history",
    response_model=List[ImportBatchResponse],
    summary="List data ingestion import history"
)
def list_ingestion_history(
    org_id: Optional[str] = None,
    status_filter: Optional[str] = Query(None, alias="status"),
    limit: int = Query(50, ge=1, le=200),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    target_org = membership.organization_id
    query = select(ImportBatch).where(ImportBatch.organization_id == target_org)
    if status_filter:
        query = query.where(ImportBatch.status == status_filter.upper())
    query = query.order_by(desc(ImportBatch.created_at)).offset(offset).limit(limit)
    return list(db.execute(query).scalars().all())


@router.get(
    "/ingestion/{batch_id}",
    summary="Get import batch details, errors, and mappings"
)
@router.get(
    "/{org_id}/ingestion/{batch_id}",
    summary="Get import batch details, errors, and mappings"
)
def get_ingestion_batch_detail(
    batch_id: str,
    org_id: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    target_org = membership.organization_id
    batch = db.execute(
        select(ImportBatch).where(
            and_(
                ImportBatch.id == batch_id,
                ImportBatch.organization_id == target_org
            )
        )
    ).scalars().first()

    if not batch:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Import batch not found.")

    return {
        "id": batch.id,
        "organization_id": batch.organization_id,
        "filename": batch.filename,
        "file_type": batch.file_type,
        "file_size_bytes": batch.file_size_bytes,
        "status": batch.status,
        "total_rows": batch.total_rows,
        "valid_rows": batch.valid_rows,
        "error_rows": batch.error_rows,
        "duplicate_rows": batch.duplicate_rows,
        "column_mapping": batch.column_mapping,
        "validation_errors": batch.validation_errors,
        "summary": batch.summary,
        "preview_data": batch.preview_data,
        "committed_at": batch.committed_at,
        "created_at": batch.created_at,
    }
