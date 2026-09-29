from datetime import date, datetime, timedelta, timezone
from typing import List, Tuple, Optional, Dict
from sqlalchemy.orm import Session
from sqlalchemy import func
from fastapi import HTTPException, status

from app.models.emission_factor import EmissionFactor
from app.models.personal_activity import PersonalActivity
from app.schemas.personal import (
    PersonalActivityCreate,
    PersonalActivityUpdate,
    TodayCarbonResponse,
    HistoryCarbonResponse,
    HistoryDataPoint,
    BreakdownCarbonResponse,
)

DEFAULT_EMISSION_FACTORS = [
    {
        "category": "transportation",
        "activity_type": "car",
        "unit": "km",
        "factor": 0.170,
        "factor_unit": "kg_co2e_per_km",
        "source": "DEFRA 2024 / GHG Protocol",
        "region": "GLOBAL",
    },
    {
        "category": "transportation",
        "activity_type": "motorcycle",
        "unit": "km",
        "factor": 0.113,
        "factor_unit": "kg_co2e_per_km",
        "source": "DEFRA 2024",
        "region": "GLOBAL",
    },
    {
        "category": "transportation",
        "activity_type": "bus",
        "unit": "km",
        "factor": 0.089,
        "factor_unit": "kg_co2e_per_km",
        "source": "DEFRA 2024 / UK Gov GHG",
        "region": "GLOBAL",
    },
    {
        "category": "transportation",
        "activity_type": "train",
        "unit": "km",
        "factor": 0.035,
        "factor_unit": "kg_co2e_per_km",
        "source": "DEFRA 2024 / National Rail",
        "region": "GLOBAL",
    },
    {
        "category": "transportation",
        "activity_type": "metro",
        "unit": "km",
        "factor": 0.028,
        "factor_unit": "kg_co2e_per_km",
        "source": "DEFRA 2024 / Transit Standards",
        "region": "GLOBAL",
    },
    {
        "category": "transportation",
        "activity_type": "bicycle",
        "unit": "km",
        "factor": 0.000,
        "factor_unit": "kg_co2e_per_km",
        "source": "IPCC Zero Emission Active Transit",
        "region": "GLOBAL",
    },
    {
        "category": "transportation",
        "activity_type": "walking",
        "unit": "km",
        "factor": 0.000,
        "factor_unit": "kg_co2e_per_km",
        "source": "IPCC Zero Emission Active Transit",
        "region": "GLOBAL",
    },
    {
        "category": "electricity",
        "activity_type": "grid_electricity",
        "unit": "kWh",
        "factor": 0.385,
        "factor_unit": "kg_co2e_per_kwh",
        "source": "IEA / US EPA eGRID 2024",
        "region": "GLOBAL",
    },
]


def seed_emission_factors_if_needed(db: Session) -> None:
    count = db.query(EmissionFactor).count()
    if count == 0:
        for item in DEFAULT_EMISSION_FACTORS:
            ef = EmissionFactor(**item)
            db.add(ef)
        db.commit()


def get_all_emission_factors(db: Session) -> List[EmissionFactor]:
    seed_emission_factors_if_needed(db)
    return db.query(EmissionFactor).all()


def find_emission_factor(db: Session, category: str, activity_type: str) -> EmissionFactor:
    seed_emission_factors_if_needed(db)
    clean_cat = category.strip().lower()
    clean_act = activity_type.strip().lower()

    # Normalize electricity activity types (e.g., "household", "electricity", "grid_electricity")
    if clean_cat == "electricity":
        clean_act = "grid_electricity"

    ef = (
        db.query(EmissionFactor)
        .filter(
            func.lower(EmissionFactor.category) == clean_cat,
            func.lower(EmissionFactor.activity_type) == clean_act,
        )
        .first()
    )

    if not ef:
        # Fallback search by category if exact activity type not found
        ef = (
            db.query(EmissionFactor)
            .filter(func.lower(EmissionFactor.category) == clean_cat)
            .first()
        )

    if not ef:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"No emission factor found for category '{category}' and type '{activity_type}'",
        )
    return ef


def calculate_emissions(db: Session, category: str, activity_type: str, amount: float) -> Tuple[float, str]:
    """Calculate kg CO2e = amount * factor and return (calculated_emissions, factor_id)."""
    ef = find_emission_factor(db, category, activity_type)
    calculated = round(amount * ef.factor, 4)
    return calculated, ef.id


def create_activity(db: Session, user_id: str, req: PersonalActivityCreate) -> PersonalActivity:
    calculated_kg, factor_id = calculate_emissions(
        db, req.category, req.activity_type, req.amount
    )

    activity = PersonalActivity(
        user_id=user_id,
        activity_date=req.activity_date,
        category=req.category.strip().lower(),
        activity_type=req.activity_type.strip().lower(),
        amount=req.amount,
        unit=req.unit.strip(),
        emission_factor_id=factor_id,
        calculated_emissions_kg=calculated_kg,
        activity_metadata=req.activity_metadata or {},
    )
    db.add(activity)
    db.commit()
    db.refresh(activity)
    return activity


def list_activities(
    db: Session,
    user_id: str,
    limit: int = 50,
    offset: int = 0
) -> List[PersonalActivity]:
    return (
        db.query(PersonalActivity)
        .filter(PersonalActivity.user_id == user_id)
        .order_by(PersonalActivity.activity_date.desc(), PersonalActivity.created_at.desc())
        .offset(offset)
        .limit(limit)
        .all()
    )


def get_activity_by_id(db: Session, user_id: str, activity_id: str) -> PersonalActivity:
    activity = (
        db.query(PersonalActivity)
        .filter(
            PersonalActivity.id == activity_id,
            PersonalActivity.user_id == user_id
        )
        .first()
    )
    if not activity:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activity not found or unauthorized",
        )
    return activity


def update_activity(
    db: Session,
    user_id: str,
    activity_id: str,
    req: PersonalActivityUpdate
) -> PersonalActivity:
    activity = get_activity_by_id(db, user_id, activity_id)

    recalculate = False
    new_amount = activity.amount
    new_type = activity.activity_type

    if req.activity_date is not None:
        activity.activity_date = req.activity_date

    if req.activity_type is not None:
        new_type = req.activity_type.strip().lower()
        activity.activity_type = new_type
        recalculate = True

    if req.amount is not None:
        new_amount = req.amount
        activity.amount = new_amount
        recalculate = True

    if req.unit is not None:
        activity.unit = req.unit.strip()

    if req.activity_metadata is not None:
        activity.activity_metadata = req.activity_metadata

    if recalculate:
        calculated_kg, factor_id = calculate_emissions(
            db, activity.category, new_type, new_amount
        )
        activity.calculated_emissions_kg = calculated_kg
        activity.emission_factor_id = factor_id

    db.commit()
    db.refresh(activity)
    return activity


def delete_activity(db: Session, user_id: str, activity_id: str) -> None:
    activity = get_activity_by_id(db, user_id, activity_id)
    db.delete(activity)
    db.commit()


def get_today_carbon_summary(db: Session, user_id: str) -> TodayCarbonResponse:
    today_val = date.today()
    activities = (
        db.query(PersonalActivity)
        .filter(
            PersonalActivity.user_id == user_id,
            PersonalActivity.activity_date == today_val,
        )
        .all()
    )
    total_kg = round(sum(a.calculated_emissions_kg for a in activities), 2)
    return TodayCarbonResponse(
        date=today_val,
        total_emissions_kg=total_kg,
        activity_count=len(activities),
    )


def get_carbon_history_series(db: Session, user_id: str, days: int = 7) -> HistoryCarbonResponse:
    if days not in [7, 30]:
        days = 7

    today_val = date.today()
    start_date = today_val - timedelta(days=days - 1)

    # Fetch all activities for user within date range
    activities = (
        db.query(PersonalActivity)
        .filter(
            PersonalActivity.user_id == user_id,
            PersonalActivity.activity_date >= start_date,
            PersonalActivity.activity_date <= today_val,
        )
        .all()
    )

    # Group by date
    daily_totals: Dict[str, float] = {}
    for a in activities:
        d_str = a.activity_date.isoformat()
        daily_totals[d_str] = daily_totals.get(d_str, 0.0) + a.calculated_emissions_kg

    # Build continuous day sequence
    data_points: List[HistoryDataPoint] = []
    overall_total = 0.0

    current = start_date
    while current <= today_val:
        d_str = current.isoformat()
        emissions = round(daily_totals.get(d_str, 0.0), 2)
        data_points.append(HistoryDataPoint(date=d_str, emissions_kg=emissions))
        overall_total += emissions
        current += timedelta(days=1)

    return HistoryCarbonResponse(
        data=data_points,
        total_emissions_kg=round(overall_total, 2),
        days=days,
    )


def get_carbon_category_breakdown(db: Session, user_id: str) -> BreakdownCarbonResponse:
    activities = (
        db.query(PersonalActivity)
        .filter(PersonalActivity.user_id == user_id)
        .all()
    )

    transport_total = 0.0
    electricity_total = 0.0

    for a in activities:
        cat = a.category.lower()
        if cat == "transportation":
            transport_total += a.calculated_emissions_kg
        elif cat == "electricity":
            electricity_total += a.calculated_emissions_kg
        else:
            # Fallback based on activity type
            if a.activity_type in ["car", "motorcycle", "bus", "train", "metro", "bicycle", "walking"]:
                transport_total += a.calculated_emissions_kg
            else:
                electricity_total += a.calculated_emissions_kg

    total = transport_total + electricity_total

    pct_transport = round((transport_total / total * 100), 1) if total > 0 else 0.0
    pct_electricity = round((electricity_total / total * 100), 1) if total > 0 else 0.0

    return BreakdownCarbonResponse(
        transportation=round(transport_total, 2),
        electricity=round(electricity_total, 2),
        total=round(total, 2),
        percentages={
            "transportation": pct_transport,
            "electricity": pct_electricity,
        },
    )
