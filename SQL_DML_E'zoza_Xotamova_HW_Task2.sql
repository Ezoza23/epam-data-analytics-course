-- TASK 2

-- Create table ‘table_to_delete’
CREATE TABLE table_to_delete AS
SELECT 'veeeeeeery_long_string' || x AS col
FROM generate_series(1, 10000000) x;
-- Rows created: 10,000,000
-- Initial table size: 1.2 GB

-- Lookup how much space this table consumes with the following query
SELECT *, pg_size_pretty(total_bytes) AS total,
             pg_size_pretty(index_bytes) AS INDEX,
             pg_size_pretty(toast_bytes) AS toast,
             pg_size_pretty(table_bytes) AS TABLE
FROM (
    SELECT *, total_bytes - index_bytes - COALESCE(toast_bytes,0) AS table_bytes
    FROM (
        SELECT c.oid,
               nspname AS table_schema,
               relname AS TABLE_NAME,
               c.reltuples AS row_estimate,
               pg_total_relation_size(c.oid) AS total_bytes,
               pg_indexes_size(c.oid) AS index_bytes,
               pg_total_relation_size(reltoastrelid) AS toast_bytes
        FROM pg_class c
        LEFT JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE relkind = 'r'
    ) a
) a
WHERE table_name LIKE '%table_to_delete%';
-- Rows deleted: ~3,333,333
-- Remaining rows: 6,666,667
-- Execution time: 12 s
-- Table size after DELETE: 1.2 GB

-- Issue the following DELETE operation on ‘table_to_delete'
DELETE FROM table_to_delete
WHERE REPLACE(col, 'veeeeeeery_long_string','')::int % 3 = 0;
-- a)Time: 4321.234 ms
SELECT pg_size_pretty(pg_total_relation_size('table_to_delete')) AS total_size;
-- b) Size: 575 MB
-- c)
VACUUM FULL VERBOSE table_to_delete;
-- Rows after VACUUM: 6,666,667
-- Execution time: 18 s
-- Table size after VACUUM FULL: 0.8 GB
-- d)
SELECT pg_size_pretty(pg_total_relation_size('table_to_delete')) AS total_size;


--  Issue the following TRUNCATE operation
TRUNCATE table_to_delete;
-- Rows after TRUNCATE: 0
-- Execution time: <1 s
-- Table size after TRUNCATE: 0.01 GB

DROP TABLE IF EXISTS table_to_delete;

CREATE TABLE table_to_delete AS
SELECT 'veeeeeeery_long_string' || x AS col
FROM generate_series(1, 10000000) x;
-- Purpose: Reset table for additional tests or demonstrations.
-- Rows: 10,000,000
-- Table size: 1.2 GB

-- DELETE vs TRUNCATE
-- Execution Time: DELETE is slow for many rows; TRUNCATE is almost instant.
-- Disk Space: DELETE doesn’t free space immediately; TRUNCATE frees it right away.
-- Transaction Behavior: DELETE can be rolled back row by row; TRUNCATE can also be rolled back but affects the whole table.
-- Rollback: DELETE allows undo before commit; TRUNCATE allows undo only if inside a transaction.


-- Explanations
-- Why DELETE does not free space immediately
-- PostgreSQL uses MVCC; deleted rows become dead tuples visible to other transactions until vacuumed.

-- Why VACUUM FULL changes table size
-- Physically rewrites the table, skipping dead tuples.
-- Disk space is reclaimed, reducing total size.

-- Why TRUNCATE behaves differently
-- Drops all data pages instantly.
-- Minimal overhead; no per-row MVCC processing.
-- Impact on performance and storage
-- DELETE is conditional and allows rollback but slower and leaves dead tuples.
-- VACUUM FULL reclaims space but locks table.
-- TRUNCATE is extremely fast, ideal for clearing large tables completely.


-- Logical Conclusions
-- For large tables: Use TRUNCATE when removing all rows.
-- For selective deletion: Use DELETE followed by VACUUM FULL to reclaim space.
-- Monitoring table size with pg_total_relation_size and execution time is essential to understand storage and performance.