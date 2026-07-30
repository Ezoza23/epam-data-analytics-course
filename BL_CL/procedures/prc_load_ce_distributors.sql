CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_distributors()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_distributors (
        distributor_id,
        distributor_src_id,
        distributor_name,
        distributor_tier,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT DISTINCT
        nextval('bl_3nf.seq_ce_distributors'),
        src.distributor_src_id,
        src.distributor_name,
        src.distributor_tier,
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_distributors() src
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_distributors tgt
        WHERE tgt.distributor_src_id = src.distributor_src_id
          AND tgt.source_system = src.source_system
    );


    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;


    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_distributors',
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
            'prc_load_ce_distributors',
            0,
            'error: ' || SQLERRM
        );

END;
$$;
