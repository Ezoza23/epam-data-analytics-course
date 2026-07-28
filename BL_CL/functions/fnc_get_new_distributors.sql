CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_distributors()
RETURNS TABLE(
    distributor_src_id VARCHAR,
    distributor_name VARCHAR,
    distributor_tier VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN

    RETURN QUERY

    SELECT
        s.distributor_id::VARCHAR AS distributor_src_id,
        MAX(COALESCE(s.distributor_name::VARCHAR, 'n.a.'))::VARCHAR AS distributor_name,
        'n.a.'::VARCHAR AS distributor_tier,
        'SA_OFFLINE_SALES'::VARCHAR AS source_system,
        'SRC_OFFLINE_SALES'::VARCHAR AS source_entity
    FROM sa_offline_sales.src_offline_sales s
    WHERE s.distributor_id IS NOT NULL
    GROUP BY s.distributor_id


    UNION


    SELECT
        s.distributor_id::VARCHAR AS distributor_src_id,
        MAX(COALESCE(s.distributor_name::VARCHAR, 'n.a.'))::VARCHAR AS distributor_name,
        'n.a.'::VARCHAR AS distributor_tier,
        'SA_ONLINE_SALES'::VARCHAR AS source_system,
        'SRC_ONLINE_SALES'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales s
    WHERE s.distributor_id IS NOT NULL
    GROUP BY s.distributor_id;

END;
$$;
