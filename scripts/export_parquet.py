"""Export the DuckDB raw tables to Parquet, one folder per table, for loading into Snowflake."""
import os
import duckdb

con = duckdb.connect("fec.duckdb", read_only=True)
for table in ["candidates", "committees", "contributions"]:
    os.makedirs(f"data/export/{table}", exist_ok=True)
    con.sql(f"""
        COPY (
            SELECT * EXCLUDE (loaded_at), CAST(loaded_at AS TIMESTAMP) AS LOADED_AT
            FROM raw.{table}
        ) TO 'data/export/{table}/{table}.parquet' (FORMAT PARQUET)
    """)
    print(f"exported {table}")