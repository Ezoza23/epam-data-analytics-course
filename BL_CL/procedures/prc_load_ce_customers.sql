CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_customers()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_customers (
        customer_id,
        customer_src_id,
        first_name,
        last_name,
        email,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_customers'),
        src.cust_src_id,
        src.first_name,
        src.last_name,
        src.email,
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_customers() src
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_customers tgt
        WHERE tgt.customer_src_id = src.cust_src_id
          AND tgt.source_system = src.source_system
    );

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_customers',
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
            'prc_load_ce_customers',
            0,
            'error: ' || SQLERRM
        );

END;
$$;
