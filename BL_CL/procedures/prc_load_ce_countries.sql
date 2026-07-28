CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_countries()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_countries (
        country_id,
        country_src_id,
        country_name,
        region_id,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_countries'),
        src.country_src_id,
        src.country_name,
        COALESCE(r.region_id, -1),
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_countries() src
    LEFT JOIN bl_3nf.ce_regions r
        ON r.region_src_id = src.region_src_id
       AND r.source_system = src.source_system
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_countries tgt
        WHERE tgt.country_src_id = src.country_src_id
          AND tgt.source_system = src.source_system
    );

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_countries',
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
            'prc_load_ce_countries',
            0,
            'error: ' || SQLERRM
        );

END;
$$;

