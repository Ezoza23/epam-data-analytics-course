CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_brands()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_brands (
        brand_id,
        brand_src_id,
        brand_name,
        brand_tier,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_brands'),
        src.brand_src_id,
        src.brand_name,
        src.brand_tier,
        src.src_system,
        src.src_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_brands() src;

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    INSERT INTO bl_cl.log_table(
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES(
        'prc_load_ce_brands',
        v_rows_affected,
        'loading completed successfully'
    );

EXCEPTION
    WHEN OTHERS THEN
        INSERT INTO bl_cl.log_table(
            proc_name,
            rows_affected,
            log_msg
        )
        VALUES(
            'prc_load_ce_brands',
            0,
            'error: ' || SQLERRM
        );
END;
$$;
