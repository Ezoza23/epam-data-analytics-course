CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_products()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_products (
        product_id,
        product_src_id,
        product_name,
        brand_id,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_products'),
        src.product_src_id,
        src.product_name,
        b.brand_id,
        src.src_system,
        src.src_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_products() src
    JOIN bl_3nf.ce_brands b
      ON b.brand_src_id = src.brand_src_id
     AND b.source_system = src.src_system;

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    INSERT INTO bl_cl.log_table(
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES(
        'prc_load_ce_products',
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
            'prc_load_ce_products',
            0,
            'error: ' || SQLERRM
        );
END;
$$;
