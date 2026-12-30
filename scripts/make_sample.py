"""Write a small, consistent sample of the raw FEC tables to data/sample/ for CI."""
import duckdb

con = duckdb.connect("fec.duckdb", read_only=True)
opts = "(DELIMITER '|', HEADER false)"

con.sql("""
    CREATE TEMP TABLE s_contrib AS
    SELECT * EXCLUDE (loaded_at) FROM raw.contributions
    USING SAMPLE 2000 ROWS (reservoir, 42)
""")
con.sql("""
    CREATE TEMP TABLE s_cmte AS
    SELECT * EXCLUDE (loaded_at) FROM raw.committees
    WHERE CMTE_ID IN (SELECT CMTE_ID FROM s_contrib)
""")
con.sql("""
    CREATE TEMP TABLE s_cand AS
    SELECT * EXCLUDE (loaded_at) FROM raw.candidates
    WHERE CAND_ID IN (SELECT CAND_ID FROM s_cmte)
""")

con.sql(f"COPY s_contrib TO 'data/sample/itcont.txt' {opts}")
con.sql(f"COPY s_cmte    TO 'data/sample/cm.txt' {opts}")
con.sql(f"COPY s_cand    TO 'data/sample/cn.txt' {opts}")
print("Sample written to data/sample/")