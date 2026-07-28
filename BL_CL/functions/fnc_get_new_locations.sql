CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_locations()
RETURNS TABLE(
    location_src_id VARCHAR,
    street_address VARCHAR,
    postal_code VARCHAR,
    city_src_id VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN

    RETURN QUERY

    SELECT
        src.location_id::VARCHAR AS location_src_id,
        'n.a.'::VARCHAR AS street_address,
        'n.a.'::VARCHAR AS postal_code,
        MAX(src.city)::VARCHAR AS city_src_id,
        'sa_online'::VARCHAR AS source_system,
        'src_online_sales'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales src
    WHERE src.location_id IS NOT NULL
    GROUP BY src.location_id


    UNION


    SELECT
        src.location_id::VARCHAR AS location_src_id,
        MAX(COALESCE(src.location_street::VARCHAR,'n.a.'))::VARCHAR AS street_address,
        MAX(COALESCE(src.location_postal_code::VARCHAR,'n.a.'))::VARCHAR AS postal_code,
        MAX(COALESCE(src.location_city::VARCHAR,'n.a.'))::VARCHAR AS city_src_id,
        'sa_offline'::VARCHAR AS source_system,
        'src_offline_sales'::VARCHAR AS source_entity
    FROM sa_offline_sales.src_offline_sales src
    WHERE src.location_id IS NOT NULL
    GROUP BY src.location_id;

END;
$$;


