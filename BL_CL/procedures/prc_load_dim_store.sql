create or replace procedure bl_cl.prc_load_dim_store()
language plpgsql
as $$
declare
    r record;
    v_rows_affected int := 0;
begin

for r in
    select
        s.store_src_id,
        s.store_name,
        coalesce(
            l.street_address || ', ' ||
            ci.city_name || ', ' ||
            co.country_name,
            'n.a.'
        ) as location_name,
        s.source_entity,
        s.source_system
    from bl_3nf.ce_stores s
    left join bl_3nf.ce_locations l
        on s.location_id = l.location_id
    left join bl_3nf.ce_cities ci
        on l.city_id = ci.city_id
    left join bl_3nf.ce_countries co
        on ci.country_id = co.country_id
loop

    if not exists (
        select 1
        from bl_dm.dim_store d
        where d.store_src_id = r.store_src_id
          and d.source_system = r.source_system
          and d.is_active = 'Y'
    )
    then

        insert into bl_dm.dim_store(
            store_surr_id,
            store_src_id,
            store_name,
            location_name,
            start_dt,
            end_dt,
            is_active,
            insert_dt,
            update_dt,
            source_entity,
            source_system
        )
        values(
            nextval('bl_dm.seq_dim_store'),
            r.store_src_id,
            r.store_name,
            r.location_name,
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
        from bl_dm.dim_store d
        where d.store_src_id = r.store_src_id
          and d.source_system = r.source_system
          and d.is_active = 'Y'
          and (
                coalesce(d.store_name,'n.a.') <> coalesce(r.store_name,'n.a.')
             or coalesce(d.location_name,'n.a.') <> coalesce(r.location_name,'n.a.')
          )
    )
    then

        update bl_dm.dim_store
        set end_dt = current_date - 1,
            is_active = 'N',
            update_dt = current_date
        where store_src_id = r.store_src_id
          and source_system = r.source_system
          and is_active = 'Y';

        insert into bl_dm.dim_store(
            store_surr_id,
            store_src_id,
            store_name,
            location_name,
            start_dt,
            end_dt,
            is_active,
            insert_dt,
            update_dt,
            source_entity,
            source_system
        )
        values(
            nextval('bl_dm.seq_dim_store'),
            r.store_src_id,
            r.store_name,
            r.location_name,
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
    'prc_load_dim_store',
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
        'prc_load_dim_store',
        0,
        'error: ' || sqlerrm
    );

end;
$$;
