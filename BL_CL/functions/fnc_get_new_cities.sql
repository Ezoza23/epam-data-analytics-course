CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_cities()
RETURNS TABLE(
    city_src_id VARCHAR,
    city_name VARCHAR,
    country_src_id VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
AS $$
BEGIN

    RETURN QUERY

    SELECT DISTINCT
        COALESCE(src.city::VARCHAR, 'n.a.'::VARCHAR) AS city_src_id,
        COALESCE(src.city::VARCHAR, 'n.a.'::VARCHAR) AS city_name,
        COALESCE(src.country::VARCHAR, 'n.a.'::VARCHAR) AS country_src_id,
        'sa_online'::VARCHAR AS source_system,
        'src_online_sales'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales src
    WHERE src.city IS NOT NULL

    UNION ALL

    SELECT DISTINCT
        COALESCE(src.distributor_city::VARCHAR, 'n.a.'::VARCHAR) AS city_src_id,
        COALESCE(src.distributor_city::VARCHAR, 'n.a.'::VARCHAR) AS city_name,
        COALESCE(src.distributor_country::VARCHAR, 'n.a.'::VARCHAR) AS country_src_id,
        'sa_offline'::VARCHAR AS source_system,
        'src_offline_sales'::VARCHAR AS source_entity
    FROM sa_offline_sales.src_offline_sales src
    WHERE src.distributor_city IS NOT NULL;

END;
$$ LANGUAGE plpgsql;
