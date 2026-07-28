CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_brands()
RETURNS TABLE(
    brand_src_id VARCHAR,
    brand_name VARCHAR,
    brand_tier VARCHAR,
    src_system VARCHAR,
    src_entity VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN

    RETURN QUERY

    WITH unified_src AS (

        SELECT
            s.brand_id::VARCHAR AS b_src_id,
            MAX(s.brand_name)::VARCHAR AS b_name,
            'n.a.'::VARCHAR AS b_tier,
            'SA_OFFLINE_SALES'::VARCHAR AS s_sys,
            'SRC_OFFLINE_SALES'::VARCHAR AS s_ent
        FROM sa_offline_sales.src_offline_sales s
        WHERE s.brand_id IS NOT NULL
        GROUP BY s.brand_id

        UNION

        SELECT
            s.brand_id::VARCHAR AS b_src_id,
            MAX(s.brand_name)::VARCHAR AS b_name,
            MAX(s.brand_tier)::VARCHAR AS b_tier,
            'SA_ONLINE_SALES'::VARCHAR AS s_sys,
            'SRC_ONLINE_SALES'::VARCHAR AS s_ent
        FROM sa_online_sales.src_online_sales s
        WHERE s.brand_id IS NOT NULL
        GROUP BY s.brand_id
    )

    SELECT
        u.b_src_id,
        u.b_name,
        u.b_tier,
        u.s_sys,
        u.s_ent
    FROM unified_src u
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_brands t
        WHERE t.brand_src_id = u.b_src_id
          AND t.source_system = u.s_sys
    );

END;
$$;


