# TrendPulse: What's Actually Trending Right Now

An end-to-end media-analytics mini project investigating what drives daily trending video reach, engagement, and multi-day longevity across three markets (`US`, `GB`, and `IN`), using core Python, NumPy, Pandas, Matplotlib/Seaborn, Plotly, ANSI SQL, and Excel.

## Important Data Honesty Note (Synthetic Dataset)
All CSV files in this repository (`USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, `categories.csv`) are **synthetic data** supplied by the program team (generated with fixed random seed `42`), modelled on the schema and real-world messiness of the public Kaggle Trending YouTube Video Statistics dataset. **Every number, chart, and strategic recommendation in this repository describes this synthetic dataset only — never real-world YouTube performance.**

## Repository Structure (4 Self-Contained Parts)
Each folder is independently runnable with its own `data/` directory, `requirements.txt`, and `README.md`:

- **[Part 1 — Python Foundations & Data Structures](part1_python_foundations/README.md)** (`part1_python_foundations/`)
  Core-Python ingestion (Pandas used strictly for `pd.read_csv()` and `df.to_dict("records")`), `try/except` cleaning audit, `list`/`tuple`/`set`/`dict`/nested-`dict` structures, scope demo, `title_features()`, rule-based `classify_video()` with edge-case hand-trace, and refactoring.
- **[Part 2 — NumPy & Pandas Data Wrangling](part2_numpy_pandas/README.md)** (`part2_numpy_pandas/`)
  Loop-free NumPy engagement scoring, `(75 × 3)` `(days × countries)` matrix reshaping and broadcasting, Pandas deduplication (`230` duplicates removed -> `46,000` clean rows), missing-value handling, `merge()` with `categories.csv`, publishing-time analysis, and trending lifespan metrics.
- **[Part 3 — Visualization, EDA & Business Thinking](part3_visualization_eda/README.md)** (`part3_visualization_eda/`)
  Skewness & IQR outlier analysis, 6 Matplotlib/Seaborn PNG charts + 2 interactive Plotly HTML charts, correlation heatmap with causation caveat, 4-stage unique-video funnel, right-censoring-controlled retention curves, weekly cohort analysis, and a 5–8 sentence Content Strategy Briefing.
- **[Part 4 — SQL & Spreadsheet Analysis](part4_sql_spreadsheet/README.md)** (`part4_sql_spreadsheet/`)
  Three cleaned relational tables (`categories.csv`, `videos.csv`, `trending_records.csv`), MySQL/SQLite DDL (`schema.sql`), 10 analytical queries (`queries.sql` including `INNER`, `LEFT`, and `RIGHT JOIN`), interactive Excel workbook (`trendpulse_briefing.xlsx` with `VLOOKUP`, `AVERAGEIFS` pivot summary, Named Ranges, AutoFilter, and top-10% conditional formatting), and exact SQL-vs-Spreadsheet cross-check.

## Headline Findings (Synthetic Dataset)
- **Dataset Scale:** `46,230` raw rows -> `46,000` cleaned trending-day records (`15,059` unique country-video pairs; `14,699` globally unique videos; `20` videos trended in all 3 countries).
- **Category Reach vs. Volume:** `Entertainment` (`12,270` rows) leads in slot volume, while `Music` (`10,310` rows) leads overwhelmingly in reach (`916,655` median views; `3,190,950` average views) and multi-day retention (`66.7%` Day-3, `31.2%` Day-7).
- **Regional Churn:** After controlling for right-censoring (`13,906` uncensored videos with `>= 7` observable days), `GB` retains trending videos longest (`50.5%` Day-3, `15.3%` Day-7), followed by `US` (`44.8%` Day-3, `11.7%` Day-7), while `IN` refreshes fastest (`35.8%` Day-3, `6.1%` Day-7).
