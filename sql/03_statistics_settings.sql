\set ON_ERROR_STOP on
SELECT format('ALTER DATABASE %I SET track_counts = on', current_database()) \gexec
SELECT format('ALTER DATABASE %I SET track_activities = on', current_database()) \gexec
SELECT format('ALTER DATABASE %I SET track_functions = %L', current_database(), 'pl') \gexec
SELECT format('ALTER DATABASE %I SET track_io_timing = on', current_database()) \gexec
