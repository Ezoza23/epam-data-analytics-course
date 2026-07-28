CREATE OR REPLACE PROCEDURE bl_cl.prc_load_ce_stores()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN

    INSERT INTO bl_3nf.ce_stores (
        store_id,
        store_src_id,
        store_name,
        location_id,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    SELECT DISTINCT
        nextval('bl_3nf.seq_ce_stores'),
        src.store_src_id,
        src.store_name,
        COALESCE(l.location_id, -1),
        src.source_system,
        src.source_entity,
        CURRENT_DATE,
        CURRENT_DATE
    FROM bl_cl.fnc_get_new_stores() src
    LEFT JOIN (
        SELECT DISTINCT ON (location_src_id, source_system)
            location_src_id,
            source_system,
            location_id
        FROM bl_3nf.ce_locations
        ORDER BY location_src_id, source_system, location_id
    ) l
        ON l.location_src_id = src.location_src_id
        AND l.source_system = src.source_system
    WHERE NOT EXISTS (
        SELECT 1
        FROM bl_3nf.ce_stores tgt
        WHERE tgt.store_src_id = src.store_src_id
        AND tgt.source_system = src.source_system
    );

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    INSERT INTO bl_cl.log_table
    (proc_name, rows_affected, log_msg)
    VALUES
    ('prc_load_ce_stores',
     v_rows_affected,
     'loading completed successfully');

EXCEPTION
WHEN OTHERS THEN
    INSERT INTO bl_cl.log_table
    (proc_name, rows_affected, log_msg)
    VALUES
    ('prc_load_ce_stores',
     0,
     'error: ' || SQLERRM);

END;
$$;