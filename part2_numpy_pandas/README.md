# Part 2 — NumPy & Pandas Data Wrangling

## Overview
Builds loop-free NumPy engagement metrics, `(75 × 3)` matrix broadcasting summaries, and a complete Pandas cleaning, merging, timing, and lifespan wrangling pipeline on the synthetic TrendPulse dataset (seed `42`).

> **Data Honesty Note:** This dataset is synthetic (seed `42`). Findings apply only to this dataset, not real YouTube.

## Files
- `part2_numpy_pandas.ipynb` — Executed notebook covering all NumPy and Pandas tasks.
- `data/` — Self-contained copies of `USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, `categories.csv`.
- `requirements.txt` — `numpy>=1.24.0`, `pandas>=2.0.0`.

## Highlights & Data-Quality Decisions
- **Deduplication & Missing Values:** Removed `230` exact `(country, video_id, trending_date)` duplicate snapshots (`46,230 -> 46,000` rows); imputed `12` missing `likes` (`0.026%`) and `36` missing `comment_count` (`0.078%`) to `0` (`int64`), and `1,624` blank `description`s (`3.513%`) to `""`.
- **Loop-Free Engagement Score:** `0.40 * norm_views + 0.35 * norm_likes + 0.25 * norm_comments` with safe `np.where` division guarding disabled ratings/comments, plus `np.log1p(views)` and a top-10% boolean mask (`4,600` rows).
- **Reshape & Broadcasting:** Aligned on the **75 shared calendar days** (`2017-11-14` to `2018-01-27`, since `US` covers 80 days while `GB`/`IN` cover 75), reshaped to `(75, 3)`, and broadcast daily regional share and relative-to-country-mean ratios without loops.
- **Category Merge Verification:** `left` merge with `categories.csv` preserved all `46,000` rows (`0` rows lost, `0` unmapped categories).
- **Lifespan & Channel Merge:** Computed `days_to_trend`, unique-day trending lifespan per `(country, video_id)`, category-level average lifespan, and merged per-channel aggregates back onto per-video summaries alongside a `pd.concat()` comparison.

## How to Run
```bash
pip install -r requirements.txt
jupyter notebook part2_numpy_pandas.ipynb
```
