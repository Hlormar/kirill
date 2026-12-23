\set ON_ERROR_STOP on
SELECT format('SELECT %L AS table_name, count(*) AS row_count FROM %I.%I',
              tablename, schemaname, tablename)
FROM pg_tables WHERE schemaname = 'public' ORDER BY tablename
\gexec
