"""File Parser Service for CSV and XLSX files using standard Python libraries."""

import csv
import io
import re
import zipfile
import xml.etree.ElementTree as ET
from typing import List, Dict, Any, Tuple

MAX_FILE_SIZE_BYTES = 10 * 1024 * 1024  # 10 MB


def parse_csv_content(content_bytes: bytes) -> Tuple[List[str], List[Dict[str, Any]]]:
    """Parses raw CSV bytes and returns (headers, rows)."""
    # Detect encoding
    decoded_text = None
    for encoding in ("utf-8-sig", "utf-8", "latin-1", "cp1252"):
        try:
            decoded_text = content_bytes.decode(encoding)
            break
        except UnicodeDecodeError:
            continue

    if decoded_text is None:
        raise ValueError("Unable to decode CSV file. Please ensure standard UTF-8 encoding.")

    # Detect delimiter
    sample = decoded_text[:4096]
    delimiter = ","
    if "\t" in sample and sample.count("\t") > sample.count(","):
        delimiter = "\t"
    elif ";" in sample and sample.count(";") > sample.count(","):
        delimiter = ";"

    reader = csv.reader(io.StringIO(decoded_text), delimiter=delimiter)
    raw_rows = [row for row in reader if any(cell.strip() for cell in row)]
    if not raw_rows:
        return [], []

    headers = [h.strip() for h in raw_rows[0]]
    rows = []
    for row_idx, row in enumerate(raw_rows[1:], start=2):
        row_dict = {"_row_number": row_idx}
        for col_idx, header in enumerate(headers):
            val = row[col_idx].strip() if col_idx < len(row) else ""
            row_dict[header] = val
        rows.append(row_dict)

    return headers, rows


def _col_letter_to_index(col_letter: str) -> int:
    """Converts Excel column letter (e.g. 'A', 'B', 'AA') to 0-based index."""
    result = 0
    for char in col_letter:
        result = result * 26 + (ord(char.upper()) - ord('A') + 1)
    return result - 1


def parse_xlsx_content(content_bytes: bytes) -> Tuple[List[str], List[Dict[str, Any]]]:
    """
    Parses XLSX bytes using standard library zipfile and XML parser.
    Zero external dependencies required.
    """
    try:
        archive = zipfile.ZipFile(io.BytesIO(content_bytes))
    except zipfile.BadZipFile:
        raise ValueError("Invalid Excel (.xlsx) file archive.")

    # 1. Parse shared strings table if present
    shared_strings = []
    if "xl/sharedStrings.xml" in archive.namelist():
        ss_root = ET.fromstring(archive.read("xl/sharedStrings.xml"))
        ns = {"ns": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}
        for si in ss_root.findall(".//ns:si", ns):
            # Text can be in <t> or inside rich text runs <r><t>
            text_nodes = si.findall(".//ns:t", ns)
            text_val = "".join([t.text or "" for t in text_nodes])
            shared_strings.append(text_val)

    # 2. Locate first sheet
    sheet_files = [f for f in archive.namelist() if f.startswith("xl/worksheets/sheet") and f.endswith(".xml")]
    if not sheet_files:
        raise ValueError("No worksheet found in Excel file.")
    sheet_file = sorted(sheet_files)[0]

    sheet_root = ET.fromstring(archive.read(sheet_file))
    ns = {"ns": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}

    sheet_data = sheet_root.find("ns:sheetData", ns)
    if sheet_data is None:
        return [], []

    raw_grid: List[List[str]] = []
    max_col = 0

    for row_node in sheet_data.findall("ns:row", ns):
        row_cells: Dict[int, str] = {}
        for c in row_node.findall("ns:c", ns):
            cell_ref = c.get("r", "")
            cell_type = c.get("t", "")
            val_node = c.find("ns:v", ns)
            val = val_node.text if val_node is not None else ""

            if cell_type == "s" and val.isdigit():
                # Shared string lookup
                idx = int(val)
                val = shared_strings[idx] if idx < len(shared_strings) else val
            elif cell_type == "inlineStr":
                t_node = c.find(".//ns:t", ns)
                if t_node is not None and t_node.text:
                    val = t_node.text

            # Extract column letter from cell_ref e.g. "C4" -> "C"
            match = re.match(r"([A-Z]+)(\d+)", cell_ref)
            if match:
                col_idx = _col_letter_to_index(match.group(1))
            else:
                col_idx = len(row_cells)

            row_cells[col_idx] = (val or "").strip()
            if col_idx > max_col:
                max_col = col_idx

        if row_cells:
            # Flatten to ordered list
            row_list = [row_cells.get(i, "") for i in range(max_col + 1)]
            raw_grid.append(row_list)

    if not raw_grid:
        return [], []

    # First non-empty row as headers
    header_row_idx = 0
    for idx, r in enumerate(raw_grid):
        if any(r):
            header_row_idx = idx
            break

    headers = [h.strip() for h in raw_grid[header_row_idx] if h.strip()]
    rows = []

    for row_idx, r in enumerate(raw_grid[header_row_idx + 1:], start=header_row_idx + 2):
        if not any(cell.strip() for cell in r):
            continue
        row_dict = {"_row_number": row_idx}
        for col_idx, header in enumerate(headers):
            val = r[col_idx].strip() if col_idx < len(r) else ""
            row_dict[header] = val
        rows.append(row_dict)

    return headers, rows


def parse_tabular_file(filename: str, content_bytes: bytes) -> Tuple[List[str], List[Dict[str, Any]], str]:
    """
    Validates file extension and size, then parses tabular contents.
    Returns (headers, rows, file_type).
    """
    if len(content_bytes) > MAX_FILE_SIZE_BYTES:
        raise ValueError(f"File size exceeds maximum allowed limit of {MAX_FILE_SIZE_BYTES // (1024 * 1024)} MB.")

    lower_name = filename.lower()
    if lower_name.endswith(".csv"):
        headers, rows = parse_csv_content(content_bytes)
        return headers, rows, "CSV"
    elif lower_name.endswith(".xlsx"):
        headers, rows = parse_xlsx_content(content_bytes)
        return headers, rows, "XLSX"
    else:
        raise ValueError("Unsupported file format. Please upload a .csv or .xlsx file.")
