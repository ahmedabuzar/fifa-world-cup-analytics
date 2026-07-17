 SELECT home_team,
    away_team,
    tournament_year,
    match_date,
    scoring_side,
    scoring_team,
    ((regexp_match(split_part(goal_event, '|'::text, 1), '^\D*(\d+)'::text))[1])::integer AS goal_minute,
    split_part(goal_event, '|'::text, 2) AS score_after_goal,
    TRIM(BOTH ''''::text FROM split_part(goal_event, '|'::text, 3)) AS scorer_name,
        CASE
            WHEN (goal_event ~~ '%Assist:%'::text) THEN TRIM(BOTH ''''::text FROM split_part(goal_event, '|'::text, 5))
            ELSE NULL::text
        END AS assister_name
   FROM vw_goal_events_raw;