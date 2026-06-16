#!/usr/bin/env python
import argparse
import csv
from pathlib import Path

import duckdb


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run a SQL file against the local DuckDB database and optionally export CSV."
    )
    parser.add_argument(
        "--db",
        default="endeavor_tea_works.duckdb",
        help="Path to the DuckDB database file.",
    )
    parser.add_argument(
        "--sql-file",
        required=True,
        help="Path to a .sql file to execute.",
    )
    parser.add_argument(
        "--csv-out",
        help="Optional CSV output path.",
    )
    parser.add_argument(
        "--preview-rows",
        type=int,
        default=20,
        help="How many rows to print to stdout as a preview.",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    db_path = Path(args.db).resolve()
    sql_path = Path(args.sql_file).resolve()

    if not db_path.exists():
        raise FileNotFoundError(f"Database not found: {db_path}")
    if not sql_path.exists():
        raise FileNotFoundError(f"SQL file not found: {sql_path}")

    sql = sql_path.read_text(encoding="utf-8")

    with duckdb.connect(str(db_path), read_only=True) as conn:
        result = conn.execute(sql)
        rows = result.fetchall()
        columns = [desc[0] for desc in result.description]

    print(f"Rows returned: {len(rows)}")
    print("Columns:", ", ".join(columns))

    preview = rows[: args.preview_rows]
    for row in preview:
        print(row)

    if args.csv_out:
        csv_path = Path(args.csv_out).resolve()
        csv_path.parent.mkdir(parents=True, exist_ok=True)
        with csv_path.open("w", newline="", encoding="utf-8") as handle:
            writer = csv.writer(handle)
            writer.writerow(columns)
            writer.writerows(rows)
        print(f"CSV written to: {csv_path}")


if __name__ == "__main__":
    main()
