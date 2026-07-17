# 92 Years of the World Cup: A Data Story (1930–2022)

An end-to-end data analytics project covering 92 years of FIFA World Cup history — built with PostgreSQL for data engineering and Power BI for visualization.

![Dashboard Preview](Screenshots/dashboard_page1.png)

## Overview

This project transforms a messy, real-world historical dataset (44 raw columns, inconsistent encoding, corrupted delimiters, and embedded multi-value text fields) into a clean, queryable analytics model, then visualizes it through an interactive two-page Power BI dashboard.

**Live areas of the dashboard:**
- **Page 1 — Historical Overview:** KPI summary, goals-per-year trend, era-based tactical evolution, all-time team win leaderboard, and goals-by-tournament-stage breakdown
- **Page 2 — Top Scorers & Goal Analysis:** All-time top scorer and assist leaderboards, goal-timing distribution across match minutes, goal-type breakdown (regular/penalty/own goal), and an own-goals leaderboard

## Tech Stack

- **PostgreSQL 18** — data warehousing, cleaning, and transformation
- **Power BI Desktop** — data modeling, DAX measures, and dashboard visualization
- **DAX** — custom measures for cross-table filtering, home/away aggregation, and dynamic rankings

## Architecture

The project follows a **Bronze/Silver layered pattern**:

- **Bronze (staging):** `matches_raw` — a 44-column raw ingestion table, all `TEXT` typed, acting as a quarantine zone to bypass strict type-checking during load
- **Silver (semantic views):** a chain of SQL views that progressively clean, cast, and enrich the data without duplicating storage:
  - `vw_cleansed_matches` — type casting, null handling, computed match winner
  - `vw_matches_with_era` — adds football-era classification (Formative, Total Football, Catenaccio, Globalization, Modern High-Press)
  - `vw_goal_events_raw` / `vw_goal_events` — parses embedded multi-value goal-scorer text fields into individual player-level rows
  - `vw_penalty_owngoal_events` — parses penalty and own-goal fields (separate source columns) into the same event structure
  - `vw_all_goal_events` — unions all goal event types into one master table, with corrected player name encoding
  - `vw_stage_summary` — consolidates duplicate/inconsistent tournament-stage labels into a clean, ordered hierarchy

## Data Cleaning Challenges Solved

Real-world sports data is messier than it looks. This project involved diagnosing and fixing several genuine data quality issues:

1. **Character encoding corruption (mojibake):** international player names were garbled during initial ingestion (e.g., `MarÃ­a` instead of `María`); fixed via UTF-8 re-encoding and a targeted character-mapping cleanup pass.
2. **Delimiter collision:** free-text fields (venue, notes) contained embedded commas that broke CSV parsing; an earlier blanket comma-to-hyphen fix had an unintended side effect — it also corrupted the separator between multiple goal-scorer events in the same match, requiring a more precise regex-based re-parse.
3. **Stoppage-time minute parsing:** naive digit-extraction turned `45+1` (45th minute, 1 added) into `451`; fixed with a regex that captures only the leading digit sequence.
4. **Fragmented goal data:** goals were split across three separate source structures (regular goal text fields, penalty fields, own-goal fields) with different formats; unified into a single consistent event-level table via targeted parsing and UNION logic.
5. **Validation:** cross-checked parsed goal-event counts (2,718) against the match-level total_match_goals aggregate (2,720) — a 99.9% reconciliation, with the small residual gap documented as a known limitation.

## Key Insights

- Goals per match declined sharply from the 1930s–50s (4.16 avg) through the 1970s–2000s, stabilizing around 2.5–2.6 in the modern era — reflecting football's shift toward more organized defensive structures.
- Knockout-stage matches, particularly Finals (avg 4.11 goals) and Semi-finals (3.47), consistently produce more goals than earlier group-stage fixtures.
- Goal-scoring shows a sharp spike in second-half stoppage time, consistent with known late-game attacking patterns.
- Brazil leads all nations in total World Cup wins (63), well ahead of Argentina (47) and Italy (45).

## Known Limitations

- The "home_team"/"away_team" fields reflect fixture listing order, not confirmed host-nation status — a true home-advantage analysis would require joining against the `host_country` field specifically (scoped out of this iteration).
- Full home+away combined team statistics (e.g., total career wins including away fixtures) use a simplified home-fixture-only calculation in some visuals, due to the complexity of PostgreSQL/Power BI role-playing dimension relationships at this dataset's scale.
- A small number of scorer names may retain minor encoding artifacts not covered by the character-mapping cleanup pass.

## Setup / How to Run

1. The original, unprocessed source file is available in `/raw-data` for reference — this shows the dataset in its messy, pre-cleaning state (inconsistent delimiters, encoding issues) before any SQL transformation was applied.
2. Import `matches_raw.csv` into a PostgreSQL database
3. Run the SQL scripts in `/sql` in order (staging table → cleansed views → goal event parsing → era/stage enrichment)
4. Open `world_cup_analysis.pbix` in Power BI Desktop
5. Update the PostgreSQL connection string in Power BI's data source settings to point to your local database
6. Refresh the data model

## Author

Built by Ahmed Abuzar as a portfolio project demonstrating end-to-end SQL data engineering and Power BI dashboard development.
