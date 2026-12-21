# Part 3 — Visualization, EDA & Business Thinking

## Overview
Performs exploratory data analysis, distribution/outlier diagnostics, correlation mapping, funnel analysis, right-censoring-controlled retention curves, weekly cohort tracking, and an executive Content Strategy Briefing on the synthetic TrendPulse dataset (seed `42`).

> **Data Honesty Note:** This dataset is synthetic (seed `42`) and includes only videos that already reached Trending (survivorship bias). Never report these findings as real YouTube facts.

## Files & Saved Charts
- `part3_visualization_eda.ipynb` — Executed EDA & visualization notebook.
- `charts/` — 6 Matplotlib/Seaborn `.png` figures + 2 interactive Plotly `.html` charts:
  1. `01_views_likes_distributions.png` — Log10 views & likes distributions by country.
  2. `02_category_performance_bar.png` — Category trending volume vs. median views.
  3. `03_correlation_heatmap.png` — 5×5 Pearson correlation matrix (`views <-> likes r = +0.9209`, `views <-> comment_count r = +0.9155`).
  4. `04_unique_video_funnel.png` — 4-stage unique-video breakout funnel (`15,059 -> 7,529 -> 1,506 -> 1,475`).
  5. `05_trending_retention_curve.png` — Day 1/2/3/5/7 retention curves by country and category (right-censoring controlled: `13,906` uncensored videos with `>= 7` observable days).
  6. `06_weekly_cohort_lifespan.png` — Weekly first-trending cohort volume vs. Day-3 retention (`40.1%–45.1%`).
  7. `07_plotly_category_country_bubble.html` — Interactive log-log Category × Country bubble chart.
  8. `08_plotly_daily_views_trend.html` — Interactive multi-country daily trending views time-series with range slider.
- `data/` — Self-contained raw CSV files.
- `requirements.txt` — `numpy`, `pandas`, `matplotlib`, `seaborn`, `plotly`.

## Key Numerical Findings
- **Strong Right Skew & Outliers:** `views` mean = `1,179,665.2` vs. median = `318,389.0` (skew = `27.96`, `5,079` IQR outliers = `11.04%`); `likes` mean = `45,838.7` vs. median = `10,204.0` (skew = `44.52`, `5,263` IQR outliers = `11.44%`). Outliers are **kept** because viral hits are the core business phenomenon.
- **Funnel Bottleneck:** Breaking from above-median peak views (`263,545`) into the 90th percentile (`1,628,287`) is the steepest relative drop-off (`80.0%` drop); `97.9%` of top-decile videos subsequently clear `1,000+` comments.
- **Right-Censored Retention:** `GB` leads (`70.1%` Day-2, `50.5%` Day-3, `27.3%` Day-5, `15.3%` Day-7), ahead of `US` (`65.9%`, `44.8%`, `21.2%`, `11.7%`) and `IN` (`58.0%`, `35.8%`, `14.6%`, `6.1%`). `Music` (`66.7%` Day-3, `31.2%` Day-7) vastly outlasts `News & Politics` (`16.5%` Day-3, `1.1%` Day-7).

## How to Run
```bash
pip install -r requirements.txt
jupyter notebook part3_visualization_eda.ipynb
```
