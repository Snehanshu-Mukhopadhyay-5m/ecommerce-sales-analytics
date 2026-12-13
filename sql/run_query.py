import sys
from pathlib import Path
import duckdb

DB_PATH = Path("data/olist.duckdb")


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit("Usage: python sql/run_query.py <path_to_sql_file> [output_csv]")

    sql_path = Path(sys.argv[1])
    query = sql_path.read_text(encoding="utf-8")

    con = duckdb.connect(str(DB_PATH), read_only=True)
    try:
        rel = con.sql(query)
        rel.show(max_rows=50)
        if len(sys.argv) == 3:
            out_path = Path(sys.argv[2])
            out_path.parent.mkdir(parents=True, exist_ok=True)
            rel.write_csv(str(out_path))
            print(f"Saved output to {out_path}")
    finally:
        con.close()


if __name__ == "__main__":
    main()