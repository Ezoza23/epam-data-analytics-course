CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_customers()
RETURNS TABLE(
    cust_src_id VARCHAR,
    first_name VARCHAR,
    last_name VARCHAR,
    email VARCHAR,
    source_system VARCHAR,
    source_entity VARCHAR
)
AS $$
BEGIN

    RETURN QUERY

    SELECT DISTINCT
        COALESCE(src.email::VARCHAR, 'n.a.'::VARCHAR) AS cust_src_id,
        COALESCE(src.first_name::VARCHAR, 'n.a.'::VARCHAR) AS first_name,
        COALESCE(src.last_name::VARCHAR, 'n.a.'::VARCHAR) AS last_name,
        COALESCE(src.email::VARCHAR, 'n.a.'::VARCHAR) AS email,
        'sa_online'::VARCHAR AS source_system,
        'src_online_sales'::VARCHAR AS source_entity
    FROM sa_online_sales.src_online_sales src
    WHERE src.email IS NOT NULL;

END;
$$ LANGUAGE plpgsql;

