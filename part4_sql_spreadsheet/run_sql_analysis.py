import os
import sqlite3
import pandas as pd

def build_sqlite_db(data_dir="data"):
    """Load the 3 cleaned CSVs into an in-memory SQLite DB with PK & FK enforcement."""
    conn = sqlite3.connect(":memory:")
    conn.execute("PRAGMA foreign_keys = ON;")

    conn.executescript("""
    CREATE TABLE categories (
        category_id   INTEGER PRIMARY KEY,
        category_name TEXT NOT NULL
    );
    CREATE TABLE videos (
        video_id      TEXT PRIMARY KEY,
        title         TEXT NOT NULL,
        channel_title TEXT NOT NULL,
        category_id   INTEGER NOT NULL REFERENCES categories(category_id),
        publish_time  TEXT NOT NULL
    );
    CREATE TABLE trending_records (
        record_id              INTEGER PRIMARY KEY,
        country                TEXT NOT NULL,
        video_id               TEXT NOT NULL REFERENCES videos(video_id),
        category_id            INTEGER NOT NULL REFERENCES categories(category_id),
        trending_date          TEXT NOT NULL,
        views                  INTEGER NOT NULL,
        likes                  INTEGER NOT NULL,
        dislikes               INTEGER NOT NULL,
        comment_count          INTEGER NOT NULL,
        days_to_trend          INTEGER NOT NULL,
        comments_disabled      INTEGER NOT NULL,
        ratings_disabled       INTEGER NOT NULL,
        video_error_or_removed INTEGER NOT NULL,
        UNIQUE(country, video_id, trending_date)
    );
    """)

    for tbl in ["categories", "videos", "trending_records"]:
        df = pd.read_csv(os.path.join(data_dir, f"{tbl}.csv"))
        df.to_sql(tbl, conn, if_exists="append", index=False)

    fk_errors = conn.execute("PRAGMA foreign_key_check;").fetchall()
    assert len(fk_errors) == 0, f"Foreign key violations found: {fk_errors}"
    return conn

def load_queries(sql_path="queries.sql"):
    """Parse named query blocks from queries.sql."""
    blocks = []
    cur_name, cur_lines = None, []
    with open(sql_path, "r", encoding="utf-8") as f:
        for line in f:
            if line.startswith("-- Q") and ":" in line:
                if cur_name and cur_lines:
                    blocks.append((cur_name, "".join(cur_lines).strip()))
                cur_name = line.strip().lstrip("- ").strip()
                cur_lines = []
            elif not line.strip().startswith("--"):
                cur_lines.append(line)
        if cur_name and cur_lines:
            blocks.append((cur_name, "".join(cur_lines).strip()))
    return blocks

def run_all(data_dir="data", sql_path="queries.sql"):
    conn = build_sqlite_db(data_dir)
    results = {}
    for name, sql in load_queries(sql_path):
        df = pd.read_sql_query(sql, conn)
        results[name] = df
    conn.close()
    return results

if __name__ == "__main__":
    res = run_all()
    for name, df in res.items():
        print(f"\n=== {name} ===")
        print(df.to_string(index=False))
