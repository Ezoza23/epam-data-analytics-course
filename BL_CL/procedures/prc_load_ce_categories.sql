CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_categories()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_categories (
        category_id,
        category_src_id,
        category_name,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_categories'),
        src.category_src_id,
        src.category_name,
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_categories() src
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_categories tgt
        WHERE tgt.category_src_id = src.category_src_id
          AND tgt.source_system = src.source_system
    );

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_categories',
        v_rows_affected,
        'Loading completed successfully'
    );

EXCEPTION
    WHEN OTHERS THEN
        INSERT INTO bl_cl.log_table (
            proc_name,
            rows_affected,
            log_msg
        )
        VALUES (
            'prc_load_ce_categories',
            0,
            'Error: ' || SQLERRM
        );
END;
$$;

