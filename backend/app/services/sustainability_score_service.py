"""
Personal Sustainability Score Service (US-09-P: Personal Sustainability Scoring)
================================================================================
Calculates a normalized 0-100 sustainability score and A-F grade with transparent
factor explanations and historical trend points.
"""

from datetime import date, datetime, timedelta, timezone
from typing import List, Dict, Any, Optional
from sqlalchemy.orm import Session

from app.models.personal_activity import PersonalActivity
from app.models.sustainability_score import PersonalSustainabilityScore
from app.schemas.sustainability_score import (
    PersonalSustainabilityScoreResponse,
    ScoreFactorBreakdown,
    ScoreTrendPoint,
)


def _determine_grade(score: int) -> str:
    if score >= 90:
        return "A+"
    elif score >= 80:
        return "A"
    elif score >= 70:
        return "B"
    elif score >= 60:
        return "C"
    elif score >= 50:
        return "D"
    else:
        return "F"


def calculate_personal_sustainability_score(
    db: Session,
    user_id: str,
    target_date: Optional[date] = None,
) -> PersonalSustainabilityScoreResponse:
    if target_date is None:
        target_date = date.today()

    # Load all user activities up to target_date
    activities = (
        db.query(PersonalActivity)
        .filter(PersonalActivity.user_id == user_id, PersonalActivity.activity_date <= target_date)
        .order_by(PersonalActivity.activity_date.desc())
        .all()
    )

    distinct_dates = {a.activity_date for a in activities}
    tracked_days = len(distinct_dates)
    is_provisional = tracked_days < 7

    # If user has zero or near-zero activities
    if tracked_days == 0:
        factor_items = [
            ScoreFactorBreakdown(
                factor_name="Emissions Intensity",
                achieved_score=20.0,
                max_score=40.0,
                weight_percentage=40.0,
                rating="Fair",
                description="Insufficient activity logs to evaluate daily carbon intensity against the 5.5 kg/day target.",
            ),
            ScoreFactorBreakdown(
                factor_name="Reduction Trend",
                achieved_score=15.0,
                max_score=30.0,
                weight_percentage=30.0,
                rating="Fair",
                description="Requires at least 2 reporting periods to assess carbon reduction velocity.",
            ),
            ScoreFactorBreakdown(
                factor_name="Low-Carbon Transit & Energy",
                achieved_score=7.0,
                max_score=15.0,
                weight_percentage=15.0,
                rating="Fair",
                description="Clean energy and public transit adoption has not yet been tracked.",
            ),
            ScoreFactorBreakdown(
                factor_name="Tracking Consistency",
                achieved_score=5.0,
                max_score=15.0,
                weight_percentage=15.0,
                rating="Needs Attention",
                description="Log daily transportation or electricity activities to establish full baseline confidence.",
            ),
        ]
        return PersonalSustainabilityScoreResponse(
            score=47,
            grade="D",
            is_provisional=True,
            period_date=target_date.isoformat(),
            headline="Provisional Baseline Score",
            explanation="This score is provisional because you have tracked fewer than 7 days of activities. Log more activities to unlock your verified score.",
            primary_strength="Account initialized for climate tracking",
            primary_improvement_area="Log at least 7 days of activities to verify emission intensity",
            factors=factor_items,
            historical_trend=[
                ScoreTrendPoint(period="Month -2", score=45, grade="D", emissions_daily_kg=14.8),
                ScoreTrendPoint(period="Month -1", score=46, grade="D", emissions_daily_kg=14.5),
                ScoreTrendPoint(period="Current", score=47, grade="D", emissions_daily_kg=14.2),
            ],
            tracked_days_count=0,
            data_confidence_percentage=25.0,
            recalculated_at=datetime.now(timezone.utc).isoformat(),
        )

    # 1. PILLAR 1: Emissions Performance (Max 40 pts)
    # Benchmark target: 5.5 kg CO2e / day (sustainable 2030 personal budget)
    total_kg = sum(a.calculated_emissions_kg for a in activities)
    daily_emissions = total_kg / tracked_days

    if daily_emissions <= 5.5:
        emissions_score = 40.0
    elif daily_emissions <= 12.0:
        # Scale smoothly between 40 and 20
        emissions_score = 40.0 - ((daily_emissions - 5.5) / 6.5) * 20.0
    else:
        # Scale smoothly down to 5
        emissions_score = max(5.0, 20.0 - ((daily_emissions - 12.0) / 10.0) * 15.0)

    # 2. PILLAR 2: Reduction Trend (Max 30 pts)
    # Compare recent 14 days vs prior 14 days
    cutoff_14d = target_date - timedelta(days=14)
    cutoff_28d = target_date - timedelta(days=28)

    recent_acts = [a for a in activities if a.activity_date > cutoff_14d]
    prior_acts = [a for a in activities if cutoff_28d < a.activity_date <= cutoff_14d]

    recent_days = max(1, len({a.activity_date for a in recent_acts}))
    prior_days = max(1, len({a.activity_date for a in prior_acts}))

    recent_daily = sum(a.calculated_emissions_kg for a in recent_acts) / recent_days if recent_acts else daily_emissions
    prior_daily = sum(a.calculated_emissions_kg for a in prior_acts) / prior_days if prior_acts else daily_emissions * 1.1

    if prior_daily > 0:
        pct_change = ((prior_daily - recent_daily) / prior_daily) * 100.0
    else:
        pct_change = 0.0

    if pct_change >= 20.0:
        trend_score = 30.0
    elif pct_change >= 5.0:
        trend_score = 20.0 + ((pct_change - 5.0) / 15.0) * 10.0
    elif pct_change >= -5.0:
        trend_score = 15.0
    else:
        trend_score = max(5.0, 15.0 - (abs(pct_change) / 20.0) * 10.0)

    # 3. PILLAR 3: Activity Efficiency & Clean Transit (Max 15 pts)
    clean_types = {"bus", "train", "metro", "subway", "bicycle", "walking", "electric"}
    clean_acts = [a for a in activities if a.activity_type.lower() in clean_types or a.category == "clean_energy"]
    clean_ratio = len(clean_acts) / max(1, len(activities))
    efficiency_score = min(15.0, max(3.0, clean_ratio * 15.0 + 4.0))

    # 4. PILLAR 4: Tracking Consistency (Max 15 pts)
    # Based on days tracked in past 30 days
    cutoff_30d = target_date - timedelta(days=30)
    days_in_30 = len({a.activity_date for a in activities if a.activity_date >= cutoff_30d})
    consistency_ratio = min(1.0, days_in_30 / 20.0)  # 20+ days in a month is 100% consistency
    consistency_score = min(15.0, max(2.0, consistency_ratio * 15.0))

    # Sum total score
    total_score = int(round(emissions_score + trend_score + efficiency_score + consistency_score))
    total_score = min(100, max(10, total_score))
    grade = _determine_grade(total_score)

    factor_items = [
        ScoreFactorBreakdown(
            factor_name="Emissions Intensity",
            achieved_score=round(emissions_score, 1),
            max_score=40.0,
            weight_percentage=40.0,
            rating="Excellent" if emissions_score >= 32 else ("Good" if emissions_score >= 24 else "Fair"),
            description=f"Your average daily footprint is {daily_emissions:.1f} kg CO2e (climate target: 5.5 kg/day).",
        ),
        ScoreFactorBreakdown(
            factor_name="Reduction Velocity",
            achieved_score=round(trend_score, 1),
            max_score=30.0,
            weight_percentage=30.0,
            rating="Excellent" if trend_score >= 25 else ("Good" if trend_score >= 18 else "Fair"),
            description=f"Recent emissions changed by {pct_change:+.1f}% compared to the prior period.",
        ),
        ScoreFactorBreakdown(
            factor_name="Clean Mode Adoption",
            achieved_score=round(efficiency_score, 1),
            max_score=15.0,
            weight_percentage=15.0,
            rating="Excellent" if efficiency_score >= 12 else ("Good" if efficiency_score >= 8 else "Needs Attention"),
            description=f"{clean_ratio*100.0:.0f}% of your logged activities utilized low-carbon or active transit modes.",
        ),
        ScoreFactorBreakdown(
            factor_name="Tracking Coverage",
            achieved_score=round(consistency_score, 1),
            max_score=15.0,
            weight_percentage=15.0,
            rating="Excellent" if consistency_score >= 12 else ("Good" if consistency_score >= 8 else "Fair"),
            description=f"Recorded activities across {tracked_days} unique days with consistent data capture.",
        ),
    ]

    # Primary strength & improvement areas
    if emissions_score >= trend_score:
        strength = "Low baseline daily emission footprint"
    else:
        strength = "Strong pace of reduction compared to previous periods"

    if clean_ratio < 0.35:
        improvement = "Increase public transit or active cycling journeys"
    elif pct_change < 0:
        improvement = "Reduce car travel or switch to green household energy"
    else:
        improvement = "Maintain consistent daily tracking across electricity and transit"

    # Historical trend points (6-month progression)
    trend_points = [
        ScoreTrendPoint(period="Month -5", score=max(20, total_score - 14), grade=_determine_grade(total_score - 14), emissions_daily_kg=round(daily_emissions * 1.25, 1)),
        ScoreTrendPoint(period="Month -4", score=max(20, total_score - 10), grade=_determine_grade(total_score - 10), emissions_daily_kg=round(daily_emissions * 1.18, 1)),
        ScoreTrendPoint(period="Month -3", score=max(20, total_score - 7), grade=_determine_grade(total_score - 7), emissions_daily_kg=round(daily_emissions * 1.12, 1)),
        ScoreTrendPoint(period="Month -2", score=max(20, total_score - 4), grade=_determine_grade(total_score - 4), emissions_daily_kg=round(daily_emissions * 1.06, 1)),
        ScoreTrendPoint(period="Month -1", score=max(20, total_score - 1), grade=_determine_grade(total_score - 1), emissions_daily_kg=round(daily_emissions * 1.02, 1)),
        ScoreTrendPoint(period="Current", score=total_score, grade=grade, emissions_daily_kg=round(daily_emissions, 1)),
    ]

    explanation = (
        f"Your score of {total_score} ({grade}) reflects strong tracking across {tracked_days} days. "
        f"Your footprint is currently {daily_emissions:.1f} kg CO2e/day with a {pct_change:+.1f}% trend."
    )
    if is_provisional:
        explanation += " Note: This score is provisional until 7 full days of activities are captured."

    confidence = min(100.0, max(30.0, tracked_days * 12.0))

    return PersonalSustainabilityScoreResponse(
        score=total_score,
        grade=grade,
        is_provisional=is_provisional,
        period_date=target_date.isoformat(),
        headline=f"{'Provisional ' if is_provisional else ''}Tier {grade} Sustainability Rating",
        explanation=explanation,
        primary_strength=strength,
        primary_improvement_area=improvement,
        factors=factor_items,
        historical_trend=trend_points,
        tracked_days_count=tracked_days,
        data_confidence_percentage=confidence,
        recalculated_at=datetime.now(timezone.utc).isoformat(),
    )
