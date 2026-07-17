 SELECT (NULLIF(year, ''::text))::integer AS tournament_year,
    match_date,
    round AS tournament_stage,
    home_team,
    away_team,
    (NULLIF(home_score, ''::text))::integer AS home_goals,
    (NULLIF(away_score, ''::text))::integer AS away_goals,
    ((NULLIF(home_score, ''::text))::integer + (NULLIF(away_score, ''::text))::integer) AS total_match_goals,
        CASE
            WHEN ((NULLIF(home_score, ''::text))::integer > (NULLIF(away_score, ''::text))::integer) THEN home_team
            WHEN ((NULLIF(home_score, ''::text))::integer < (NULLIF(away_score, ''::text))::integer) THEN away_team
            ELSE 'Draw'::text
        END AS match_winner,
    venue,
    host AS host_country
   FROM matches_raw;