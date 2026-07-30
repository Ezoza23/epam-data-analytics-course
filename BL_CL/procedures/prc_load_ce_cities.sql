CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_cities()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_cities (
        city_id,
        city_src_id,
        city_name,
        country_id,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT
        nextval('bl_3nf.seq_ce_cities'),
        src.city_src_id,
        src.city_name,
        COALESCE(c.country_id, -1),
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_cities() src
    LEFT JOIN bl_3nf.ce_countries c
        ON c.country_src_id = src.country_src_id
       AND c.source_system = src.source_system
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_cities tgt
        WHERE tgt.city_src_id = src.city_src_id
          AND tgt.source_system = src.source_system
    );

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    INSERT INTO bl_cl.log_table (
        proc_name,
        rows_affected,
        log_msg
    )
    VALUES (
        'prc_load_ce_cities',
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
            'prc_load_ce_cities',
            0,
            'error: ' || SQLERRM
        );

END;
$$;

