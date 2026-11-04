from datetime import datetime, timezone
from typing import Optional, List, Dict
import numpy as np
from sqlalchemy.orm import Session

from app.models.emissions_ledger import EmissionsLedgerEntry
from app.models.organization_unit import OrganizationUnit
from app.models.carbon_intelligence import (
    EmissionsAnomaly,
    AnomalySeverity,
    AnomalyMethod,
)
from app.schemas.intelligence import (
    AnomaliesResponse,
    AnomalyItem,
)


class AnomalyEngine:
    @classmethod
    def detect_and_sync_anomalies(
        cls,
        db: Session,
        organization_id: str,
        reporting_period: Optional[str] = None,
        unit_id: Optional[str] = None,
    ) -> AnomaliesResponse:
        now = datetime.now(timezone.utc)

        # Query official ledger entries
        query = db.query(EmissionsLedgerEntry).filter(
            EmissionsLedgerEntry.organization_id == organization_id,
            EmissionsLedgerEntry.is_official_inventory == True,
            EmissionsLedgerEntry.is_superseded == False,
        )
        if unit_id:
            query = query.filter(EmissionsLedgerEntry.unit_id == unit_id)

        entries = query.all()
        if not entries:
            return AnomaliesResponse(
                organization_id=organization_id,
                total_count=0,
                critical_count=0,
                high_count=0,
                medium_count=0,
                low_count=0,
                anomalies=[],
                generated_at=now,
            )

        # Group ledger entries by category to establish contextual baseline
        cat_groups: Dict[str, List[EmissionsLedgerEntry]] = {}
        for e in entries:
            cat_groups.setdefault(e.category, []).append(e)

        existing_anomalies = {
            a.ledger_entry_id: a
            for a in db.query(EmissionsAnomaly).filter(EmissionsAnomaly.organization_id == organization_id).all()
            if a.ledger_entry_id
        }

        detected_records: List[EmissionsAnomaly] = []

        # Unit name lookup cache
        unit_ids = [e.unit_id for e in entries if e.unit_id]
        units_cache = {u.id: u.name for u in db.query(OrganizationUnit).filter(OrganizationUnit.id.in_(unit_ids)).all()} if unit_ids else {}

        for category, cat_entries in cat_groups.items():
            if len(cat_entries) < 3:
                # Insufficient points in this category to establish statistical baseline
                continue

            values = np.array([e.emissions_tco2e for e in cat_entries], dtype=float)
            mean_val = float(np.mean(values))
            median_val = float(np.median(values))
            abs_dev = np.abs(values - median_val)
            mad_val = float(np.median(abs_dev))
            mean_ad = float(np.mean(abs_dev))
            q25, q75 = float(np.percentile(values, 25)), float(np.percentile(values, 75))
            iqr = q75 - q25
            n_cat = len(cat_entries)

            for e in cat_entries:
                if reporting_period and e.reporting_period != reporting_period:
                    continue

                val = e.emissions_tco2e
                is_anomaly = False
                method = AnomalyMethod.Z_SCORE.value
                severity = AnomalySeverity.LOW.value
                expected = mean_val
                deviation_pct = 0.0
                explanation = ""
                calc_z_score = None

                # 1. Zero Baseline Edge Case: all historical records are 0.0
                if mean_val <= 0.0001 and median_val <= 0.0001:
                    if val > 0.0001:
                        is_anomaly = True
                        method = AnomalyMethod.ROLLING_BASELINE.value
                        severity = AnomalySeverity.CRITICAL.value if val >= 5.0 else AnomalySeverity.HIGH.value
                        expected = 0.0
                        deviation_pct = 100.0
                        explanation = f"Emissions of {val:.2f} tCO2e represents an anomalous deviation from established zero baseline (0.00 tCO2e)."

                # 2. Zero MAD Edge Case: all historical records are identical (e.g. constant contract)
                elif mad_val <= 0.0001 and mean_ad <= 0.0001:
                    expected = median_val
                    diff = abs(val - median_val)
                    if diff > 0.0001:
                        pct = (diff / median_val * 100.0) if median_val > 0 else 100.0
                        if pct >= 25.0:
                            is_anomaly = True
                            method = AnomalyMethod.ROLLING_BASELINE.value
                            deviation_pct = pct
                            if pct > 150.0 or val > 3.0 * median_val:
                                severity = AnomalySeverity.CRITICAL.value
                            elif pct >= 50.0:
                                severity = AnomalySeverity.HIGH.value
                            else:
                                severity = AnomalySeverity.MEDIUM.value
                            explanation = f"Emissions of {val:.2f} tCO2e deviates by {pct:.1f}% from constant baseline of {median_val:.2f} tCO2e (Zero MAD series)."

                # 3. Robust Modified Z-score using MAD or MeanAD
                else:
                    expected = median_val
                    is_zero_mad = mad_val <= 0.0001
                    scale = 1.4826 * mad_val if not is_zero_mad else 1.2533 * mean_ad
                    if scale > 0.0001:
                        mod_z = abs(val - median_val) / scale
                        calc_z_score = mod_z
                        # Small samples (N <= 10) have mathematically bounded max Z-score
                        import math
                        z_thresh = min(2.5, 0.75 * math.sqrt(max(1, n_cat - 1)))
                        if mod_z >= z_thresh or (n_cat > 10 and mod_z >= 2.5):
                            is_anomaly = True
                            method = AnomalyMethod.Z_SCORE.value
                            deviation_pct = ((val - median_val) / median_val * 100.0) if median_val > 0 else 100.0
                            is_extreme = (val > 3.0 * median_val) or (deviation_pct > 150.0)
                            if (mod_z >= 3.5 and is_extreme) or (n_cat <= 10 and mod_z >= 2.2 and is_extreme):
                                severity = AnomalySeverity.CRITICAL.value
                            elif mod_z >= 2.8 or is_extreme:
                                severity = AnomalySeverity.HIGH.value
                            else:
                                severity = AnomalySeverity.MEDIUM.value
                            if is_zero_mad:
                                explanation = f"Emissions of {val:.2f} tCO2e deviates significantly (modified Z-score: {mod_z:.2f}, Zero MAD series evaluated via MeanAD) from baseline median of {median_val:.2f} tCO2e."
                            else:
                                explanation = f"Emissions of {val:.2f} tCO2e deviates significantly (modified Z-score: {mod_z:.2f}) from baseline median of {median_val:.2f} tCO2e."

                # 4. Secondary IQR evaluation (robust to extreme outliers)
                if not is_anomaly and iqr > 0.0001:
                    expected = median_val
                    if val > (q75 + 1.5 * iqr) or val < (q25 - 1.5 * iqr):
                        is_anomaly = True
                        method = AnomalyMethod.IQR.value
                        severity = AnomalySeverity.HIGH.value if (val > q75 + 3.0 * iqr) else AnomalySeverity.MEDIUM.value
                        deviation_pct = ((val - q75) / q75 * 100.0) if val > q75 else ((val - q25) / q25 * 100.0)
                        explanation = f"Value {val:.2f} tCO2e is an IQR outlier beyond the expected interquartile bounds [{q25:.2f}, {q75:.2f}]."

                if is_anomaly:
                    # Check if already recorded
                    if e.id in existing_anomalies:
                        anom = existing_anomalies[e.id]
                        anom.observed_value = round(val, 4)
                        anom.expected_baseline = round(expected, 4)
                        anom.deviation_percentage = round(deviation_pct, 2)
                        anom.detection_method = method
                        anom.severity = severity
                        anom.explanation = explanation
                        detected_records.append(anom)
                    else:
                        new_anom = EmissionsAnomaly(
                            organization_id=organization_id,
                            unit_id=e.unit_id,
                            activity_record_id=e.activity_record_id,
                            ledger_entry_id=e.id,
                            scope=e.scope,
                            category=e.category,
                            reporting_period=e.reporting_period,
                            observed_value=round(val, 4),
                            expected_baseline=round(expected, 4),
                            deviation_percentage=round(deviation_pct, 2),
                            detection_method=method,
                            severity=severity,
                            metric_name="emissions_tco2e",
                            explanation=explanation,
                            status="DETECTED",
                            metadata_json={"z_score": float(calc_z_score) if calc_z_score is not None else None},
                        )
                        db.add(new_anom)
                        detected_records.append(new_anom)

        db.commit()

        # Build response items
        items: List[AnomalyItem] = []
        for a in detected_records:
            items.append(
                AnomalyItem(
                    id=a.id,
                    organization_id=a.organization_id,
                    unit_id=a.unit_id,
                    unit_name=units_cache.get(a.unit_id, "Corporate HQ / Unassigned") if a.unit_id else "Corporate HQ / Unassigned",
                    activity_record_id=a.activity_record_id,
                    ledger_entry_id=a.ledger_entry_id,
                    scope=a.scope,
                    category=a.category,
                    reporting_period=a.reporting_period,
                    observed_value=a.observed_value,
                    expected_baseline=a.expected_baseline,
                    deviation_percentage=a.deviation_percentage,
                    detection_method=a.detection_method,
                    severity=a.severity,
                    metric_name=a.metric_name,
                    explanation=a.explanation,
                    status=a.status,
                    created_at=a.created_at or now,
                )
            )

        crit = sum(1 for a in items if a.severity == AnomalySeverity.CRITICAL.value)
        hi = sum(1 for a in items if a.severity == AnomalySeverity.HIGH.value)
        med = sum(1 for a in items if a.severity == AnomalySeverity.MEDIUM.value)
        lo = sum(1 for a in items if a.severity == AnomalySeverity.LOW.value)

        return AnomaliesResponse(
            organization_id=organization_id,
            total_count=len(items),
            critical_count=crit,
            high_count=hi,
            medium_count=med,
            low_count=lo,
            anomalies=items,
            generated_at=now,
        )
