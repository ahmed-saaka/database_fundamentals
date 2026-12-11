import csv
import json
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent
CSV_FILE = PROJECT_DIR / "data" / "class_bookings.csv"
SQL_FILE = PROJECT_DIR / "sql" / "03_import_raw_data.sql"

BATCH_ID = "AKOMA_INITIAL_IMPORT"
SOURCE_FILE = "class_bookings.csv"


def sql_text_literal(value: str) -> str:
    """Return a safely quoted PostgreSQL text literal."""
    return "'" + value.replace("'", "''") + "'"


if not CSV_FILE.exists():
    raise FileNotFoundError(f"CSV file not found: {CSV_FILE}")

SQL_FILE.parent.mkdir(parents=True, exist_ok=True)

rows = []

with CSV_FILE.open("r", encoding="utf-8-sig", newline="") as file:
    reader = csv.DictReader(file)

    if not reader.fieldnames:
        raise ValueError("The CSV file has no header.")

    required_columns = {
        "booking_id",
        "member_name",
        "member_email",
        "member_phone",
        "current_plan",
        "class_name",
        "trainer",
        "class_capacity",
        "class_datetime",
        "member_notes",
    }
    missing_columns = required_columns.difference(reader.fieldnames)

    if missing_columns:
        missing = ", ".join(sorted(missing_columns))
        raise ValueError(f"CSV is missing required columns: {missing}")

    for row_number, row in enumerate(reader, start=1):
        raw_json = json.dumps(row, ensure_ascii=False)
        # Hex-encode UTF-8 bytes so CSV text is never interpolated
        # into a SQL string literal.
        raw_json_hex = raw_json.encode("utf-8").hex()
        rows.append((row_number, raw_json_hex))

if not rows:
    raise ValueError("No booking records were found.")

values = ",\\n".join(
    "    ({batch}, {source}, {row_number}, "
    "convert_from(decode('{payload}', 'hex'), 'UTF8')::jsonb)".format(
        batch=sql_text_literal(BATCH_ID),
        source=sql_text_literal(SOURCE_FILE),
        row_number=row_number,
        payload=payload,
    )
    for row_number, payload in rows
)

sql = f"""-- Akoma Fitness Studio: raw booking import
-- Generated from data/class_bookings.csv
-- Records found: {len(rows)}

BEGIN;

INSERT INTO import_booking_raw (
    batch_id,
    source_file,
    source_row_number,
    raw_data
)
VALUES
{values}
ON CONFLICT (batch_id, source_file, source_row_number)
DO NOTHING;

COMMIT;
"""

SQL_FILE.write_text(sql, encoding="utf-8")

print(f"CSV records found: {len(rows)}")
print(f"SQL file generated: {SQL_FILE}")
