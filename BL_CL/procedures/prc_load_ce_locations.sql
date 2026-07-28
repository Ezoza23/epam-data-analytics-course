CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_locations()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_locations (
        location_id,
        location_src_id,
        street_address,
        postal_code,
        city_id,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_locations'),
        src.location_src_id,
        src.street_address,
        src.postal_code,
        COALESCE(ci.city_id, -1),
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_locations() src
    LEFT JOIN bl_3nf.ce_cities ci
        ON ci.city_src_id = src.city_src_id
       AND ci.source_system = src.source_system
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_locations tgt
        WHERE tgt.location_src_id = src.location_src_id
          AND tgt.source_system = src.source_system
    );

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;


    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_locations',
        v_rows_affected,
        'loading completed successfully'
    );


EXCEPTION
    WHEN OTHERS THEN

        INSERT INTO bl_cl.log_table (
            proc_name,
            rows_affected,
            log_msg
        )
        VALUES (
            'prc_load_ce_locations',
            0,
            'error: ' || SQLERRM
        );

END;
$$;