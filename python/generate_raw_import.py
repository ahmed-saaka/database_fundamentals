
import csv
import json
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent
CSV_FILE = PROJECT_DIR / "data" / "class_bookings.csv"
SQL_FILE = PROJECT_DIR / "sql" / "03_import_raw_data.sql"

BATCH_ID = "AKOMA_INITIAL_IMPORT"
SOURCE_FILE = "class_bookings.csv"

if not CSV_FILE.exists():
    raise FileNotFoundError(f"CSV file not found: {CSV_FILE}")

SQL_FILE.parent.mkdir(parents=True, exist_ok=True)

statements = []

with CSV_FILE.open("r", encoding="utf-8-sig", newline="") as file:
    reader = csv.DictReader(file)

    if not reader.fieldnames:
        raise ValueError("The CSV file has no header.")

    for row_number, row in enumerate(reader, start=1):
        raw_json = json.dumps(row, ensure_ascii=False)
        safe_json = raw_json.replace("'", "''")

        statements.append(
            f"""(
                '{BATCH_ID}',
                '{SOURCE_FILE}',
                {row_number},
                '{safe_json}'::jsonb
            )"""
        )

if not statements:
    raise ValueError("No booking records were found.")

sql = f"""-- Akoma Fitness Studio: raw booking import
-- Generated from data/class_bookings.csv
-- Records found: {len(statements)}

BEGIN;

INSERT INTO import_booking_raw (
    batch_id,
    source_file,
    source_row_number,
    raw_data
)
VALUES
{",\n".join(statements)}
ON CONFLICT (batch_id, source_file, source_row_number)
DO NOTHING;

COMMIT;
"""

SQL_FILE.write_text(sql, encoding="utf-8")

print(f"CSV records found: {len(statements)}")
print(f"SQL file generated: {SQL_FILE}")
