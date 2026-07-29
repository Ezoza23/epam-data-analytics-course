create or replace procedure bl_cl.prc_load_dim_product()
language plpgsql
as $$
declare
    r record;
    v_rows_affected int := 0;
begin

for r in
    select
        p.product_src_id,
        p.product_name,
        b.brand_name,
        c.category_name,
        p.source_entity,
        p.source_system
    from bl_3nf.ce_products p
    left join bl_3nf.ce_brands b
        on p.brand_id = b.brand_id
    left join bl_3nf.ce_subcategories s
        on p.subcategory_id = s.subcategory_id
    left join bl_3nf.ce_categories c
        on s.category_id = c.category_id
loop

    if not exists (
        select 1
        from bl_dm.dim_product d
        where d.product_src_id = r.product_src_id
          and d.source_system = r.source_system
          and d.is_active = 'Y'
    )
    then

        insert into bl_dm.dim_product(
            product_surr_id,
            product_src_id,
            product_name,
            brand_name,
            category_name,
            start_dt,
            end_dt,
            is_active,
            insert_dt,
            update_dt,
            source_entity,
            source_system
        )
        values(
            nextval('bl_dm.seq_dim_product'),
            r.product_src_id,
            r.product_name,
            coalesce(r.brand_name,'n.a.'),
            coalesce(r.category_name,'n.a.'),
            current_date,
            date '9999-12-31',
            'Y',
            current_date,
            current_date,
            r.source_entity,
            r.source_system
        );

        v_rows_affected := v_rows_affected + 1;

    elsif exists (
        select 1
        from bl_dm.dim_product d
        where d.product_src_id = r.product_src_id
          and d.source_system = r.source_system
          and d.is_active = 'Y'
          and (
                coalesce(d.product_name,'n.a.') <> coalesce(r.product_name,'n.a.')
             or coalesce(d.brand_name,'n.a.') <> coalesce(r.brand_name,'n.a.')
             or coalesce(d.category_name,'n.a.') <> coalesce(r.category_name,'n.a.')
          )
    )
    then

        update bl_dm.dim_product
        set end_dt = current_date - 1,
            is_active = 'N',
            update_dt = current_date
        where product_src_id = r.product_src_id
          and source_system = r.source_system
          and is_active = 'Y';

        insert into bl_dm.dim_product(
            product_surr_id,
            product_src_id,
            product_name,
            brand_name,
            category_name,
            start_dt,
            end_dt,
            is_active,
            insert_dt,
            update_dt,
            source_entity,
            source_system
        )
        values(
            nextval('bl_dm.seq_dim_product'),
            r.product_src_id,
            r.product_name,
            coalesce(r.brand_name,'n.a.'),
            coalesce(r.category_name,'n.a.'),
            current_date,
            date '9999-12-31',
            'Y',
            current_date,
            current_date,
            r.source_entity,
            r.source_system
        );

        v_rows_affected := v_rows_affected + 1;

    end if;

end loop;

insert into bl_cl.log_table(
    proc_name,
    rows_affected,
    log_msg
)
values(
    'prc_load_dim_product',
    v_rows_affected,
    'loading completed successfully'
);

exception
when others then

    insert into bl_cl.log_table(
        proc_name,
        rows_affected,
        log_msg
    )
    values(
        'prc_load_dim_product',
        0,
        'error: ' || sqlerrm
    );

end;
$$;

