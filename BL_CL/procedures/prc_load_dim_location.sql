create or replace procedure bl_cl.prc_load_dim_location()
language plpgsql
as $$
declare
    r record;
    v_rows_affected int := 0;
begin

for r in
    select
        l.location_src_id,
        l.street_address,
        l.postal_code,
        ci.city_name,
        co.country_name,
        l.source_entity,
        l.source_system
    from bl_3nf.ce_locations l
    left join bl_3nf.ce_cities ci
        on l.city_id = ci.city_id
    left join bl_3nf.ce_countries co
        on ci.country_id = co.country_id
loop

    if not exists (
        select 1
        from bl_dm.dim_location d
        where d.location_src_id = r.location_src_id
          and d.source_system = r.source_system
          and d.is_active = true
    )
    then

        insert into bl_dm.dim_location(
            location_surr_id,
            location_src_id,
            street_address,
            postal_code,
            city,
            country,
            start_dt,
            end_dt,
            is_active,
            insert_dt,
            update_dt,
            source_entity,
            source_system
        )
        values(
            nextval('bl_dm.seq_dim_location'),
            r.location_src_id,
            coalesce(r.street_address,'n.a.'),
            coalesce(r.postal_code,'n.a.'),
            coalesce(r.city_name,'n.a.'),
            coalesce(r.country_name,'n.a.'),
            current_date,
            date '9999-12-31',
            true,
            current_date,
            current_date,
            r.source_entity,
            r.source_system
        );

        v_rows_affected := v_rows_affected + 1;

    elsif exists (
        select 1
        from bl_dm.dim_location d
        where d.location_src_id = r.location_src_id
          and d.source_system = r.source_system
          and d.is_active = true
          and (
                coalesce(d.street_address,'n.a.') <> coalesce(r.street_address,'n.a.')
             or coalesce(d.postal_code,'n.a.') <> coalesce(r.postal_code,'n.a.')
             or coalesce(d.city,'n.a.') <> coalesce(r.city_name,'n.a.')
             or coalesce(d.country,'n.a.') <> coalesce(r.country_name,'n.a.')
          )
    )
    then

        update bl_dm.dim_location
        set end_dt = current_date - 1,
            is_active = false,
            update_dt = current_date
        where location_src_id = r.location_src_id
          and source_system = r.source_system
          and is_active = true;

        insert into bl_dm.dim_location(
            location_surr_id,
            location_src_id,
            street_address,
            postal_code,
            city,
            country,
            start_dt,
            end_dt,
            is_active,
            insert_dt,
            update_dt,
            source_entity,
            source_system
        )
        values(
            nextval('bl_dm.seq_dim_location'),
            r.location_src_id,
            coalesce(r.street_address,'n.a.'),
            coalesce(r.postal_code,'n.a.'),
            coalesce(r.city_name,'n.a.'),
            coalesce(r.country_name,'n.a.'),
            current_date,
            date '9999-12-31',
            true,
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
    'prc_load_dim_location',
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
        'prc_load_dim_location',
        0,
        'error: ' || sqlerrm
    );

end;
$$;

