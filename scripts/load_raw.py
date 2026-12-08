"""Load raw FEC bulk files (pipe-delimited, no headers) into DuckDB's `raw` schema.

Usage:
    python scripts/load_raw.py  # full data, Maryland donors
    python scripts/load_raw.py --state VA
    python scripts/load_raw.py --data-dir data/sample  # small CI sample
"""
import argparse
import duckdb

CANDIDATE_COLS = [
    "CAND_ID", "CAND_NAME", "CAND_PTY_AFFILIATION", "CAND_ELECTION_YR", "CAND_OFFICE_ST",
    "CAND_OFFICE", "CAND_OFFICE_DISTRICT", "CAND_ICI", "CAND_STATUS", "CAND_PCC",
    "CAND_ST1", "CAND_ST2", "CAND_CITY", "CAND_ST", "CAND_ZIP",
]
COMMITTEE_COLS = [
    "CMTE_ID", "CMTE_NM", "TRES_NM", "CMTE_ST1", "CMTE_ST2", "CMTE_CITY", "CMTE_ST",
    "CMTE_ZIP", "CMTE_DSGN", "CMTE_TP", "CMTE_PTY_AFFILIATION", "CMTE_FILING_FREQ",
    "ORG_TP", "CONNECTED_ORG_NM", "CAND_ID",
]
CONTRIBUTION_COLS = [
    "CMTE_ID", "AMNDT_IND", "RPT_TP", "TRANSACTION_PGI", "IMAGE_NUM", "TRANSACTION_TP",
    "ENTITY_TP", "NAME", "CITY", "STATE", "ZIP_CODE", "EMPLOYER", "OCCUPATION",
    "TRANSACTION_DT", "TRANSACTION_AMT", "OTHER_ID", "TRAN_ID", "FILE_NUM",
    "MEMO_CD", "MEMO_TEXT", "SUB_ID",
]

def load(con, table, path, cols, where=""):
    con.sql(f"""
        CREATE OR REPLACE TABLE raw.{table} AS
        SELECT *, current_timestamp AS loaded_at
        FROM read_csv('{path}', delim='|', header=false, quote='',
                      names={cols}, all_varchar=true,
                      encoding='utf-8', ignore_errors=true)
        {where}
    """)
    rows = con.sql(f"SELECT count(*) FROM raw.{table}").fetchall()[0][0]
    print(f"raw.{table}: {rows:,} rows")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--data-dir", default="data/raw")
    parser.add_argument("--db", default="fec.duckdb")
    parser.add_argument("--state", default="MD", help="Keep contributions from donors in this state")
    args = parser.parse_args()

    state = args.state.upper()
    assert len(state) == 2 and state.isalpha(), "state must be a 2-letter code"

    con = duckdb.connect(args.db)
    con.sql("CREATE SCHEMA IF NOT EXISTS raw")
    load(con, "candidates", f"{args.data_dir}/cn.txt", CANDIDATE_COLS)
    load(con, "committees", f"{args.data_dir}/cm.txt", COMMITTEE_COLS)
    load(con, "contributions", f"{args.data_dir}/itcont.txt", CONTRIBUTION_COLS,
         where=f"WHERE STATE = '{state}'")
    con.close()


if __name__ == "__main__":
    main()