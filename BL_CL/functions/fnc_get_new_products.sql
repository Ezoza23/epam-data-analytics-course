CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_products()
RETURNS TABLE(
    product_src_id VARCHAR,
    product_name VARCHAR,
    brand_src_id VARCHAR,
    src_system VARCHAR,
    src_entity VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN

    RETURN QUERY

    WITH unified_src AS (

        SELECT
            s.product_id::VARCHAR AS p_src_id,
            MAX(s.product_name)::VARCHAR AS p_name,
            MAX(s.brand_id)::VARCHAR AS b_src_id,
            'SA_OFFLINE_SALES'::VARCHAR AS s_sys,
            'SRC_OFFLINE_SALES'::VARCHAR AS s_ent
        FROM sa_offline_sales.src_offline_sales s
        WHERE s.product_id IS NOT NULL
        GROUP BY s.product_id

        UNION

        SELECT
            s.product_id::VARCHAR AS p_src_id,
            MAX(s.product_name)::VARCHAR AS p_name,
            MAX(s.brand_id)::VARCHAR AS b_src_id,
            'SA_ONLINE_SALES'::VARCHAR AS s_sys,
            'SRC_ONLINE_SALES'::VARCHAR AS s_ent
        FROM sa_online_sales.src_online_sales s
        WHERE s.product_id IS NOT NULL
        GROUP BY s.product_id
    )

    SELECT
        u.p_src_id,
        u.p_name,
        u.b_src_id,
        u.s_sys,
        u.s_ent
    FROM unified_src u
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_products t
        WHERE t.product_src_id = u.p_src_id
          AND t.source_system = u.s_sys
    );

END;
$$;
