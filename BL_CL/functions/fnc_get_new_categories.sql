CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_categories()
RETURNS TABLE(
    category_src_id VARCHAR,
    category_name VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN

    RETURN QUERY

    SELECT
        src.category_id::VARCHAR AS category_src_id,
        MAX(src.category_name)::VARCHAR AS category_name,
        'sa_offline'::VARCHAR AS source_system,
        'src_offline_sales'::VARCHAR AS source_entity
    FROM sa_offline_sales.src_offline_sales src
    WHERE src.category_id IS NOT NULL
    GROUP BY src.category_id;

END;
$$;

