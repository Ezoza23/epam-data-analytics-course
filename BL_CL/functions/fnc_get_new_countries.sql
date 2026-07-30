CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_countries()
RETURNS TABLE(
    country_src_id VARCHAR,
    country_name VARCHAR,
    region_src_id VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN

    RETURN QUERY

    SELECT
        src.country::VARCHAR AS country_src_id,
        MAX(src.country)::VARCHAR AS country_name,
        MAX(src.management_region)::VARCHAR AS region_src_id,
        'sa_online'::VARCHAR AS source_system,
        'src_online_sales'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales src
    WHERE src.country IS NOT NULL
    GROUP BY src.country


    UNION


    SELECT
        src.distributor_country::VARCHAR AS country_src_id,
        MAX(src.distributor_country)::VARCHAR AS country_name,
        'n.a.'::VARCHAR AS region_src_id,
        'sa_offline'::VARCHAR AS source_system,
        'src_offline_sales'::VARCHAR AS source_entity
    FROM sa_offline_sales.src_offline_sales src
    WHERE src.distributor_country IS NOT NULL
    GROUP BY src.distributor_country;

END;
$$;
