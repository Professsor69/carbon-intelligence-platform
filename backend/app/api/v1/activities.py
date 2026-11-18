from datetime import date
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from sqlalchemy import select, and_, desc

from app.core.database import get_db
from app.api.deps import get_current_user, require_org_member, require_roles
from app.models.user import User
from app.models.organization import OrganizationMember, EnterpriseRole
from app.models.activity_record import ActivityRecord, ActivityReviewStatus
from app.schemas.activity import ActivityCreate, ActivityUpdate, ActivityResponse
from app.services.unit_converter import normalize_activity_quantity

router = APIRouter()


@router.post(
    "/activities",
    response_model=ActivityResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Record manual operational activity entry"
)
@router.post(
    "/{org_id}/activities",
    response_model=ActivityResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Record manual operational activity entry"
)
def create_manual_activity(
    payload: ActivityCreate,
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
    """Creates a normalized manual activity record with organization-level authorization."""
    target_org = membership.organization_id
    norm_qty, norm_unit = normalize_activity_quantity(payload.quantity, payload.unit)

    rec = ActivityRecord(
        organization_id=target_org,
        unit_id=payload.unit_id,
        category=payload.category.upper(),
        activity_type=payload.activity_type,
        activity_date=payload.activity_date,
        reporting_period=payload.reporting_period or f"{payload.activity_date.year}-{payload.activity_date.month:02d}",
        quantity=payload.quantity,
        unit=payload.unit,
        normalized_quantity=norm_qty,
        normalized_unit=norm_unit,
        source_supplier=payload.source_supplier,
        data_source="MANUAL",
        supporting_evidence_url=payload.supporting_evidence_url,
        supporting_evidence_filename=payload.supporting_evidence_filename,
        review_status=payload.review_status or ActivityReviewStatus.PENDING_REVIEW,
        notes=payload.notes,
        created_by=current_user.id,
    )
    db.add(rec)
    db.commit()
    db.refresh(rec)

    if rec.review_status == ActivityReviewStatus.VERIFIED:
        try:
            from app.services.accounting_engine import CarbonAccountingEngine
            CarbonAccountingEngine.process_organization_activities(
                db=db,
                organization_id=target_org,
                reporting_period="ALL",
                include_unverified=False,
                user_id=current_user.id,
                execution_notes="Auto-calculated upon verified manual activity creation",
            )
        except Exception:
            pass

    return rec


@router.get(
    "/activities",
    response_model=List[ActivityResponse],
    summary="List organization activity records"
)
@router.get(
    "/{org_id}/activities",
    response_model=List[ActivityResponse],
    summary="List organization activity records"
)
def list_activities(
    org_id: Optional[str] = None,
    category: Optional[str] = Query(None),
    status_filter: Optional[str] = Query(None, alias="status"),
    unit_id: Optional[str] = Query(None),
    start_date: Optional[date] = Query(None),
    end_date: Optional[date] = Query(None),
    limit: int = Query(100, ge=1, le=500),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Retrieves paginated normalized activity records strictly scoped to tenant."""
    target_org = membership.organization_id
    query = select(ActivityRecord).where(ActivityRecord.organization_id == target_org)

    if category:
        query = query.where(ActivityRecord.category == category.upper())
    if status_filter:
        query = query.where(ActivityRecord.review_status == status_filter.upper())
    if unit_id:
        query = query.where(ActivityRecord.unit_id == unit_id)
    if start_date:
        query = query.where(ActivityRecord.activity_date >= start_date)
    if end_date:
        query = query.where(ActivityRecord.activity_date <= end_date)

    query = query.order_by(desc(ActivityRecord.activity_date), desc(ActivityRecord.created_at))
    query = query.offset(offset).limit(limit)
    return list(db.execute(query).scalars().all())


@router.get(
    "/activities/{activity_id}",
    response_model=ActivityResponse,
    summary="Get activity record details"
)
@router.get(
    "/{org_id}/activities/{activity_id}",
    response_model=ActivityResponse,
    summary="Get activity record details"
)
def get_activity_detail(
    activity_id: str,
    org_id: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    target_org = membership.organization_id
    rec = db.execute(
        select(ActivityRecord).where(
            and_(
                ActivityRecord.id == activity_id,
                ActivityRecord.organization_id == target_org
            )
        )
    ).scalars().first()

    if not rec:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Activity record not found.")
    return rec


@router.patch(
    "/activities/{activity_id}",
    response_model=ActivityResponse,
    summary="Update activity record"
)
@router.patch(
    "/{org_id}/activities/{activity_id}",
    response_model=ActivityResponse,
    summary="Update activity record"
)
@router.put(
    "/activities/{activity_id}",
    response_model=ActivityResponse,
    summary="Update activity record"
)
@router.put(
    "/{org_id}/activities/{activity_id}",
    response_model=ActivityResponse,
    summary="Update activity record"
)
def update_activity(
    activity_id: str,
    payload: ActivityUpdate,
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
    target_org = membership.organization_id
    rec = db.execute(
        select(ActivityRecord).where(
            and_(
                ActivityRecord.id == activity_id,
                ActivityRecord.organization_id == target_org
            )
        )
    ).scalars().first()

    if not rec:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Activity record not found.")

    update_data = payload.model_dump(exclude_unset=True)
    if "quantity" in update_data or "unit" in update_data:
        new_qty = update_data.get("quantity", rec.quantity)
        new_unit = update_data.get("unit", rec.unit)
        norm_qty, norm_unit = normalize_activity_quantity(new_qty, new_unit)
        rec.normalized_quantity = norm_qty
        rec.normalized_unit = norm_unit

    for field, val in update_data.items():
        if field == "category" and val:
            setattr(rec, field, val.upper())
        elif field == "review_status" and val:
            setattr(rec, field, val.upper())
        else:
            setattr(rec, field, val)

    db.commit()
    db.refresh(rec)
    return rec


@router.delete(
    "/activities/{activity_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Delete activity record"
)
@router.delete(
    "/{org_id}/activities/{activity_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Delete activity record"
)
def delete_activity(
    activity_id: str,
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
    rec = db.execute(
        select(ActivityRecord).where(
            and_(
                ActivityRecord.id == activity_id,
                ActivityRecord.organization_id == target_org
            )
        )
    ).scalars().first()

    if not rec:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Activity record not found.")

    db.delete(rec)
    db.commit()
    return None


@router.post(
    "/activities/{activity_id}/verify",
    response_model=ActivityResponse,
    summary="Approve and verify individual activity record"
)
@router.post(
    "/{org_id}/activities/{activity_id}/verify",
    response_model=ActivityResponse,
    summary="Approve and verify individual activity record"
)
@router.post(
    "/activities/{activity_id}/approve",
    response_model=ActivityResponse,
    summary="Approve and verify individual activity record"
)
@router.post(
    "/{org_id}/activities/{activity_id}/approve",
    response_model=ActivityResponse,
    summary="Approve and verify individual activity record"
)
def verify_activity(
    activity_id: str,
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
    target_org = membership.organization_id
    rec = db.execute(
        select(ActivityRecord).where(
            and_(
                ActivityRecord.id == activity_id,
                ActivityRecord.organization_id == target_org,
            )
        )
    ).scalars().first()

    if not rec:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Activity record not found.")

    rec.review_status = ActivityReviewStatus.VERIFIED
    db.commit()
    db.refresh(rec)

    try:
        from app.services.accounting_engine import CarbonAccountingEngine
        CarbonAccountingEngine.process_organization_activities(
            db=db,
            organization_id=target_org,
            reporting_period="ALL",
            include_unverified=False,
            user_id=current_user.id,
            execution_notes=f"Auto-calculated upon verification of activity {activity_id}",
        )
    except Exception:
        pass

    return rec


@router.post(
    "/activities/{activity_id}/reject",
    response_model=ActivityResponse,
    summary="Reject individual activity record"
)
@router.post(
    "/{org_id}/activities/{activity_id}/reject",
    response_model=ActivityResponse,
    summary="Reject individual activity record"
)
def reject_activity(
    activity_id: str,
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
    target_org = membership.organization_id
    rec = db.execute(
        select(ActivityRecord).where(
            and_(
                ActivityRecord.id == activity_id,
                ActivityRecord.organization_id == target_org,
            )
        )
    ).scalars().first()

    if not rec:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Activity record not found.")

    rec.review_status = ActivityReviewStatus.REJECTED
    db.commit()
    db.refresh(rec)
    return rec


@router.post(
    "/activities/verify-all",
    summary="Approve and verify all pending activity records for organization"
)
@router.post(
    "/{org_id}/activities/verify-all",
    summary="Approve and verify all pending activity records for organization"
)
@router.post(
    "/activities/approve-all",
    summary="Approve and verify all pending activity records for organization"
)
@router.post(
    "/{org_id}/activities/approve-all",
    summary="Approve and verify all pending activity records for organization"
)
def verify_all_activities(
    org_id: Optional[str] = None,
    auto_calculate: bool = Query(True, description="Automatically trigger GHG calculation for verified activities"),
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
    target_org = membership.organization_id
    pending_records = db.execute(
        select(ActivityRecord).where(
            and_(
                ActivityRecord.organization_id == target_org,
                ActivityRecord.review_status == ActivityReviewStatus.PENDING_REVIEW,
            )
        )
    ).scalars().all()

    count = len(pending_records)
    for rec in pending_records:
        rec.review_status = ActivityReviewStatus.VERIFIED

    db.commit()

    calc_run_id = None
    if auto_calculate and count > 0:
        try:
            from app.services.accounting_engine import CarbonAccountingEngine
            run, _ = CarbonAccountingEngine.process_organization_activities(
                db=db,
                organization_id=target_org,
                reporting_period="ALL",
                include_unverified=False,
                user_id=current_user.id,
                execution_notes="Auto-calculated upon bulk verification of activities",
            )
            calc_run_id = run.id
        except Exception as e:
            # Continue even if calculation needs manual parameters
            pass

    return {
        "verified_count": count,
        "calculation_run_id": calc_run_id,
        "message": f"Successfully approved and verified {count} activity records.",
    }

    return {
        "verified_count": count,
        "calculation_run_id": calc_run_id,
        "message": f"Successfully approved and verified {count} activity records.",
    }
