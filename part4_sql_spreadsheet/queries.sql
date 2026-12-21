-- TrendPulse Analytical SQL Queries (ANSI SQL: MySQL 8+ & SQLite 3.39+)

-- ============================================================
-- Q1_top10_us_records: Top 10 Highest-View US Trending Records (SELECT, WHERE, ORDER BY, LIMIT, Aliases)
-- Rationale: Ranks the highest-view individual daily trending snapshots in the US using WHERE filtering, aliases, ORDER BY DESC, and LIMIT 10.
-- ============================================================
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

-- ============================================================
-- Q2_distinct_categories_per_country: Distinct Active Categories per Country (DISTINCT, GROUP BY)
-- Rationale: Counts how many distinct categories appear on each country's trending list to verify regional category coverage.
-- ============================================================
SELECT
    country,
    COUNT(DISTINCT category_id) AS active_categories,
    COUNT(DISTINCT video_id) AS unique_videos,
    COUNT(*) AS total_records
FROM trending_records
GROUP BY country
ORDER BY country;

-- ============================================================
-- Q3_high_volume_categories_having: High-Volume, High-Reach Categories (GROUP BY + HAVING)
-- Rationale: Identifies categories with at least 1,000 trending records AND average views exceeding 500,000 using GROUP BY and HAVING.
-- ============================================================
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

-- ============================================================
-- Q4_inner_join_category_performance: Category Performance Ranking (INNER JOIN)
-- Rationale: INNER JOIN is used here because we want to rank only categories that actually have trending records, matching each record to its human-readable category_name without padding zero-activity categories.
-- ============================================================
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

-- ============================================================
-- Q5_left_join_unused_categories: Unused Categories Audit (LEFT JOIN)
-- Rationale: LEFT JOIN from categories (left) to trending_records (right) is required because an INNER JOIN would silently hide lookup categories that never trended; keeping unmatched left rows exposes all 3 zero-activity categories (Nonprofits & Activism, Movies, Shows).
-- ============================================================
SELECT
    c.category_id,
    c.category_name,
    COUNT(r.record_id) AS trending_records
FROM categories AS c
LEFT JOIN trending_records AS r ON c.category_id = r.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(r.record_id) = 0
ORDER BY c.category_id;

-- ============================================================
-- Q6_right_join_all_categories: Full Category Coverage Check from Fact Side (RIGHT JOIN)
-- Rationale: RIGHT JOIN from trending_records (left) to categories (right) preserves every category in the right-hand lookup table even when zero records exist in trending_records, providing a symmetric audit of all 17 lookup categories.
-- ============================================================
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

-- ============================================================
-- Q7_three_table_longest_lifespan: Top 10 Longest-Trending Videos (3-Table INNER JOIN)
-- Rationale: Joins trending_records, videos, and categories to measure each video's multi-day trending lifespan and peak views within a country.
-- ============================================================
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

-- ============================================================
-- Q8_top_channels_having: Most Frequent Trending Channels (GROUP BY + HAVING)
-- Rationale: Finds channels that appeared at least 100 times on Trending across the three regions, ordered by total trending appearances.
-- ============================================================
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

-- ============================================================
-- Q9_cross_border_hits_all3: Global Cross-Border Hits Trending in All 3 Countries (GROUP BY + HAVING COUNT(DISTINCT))
-- Rationale: Identifies videos that trended in all three markets (US, GB, and IN), ranked by maximum observed views.
-- ============================================================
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

-- ============================================================
-- Q10_crosscheck_sql_vs_excel: SQL vs. Spreadsheet Cross-Check Benchmarks
-- Rationale: Computes exact headline metrics (total records, country counts, Music avg views, GB avg views) used to cross-check the Excel workbook formulas.
-- ============================================================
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

