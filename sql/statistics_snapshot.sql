SELECT relname, seq_scan, idx_scan, n_live_tup, n_dead_tup, vacuum_count, analyze_count
FROM pg_stat_user_tables
WHERE relid IN ('public.product'::regclass, 'pg_temp.vacuum_demo'::regclass)
ORDER BY relname;

SELECT indexrelname, idx_scan, idx_tup_read, idx_tup_fetch
FROM pg_stat_user_indexes WHERE relid = 'public.product'::regclass
ORDER BY indexrelname;

SELECT funcname, calls, round(total_time::numeric, 3) AS total_ms,
       round(self_time::numeric, 3) AS self_ms
FROM pg_stat_user_functions WHERE funcname = 'trbd16_product_count';

SELECT datname, blks_read, blks_hit,
       round(blk_read_time::numeric, 3) AS read_ms,
       round(blk_write_time::numeric, 3) AS write_ms
FROM pg_stat_database WHERE datname = current_database();
