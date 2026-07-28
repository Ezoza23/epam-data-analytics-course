CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_regions()
RETURNS TABLE(
    region_src_id VARCHAR,
    region_name VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
AS $$
BEGIN

    RETURN QUERY

    SELECT DISTINCT
        COALESCE(src.management_region::VARCHAR, 'n.a.'::VARCHAR) AS region_src_id,
        COALESCE(src.management_region::VARCHAR, 'n.a.'::VARCHAR) AS region_name,
        'sa_online'::VARCHAR AS source_system,
        'src_online_sales'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales src
    WHERE src.management_region IS NOT NULL

    UNION ALL

    SELECT DISTINCT
        COALESCE(src.location_region::VARCHAR, 'n.a.'::VARCHAR) AS region_src_id,
        COALESCE(src.location_region::VARCHAR, 'n.a.'::VARCHAR) AS region_name,
        'sa_offline'::VARCHAR AS source_system,
        'src_offline_sales'::VARCHAR AS source_entity
    FROM sa_offline_sales.src_offline_sales src
    WHERE src.location_region IS NOT NULL;

END;
$$ LANGUAGE plpgsql;

