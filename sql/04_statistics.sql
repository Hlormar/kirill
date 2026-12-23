\set ON_ERROR_STOP on
\pset pager off

SELECT name, setting, source
FROM pg_settings
WHERE name IN ('track_activities', 'track_counts', 'track_functions', 'track_io_timing')
ORDER BY name;

SELECT datname, usename, state, backend_type
FROM pg_stat_activity
WHERE datname = current_database()
ORDER BY pid;

SELECT relname, n_live_tup, n_dead_tup, seq_scan, idx_scan
FROM pg_stat_user_tables
WHERE schemaname = 'public'
ORDER BY relname;

SELECT relname, indexrelname, idx_scan, idx_tup_read
FROM pg_stat_user_indexes
WHERE schemaname = 'public' AND relname = 'product'
ORDER BY indexrelname;

CREATE OR REPLACE FUNCTION public.trbd16_product_count(p_category integer)
RETURNS bigint LANGUAGE plpgsql STABLE
AS $$
BEGIN
    RETURN (SELECT count(*) FROM public.product WHERE category_id = p_category);
END;
$$;

SELECT public.trbd16_product_count(category_id)
FROM public.product_category
ORDER BY category_id
LIMIT 5;

EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM public.product;

BEGIN;
SET LOCAL enable_seqscan = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT price FROM public.product WHERE product_id = 1;
COMMIT;

-- An isolated copy makes the cleanup explicit and leaves the catalog data intact.
CREATE TEMP TABLE vacuum_demo AS SELECT product_id, price FROM public.product;
UPDATE vacuum_demo SET price = price + 1 WHERE product_id % 2 = 0;
DELETE FROM vacuum_demo WHERE product_id % 5 = 0;
SELECT pg_stat_force_next_flush();

\echo BEFORE VACUUM
\ir statistics_snapshot.sql

VACUUM (VERBOSE, ANALYZE) vacuum_demo;
SELECT pg_stat_force_next_flush();

\echo AFTER VACUUM
\ir statistics_snapshot.sql
