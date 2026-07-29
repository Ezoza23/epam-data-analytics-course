CREATE OR REPLACE FUNCTION bl_cl.fnc_get_new_products()
returns table(
    product_src_id varchar,
    product_name varchar,
    brand_src_id varchar,
    subcategory_src_id varchar,
    src_system varchar,
    src_entity varchar
)
LANGUAGE plpgsql
AS $$
BEGIN

    RETURN QUERY

    WITH unified_src AS (

        select
    s.product_id::varchar as p_src_id,
    max(s.product_name)::varchar as p_name,
    max(s.brand_id)::varchar as b_src_id,
    'n.a.'::varchar as sc_src_id,
    'SA_OFFLINE_SALES'::varchar as s_sys,
    'SRC_OFFLINE_SALES'::varchar as s_ent
        FROM sa_offline_sales.src_offline_sales s
        WHERE s.product_id IS NOT NULL
        GROUP BY s.product_id

        UNION

        select
    s.product_id::varchar as p_src_id,
    max(s.product_name)::varchar as p_name,
    max(s.brand_id)::varchar as b_src_id,
    max(s.subcategory_name)::varchar as sc_src_id,
    'SA_ONLINE_SALES'::varchar as s_sys,
    'SRC_ONLINE_SALES'::varchar as s_ent
        FROM sa_online_sales.src_online_sales s
        WHERE s.product_id IS NOT NULL
        GROUP BY s.product_id
    )

    select
    u.p_src_id,
    u.p_name,
    u.b_src_id,
    u.sc_src_id,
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
select count(*) from bl_cl.fnc_get_new_products();