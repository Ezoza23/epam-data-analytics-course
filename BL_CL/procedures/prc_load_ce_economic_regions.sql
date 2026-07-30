CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_economic_regions()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_economic_regions (
        economic_region_id,
        economic_region_src_id,
        economic_region_name,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_economic_regions'),
        src.econ_reg_src_id,
        src.econ_reg_name,
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_economic_regions() src
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_economic_regions tgt
        WHERE tgt.economic_region_src_id = src.econ_reg_src_id
          AND tgt.source_system = src.source_system
    );

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;


    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_economic_regions',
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
            'prc_load_ce_economic_regions',
            0,
            'error: ' || SQLERRM
        );

END;
$$;
