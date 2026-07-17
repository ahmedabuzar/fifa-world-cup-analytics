 SELECT home_team,
    away_team,
        CASE
            WHEN (tournament_stage = ANY (ARRAY['Final'::text, 'Final stage'::text])) THEN 'Final'::text
            WHEN (tournament_stage = 'Semi-finals'::text) THEN 'Semi-finals'::text
            WHEN (tournament_stage = 'Quarter-finals'::text) THEN 'Quarter-finals'::text
            WHEN (tournament_stage = 'Round of 16'::text) THEN 'Round of 16'::text
            WHEN (tournament_stage = ANY (ARRAY['Group stage'::text, 'First group stage'::text, 'Second group stage'::text, 'Group stage play-off'::text, 'First round'::text, 'Second round'::text])) THEN 'Group Stage'::text
            ELSE 'Other'::text
        END AS stage_group,
        CASE
            WHEN (tournament_stage = ANY (ARRAY['Final'::text, 'Final stage'::text])) THEN 5
            WHEN (tournament_stage = 'Semi-finals'::text) THEN 4
            WHEN (tournament_stage = 'Quarter-finals'::text) THEN 3
            WHEN (tournament_stage = 'Round of 16'::text) THEN 2
            ELSE 1
        END AS stage_order,
    total_match_goals
   FROM vw_matches_with_era
  WHERE (tournament_stage <> 'Third-place match'::text);