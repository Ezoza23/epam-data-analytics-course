CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_regions()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_regions (
        region_id,
        region_src_id,
        region_name,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_regions'),
        src.region_src_id,
        src.region_name,
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_regions() src
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_regions tgt
        WHERE tgt.region_src_id = src.region_src_id
          AND tgt.source_system = src.source_system
    );


    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;


    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_regions',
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
            'prc_load_ce_regions',
            0,
            'error: ' || SQLERRM
        );

END;
$$;
