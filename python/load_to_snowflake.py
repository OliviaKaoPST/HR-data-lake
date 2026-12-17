"""Load generated CSVs into Snowflake RAW tables.

Credentials come from environment variables — never commit them:
  SNOWFLAKE_ACCOUNT, SNOWFLAKE_USER, SNOWFLAKE_PASSWORD,
  SNOWFLAKE_WAREHOUSE (default HR_WH), SNOWFLAKE_DATABASE (default HR_DATALAKE)

Install: pip install snowflake-connector-python pandas
Run generate_synthetic_hr_data.py first.
"""
import os
from pathlib import Path

import pandas as pd
import snowflake.connector
from snowflake.connector.pandas_tools import write_pandas

DATA = Path(__file__).resolve().parent.parent / "data"
TABLES = {
    "employees.csv": "RAW_EMPLOYEES",
    "compensation.csv": "RAW_COMPENSATION",
    "requisitions.csv": "RAW_REQUISITIONS",
    "applications.csv": "RAW_APPLICATIONS",
}


def main() -> None:
    conn = snowflake.connector.connect(
        account=os.environ["SNOWFLAKE_ACCOUNT"],
        user=os.environ["SNOWFLAKE_USER"],
        password=os.environ["SNOWFLAKE_PASSWORD"],
        warehouse=os.environ.get("SNOWFLAKE_WAREHOUSE", "HR_WH"),
        database=os.environ.get("SNOWFLAKE_DATABASE", "HR_DATALAKE"),
        schema="RAW",
    )
    for filename, table in TABLES.items():
        df = pd.read_csv(DATA / filename)
        df.columns = [c.upper() for c in df.columns]
        success, _, nrows, _ = write_pandas(conn, df, table, auto_create_table=False)
        print(f"{filename} -> RAW.{table}: {nrows} rows, success={success}")
    conn.close()


if __name__ == "__main__":
    main()
