CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_stores()
RETURNS TABLE(
    store_src_id VARCHAR,
    store_name VARCHAR,
    location_src_id VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
AS $$
BEGIN

    RETURN QUERY

    SELECT DISTINCT
        COALESCE(src.store_name::VARCHAR, 'n.a.'::VARCHAR) AS store_src_id,
        COALESCE(src.store_name::VARCHAR, 'n.a.'::VARCHAR) AS store_name,
        COALESCE(src.location_id::VARCHAR, 'n.a.'::VARCHAR) AS location_src_id,
        'sa_online'::VARCHAR AS source_system,
        'src_online_sales'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales src
    WHERE src.store_name IS NOT NULL;

END;
$$ LANGUAGE plpgsql;
