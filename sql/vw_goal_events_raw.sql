 WITH split_home AS (
         SELECT matches_raw.home_team,
            matches_raw.away_team,
            (NULLIF(matches_raw.year, ''::text))::integer AS tournament_year,
            matches_raw.match_date,
            'home'::text AS scoring_side,
            matches_raw.home_team AS scoring_team,
            unnest(regexp_split_to_array(TRIM(BOTH '[]'::text FROM matches_raw.home_goal_long), '''-\s*'''::text)) AS goal_event
           FROM matches_raw
          WHERE ((matches_raw.home_goal_long IS NOT NULL) AND (matches_raw.home_goal_long <> ALL (ARRAY[''::text, '[null]'::text])))
        ), split_away AS (
         SELECT matches_raw.home_team,
            matches_raw.away_team,
            (NULLIF(matches_raw.year, ''::text))::integer AS tournament_year,
            matches_raw.match_date,
            'away'::text AS scoring_side,
            matches_raw.away_team AS scoring_team,
            unnest(regexp_split_to_array(TRIM(BOTH '[]'::text FROM matches_raw.away_goal_long), '''-\s*'''::text)) AS goal_event
           FROM matches_raw
          WHERE ((matches_raw.away_goal_long IS NOT NULL) AND (matches_raw.away_goal_long <> ALL (ARRAY[''::text, '[null]'::text])))
        )
 SELECT split_home.home_team,
    split_home.away_team,
    split_home.tournament_year,
    split_home.match_date,
    split_home.scoring_side,
    split_home.scoring_team,
    split_home.goal_event
   FROM split_home
UNION ALL
 SELECT split_away.home_team,
    split_away.away_team,
    split_away.tournament_year,
    split_away.match_date,
    split_away.scoring_side,
    split_away.scoring_team,
    split_away.goal_event
   FROM split_away;