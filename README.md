# Netflix Global Content Strategy & Catalog Analytics

**Tools Used:** Microsoft Excel, SQL (Relational Normalization & Querying), Tableau Public  
**Dataset:** Netflix Movies and TV Shows Catalog (`netflix_titles.csv` - 8,807 raw rows; 8,800 cleaned unique titles)  
**Interactive Tableau Dashboard:** https://public.tableau.com/views/UCCPROJECT/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link

---

## Part A - Problem Definition & Data Dictionary

### Business & Research Questions
1. **Catalog Shift:** How has Netflix’s content acquisition strategy shifted between Movies and TV Shows over time (`date_added` vs. `release_year`)?
2. **Global Production:** Which countries produce the highest volume of Netflix titles, and how does the Movie-to-TV Show ratio vary across top producing markets?
3. **Target Audience & Maturity Ratings:** What is the distribution of content maturity ratings (`TV-MA`, `TV-14`, `PG-13`, etc.), and how heavily does the catalog skew toward mature audiences?
4. **Content Lag & Runtime Benchmarks:** What is the average time lag between a title’s original `release_year` and its addition to Netflix, and how do movie runtimes and TV season counts differ across top genres?

### Data Dictionary
* **Source & Collection:** Publicly listed Netflix catalog metadata scraped up to September 25, 2021 (via Flixable / Kaggle Open Data; zero PII).
* **Relational Normalization:** Split from a flat file into three 1NF relational tables linked by `show_id`: `titles` (8,800 rows), `title_countries` (10,833 rows), and `title_genres` (19,304 rows).

| Column Name | Data Type | Key / Role | Description & Initial Data Quality Observations |
| :--- | :--- | :--- | :--- |
| `show_id` | Text | Primary Key | Unique identifier (`s1`–`s8807`). 0 nulls, 0 duplicates. |
| `type` | Categorical | Dimension | Format (`Movie` = 6,126 cleaned; `TV Show` = 2,674 cleaned). |
| `title` | Text | Attribute | Title name. Duplicate `(title, type)` entries removed during cleaning. |
| `director` | Text | Attribute | Director name(s). 2,634 raw nulls (29.9%) imputed as `Unknown`. |
| `cast` | Text | Attribute | Comma-separated actors. 825 raw nulls (9.4%) imputed as `Not Listed`. |
| `country` | Text | Multi-Value / FK | Production country/countries. 831 raw nulls (9.4%) imputed as `Unknown`. |
| `date_added` | Date | Dimension | Date added to Netflix (`YYYY-MM-DD`). 88 leading spaces trimmed; 10 nulls retained. |
| `release_year` | Integer | Metric / Dim | Original theatrical/broadcast release year (`1925–2021`). |
| `rating` | Categorical | Dimension | Maturity rating (`TV-MA`, `TV-14`, etc.). 3 misaligned duration strings fixed; 4 nulls set to `NR`. |
| `duration` | Alphanumeric | Metric (Raw) | Runtime (`min`) for Movies; season count (`Seasons`) for TV Shows. |
| `listed_in` | Text | Multi-Value / FK | Comma-separated genres normalized into `title_genres`. |
| `description` | Text | Attribute | Short plot synopsis. |

---

## Part B - Data Cleaning, Transformation & Statistics (Excel)

* **Deliverable File:** `netflix_cleaned_analytics.xlsx` (`Raw Data`, `Cleaned Data`, `Cleaning Log`, and `Descriptive Statistics` tabs)
* **Key Cleaning Actions:**
  1. Fixed column-shift error in 3 stand-up specials (`s5542`, `s5795`, `s5814`) where runtimes (`74 min`, `84 min`, `66 min`) appeared in `rating`.
  2. Removed duplicate `(title, type)` records and trimmed leading/trailing whitespace across 88 `date_added` strings.
  3. Standardized missing categorical metadata (`Unknown`, `Not Listed`, `NR`) and formatted dates to ISO `YYYY-MM-DD`.
* **4 Dynamic Calculated Columns:**
  * `Added_Year`: `=IF(ISBLANK(G2), "", YEAR(G2))`
  * `Release_to_Netflix_Lag`: `=IF(M2="", "", MAX(0, M2-H2))`
  * `Duration_Numeric`: `=VALUE(LEFT(J2, FIND(" ", J2)-1))`
  * `Target_Audience_Tier`: Nested `=IF(OR(...))` grouping 14 ratings into `Adults (17+)`, `Teens (13+)`, `Kids & Family`, and `Unrated/Other`.
* **Descriptive Statistics & Verified Outliers:**
  * **Movie Runtime:** Mean `99.58 min` | Median `98.00 min` | Mode `90.00 min` | Std Dev `28.29 min` | Min `3 min` (*Silent*, animated short) | Max `312 min` (*Black Mirror: Bandersnatch*, interactive film, $Z = +7.51$).
  * **TV Show Seasons:** Mean `1.76 seasons` | Median `1.00 season` | Mode `1.00 season` | Std Dev `1.58 seasons` | Min `1` | Max `17 seasons` (*Grey's Anatomy*, $Z = +9.63$).
  * **Release-to-Netflix Lag:** Mean `4.69 years` | Median `1.00 year` | Mode `0.00 years` | Max `93 years` (*Pioneers: First Women Filmmakers*, 1925 archival anthology added in 2018).

### Step-by-Step Manual Cleaning Guide

### 1. Duplicate the Raw Sheet
- Right-click **Raw Data** → **Move or Copy** → check **Create a copy** → rename it **Cleaned Data**.

### 2. Fix the Misaligned `rating` / `duration` Bug (3 Rows)
- Turn on **Data → Filter** (`Ctrl + Shift + L`).
- Filter `rating` (Column I) by typing `min` in the search box (`66 min`, `74 min`, `84 min`).
- Copy those three values into their blank `duration` cells (Column J: rows `s5542`, `s5795`, `s5814`), then replace those three `rating` cells with `NR`. Clear the filter.

### 3. Remove Duplicate Titles (3 Rows)
- Select the entire table → go to **Data → Remove Duplicates**.
- Click **Unselect All**, check only `title` and `type`, and click **OK** (removes 3 duplicate entries: `15-Aug`, `22-Jul`, `Feb-09`, leaving 8,804 rows).

### 4. Trim Leading/Trailing Spaces (88 Rows in `date_added`)
- Insert a temporary helper column next to `date_added` (Column G) and enter `=TRIM(G2)`.
- Fill down to row `8804`, copy the helper column, **Paste Values** (`Ctrl + Shift + V`) back over Column G, and delete the helper column.

### 5. Standardize Missing Categorical Values
- Filter each column for `(Blanks)` and fill down standardized labels:
  - `director` (Col D) → `Unknown`
  - `cast` (Col E) → `Not Listed`
  - `country` (Col F) → `Unknown`
  - `rating` (Col I) → `NR`
- Leave the 10 blank `date_added` cells empty so date formulas handle them cleanly.

### 6. Format `date_added` as Dates
- Select Column G → press `Ctrl + 1` → choose **Date** (`YYYY-MM-DD`). *(If any text dates remain unparsed, run **Data → Text to Columns → Finish** on Column G.)*

### 7. Add the 4 Dynamic Calculated Columns (Columns M–P)
- **Col M (`Added_Year`):** `=IF(ISBLANK(G2), "", YEAR(G2))`
- **Col N (`Release_to_Netflix_Lag`):** `=IF(M2="", "", MAX(0, M2-H2))`
- **Col O (`Duration_Numeric`):** `=VALUE(LEFT(J2, FIND(" ", J2)-1))`
- **Col P (`Target_Audience_Tier`):** `=IF(OR(I2="TV-MA", I2="R", I2="NC-17"), "Adults (17+)", IF(OR(I2="TV-14", I2="PG-13"), "Teens (13+)", IF(OR(I2="TV-PG", I2="PG", I2="TV-G", I2="G", I2="TV-Y7", I2="TV-Y7-FV", I2="TV-Y"), "Kids & Family", "Unrated/Other")))`

---

## Part C - Relational Querying (SQL)

* **Deliverable Files:** `create_database_tables.sql`, `titles.csv`, `title_countries.csv`, `title_genres.csv`
* **Schema Architecture:** Normalized 1NF schema enforcing `PRIMARY KEY (show_id)` on `titles` and composite primary/foreign keys (`FOREIGN KEY (show_id) REFERENCES titles(show_id)`) on `title_countries` and `title_genres`.
* **Analytical Highlights:**
  * **Catalog Growth & Lag (`GROUP BY`, `ORDER BY`):** Annual additions peaked in 2019 (`1,422` Movies, `590` TV Shows). Between 2018 and 2021, TV Show release lag averaged `1.77–2.13 years`, whereas Movie lag climbed from `0.41 years` (2015) to `7.70 years` (2021).
  * **Country Production Split (`INNER JOIN`, `HAVING`):** United States (`3,688` titles; `74.6%` Movies), India (`1,045` titles; `92.0%` Movies), and the UK (`806` titles; `66.3%` Movies) lead total volume, while South Korea (`26.4%` Movies / `73.6%` TV) and Japan (`37.4%` Movies / `62.6%` TV) specialize in serialized television.
  * **3-Table Join (`titles` + `title_countries` + `title_genres`):** U.S. `Dramas` (`495` titles; `6.12 yrs` avg lag) and `Independent Movies` (`316` titles; `4.37 yrs` avg lag) lead `Adults (17+)` catalog volume, followed internationally by India `International Movies` (`215` titles; `3.90 yrs` avg lag).

##### Query 1: Catalog Shift Over Time (SELECT, WHERE, GROUP BY, ORDER BY)
  <img src="query%201.png" alt="Query 1" width="700" />

##### Query 2: Target Audience & Maturity Ratings (GROUP BY, HAVING, Aggregations)
  <img src="query%202.png" alt="Query 2" width="700" />
  
##### Query 3 (Multi-Table JOIN #1): Top 10 Producing Countries & Movie-to-TV Share  
  <img src="query%203.png" alt="Query 3" width="700" />

##### Query 4 (Multi-Table JOIN #2): Top Genres & Duration Benchmarks (HAVING COUNT >= 200)
  <img src="query%204.png" alt="Query 4" width="700" />
  
#####Query 5 (3-Table JOIN): Adult-Targeted (17+) Content by Country & Genre  
  <img src="query%205.png" alt="Query 5" width="700" />
  
##### Query 6 (Oldest Licensed Catalog Titles with Long Release Lag - WHERE, ORDER BY) 
  <img src="query%206.png" alt="Query 6" width="700" />



---

## Part D - Interactive Dashboard & Executive Summary

* **Live Dashboard:** https://public.tableau.com/views/UCCPROJECT/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link
* **Dashboard Architecture:** Combines **4 chart types** (KPI BAN Cards, Multi-Line Addition Trend, Choropleth Global Footprint Map, and Stacked Horizontal Audience-by-Genre Bar Chart) with **3 global interactive filters** (`Type`, `Target Audience Tier`, `Added Year`) plus cross-filtering on Country and Genre.
* *(Attach high-resolution dashboard screenshot `dashboard_overview.png` here)*

### Top 3 Findings & Actionable Recommendations
1. **Fresh Originals Drive TV Growth While Library Licensing Backfills Movies:** TV Shows maintain a median `0-year` release lag (`2.30 yrs` mean), while Movie lag expanded to `7.70 years` by 2021. **Recommendation:** Reallocate licensing spend from aging back-catalog films toward recent theatrical-window releases and original features in top-performing genres (`Dramas`, `Comedies`, `Documentaries`).
2. **Regional Production Splits Between Film Hubs and Serialized TV Powerhouses:** India (`92.0%` Movies) and the U.S. (`74.6%` Movies) skew heavily toward film, whereas South Korea (`73.6%` TV) and Japan (`62.6%` TV) anchor serialized TV. **Recommendation:** Expand multi-season commissioning in South Korea and Japan-and replicate serialized production models in India-to raise international series longevity above `1.4 seasons`.
3. **Mature Content Dominates Recent Expansion:** `Adults (17+)` titles represent `45.5%` (`4,005` titles) of the catalog (`TV-MA` alone accounts for `36.4%`). **Recommendation:** Balance mature catalog saturation with targeted `PG-13 / TV-14` (`30.1%`) and `Kids & Family` (`23.4%`) tentpole franchises to strengthen multi-user household retention.

---

## Part E - Data Ethics & Bias Audit

While this dataset contains zero Personally Identifiable Information (PII) and relies on publicly available catalog metadata, it carries sampling bias, regional underrepresentation, and collection limitations that can distort strategic conclusions if misinterpreted. First, the catalog reflects a static **September 25, 2021** snapshot scraped from a U.S.-centric storefront view, introducing **regional availability bias** because Netflix licenses titles per territory-overrepresenting **United States** productions (**3,688 titles**, or **36.9%** of valid country tags) while undercounting regional catalogs across Africa, Latin America, the Middle East, and Southeast Asia. Second, structural missingness in the raw data-most notably **29.9%** missing `director` credits (2,634 rows, disproportionately affecting TV series) and **9.4%** missing `country` (831 rows) and `cast` (825 rows) records-can skew creator and geographic representation metrics toward Western studio productions. Third, because this dataset measures **catalog supply (title counts)** rather than **subscriber demand (viewership hours, completion rates, or revenue)**, treating high title volume in categories like Adults or Movies as direct proof of audience preference risks flawed commissioning decisions, algorithmic underinvestment in underrepresented demographics, and distorted cultural trend reporting.
