CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_subcategories()
RETURNS TABLE(
    subcategory_src_id VARCHAR,
    subcategory_name VARCHAR,
    category_src_id VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
AS $$
BEGIN

    RETURN QUERY

    SELECT DISTINCT
        COALESCE(src.subcategory_name::VARCHAR, 'n.a.'::VARCHAR) AS subcategory_src_id,
        COALESCE(src.subcategory_name::VARCHAR, 'n.a.'::VARCHAR) AS subcategory_name,
        'n.a.'::VARCHAR AS category_src_id,
        'sa_online'::VARCHAR AS source_system,
        'src_online_sales'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales src
    WHERE src.subcategory_name IS NOT NULL;

END;
$$ LANGUAGE plpgsql;

