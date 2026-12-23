\set ON_ERROR_STOP on
BEGIN;

CREATE ROLE trbd16_db_admins NOLOGIN CREATEDB;
CREATE ROLE trbd16_table_editors NOLOGIN;
CREATE ROLE trbd16_limited_readers NOLOGIN;

CREATE ROLE trbd16_admin LOGIN;
CREATE ROLE trbd16_editor LOGIN;
CREATE ROLE trbd16_reader LOGIN;

GRANT trbd16_db_admins TO trbd16_admin;
GRANT trbd16_table_editors TO trbd16_editor;
GRANT trbd16_limited_readers TO trbd16_reader;

SELECT format('ALTER DATABASE %I OWNER TO trbd16_db_admins', current_database()) \gexec
SELECT format('REVOKE ALL ON DATABASE %I FROM PUBLIC', current_database()) \gexec
SELECT format('GRANT CONNECT ON DATABASE %I TO trbd16_table_editors, trbd16_limited_readers', current_database()) \gexec

REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC;

SELECT format('ALTER TABLE %I.%I OWNER TO trbd16_db_admins', schemaname, tablename)
FROM pg_tables WHERE schemaname = 'public' \gexec

GRANT USAGE ON SCHEMA public TO trbd16_table_editors, trbd16_limited_readers;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO trbd16_table_editors;
GRANT INSERT, UPDATE, DELETE ON public.product, public.supplier, public.supply, public.supply_product TO trbd16_table_editors;
GRANT SELECT ON public.product_category, public.position_ref TO trbd16_limited_readers;

ALTER DEFAULT PRIVILEGES FOR ROLE trbd16_db_admins IN SCHEMA public
    GRANT SELECT ON TABLES TO trbd16_table_editors;

COMMIT;

\du+
SELECT parent.rolname AS group_role, member.rolname AS login_role
FROM pg_auth_members m
JOIN pg_roles parent ON parent.oid = m.roleid
JOIN pg_roles member ON member.oid = m.member
WHERE parent.rolname IN ('trbd16_db_admins', 'trbd16_table_editors', 'trbd16_limited_readers')
ORDER BY group_role;
