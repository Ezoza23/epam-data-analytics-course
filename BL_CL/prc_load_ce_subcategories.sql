CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_subcategories()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_subcategories (
        subcategory_id,
        subcategory_src_id,
        subcategory_name,
        category_id,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_subcategories'),
        src.subcategory_src_id,
        src.subcategory_name,
        COALESCE(cat.category_id, -1),
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_subcategories() src
    LEFT JOIN bl_3nf.ce_categories cat
        ON cat.category_src_id = src.category_src_id
        AND cat.source_system = src.source_system
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_subcategories tgt
        WHERE tgt.subcategory_src_id = src.subcategory_src_id
        AND tgt.source_system = src.source_system
    );


    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;


    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_subcategories',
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
            'prc_load_ce_subcategories',
            0,
            'error: ' || SQLERRM
        );

END;
$$;
