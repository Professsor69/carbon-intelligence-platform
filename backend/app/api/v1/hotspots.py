from typing import Optional
from fastapi import APIRouter, Depends, UploadFile, File, Form, Body, Response, status, HTTPException
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.hotspot import HotspotAnalysisResponse, CsvUploadResponse
from app.services.hotspot_service import (
    analyze_enterprise_hotspots,
    parse_and_upload_csv,
    seed_sample_enterprise_hotspots,
    get_csv_template,
)

router = APIRouter()


@router.get("/analysis", response_model=HotspotAnalysisResponse)
def get_enterprise_hotspots_analysis(
    period: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """
    US-03 Hotspot Analysis Tool:
    - Ranks all departments by emission volume
    - Highlights Top 3 emission hotspots (AC-01)
    - Returns drill-down contributing activities for each department (AC-02)
    - Measures execution time (< 5 seconds performance requirement)
    """
    org_id = None
    if current_user.organization_memberships:
        org_id = current_user.organization_memberships[0].organization_id

    return analyze_enterprise_hotspots(db, organization_id=org_id, period=period)


@router.post("/upload-csv", response_model=CsvUploadResponse)
async def upload_department_operational_csv(
    file: Optional[UploadFile] = File(None),
    raw_csv: Optional[str] = Form(None),
    period: str = Form("2026"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """
    US-03 CSV Upload Endpoint:
    Allows sustainability officers to upload operational CSV data across up to 50+ departments.
    Supports either multipart file upload or raw CSV text.
    """
    csv_text = ""
    if file:
        content = await file.read()
        csv_text = content.decode("utf-8-sig", errors="ignore")
    elif raw_csv:
        csv_text = raw_csv
    else:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Please provide a CSV file or raw_csv string."
        )

    org_id = None
    if current_user.organization_memberships:
        org_id = current_user.organization_memberships[0].organization_id

    try:
        return parse_and_upload_csv(db, organization_id=org_id, csv_content=csv_text, period=period)
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=f"Error processing CSV: {str(e)}")


@router.get("/template", response_class=Response)
def download_csv_template():
    """Download standard CSV template for sustainability officers."""
    template_content = get_csv_template()
    return Response(
        content=template_content,
        media_type="text/csv",
        headers={"Content-Disposition": 'attachment; filename="department_operational_template.csv"'}
    )


@router.post("/seed-sample", response_model=CsvUploadResponse)
def seed_sample_data(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Re-seed rich 12-department operational benchmark dataset for testing."""
    org_id = None
    if current_user.organization_memberships:
        org_id = current_user.organization_memberships[0].organization_id

    count = seed_sample_enterprise_hotspots(db, organization_id=org_id)
    return CsvUploadResponse(
        records_uploaded=count,
        departments_count=12,
        total_emissions_tco2e=13429.0,
        message=f"Seeded {count} operational records across 12 departments."
    )
