# Part 4 — SQL & Spreadsheet Analysis

## Overview
Designs a normalized 3-table relational schema (`categories`, `videos`, `trending_records`), executes 10 portable ANSI SQL queries (MySQL 8+ and SQLite 3.39+ compatible), builds an interactive Excel workbook (`trendpulse_briefing.xlsx`), and cross-checks exact figures between SQL and Excel formulas.

> **Data Honesty Note:** All tables derive from the synthetic TrendPulse dataset (seed `42`). Findings apply only to this dataset, not real YouTube.

## Files
- `data/categories.csv` (`17` rows) — Category lookup table (`PK: category_id`).
- `data/videos.csv` (`14,699` rows) — Unique video metadata (`PK: video_id`, `FK: category_id -> categories`).
- `data/trending_records.csv` (`46,000` rows) — Cleaned daily trending snapshots (`PK: record_id`, `UNIQUE(country, video_id, trending_date)`, `FK: video_id`, `FK: category_id`).
- `schema.sql` — MySQL-compatible `CREATE DATABASE`, `CREATE TABLE` with PK/FK constraints, `LOAD DATA LOCAL INFILE` statements, and `SELECT COUNT(*)` verification.
- `queries.sql` — 10 analytical SQL queries covering `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`, `DISTINCT`, aliases, `GROUP BY` + `HAVING`, `INNER JOIN`, `LEFT JOIN`, and `RIGHT JOIN`.
- `run_sql_analysis.py` & `part4_sql_analysis.ipynb` — Reproducible SQLite runner (with `PRAGMA foreign_keys = ON`) and executed verification notebook.
- `trendpulse_briefing.xlsx` — Multi-sheet Excel briefing workbook.
- `requirements.txt` — `pandas>=2.0.0`, `openpyxl>=3.1.0`.

---

## Spreadsheet Workbook Documentation (`trendpulse_briefing.xlsx`)

The workbook contains four linked sheets fulfilling all spreadsheet requirements (a)–(f):

- **(a) Dynamic Pivot Summary (`Pivot_Summary` sheet):** Cross-tabulates **Average Views** and **Record Counts** by `category_name` × `country` (`US`, `GB`, `IN`, `Overall`) using live `AVERAGEIFS` and `COUNTIFS` formulas (e.g. `=IFERROR(AVERAGEIFS(AllViews,AllCategories,A4,AllCountries,"US"),0)` and `=COUNTIFS(AllCategories,A4,AllCountries,"US")`), plus a Grand Total / Overall Average footer row.
- **(b) Category Lookup & `VLOOKUP` (`Categories_Lookup` + `Records` Column D):** `Categories_Lookup` stores the 17-row `categories.csv` mapping (`$A$2:$B$18`). Every row of `Records` populates `category_name` dynamically via `=VLOOKUP(C2,Categories_Lookup!$A$2:$B$18,2,FALSE)`.
- **(c) Headline Formulas (`Dashboard_KPIs` sheet):** Uses `COUNTA`, `SUM`, `AVERAGE`, `COUNTIF`, and `PERCENTILE.INC` formulas:
  - Total Records: `=COUNTA(AllCountries)` -> `46,000`
  - Total Views: `=SUM(AllViews)`
  - Average Views: `=AVERAGE(AllViews)`
  - Country counts: `=COUNTIF(AllCountries,"US")`, `=COUNTIF(AllCountries,"GB")`, `=COUNTIF(AllCountries,"IN")`
  - Music count: `=COUNTIF(AllCategories,"Music")`
  - Mega-hits (`>= 1M` views): `=COUNTIF(AllViews,">=1000000")`
  - 90th Percentile Cutoff: `=PERCENTILE.INC(AllViews,0.9)`
- **(d) Filters & Sorting (`Records` sheet):** All `46,000` records are pre-sorted by `views` descending, with the header row frozen (`A2`) and Excel AutoFilter enabled across `A1:M46001`.
- **(e) Conditional Formatting (`Records` Column I — `views`):** A `CellIsRule` (`>= Dashboard_KPIs!$B$12`, the live 90th percentile of views) highlights the **top 10% of views** in light green fill (`#C6EFCE`) with bold dark green text (`#006100`).
- **(f) Named Ranges Used in Formulas:** Four workbook-scoped Named Ranges are defined and referenced throughout `Dashboard_KPIs` and `Pivot_Summary`:
  - `AllCountries` = `Records!$B$2:$B$46001`
  - `AllCategories` = `Records!$D$2:$D$46001`
  - `AllViews` = `Records!$I$2:$I$46001`
  - `AllLikes` = `Records!$J$2:$J$46001`

---

## SQL vs. Spreadsheet Cross-Check

All four headline benchmarks reconcile exactly between SQL (`Q10`) and the Excel workbook formulas (`Dashboard_KPIs` rows 17–20):

| Metric | SQL Result (`Q10`) | Spreadsheet Formula | Verified Value | Status |
|---|---:|---|---:|---|
| Total Records | `46,000` | `=COUNTA(AllCountries)` | `46,000` | **EXACT MATCH** |
| US Record Count | `16,000` | `=COUNTIF(AllCountries,"US")` | `16,000` | **EXACT MATCH** |
| GB Average Views | `1,584,041.32` | `=AVERAGEIF(AllCountries,"GB",AllViews)` | `1,584,041.32` | **EXACT MATCH** |
| Music Average Views | `3,190,950.48` | `=AVERAGEIF(AllCategories,"Music",AllViews)` | `3,190,950.48` | **EXACT MATCH** |

---

## SQL Queries & Verified Outputs (`queries.sql`)

### Q1_top10_us_records: Top 10 Highest-View US Trending Records (SELECT, WHERE, ORDER BY, LIMIT, Aliases)
**Why / Join Rationale:** Ranks the highest-view individual daily trending snapshots in the US using WHERE filtering, aliases, ORDER BY DESC, and LIMIT 10.

```sql
SELECT
    r.country,
    r.trending_date,
    v.title AS video_title,
    v.channel_title,
    r.views AS daily_views,
    r.likes AS daily_likes
FROM trending_records AS r
INNER JOIN videos AS v ON r.video_id = v.video_id
WHERE r.country = 'US'
ORDER BY r.views DESC
LIMIT 10;
```

**Output:**
```text
country trending_date                           video_title          channel_title  daily_views  daily_likes
     US    2018-01-11 Lena Ortiz - Guitar (Official Video)!      PerfectTutorial78    129229245      5964932
     US    2018-01-06  Rook & Vale - Football (Lyric Video) SurprisingHighlights41    119711498      6795138
     US    2018-01-10 Lena Ortiz - Guitar (Official Video)!      PerfectTutorial78    109129467      5037172
     US    2017-12-18    Sunny Park - Cats (Official Video)    ShockingInterview30     97553795      3371264
     US    2018-01-05  Rook & Vale - Football (Lyric Video) SurprisingHighlights41     97342335      5525406
     US    2018-01-09 Lena Ortiz - Guitar (Official Video)!      PerfectTutorial78     90679797      4185576
     US    2017-12-17    Sunny Park - Cats (Official Video)    ShockingInterview30     83611280      2889439
     US    2017-12-11  Sunny Park - Minecraft (Lyric Video)      ShockingMystery18     82623566      4064707
     US    2018-01-04  Rook & Vale - Football (Lyric Video) SurprisingHighlights41     80368655      4561935
     US    2018-01-08 Lena Ortiz - Guitar (Official Video)!      PerfectTutorial78     70261074      3243094
```
### Q2_distinct_categories_per_country: Distinct Active Categories per Country (DISTINCT, GROUP BY)
**Why / Join Rationale:** Counts how many distinct categories appear on each country's trending list to verify regional category coverage.

```sql
SELECT
    country,
    COUNT(DISTINCT category_id) AS active_categories,
    COUNT(DISTINCT video_id) AS unique_videos,
    COUNT(*) AS total_records
FROM trending_records
GROUP BY country
ORDER BY country;
```

**Output:**
```text
country  active_categories  unique_videos  total_records
     GB                 14           4113          15000
     IN                 14           5878          15000
     US                 14           5068          16000
```
### Q3_high_volume_categories_having: High-Volume, High-Reach Categories (GROUP BY + HAVING)
**Why / Join Rationale:** Identifies categories with at least 1,000 trending records AND average views exceeding 500,000 using GROUP BY and HAVING.

```sql
SELECT
    c.category_name,
    COUNT(*) AS record_count,
    ROUND(AVG(r.views), 1) AS avg_views,
    ROUND(AVG(r.likes), 1) AS avg_likes
FROM trending_records AS r
INNER JOIN categories AS c ON r.category_id = c.category_id
GROUP BY c.category_name
HAVING COUNT(*) >= 1000 AND AVG(r.views) > 500000
ORDER BY avg_views DESC;
```

**Output:**
```text
   category_name  record_count  avg_views  avg_likes
           Music         10310  3190950.5   134940.3
   Entertainment         12270   901025.6    28932.2
          Comedy          3258   603475.7    28692.0
Film & Animation          2297   577974.0    17191.4
  People & Blogs          3804   551234.1    19835.4
          Gaming          2057   509664.9    20747.3
```
### Q4_inner_join_category_performance: Category Performance Ranking (INNER JOIN)
**Why / Join Rationale:** INNER JOIN is used here because we want to rank only categories that actually have trending records, matching each record to its human-readable category_name without padding zero-activity categories.

```sql
SELECT
    c.category_name,
    COUNT(*) AS total_records,
    COUNT(DISTINCT r.video_id) AS unique_videos,
    ROUND(AVG(r.views), 1) AS avg_views,
    MAX(r.views) AS max_views
FROM trending_records AS r
INNER JOIN categories AS c ON r.category_id = c.category_id
GROUP BY c.category_name
ORDER BY avg_views DESC;
```

**Output:**
```text
       category_name  total_records  unique_videos  avg_views  max_views
               Music          10310           1883  3190950.5  360760164
       Entertainment          12270           3387   901025.6  101560749
              Comedy           3258           1129   603475.7   21559815
    Film & Animation           2297            829   577974.0   60717690
      People & Blogs           3804           1331   551234.1   35321213
              Gaming           2057            767   509664.9   10125988
              Sports           1921            797   374978.2   35372564
           Education           1645            654   362716.3   16821972
Science & Technology           1562            660   356350.4    5497517
      Pets & Animals            913            395   349748.6    4154338
       Howto & Style           1825            743   299684.8    5193320
     News & Politics           2422           1381   283794.7    5247268
    Autos & Vehicles           1007            415   279692.7    3514424
     Travel & Events            709            328   229117.7    2859342
```
### Q5_left_join_unused_categories: Unused Categories Audit (LEFT JOIN)
**Why / Join Rationale:** LEFT JOIN from categories (left) to trending_records (right) is required because an INNER JOIN would silently hide lookup categories that never trended; keeping unmatched left rows exposes all 3 zero-activity categories (Nonprofits & Activism, Movies, Shows).

```sql
SELECT
    c.category_id,
    c.category_name,
    COUNT(r.record_id) AS trending_records
FROM categories AS c
LEFT JOIN trending_records AS r ON c.category_id = r.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(r.record_id) = 0
ORDER BY c.category_id;
```

**Output:**
```text
 category_id         category_name  trending_records
          29 Nonprofits & Activism                 0
          30                Movies                 0
          43                 Shows                 0
```
### Q6_right_join_all_categories: Full Category Coverage Check from Fact Side (RIGHT JOIN)
**Why / Join Rationale:** RIGHT JOIN from trending_records (left) to categories (right) preserves every category in the right-hand lookup table even when zero records exist in trending_records, providing a symmetric audit of all 17 lookup categories.

```sql
SELECT
    c.category_id,
    c.category_name,
    COUNT(r.record_id) AS trending_records,
    COALESCE(ROUND(AVG(r.views), 1), 0) AS avg_views
FROM trending_records AS r
RIGHT JOIN categories AS c ON r.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY trending_records ASC, c.category_id ASC
LIMIT 8;
```

**Output:**
```text
 category_id         category_name  trending_records  avg_views
          29 Nonprofits & Activism                 0        0.0
          30                Movies                 0        0.0
          43                 Shows                 0        0.0
          19       Travel & Events               709   229117.7
          15        Pets & Animals               913   349748.6
           2      Autos & Vehicles              1007   279692.7
          28  Science & Technology              1562   356350.4
          27             Education              1645   362716.3
```
### Q7_three_table_longest_lifespan: Top 10 Longest-Trending Videos (3-Table INNER JOIN)
**Why / Join Rationale:** Joins trending_records, videos, and categories to measure each video's multi-day trending lifespan and peak views within a country.

```sql
SELECT
    r.country,
    r.video_id,
    v.title,
    c.category_name,
    COUNT(DISTINCT r.trending_date) AS lifespan_days,
    MAX(r.views) AS peak_views
FROM trending_records AS r
INNER JOIN videos AS v ON r.video_id = v.video_id
INNER JOIN categories AS c ON r.category_id = c.category_id
GROUP BY r.country, r.video_id, v.title, c.category_name
ORDER BY lifespan_days DESC, peak_views DESC
LIMIT 10;
```

**Output:**
```text
country    video_id                                     title    category_name  lifespan_days  peak_views
     GB RdqSDDng84n               Lena Ortiz - Monsoon (Live)            Music             25   360760164
     GB lxWhyKE6Ifz Echo District - Football (Official Video)            Music             25   119760535
     US Nc1MUQvmyWO        Sunny Park - Cats (Official Video)            Music             25    97553795
     GB NqokCmZykzK            Anya Lux - Paris (Lyric Video)            Music             25    97513776
     GB dIbJkzpClRM                Sunny Park - Robots (Live)            Music             25    60754408
     GB cz0dTlZWwSk                   Final Cars Speech WATCH Film & Animation             25    60717690
     US BsTMdCTYs7P                  Surprising Guitar Update    Entertainment             25    54982508
     GB Hh9b0BBsne0             Kairo - Phones (Lyric Video)!            Music             25    43802674
     GB EZaG9_2Yi1u                   KAIRO - FESTIVAL (LIVE)            Music             25    38242672
     GB DYLzrqG-SrK                  Official Football Update    Entertainment             25    26603358
```
### Q8_top_channels_having: Most Frequent Trending Channels (GROUP BY + HAVING)
**Why / Join Rationale:** Finds channels that appeared at least 100 times on Trending across the three regions, ordered by total trending appearances.

```sql
SELECT
    v.channel_title,
    COUNT(*) AS trending_appearances,
    COUNT(DISTINCT r.video_id) AS unique_videos,
    ROUND(AVG(r.views), 1) AS avg_views
FROM trending_records AS r
INNER JOIN videos AS v ON r.video_id = v.video_id
GROUP BY v.channel_title
HAVING COUNT(*) >= 100
ORDER BY trending_appearances DESC
LIMIT 10;
```

**Output:**
```text
       channel_title  trending_appearances  unique_videos  avg_views
    QuietChallenge75                  2451            466  2313245.1
    OfficialReview41                  1577            457   863241.9
  UltimateUnboxing65                  1428            524   674749.0
    InsaneReaction46                  1226            321   908257.0
Brand NewChallenge45                  1172            302  1013722.4
      CrazyTrailer91                  1012            283   978029.7
      FinalTrailer17                   904            161  2265873.9
    UltimateSpeech20                   766            292   587870.3
     WildHighlights7                   682            245   578436.2
   Brand NewSecret51                   681            188   669833.4
```
### Q9_cross_border_hits_all3: Global Cross-Border Hits Trending in All 3 Countries (GROUP BY + HAVING COUNT(DISTINCT))
**Why / Join Rationale:** Identifies videos that trended in all three markets (US, GB, and IN), ranked by maximum observed views.

```sql
SELECT
    r.video_id,
    v.title,
    c.category_name,
    COUNT(DISTINCT r.country) AS countries_trended,
    MAX(r.views) AS peak_views
FROM trending_records AS r
INNER JOIN videos AS v ON r.video_id = v.video_id
INNER JOIN categories AS c ON r.category_id = c.category_id
GROUP BY r.video_id, v.title, c.category_name
HAVING COUNT(DISTINCT r.country) = 3
ORDER BY peak_views DESC
LIMIT 10;
```

**Output:**
```text
   video_id                                title    category_name  countries_trended  peak_views
yO1Cf0iTCEq     KAIRO - CRICKET (OFFICIAL VIDEO)            Music                  3     1354615
wlTtrRmh3c6                     Wild Paris Prank           Comedy                  3     1151191
ycJSQdzzjJH           Perfect Robots Finale MUST           Sports                  3      569881
HizrcajVcGb   Official Cricket Trailer EXCLUSIVE           Sports                  3      551025
0B3bCL2UO2y               SHOCKING WINTER FINALE   People & Blogs                  3      528439
_sQkkW5b-t_            Incredible Robots Mystery    Entertainment                  3      396258
A-U6P8eTT7f           Incredible Election Secret    Entertainment                  3      358451
_gHvOU3z7un                 Epic Election Speech   Pets & Animals                  3      285404
gqe8LutdEdS                Official Cars Secret! Film & Animation                  3      251686
2i0BT5fDj1C Brand New Bangalore Challenge LEAKED   People & Blogs                  3      227586
```
### Q10_crosscheck_sql_vs_excel: SQL vs. Spreadsheet Cross-Check Benchmarks
**Why / Join Rationale:** Computes exact headline metrics (total records, country counts, Music avg views, GB avg views) used to cross-check the Excel workbook formulas.

```sql
SELECT
    'Total Records' AS metric,
    CAST(COUNT(*) AS REAL) AS value
FROM trending_records
UNION ALL
SELECT 'US Record Count', CAST(SUM(CASE WHEN country = 'US' THEN 1 ELSE 0 END) AS REAL) FROM trending_records
UNION ALL
SELECT 'GB Average Views', ROUND(AVG(CASE WHEN country = 'GB' THEN views END), 2) FROM trending_records
UNION ALL
SELECT 'Music Average Views', ROUND(AVG(r.views), 2)
FROM trending_records AS r
INNER JOIN categories AS c ON r.category_id = c.category_id
WHERE c.category_name = 'Music';
```

**Output:**
```text
             metric      value
      Total Records   46000.00
    US Record Count   16000.00
   GB Average Views 1584041.32
Music Average Views 3190950.48
```


## How to Run
```bash
pip install -r requirements.txt
python run_sql_analysis.py
```
