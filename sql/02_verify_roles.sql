\set ON_ERROR_STOP on
BEGIN;
SET SESSION AUTHORIZATION trbd16_admin;
SET ROLE trbd16_db_admins;
CREATE TABLE public.role_check (id integer);
ALTER TABLE public.product ADD COLUMN role_check integer;
UPDATE public.product SET role_check = 1 WHERE product_id = 1;
SELECT current_user, rolcreatedb FROM pg_roles WHERE rolname = current_user;
ROLLBACK;
RESET SESSION AUTHORIZATION;

BEGIN;
SET SESSION AUTHORIZATION trbd16_editor;
SELECT count(*) AS employees_visible FROM public.employee;
UPDATE public.product SET price = price WHERE product_id = 1;
DO $$
BEGIN
    UPDATE public.employee SET surname = surname WHERE employee_id = 1;
    RAISE EXCEPTION 'Unexpected UPDATE permission';
EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'Editor cannot update employee';
END
$$;
ROLLBACK;
RESET SESSION AUTHORIZATION;

BEGIN;
SET SESSION AUTHORIZATION trbd16_reader;
SELECT count(*) AS categories_visible FROM public.product_category;
DO $$
BEGIN
    PERFORM 1 FROM public.employee;
    RAISE EXCEPTION 'Unexpected SELECT permission';
EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'Reader cannot read employee';
END
$$;
DO $$
BEGIN
    UPDATE public.product_category SET name = name WHERE category_id = 1;
    RAISE EXCEPTION 'Unexpected UPDATE permission';
EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'Reader cannot update product_category';
END
$$;
ROLLBACK;
RESET SESSION AUTHORIZATION;

SELECT r.role_name, t.tablename,
       has_table_privilege(r.role_name, format('%I.%I', t.schemaname, t.tablename), 'SELECT') AS can_select,
       has_table_privilege(r.role_name, format('%I.%I', t.schemaname, t.tablename), 'UPDATE') AS can_update
FROM pg_tables t
CROSS JOIN (VALUES ('trbd16_admin'), ('trbd16_editor'), ('trbd16_reader')) AS r(role_name)
WHERE t.schemaname = 'public'
ORDER BY r.role_name, t.tablename;
