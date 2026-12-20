-- ============================================================================
-- CISCO DATA ANALYTICS ESSENTIALS — PART C: RELATIONAL SQL ANALYSIS
-- Dataset: Netflix Movies & TV Shows Catalog (Cleaned 8,800 Unique Titles)
-- ============================================================================
-- 1. CREATE AND START DATABASE
CREATE ucc_project;
USE ucc_project;

-- 2. TABLE CREATION (Normalized 3-Table Relational Schema)
-- Parent Table: Core title metadata (Primary Key: show_id)



CREATE TABLE titles (
    show_id VARCHAR(10) PRIMARY KEY,
    type VARCHAR(20) NOT NULL,
    title VARCHAR(255) NOT NULL,
    director VARCHAR(255),
    cast_members TEXT,
    date_added DATE,
    release_year INT NOT NULL,
    rating VARCHAR(20),
    duration VARCHAR(30),
    added_year INT,
    release_to_netflix_lag INT,
    duration_numeric INT,
    target_audience_tier VARCHAR(30),
    description TEXT
);

-- Child Table 1: Normalized production countries (1NF, Foreign Key: show_id)
CREATE TABLE title_countries (
    show_id VARCHAR(10) NOT NULL,
    country VARCHAR(100) NOT NULL,
    PRIMARY KEY (show_id, country),
    FOREIGN KEY (show_id) REFERENCES titles(show_id) ON DELETE CASCADE
);

-- Child Table 2: Normalized genres / categories (1NF, Foreign Key: show_id)
CREATE TABLE title_genres (
    show_id VARCHAR(10) NOT NULL,
    genre VARCHAR(100) NOT NULL,
    PRIMARY KEY (show_id, genre),
    FOREIGN KEY (show_id) REFERENCES titles(show_id) ON DELETE CASCADE
);



-- ============================================================================
-- 3. ANALYTICAL QUERIES ANSWERING RESEARCH QUESTIONS 1–4
-- ============================================================================

-- Query 1 (Catalog Shift Over Time — SELECT, WHERE, GROUP BY, ORDER BY)
SELECT
    added_year,
    type,
    COUNT(show_id) AS titles_added,
    ROUND(AVG(release_to_netflix_lag), 2) AS avg_lag_years
FROM titles
WHERE added_year IS NOT NULL
  AND added_year >= 2015
GROUP BY added_year, type
ORDER BY added_year ASC, type ASC;


-- Query 2 (Target Audience & Maturity Ratings — GROUP BY, HAVING, Aggregations)
SELECT
    target_audience_tier,
    rating,
    COUNT(show_id) AS title_count,
    ROUND(COUNT(show_id) * 100.0 / (SELECT COUNT(*) FROM titles), 2) AS pct_of_catalog,
    ROUND(AVG(release_year), 1) AS avg_release_year
FROM titles
GROUP BY target_audience_tier, rating
HAVING COUNT(show_id) >= 50
ORDER BY title_count DESC;


-- Query 3 (Multi-Table JOIN #1: Top Producing Countries & Movie-to-TV Ratio)
SELECT
    tc.country,
    COUNT(DISTINCT t.show_id) AS total_titles,
    SUM(CASE WHEN t.type = 'Movie' THEN 1 ELSE 0 END) AS movie_count,
    SUM(CASE WHEN t.type = 'TV Show' THEN 1 ELSE 0 END) AS tv_show_count,
    ROUND(SUM(CASE WHEN t.type = 'Movie' THEN 1.0 ELSE 0.0 END) / COUNT(DISTINCT t.show_id) * 100, 1) AS movie_share_pct
FROM title_countries tc
INNER JOIN titles t ON tc.show_id = t.show_id
WHERE tc.country <> 'Unknown'
GROUP BY tc.country
HAVING COUNT(DISTINCT t.show_id) >= 100
ORDER BY total_titles DESC
LIMIT 10;


-- Query 4 (Multi-Table JOIN #2: Genre Runtime & Season Benchmarks)
SELECT
    tg.genre,
    t.type,
    COUNT(t.show_id) AS title_count,
    ROUND(AVG(t.duration_numeric), 1) AS avg_duration_val,
    MIN(t.duration_numeric) AS min_duration_val,
    MAX(t.duration_numeric) AS max_duration_val
FROM title_genres tg
INNER JOIN titles t ON tg.show_id = t.show_id
GROUP BY tg.genre, t.type
HAVING COUNT(t.show_id) >= 200
ORDER BY t.type ASC, title_count DESC;


-- Query 5 (3-Table JOIN: Adult-Targeted International Content by Country & Genre)
SELECT
    tc.country,
    tg.genre,
    COUNT(DISTINCT t.show_id) AS adult_title_count,
    ROUND(AVG(t.release_to_netflix_lag), 2) AS avg_lag_years
FROM titles t
INNER JOIN title_countries tc ON t.show_id = tc.show_id
INNER JOIN title_genres tg ON t.show_id = tg.show_id
WHERE t.target_audience_tier = 'Adults (17+)'
  AND tc.country <> 'Unknown'
GROUP BY tc.country, tg.genre
HAVING COUNT(DISTINCT t.show_id) >= 100
ORDER BY adult_title_count DESC
LIMIT 10;


-- Query 6 (Oldest Licensed Catalog Titles with Long Release Lag — WHERE, ORDER BY)
SELECT
    show_id,
    title,
    type,
    release_year,
    added_year,
    release_to_netflix_lag,
    rating
FROM titles
WHERE release_to_netflix_lag IS NOT NULL
  AND type = 'Movie'
ORDER BY release_to_netflix_lag DESC, release_year ASC
LIMIT 10;

