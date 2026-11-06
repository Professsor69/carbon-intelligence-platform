"""Data Ingestion Engine with Column Mapping, Validation, and Duplicate Detection."""

from datetime import datetime, timezone, date
import re
from typing import List, Dict, Any, Optional
from sqlalchemy.orm import Session
from sqlalchemy import select

from app.models.activity_record import ActivityRecord, ActivityCategory, ActivityReviewStatus
from app.models.import_batch import ImportBatch, ImportBatchStatus
from app.services.unit_converter import normalize_activity_quantity

CATEGORY_SYNONYMS = {
    "electricity": ActivityCategory.ELECTRICITY,
    "power": ActivityCategory.ELECTRICITY,
    "grid": ActivityCategory.ELECTRICITY,
    "grid_electricity": ActivityCategory.ELECTRICITY,
    "stationary_fuel": ActivityCategory.STATIONARY_FUEL,
    "fuel": ActivityCategory.STATIONARY_FUEL,
    "diesel": ActivityCategory.STATIONARY_FUEL,
    "petrol": ActivityCategory.STATIONARY_FUEL,
    "gasoline": ActivityCategory.STATIONARY_FUEL,
    "natural_gas": ActivityCategory.STATIONARY_FUEL,
    "gas": ActivityCategory.STATIONARY_FUEL,
    "diesel_generator": ActivityCategory.STATIONARY_FUEL,
    "company_vehicles": ActivityCategory.COMPANY_VEHICLES,
    "fleet": ActivityCategory.COMPANY_VEHICLES,
    "vehicles": ActivityCategory.COMPANY_VEHICLES,
    "company_car": ActivityCategory.COMPANY_VEHICLES,
    "refrigerants": ActivityCategory.REFRIGERANTS,
    "cooling": ActivityCategory.REFRIGERANTS,
    "hvac": ActivityCategory.REFRIGERANTS,
    "business_travel": ActivityCategory.BUSINESS_TRAVEL,
    "travel": ActivityCategory.BUSINESS_TRAVEL,
    "flights": ActivityCategory.BUSINESS_TRAVEL,
    "flight": ActivityCategory.BUSINESS_TRAVEL,
    "employee_commuting": ActivityCategory.EMPLOYEE_COMMUTING,
    "commute": ActivityCategory.EMPLOYEE_COMMUTING,
    "commuting": ActivityCategory.EMPLOYEE_COMMUTING,
    "purchased_goods": ActivityCategory.PURCHASED_GOODS,
    "procurement": ActivityCategory.PURCHASED_GOODS,
    "goods": ActivityCategory.PURCHASED_GOODS,
    "waste": ActivityCategory.WASTE,
    "landfill": ActivityCategory.WASTE,
    "recycling": ActivityCategory.WASTE,
    "freight_transportation": ActivityCategory.FREIGHT_TRANSPORTATION,
    "freight": ActivityCategory.FREIGHT_TRANSPORTATION,
    "shipping": ActivityCategory.FREIGHT_TRANSPORTATION,
    "logistics": ActivityCategory.FREIGHT_TRANSPORTATION,
}


def parse_date_string(date_str: str) -> Optional[date]:
    """Parses various date formats into standard datetime.date."""
    if not date_str or not isinstance(date_str, str):
        return None
    cleaned = date_str.strip()

    # Try common formats
    formats = (
        "%Y-%m-%d",
        "%d-%m-%Y",
        "%m/%d/%Y",
        "%d/%m/%Y",
        "%Y/%m/%d",
        "%Y-%m",
        "%d.%m.%Y",
    )
    for fmt in formats:
        try:
            parsed = datetime.strptime(cleaned, fmt)
            return parsed.date()
        except ValueError:
            continue

    # Excel numeric date serials (e.g. 45000)
    if re.match(r"^\d{4,5}$", cleaned):
        try:
            # Excel base date is 1899-12-30
            excel_days = int(cleaned)
            base_date = datetime(1899, 12, 30)
            from datetime import timedelta
            return (base_date + timedelta(days=excel_days)).date()
        except Exception:
            pass

    return None


def resolve_category(cat_str: str) -> Optional[str]:
    """Matches category string to canonical ActivityCategory enum."""
    if not cat_str:
        return None
    raw = cat_str.strip().upper().replace(" ", "_").replace("-", "_")
    if raw in ActivityCategory.ALL:
        return raw

    lower_key = cat_str.strip().lower().replace(" ", "_").replace("-", "_")
    return CATEGORY_SYNONYMS.get(lower_key)


class IngestionService:
    _BATCH_CACHE: Dict[str, List[Dict[str, Any]]] = {}
    _VALIDATED_ROWS_CACHE: Dict[str, List[Dict[str, Any]]] = {}

    @staticmethod
    def get_cached_rows(batch_id: str) -> List[Dict[str, Any]]:
        return IngestionService._BATCH_CACHE.get(batch_id, [])

    @staticmethod
    def get_validated_rows(batch_id: str) -> List[Dict[str, Any]]:
        return IngestionService._VALIDATED_ROWS_CACHE.get(batch_id, [])

    @staticmethod
    def create_batch_from_file(
        db: Session,
        organization_id: str,
        user_id: Optional[str],
        filename: str,
        file_type: str,
        file_size: int,
        headers: List[str],
        raw_rows: List[Dict[str, Any]],
    ) -> ImportBatch:
        """Stores parsed upload as a pending ImportBatch and calculates initial preview."""
        # Auto-suggest default column mappings based on headers
        auto_mapping = IngestionService.suggest_column_mapping(headers)

        # Store top 10 rows for preview
        preview_rows = raw_rows[:10]

        batch = ImportBatch(
            organization_id=organization_id,
            created_by=user_id,
            filename=filename,
            file_type=file_type,
            file_size_bytes=file_size,
            status=ImportBatchStatus.PREVIEW,
            total_rows=len(raw_rows),
            column_mapping=auto_mapping,
            preview_data={"headers": headers, "rows": preview_rows, "raw_total_rows": len(raw_rows)},
        )
        db.add(batch)
        db.commit()
        db.refresh(batch)

        # Cache in memory
        IngestionService._BATCH_CACHE[batch.id] = raw_rows
        return batch

    @staticmethod
    def suggest_column_mapping(headers: List[str]) -> Dict[str, str]:
        """Heuristically suggests target fields based on uploaded header names."""
        mapping: Dict[str, str] = {}
        for h in headers:
            lower = h.lower().replace("_", " ").replace("-", " ")
            if "date" in lower or "period" in lower:
                mapping.setdefault("activity_date", h)
            elif "category" in lower or "type" in lower or "scope" in lower:
                mapping.setdefault("category", h)
            elif "quantity" in lower or "amount" in lower or "value" in lower or "volume" in lower or "kwh" in lower:
                mapping.setdefault("quantity", h)
            elif "unit" in lower or "uom" in lower:
                mapping.setdefault("unit", h)
            elif "supplier" in lower or "vendor" in lower or "source" in lower:
                mapping.setdefault("source_supplier", h)
            elif "facility" in lower or "site" in lower or "location" in lower or "department" in lower:
                mapping.setdefault("unit_name", h)
            elif "notes" in lower or "description" in lower or "comment" in lower:
                mapping.setdefault("notes", h)
        return mapping

    @staticmethod
    def validate_batch(
        db: Session,
        batch: ImportBatch,
        raw_rows: List[Dict[str, Any]],
        mapping: Dict[str, str],
        selected_unit_id: Optional[str] = None,
    ) -> Dict[str, Any]:
        """
        Validates raw rows against user-confirmed column mapping.
        Detects row-level errors and duplicate records.
        """
        date_col = mapping.get("activity_date")
        cat_col = mapping.get("category")
        qty_col = mapping.get("quantity")
        unit_col = mapping.get("unit")
        supplier_col = mapping.get("source_supplier")
        notes_col = mapping.get("notes")

        if not date_col or not cat_col or not qty_col or not unit_col:
            raise ValueError("Required column mappings missing: activity_date, category, quantity, unit.")

        errors: List[Dict[str, Any]] = []
        valid_rows: List[Dict[str, Any]] = []
        seen_in_batch = set()
        duplicate_count = 0

        # Query existing activity records for duplicate cross-check
        existing_records_query = select(
            ActivityRecord.category,
            ActivityRecord.activity_date,
            ActivityRecord.quantity,
            ActivityRecord.unit,
            ActivityRecord.source_supplier
        ).where(ActivityRecord.organization_id == batch.organization_id)
        existing_rows = db.execute(existing_records_query).all()
        existing_set = {
            (r[0], str(r[1]), round(float(r[2]), 4), str(r[3]).lower(), (r[4] or "").lower())
            for r in existing_rows
        }

        for row in raw_rows:
            row_num = row.get("_row_number", "?")
            row_errors = []

            # 1. Validate Date
            raw_date = row.get(date_col, "")
            parsed_date = parse_date_string(str(raw_date))
            if not parsed_date:
                row_errors.append({
                    "row": row_num,
                    "field": "activity_date",
                    "error": f"Invalid date format: '{raw_date}'. Expected YYYY-MM-DD or MM/DD/YYYY.",
                    "raw_value": str(raw_date)
                })

            # 2. Validate Category
            raw_cat = row.get(cat_col, "")
            resolved_cat = resolve_category(str(raw_cat))
            if not resolved_cat:
                row_errors.append({
                    "row": row_num,
                    "field": "category",
                    "error": f"Unrecognized category: '{raw_cat}'. Allowed: {', '.join(ActivityCategory.ALL)}.",
                    "raw_value": str(raw_cat)
                })

            # 3. Validate Quantity
            raw_qty = row.get(qty_col, "")
            clean_qty_str = str(raw_qty).replace(",", "").strip()
            parsed_qty = None
            try:
                parsed_qty = float(clean_qty_str)
                if parsed_qty <= 0:
                    row_errors.append({
                        "row": row_num,
                        "field": "quantity",
                        "error": "Quantity must be greater than zero.",
                        "raw_value": str(raw_qty)
                    })
            except (ValueError, TypeError):
                row_errors.append({
                    "row": row_num,
                    "field": "quantity",
                    "error": f"Non-numeric quantity: '{raw_qty}'.",
                    "raw_value": str(raw_qty)
                })

            # 4. Validate Unit
            raw_unit = str(row.get(unit_col, "")).strip()
            if not raw_unit:
                row_errors.append({
                    "row": row_num,
                    "field": "unit",
                    "error": "Unit cannot be empty.",
                    "raw_value": ""
                })

            raw_supplier = str(row.get(supplier_col, "")).strip() if supplier_col else None
            raw_notes = str(row.get(notes_col, "")).strip() if notes_col else None

            if row_errors:
                errors.extend(row_errors)
                continue

            # Check Duplicate
            sig = (
                resolved_cat,
                str(parsed_date),
                round(parsed_qty, 4),
                raw_unit.lower(),
                (raw_supplier or "").lower()
            )
            is_dup = False
            if sig in seen_in_batch or sig in existing_set:
                is_dup = True
                duplicate_count += 1
            else:
                seen_in_batch.add(sig)

            norm_qty, norm_unit = normalize_activity_quantity(parsed_qty, raw_unit)
            valid_rows.append({
                "row_number": row_num,
                "category": resolved_cat,
                "activity_date": str(parsed_date),
                "quantity": parsed_qty,
                "unit": raw_unit,
                "normalized_quantity": norm_qty,
                "normalized_unit": norm_unit,
                "source_supplier": raw_supplier,
                "notes": raw_notes,
                "is_duplicate": is_dup,
            })

        summary = {
            "total_rows": len(raw_rows),
            "valid_rows_count": len(valid_rows),
            "error_rows_count": len(set(e["row"] for e in errors)),
            "duplicate_rows_count": duplicate_count,
            "can_commit": len(valid_rows) > 0,
        }

        # Update batch record
        batch.column_mapping = mapping
        batch.total_rows = len(raw_rows)
        batch.valid_rows = len(valid_rows)
        batch.error_rows = len(set(e["row"] for e in errors))
        batch.duplicate_rows = duplicate_count
        batch.validation_errors = errors[:50]  # Store top 50 errors in DB
        batch.summary = summary
        IngestionService._VALIDATED_ROWS_CACHE[batch.id] = valid_rows
        db.commit()

        return {
            "summary": summary,
            "errors": errors,
            "valid_preview": valid_rows[:15],
            "duplicate_count": duplicate_count,
        }

    @staticmethod
    def commit_batch(
        db: Session,
        batch: ImportBatch,
        valid_rows: List[Dict[str, Any]],
        unit_id: Optional[str] = None,
        user_id: Optional[str] = None,
        auto_verify: bool = True,
    ) -> List[ActivityRecord]:
        """Atomically persists normalized activity records and updates batch status to COMMITTED."""
        if batch.status == ImportBatchStatus.COMMITTED:
            raise ValueError("This batch has already been committed.")

        created_records = []
        for r in valid_rows:
            parsed_date = parse_date_string(r["activity_date"])
            rec = ActivityRecord(
                organization_id=batch.organization_id,
                unit_id=unit_id,
                category=r["category"],
                activity_date=parsed_date,
                reporting_period=f"{parsed_date.year}-{parsed_date.month:02d}",
                quantity=r["quantity"],
                unit=r["unit"],
                normalized_quantity=r["normalized_quantity"],
                normalized_unit=r["normalized_unit"],
                source_supplier=r.get("source_supplier"),
                import_batch_id=batch.id,
                data_source=f"{batch.file_type}_IMPORT",
                review_status=ActivityReviewStatus.VERIFIED if auto_verify else ActivityReviewStatus.PENDING_REVIEW,
                notes=r.get("notes"),
                created_by=user_id or batch.created_by,
            )
            db.add(rec)
            created_records.append(rec)

        batch.status = ImportBatchStatus.COMMITTED
        batch.committed_at = datetime.now(timezone.utc)
        db.commit()
        return created_records

    @staticmethod
    def cancel_batch(db: Session, batch: ImportBatch) -> ImportBatch:
        """Cancels an uncommitted import batch."""
        if batch.status == ImportBatchStatus.COMMITTED:
            raise ValueError("Cannot cancel an already committed batch.")
        batch.status = ImportBatchStatus.CANCELLED
        db.commit()
        db.refresh(batch)
        return batch
