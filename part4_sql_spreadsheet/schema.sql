-- TrendPulse Relational Schema (MySQL 8+ / Portable ANSI SQL)
-- Dataset: Synthetic Trending YouTube Video Statistics (seed 42)
-- Run from part4_sql_spreadsheet/ after placing cleaned CSVs in data/

CREATE DATABASE IF NOT EXISTS trendpulse;
USE trendpulse;

DROP TABLE IF EXISTS trending_records;
DROP TABLE IF EXISTS videos;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id   INT          NOT NULL,
    category_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (category_id)
);

CREATE TABLE videos (
    video_id      VARCHAR(32)  NOT NULL,
    title         VARCHAR(300) NOT NULL,
    channel_title VARCHAR(200) NOT NULL,
    category_id   INT          NOT NULL,
    publish_time  DATETIME     NOT NULL,
    PRIMARY KEY (video_id),
    CONSTRAINT fk_videos_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE trending_records (
    record_id              INT         NOT NULL,
    country                CHAR(2)     NOT NULL,
    video_id               VARCHAR(32) NOT NULL,
    category_id            INT         NOT NULL,
    trending_date          DATE        NOT NULL,
    views                  BIGINT      NOT NULL,
    likes                  BIGINT      NOT NULL,
    dislikes               BIGINT      NOT NULL,
    comment_count          BIGINT      NOT NULL,
    days_to_trend          INT         NOT NULL,
    comments_disabled      TINYINT(1)  NOT NULL,
    ratings_disabled       TINYINT(1)  NOT NULL,
    video_error_or_removed TINYINT(1)  NOT NULL,
    PRIMARY KEY (record_id),
    UNIQUE KEY uq_country_video_date (country, video_id, trending_date),
    CONSTRAINT fk_records_video
        FOREIGN KEY (video_id) REFERENCES videos(video_id),
    CONSTRAINT fk_records_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- MySQL CSV Load Statements (enable local_infile=1 in MySQL Workbench if running directly):
-- LOAD DATA LOCAL INFILE 'data/categories.csv'
-- INTO TABLE categories FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
--
-- LOAD DATA LOCAL INFILE 'data/videos.csv'
-- INTO TABLE videos FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
--
-- LOAD DATA LOCAL INFILE 'data/trending_records.csv'
-- INTO TABLE trending_records FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- Verification Row Counts:
SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL
SELECT 'videos', COUNT(*) FROM videos
UNION ALL
SELECT 'trending_records', COUNT(*) FROM trending_records;
