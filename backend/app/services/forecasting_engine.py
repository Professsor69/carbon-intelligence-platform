from datetime import datetime, timezone
from typing import Optional, List, Dict, Tuple
import math
import numpy as np
import scipy.stats
from sqlalchemy.orm import Session
from sqlalchemy import func

from app.models.emissions_ledger import EmissionsLedgerEntry, GHGScope
from app.models.carbon_intelligence import (
    EmissionsForecast,
    ForecastModelType,
    DataSufficiencyLevel,
    ModelReliability,
)
from app.schemas.intelligence import (
    ForecastResponse,
    ForecastDataPoint,
    ForecastEvaluationMetrics,
)


class ForecastingEngine:
    MODEL_VERSION = "1.3.0"

    @staticmethod
    def _advance_period(period_str: str, steps: int = 1) -> str:
        """Advance a period string by `steps` increments (monthly YYYY-MM or quarterly YYYY-QX)."""
        p = period_str.strip()
        if "-Q" in p:
            parts = p.split("-Q")
            year = int(parts[0])
            q = int(parts[1])
            total_q = (year * 4 + (q - 1)) + steps
            new_year = total_q // 4
            new_q = (total_q % 4) + 1
            return f"{new_year}-Q{new_q}"
        elif len(p) >= 7 and p[4] == "-":
            parts = p.split("-")
            year = int(parts[0])
            m = int(parts[1])
            total_m = (year * 12 + (m - 1)) + steps
            new_year = total_m // 12
            new_m = (total_m % 12) + 1
            return f"{new_year}-{new_m:02d}"
        elif len(p) == 4 and p.isdigit():
            return str(int(p) + steps)
        return f"{period_str}+{steps}"

    @staticmethod
    def _calculate_mape(actual: np.ndarray, predicted: np.ndarray) -> float:
        """
        Statistically robust MAPE / WAPE calculation.
        Handles zero actual values cleanly without arbitrary division by zero.
        If all actual values are zero, returns 0.0 if all predictions are zero, else 100.0%.
        If any actual is zero, computes Weighted Absolute Percentage Error (WAPE = sum(|y - y_hat|) / sum(y) * 100).
        Otherwise computes standard Mean Absolute Percentage Error (MAPE).
        """
        sum_actual = float(np.sum(np.abs(actual)))
        if sum_actual == 0.0:
            return 0.0 if float(np.sum(np.abs(predicted))) == 0.0 else 100.0

        if np.any(actual == 0.0):
            # WAPE avoids undefined division by zero while preserving scale
            wape = float(np.sum(np.abs(actual - predicted)) / sum_actual * 100.0)
            return wape

        return float(np.mean(np.abs(actual - predicted) / actual) * 100.0)

    @classmethod
    def _fit_linear(cls, x: np.ndarray, y: np.ndarray, x_pred: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
        # y = slope * x + intercept
        coeffs = np.polyfit(x, y, 1)
        slope, intercept = coeffs[0], coeffs[1]
        y_fit = np.maximum(slope * x + intercept, 0.0)
        y_future = np.maximum(slope * x_pred + intercept, 0.0)
        return y_fit, y_future

    @classmethod
    def _fit_moving_average(cls, y: np.ndarray, horizon: int, window: int = 3) -> Tuple[np.ndarray, np.ndarray]:
        w = min(window, len(y))
        ma_val = max(0.0, float(np.mean(y[-w:])))
        y_fit = np.array([max(0.0, float(np.mean(y[max(0, i - w + 1):i + 1]))) for i in range(len(y))])
        y_future = np.maximum(np.full(horizon, ma_val), 0.0)
        return y_fit, y_future

    @classmethod
    def _fit_exponential_smoothing(
        cls, y: np.ndarray, horizon: int, alpha: float = 0.4, beta: float = 0.2
    ) -> Tuple[np.ndarray, np.ndarray]:
        # Holt's Linear Trend method
        n = len(y)
        level = np.zeros(n)
        trend = np.zeros(n)
        fitted = np.zeros(n)

        level[0] = max(0.0, y[0])
        trend[0] = y[1] - y[0] if n > 1 else 0.0
        fitted[0] = level[0]

        for t in range(1, n):
            last_level = level[t - 1]
            last_trend = trend[t - 1]
            fitted[t] = max(0.0, last_level + last_trend)
            level[t] = max(0.0, alpha * y[t] + (1 - alpha) * (last_level + last_trend))
            trend[t] = beta * (level[t] - last_level) + (1 - beta) * last_trend

        future = np.zeros(horizon)
        for h in range(1, horizon + 1):
            future[h - 1] = max(0.0, level[-1] + h * trend[-1])

        return fitted, future

    @classmethod
    def _calculate_prediction_margin(
        cls,
        model_type: str,
        residuals: np.ndarray,
        n_points: int,
        step: int,
        x_all: np.ndarray,
    ) -> Tuple[float, float]:
        """
        Computes statistically defensible 80% and 95% prediction intervals tailored specifically
        to OLS Regression, Holt's Exponential Smoothing, or Moving Average.
        """
        if model_type == ForecastModelType.LINEAR_REGRESSION.value:
            dof = max(1, n_points - 2)
            se = float(np.sqrt(np.sum(residuals ** 2) / dof))
            x_bar = (n_points - 1) / 2.0
            ss_x = float(np.sum((x_all - x_bar) ** 2))
            if ss_x <= 0.0:
                ss_x = 1.0
            x_h = (n_points - 1) + step
            se_pred = se * math.sqrt(1.0 + (1.0 / n_points) + (((x_h - x_bar) ** 2) / ss_x))
            t_80 = float(scipy.stats.t.ppf(0.90, dof))
            t_95 = float(scipy.stats.t.ppf(0.975, dof))
            margin_80 = t_80 * se_pred
            margin_95 = t_95 * se_pred
        elif model_type == ForecastModelType.EXPONENTIAL_SMOOTHING.value:
            dof = max(1, n_points - 2)
            se = float(np.sqrt(np.sum(residuals ** 2) / dof))
            alpha, beta = 0.4, 0.2
            sum_weights = sum((alpha + j * alpha * beta) ** 2 for j in range(1, step)) if step > 1 else 0.0
            se_pred = se * math.sqrt(1.0 + sum_weights)
            margin_80 = 1.282 * se_pred
            margin_95 = 1.960 * se_pred
        else:
            # Moving Average: multi-step forecast variance factor = sqrt(1 + step / window)
            dof = max(1, n_points - 1)
            se = float(np.sqrt(np.sum(residuals ** 2) / dof))
            w = max(1, min(3, n_points))
            se_pred = se * math.sqrt(1.0 + (step / float(w)))
            margin_80 = 1.282 * se_pred
            margin_95 = 1.960 * se_pred

        return margin_80, margin_95

    @classmethod
    def generate_or_get_forecast(
        cls,
        db: Session,
        organization_id: str,
        unit_id: Optional[str] = None,
        scope: Optional[str] = None,
        periods_ahead: int = 4,
        force_retrain: bool = False,
        scope2_method: str = "LOCATION_BASED",
    ) -> ForecastResponse:
        now = datetime.now(timezone.utc)

        # 1. Normalize Scope 2 accounting basis to prevent double-counting
        norm_method = (scope2_method or "LOCATION_BASED").strip().upper()
        if norm_method in ["MARKET", "MARKET_BASED", "SCOPE_2_MARKET"]:
            effective_scope2 = "MARKET_BASED"
            exclude_scope = GHGScope.SCOPE_2_LOCATION.value
            target_scope2 = GHGScope.SCOPE_2_MARKET.value
        else:
            effective_scope2 = "LOCATION_BASED"
            exclude_scope = GHGScope.SCOPE_2_MARKET.value
            target_scope2 = GHGScope.SCOPE_2_LOCATION.value

        target_query_scope = target_scope2 if scope == "SCOPE_2" else scope

        # 2. Check existing cached forecast if not force_retrain
        if not force_retrain:
            existing = (
                db.query(EmissionsForecast)
                .filter(
                    EmissionsForecast.organization_id == organization_id,
                    EmissionsForecast.unit_id == unit_id,
                    EmissionsForecast.scope == target_query_scope,
                    EmissionsForecast.is_active == True,
                )
                .order_by(EmissionsForecast.forecast_period)
                .all()
            )
            if existing:
                first = existing[0]

                # Check cache freshness against underlying verified ledger records
                ledger_stats_query = db.query(
                    func.count(EmissionsLedgerEntry.id).label("entry_count"),
                    func.max(EmissionsLedgerEntry.updated_at).label("max_updated"),
                    func.max(EmissionsLedgerEntry.created_at).label("max_created"),
                    func.count(func.distinct(EmissionsLedgerEntry.reporting_period)).label("period_count"),
                ).filter(
                    EmissionsLedgerEntry.organization_id == organization_id,
                    EmissionsLedgerEntry.is_official_inventory == True,
                    EmissionsLedgerEntry.is_superseded == False,
                )
                if unit_id:
                    ledger_stats_query = ledger_stats_query.filter(EmissionsLedgerEntry.unit_id == unit_id)
                if target_query_scope:
                    ledger_stats_query = ledger_stats_query.filter(EmissionsLedgerEntry.scope == target_query_scope)
                else:
                    ledger_stats_query = ledger_stats_query.filter(EmissionsLedgerEntry.scope != exclude_scope)

                stats_row = ledger_stats_query.first()
                current_entry_count = stats_row.entry_count or 0
                current_period_count = stats_row.period_count or 0
                latest_ledger_ts = stats_row.max_updated or stats_row.max_created

                cached_metrics = first.evaluation_metrics or {}
                cached_basis = cached_metrics.get("accounting_basis", "LOCATION_BASED")
                cached_ledger_count = cached_metrics.get("ledger_entry_count")

                is_stale = False
                if cached_basis != effective_scope2:
                    is_stale = True
                elif first.data_points_count != current_period_count:
                    is_stale = True
                elif cached_ledger_count is not None and cached_ledger_count != current_entry_count:
                    is_stale = True
                elif latest_ledger_ts and first.created_at and latest_ledger_ts > first.created_at:
                    is_stale = True

                if is_stale:
                    # Invalidate stale cache
                    db.query(EmissionsForecast).filter(
                        EmissionsForecast.organization_id == organization_id,
                        EmissionsForecast.unit_id == unit_id,
                        EmissionsForecast.scope == target_query_scope,
                    ).update({"is_active": False})
                    db.commit()
                else:
                    points = [
                        ForecastDataPoint(
                            forecast_period=f.forecast_period,
                            predicted_tco2e=f.predicted_tco2e,
                            lower_bound_80=f.lower_bound_80,
                            upper_bound_80=f.upper_bound_80,
                            lower_bound_95=f.lower_bound_95,
                            upper_bound_95=f.upper_bound_95,
                        )
                        for f in existing
                    ]
                    metrics = None
                    if first.evaluation_metrics:
                        m = first.evaluation_metrics
                        metrics = ForecastEvaluationMetrics(
                            mae=m.get("mae"),
                            mape=m.get("mape"),
                            rmse=m.get("rmse"),
                            backtest_periods=m.get("backtest_periods", 0),
                            selected_reason=m.get("selected_reason"),
                        )

                    return ForecastResponse(
                        organization_id=organization_id,
                        unit_id=unit_id,
                        scope=target_query_scope,
                        accounting_basis=effective_scope2,
                        model_type=first.model_type,
                        model_version=first.model_version,
                        data_sufficiency=first.data_sufficiency,
                        model_reliability=first.model_reliability,
                        sufficiency_reason=None,
                        training_start_period=first.training_start_period,
                        training_end_period=first.training_end_period,
                        historical_data_points=first.data_points_count,
                        evaluation_metrics=metrics,
                        forecast_points=points,
                        historical_points=[],
                        generated_at=first.created_at or now,
                    )

        # 3. Extract historical time series from official ledger
        ledger_query = db.query(EmissionsLedgerEntry).filter(
            EmissionsLedgerEntry.organization_id == organization_id,
            EmissionsLedgerEntry.is_official_inventory == True,
            EmissionsLedgerEntry.is_superseded == False,
        )
        if unit_id:
            ledger_query = ledger_query.filter(EmissionsLedgerEntry.unit_id == unit_id)
        if target_query_scope:
            ledger_query = ledger_query.filter(EmissionsLedgerEntry.scope == target_query_scope)
        else:
            # Exclude dual-reported Scope 2 counterpart to prevent double-counting
            ledger_query = ledger_query.filter(EmissionsLedgerEntry.scope != exclude_scope)

        entries = ledger_query.all()
        total_ledger_entry_count = len(entries)

        # Aggregate by period
        period_sums: Dict[str, float] = {}
        for e in entries:
            p = e.reporting_period
            period_sums[p] = period_sums.get(p, 0.0) + e.emissions_tco2e

        sorted_periods = sorted(period_sums.keys())
        hist_points = [{"period": p, "emissions_tco2e": round(period_sums[p], 4)} for p in sorted_periods]
        n_points = len(sorted_periods)

        # 4. Data sufficiency gate
        if n_points < 3:
            return ForecastResponse(
                organization_id=organization_id,
                unit_id=unit_id,
                scope=target_query_scope,
                accounting_basis=effective_scope2,
                model_type="NONE",
                model_version=cls.MODEL_VERSION,
                data_sufficiency=DataSufficiencyLevel.INSUFFICIENT.value,
                model_reliability=ModelReliability.LOW.value,
                sufficiency_reason="At least 3 verified historical reporting periods are required for statistical baseline forecasting.",
                training_start_period=sorted_periods[0] if sorted_periods else None,
                training_end_period=sorted_periods[-1] if sorted_periods else None,
                historical_data_points=n_points,
                evaluation_metrics=None,
                forecast_points=[],
                historical_points=hist_points,
                generated_at=now,
            )

        y_all = np.array([period_sums[p] for p in sorted_periods], dtype=float)
        x_all = np.arange(n_points, dtype=float)
        x_future = np.arange(n_points, n_points + periods_ahead, dtype=float)

        # 5. Model evaluation & selection via historical backtesting
        if n_points >= 6:
            data_sufficiency = DataSufficiencyLevel.SUFFICIENT.value
            k_test = min(2, n_points // 3)
            train_y = y_all[:-k_test]
            test_y = y_all[-k_test:]
            train_x = x_all[:-k_test]
            test_x = x_all[-k_test:]

            # 1. Linear
            _, lin_test_pred = cls._fit_linear(train_x, train_y, test_x)
            mae_lin = float(np.mean(np.abs(test_y - lin_test_pred)))
            mape_lin = cls._calculate_mape(test_y, lin_test_pred)

            # 2. Exponential Smoothing
            _, exp_test_pred = cls._fit_exponential_smoothing(train_y, k_test)
            mae_exp = float(np.mean(np.abs(test_y - exp_test_pred)))
            mape_exp = cls._calculate_mape(test_y, exp_test_pred)

            # 3. Moving Average
            _, ma_test_pred = cls._fit_moving_average(train_y, k_test)
            mae_ma = float(np.mean(np.abs(test_y - ma_test_pred)))
            mape_ma = cls._calculate_mape(test_y, ma_test_pred)

            # Compare candidates
            candidates = [
                (ForecastModelType.EXPONENTIAL_SMOOTHING.value, mae_exp, mape_exp, "Exponential Smoothing achieved lowest backtested error on validation holdout."),
                (ForecastModelType.LINEAR_REGRESSION.value, mae_lin, mape_lin, "Linear Trend Regression achieved lowest backtested error on validation holdout."),
                (ForecastModelType.MOVING_AVERAGE.value, mae_ma, mape_ma, "Moving Average achieved lowest variance on validation holdout."),
            ]
            candidates.sort(key=lambda c: c[1])  # sort by MAE
            chosen_model, chosen_mae, chosen_mape, chosen_reason = candidates[0]
            chosen_pred_test = (
                exp_test_pred if chosen_model == ForecastModelType.EXPONENTIAL_SMOOTHING.value
                else (lin_test_pred if chosen_model == ForecastModelType.LINEAR_REGRESSION.value else ma_test_pred)
            )
            chosen_rmse = math.sqrt(float(np.mean((test_y - chosen_pred_test) ** 2)))

            # Fit chosen model on entire series
            if chosen_model == ForecastModelType.EXPONENTIAL_SMOOTHING.value:
                fitted_y, future_y = cls._fit_exponential_smoothing(y_all, periods_ahead)
            elif chosen_model == ForecastModelType.LINEAR_REGRESSION.value:
                fitted_y, future_y = cls._fit_linear(x_all, y_all, x_future)
            else:
                fitted_y, future_y = cls._fit_moving_average(y_all, periods_ahead)

            # Reliability depends on backtested error and variance, not solely period count
            mean_actual = float(np.mean(y_all)) if float(np.mean(y_all)) > 0 else 1.0
            n_rmse = chosen_rmse / mean_actual
            if chosen_mape <= 15.0 and n_rmse <= 0.25:
                model_reliability = ModelReliability.HIGH.value
            elif chosen_mape <= 35.0:
                model_reliability = ModelReliability.MEDIUM.value
            else:
                model_reliability = ModelReliability.LOW.value

            eval_metrics = ForecastEvaluationMetrics(
                mae=round(chosen_mae, 4),
                mape=round(chosen_mape, 2),
                rmse=round(chosen_rmse, 4),
                backtest_periods=k_test,
                selected_reason=chosen_reason,
            )
        else:
            # 3 to 5 points: Limited data baseline
            data_sufficiency = DataSufficiencyLevel.LIMITED.value
            fitted_y, future_y = cls._fit_linear(x_all, y_all, x_future)
            chosen_model = ForecastModelType.LINEAR_REGRESSION.value
            residuals = y_all - fitted_y
            sample_mae = float(np.mean(np.abs(residuals)))
            sample_mape = cls._calculate_mape(y_all, fitted_y)
            sample_rmse = float(np.sqrt(np.mean(residuals ** 2)))

            # With limited data (3-5 periods), reliability cannot be HIGH
            if sample_mape <= 15.0:
                model_reliability = ModelReliability.MEDIUM.value
            else:
                model_reliability = ModelReliability.LOW.value

            eval_metrics = ForecastEvaluationMetrics(
                mae=round(sample_mae, 4),
                mape=round(sample_mape, 2),
                rmse=round(sample_rmse, 4),
                backtest_periods=1,
                selected_reason="Interpretable linear trend baseline fitted on limited history (3-5 periods).",
            )

        # Residuals for prediction interval calculation
        residuals = y_all - fitted_y
        forecast_points: List[ForecastDataPoint] = []
        last_period = sorted_periods[-1]

        # Invalidate old active forecasts
        db.query(EmissionsForecast).filter(
            EmissionsForecast.organization_id == organization_id,
            EmissionsForecast.unit_id == unit_id,
            EmissionsForecast.scope == target_query_scope,
        ).update({"is_active": False})

        metrics_dict = eval_metrics.model_dump()
        metrics_dict["accounting_basis"] = effective_scope2
        metrics_dict["ledger_entry_count"] = total_ledger_entry_count

        new_db_records = []
        for step in range(1, periods_ahead + 1):
            next_p = cls._advance_period(last_period, step)
            pred = max(0.0, round(float(future_y[step - 1]), 4))

            # Model-specific statistically defensible prediction intervals
            margin_80, margin_95 = cls._calculate_prediction_margin(
                chosen_model, residuals, n_points, step, x_all
            )

            l80 = max(0.0, round(pred - margin_80, 4))
            u80 = max(pred, round(pred + margin_80, 4))
            l95 = max(0.0, round(pred - margin_95, 4))
            u95 = max(pred, round(pred + margin_95, 4))

            forecast_points.append(
                ForecastDataPoint(
                    forecast_period=next_p,
                    predicted_tco2e=pred,
                    lower_bound_80=l80,
                    upper_bound_80=u80,
                    lower_bound_95=l95,
                    upper_bound_95=u95,
                )
            )

            # Prepare DB record
            new_db_records.append(
                EmissionsForecast(
                    organization_id=organization_id,
                    unit_id=unit_id,
                    scope=target_query_scope,
                    forecast_period=next_p,
                    predicted_tco2e=pred,
                    lower_bound_80=l80,
                    upper_bound_80=u80,
                    lower_bound_95=l95,
                    upper_bound_95=u95,
                    model_type=chosen_model,
                    model_version=cls.MODEL_VERSION,
                    training_start_period=sorted_periods[0],
                    training_end_period=sorted_periods[-1],
                    data_points_count=n_points,
                    evaluation_metrics=metrics_dict,
                    data_sufficiency=data_sufficiency,
                    model_reliability=model_reliability,
                    is_active=True,
                )
            )

        db.add_all(new_db_records)
        db.commit()

        return ForecastResponse(
            organization_id=organization_id,
            unit_id=unit_id,
            scope=target_query_scope,
            accounting_basis=effective_scope2,
            model_type=chosen_model,
            model_version=cls.MODEL_VERSION,
            data_sufficiency=data_sufficiency,
            model_reliability=model_reliability,
            sufficiency_reason=None,
            training_start_period=sorted_periods[0],
            training_end_period=sorted_periods[-1],
            historical_data_points=n_points,
            evaluation_metrics=eval_metrics,
            forecast_points=forecast_points,
            historical_points=hist_points,
            generated_at=now,
        )
