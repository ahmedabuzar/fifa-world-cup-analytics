 WITH split_home_pen AS (
         SELECT matches_raw.home_team,
            matches_raw.away_team,
            (NULLIF(matches_raw.year, ''::text))::integer AS tournament_year,
            matches_raw.match_date,
            'home'::text AS scoring_side,
            matches_raw.home_team AS scoring_team,
            'penalty'::text AS event_type,
            unnest(regexp_split_to_array(matches_raw.home_penalty_goal, '\|'::text)) AS raw_event
           FROM matches_raw
          WHERE ((matches_raw.home_penalty_goal IS NOT NULL) AND (matches_raw.home_penalty_goal <> ALL (ARRAY[''::text, '[null]'::text])))
        ), split_away_pen AS (
         SELECT matches_raw.home_team,
            matches_raw.away_team,
            (NULLIF(matches_raw.year, ''::text))::integer AS tournament_year,
            matches_raw.match_date,
            'away'::text AS scoring_side,
            matches_raw.away_team AS scoring_team,
            'penalty'::text AS event_type,
            unnest(regexp_split_to_array(matches_raw.away_penalty_goal, '\|'::text)) AS raw_event
           FROM matches_raw
          WHERE ((matches_raw.away_penalty_goal IS NOT NULL) AND (matches_raw.away_penalty_goal <> ALL (ARRAY[''::text, '[null]'::text])))
        ), split_home_og AS (
         SELECT matches_raw.home_team,
            matches_raw.away_team,
            (NULLIF(matches_raw.year, ''::text))::integer AS tournament_year,
            matches_raw.match_date,
            'home'::text AS scoring_side,
            matches_raw.home_team AS scoring_team,
            'own_goal'::text AS event_type,
            unnest(regexp_split_to_array(matches_raw.home_own_goal, '\|'::text)) AS raw_event
           FROM matches_raw
          WHERE ((matches_raw.home_own_goal IS NOT NULL) AND (matches_raw.home_own_goal <> ALL (ARRAY[''::text, '[null]'::text])))
        ), split_away_og AS (
         SELECT matches_raw.home_team,
            matches_raw.away_team,
            (NULLIF(matches_raw.year, ''::text))::integer AS tournament_year,
            matches_raw.match_date,
            'away'::text AS scoring_side,
            matches_raw.away_team AS scoring_team,
            'own_goal'::text AS event_type,
            unnest(regexp_split_to_array(matches_raw.away_own_goal, '\|'::text)) AS raw_event
           FROM matches_raw
          WHERE ((matches_raw.away_own_goal IS NOT NULL) AND (matches_raw.away_own_goal <> ALL (ARRAY[''::text, '[null]'::text])))
        )
 SELECT home_team,
    away_team,
    tournament_year,
    match_date,
    scoring_side,
    scoring_team,
    event_type,
    TRIM(BOTH FROM regexp_replace(raw_event, '\(.*'::text, ''::text)) AS player_name,
    ((regexp_match(raw_event, '(\d+)(?:\+\d+)?\s*$'::text))[1])::integer AS goal_minute
   FROM ( SELECT split_home_pen.home_team,
            split_home_pen.away_team,
            split_home_pen.tournament_year,
            split_home_pen.match_date,
            split_home_pen.scoring_side,
            split_home_pen.scoring_team,
            split_home_pen.event_type,
            split_home_pen.raw_event
           FROM split_home_pen
        UNION ALL
         SELECT split_away_pen.home_team,
            split_away_pen.away_team,
            split_away_pen.tournament_year,
            split_away_pen.match_date,
            split_away_pen.scoring_side,
            split_away_pen.scoring_team,
            split_away_pen.event_type,
            split_away_pen.raw_event
           FROM split_away_pen
        UNION ALL
         SELECT split_home_og.home_team,
            split_home_og.away_team,
            split_home_og.tournament_year,
            split_home_og.match_date,
            split_home_og.scoring_side,
            split_home_og.scoring_team,
            split_home_og.event_type,
            split_home_og.raw_event
           FROM split_home_og
        UNION ALL
         SELECT split_away_og.home_team,
            split_away_og.away_team,
            split_away_og.tournament_year,
            split_away_og.match_date,
            split_away_og.scoring_side,
            split_away_og.scoring_team,
            split_away_og.event_type,
            split_away_og.raw_event
           FROM split_away_og) combined;