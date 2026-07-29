create or replace procedure bl_cl.prc_load_ce_products()
language plpgsql
as $$
declare
    v_rows_affected int;
begin

    insert into bl_3nf.ce_products (
        product_id,
        product_src_id,
        product_name,
        brand_id,
        subcategory_id,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    select
        nextval('bl_3nf.seq_ce_products'),
        src.product_src_id,
        src.product_name,
        b.brand_id,
        coalesce(sc.subcategory_id, -1),
        src.src_system,
        src.src_entity,
        current_date,
        current_date
    from bl_cl.fnc_get_new_products() src
    join bl_3nf.ce_brands b
        on b.brand_src_id = src.brand_src_id
       and b.source_system = src.src_system
    left join bl_3nf.ce_subcategories sc
        on sc.subcategory_src_id = src.subcategory_src_id;

    get diagnostics v_rows_affected = row_count;

    insert into bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    values (
        'prc_load_ce_products',
        v_rows_affected,
        'loading completed successfully'
    );

exception
    when others then
        insert into bl_cl.log_table (
            proc_name,
            rows_affected,
            log_msg
        )
        values (
            'prc_load_ce_products',
            0,
            'error: ' || sqlerrm
        );
end;
$$;

delete from bl_3nf.ce_products
where product_id <> -1;

call bl_cl.prc_load_ce_products();

select
p.product_src_id,
p.product_name,
s.subcategory_name,
c.category_name
from bl_3nf.ce_products p
left join bl_3nf.ce_subcategories s
    on p.subcategory_id = s.subcategory_id
left join bl_3nf.ce_categories c
    on s.category_id = c.category_id
limit 20;
select count(*)
from bl_3nf.ce_products p
where p.source_system = 'SA_ONLINE_SALES'
and p.subcategory_id = -1;