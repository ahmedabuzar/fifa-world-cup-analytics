 SELECT home_team,
    away_team,
    tournament_year,
    match_date,
    scoring_side,
    scoring_team,
    event_type,
    goal_minute,
    replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(scorer_name, 'Ã©'::text, 'é'::text), 'Ã¡'::text, 'á'::text), 'Ã­'::text, 'í'::text), 'Ã³'::text, 'ó'::text), 'Ãº'::text, 'ú'::text), 'Ã±'::text, 'ñ'::text), 'Ã¤'::text, 'ä'::text), 'Ã¶'::text, 'ö'::text), 'Ã¼'::text, 'ü'::text), 'Å¡'::text, 'š'::text), 'Ä‡'::text, 'ć'::text), 'Ã«'::text, 'ë'::text), 'Ã§'::text, 'ç'::text), 'Ã¨'::text, 'è'::text) AS scorer_name,
    replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(assister_name, 'Ã©'::text, 'é'::text), 'Ã¡'::text, 'á'::text), 'Ã­'::text, 'í'::text), 'Ã³'::text, 'ó'::text), 'Ãº'::text, 'ú'::text), 'Ã±'::text, 'ñ'::text), 'Ã¤'::text, 'ä'::text), 'Ã¶'::text, 'ö'::text), 'Ã¼'::text, 'ü'::text), 'Å¡'::text, 'š'::text), 'Ä‡'::text, 'ć'::text), 'Ã«'::text, 'ë'::text), 'Ã§'::text, 'ç'::text), 'Ã¨'::text, 'è'::text) AS assister_name
   FROM ( SELECT vw_goal_events.home_team,
            vw_goal_events.away_team,
            vw_goal_events.tournament_year,
            vw_goal_events.match_date,
            vw_goal_events.scoring_side,
            vw_goal_events.scoring_team,
            'regular'::text AS event_type,
            vw_goal_events.goal_minute,
            vw_goal_events.scorer_name,
            vw_goal_events.assister_name
           FROM vw_goal_events
        UNION ALL
         SELECT vw_penalty_owngoal_events.home_team,
            vw_penalty_owngoal_events.away_team,
            vw_penalty_owngoal_events.tournament_year,
            vw_penalty_owngoal_events.match_date,
            vw_penalty_owngoal_events.scoring_side,
            vw_penalty_owngoal_events.scoring_team,
            vw_penalty_owngoal_events.event_type,
            vw_penalty_owngoal_events.goal_minute,
            vw_penalty_owngoal_events.player_name AS scorer_name,
            NULL::text AS assister_name
           FROM vw_penalty_owngoal_events) combined;