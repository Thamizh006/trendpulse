# Part 1 — Python Foundations & Data Structures

## Overview
Demonstrates core-Python data engineering on the synthetic TrendPulse dataset (`USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, `categories.csv`, seed `42`). Per project rules, Pandas is used **only** for `pd.read_csv()` and `df.to_dict("records")`; all cleaning, parsing, aggregation, and classification logic runs in pure Python.

> **Data Honesty Note:** This dataset is synthetic (seed `42`). Results reflect the synthetic generator only and not real YouTube statistics.

## Files
- `part1_python_foundations.ipynb` — Fully executed top-to-bottom Colab/Jupyter notebook.
- `data/` — Self-contained copies of `USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, `categories.csv`.
- `requirements.txt` — Minimal Python dependency (`pandas>=2.0.0`).

## Key Results & Verification
- **Raw -> Clean Records:** `46,230` raw rows -> `46,000` cleaned records (`230` exact `(country, video_id, trending_date)` duplicates skipped).
- **Per-Field Parse/Missing Audit:** `likes` missing = `12`, `comment_count` missing = `36`, `description` blank = `1,624`, date parse errors = `0`. Missing numeric engagement counts are imputed to `0` so valid view counts and trending-day spans are preserved.
- **Cross-Border Sets:** `US` (`5,068` unique videos), `GB` (`4,113`), `IN` (`5,878`); `US ∩ GB = 134`, `US ∩ IN = 120`, `GB ∩ IN = 126`, `US ∩ GB ∩ IN = 20`.
- **Rule-Based Classification (`classify_video`):** Handles `views <= 0`, `ratings_disabled`, `likes + dislikes == 0`, and `video_error_or_removed` explicitly, verified against a 4-case Markdown hand-trace.
- **Refactored Helper:** Replaced repeated per-country dictionary counting/sorting loops with `top_entities(records, key_field, top_n=10, country=None)`.

## How to Run
```bash
pip install -r requirements.txt
jupyter notebook part1_python_foundations.ipynb
```
