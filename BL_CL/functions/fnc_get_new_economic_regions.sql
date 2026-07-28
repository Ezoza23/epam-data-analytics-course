CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_economic_regions()
RETURNS TABLE(
    econ_reg_src_id VARCHAR,
    econ_reg_name VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
AS $$
BEGIN

    RETURN QUERY

    SELECT DISTINCT
        COALESCE(src.economic_region::VARCHAR, 'n.a.'::VARCHAR) AS econ_reg_src_id,
        COALESCE(src.economic_region::VARCHAR, 'n.a.'::VARCHAR) AS econ_reg_name,
        'sa_online'::VARCHAR AS source_system,
        'src_online_sales'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales src
    WHERE src.economic_region IS NOT NULL;

END;
$$ LANGUAGE plpgsql;
