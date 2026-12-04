-- создание и заполнение базы
--
-- PostgreSQL database dump
--

\restrict YkSUoAT5ZeQLrxrddy8IGzepaW78H5ugUXmEm2r8hSIcUs73hx78hub3pd1JRae

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: employee; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employee (
    employee_id integer NOT NULL,
    position_id integer NOT NULL,
    surname character varying(80) NOT NULL,
    first_name character varying(80) NOT NULL,
    patronymic character varying(80),
    inn character varying(12),
    phone character varying(30),
    hire_date date NOT NULL,
    dismissal_date date,
    CONSTRAINT employee_check CHECK (((dismissal_date IS NULL) OR (dismissal_date >= hire_date)))
);


--
-- Name: employee_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.employee ALTER COLUMN employee_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.employee_employee_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: return_product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.return_product (
    record_id integer NOT NULL,
    return_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity numeric(12,2) NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    CONSTRAINT return_product_quantity_check CHECK ((quantity > (0)::numeric)),
    CONSTRAINT return_product_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


--
-- Name: sale_product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_product (
    record_id integer NOT NULL,
    sale_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity numeric(12,2) NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    CONSTRAINT sale_product_quantity_check CHECK ((quantity > (0)::numeric)),
    CONSTRAINT sale_product_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


--
-- Name: supply_product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supply_product (
    record_id integer NOT NULL,
    supply_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity numeric(12,2) NOT NULL,
    expiration_date date,
    supplier_price numeric(12,2) NOT NULL,
    CONSTRAINT supply_product_quantity_check CHECK ((quantity > (0)::numeric)),
    CONSTRAINT supply_product_supplier_price_check CHECK ((supplier_price >= (0)::numeric))
);


--
-- Name: income; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.income AS
 SELECT ((COALESCE(( SELECT sum((sale_product.quantity * sale_product.unit_price)) AS sum
           FROM public.sale_product), (0)::numeric) - COALESCE(( SELECT sum((return_product.quantity * return_product.unit_price)) AS sum
           FROM public.return_product), (0)::numeric)) - COALESCE(( SELECT sum((supply_product.quantity * supply_product.supplier_price)) AS sum
           FROM public.supply_product), (0)::numeric)) AS income;


--
-- Name: position_ref; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.position_ref (
    position_id integer NOT NULL,
    name character varying(80) NOT NULL,
    salary numeric(12,2) NOT NULL,
    CONSTRAINT position_ref_salary_check CHECK ((salary >= (0)::numeric))
);


--
-- Name: position_ref_position_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.position_ref ALTER COLUMN position_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.position_ref_position_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product (
    product_id integer NOT NULL,
    category_id integer NOT NULL,
    name character varying(160) NOT NULL,
    price numeric(12,2) NOT NULL,
    CONSTRAINT product_price_check CHECK ((price >= (0)::numeric))
);


--
-- Name: product_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_category (
    category_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: product_category_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.product_category ALTER COLUMN category_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.product_category_category_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product_product_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.product ALTER COLUMN product_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.product_product_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: return_doc; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.return_doc (
    return_id integer NOT NULL,
    sale_id integer NOT NULL,
    employee_id integer NOT NULL,
    return_date date NOT NULL
);


--
-- Name: return_doc_return_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.return_doc ALTER COLUMN return_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.return_doc_return_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: return_product_record_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.return_product ALTER COLUMN record_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.return_product_record_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sale; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale (
    sale_id integer NOT NULL,
    employee_id integer NOT NULL,
    sale_date date NOT NULL,
    payment_method character varying(20) NOT NULL,
    masked_card character varying(25),
    CONSTRAINT sale_check CHECK (((((payment_method)::text = 'безналичные'::text) AND (masked_card IS NOT NULL)) OR (((payment_method)::text = 'наличные'::text) AND (masked_card IS NULL)))),
    CONSTRAINT sale_payment_method_check CHECK (((payment_method)::text = ANY (ARRAY[('наличные'::character varying)::text, ('безналичные'::character varying)::text])))
);


--
-- Name: sale_product_record_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sale_product ALTER COLUMN record_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sale_product_record_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sale_sale_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sale ALTER COLUMN sale_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sale_sale_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sales_totals; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.sales_totals AS
 SELECT s.sale_id,
    s.sale_date,
    sum((sp.quantity * sp.unit_price)) AS total
   FROM (public.sale s
     JOIN public.sale_product sp USING (sale_id))
  GROUP BY s.sale_id, s.sale_date;


--
-- Name: write_off_product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.write_off_product (
    record_id integer NOT NULL,
    write_off_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity numeric(12,2) NOT NULL,
    CONSTRAINT write_off_product_quantity_check CHECK ((quantity > (0)::numeric))
);


--
-- Name: stock; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.stock AS
 SELECT product_id,
    name,
    (((COALESCE(( SELECT sum(x.quantity) AS sum
           FROM public.supply_product x
          WHERE (x.product_id = p.product_id)), (0)::numeric) + COALESCE(( SELECT sum(x.quantity) AS sum
           FROM public.return_product x
          WHERE (x.product_id = p.product_id)), (0)::numeric)) - COALESCE(( SELECT sum(x.quantity) AS sum
           FROM public.sale_product x
          WHERE (x.product_id = p.product_id)), (0)::numeric)) - COALESCE(( SELECT sum(x.quantity) AS sum
           FROM public.write_off_product x
          WHERE (x.product_id = p.product_id)), (0)::numeric)) AS stock_quantity
   FROM public.product p;


--
-- Name: supplier; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supplier (
    supplier_id integer NOT NULL,
    name character varying(120) NOT NULL,
    email character varying(160) NOT NULL,
    CONSTRAINT supplier_email_check CHECK ((POSITION(('@'::text) IN (email)) > 1))
);


--
-- Name: supplier_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.supplier ALTER COLUMN supplier_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.supplier_supplier_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: supply; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supply (
    supply_id integer NOT NULL,
    supplier_id integer NOT NULL,
    supply_date date NOT NULL
);


--
-- Name: supply_product_record_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.supply_product ALTER COLUMN record_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.supply_product_record_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: supply_supply_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.supply ALTER COLUMN supply_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.supply_supply_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: write_off; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.write_off (
    write_off_id integer NOT NULL,
    employee_id integer NOT NULL,
    reason character varying(200) NOT NULL,
    write_off_date date NOT NULL
);


--
-- Name: write_off_product_record_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.write_off_product ALTER COLUMN record_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.write_off_product_record_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: write_off_write_off_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.write_off ALTER COLUMN write_off_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.write_off_write_off_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: employee; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (261, 261, 'Павлов', 'Сергей', 'Петрович', '000000000261', '+7-900-0000261', '2026-01-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Иванов', 'Иван', 'Иванович', '000000000001', '+7-900-0000001', '2026-01-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (2, 2, 'Петрова', 'Анна', 'Сергеевна', '000000000002', '+7-900-0000002', '2026-01-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (3, 3, 'Иванов', 'Михаил', 'Олегович', '000000000003', '+7-900-0000003', '2026-01-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (4, 4, 'Иванов', 'Алексей', 'Викторович', '000000000004', '+7-900-0000004', '2026-01-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (5, 5, 'Иванов', 'Андрей', 'Николаевич', '000000000005', '+7-900-0000005', '2026-01-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (6, 6, 'Иванов', 'Сергей', 'Петрович', '000000000006', '+7-900-0000006', '2026-01-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (7, 7, 'Иванов', 'Иван', 'Александрович', '000000000007', '+7-900-0000007', '2026-01-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (8, 8, 'Иванов', 'Николай', 'Дмитриевич', '000000000008', '+7-900-0000008', '2026-01-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (9, 9, 'Иванов', 'Павел', 'Михайлович', '000000000009', '+7-900-0000009', '2026-01-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (10, 10, 'Иванов', 'Максим', 'Алексеевич', '000000000010', '+7-900-0000010', '2026-01-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (11, 11, 'Иванов', 'Евгений', 'Игоревич', '000000000011', '+7-900-0000011', '2026-01-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (12, 12, 'Иванов', 'Роман', 'Владимирович', '000000000012', '+7-900-0000012', '2026-01-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (13, 13, 'Иванов', 'Олег', 'Анатольевич', '000000000013', '+7-900-0000013', '2026-01-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (14, 14, 'Иванов', 'Виктор', 'Борисович', '000000000014', '+7-900-0000014', '2026-01-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (15, 15, 'Иванов', 'Артём', 'Валерьевич', '000000000015', '+7-900-0000015', '2026-01-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (16, 16, 'Петров', 'Александр', 'Сергеевич', '000000000016', '+7-900-0000016', '2026-01-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (17, 17, 'Петров', 'Дмитрий', 'Андреевич', '000000000017', '+7-900-0000017', '2026-01-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (18, 18, 'Петров', 'Михаил', 'Олегович', '000000000018', '+7-900-0000018', '2026-01-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (19, 19, 'Петров', 'Алексей', 'Викторович', '000000000019', '+7-900-0000019', '2026-01-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (20, 20, 'Петров', 'Андрей', 'Николаевич', '000000000020', '+7-900-0000020', '2026-01-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (21, 21, 'Петров', 'Сергей', 'Петрович', '000000000021', '+7-900-0000021', '2026-01-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (22, 22, 'Петров', 'Иван', 'Александрович', '000000000022', '+7-900-0000022', '2026-01-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (23, 23, 'Петров', 'Николай', 'Дмитриевич', '000000000023', '+7-900-0000023', '2026-01-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (24, 24, 'Петров', 'Павел', 'Михайлович', '000000000024', '+7-900-0000024', '2026-01-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (25, 25, 'Петров', 'Максим', 'Алексеевич', '000000000025', '+7-900-0000025', '2026-01-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (26, 26, 'Петров', 'Евгений', 'Игоревич', '000000000026', '+7-900-0000026', '2026-01-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (27, 27, 'Петров', 'Роман', 'Владимирович', '000000000027', '+7-900-0000027', '2026-01-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (28, 28, 'Петров', 'Олег', 'Анатольевич', '000000000028', '+7-900-0000028', '2026-01-29', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (29, 29, 'Петров', 'Виктор', 'Борисович', '000000000029', '+7-900-0000029', '2026-01-30', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (30, 30, 'Петров', 'Артём', 'Валерьевич', '000000000030', '+7-900-0000030', '2026-01-31', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (31, 31, 'Сидоров', 'Александр', 'Сергеевич', '000000000031', '+7-900-0000031', '2026-02-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (32, 32, 'Сидоров', 'Дмитрий', 'Андреевич', '000000000032', '+7-900-0000032', '2026-02-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (33, 33, 'Сидоров', 'Михаил', 'Олегович', '000000000033', '+7-900-0000033', '2026-02-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (34, 34, 'Сидоров', 'Алексей', 'Викторович', '000000000034', '+7-900-0000034', '2026-02-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (35, 35, 'Сидоров', 'Андрей', 'Николаевич', '000000000035', '+7-900-0000035', '2026-02-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (36, 36, 'Сидоров', 'Сергей', 'Петрович', '000000000036', '+7-900-0000036', '2026-02-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (37, 37, 'Сидоров', 'Иван', 'Александрович', '000000000037', '+7-900-0000037', '2026-02-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (38, 38, 'Сидоров', 'Николай', 'Дмитриевич', '000000000038', '+7-900-0000038', '2026-02-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (39, 39, 'Сидоров', 'Павел', 'Михайлович', '000000000039', '+7-900-0000039', '2026-02-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (40, 40, 'Сидоров', 'Максим', 'Алексеевич', '000000000040', '+7-900-0000040', '2026-02-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (41, 41, 'Сидоров', 'Евгений', 'Игоревич', '000000000041', '+7-900-0000041', '2026-02-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (42, 42, 'Сидоров', 'Роман', 'Владимирович', '000000000042', '+7-900-0000042', '2026-02-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (43, 43, 'Сидоров', 'Олег', 'Анатольевич', '000000000043', '+7-900-0000043', '2026-02-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (44, 44, 'Сидоров', 'Виктор', 'Борисович', '000000000044', '+7-900-0000044', '2026-02-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (45, 45, 'Сидоров', 'Артём', 'Валерьевич', '000000000045', '+7-900-0000045', '2026-02-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (46, 46, 'Смирнов', 'Александр', 'Сергеевич', '000000000046', '+7-900-0000046', '2026-02-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (47, 47, 'Смирнов', 'Дмитрий', 'Андреевич', '000000000047', '+7-900-0000047', '2026-02-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (48, 48, 'Смирнов', 'Михаил', 'Олегович', '000000000048', '+7-900-0000048', '2026-02-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (49, 49, 'Смирнов', 'Алексей', 'Викторович', '000000000049', '+7-900-0000049', '2026-02-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (50, 50, 'Смирнов', 'Андрей', 'Николаевич', '000000000050', '+7-900-0000050', '2026-02-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (51, 51, 'Смирнов', 'Сергей', 'Петрович', '000000000051', '+7-900-0000051', '2026-02-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (52, 52, 'Смирнов', 'Иван', 'Александрович', '000000000052', '+7-900-0000052', '2026-02-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (53, 53, 'Смирнов', 'Николай', 'Дмитриевич', '000000000053', '+7-900-0000053', '2026-02-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (54, 54, 'Смирнов', 'Павел', 'Михайлович', '000000000054', '+7-900-0000054', '2026-02-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (55, 55, 'Смирнов', 'Максим', 'Алексеевич', '000000000055', '+7-900-0000055', '2026-02-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (56, 56, 'Смирнов', 'Евгений', 'Игоревич', '000000000056', '+7-900-0000056', '2026-02-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (57, 57, 'Смирнов', 'Роман', 'Владимирович', '000000000057', '+7-900-0000057', '2026-02-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (58, 58, 'Смирнов', 'Олег', 'Анатольевич', '000000000058', '+7-900-0000058', '2026-02-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (59, 59, 'Смирнов', 'Виктор', 'Борисович', '000000000059', '+7-900-0000059', '2026-03-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (60, 60, 'Смирнов', 'Артём', 'Валерьевич', '000000000060', '+7-900-0000060', '2026-03-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (61, 61, 'Кузнецов', 'Александр', 'Сергеевич', '000000000061', '+7-900-0000061', '2026-03-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (62, 62, 'Кузнецов', 'Дмитрий', 'Андреевич', '000000000062', '+7-900-0000062', '2026-03-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (63, 63, 'Кузнецов', 'Михаил', 'Олегович', '000000000063', '+7-900-0000063', '2026-03-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (64, 64, 'Кузнецов', 'Алексей', 'Викторович', '000000000064', '+7-900-0000064', '2026-03-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (65, 65, 'Кузнецов', 'Андрей', 'Николаевич', '000000000065', '+7-900-0000065', '2026-03-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (66, 66, 'Кузнецов', 'Сергей', 'Петрович', '000000000066', '+7-900-0000066', '2026-03-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (67, 67, 'Кузнецов', 'Иван', 'Александрович', '000000000067', '+7-900-0000067', '2026-03-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (68, 68, 'Кузнецов', 'Николай', 'Дмитриевич', '000000000068', '+7-900-0000068', '2026-03-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (69, 69, 'Кузнецов', 'Павел', 'Михайлович', '000000000069', '+7-900-0000069', '2026-03-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (70, 70, 'Кузнецов', 'Максим', 'Алексеевич', '000000000070', '+7-900-0000070', '2026-03-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (71, 71, 'Кузнецов', 'Евгений', 'Игоревич', '000000000071', '+7-900-0000071', '2026-03-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (72, 72, 'Кузнецов', 'Роман', 'Владимирович', '000000000072', '+7-900-0000072', '2026-03-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (73, 73, 'Кузнецов', 'Олег', 'Анатольевич', '000000000073', '+7-900-0000073', '2026-03-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (74, 74, 'Кузнецов', 'Виктор', 'Борисович', '000000000074', '+7-900-0000074', '2026-03-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (75, 75, 'Кузнецов', 'Артём', 'Валерьевич', '000000000075', '+7-900-0000075', '2026-03-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (76, 76, 'Попов', 'Александр', 'Сергеевич', '000000000076', '+7-900-0000076', '2026-03-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (77, 77, 'Попов', 'Дмитрий', 'Андреевич', '000000000077', '+7-900-0000077', '2026-03-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (78, 78, 'Попов', 'Михаил', 'Олегович', '000000000078', '+7-900-0000078', '2026-03-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (79, 79, 'Попов', 'Алексей', 'Викторович', '000000000079', '+7-900-0000079', '2026-03-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (80, 80, 'Попов', 'Андрей', 'Николаевич', '000000000080', '+7-900-0000080', '2026-03-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (81, 81, 'Попов', 'Сергей', 'Петрович', '000000000081', '+7-900-0000081', '2026-03-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (82, 82, 'Попов', 'Иван', 'Александрович', '000000000082', '+7-900-0000082', '2026-03-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (83, 83, 'Попов', 'Николай', 'Дмитриевич', '000000000083', '+7-900-0000083', '2026-03-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (84, 84, 'Попов', 'Павел', 'Михайлович', '000000000084', '+7-900-0000084', '2026-03-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (85, 85, 'Попов', 'Максим', 'Алексеевич', '000000000085', '+7-900-0000085', '2026-03-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (86, 86, 'Попов', 'Евгений', 'Игоревич', '000000000086', '+7-900-0000086', '2026-03-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (87, 87, 'Попов', 'Роман', 'Владимирович', '000000000087', '+7-900-0000087', '2026-03-29', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (88, 88, 'Попов', 'Олег', 'Анатольевич', '000000000088', '+7-900-0000088', '2026-03-30', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (89, 89, 'Попов', 'Виктор', 'Борисович', '000000000089', '+7-900-0000089', '2026-03-31', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (90, 90, 'Попов', 'Артём', 'Валерьевич', '000000000090', '+7-900-0000090', '2026-04-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (91, 91, 'Васильев', 'Александр', 'Сергеевич', '000000000091', '+7-900-0000091', '2026-04-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (92, 92, 'Васильев', 'Дмитрий', 'Андреевич', '000000000092', '+7-900-0000092', '2026-04-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (93, 93, 'Васильев', 'Михаил', 'Олегович', '000000000093', '+7-900-0000093', '2026-04-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (94, 94, 'Васильев', 'Алексей', 'Викторович', '000000000094', '+7-900-0000094', '2026-04-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (95, 95, 'Васильев', 'Андрей', 'Николаевич', '000000000095', '+7-900-0000095', '2026-04-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (96, 96, 'Васильев', 'Сергей', 'Петрович', '000000000096', '+7-900-0000096', '2026-04-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (97, 97, 'Васильев', 'Иван', 'Александрович', '000000000097', '+7-900-0000097', '2026-04-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (98, 98, 'Васильев', 'Николай', 'Дмитриевич', '000000000098', '+7-900-0000098', '2026-04-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (99, 99, 'Васильев', 'Павел', 'Михайлович', '000000000099', '+7-900-0000099', '2026-04-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (100, 100, 'Васильев', 'Максим', 'Алексеевич', '000000000100', '+7-900-0000100', '2026-04-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (101, 101, 'Васильев', 'Евгений', 'Игоревич', '000000000101', '+7-900-0000101', '2026-04-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (102, 102, 'Васильев', 'Роман', 'Владимирович', '000000000102', '+7-900-0000102', '2026-04-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (103, 103, 'Васильев', 'Олег', 'Анатольевич', '000000000103', '+7-900-0000103', '2026-04-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (104, 104, 'Васильев', 'Виктор', 'Борисович', '000000000104', '+7-900-0000104', '2026-04-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (105, 105, 'Васильев', 'Артём', 'Валерьевич', '000000000105', '+7-900-0000105', '2026-04-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (106, 106, 'Соколов', 'Александр', 'Сергеевич', '000000000106', '+7-900-0000106', '2026-04-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (107, 107, 'Соколов', 'Дмитрий', 'Андреевич', '000000000107', '+7-900-0000107', '2026-04-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (108, 108, 'Соколов', 'Михаил', 'Олегович', '000000000108', '+7-900-0000108', '2026-04-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (109, 109, 'Соколов', 'Алексей', 'Викторович', '000000000109', '+7-900-0000109', '2026-04-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (110, 110, 'Соколов', 'Андрей', 'Николаевич', '000000000110', '+7-900-0000110', '2026-04-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (111, 111, 'Соколов', 'Сергей', 'Петрович', '000000000111', '+7-900-0000111', '2026-04-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (112, 112, 'Соколов', 'Иван', 'Александрович', '000000000112', '+7-900-0000112', '2026-04-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (113, 113, 'Соколов', 'Николай', 'Дмитриевич', '000000000113', '+7-900-0000113', '2026-04-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (114, 114, 'Соколов', 'Павел', 'Михайлович', '000000000114', '+7-900-0000114', '2026-04-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (115, 115, 'Соколов', 'Максим', 'Алексеевич', '000000000115', '+7-900-0000115', '2026-04-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (116, 116, 'Соколов', 'Евгений', 'Игоревич', '000000000116', '+7-900-0000116', '2026-04-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (117, 117, 'Соколов', 'Роман', 'Владимирович', '000000000117', '+7-900-0000117', '2026-04-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (118, 118, 'Соколов', 'Олег', 'Анатольевич', '000000000118', '+7-900-0000118', '2026-04-29', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (119, 119, 'Соколов', 'Виктор', 'Борисович', '000000000119', '+7-900-0000119', '2026-04-30', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (120, 120, 'Соколов', 'Артём', 'Валерьевич', '000000000120', '+7-900-0000120', '2026-05-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (121, 121, 'Михайлов', 'Александр', 'Сергеевич', '000000000121', '+7-900-0000121', '2026-05-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (122, 122, 'Михайлов', 'Дмитрий', 'Андреевич', '000000000122', '+7-900-0000122', '2026-05-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (123, 123, 'Михайлов', 'Михаил', 'Олегович', '000000000123', '+7-900-0000123', '2026-05-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (124, 124, 'Михайлов', 'Алексей', 'Викторович', '000000000124', '+7-900-0000124', '2026-05-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (125, 125, 'Михайлов', 'Андрей', 'Николаевич', '000000000125', '+7-900-0000125', '2026-05-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (126, 126, 'Михайлов', 'Сергей', 'Петрович', '000000000126', '+7-900-0000126', '2026-05-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (127, 127, 'Михайлов', 'Иван', 'Александрович', '000000000127', '+7-900-0000127', '2026-05-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (128, 128, 'Михайлов', 'Николай', 'Дмитриевич', '000000000128', '+7-900-0000128', '2026-05-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (129, 129, 'Михайлов', 'Павел', 'Михайлович', '000000000129', '+7-900-0000129', '2026-05-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (130, 130, 'Михайлов', 'Максим', 'Алексеевич', '000000000130', '+7-900-0000130', '2026-05-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (131, 131, 'Михайлов', 'Евгений', 'Игоревич', '000000000131', '+7-900-0000131', '2026-05-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (132, 132, 'Михайлов', 'Роман', 'Владимирович', '000000000132', '+7-900-0000132', '2026-05-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (133, 133, 'Михайлов', 'Олег', 'Анатольевич', '000000000133', '+7-900-0000133', '2026-05-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (134, 134, 'Михайлов', 'Виктор', 'Борисович', '000000000134', '+7-900-0000134', '2026-05-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (135, 135, 'Михайлов', 'Артём', 'Валерьевич', '000000000135', '+7-900-0000135', '2026-05-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (136, 136, 'Новиков', 'Александр', 'Сергеевич', '000000000136', '+7-900-0000136', '2026-05-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (137, 137, 'Новиков', 'Дмитрий', 'Андреевич', '000000000137', '+7-900-0000137', '2026-05-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (138, 138, 'Новиков', 'Михаил', 'Олегович', '000000000138', '+7-900-0000138', '2026-05-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (139, 139, 'Новиков', 'Алексей', 'Викторович', '000000000139', '+7-900-0000139', '2026-05-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (140, 140, 'Новиков', 'Андрей', 'Николаевич', '000000000140', '+7-900-0000140', '2026-05-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (141, 141, 'Новиков', 'Сергей', 'Петрович', '000000000141', '+7-900-0000141', '2026-05-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (142, 142, 'Новиков', 'Иван', 'Александрович', '000000000142', '+7-900-0000142', '2026-05-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (143, 143, 'Новиков', 'Николай', 'Дмитриевич', '000000000143', '+7-900-0000143', '2026-05-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (144, 144, 'Новиков', 'Павел', 'Михайлович', '000000000144', '+7-900-0000144', '2026-05-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (145, 145, 'Новиков', 'Максим', 'Алексеевич', '000000000145', '+7-900-0000145', '2026-05-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (146, 146, 'Новиков', 'Евгений', 'Игоревич', '000000000146', '+7-900-0000146', '2026-05-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (147, 147, 'Новиков', 'Роман', 'Владимирович', '000000000147', '+7-900-0000147', '2026-05-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (148, 148, 'Новиков', 'Олег', 'Анатольевич', '000000000148', '+7-900-0000148', '2026-05-29', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (149, 149, 'Новиков', 'Виктор', 'Борисович', '000000000149', '+7-900-0000149', '2026-05-30', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (150, 150, 'Новиков', 'Артём', 'Валерьевич', '000000000150', '+7-900-0000150', '2026-05-31', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (151, 151, 'Фёдоров', 'Александр', 'Сергеевич', '000000000151', '+7-900-0000151', '2026-06-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (152, 152, 'Фёдоров', 'Дмитрий', 'Андреевич', '000000000152', '+7-900-0000152', '2026-06-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (153, 153, 'Фёдоров', 'Михаил', 'Олегович', '000000000153', '+7-900-0000153', '2026-06-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (154, 154, 'Фёдоров', 'Алексей', 'Викторович', '000000000154', '+7-900-0000154', '2026-06-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (155, 155, 'Фёдоров', 'Андрей', 'Николаевич', '000000000155', '+7-900-0000155', '2026-06-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (156, 156, 'Фёдоров', 'Сергей', 'Петрович', '000000000156', '+7-900-0000156', '2026-06-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (157, 157, 'Фёдоров', 'Иван', 'Александрович', '000000000157', '+7-900-0000157', '2026-06-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (158, 158, 'Фёдоров', 'Николай', 'Дмитриевич', '000000000158', '+7-900-0000158', '2026-06-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (159, 159, 'Фёдоров', 'Павел', 'Михайлович', '000000000159', '+7-900-0000159', '2026-06-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (160, 160, 'Фёдоров', 'Максим', 'Алексеевич', '000000000160', '+7-900-0000160', '2026-06-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (161, 161, 'Фёдоров', 'Евгений', 'Игоревич', '000000000161', '+7-900-0000161', '2026-06-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (162, 162, 'Фёдоров', 'Роман', 'Владимирович', '000000000162', '+7-900-0000162', '2026-06-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (163, 163, 'Фёдоров', 'Олег', 'Анатольевич', '000000000163', '+7-900-0000163', '2026-06-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (164, 164, 'Фёдоров', 'Виктор', 'Борисович', '000000000164', '+7-900-0000164', '2026-06-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (165, 165, 'Фёдоров', 'Артём', 'Валерьевич', '000000000165', '+7-900-0000165', '2026-06-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (166, 166, 'Морозов', 'Александр', 'Сергеевич', '000000000166', '+7-900-0000166', '2026-06-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (167, 167, 'Морозов', 'Дмитрий', 'Андреевич', '000000000167', '+7-900-0000167', '2026-06-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (168, 168, 'Морозов', 'Михаил', 'Олегович', '000000000168', '+7-900-0000168', '2026-06-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (169, 169, 'Морозов', 'Алексей', 'Викторович', '000000000169', '+7-900-0000169', '2026-06-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (170, 170, 'Морозов', 'Андрей', 'Николаевич', '000000000170', '+7-900-0000170', '2026-06-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (171, 171, 'Морозов', 'Сергей', 'Петрович', '000000000171', '+7-900-0000171', '2026-06-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (172, 172, 'Морозов', 'Иван', 'Александрович', '000000000172', '+7-900-0000172', '2026-06-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (173, 173, 'Морозов', 'Николай', 'Дмитриевич', '000000000173', '+7-900-0000173', '2026-06-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (174, 174, 'Морозов', 'Павел', 'Михайлович', '000000000174', '+7-900-0000174', '2026-06-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (175, 175, 'Морозов', 'Максим', 'Алексеевич', '000000000175', '+7-900-0000175', '2026-06-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (176, 176, 'Морозов', 'Евгений', 'Игоревич', '000000000176', '+7-900-0000176', '2026-06-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (177, 177, 'Морозов', 'Роман', 'Владимирович', '000000000177', '+7-900-0000177', '2026-06-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (178, 178, 'Морозов', 'Олег', 'Анатольевич', '000000000178', '+7-900-0000178', '2026-06-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (179, 179, 'Морозов', 'Виктор', 'Борисович', '000000000179', '+7-900-0000179', '2026-06-29', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (180, 180, 'Морозов', 'Артём', 'Валерьевич', '000000000180', '+7-900-0000180', '2026-06-30', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (181, 181, 'Волков', 'Александр', 'Сергеевич', '000000000181', '+7-900-0000181', '2026-07-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (182, 182, 'Волков', 'Дмитрий', 'Андреевич', '000000000182', '+7-900-0000182', '2026-07-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (183, 183, 'Волков', 'Михаил', 'Олегович', '000000000183', '+7-900-0000183', '2026-07-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (184, 184, 'Волков', 'Алексей', 'Викторович', '000000000184', '+7-900-0000184', '2026-07-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (185, 185, 'Волков', 'Андрей', 'Николаевич', '000000000185', '+7-900-0000185', '2026-07-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (186, 186, 'Волков', 'Сергей', 'Петрович', '000000000186', '+7-900-0000186', '2026-07-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (187, 187, 'Волков', 'Иван', 'Александрович', '000000000187', '+7-900-0000187', '2026-07-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (188, 188, 'Волков', 'Николай', 'Дмитриевич', '000000000188', '+7-900-0000188', '2026-07-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (189, 189, 'Волков', 'Павел', 'Михайлович', '000000000189', '+7-900-0000189', '2026-07-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (190, 190, 'Волков', 'Максим', 'Алексеевич', '000000000190', '+7-900-0000190', '2026-07-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (191, 191, 'Волков', 'Евгений', 'Игоревич', '000000000191', '+7-900-0000191', '2026-07-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (192, 192, 'Волков', 'Роман', 'Владимирович', '000000000192', '+7-900-0000192', '2026-07-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (193, 193, 'Волков', 'Олег', 'Анатольевич', '000000000193', '+7-900-0000193', '2026-07-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (194, 194, 'Волков', 'Виктор', 'Борисович', '000000000194', '+7-900-0000194', '2026-07-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (195, 195, 'Волков', 'Артём', 'Валерьевич', '000000000195', '+7-900-0000195', '2026-07-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (196, 196, 'Алексеев', 'Александр', 'Сергеевич', '000000000196', '+7-900-0000196', '2026-07-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (197, 197, 'Алексеев', 'Дмитрий', 'Андреевич', '000000000197', '+7-900-0000197', '2026-07-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (198, 198, 'Алексеев', 'Михаил', 'Олегович', '000000000198', '+7-900-0000198', '2026-07-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (199, 199, 'Алексеев', 'Алексей', 'Викторович', '000000000199', '+7-900-0000199', '2026-07-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (200, 200, 'Алексеев', 'Андрей', 'Николаевич', '000000000200', '+7-900-0000200', '2026-07-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (201, 201, 'Алексеев', 'Сергей', 'Петрович', '000000000201', '+7-900-0000201', '2026-07-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (202, 202, 'Алексеев', 'Иван', 'Александрович', '000000000202', '+7-900-0000202', '2026-07-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (203, 203, 'Алексеев', 'Николай', 'Дмитриевич', '000000000203', '+7-900-0000203', '2026-07-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (204, 204, 'Алексеев', 'Павел', 'Михайлович', '000000000204', '+7-900-0000204', '2026-07-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (205, 205, 'Алексеев', 'Максим', 'Алексеевич', '000000000205', '+7-900-0000205', '2026-07-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (206, 206, 'Алексеев', 'Евгений', 'Игоревич', '000000000206', '+7-900-0000206', '2026-07-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (207, 207, 'Алексеев', 'Роман', 'Владимирович', '000000000207', '+7-900-0000207', '2026-07-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (208, 208, 'Алексеев', 'Олег', 'Анатольевич', '000000000208', '+7-900-0000208', '2026-07-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (209, 209, 'Алексеев', 'Виктор', 'Борисович', '000000000209', '+7-900-0000209', '2026-07-29', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (210, 210, 'Алексеев', 'Артём', 'Валерьевич', '000000000210', '+7-900-0000210', '2026-07-30', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (211, 211, 'Лебедев', 'Александр', 'Сергеевич', '000000000211', '+7-900-0000211', '2026-07-31', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (212, 212, 'Лебедев', 'Дмитрий', 'Андреевич', '000000000212', '+7-900-0000212', '2026-08-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (213, 213, 'Лебедев', 'Михаил', 'Олегович', '000000000213', '+7-900-0000213', '2026-08-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (214, 214, 'Лебедев', 'Алексей', 'Викторович', '000000000214', '+7-900-0000214', '2026-08-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (215, 215, 'Лебедев', 'Андрей', 'Николаевич', '000000000215', '+7-900-0000215', '2026-08-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (216, 216, 'Лебедев', 'Сергей', 'Петрович', '000000000216', '+7-900-0000216', '2026-08-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (217, 217, 'Лебедев', 'Иван', 'Александрович', '000000000217', '+7-900-0000217', '2026-08-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (218, 218, 'Лебедев', 'Николай', 'Дмитриевич', '000000000218', '+7-900-0000218', '2026-08-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (219, 219, 'Лебедев', 'Павел', 'Михайлович', '000000000219', '+7-900-0000219', '2026-08-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (220, 220, 'Лебедев', 'Максим', 'Алексеевич', '000000000220', '+7-900-0000220', '2026-08-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (221, 221, 'Лебедев', 'Евгений', 'Игоревич', '000000000221', '+7-900-0000221', '2026-08-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (222, 222, 'Лебедев', 'Роман', 'Владимирович', '000000000222', '+7-900-0000222', '2026-08-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (223, 223, 'Лебедев', 'Олег', 'Анатольевич', '000000000223', '+7-900-0000223', '2026-08-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (224, 224, 'Лебедев', 'Виктор', 'Борисович', '000000000224', '+7-900-0000224', '2026-08-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (225, 225, 'Лебедев', 'Артём', 'Валерьевич', '000000000225', '+7-900-0000225', '2026-08-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (226, 226, 'Семёнов', 'Александр', 'Сергеевич', '000000000226', '+7-900-0000226', '2026-08-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (227, 227, 'Семёнов', 'Дмитрий', 'Андреевич', '000000000227', '+7-900-0000227', '2026-08-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (228, 228, 'Семёнов', 'Михаил', 'Олегович', '000000000228', '+7-900-0000228', '2026-08-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (229, 229, 'Семёнов', 'Алексей', 'Викторович', '000000000229', '+7-900-0000229', '2026-08-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (230, 230, 'Семёнов', 'Андрей', 'Николаевич', '000000000230', '+7-900-0000230', '2026-08-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (231, 231, 'Семёнов', 'Сергей', 'Петрович', '000000000231', '+7-900-0000231', '2026-08-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (232, 232, 'Семёнов', 'Иван', 'Александрович', '000000000232', '+7-900-0000232', '2026-08-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (233, 233, 'Семёнов', 'Николай', 'Дмитриевич', '000000000233', '+7-900-0000233', '2026-08-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (234, 234, 'Семёнов', 'Павел', 'Михайлович', '000000000234', '+7-900-0000234', '2026-08-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (235, 235, 'Семёнов', 'Максим', 'Алексеевич', '000000000235', '+7-900-0000235', '2026-08-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (236, 236, 'Семёнов', 'Евгений', 'Игоревич', '000000000236', '+7-900-0000236', '2026-08-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (237, 237, 'Семёнов', 'Роман', 'Владимирович', '000000000237', '+7-900-0000237', '2026-08-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (238, 238, 'Семёнов', 'Олег', 'Анатольевич', '000000000238', '+7-900-0000238', '2026-08-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (239, 239, 'Семёнов', 'Виктор', 'Борисович', '000000000239', '+7-900-0000239', '2026-08-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (240, 240, 'Семёнов', 'Артём', 'Валерьевич', '000000000240', '+7-900-0000240', '2026-08-29', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (241, 241, 'Егоров', 'Александр', 'Сергеевич', '000000000241', '+7-900-0000241', '2026-08-30', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (242, 242, 'Егоров', 'Дмитрий', 'Андреевич', '000000000242', '+7-900-0000242', '2026-08-31', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (243, 243, 'Егоров', 'Михаил', 'Олегович', '000000000243', '+7-900-0000243', '2026-09-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (244, 244, 'Егоров', 'Алексей', 'Викторович', '000000000244', '+7-900-0000244', '2026-09-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (245, 245, 'Егоров', 'Андрей', 'Николаевич', '000000000245', '+7-900-0000245', '2026-09-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (246, 246, 'Егоров', 'Сергей', 'Петрович', '000000000246', '+7-900-0000246', '2026-09-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (247, 247, 'Егоров', 'Иван', 'Александрович', '000000000247', '+7-900-0000247', '2026-09-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (248, 248, 'Егоров', 'Николай', 'Дмитриевич', '000000000248', '+7-900-0000248', '2026-09-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (249, 249, 'Егоров', 'Павел', 'Михайлович', '000000000249', '+7-900-0000249', '2026-09-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (250, 250, 'Егоров', 'Максим', 'Алексеевич', '000000000250', '+7-900-0000250', '2026-01-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (251, 251, 'Егоров', 'Евгений', 'Игоревич', '000000000251', '+7-900-0000251', '2026-01-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (252, 252, 'Егоров', 'Роман', 'Владимирович', '000000000252', '+7-900-0000252', '2026-01-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (253, 253, 'Егоров', 'Олег', 'Анатольевич', '000000000253', '+7-900-0000253', '2026-01-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (254, 254, 'Егоров', 'Виктор', 'Борисович', '000000000254', '+7-900-0000254', '2026-01-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (255, 255, 'Егоров', 'Артём', 'Валерьевич', '000000000255', '+7-900-0000255', '2026-01-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (256, 256, 'Павлов', 'Александр', 'Сергеевич', '000000000256', '+7-900-0000256', '2026-01-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (257, 257, 'Павлов', 'Дмитрий', 'Андреевич', '000000000257', '+7-900-0000257', '2026-01-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (258, 258, 'Павлов', 'Михаил', 'Олегович', '000000000258', '+7-900-0000258', '2026-01-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (259, 259, 'Павлов', 'Алексей', 'Викторович', '000000000259', '+7-900-0000259', '2026-01-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (260, 260, 'Павлов', 'Андрей', 'Николаевич', '000000000260', '+7-900-0000260', '2026-01-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (262, 262, 'Павлов', 'Иван', 'Александрович', '000000000262', '+7-900-0000262', '2026-01-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (263, 263, 'Павлов', 'Николай', 'Дмитриевич', '000000000263', '+7-900-0000263', '2026-01-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (264, 264, 'Павлов', 'Павел', 'Михайлович', '000000000264', '+7-900-0000264', '2026-01-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (265, 265, 'Павлов', 'Максим', 'Алексеевич', '000000000265', '+7-900-0000265', '2026-01-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (266, 266, 'Павлов', 'Евгений', 'Игоревич', '000000000266', '+7-900-0000266', '2026-01-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (267, 267, 'Павлов', 'Роман', 'Владимирович', '000000000267', '+7-900-0000267', '2026-01-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (268, 268, 'Павлов', 'Олег', 'Анатольевич', '000000000268', '+7-900-0000268', '2026-01-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (269, 269, 'Павлов', 'Виктор', 'Борисович', '000000000269', '+7-900-0000269', '2026-01-20', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (270, 270, 'Павлов', 'Артём', 'Валерьевич', '000000000270', '+7-900-0000270', '2026-01-21', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (271, 271, 'Козлов', 'Александр', 'Сергеевич', '000000000271', '+7-900-0000271', '2026-01-22', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (272, 272, 'Козлов', 'Дмитрий', 'Андреевич', '000000000272', '+7-900-0000272', '2026-01-23', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (273, 273, 'Козлов', 'Михаил', 'Олегович', '000000000273', '+7-900-0000273', '2026-01-24', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (274, 274, 'Козлов', 'Алексей', 'Викторович', '000000000274', '+7-900-0000274', '2026-01-25', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (275, 275, 'Козлов', 'Андрей', 'Николаевич', '000000000275', '+7-900-0000275', '2026-01-26', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (276, 276, 'Козлов', 'Сергей', 'Петрович', '000000000276', '+7-900-0000276', '2026-01-27', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (277, 277, 'Козлов', 'Иван', 'Александрович', '000000000277', '+7-900-0000277', '2026-01-28', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (278, 278, 'Козлов', 'Николай', 'Дмитриевич', '000000000278', '+7-900-0000278', '2026-01-29', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (279, 279, 'Козлов', 'Павел', 'Михайлович', '000000000279', '+7-900-0000279', '2026-01-30', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (280, 280, 'Козлов', 'Максим', 'Алексеевич', '000000000280', '+7-900-0000280', '2026-01-31', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (281, 281, 'Козлов', 'Евгений', 'Игоревич', '000000000281', '+7-900-0000281', '2026-02-01', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (282, 282, 'Козлов', 'Роман', 'Владимирович', '000000000282', '+7-900-0000282', '2026-02-02', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (283, 283, 'Козлов', 'Олег', 'Анатольевич', '000000000283', '+7-900-0000283', '2026-02-03', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (284, 284, 'Козлов', 'Виктор', 'Борисович', '000000000284', '+7-900-0000284', '2026-02-04', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (285, 285, 'Козлов', 'Артём', 'Валерьевич', '000000000285', '+7-900-0000285', '2026-02-05', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (286, 286, 'Степанов', 'Александр', 'Сергеевич', '000000000286', '+7-900-0000286', '2026-02-06', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (287, 287, 'Степанов', 'Дмитрий', 'Андреевич', '000000000287', '+7-900-0000287', '2026-02-07', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (288, 288, 'Степанов', 'Михаил', 'Олегович', '000000000288', '+7-900-0000288', '2026-02-08', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (289, 289, 'Степанов', 'Алексей', 'Викторович', '000000000289', '+7-900-0000289', '2026-02-09', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (290, 290, 'Степанов', 'Андрей', 'Николаевич', '000000000290', '+7-900-0000290', '2026-02-10', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (291, 291, 'Степанов', 'Сергей', 'Петрович', '000000000291', '+7-900-0000291', '2026-02-11', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (292, 292, 'Степанов', 'Иван', 'Александрович', '000000000292', '+7-900-0000292', '2026-02-12', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (293, 293, 'Степанов', 'Николай', 'Дмитриевич', '000000000293', '+7-900-0000293', '2026-02-13', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (294, 294, 'Степанов', 'Павел', 'Михайлович', '000000000294', '+7-900-0000294', '2026-02-14', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (295, 295, 'Степанов', 'Максим', 'Алексеевич', '000000000295', '+7-900-0000295', '2026-02-15', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (296, 296, 'Степанов', 'Евгений', 'Игоревич', '000000000296', '+7-900-0000296', '2026-02-16', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (297, 297, 'Степанов', 'Роман', 'Владимирович', '000000000297', '+7-900-0000297', '2026-02-17', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (298, 298, 'Степанов', 'Олег', 'Анатольевич', '000000000298', '+7-900-0000298', '2026-02-18', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (299, 299, 'Степанов', 'Виктор', 'Борисович', '000000000299', '+7-900-0000299', '2026-02-19', NULL);
INSERT INTO public.employee (employee_id, position_id, surname, first_name, patronymic, inn, phone, hire_date, dismissal_date) OVERRIDING SYSTEM VALUE VALUES (300, 300, 'Степанов', 'Артём', 'Валерьевич', '000000000300', '+7-900-0000300', '2026-02-20', NULL);


--
-- Data for Name: position_ref; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (38, 'Консультант · Окна и двери', 40038.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (1, 'Продавец', 40001.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (2, 'Администратор', 40002.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (3, 'Продавец · Кирпич', 40003.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (4, 'Продавец · Крепёж', 40004.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (5, 'Продавец · Теплоизоляция', 40005.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (6, 'Продавец · Трубы', 40006.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (7, 'Продавец · Пиломатериалы', 40007.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (8, 'Продавец · Напольные покрытия', 40008.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (9, 'Продавец · Краски', 40009.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (10, 'Продавец · Электрика', 40010.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (11, 'Продавец · Ручной инструмент', 40011.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (12, 'Продавец · Строительные блоки', 40012.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (13, 'Продавец · Плитка', 40013.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (14, 'Продавец · Герметики', 40014.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (15, 'Продавец · Сантехника', 40015.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (16, 'Продавец · Кровельные материалы', 40016.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (17, 'Продавец · Вентиляция', 40017.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (18, 'Продавец · Окна и двери', 40018.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (19, 'Продавец · Садовый инвентарь', 40019.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (20, 'Продавец · Расходные материалы', 40020.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (21, 'Консультант · Сухие смеси', 40021.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (22, 'Консультант · Листовые материалы', 40022.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (23, 'Консультант · Кирпич', 40023.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (24, 'Консультант · Крепёж', 40024.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (25, 'Консультант · Теплоизоляция', 40025.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (26, 'Консультант · Трубы', 40026.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (27, 'Консультант · Пиломатериалы', 40027.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (28, 'Консультант · Напольные покрытия', 40028.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (29, 'Консультант · Краски', 40029.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (30, 'Консультант · Электрика', 40030.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (31, 'Консультант · Ручной инструмент', 40031.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (32, 'Консультант · Строительные блоки', 40032.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (33, 'Консультант · Плитка', 40033.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (34, 'Консультант · Герметики', 40034.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (35, 'Консультант · Сантехника', 40035.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (36, 'Консультант · Кровельные материалы', 40036.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (37, 'Консультант · Вентиляция', 40037.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (39, 'Консультант · Садовый инвентарь', 40039.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (40, 'Консультант · Расходные материалы', 40040.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (41, 'Кладовщик · Сухие смеси', 40041.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (42, 'Кладовщик · Листовые материалы', 40042.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (43, 'Кладовщик · Кирпич', 40043.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (44, 'Кладовщик · Крепёж', 40044.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (45, 'Кладовщик · Теплоизоляция', 40045.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (46, 'Кладовщик · Трубы', 40046.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (47, 'Кладовщик · Пиломатериалы', 40047.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (48, 'Кладовщик · Напольные покрытия', 40048.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (49, 'Кладовщик · Краски', 40049.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (50, 'Кладовщик · Электрика', 40050.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (51, 'Кладовщик · Ручной инструмент', 40051.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (52, 'Кладовщик · Строительные блоки', 40052.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (53, 'Кладовщик · Плитка', 40053.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (54, 'Кладовщик · Герметики', 40054.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (55, 'Кладовщик · Сантехника', 40055.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (56, 'Кладовщик · Кровельные материалы', 40056.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (57, 'Кладовщик · Вентиляция', 40057.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (58, 'Кладовщик · Окна и двери', 40058.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (59, 'Кладовщик · Садовый инвентарь', 40059.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (60, 'Кладовщик · Расходные материалы', 40060.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (61, 'Оператор склада · Сухие смеси', 40061.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (62, 'Оператор склада · Листовые материалы', 40062.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (63, 'Оператор склада · Кирпич', 40063.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (64, 'Оператор склада · Крепёж', 40064.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (65, 'Оператор склада · Теплоизоляция', 40065.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (66, 'Оператор склада · Трубы', 40066.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (67, 'Оператор склада · Пиломатериалы', 40067.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (68, 'Оператор склада · Напольные покрытия', 40068.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (69, 'Оператор склада · Краски', 40069.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (70, 'Оператор склада · Электрика', 40070.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (71, 'Оператор склада · Ручной инструмент', 40071.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (72, 'Оператор склада · Строительные блоки', 40072.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (73, 'Оператор склада · Плитка', 40073.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (74, 'Оператор склада · Герметики', 40074.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (75, 'Оператор склада · Сантехника', 40075.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (76, 'Оператор склада · Кровельные материалы', 40076.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (77, 'Оператор склада · Вентиляция', 40077.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (78, 'Оператор склада · Окна и двери', 40078.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (79, 'Оператор склада · Садовый инвентарь', 40079.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (80, 'Оператор склада · Расходные материалы', 40080.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (81, 'Менеджер по закупкам · Сухие смеси', 40081.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (82, 'Менеджер по закупкам · Листовые материалы', 40082.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (83, 'Менеджер по закупкам · Кирпич', 40083.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (84, 'Менеджер по закупкам · Крепёж', 40084.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (85, 'Менеджер по закупкам · Теплоизоляция', 40085.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (86, 'Менеджер по закупкам · Трубы', 40086.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (87, 'Менеджер по закупкам · Пиломатериалы', 40087.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (88, 'Менеджер по закупкам · Напольные покрытия', 40088.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (89, 'Менеджер по закупкам · Краски', 40089.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (90, 'Менеджер по закупкам · Электрика', 40090.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (91, 'Менеджер по закупкам · Ручной инструмент', 40091.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (92, 'Менеджер по закупкам · Строительные блоки', 40092.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (93, 'Менеджер по закупкам · Плитка', 40093.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (94, 'Менеджер по закупкам · Герметики', 40094.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (95, 'Менеджер по закупкам · Сантехника', 40095.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (96, 'Менеджер по закупкам · Кровельные материалы', 40096.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (97, 'Менеджер по закупкам · Вентиляция', 40097.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (98, 'Менеджер по закупкам · Окна и двери', 40098.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (99, 'Менеджер по закупкам · Садовый инвентарь', 40099.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (100, 'Менеджер по закупкам · Расходные материалы', 40100.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (101, 'Менеджер по продажам · Сухие смеси', 40101.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (102, 'Менеджер по продажам · Листовые материалы', 40102.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (103, 'Менеджер по продажам · Кирпич', 40103.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (104, 'Менеджер по продажам · Крепёж', 40104.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (105, 'Менеджер по продажам · Теплоизоляция', 40105.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (106, 'Менеджер по продажам · Трубы', 40106.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (107, 'Менеджер по продажам · Пиломатериалы', 40107.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (108, 'Менеджер по продажам · Напольные покрытия', 40108.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (109, 'Менеджер по продажам · Краски', 40109.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (110, 'Менеджер по продажам · Электрика', 40110.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (111, 'Менеджер по продажам · Ручной инструмент', 40111.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (112, 'Менеджер по продажам · Строительные блоки', 40112.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (113, 'Менеджер по продажам · Плитка', 40113.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (114, 'Менеджер по продажам · Герметики', 40114.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (115, 'Менеджер по продажам · Сантехника', 40115.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (116, 'Менеджер по продажам · Кровельные материалы', 40116.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (117, 'Менеджер по продажам · Вентиляция', 40117.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (118, 'Менеджер по продажам · Окна и двери', 40118.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (119, 'Менеджер по продажам · Садовый инвентарь', 40119.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (120, 'Менеджер по продажам · Расходные материалы', 40120.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (121, 'Старший продавец · Сухие смеси', 40121.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (122, 'Старший продавец · Листовые материалы', 40122.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (123, 'Старший продавец · Кирпич', 40123.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (124, 'Старший продавец · Крепёж', 40124.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (125, 'Старший продавец · Теплоизоляция', 40125.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (126, 'Старший продавец · Трубы', 40126.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (127, 'Старший продавец · Пиломатериалы', 40127.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (128, 'Старший продавец · Напольные покрытия', 40128.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (129, 'Старший продавец · Краски', 40129.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (130, 'Старший продавец · Электрика', 40130.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (131, 'Старший продавец · Ручной инструмент', 40131.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (132, 'Старший продавец · Строительные блоки', 40132.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (133, 'Старший продавец · Плитка', 40133.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (134, 'Старший продавец · Герметики', 40134.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (135, 'Старший продавец · Сантехника', 40135.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (136, 'Старший продавец · Кровельные материалы', 40136.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (137, 'Старший продавец · Вентиляция', 40137.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (138, 'Старший продавец · Окна и двери', 40138.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (139, 'Старший продавец · Садовый инвентарь', 40139.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (140, 'Старший продавец · Расходные материалы', 40140.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (141, 'Комплектовщик · Сухие смеси', 40141.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (142, 'Комплектовщик · Листовые материалы', 40142.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (143, 'Комплектовщик · Кирпич', 40143.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (144, 'Комплектовщик · Крепёж', 40144.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (145, 'Комплектовщик · Теплоизоляция', 40145.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (146, 'Комплектовщик · Трубы', 40146.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (147, 'Комплектовщик · Пиломатериалы', 40147.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (148, 'Комплектовщик · Напольные покрытия', 40148.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (149, 'Комплектовщик · Краски', 40149.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (150, 'Комплектовщик · Электрика', 40150.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (151, 'Комплектовщик · Ручной инструмент', 40151.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (152, 'Комплектовщик · Строительные блоки', 40152.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (153, 'Комплектовщик · Плитка', 40153.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (154, 'Комплектовщик · Герметики', 40154.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (155, 'Комплектовщик · Сантехника', 40155.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (156, 'Комплектовщик · Кровельные материалы', 40156.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (157, 'Комплектовщик · Вентиляция', 40157.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (158, 'Комплектовщик · Окна и двери', 40158.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (159, 'Комплектовщик · Садовый инвентарь', 40159.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (160, 'Комплектовщик · Расходные материалы', 40160.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (161, 'Приёмщик · Сухие смеси', 40161.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (162, 'Приёмщик · Листовые материалы', 40162.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (163, 'Приёмщик · Кирпич', 40163.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (164, 'Приёмщик · Крепёж', 40164.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (165, 'Приёмщик · Теплоизоляция', 40165.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (166, 'Приёмщик · Трубы', 40166.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (167, 'Приёмщик · Пиломатериалы', 40167.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (168, 'Приёмщик · Напольные покрытия', 40168.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (169, 'Приёмщик · Краски', 40169.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (170, 'Приёмщик · Электрика', 40170.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (171, 'Приёмщик · Ручной инструмент', 40171.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (172, 'Приёмщик · Строительные блоки', 40172.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (173, 'Приёмщик · Плитка', 40173.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (174, 'Приёмщик · Герметики', 40174.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (175, 'Приёмщик · Сантехника', 40175.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (176, 'Приёмщик · Кровельные материалы', 40176.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (177, 'Приёмщик · Вентиляция', 40177.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (178, 'Приёмщик · Окна и двери', 40178.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (179, 'Приёмщик · Садовый инвентарь', 40179.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (180, 'Приёмщик · Расходные материалы', 40180.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (181, 'Товаровед · Сухие смеси', 40181.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (182, 'Товаровед · Листовые материалы', 40182.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (183, 'Товаровед · Кирпич', 40183.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (184, 'Товаровед · Крепёж', 40184.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (185, 'Товаровед · Теплоизоляция', 40185.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (186, 'Товаровед · Трубы', 40186.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (187, 'Товаровед · Пиломатериалы', 40187.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (188, 'Товаровед · Напольные покрытия', 40188.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (189, 'Товаровед · Краски', 40189.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (190, 'Товаровед · Электрика', 40190.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (191, 'Товаровед · Ручной инструмент', 40191.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (192, 'Товаровед · Строительные блоки', 40192.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (193, 'Товаровед · Плитка', 40193.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (194, 'Товаровед · Герметики', 40194.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (195, 'Товаровед · Сантехника', 40195.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (196, 'Товаровед · Кровельные материалы', 40196.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (197, 'Товаровед · Вентиляция', 40197.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (198, 'Товаровед · Окна и двери', 40198.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (199, 'Товаровед · Садовый инвентарь', 40199.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (200, 'Товаровед · Расходные материалы', 40200.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (201, 'Специалист по доставке · Сухие смеси', 40201.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (202, 'Специалист по доставке · Листовые материалы', 40202.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (203, 'Специалист по доставке · Кирпич', 40203.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (204, 'Специалист по доставке · Крепёж', 40204.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (205, 'Специалист по доставке · Теплоизоляция', 40205.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (206, 'Специалист по доставке · Трубы', 40206.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (207, 'Специалист по доставке · Пиломатериалы', 40207.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (208, 'Специалист по доставке · Напольные покрытия', 40208.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (209, 'Специалист по доставке · Краски', 40209.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (210, 'Специалист по доставке · Электрика', 40210.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (211, 'Специалист по доставке · Ручной инструмент', 40211.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (212, 'Специалист по доставке · Строительные блоки', 40212.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (213, 'Специалист по доставке · Плитка', 40213.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (214, 'Специалист по доставке · Герметики', 40214.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (215, 'Специалист по доставке · Сантехника', 40215.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (216, 'Специалист по доставке · Кровельные материалы', 40216.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (217, 'Специалист по доставке · Вентиляция', 40217.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (218, 'Специалист по доставке · Окна и двери', 40218.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (219, 'Специалист по доставке · Садовый инвентарь', 40219.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (220, 'Специалист по доставке · Расходные материалы', 40220.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (221, 'Контролёр качества · Сухие смеси', 40221.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (222, 'Контролёр качества · Листовые материалы', 40222.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (223, 'Контролёр качества · Кирпич', 40223.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (224, 'Контролёр качества · Крепёж', 40224.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (225, 'Контролёр качества · Теплоизоляция', 40225.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (226, 'Контролёр качества · Трубы', 40226.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (227, 'Контролёр качества · Пиломатериалы', 40227.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (228, 'Контролёр качества · Напольные покрытия', 40228.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (229, 'Контролёр качества · Краски', 40229.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (230, 'Контролёр качества · Электрика', 40230.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (231, 'Контролёр качества · Ручной инструмент', 40231.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (232, 'Контролёр качества · Строительные блоки', 40232.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (233, 'Контролёр качества · Плитка', 40233.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (234, 'Контролёр качества · Герметики', 40234.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (235, 'Контролёр качества · Сантехника', 40235.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (236, 'Контролёр качества · Кровельные материалы', 40236.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (237, 'Контролёр качества · Вентиляция', 40237.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (238, 'Контролёр качества · Окна и двери', 40238.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (239, 'Контролёр качества · Садовый инвентарь', 40239.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (240, 'Контролёр качества · Расходные материалы', 40240.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (241, 'Бригадир · Сухие смеси', 40241.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (242, 'Бригадир · Листовые материалы', 40242.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (243, 'Бригадир · Кирпич', 40243.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (244, 'Бригадир · Крепёж', 40244.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (245, 'Бригадир · Теплоизоляция', 40245.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (246, 'Бригадир · Трубы', 40246.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (247, 'Бригадир · Пиломатериалы', 40247.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (248, 'Бригадир · Напольные покрытия', 40248.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (249, 'Бригадир · Краски', 40249.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (250, 'Бригадир · Электрика', 40250.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (251, 'Бригадир · Ручной инструмент', 40251.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (252, 'Бригадир · Строительные блоки', 40252.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (253, 'Бригадир · Плитка', 40253.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (254, 'Бригадир · Герметики', 40254.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (255, 'Бригадир · Сантехника', 40255.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (256, 'Бригадир · Кровельные материалы', 40256.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (257, 'Бригадир · Вентиляция', 40257.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (258, 'Бригадир · Окна и двери', 40258.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (259, 'Бригадир · Садовый инвентарь', 40259.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (260, 'Бригадир · Расходные материалы', 40260.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (261, 'Оператор учёта · Сухие смеси', 40261.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (262, 'Оператор учёта · Листовые материалы', 40262.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (263, 'Оператор учёта · Кирпич', 40263.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (264, 'Оператор учёта · Крепёж', 40264.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (265, 'Оператор учёта · Теплоизоляция', 40265.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (266, 'Оператор учёта · Трубы', 40266.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (267, 'Оператор учёта · Пиломатериалы', 40267.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (268, 'Оператор учёта · Напольные покрытия', 40268.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (269, 'Оператор учёта · Краски', 40269.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (270, 'Оператор учёта · Электрика', 40270.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (271, 'Оператор учёта · Ручной инструмент', 40271.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (272, 'Оператор учёта · Строительные блоки', 40272.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (273, 'Оператор учёта · Плитка', 40273.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (274, 'Оператор учёта · Герметики', 40274.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (275, 'Оператор учёта · Сантехника', 40275.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (276, 'Оператор учёта · Кровельные материалы', 40276.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (277, 'Оператор учёта · Вентиляция', 40277.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (278, 'Оператор учёта · Окна и двери', 40278.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (279, 'Оператор учёта · Садовый инвентарь', 40279.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (280, 'Оператор учёта · Расходные материалы', 40280.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (281, 'Начальник отдела · Сухие смеси', 40281.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (282, 'Начальник отдела · Листовые материалы', 40282.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (283, 'Начальник отдела · Кирпич', 40283.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (284, 'Начальник отдела · Крепёж', 40284.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (285, 'Начальник отдела · Теплоизоляция', 40285.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (286, 'Начальник отдела · Трубы', 40286.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (287, 'Начальник отдела · Пиломатериалы', 40287.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (288, 'Начальник отдела · Напольные покрытия', 40288.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (289, 'Начальник отдела · Краски', 40289.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (290, 'Начальник отдела · Электрика', 40290.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (291, 'Начальник отдела · Ручной инструмент', 40291.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (292, 'Начальник отдела · Строительные блоки', 40292.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (293, 'Начальник отдела · Плитка', 40293.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (294, 'Начальник отдела · Герметики', 40294.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (295, 'Начальник отдела · Сантехника', 40295.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (296, 'Начальник отдела · Кровельные материалы', 40296.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (297, 'Начальник отдела · Вентиляция', 40297.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (298, 'Начальник отдела · Окна и двери', 40298.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (299, 'Начальник отдела · Садовый инвентарь', 40299.00);
INSERT INTO public.position_ref (position_id, name, salary) OVERRIDING SYSTEM VALUE VALUES (300, 'Начальник отдела · Расходные материалы', 40300.00);


--
-- Data for Name: product; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (62, 62, 'Саморез оцинкованный 3×25 мм', 162.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Цемент М500', 101.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (2, 2, 'Гипсокартон 12,5 мм', 102.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (3, 3, 'Кирпич строительный', 103.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (4, 4, 'Цемент М450, мешок 20 кг', 104.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (5, 5, 'Цемент М500, мешок 20 кг', 105.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (6, 6, 'Цемент М300, мешок 25 кг', 106.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (7, 7, 'Цемент М350, мешок 25 кг', 107.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (8, 8, 'Цемент М400, мешок 25 кг', 108.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (9, 9, 'Цемент М450, мешок 25 кг', 109.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (10, 10, 'Цемент М500, мешок 25 кг', 110.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (11, 11, 'Цемент М300, мешок 40 кг', 111.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (12, 12, 'Цемент М350, мешок 40 кг', 112.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (13, 13, 'Цемент М400, мешок 40 кг', 113.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (14, 14, 'Цемент М450, мешок 40 кг', 114.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (15, 15, 'Цемент М500, мешок 40 кг', 115.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (16, 16, 'Цемент М300, мешок 50 кг', 116.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (17, 17, 'Цемент М350, мешок 50 кг', 117.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (18, 18, 'Цемент М400, мешок 50 кг', 118.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (19, 19, 'Цемент М450, мешок 50 кг', 119.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (20, 20, 'Цемент М500, мешок 50 кг', 120.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (21, 21, 'Гипсокартон 2000×1200×6 мм', 121.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (22, 22, 'Гипсокартон 2000×1200×9 мм', 122.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (23, 23, 'Гипсокартон 2000×1200×12 мм', 123.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (24, 24, 'Гипсокартон 2000×1200×15 мм', 124.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (25, 25, 'Гипсокартон 2000×1200×18 мм', 125.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (26, 26, 'Гипсокартон 2500×1200×6 мм', 126.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (27, 27, 'Гипсокартон 2500×1200×9 мм', 127.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (28, 28, 'Гипсокартон 2500×1200×12 мм', 128.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (29, 29, 'Гипсокартон 2500×1200×15 мм', 129.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (30, 30, 'Гипсокартон 2500×1200×18 мм', 130.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (31, 31, 'Гипсокартон 2700×1200×6 мм', 131.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (32, 32, 'Гипсокартон 2700×1200×9 мм', 132.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (33, 33, 'Гипсокартон 2700×1200×12 мм', 133.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (34, 34, 'Гипсокартон 2700×1200×15 мм', 134.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (35, 35, 'Гипсокартон 2700×1200×18 мм', 135.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (36, 36, 'Гипсокартон 3000×1200×6 мм', 136.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (37, 37, 'Гипсокартон 3000×1200×9 мм', 137.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (38, 38, 'Гипсокартон 3000×1200×12 мм', 138.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (39, 39, 'Гипсокартон 3000×1200×15 мм', 139.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (40, 40, 'Гипсокартон 3000×1200×18 мм', 140.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (41, 41, 'Кирпич керамический красный, М100', 141.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (42, 42, 'Кирпич керамический красный, М125', 142.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (43, 43, 'Кирпич керамический красный, М150', 143.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (44, 44, 'Кирпич керамический красный, М175', 144.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (45, 45, 'Кирпич керамический красный, М200', 145.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (46, 46, 'Кирпич керамический терракотовый, М100', 146.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (47, 47, 'Кирпич керамический терракотовый, М125', 147.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (48, 48, 'Кирпич керамический терракотовый, М150', 148.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (49, 49, 'Кирпич керамический терракотовый, М175', 149.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (50, 50, 'Кирпич керамический терракотовый, М200', 150.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (51, 51, 'Кирпич керамический коричневый, М100', 151.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (52, 52, 'Кирпич керамический коричневый, М125', 152.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (53, 53, 'Кирпич керамический коричневый, М150', 153.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (54, 54, 'Кирпич керамический коричневый, М175', 154.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (55, 55, 'Кирпич керамический коричневый, М200', 155.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (56, 56, 'Кирпич керамический песочный, М100', 156.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (57, 57, 'Кирпич керамический песочный, М125', 157.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (58, 58, 'Кирпич керамический песочный, М150', 158.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (59, 59, 'Кирпич керамический песочный, М175', 159.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (60, 60, 'Кирпич керамический песочный, М200', 160.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (61, 61, 'Саморез оцинкованный 3×20 мм', 161.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (63, 63, 'Саморез оцинкованный 3×30 мм', 163.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (64, 64, 'Саморез оцинкованный 3×35 мм', 164.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (65, 65, 'Саморез оцинкованный 3×40 мм', 165.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (66, 66, 'Саморез оцинкованный 4×20 мм', 166.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (67, 67, 'Саморез оцинкованный 4×25 мм', 167.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (68, 68, 'Саморез оцинкованный 4×30 мм', 168.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (69, 69, 'Саморез оцинкованный 4×35 мм', 169.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (70, 70, 'Саморез оцинкованный 4×40 мм', 170.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (71, 71, 'Саморез оцинкованный 5×20 мм', 171.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (72, 72, 'Саморез оцинкованный 5×25 мм', 172.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (73, 73, 'Саморез оцинкованный 5×30 мм', 173.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (74, 74, 'Саморез оцинкованный 5×35 мм', 174.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (75, 75, 'Саморез оцинкованный 5×40 мм', 175.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (76, 76, 'Саморез оцинкованный 6×20 мм', 176.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (77, 77, 'Саморез оцинкованный 6×25 мм', 177.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (78, 78, 'Саморез оцинкованный 6×30 мм', 178.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (79, 79, 'Саморез оцинкованный 6×35 мм', 179.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (80, 80, 'Саморез оцинкованный 6×40 мм', 180.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (81, 81, 'Минеральная вата 50 мм, 30 кг/м³', 181.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (82, 82, 'Минеральная вата 75 мм, 30 кг/м³', 182.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (83, 83, 'Минеральная вата 100 мм, 30 кг/м³', 183.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (84, 84, 'Минеральная вата 125 мм, 30 кг/м³', 184.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (85, 85, 'Минеральная вата 150 мм, 30 кг/м³', 185.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (86, 86, 'Минеральная вата 50 мм, 40 кг/м³', 186.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (87, 87, 'Минеральная вата 75 мм, 40 кг/м³', 187.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (88, 88, 'Минеральная вата 100 мм, 40 кг/м³', 188.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (89, 89, 'Минеральная вата 125 мм, 40 кг/м³', 189.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (90, 90, 'Минеральная вата 150 мм, 40 кг/м³', 190.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (91, 91, 'Минеральная вата 50 мм, 50 кг/м³', 191.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (92, 92, 'Минеральная вата 75 мм, 50 кг/м³', 192.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (93, 93, 'Минеральная вата 100 мм, 50 кг/м³', 193.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (94, 94, 'Минеральная вата 125 мм, 50 кг/м³', 194.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (95, 95, 'Минеральная вата 150 мм, 50 кг/м³', 195.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (96, 96, 'Минеральная вата 50 мм, 60 кг/м³', 196.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (97, 97, 'Минеральная вата 75 мм, 60 кг/м³', 197.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (98, 98, 'Минеральная вата 100 мм, 60 кг/м³', 198.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (99, 99, 'Минеральная вата 125 мм, 60 кг/м³', 199.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (100, 100, 'Минеральная вата 150 мм, 60 кг/м³', 200.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (101, 101, 'Труба полипропиленовая 20 мм, 1 м', 201.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (102, 102, 'Труба полипропиленовая 25 мм, 1 м', 202.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (103, 103, 'Труба полипропиленовая 32 мм, 1 м', 203.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (104, 104, 'Труба полипропиленовая 40 мм, 1 м', 204.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (105, 105, 'Труба полипропиленовая 50 мм, 1 м', 205.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (106, 106, 'Труба полипропиленовая 20 мм, 2 м', 206.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (107, 107, 'Труба полипропиленовая 25 мм, 2 м', 207.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (108, 108, 'Труба полипропиленовая 32 мм, 2 м', 208.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (109, 109, 'Труба полипропиленовая 40 мм, 2 м', 209.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (110, 110, 'Труба полипропиленовая 50 мм, 2 м', 210.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (111, 111, 'Труба полипропиленовая 20 мм, 3 м', 211.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (112, 112, 'Труба полипропиленовая 25 мм, 3 м', 212.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (113, 113, 'Труба полипропиленовая 32 мм, 3 м', 213.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (114, 114, 'Труба полипропиленовая 40 мм, 3 м', 214.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (115, 115, 'Труба полипропиленовая 50 мм, 3 м', 215.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (116, 116, 'Труба полипропиленовая 20 мм, 4 м', 216.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (117, 117, 'Труба полипропиленовая 25 мм, 4 м', 217.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (118, 118, 'Труба полипропиленовая 32 мм, 4 м', 218.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (119, 119, 'Труба полипропиленовая 40 мм, 4 м', 219.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (120, 120, 'Труба полипропиленовая 50 мм, 4 м', 220.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (121, 121, 'Доска обрезная 20×100×3000 мм', 221.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (122, 122, 'Доска обрезная 25×100×3000 мм', 222.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (123, 123, 'Доска обрезная 30×100×3000 мм', 223.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (124, 124, 'Доска обрезная 35×100×3000 мм', 224.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (125, 125, 'Доска обрезная 40×100×3000 мм', 225.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (126, 126, 'Доска обрезная 20×125×3000 мм', 226.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (127, 127, 'Доска обрезная 25×125×3000 мм', 227.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (128, 128, 'Доска обрезная 30×125×3000 мм', 228.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (129, 129, 'Доска обрезная 35×125×3000 мм', 229.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (130, 130, 'Доска обрезная 40×125×3000 мм', 230.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (131, 131, 'Доска обрезная 20×150×3000 мм', 231.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (132, 132, 'Доска обрезная 25×150×3000 мм', 232.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (133, 133, 'Доска обрезная 30×150×3000 мм', 233.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (134, 134, 'Доска обрезная 35×150×3000 мм', 234.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (135, 135, 'Доска обрезная 40×150×3000 мм', 235.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (136, 136, 'Доска обрезная 20×175×3000 мм', 236.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (137, 137, 'Доска обрезная 25×175×3000 мм', 237.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (138, 138, 'Доска обрезная 30×175×3000 мм', 238.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (139, 139, 'Доска обрезная 35×175×3000 мм', 239.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (140, 140, 'Доска обрезная 40×175×3000 мм', 240.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (141, 141, 'Ламинат дуб, 7 мм', 241.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (142, 142, 'Ламинат дуб, 8 мм', 242.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (143, 143, 'Ламинат дуб, 9 мм', 243.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (144, 144, 'Ламинат дуб, 10 мм', 244.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (145, 145, 'Ламинат дуб, 11 мм', 245.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (146, 146, 'Ламинат ясень, 7 мм', 246.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (147, 147, 'Ламинат ясень, 8 мм', 247.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (148, 148, 'Ламинат ясень, 9 мм', 248.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (149, 149, 'Ламинат ясень, 10 мм', 249.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (150, 150, 'Ламинат ясень, 11 мм', 250.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (151, 151, 'Ламинат сосна, 7 мм', 251.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (152, 152, 'Ламинат сосна, 8 мм', 252.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (153, 153, 'Ламинат сосна, 9 мм', 253.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (154, 154, 'Ламинат сосна, 10 мм', 254.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (155, 155, 'Ламинат сосна, 11 мм', 255.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (156, 156, 'Ламинат орех, 7 мм', 256.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (157, 157, 'Ламинат орех, 8 мм', 257.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (158, 158, 'Ламинат орех, 9 мм', 258.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (159, 159, 'Ламинат орех, 10 мм', 259.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (160, 160, 'Ламинат орех, 11 мм', 260.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (161, 161, 'Краска акриловая белая, 1 л', 261.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (162, 162, 'Краска акриловая белая, 2 л', 262.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (163, 163, 'Краска акриловая белая, 3 л', 263.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (164, 164, 'Краска акриловая белая, 4 л', 264.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (165, 165, 'Краска акриловая белая, 5 л', 265.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (166, 166, 'Краска акриловая бежевая, 1 л', 266.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (167, 167, 'Краска акриловая бежевая, 2 л', 267.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (168, 168, 'Краска акриловая бежевая, 3 л', 268.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (169, 169, 'Краска акриловая бежевая, 4 л', 269.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (170, 170, 'Краска акриловая бежевая, 5 л', 270.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (171, 171, 'Краска акриловая серая, 1 л', 271.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (172, 172, 'Краска акриловая серая, 2 л', 272.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (173, 173, 'Краска акриловая серая, 3 л', 273.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (174, 174, 'Краска акриловая серая, 4 л', 274.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (175, 175, 'Краска акриловая серая, 5 л', 275.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (176, 176, 'Краска акриловая голубая, 1 л', 276.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (177, 177, 'Краска акриловая голубая, 2 л', 277.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (178, 178, 'Краска акриловая голубая, 3 л', 278.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (179, 179, 'Краска акриловая голубая, 4 л', 279.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (180, 180, 'Краска акриловая голубая, 5 л', 280.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (181, 181, 'Кабель ВВГнг 2×1.5 мм²', 281.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (182, 182, 'Кабель ВВГнг 2×2.5 мм²', 282.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (183, 183, 'Кабель ВВГнг 2×4 мм²', 283.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (184, 184, 'Кабель ВВГнг 2×6 мм²', 284.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (185, 185, 'Кабель ВВГнг 2×10 мм²', 285.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (186, 186, 'Кабель ВВГнг 3×1.5 мм²', 286.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (187, 187, 'Кабель ВВГнг 3×2.5 мм²', 287.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (188, 188, 'Кабель ВВГнг 3×4 мм²', 288.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (189, 189, 'Кабель ВВГнг 3×6 мм²', 289.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (190, 190, 'Кабель ВВГнг 3×10 мм²', 290.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (191, 191, 'Кабель ВВГнг 4×1.5 мм²', 291.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (192, 192, 'Кабель ВВГнг 4×2.5 мм²', 292.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (193, 193, 'Кабель ВВГнг 4×4 мм²', 293.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (194, 194, 'Кабель ВВГнг 4×6 мм²', 294.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (195, 195, 'Кабель ВВГнг 4×10 мм²', 295.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (196, 196, 'Кабель ВВГнг 5×1.5 мм²', 296.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (197, 197, 'Кабель ВВГнг 5×2.5 мм²', 297.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (198, 198, 'Кабель ВВГнг 5×4 мм²', 298.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (199, 199, 'Кабель ВВГнг 5×6 мм²', 299.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (200, 200, 'Кабель ВВГнг 5×10 мм²', 300.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (201, 201, 'Шпатель стальной, 50 мм', 301.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (202, 202, 'Шпатель стальной, 100 мм', 302.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (203, 203, 'Шпатель стальной, 150 мм', 303.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (204, 204, 'Шпатель стальной, 200 мм', 304.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (205, 205, 'Шпатель стальной, 250 мм', 305.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (206, 206, 'Шпатель фасадный, 50 мм', 306.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (207, 207, 'Шпатель фасадный, 100 мм', 307.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (208, 208, 'Шпатель фасадный, 150 мм', 308.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (209, 209, 'Шпатель фасадный, 200 мм', 309.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (210, 210, 'Шпатель фасадный, 250 мм', 310.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (211, 211, 'Шпатель малярный, 50 мм', 311.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (212, 212, 'Шпатель малярный, 100 мм', 312.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (213, 213, 'Шпатель малярный, 150 мм', 313.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (214, 214, 'Шпатель малярный, 200 мм', 314.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (215, 215, 'Шпатель малярный, 250 мм', 315.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (216, 216, 'Шпатель зубчатый, 50 мм', 316.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (217, 217, 'Шпатель зубчатый, 100 мм', 317.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (218, 218, 'Шпатель зубчатый, 150 мм', 318.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (219, 219, 'Шпатель зубчатый, 200 мм', 319.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (220, 220, 'Шпатель зубчатый, 250 мм', 320.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (221, 221, 'Газоблок D400, 600×250×100 мм', 321.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (222, 222, 'Газоблок D400, 600×250×150 мм', 322.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (223, 223, 'Газоблок D400, 600×250×200 мм', 323.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (224, 224, 'Газоблок D400, 600×250×250 мм', 324.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (225, 225, 'Газоблок D400, 600×250×300 мм', 325.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (226, 226, 'Газоблок D500, 600×250×100 мм', 326.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (227, 227, 'Газоблок D500, 600×250×150 мм', 327.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (228, 228, 'Газоблок D500, 600×250×200 мм', 328.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (229, 229, 'Газоблок D500, 600×250×250 мм', 329.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (230, 230, 'Газоблок D500, 600×250×300 мм', 330.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (231, 231, 'Газоблок D600, 600×250×100 мм', 331.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (232, 232, 'Газоблок D600, 600×250×150 мм', 332.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (233, 233, 'Газоблок D600, 600×250×200 мм', 333.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (234, 234, 'Газоблок D600, 600×250×250 мм', 334.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (235, 235, 'Газоблок D600, 600×250×300 мм', 335.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (236, 236, 'Газоблок D700, 600×250×100 мм', 336.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (237, 237, 'Газоблок D700, 600×250×150 мм', 337.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (238, 238, 'Газоблок D700, 600×250×200 мм', 338.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (239, 239, 'Газоблок D700, 600×250×250 мм', 339.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (240, 240, 'Газоблок D700, 600×250×300 мм', 340.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (241, 241, 'Плитка керамическая белая, 200×300 мм', 341.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (242, 242, 'Плитка керамическая белая, 250×300 мм', 342.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (243, 243, 'Плитка керамическая белая, 300×300 мм', 343.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (244, 244, 'Плитка керамическая белая, 350×300 мм', 344.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (245, 245, 'Плитка керамическая белая, 400×300 мм', 345.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (246, 246, 'Плитка керамическая серая, 200×300 мм', 346.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (247, 247, 'Плитка керамическая серая, 250×300 мм', 347.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (248, 248, 'Плитка керамическая серая, 300×300 мм', 348.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (249, 249, 'Плитка керамическая серая, 350×300 мм', 349.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (250, 250, 'Плитка керамическая серая, 400×300 мм', 350.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (251, 251, 'Плитка керамическая бежевая, 200×300 мм', 351.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (252, 252, 'Плитка керамическая бежевая, 250×300 мм', 352.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (253, 253, 'Плитка керамическая бежевая, 300×300 мм', 353.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (254, 254, 'Плитка керамическая бежевая, 350×300 мм', 354.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (255, 255, 'Плитка керамическая бежевая, 400×300 мм', 355.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (256, 256, 'Плитка керамическая песочная, 200×300 мм', 356.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (257, 257, 'Плитка керамическая песочная, 250×300 мм', 357.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (258, 258, 'Плитка керамическая песочная, 300×300 мм', 358.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (259, 259, 'Плитка керамическая песочная, 350×300 мм', 359.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (260, 260, 'Плитка керамическая песочная, 400×300 мм', 360.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (261, 261, 'Герметик силиконовый, белый', 361.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (262, 262, 'Герметик силиконовый, серый', 362.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (263, 263, 'Герметик силиконовый, бежевый', 363.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (264, 264, 'Герметик силиконовый, чёрный', 364.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (265, 265, 'Герметик силиконовый, прозрачный', 365.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (266, 266, 'Герметик акриловый, белый', 366.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (267, 267, 'Герметик акриловый, серый', 367.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (268, 268, 'Герметик акриловый, бежевый', 368.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (269, 269, 'Герметик акриловый, чёрный', 369.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (270, 270, 'Герметик акриловый, прозрачный', 370.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (271, 271, 'Герметик санитарный, белый', 371.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (272, 272, 'Герметик санитарный, серый', 372.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (273, 273, 'Герметик санитарный, бежевый', 373.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (274, 274, 'Герметик санитарный, чёрный', 374.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (275, 275, 'Герметик санитарный, прозрачный', 375.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (276, 276, 'Герметик кровельный, белый', 376.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (277, 277, 'Герметик кровельный, серый', 377.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (278, 278, 'Герметик кровельный, бежевый', 378.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (279, 279, 'Герметик кровельный, чёрный', 379.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (280, 280, 'Герметик кровельный, прозрачный', 380.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (281, 281, 'Муфта полипропиленовая, 20 мм', 381.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (282, 282, 'Муфта полипропиленовая, 25 мм', 382.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (283, 283, 'Муфта полипропиленовая, 32 мм', 383.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (284, 284, 'Муфта полипропиленовая, 40 мм', 384.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (285, 285, 'Муфта полипропиленовая, 50 мм', 385.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (286, 286, 'Муфта латунная, 20 мм', 386.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (287, 287, 'Муфта латунная, 25 мм', 387.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (288, 288, 'Муфта латунная, 32 мм', 388.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (289, 289, 'Муфта латунная, 40 мм', 389.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (290, 290, 'Муфта латунная, 50 мм', 390.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (291, 291, 'Муфта компрессионная, 20 мм', 391.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (292, 292, 'Муфта компрессионная, 25 мм', 392.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (293, 293, 'Муфта компрессионная, 32 мм', 393.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (294, 294, 'Муфта компрессионная, 40 мм', 394.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (295, 295, 'Муфта компрессионная, 50 мм', 395.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (296, 296, 'Муфта переходная, 20 мм', 396.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (297, 297, 'Муфта переходная, 25 мм', 397.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (298, 298, 'Муфта переходная, 32 мм', 398.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (299, 299, 'Муфта переходная, 40 мм', 399.00);
INSERT INTO public.product (product_id, category_id, name, price) OVERRIDING SYSTEM VALUE VALUES (300, 300, 'Муфта переходная, 50 мм', 400.00);


--
-- Data for Name: product_category; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (65, 'Крепёж — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (1, 'Сухие строительные смеси');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (2, 'Листовые материалы');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (3, 'Кирпич');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (4, 'Сухие смеси — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (5, 'Сухие смеси — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (6, 'Сухие смеси — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (7, 'Сухие смеси — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (8, 'Сухие смеси — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (9, 'Сухие смеси — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (10, 'Сухие смеси — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (11, 'Сухие смеси — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (12, 'Сухие смеси — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (13, 'Сухие смеси — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (14, 'Сухие смеси — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (15, 'Сухие смеси — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (16, 'Сухие смеси — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (17, 'Сухие смеси — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (18, 'Сухие смеси — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (19, 'Сухие смеси — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (20, 'Сухие смеси — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (21, 'Листовые материалы — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (22, 'Листовые материалы — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (23, 'Листовые материалы — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (24, 'Листовые материалы — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (25, 'Листовые материалы — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (26, 'Листовые материалы — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (27, 'Листовые материалы — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (28, 'Листовые материалы — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (29, 'Листовые материалы — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (30, 'Листовые материалы — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (31, 'Листовые материалы — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (32, 'Листовые материалы — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (33, 'Листовые материалы — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (34, 'Листовые материалы — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (35, 'Листовые материалы — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (36, 'Листовые материалы — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (37, 'Листовые материалы — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (38, 'Листовые материалы — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (39, 'Листовые материалы — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (40, 'Листовые материалы — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (41, 'Кирпич — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (42, 'Кирпич — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (43, 'Кирпич — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (44, 'Кирпич — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (45, 'Кирпич — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (46, 'Кирпич — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (47, 'Кирпич — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (48, 'Кирпич — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (49, 'Кирпич — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (50, 'Кирпич — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (51, 'Кирпич — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (52, 'Кирпич — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (53, 'Кирпич — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (54, 'Кирпич — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (55, 'Кирпич — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (56, 'Кирпич — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (57, 'Кирпич — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (58, 'Кирпич — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (59, 'Кирпич — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (60, 'Кирпич — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (61, 'Крепёж — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (62, 'Крепёж — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (63, 'Крепёж — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (64, 'Крепёж — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (66, 'Крепёж — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (67, 'Крепёж — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (68, 'Крепёж — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (69, 'Крепёж — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (70, 'Крепёж — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (71, 'Крепёж — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (72, 'Крепёж — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (73, 'Крепёж — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (74, 'Крепёж — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (75, 'Крепёж — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (76, 'Крепёж — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (77, 'Крепёж — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (78, 'Крепёж — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (79, 'Крепёж — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (80, 'Крепёж — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (81, 'Теплоизоляция — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (82, 'Теплоизоляция — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (83, 'Теплоизоляция — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (84, 'Теплоизоляция — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (85, 'Теплоизоляция — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (86, 'Теплоизоляция — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (87, 'Теплоизоляция — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (88, 'Теплоизоляция — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (89, 'Теплоизоляция — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (90, 'Теплоизоляция — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (91, 'Теплоизоляция — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (92, 'Теплоизоляция — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (93, 'Теплоизоляция — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (94, 'Теплоизоляция — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (95, 'Теплоизоляция — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (96, 'Теплоизоляция — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (97, 'Теплоизоляция — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (98, 'Теплоизоляция — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (99, 'Теплоизоляция — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (100, 'Теплоизоляция — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (101, 'Трубы — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (102, 'Трубы — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (103, 'Трубы — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (104, 'Трубы — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (105, 'Трубы — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (106, 'Трубы — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (107, 'Трубы — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (108, 'Трубы — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (109, 'Трубы — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (110, 'Трубы — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (111, 'Трубы — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (112, 'Трубы — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (113, 'Трубы — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (114, 'Трубы — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (115, 'Трубы — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (116, 'Трубы — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (117, 'Трубы — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (118, 'Трубы — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (119, 'Трубы — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (120, 'Трубы — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (121, 'Пиломатериалы — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (122, 'Пиломатериалы — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (123, 'Пиломатериалы — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (124, 'Пиломатериалы — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (125, 'Пиломатериалы — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (126, 'Пиломатериалы — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (127, 'Пиломатериалы — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (128, 'Пиломатериалы — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (129, 'Пиломатериалы — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (130, 'Пиломатериалы — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (131, 'Пиломатериалы — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (132, 'Пиломатериалы — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (133, 'Пиломатериалы — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (134, 'Пиломатериалы — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (135, 'Пиломатериалы — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (136, 'Пиломатериалы — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (137, 'Пиломатериалы — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (138, 'Пиломатериалы — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (139, 'Пиломатериалы — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (140, 'Пиломатериалы — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (141, 'Напольные покрытия — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (142, 'Напольные покрытия — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (143, 'Напольные покрытия — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (144, 'Напольные покрытия — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (145, 'Напольные покрытия — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (146, 'Напольные покрытия — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (147, 'Напольные покрытия — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (148, 'Напольные покрытия — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (149, 'Напольные покрытия — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (150, 'Напольные покрытия — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (151, 'Напольные покрытия — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (152, 'Напольные покрытия — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (153, 'Напольные покрытия — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (154, 'Напольные покрытия — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (155, 'Напольные покрытия — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (156, 'Напольные покрытия — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (157, 'Напольные покрытия — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (158, 'Напольные покрытия — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (159, 'Напольные покрытия — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (160, 'Напольные покрытия — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (161, 'Краски — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (162, 'Краски — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (163, 'Краски — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (164, 'Краски — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (165, 'Краски — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (166, 'Краски — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (167, 'Краски — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (168, 'Краски — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (169, 'Краски — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (170, 'Краски — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (171, 'Краски — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (172, 'Краски — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (173, 'Краски — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (174, 'Краски — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (175, 'Краски — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (176, 'Краски — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (177, 'Краски — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (178, 'Краски — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (179, 'Краски — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (180, 'Краски — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (181, 'Электрика — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (182, 'Электрика — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (183, 'Электрика — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (184, 'Электрика — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (185, 'Электрика — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (186, 'Электрика — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (187, 'Электрика — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (188, 'Электрика — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (189, 'Электрика — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (190, 'Электрика — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (191, 'Электрика — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (192, 'Электрика — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (193, 'Электрика — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (194, 'Электрика — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (195, 'Электрика — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (196, 'Электрика — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (197, 'Электрика — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (198, 'Электрика — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (199, 'Электрика — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (200, 'Электрика — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (201, 'Ручной инструмент — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (202, 'Ручной инструмент — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (203, 'Ручной инструмент — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (204, 'Ручной инструмент — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (205, 'Ручной инструмент — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (206, 'Ручной инструмент — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (207, 'Ручной инструмент — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (208, 'Ручной инструмент — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (209, 'Ручной инструмент — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (210, 'Ручной инструмент — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (211, 'Ручной инструмент — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (212, 'Ручной инструмент — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (213, 'Ручной инструмент — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (214, 'Ручной инструмент — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (215, 'Ручной инструмент — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (216, 'Ручной инструмент — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (217, 'Ручной инструмент — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (218, 'Ручной инструмент — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (219, 'Ручной инструмент — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (220, 'Ручной инструмент — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (221, 'Строительные блоки — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (222, 'Строительные блоки — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (223, 'Строительные блоки — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (224, 'Строительные блоки — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (225, 'Строительные блоки — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (226, 'Строительные блоки — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (227, 'Строительные блоки — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (228, 'Строительные блоки — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (229, 'Строительные блоки — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (230, 'Строительные блоки — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (231, 'Строительные блоки — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (232, 'Строительные блоки — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (233, 'Строительные блоки — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (234, 'Строительные блоки — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (235, 'Строительные блоки — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (236, 'Строительные блоки — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (237, 'Строительные блоки — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (238, 'Строительные блоки — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (239, 'Строительные блоки — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (240, 'Строительные блоки — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (241, 'Плитка — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (242, 'Плитка — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (243, 'Плитка — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (244, 'Плитка — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (245, 'Плитка — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (246, 'Плитка — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (247, 'Плитка — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (248, 'Плитка — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (249, 'Плитка — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (250, 'Плитка — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (251, 'Плитка — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (252, 'Плитка — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (253, 'Плитка — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (254, 'Плитка — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (255, 'Плитка — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (256, 'Плитка — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (257, 'Плитка — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (258, 'Плитка — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (259, 'Плитка — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (260, 'Плитка — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (261, 'Герметики — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (262, 'Герметики — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (263, 'Герметики — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (264, 'Герметики — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (265, 'Герметики — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (266, 'Герметики — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (267, 'Герметики — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (268, 'Герметики — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (269, 'Герметики — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (270, 'Герметики — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (271, 'Герметики — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (272, 'Герметики — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (273, 'Герметики — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (274, 'Герметики — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (275, 'Герметики — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (276, 'Герметики — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (277, 'Герметики — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (278, 'Герметики — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (279, 'Герметики — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (280, 'Герметики — Для склада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (281, 'Сантехника — Для ремонта');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (282, 'Сантехника — Для отделки');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (283, 'Сантехника — Для строительства');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (284, 'Сантехника — Для монтажа');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (285, 'Сантехника — Для внутренних работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (286, 'Сантехника — Для наружных работ');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (287, 'Сантехника — Для мастерской');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (288, 'Сантехника — Для кухни');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (289, 'Сантехника — Для ванной');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (290, 'Сантехника — Для дачи');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (291, 'Сантехника — Для фасада');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (292, 'Сантехника — Для стен');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (293, 'Сантехника — Для пола');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (294, 'Сантехника — Для потолка');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (295, 'Сантехника — Для перегородок');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (296, 'Сантехника — Для подсобных помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (297, 'Сантехника — Для жилых помещений');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (298, 'Сантехника — Для гаража');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (299, 'Сантехника — Для балкона');
INSERT INTO public.product_category (category_id, name) OVERRIDING SYSTEM VALUE VALUES (300, 'Сантехника — Для склада');


--
-- Data for Name: return_doc; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (2, 2, 2, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (3, 3, 3, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (4, 4, 4, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (5, 5, 5, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (6, 6, 6, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (7, 7, 7, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (8, 8, 8, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (9, 9, 9, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (10, 10, 10, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (11, 11, 11, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (12, 12, 12, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (13, 13, 13, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (14, 14, 14, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (15, 15, 15, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (16, 16, 16, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (17, 17, 17, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (18, 18, 18, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (19, 19, 19, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (20, 20, 20, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (21, 21, 21, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (22, 22, 22, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (23, 23, 23, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (24, 24, 24, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (25, 25, 25, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (26, 26, 26, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (27, 27, 27, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (28, 28, 28, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (29, 29, 29, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (30, 30, 30, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (31, 31, 31, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (32, 32, 32, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (33, 33, 33, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (34, 34, 34, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (35, 35, 35, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (36, 36, 36, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (37, 37, 37, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (38, 38, 38, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (39, 39, 39, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (40, 40, 40, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (41, 41, 41, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (42, 42, 42, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (43, 43, 43, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (44, 44, 44, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (45, 45, 45, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (46, 46, 46, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (47, 47, 47, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (48, 48, 48, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (49, 49, 49, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (50, 50, 50, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (51, 51, 51, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (52, 52, 52, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (53, 53, 53, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (54, 54, 54, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (55, 55, 55, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (56, 56, 56, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (57, 57, 57, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (58, 58, 58, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (59, 59, 59, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (60, 60, 60, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (61, 61, 61, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (62, 62, 62, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (63, 63, 63, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (64, 64, 64, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (65, 65, 65, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (66, 66, 66, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (67, 67, 67, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (68, 68, 68, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (69, 69, 69, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (70, 70, 70, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (71, 71, 71, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (72, 72, 72, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (73, 73, 73, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (74, 74, 74, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (75, 75, 75, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (76, 76, 76, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (77, 77, 77, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (78, 78, 78, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (79, 79, 79, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (80, 80, 80, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (81, 81, 81, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (82, 82, 82, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (83, 83, 83, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (84, 84, 84, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (85, 85, 85, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (86, 86, 86, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (87, 87, 87, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (88, 88, 88, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (89, 89, 89, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (90, 90, 90, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (91, 91, 91, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (92, 92, 92, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (93, 93, 93, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (94, 94, 94, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (95, 95, 95, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (96, 96, 96, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (97, 97, 97, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (98, 98, 98, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (99, 99, 99, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (100, 100, 100, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (101, 101, 101, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (102, 102, 102, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (103, 103, 103, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (104, 104, 104, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (105, 105, 105, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (106, 106, 106, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (107, 107, 107, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (108, 108, 108, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (109, 109, 109, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (110, 110, 110, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (111, 111, 111, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (112, 112, 112, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (113, 113, 113, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (114, 114, 114, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (115, 115, 115, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (116, 116, 116, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (117, 117, 117, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (118, 118, 118, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (119, 119, 119, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (120, 120, 120, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (121, 121, 121, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (122, 122, 122, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (123, 123, 123, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (124, 124, 124, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (125, 125, 125, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (126, 126, 126, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (127, 127, 127, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (128, 128, 128, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (129, 129, 129, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (130, 130, 130, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (131, 131, 131, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (132, 132, 132, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (133, 133, 133, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (134, 134, 134, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (135, 135, 135, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (136, 136, 136, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (137, 137, 137, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (138, 138, 138, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (139, 139, 139, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (140, 140, 140, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (141, 141, 141, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (142, 142, 142, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (143, 143, 143, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (144, 144, 144, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (145, 145, 145, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (146, 146, 146, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (147, 147, 147, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (148, 148, 148, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (149, 149, 149, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (150, 150, 150, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (151, 151, 151, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (152, 152, 152, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (153, 153, 153, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (154, 154, 154, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (155, 155, 155, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (156, 156, 156, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (157, 157, 157, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (158, 158, 158, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (159, 159, 159, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (160, 160, 160, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (161, 161, 161, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (162, 162, 162, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (163, 163, 163, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (164, 164, 164, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (165, 165, 165, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (166, 166, 166, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (167, 167, 167, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (168, 168, 168, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (169, 169, 169, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (170, 170, 170, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (171, 171, 171, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (172, 172, 172, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (173, 173, 173, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (174, 174, 174, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (175, 175, 175, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (176, 176, 176, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (177, 177, 177, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (178, 178, 178, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (179, 179, 179, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (180, 180, 180, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (181, 181, 181, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (182, 182, 182, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (183, 183, 183, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (184, 184, 184, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (185, 185, 185, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (186, 186, 186, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (187, 187, 187, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (188, 188, 188, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (189, 189, 189, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (190, 190, 190, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (191, 191, 191, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (192, 192, 192, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (193, 193, 193, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (194, 194, 194, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (195, 195, 195, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (196, 196, 196, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (197, 197, 197, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (198, 198, 198, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (199, 199, 199, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (200, 200, 200, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (201, 201, 201, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (202, 202, 202, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (203, 203, 203, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (204, 204, 204, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (205, 205, 205, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (206, 206, 206, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (207, 207, 207, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (208, 208, 208, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (209, 209, 209, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (210, 210, 210, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (211, 211, 211, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (212, 212, 212, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (213, 213, 213, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (214, 214, 214, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (215, 215, 215, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (216, 216, 216, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (217, 217, 217, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (218, 218, 218, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (219, 219, 219, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (220, 220, 220, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (221, 221, 221, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (222, 222, 222, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (223, 223, 223, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (224, 224, 224, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (225, 225, 225, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (226, 226, 226, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (227, 227, 227, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (228, 228, 228, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (229, 229, 229, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (230, 230, 230, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (231, 231, 231, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (232, 232, 232, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (233, 233, 233, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (234, 234, 234, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (235, 235, 235, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (236, 236, 236, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (237, 237, 237, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (238, 238, 238, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (239, 239, 239, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (240, 240, 240, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (241, 241, 241, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (242, 242, 242, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (243, 243, 243, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (244, 244, 244, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (245, 245, 245, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (246, 246, 246, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (247, 247, 247, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (248, 248, 248, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (249, 249, 249, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (250, 250, 250, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (251, 251, 251, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (252, 252, 252, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (253, 253, 253, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (254, 254, 254, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (255, 255, 255, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (256, 256, 256, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (257, 257, 257, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (258, 258, 258, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (259, 259, 259, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (260, 260, 260, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (261, 261, 261, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (262, 262, 262, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (263, 263, 263, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (264, 264, 264, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (265, 265, 265, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (266, 266, 266, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (267, 267, 267, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (268, 268, 268, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (269, 269, 269, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (270, 270, 270, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (271, 271, 271, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (272, 272, 272, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (273, 273, 273, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (274, 274, 274, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (275, 275, 275, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (276, 276, 276, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (277, 277, 277, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (278, 278, 278, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (279, 279, 279, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (280, 280, 280, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (281, 281, 281, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (282, 282, 282, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (283, 283, 283, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (284, 284, 284, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (285, 285, 285, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (286, 286, 286, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (287, 287, 287, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (288, 288, 288, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (289, 289, 289, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (290, 290, 290, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (291, 291, 291, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (292, 292, 292, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (293, 293, 293, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (294, 294, 294, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (295, 295, 295, '2026-10-21');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (296, 296, 296, '2026-10-22');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (297, 297, 297, '2026-10-23');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (298, 298, 298, '2026-10-24');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (299, 299, 299, '2026-10-25');
INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date) OVERRIDING SYSTEM VALUE VALUES (300, 300, 300, '2026-10-21');


--
-- Data for Name: return_product; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1, 1.00, 101.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (2, 2, 2, 1.00, 102.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (3, 3, 3, 1.00, 103.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (4, 4, 4, 1.00, 104.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (5, 5, 5, 1.00, 105.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (6, 6, 6, 1.00, 106.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (7, 7, 7, 1.00, 107.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (8, 8, 8, 1.00, 108.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (9, 9, 9, 1.00, 109.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (10, 10, 10, 1.00, 110.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (11, 11, 11, 1.00, 111.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (12, 12, 12, 1.00, 112.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (13, 13, 13, 1.00, 113.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (14, 14, 14, 1.00, 114.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (15, 15, 15, 1.00, 115.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (16, 16, 16, 1.00, 116.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (17, 17, 17, 1.00, 117.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (18, 18, 18, 1.00, 118.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (19, 19, 19, 1.00, 119.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (20, 20, 20, 1.00, 120.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (21, 21, 21, 1.00, 121.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (22, 22, 22, 1.00, 122.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (23, 23, 23, 1.00, 123.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (24, 24, 24, 1.00, 124.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (25, 25, 25, 1.00, 125.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (26, 26, 26, 1.00, 126.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (27, 27, 27, 1.00, 127.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (28, 28, 28, 1.00, 128.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (29, 29, 29, 1.00, 129.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (30, 30, 30, 1.00, 130.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (31, 31, 31, 1.00, 131.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (32, 32, 32, 1.00, 132.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (33, 33, 33, 1.00, 133.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (34, 34, 34, 1.00, 134.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (35, 35, 35, 1.00, 135.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (36, 36, 36, 1.00, 136.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (37, 37, 37, 1.00, 137.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (38, 38, 38, 1.00, 138.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (39, 39, 39, 1.00, 139.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (40, 40, 40, 1.00, 140.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (41, 41, 41, 1.00, 141.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (42, 42, 42, 1.00, 142.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (43, 43, 43, 1.00, 143.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (44, 44, 44, 1.00, 144.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (45, 45, 45, 1.00, 145.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (46, 46, 46, 1.00, 146.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (47, 47, 47, 1.00, 147.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (48, 48, 48, 1.00, 148.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (49, 49, 49, 1.00, 149.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (50, 50, 50, 1.00, 150.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (51, 51, 51, 1.00, 151.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (52, 52, 52, 1.00, 152.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (53, 53, 53, 1.00, 153.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (54, 54, 54, 1.00, 154.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (55, 55, 55, 1.00, 155.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (56, 56, 56, 1.00, 156.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (57, 57, 57, 1.00, 157.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (58, 58, 58, 1.00, 158.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (59, 59, 59, 1.00, 159.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (60, 60, 60, 1.00, 160.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (61, 61, 61, 1.00, 161.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (62, 62, 62, 1.00, 162.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (63, 63, 63, 1.00, 163.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (64, 64, 64, 1.00, 164.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (65, 65, 65, 1.00, 165.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (66, 66, 66, 1.00, 166.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (67, 67, 67, 1.00, 167.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (68, 68, 68, 1.00, 168.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (69, 69, 69, 1.00, 169.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (70, 70, 70, 1.00, 170.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (71, 71, 71, 1.00, 171.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (72, 72, 72, 1.00, 172.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (73, 73, 73, 1.00, 173.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (74, 74, 74, 1.00, 174.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (75, 75, 75, 1.00, 175.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (76, 76, 76, 1.00, 176.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (77, 77, 77, 1.00, 177.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (78, 78, 78, 1.00, 178.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (79, 79, 79, 1.00, 179.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (80, 80, 80, 1.00, 180.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (81, 81, 81, 1.00, 181.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (82, 82, 82, 1.00, 182.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (83, 83, 83, 1.00, 183.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (84, 84, 84, 1.00, 184.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (85, 85, 85, 1.00, 185.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (86, 86, 86, 1.00, 186.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (87, 87, 87, 1.00, 187.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (88, 88, 88, 1.00, 188.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (89, 89, 89, 1.00, 189.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (90, 90, 90, 1.00, 190.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (91, 91, 91, 1.00, 191.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (92, 92, 92, 1.00, 192.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (93, 93, 93, 1.00, 193.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (94, 94, 94, 1.00, 194.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (95, 95, 95, 1.00, 195.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (96, 96, 96, 1.00, 196.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (97, 97, 97, 1.00, 197.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (98, 98, 98, 1.00, 198.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (99, 99, 99, 1.00, 199.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (100, 100, 100, 1.00, 200.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (101, 101, 101, 1.00, 201.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (102, 102, 102, 1.00, 202.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (103, 103, 103, 1.00, 203.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (104, 104, 104, 1.00, 204.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (105, 105, 105, 1.00, 205.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (106, 106, 106, 1.00, 206.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (107, 107, 107, 1.00, 207.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (108, 108, 108, 1.00, 208.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (109, 109, 109, 1.00, 209.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (110, 110, 110, 1.00, 210.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (111, 111, 111, 1.00, 211.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (112, 112, 112, 1.00, 212.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (113, 113, 113, 1.00, 213.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (114, 114, 114, 1.00, 214.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (115, 115, 115, 1.00, 215.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (116, 116, 116, 1.00, 216.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (117, 117, 117, 1.00, 217.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (118, 118, 118, 1.00, 218.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (119, 119, 119, 1.00, 219.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (120, 120, 120, 1.00, 220.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (121, 121, 121, 1.00, 221.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (122, 122, 122, 1.00, 222.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (123, 123, 123, 1.00, 223.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (124, 124, 124, 1.00, 224.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (125, 125, 125, 1.00, 225.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (126, 126, 126, 1.00, 226.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (127, 127, 127, 1.00, 227.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (128, 128, 128, 1.00, 228.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (129, 129, 129, 1.00, 229.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (130, 130, 130, 1.00, 230.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (131, 131, 131, 1.00, 231.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (132, 132, 132, 1.00, 232.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (133, 133, 133, 1.00, 233.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (134, 134, 134, 1.00, 234.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (135, 135, 135, 1.00, 235.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (136, 136, 136, 1.00, 236.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (137, 137, 137, 1.00, 237.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (138, 138, 138, 1.00, 238.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (139, 139, 139, 1.00, 239.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (140, 140, 140, 1.00, 240.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (141, 141, 141, 1.00, 241.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (142, 142, 142, 1.00, 242.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (143, 143, 143, 1.00, 243.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (144, 144, 144, 1.00, 244.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (145, 145, 145, 1.00, 245.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (146, 146, 146, 1.00, 246.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (147, 147, 147, 1.00, 247.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (148, 148, 148, 1.00, 248.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (149, 149, 149, 1.00, 249.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (150, 150, 150, 1.00, 250.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (151, 151, 151, 1.00, 251.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (152, 152, 152, 1.00, 252.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (153, 153, 153, 1.00, 253.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (154, 154, 154, 1.00, 254.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (155, 155, 155, 1.00, 255.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (156, 156, 156, 1.00, 256.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (157, 157, 157, 1.00, 257.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (158, 158, 158, 1.00, 258.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (159, 159, 159, 1.00, 259.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (160, 160, 160, 1.00, 260.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (161, 161, 161, 1.00, 261.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (162, 162, 162, 1.00, 262.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (163, 163, 163, 1.00, 263.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (164, 164, 164, 1.00, 264.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (165, 165, 165, 1.00, 265.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (166, 166, 166, 1.00, 266.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (167, 167, 167, 1.00, 267.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (168, 168, 168, 1.00, 268.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (169, 169, 169, 1.00, 269.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (170, 170, 170, 1.00, 270.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (171, 171, 171, 1.00, 271.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (172, 172, 172, 1.00, 272.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (173, 173, 173, 1.00, 273.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (174, 174, 174, 1.00, 274.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (175, 175, 175, 1.00, 275.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (176, 176, 176, 1.00, 276.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (177, 177, 177, 1.00, 277.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (178, 178, 178, 1.00, 278.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (179, 179, 179, 1.00, 279.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (180, 180, 180, 1.00, 280.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (181, 181, 181, 1.00, 281.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (182, 182, 182, 1.00, 282.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (183, 183, 183, 1.00, 283.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (184, 184, 184, 1.00, 284.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (185, 185, 185, 1.00, 285.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (186, 186, 186, 1.00, 286.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (187, 187, 187, 1.00, 287.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (188, 188, 188, 1.00, 288.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (189, 189, 189, 1.00, 289.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (190, 190, 190, 1.00, 290.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (191, 191, 191, 1.00, 291.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (192, 192, 192, 1.00, 292.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (193, 193, 193, 1.00, 293.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (194, 194, 194, 1.00, 294.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (195, 195, 195, 1.00, 295.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (196, 196, 196, 1.00, 296.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (197, 197, 197, 1.00, 297.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (198, 198, 198, 1.00, 298.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (199, 199, 199, 1.00, 299.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (200, 200, 200, 1.00, 300.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (201, 201, 201, 1.00, 301.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (202, 202, 202, 1.00, 302.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (203, 203, 203, 1.00, 303.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (204, 204, 204, 1.00, 304.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (205, 205, 205, 1.00, 305.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (206, 206, 206, 1.00, 306.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (207, 207, 207, 1.00, 307.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (208, 208, 208, 1.00, 308.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (209, 209, 209, 1.00, 309.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (210, 210, 210, 1.00, 310.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (211, 211, 211, 1.00, 311.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (212, 212, 212, 1.00, 312.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (213, 213, 213, 1.00, 313.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (214, 214, 214, 1.00, 314.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (215, 215, 215, 1.00, 315.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (216, 216, 216, 1.00, 316.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (217, 217, 217, 1.00, 317.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (218, 218, 218, 1.00, 318.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (219, 219, 219, 1.00, 319.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (220, 220, 220, 1.00, 320.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (221, 221, 221, 1.00, 321.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (222, 222, 222, 1.00, 322.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (223, 223, 223, 1.00, 323.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (224, 224, 224, 1.00, 324.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (225, 225, 225, 1.00, 325.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (226, 226, 226, 1.00, 326.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (227, 227, 227, 1.00, 327.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (228, 228, 228, 1.00, 328.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (229, 229, 229, 1.00, 329.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (230, 230, 230, 1.00, 330.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (231, 231, 231, 1.00, 331.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (232, 232, 232, 1.00, 332.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (233, 233, 233, 1.00, 333.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (234, 234, 234, 1.00, 334.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (235, 235, 235, 1.00, 335.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (236, 236, 236, 1.00, 336.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (237, 237, 237, 1.00, 337.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (238, 238, 238, 1.00, 338.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (239, 239, 239, 1.00, 339.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (240, 240, 240, 1.00, 340.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (241, 241, 241, 1.00, 341.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (242, 242, 242, 1.00, 342.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (243, 243, 243, 1.00, 343.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (244, 244, 244, 1.00, 344.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (245, 245, 245, 1.00, 345.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (246, 246, 246, 1.00, 346.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (247, 247, 247, 1.00, 347.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (248, 248, 248, 1.00, 348.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (249, 249, 249, 1.00, 349.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (250, 250, 250, 1.00, 350.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (251, 251, 251, 1.00, 351.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (252, 252, 252, 1.00, 352.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (253, 253, 253, 1.00, 353.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (254, 254, 254, 1.00, 354.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (255, 255, 255, 1.00, 355.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (256, 256, 256, 1.00, 356.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (257, 257, 257, 1.00, 357.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (258, 258, 258, 1.00, 358.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (259, 259, 259, 1.00, 359.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (260, 260, 260, 1.00, 360.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (261, 261, 261, 1.00, 361.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (262, 262, 262, 1.00, 362.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (263, 263, 263, 1.00, 363.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (264, 264, 264, 1.00, 364.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (265, 265, 265, 1.00, 365.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (266, 266, 266, 1.00, 366.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (267, 267, 267, 1.00, 367.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (268, 268, 268, 1.00, 368.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (269, 269, 269, 1.00, 369.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (270, 270, 270, 1.00, 370.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (271, 271, 271, 1.00, 371.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (272, 272, 272, 1.00, 372.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (273, 273, 273, 1.00, 373.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (274, 274, 274, 1.00, 374.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (275, 275, 275, 1.00, 375.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (276, 276, 276, 1.00, 376.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (277, 277, 277, 1.00, 377.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (278, 278, 278, 1.00, 378.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (279, 279, 279, 1.00, 379.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (280, 280, 280, 1.00, 380.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (281, 281, 281, 1.00, 381.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (282, 282, 282, 1.00, 382.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (283, 283, 283, 1.00, 383.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (284, 284, 284, 1.00, 384.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (285, 285, 285, 1.00, 385.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (286, 286, 286, 1.00, 386.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (287, 287, 287, 1.00, 387.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (288, 288, 288, 1.00, 388.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (289, 289, 289, 1.00, 389.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (290, 290, 290, 1.00, 390.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (291, 291, 291, 1.00, 391.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (292, 292, 292, 1.00, 392.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (293, 293, 293, 1.00, 393.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (294, 294, 294, 1.00, 394.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (295, 295, 295, 1.00, 395.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (296, 296, 296, 1.00, 396.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (297, 297, 297, 1.00, 397.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (298, 298, 298, 1.00, 398.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (299, 299, 299, 1.00, 399.00);
INSERT INTO public.return_product (record_id, return_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (300, 300, 300, 1.00, 400.00);


--
-- Data for Name: sale; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (1, 1, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (2, 2, '2026-10-03', 'безналичные', '**** **** **** 0002');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (3, 3, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (4, 4, '2026-10-05', 'безналичные', '**** **** **** 0004');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (5, 5, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (6, 6, '2026-10-07', 'безналичные', '**** **** **** 0006');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (7, 7, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (8, 8, '2026-10-09', 'безналичные', '**** **** **** 0008');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (9, 9, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (10, 10, '2026-10-11', 'безналичные', '**** **** **** 0010');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (11, 11, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (12, 12, '2026-10-13', 'безналичные', '**** **** **** 0012');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (13, 13, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (14, 14, '2026-10-15', 'безналичные', '**** **** **** 0014');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (15, 15, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (16, 16, '2026-10-17', 'безналичные', '**** **** **** 0016');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (17, 17, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (18, 18, '2026-10-19', 'безналичные', '**** **** **** 0018');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (19, 19, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (20, 20, '2026-10-01', 'безналичные', '**** **** **** 0020');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (21, 21, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (22, 22, '2026-10-03', 'безналичные', '**** **** **** 0022');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (23, 23, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (24, 24, '2026-10-05', 'безналичные', '**** **** **** 0024');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (25, 25, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (26, 26, '2026-10-07', 'безналичные', '**** **** **** 0026');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (27, 27, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (28, 28, '2026-10-09', 'безналичные', '**** **** **** 0028');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (29, 29, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (30, 30, '2026-10-11', 'безналичные', '**** **** **** 0030');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (31, 31, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (32, 32, '2026-10-13', 'безналичные', '**** **** **** 0032');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (33, 33, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (34, 34, '2026-10-15', 'безналичные', '**** **** **** 0034');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (35, 35, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (36, 36, '2026-10-17', 'безналичные', '**** **** **** 0036');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (37, 37, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (38, 38, '2026-10-19', 'безналичные', '**** **** **** 0038');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (39, 39, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (40, 40, '2026-10-01', 'безналичные', '**** **** **** 0040');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (41, 41, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (42, 42, '2026-10-03', 'безналичные', '**** **** **** 0042');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (43, 43, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (44, 44, '2026-10-05', 'безналичные', '**** **** **** 0044');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (45, 45, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (46, 46, '2026-10-07', 'безналичные', '**** **** **** 0046');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (47, 47, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (48, 48, '2026-10-09', 'безналичные', '**** **** **** 0048');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (49, 49, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (50, 50, '2026-10-11', 'безналичные', '**** **** **** 0050');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (51, 51, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (52, 52, '2026-10-13', 'безналичные', '**** **** **** 0052');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (53, 53, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (54, 54, '2026-10-15', 'безналичные', '**** **** **** 0054');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (55, 55, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (56, 56, '2026-10-17', 'безналичные', '**** **** **** 0056');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (57, 57, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (58, 58, '2026-10-19', 'безналичные', '**** **** **** 0058');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (59, 59, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (60, 60, '2026-10-01', 'безналичные', '**** **** **** 0060');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (61, 61, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (62, 62, '2026-10-03', 'безналичные', '**** **** **** 0062');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (63, 63, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (64, 64, '2026-10-05', 'безналичные', '**** **** **** 0064');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (65, 65, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (66, 66, '2026-10-07', 'безналичные', '**** **** **** 0066');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (67, 67, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (68, 68, '2026-10-09', 'безналичные', '**** **** **** 0068');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (69, 69, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (70, 70, '2026-10-11', 'безналичные', '**** **** **** 0070');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (71, 71, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (72, 72, '2026-10-13', 'безналичные', '**** **** **** 0072');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (73, 73, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (74, 74, '2026-10-15', 'безналичные', '**** **** **** 0074');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (75, 75, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (76, 76, '2026-10-17', 'безналичные', '**** **** **** 0076');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (77, 77, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (78, 78, '2026-10-19', 'безналичные', '**** **** **** 0078');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (79, 79, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (80, 80, '2026-10-01', 'безналичные', '**** **** **** 0080');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (81, 81, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (82, 82, '2026-10-03', 'безналичные', '**** **** **** 0082');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (83, 83, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (84, 84, '2026-10-05', 'безналичные', '**** **** **** 0084');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (85, 85, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (86, 86, '2026-10-07', 'безналичные', '**** **** **** 0086');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (87, 87, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (88, 88, '2026-10-09', 'безналичные', '**** **** **** 0088');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (89, 89, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (90, 90, '2026-10-11', 'безналичные', '**** **** **** 0090');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (91, 91, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (92, 92, '2026-10-13', 'безналичные', '**** **** **** 0092');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (93, 93, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (94, 94, '2026-10-15', 'безналичные', '**** **** **** 0094');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (95, 95, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (96, 96, '2026-10-17', 'безналичные', '**** **** **** 0096');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (97, 97, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (98, 98, '2026-10-19', 'безналичные', '**** **** **** 0098');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (99, 99, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (100, 100, '2026-10-01', 'безналичные', '**** **** **** 0100');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (101, 101, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (102, 102, '2026-10-03', 'безналичные', '**** **** **** 0102');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (103, 103, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (104, 104, '2026-10-05', 'безналичные', '**** **** **** 0104');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (105, 105, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (106, 106, '2026-10-07', 'безналичные', '**** **** **** 0106');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (107, 107, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (108, 108, '2026-10-09', 'безналичные', '**** **** **** 0108');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (109, 109, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (110, 110, '2026-10-11', 'безналичные', '**** **** **** 0110');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (111, 111, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (112, 112, '2026-10-13', 'безналичные', '**** **** **** 0112');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (113, 113, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (114, 114, '2026-10-15', 'безналичные', '**** **** **** 0114');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (115, 115, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (116, 116, '2026-10-17', 'безналичные', '**** **** **** 0116');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (117, 117, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (118, 118, '2026-10-19', 'безналичные', '**** **** **** 0118');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (119, 119, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (120, 120, '2026-10-01', 'безналичные', '**** **** **** 0120');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (121, 121, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (122, 122, '2026-10-03', 'безналичные', '**** **** **** 0122');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (123, 123, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (124, 124, '2026-10-05', 'безналичные', '**** **** **** 0124');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (125, 125, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (126, 126, '2026-10-07', 'безналичные', '**** **** **** 0126');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (127, 127, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (128, 128, '2026-10-09', 'безналичные', '**** **** **** 0128');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (129, 129, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (130, 130, '2026-10-11', 'безналичные', '**** **** **** 0130');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (131, 131, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (132, 132, '2026-10-13', 'безналичные', '**** **** **** 0132');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (133, 133, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (134, 134, '2026-10-15', 'безналичные', '**** **** **** 0134');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (135, 135, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (136, 136, '2026-10-17', 'безналичные', '**** **** **** 0136');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (137, 137, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (138, 138, '2026-10-19', 'безналичные', '**** **** **** 0138');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (139, 139, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (140, 140, '2026-10-01', 'безналичные', '**** **** **** 0140');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (141, 141, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (142, 142, '2026-10-03', 'безналичные', '**** **** **** 0142');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (143, 143, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (144, 144, '2026-10-05', 'безналичные', '**** **** **** 0144');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (145, 145, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (146, 146, '2026-10-07', 'безналичные', '**** **** **** 0146');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (147, 147, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (148, 148, '2026-10-09', 'безналичные', '**** **** **** 0148');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (149, 149, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (150, 150, '2026-10-11', 'безналичные', '**** **** **** 0150');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (151, 151, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (152, 152, '2026-10-13', 'безналичные', '**** **** **** 0152');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (153, 153, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (154, 154, '2026-10-15', 'безналичные', '**** **** **** 0154');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (155, 155, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (156, 156, '2026-10-17', 'безналичные', '**** **** **** 0156');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (157, 157, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (158, 158, '2026-10-19', 'безналичные', '**** **** **** 0158');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (159, 159, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (160, 160, '2026-10-01', 'безналичные', '**** **** **** 0160');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (161, 161, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (162, 162, '2026-10-03', 'безналичные', '**** **** **** 0162');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (163, 163, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (164, 164, '2026-10-05', 'безналичные', '**** **** **** 0164');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (165, 165, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (166, 166, '2026-10-07', 'безналичные', '**** **** **** 0166');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (167, 167, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (168, 168, '2026-10-09', 'безналичные', '**** **** **** 0168');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (169, 169, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (170, 170, '2026-10-11', 'безналичные', '**** **** **** 0170');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (171, 171, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (172, 172, '2026-10-13', 'безналичные', '**** **** **** 0172');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (173, 173, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (174, 174, '2026-10-15', 'безналичные', '**** **** **** 0174');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (175, 175, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (176, 176, '2026-10-17', 'безналичные', '**** **** **** 0176');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (177, 177, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (178, 178, '2026-10-19', 'безналичные', '**** **** **** 0178');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (179, 179, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (180, 180, '2026-10-01', 'безналичные', '**** **** **** 0180');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (181, 181, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (182, 182, '2026-10-03', 'безналичные', '**** **** **** 0182');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (183, 183, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (184, 184, '2026-10-05', 'безналичные', '**** **** **** 0184');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (185, 185, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (186, 186, '2026-10-07', 'безналичные', '**** **** **** 0186');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (187, 187, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (188, 188, '2026-10-09', 'безналичные', '**** **** **** 0188');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (189, 189, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (190, 190, '2026-10-11', 'безналичные', '**** **** **** 0190');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (191, 191, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (192, 192, '2026-10-13', 'безналичные', '**** **** **** 0192');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (193, 193, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (194, 194, '2026-10-15', 'безналичные', '**** **** **** 0194');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (195, 195, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (196, 196, '2026-10-17', 'безналичные', '**** **** **** 0196');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (197, 197, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (198, 198, '2026-10-19', 'безналичные', '**** **** **** 0198');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (199, 199, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (200, 200, '2026-10-01', 'безналичные', '**** **** **** 0200');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (201, 201, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (202, 202, '2026-10-03', 'безналичные', '**** **** **** 0202');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (203, 203, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (204, 204, '2026-10-05', 'безналичные', '**** **** **** 0204');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (205, 205, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (206, 206, '2026-10-07', 'безналичные', '**** **** **** 0206');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (207, 207, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (208, 208, '2026-10-09', 'безналичные', '**** **** **** 0208');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (209, 209, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (210, 210, '2026-10-11', 'безналичные', '**** **** **** 0210');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (211, 211, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (212, 212, '2026-10-13', 'безналичные', '**** **** **** 0212');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (213, 213, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (214, 214, '2026-10-15', 'безналичные', '**** **** **** 0214');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (215, 215, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (216, 216, '2026-10-17', 'безналичные', '**** **** **** 0216');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (217, 217, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (218, 218, '2026-10-19', 'безналичные', '**** **** **** 0218');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (219, 219, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (220, 220, '2026-10-01', 'безналичные', '**** **** **** 0220');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (221, 221, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (222, 222, '2026-10-03', 'безналичные', '**** **** **** 0222');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (223, 223, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (224, 224, '2026-10-05', 'безналичные', '**** **** **** 0224');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (225, 225, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (226, 226, '2026-10-07', 'безналичные', '**** **** **** 0226');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (227, 227, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (228, 228, '2026-10-09', 'безналичные', '**** **** **** 0228');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (229, 229, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (230, 230, '2026-10-11', 'безналичные', '**** **** **** 0230');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (231, 231, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (232, 232, '2026-10-13', 'безналичные', '**** **** **** 0232');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (233, 233, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (234, 234, '2026-10-15', 'безналичные', '**** **** **** 0234');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (235, 235, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (236, 236, '2026-10-17', 'безналичные', '**** **** **** 0236');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (237, 237, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (238, 238, '2026-10-19', 'безналичные', '**** **** **** 0238');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (239, 239, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (240, 240, '2026-10-01', 'безналичные', '**** **** **** 0240');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (241, 241, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (242, 242, '2026-10-03', 'безналичные', '**** **** **** 0242');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (243, 243, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (244, 244, '2026-10-05', 'безналичные', '**** **** **** 0244');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (245, 245, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (246, 246, '2026-10-07', 'безналичные', '**** **** **** 0246');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (247, 247, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (248, 248, '2026-10-09', 'безналичные', '**** **** **** 0248');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (249, 249, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (250, 250, '2026-10-11', 'безналичные', '**** **** **** 0250');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (251, 251, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (252, 252, '2026-10-13', 'безналичные', '**** **** **** 0252');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (253, 253, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (254, 254, '2026-10-15', 'безналичные', '**** **** **** 0254');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (255, 255, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (256, 256, '2026-10-17', 'безналичные', '**** **** **** 0256');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (257, 257, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (258, 258, '2026-10-19', 'безналичные', '**** **** **** 0258');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (259, 259, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (260, 260, '2026-10-01', 'безналичные', '**** **** **** 0260');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (261, 261, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (262, 262, '2026-10-03', 'безналичные', '**** **** **** 0262');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (263, 263, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (264, 264, '2026-10-05', 'безналичные', '**** **** **** 0264');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (265, 265, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (266, 266, '2026-10-07', 'безналичные', '**** **** **** 0266');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (267, 267, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (268, 268, '2026-10-09', 'безналичные', '**** **** **** 0268');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (269, 269, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (270, 270, '2026-10-11', 'безналичные', '**** **** **** 0270');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (271, 271, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (272, 272, '2026-10-13', 'безналичные', '**** **** **** 0272');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (273, 273, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (274, 274, '2026-10-15', 'безналичные', '**** **** **** 0274');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (275, 275, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (276, 276, '2026-10-17', 'безналичные', '**** **** **** 0276');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (277, 277, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (278, 278, '2026-10-19', 'безналичные', '**** **** **** 0278');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (279, 279, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (280, 280, '2026-10-01', 'безналичные', '**** **** **** 0280');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (281, 281, '2026-10-02', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (282, 282, '2026-10-03', 'безналичные', '**** **** **** 0282');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (283, 283, '2026-10-04', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (284, 284, '2026-10-05', 'безналичные', '**** **** **** 0284');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (285, 285, '2026-10-06', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (286, 286, '2026-10-07', 'безналичные', '**** **** **** 0286');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (287, 287, '2026-10-08', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (288, 288, '2026-10-09', 'безналичные', '**** **** **** 0288');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (289, 289, '2026-10-10', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (290, 290, '2026-10-11', 'безналичные', '**** **** **** 0290');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (291, 291, '2026-10-12', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (292, 292, '2026-10-13', 'безналичные', '**** **** **** 0292');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (293, 293, '2026-10-14', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (294, 294, '2026-10-15', 'безналичные', '**** **** **** 0294');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (295, 295, '2026-10-16', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (296, 296, '2026-10-17', 'безналичные', '**** **** **** 0296');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (297, 297, '2026-10-18', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (298, 298, '2026-10-19', 'безналичные', '**** **** **** 0298');
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (299, 299, '2026-10-20', 'наличные', NULL);
INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card) OVERRIDING SYSTEM VALUE VALUES (300, 300, '2026-10-01', 'безналичные', '**** **** **** 0300');


--
-- Data for Name: sale_product; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1, 2.00, 101.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (2, 2, 2, 3.00, 102.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (3, 3, 3, 4.00, 103.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (4, 4, 4, 5.00, 104.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (5, 5, 5, 1.00, 105.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (6, 6, 6, 2.00, 106.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (7, 7, 7, 3.00, 107.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (8, 8, 8, 4.00, 108.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (9, 9, 9, 5.00, 109.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (10, 10, 10, 1.00, 110.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (11, 11, 11, 2.00, 111.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (12, 12, 12, 3.00, 112.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (13, 13, 13, 4.00, 113.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (14, 14, 14, 5.00, 114.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (15, 15, 15, 1.00, 115.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (16, 16, 16, 2.00, 116.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (17, 17, 17, 3.00, 117.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (18, 18, 18, 4.00, 118.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (19, 19, 19, 5.00, 119.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (20, 20, 20, 1.00, 120.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (21, 21, 21, 2.00, 121.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (22, 22, 22, 3.00, 122.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (23, 23, 23, 4.00, 123.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (24, 24, 24, 5.00, 124.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (25, 25, 25, 1.00, 125.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (26, 26, 26, 2.00, 126.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (27, 27, 27, 3.00, 127.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (28, 28, 28, 4.00, 128.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (29, 29, 29, 5.00, 129.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (30, 30, 30, 1.00, 130.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (31, 31, 31, 2.00, 131.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (32, 32, 32, 3.00, 132.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (33, 33, 33, 4.00, 133.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (34, 34, 34, 5.00, 134.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (35, 35, 35, 1.00, 135.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (36, 36, 36, 2.00, 136.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (37, 37, 37, 3.00, 137.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (38, 38, 38, 4.00, 138.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (39, 39, 39, 5.00, 139.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (40, 40, 40, 1.00, 140.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (41, 41, 41, 2.00, 141.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (42, 42, 42, 3.00, 142.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (43, 43, 43, 4.00, 143.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (44, 44, 44, 5.00, 144.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (45, 45, 45, 1.00, 145.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (46, 46, 46, 2.00, 146.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (47, 47, 47, 3.00, 147.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (48, 48, 48, 4.00, 148.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (49, 49, 49, 5.00, 149.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (50, 50, 50, 1.00, 150.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (51, 51, 51, 2.00, 151.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (52, 52, 52, 3.00, 152.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (53, 53, 53, 4.00, 153.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (54, 54, 54, 5.00, 154.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (55, 55, 55, 1.00, 155.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (56, 56, 56, 2.00, 156.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (57, 57, 57, 3.00, 157.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (58, 58, 58, 4.00, 158.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (59, 59, 59, 5.00, 159.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (60, 60, 60, 1.00, 160.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (61, 61, 61, 2.00, 161.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (62, 62, 62, 3.00, 162.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (63, 63, 63, 4.00, 163.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (64, 64, 64, 5.00, 164.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (65, 65, 65, 1.00, 165.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (66, 66, 66, 2.00, 166.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (67, 67, 67, 3.00, 167.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (68, 68, 68, 4.00, 168.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (69, 69, 69, 5.00, 169.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (70, 70, 70, 1.00, 170.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (71, 71, 71, 2.00, 171.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (72, 72, 72, 3.00, 172.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (73, 73, 73, 4.00, 173.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (74, 74, 74, 5.00, 174.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (75, 75, 75, 1.00, 175.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (76, 76, 76, 2.00, 176.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (77, 77, 77, 3.00, 177.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (78, 78, 78, 4.00, 178.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (79, 79, 79, 5.00, 179.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (80, 80, 80, 1.00, 180.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (81, 81, 81, 2.00, 181.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (82, 82, 82, 3.00, 182.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (83, 83, 83, 4.00, 183.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (84, 84, 84, 5.00, 184.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (85, 85, 85, 1.00, 185.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (86, 86, 86, 2.00, 186.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (87, 87, 87, 3.00, 187.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (88, 88, 88, 4.00, 188.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (89, 89, 89, 5.00, 189.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (90, 90, 90, 1.00, 190.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (91, 91, 91, 2.00, 191.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (92, 92, 92, 3.00, 192.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (93, 93, 93, 4.00, 193.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (94, 94, 94, 5.00, 194.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (95, 95, 95, 1.00, 195.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (96, 96, 96, 2.00, 196.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (97, 97, 97, 3.00, 197.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (98, 98, 98, 4.00, 198.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (99, 99, 99, 5.00, 199.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (100, 100, 100, 1.00, 200.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (101, 101, 101, 2.00, 201.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (102, 102, 102, 3.00, 202.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (103, 103, 103, 4.00, 203.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (104, 104, 104, 5.00, 204.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (105, 105, 105, 1.00, 205.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (106, 106, 106, 2.00, 206.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (107, 107, 107, 3.00, 207.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (108, 108, 108, 4.00, 208.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (109, 109, 109, 5.00, 209.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (110, 110, 110, 1.00, 210.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (111, 111, 111, 2.00, 211.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (112, 112, 112, 3.00, 212.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (113, 113, 113, 4.00, 213.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (114, 114, 114, 5.00, 214.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (115, 115, 115, 1.00, 215.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (116, 116, 116, 2.00, 216.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (117, 117, 117, 3.00, 217.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (118, 118, 118, 4.00, 218.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (119, 119, 119, 5.00, 219.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (120, 120, 120, 1.00, 220.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (121, 121, 121, 2.00, 221.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (122, 122, 122, 3.00, 222.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (123, 123, 123, 4.00, 223.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (124, 124, 124, 5.00, 224.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (125, 125, 125, 1.00, 225.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (126, 126, 126, 2.00, 226.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (127, 127, 127, 3.00, 227.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (128, 128, 128, 4.00, 228.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (129, 129, 129, 5.00, 229.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (130, 130, 130, 1.00, 230.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (131, 131, 131, 2.00, 231.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (132, 132, 132, 3.00, 232.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (133, 133, 133, 4.00, 233.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (134, 134, 134, 5.00, 234.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (135, 135, 135, 1.00, 235.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (136, 136, 136, 2.00, 236.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (137, 137, 137, 3.00, 237.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (138, 138, 138, 4.00, 238.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (139, 139, 139, 5.00, 239.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (140, 140, 140, 1.00, 240.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (141, 141, 141, 2.00, 241.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (142, 142, 142, 3.00, 242.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (143, 143, 143, 4.00, 243.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (144, 144, 144, 5.00, 244.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (145, 145, 145, 1.00, 245.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (146, 146, 146, 2.00, 246.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (147, 147, 147, 3.00, 247.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (148, 148, 148, 4.00, 248.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (149, 149, 149, 5.00, 249.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (150, 150, 150, 1.00, 250.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (151, 151, 151, 2.00, 251.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (152, 152, 152, 3.00, 252.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (153, 153, 153, 4.00, 253.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (154, 154, 154, 5.00, 254.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (155, 155, 155, 1.00, 255.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (156, 156, 156, 2.00, 256.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (157, 157, 157, 3.00, 257.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (158, 158, 158, 4.00, 258.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (159, 159, 159, 5.00, 259.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (160, 160, 160, 1.00, 260.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (161, 161, 161, 2.00, 261.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (162, 162, 162, 3.00, 262.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (163, 163, 163, 4.00, 263.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (164, 164, 164, 5.00, 264.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (165, 165, 165, 1.00, 265.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (166, 166, 166, 2.00, 266.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (167, 167, 167, 3.00, 267.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (168, 168, 168, 4.00, 268.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (169, 169, 169, 5.00, 269.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (170, 170, 170, 1.00, 270.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (171, 171, 171, 2.00, 271.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (172, 172, 172, 3.00, 272.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (173, 173, 173, 4.00, 273.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (174, 174, 174, 5.00, 274.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (175, 175, 175, 1.00, 275.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (176, 176, 176, 2.00, 276.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (177, 177, 177, 3.00, 277.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (178, 178, 178, 4.00, 278.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (179, 179, 179, 5.00, 279.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (180, 180, 180, 1.00, 280.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (181, 181, 181, 2.00, 281.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (182, 182, 182, 3.00, 282.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (183, 183, 183, 4.00, 283.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (184, 184, 184, 5.00, 284.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (185, 185, 185, 1.00, 285.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (186, 186, 186, 2.00, 286.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (187, 187, 187, 3.00, 287.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (188, 188, 188, 4.00, 288.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (189, 189, 189, 5.00, 289.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (190, 190, 190, 1.00, 290.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (191, 191, 191, 2.00, 291.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (192, 192, 192, 3.00, 292.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (193, 193, 193, 4.00, 293.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (194, 194, 194, 5.00, 294.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (195, 195, 195, 1.00, 295.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (196, 196, 196, 2.00, 296.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (197, 197, 197, 3.00, 297.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (198, 198, 198, 4.00, 298.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (199, 199, 199, 5.00, 299.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (200, 200, 200, 1.00, 300.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (201, 201, 201, 2.00, 301.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (202, 202, 202, 3.00, 302.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (203, 203, 203, 4.00, 303.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (204, 204, 204, 5.00, 304.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (205, 205, 205, 1.00, 305.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (206, 206, 206, 2.00, 306.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (207, 207, 207, 3.00, 307.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (208, 208, 208, 4.00, 308.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (209, 209, 209, 5.00, 309.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (210, 210, 210, 1.00, 310.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (211, 211, 211, 2.00, 311.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (212, 212, 212, 3.00, 312.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (213, 213, 213, 4.00, 313.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (214, 214, 214, 5.00, 314.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (215, 215, 215, 1.00, 315.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (216, 216, 216, 2.00, 316.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (217, 217, 217, 3.00, 317.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (218, 218, 218, 4.00, 318.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (219, 219, 219, 5.00, 319.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (220, 220, 220, 1.00, 320.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (221, 221, 221, 2.00, 321.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (222, 222, 222, 3.00, 322.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (223, 223, 223, 4.00, 323.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (224, 224, 224, 5.00, 324.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (225, 225, 225, 1.00, 325.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (226, 226, 226, 2.00, 326.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (227, 227, 227, 3.00, 327.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (228, 228, 228, 4.00, 328.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (229, 229, 229, 5.00, 329.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (230, 230, 230, 1.00, 330.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (231, 231, 231, 2.00, 331.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (232, 232, 232, 3.00, 332.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (233, 233, 233, 4.00, 333.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (234, 234, 234, 5.00, 334.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (235, 235, 235, 1.00, 335.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (236, 236, 236, 2.00, 336.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (237, 237, 237, 3.00, 337.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (238, 238, 238, 4.00, 338.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (239, 239, 239, 5.00, 339.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (240, 240, 240, 1.00, 340.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (241, 241, 241, 2.00, 341.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (242, 242, 242, 3.00, 342.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (243, 243, 243, 4.00, 343.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (244, 244, 244, 5.00, 344.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (245, 245, 245, 1.00, 345.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (246, 246, 246, 2.00, 346.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (247, 247, 247, 3.00, 347.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (248, 248, 248, 4.00, 348.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (249, 249, 249, 5.00, 349.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (250, 250, 250, 1.00, 350.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (251, 251, 251, 2.00, 351.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (252, 252, 252, 3.00, 352.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (253, 253, 253, 4.00, 353.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (254, 254, 254, 5.00, 354.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (255, 255, 255, 1.00, 355.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (256, 256, 256, 2.00, 356.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (257, 257, 257, 3.00, 357.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (258, 258, 258, 4.00, 358.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (259, 259, 259, 5.00, 359.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (260, 260, 260, 1.00, 360.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (261, 261, 261, 2.00, 361.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (262, 262, 262, 3.00, 362.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (263, 263, 263, 4.00, 363.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (264, 264, 264, 5.00, 364.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (265, 265, 265, 1.00, 365.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (266, 266, 266, 2.00, 366.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (267, 267, 267, 3.00, 367.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (268, 268, 268, 4.00, 368.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (269, 269, 269, 5.00, 369.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (270, 270, 270, 1.00, 370.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (271, 271, 271, 2.00, 371.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (272, 272, 272, 3.00, 372.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (273, 273, 273, 4.00, 373.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (274, 274, 274, 5.00, 374.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (275, 275, 275, 1.00, 375.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (276, 276, 276, 2.00, 376.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (277, 277, 277, 3.00, 377.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (278, 278, 278, 4.00, 378.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (279, 279, 279, 5.00, 379.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (280, 280, 280, 1.00, 380.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (281, 281, 281, 2.00, 381.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (282, 282, 282, 3.00, 382.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (283, 283, 283, 4.00, 383.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (284, 284, 284, 5.00, 384.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (285, 285, 285, 1.00, 385.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (286, 286, 286, 2.00, 386.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (287, 287, 287, 3.00, 387.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (288, 288, 288, 4.00, 388.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (289, 289, 289, 5.00, 389.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (290, 290, 290, 1.00, 390.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (291, 291, 291, 2.00, 391.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (292, 292, 292, 3.00, 392.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (293, 293, 293, 4.00, 393.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (294, 294, 294, 5.00, 394.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (295, 295, 295, 1.00, 395.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (296, 296, 296, 2.00, 396.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (297, 297, 297, 3.00, 397.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (298, 298, 298, 4.00, 398.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (299, 299, 299, 5.00, 399.00);
INSERT INTO public.sale_product (record_id, sale_id, product_id, quantity, unit_price) OVERRIDING SYSTEM VALUE VALUES (300, 300, 300, 1.00, 400.00);


--
-- Data for Name: supplier; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (1, 'СтройСнаб', 'supplier1@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (2, 'Материалы-Сервис', 'supplier2@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (3, 'ООО «СтройСнаб Ишим»', 'supplier3@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (4, 'ООО «СтройСнаб Ялуторовск»', 'supplier4@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (5, 'ООО «СтройСнаб Екатеринбург»', 'supplier5@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (6, 'ООО «СтройСнаб Курган»', 'supplier6@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (7, 'ООО «СтройСнаб Челябинск»', 'supplier7@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (8, 'ООО «СтройСнаб Омск»', 'supplier8@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (9, 'ООО «СтройСнаб Пермь»', 'supplier9@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (10, 'ООО «СтройСнаб Уфа»', 'supplier10@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (11, 'ООО «СтройСнаб Казань»', 'supplier11@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (12, 'ООО «СтройСнаб Самара»', 'supplier12@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (13, 'ООО «СтройСнаб Томск»', 'supplier13@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (14, 'ООО «СтройСнаб Новосибирск»', 'supplier14@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (15, 'ООО «СтройСнаб Сургут»', 'supplier15@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (16, 'ООО «УралКомплект Тюмень»', 'supplier16@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (17, 'ООО «УралКомплект Тобольск»', 'supplier17@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (18, 'ООО «УралКомплект Ишим»', 'supplier18@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (19, 'ООО «УралКомплект Ялуторовск»', 'supplier19@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (20, 'ООО «УралКомплект Екатеринбург»', 'supplier20@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (21, 'ООО «УралКомплект Курган»', 'supplier21@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (22, 'ООО «УралКомплект Челябинск»', 'supplier22@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (23, 'ООО «УралКомплект Омск»', 'supplier23@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (24, 'ООО «УралКомплект Пермь»', 'supplier24@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (25, 'ООО «УралКомплект Уфа»', 'supplier25@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (26, 'ООО «УралКомплект Казань»', 'supplier26@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (27, 'ООО «УралКомплект Самара»', 'supplier27@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (28, 'ООО «УралКомплект Томск»', 'supplier28@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (29, 'ООО «УралКомплект Новосибирск»', 'supplier29@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (30, 'ООО «УралКомплект Сургут»', 'supplier30@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (31, 'ООО «ДомСтрой Тюмень»', 'supplier31@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (32, 'ООО «ДомСтрой Тобольск»', 'supplier32@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (33, 'ООО «ДомСтрой Ишим»', 'supplier33@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (34, 'ООО «ДомСтрой Ялуторовск»', 'supplier34@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (35, 'ООО «ДомСтрой Екатеринбург»', 'supplier35@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (36, 'ООО «ДомСтрой Курган»', 'supplier36@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (37, 'ООО «ДомСтрой Челябинск»', 'supplier37@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (38, 'ООО «ДомСтрой Омск»', 'supplier38@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (39, 'ООО «ДомСтрой Пермь»', 'supplier39@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (40, 'ООО «ДомСтрой Уфа»', 'supplier40@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (41, 'ООО «ДомСтрой Казань»', 'supplier41@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (42, 'ООО «ДомСтрой Самара»', 'supplier42@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (43, 'ООО «ДомСтрой Томск»', 'supplier43@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (44, 'ООО «ДомСтрой Новосибирск»', 'supplier44@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (45, 'ООО «ДомСтрой Сургут»', 'supplier45@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (46, 'ООО «Основа Тюмень»', 'supplier46@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (47, 'ООО «Основа Тобольск»', 'supplier47@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (48, 'ООО «Основа Ишим»', 'supplier48@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (49, 'ООО «Основа Ялуторовск»', 'supplier49@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (50, 'ООО «Основа Екатеринбург»', 'supplier50@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (51, 'ООО «Основа Курган»', 'supplier51@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (52, 'ООО «Основа Челябинск»', 'supplier52@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (53, 'ООО «Основа Омск»', 'supplier53@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (54, 'ООО «Основа Пермь»', 'supplier54@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (55, 'ООО «Основа Уфа»', 'supplier55@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (56, 'ООО «Основа Казань»', 'supplier56@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (57, 'ООО «Основа Самара»', 'supplier57@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (58, 'ООО «Основа Томск»', 'supplier58@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (59, 'ООО «Основа Новосибирск»', 'supplier59@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (60, 'ООО «Основа Сургут»', 'supplier60@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (61, 'ООО «МастерСнаб Тюмень»', 'supplier61@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (62, 'ООО «МастерСнаб Тобольск»', 'supplier62@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (63, 'ООО «МастерСнаб Ишим»', 'supplier63@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (64, 'ООО «МастерСнаб Ялуторовск»', 'supplier64@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (65, 'ООО «МастерСнаб Екатеринбург»', 'supplier65@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (66, 'ООО «МастерСнаб Курган»', 'supplier66@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (67, 'ООО «МастерСнаб Челябинск»', 'supplier67@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (68, 'ООО «МастерСнаб Омск»', 'supplier68@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (69, 'ООО «МастерСнаб Пермь»', 'supplier69@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (70, 'ООО «МастерСнаб Уфа»', 'supplier70@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (71, 'ООО «МастерСнаб Казань»', 'supplier71@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (72, 'ООО «МастерСнаб Самара»', 'supplier72@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (73, 'ООО «МастерСнаб Томск»', 'supplier73@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (74, 'ООО «МастерСнаб Новосибирск»', 'supplier74@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (75, 'ООО «МастерСнаб Сургут»', 'supplier75@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (76, 'ООО «СтройРесурс Тюмень»', 'supplier76@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (77, 'ООО «СтройРесурс Тобольск»', 'supplier77@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (78, 'ООО «СтройРесурс Ишим»', 'supplier78@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (156, 'ООО «Фундамент Курган»', 'supplier156@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (79, 'ООО «СтройРесурс Ялуторовск»', 'supplier79@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (80, 'ООО «СтройРесурс Екатеринбург»', 'supplier80@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (81, 'ООО «СтройРесурс Курган»', 'supplier81@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (82, 'ООО «СтройРесурс Челябинск»', 'supplier82@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (83, 'ООО «СтройРесурс Омск»', 'supplier83@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (84, 'ООО «СтройРесурс Пермь»', 'supplier84@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (85, 'ООО «СтройРесурс Уфа»', 'supplier85@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (86, 'ООО «СтройРесурс Казань»', 'supplier86@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (87, 'ООО «СтройРесурс Самара»', 'supplier87@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (88, 'ООО «СтройРесурс Томск»', 'supplier88@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (89, 'ООО «СтройРесурс Новосибирск»', 'supplier89@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (90, 'ООО «СтройРесурс Сургут»', 'supplier90@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (91, 'ООО «Монолит Тюмень»', 'supplier91@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (92, 'ООО «Монолит Тобольск»', 'supplier92@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (93, 'ООО «Монолит Ишим»', 'supplier93@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (94, 'ООО «Монолит Ялуторовск»', 'supplier94@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (95, 'ООО «Монолит Екатеринбург»', 'supplier95@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (96, 'ООО «Монолит Курган»', 'supplier96@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (97, 'ООО «Монолит Челябинск»', 'supplier97@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (98, 'ООО «Монолит Омск»', 'supplier98@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (99, 'ООО «Монолит Пермь»', 'supplier99@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (100, 'ООО «Монолит Уфа»', 'supplier100@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (101, 'ООО «Монолит Казань»', 'supplier101@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (102, 'ООО «Монолит Самара»', 'supplier102@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (103, 'ООО «Монолит Томск»', 'supplier103@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (104, 'ООО «Монолит Новосибирск»', 'supplier104@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (105, 'ООО «Монолит Сургут»', 'supplier105@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (106, 'ООО «Крепкий Дом Тюмень»', 'supplier106@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (107, 'ООО «Крепкий Дом Тобольск»', 'supplier107@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (108, 'ООО «Крепкий Дом Ишим»', 'supplier108@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (109, 'ООО «Крепкий Дом Ялуторовск»', 'supplier109@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (110, 'ООО «Крепкий Дом Екатеринбург»', 'supplier110@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (111, 'ООО «Крепкий Дом Курган»', 'supplier111@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (112, 'ООО «Крепкий Дом Челябинск»', 'supplier112@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (113, 'ООО «Крепкий Дом Омск»', 'supplier113@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (114, 'ООО «Крепкий Дом Пермь»', 'supplier114@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (115, 'ООО «Крепкий Дом Уфа»', 'supplier115@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (116, 'ООО «Крепкий Дом Казань»', 'supplier116@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (117, 'ООО «Крепкий Дом Самара»', 'supplier117@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (118, 'ООО «Крепкий Дом Томск»', 'supplier118@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (119, 'ООО «Крепкий Дом Новосибирск»', 'supplier119@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (120, 'ООО «Крепкий Дом Сургут»', 'supplier120@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (121, 'ООО «СтройПартнёр Тюмень»', 'supplier121@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (122, 'ООО «СтройПартнёр Тобольск»', 'supplier122@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (123, 'ООО «СтройПартнёр Ишим»', 'supplier123@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (124, 'ООО «СтройПартнёр Ялуторовск»', 'supplier124@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (125, 'ООО «СтройПартнёр Екатеринбург»', 'supplier125@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (126, 'ООО «СтройПартнёр Курган»', 'supplier126@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (127, 'ООО «СтройПартнёр Челябинск»', 'supplier127@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (128, 'ООО «СтройПартнёр Омск»', 'supplier128@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (129, 'ООО «СтройПартнёр Пермь»', 'supplier129@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (130, 'ООО «СтройПартнёр Уфа»', 'supplier130@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (131, 'ООО «СтройПартнёр Казань»', 'supplier131@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (132, 'ООО «СтройПартнёр Самара»', 'supplier132@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (133, 'ООО «СтройПартнёр Томск»', 'supplier133@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (134, 'ООО «СтройПартнёр Новосибирск»', 'supplier134@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (135, 'ООО «СтройПартнёр Сургут»', 'supplier135@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (136, 'ООО «СеверСтрой Тюмень»', 'supplier136@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (137, 'ООО «СеверСтрой Тобольск»', 'supplier137@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (138, 'ООО «СеверСтрой Ишим»', 'supplier138@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (139, 'ООО «СеверСтрой Ялуторовск»', 'supplier139@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (140, 'ООО «СеверСтрой Екатеринбург»', 'supplier140@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (141, 'ООО «СеверСтрой Курган»', 'supplier141@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (142, 'ООО «СеверСтрой Челябинск»', 'supplier142@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (143, 'ООО «СеверСтрой Омск»', 'supplier143@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (144, 'ООО «СеверСтрой Пермь»', 'supplier144@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (145, 'ООО «СеверСтрой Уфа»', 'supplier145@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (146, 'ООО «СеверСтрой Казань»', 'supplier146@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (147, 'ООО «СеверСтрой Самара»', 'supplier147@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (148, 'ООО «СеверСтрой Томск»', 'supplier148@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (149, 'ООО «СеверСтрой Новосибирск»', 'supplier149@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (150, 'ООО «СеверСтрой Сургут»', 'supplier150@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (151, 'ООО «Фундамент Тюмень»', 'supplier151@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (152, 'ООО «Фундамент Тобольск»', 'supplier152@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (153, 'ООО «Фундамент Ишим»', 'supplier153@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (154, 'ООО «Фундамент Ялуторовск»', 'supplier154@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (155, 'ООО «Фундамент Екатеринбург»', 'supplier155@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (157, 'ООО «Фундамент Челябинск»', 'supplier157@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (158, 'ООО «Фундамент Омск»', 'supplier158@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (159, 'ООО «Фундамент Пермь»', 'supplier159@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (160, 'ООО «Фундамент Уфа»', 'supplier160@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (161, 'ООО «Фундамент Казань»', 'supplier161@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (162, 'ООО «Фундамент Самара»', 'supplier162@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (163, 'ООО «Фундамент Томск»', 'supplier163@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (164, 'ООО «Фундамент Новосибирск»', 'supplier164@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (165, 'ООО «Фундамент Сургут»', 'supplier165@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (166, 'ООО «ПрофМатериал Тюмень»', 'supplier166@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (167, 'ООО «ПрофМатериал Тобольск»', 'supplier167@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (168, 'ООО «ПрофМатериал Ишим»', 'supplier168@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (169, 'ООО «ПрофМатериал Ялуторовск»', 'supplier169@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (170, 'ООО «ПрофМатериал Екатеринбург»', 'supplier170@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (171, 'ООО «ПрофМатериал Курган»', 'supplier171@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (172, 'ООО «ПрофМатериал Челябинск»', 'supplier172@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (173, 'ООО «ПрофМатериал Омск»', 'supplier173@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (174, 'ООО «ПрофМатериал Пермь»', 'supplier174@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (175, 'ООО «ПрофМатериал Уфа»', 'supplier175@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (176, 'ООО «ПрофМатериал Казань»', 'supplier176@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (177, 'ООО «ПрофМатериал Самара»', 'supplier177@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (178, 'ООО «ПрофМатериал Томск»', 'supplier178@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (179, 'ООО «ПрофМатериал Новосибирск»', 'supplier179@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (180, 'ООО «ПрофМатериал Сургут»', 'supplier180@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (181, 'ООО «ТехноСнаб Тюмень»', 'supplier181@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (182, 'ООО «ТехноСнаб Тобольск»', 'supplier182@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (183, 'ООО «ТехноСнаб Ишим»', 'supplier183@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (184, 'ООО «ТехноСнаб Ялуторовск»', 'supplier184@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (185, 'ООО «ТехноСнаб Екатеринбург»', 'supplier185@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (186, 'ООО «ТехноСнаб Курган»', 'supplier186@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (187, 'ООО «ТехноСнаб Челябинск»', 'supplier187@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (188, 'ООО «ТехноСнаб Омск»', 'supplier188@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (189, 'ООО «ТехноСнаб Пермь»', 'supplier189@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (190, 'ООО «ТехноСнаб Уфа»', 'supplier190@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (191, 'ООО «ТехноСнаб Казань»', 'supplier191@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (192, 'ООО «ТехноСнаб Самара»', 'supplier192@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (193, 'ООО «ТехноСнаб Томск»', 'supplier193@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (194, 'ООО «ТехноСнаб Новосибирск»', 'supplier194@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (195, 'ООО «ТехноСнаб Сургут»', 'supplier195@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (196, 'ООО «Новый Дом Тюмень»', 'supplier196@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (197, 'ООО «Новый Дом Тобольск»', 'supplier197@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (198, 'ООО «Новый Дом Ишим»', 'supplier198@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (199, 'ООО «Новый Дом Ялуторовск»', 'supplier199@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (200, 'ООО «Новый Дом Екатеринбург»', 'supplier200@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (201, 'ООО «Новый Дом Курган»', 'supplier201@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (202, 'ООО «Новый Дом Челябинск»', 'supplier202@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (203, 'ООО «Новый Дом Омск»', 'supplier203@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (204, 'ООО «Новый Дом Пермь»', 'supplier204@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (205, 'ООО «Новый Дом Уфа»', 'supplier205@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (206, 'ООО «Новый Дом Казань»', 'supplier206@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (207, 'ООО «Новый Дом Самара»', 'supplier207@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (208, 'ООО «Новый Дом Томск»', 'supplier208@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (209, 'ООО «Новый Дом Новосибирск»', 'supplier209@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (210, 'ООО «Новый Дом Сургут»', 'supplier210@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (211, 'ООО «СтройМаркет Тюмень»', 'supplier211@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (212, 'ООО «СтройМаркет Тобольск»', 'supplier212@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (213, 'ООО «СтройМаркет Ишим»', 'supplier213@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (214, 'ООО «СтройМаркет Ялуторовск»', 'supplier214@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (215, 'ООО «СтройМаркет Екатеринбург»', 'supplier215@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (216, 'ООО «СтройМаркет Курган»', 'supplier216@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (217, 'ООО «СтройМаркет Челябинск»', 'supplier217@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (218, 'ООО «СтройМаркет Омск»', 'supplier218@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (219, 'ООО «СтройМаркет Пермь»', 'supplier219@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (220, 'ООО «СтройМаркет Уфа»', 'supplier220@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (221, 'ООО «СтройМаркет Казань»', 'supplier221@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (222, 'ООО «СтройМаркет Самара»', 'supplier222@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (223, 'ООО «СтройМаркет Томск»', 'supplier223@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (224, 'ООО «СтройМаркет Новосибирск»', 'supplier224@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (225, 'ООО «СтройМаркет Сургут»', 'supplier225@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (226, 'ООО «РегионСнаб Тюмень»', 'supplier226@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (227, 'ООО «РегионСнаб Тобольск»', 'supplier227@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (228, 'ООО «РегионСнаб Ишим»', 'supplier228@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (229, 'ООО «РегионСнаб Ялуторовск»', 'supplier229@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (230, 'ООО «РегионСнаб Екатеринбург»', 'supplier230@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (231, 'ООО «РегионСнаб Курган»', 'supplier231@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (232, 'ООО «РегионСнаб Челябинск»', 'supplier232@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (233, 'ООО «РегионСнаб Омск»', 'supplier233@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (234, 'ООО «РегионСнаб Пермь»', 'supplier234@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (235, 'ООО «РегионСнаб Уфа»', 'supplier235@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (236, 'ООО «РегионСнаб Казань»', 'supplier236@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (237, 'ООО «РегионСнаб Самара»', 'supplier237@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (238, 'ООО «РегионСнаб Томск»', 'supplier238@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (239, 'ООО «РегионСнаб Новосибирск»', 'supplier239@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (240, 'ООО «РегионСнаб Сургут»', 'supplier240@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (241, 'ООО «МастерКомплект Тюмень»', 'supplier241@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (242, 'ООО «МастерКомплект Тобольск»', 'supplier242@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (243, 'ООО «МастерКомплект Ишим»', 'supplier243@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (244, 'ООО «МастерКомплект Ялуторовск»', 'supplier244@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (245, 'ООО «МастерКомплект Екатеринбург»', 'supplier245@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (246, 'ООО «МастерКомплект Курган»', 'supplier246@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (247, 'ООО «МастерКомплект Челябинск»', 'supplier247@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (248, 'ООО «МастерКомплект Омск»', 'supplier248@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (249, 'ООО «МастерКомплект Пермь»', 'supplier249@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (250, 'ООО «МастерКомплект Уфа»', 'supplier250@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (251, 'ООО «МастерКомплект Казань»', 'supplier251@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (252, 'ООО «МастерКомплект Самара»', 'supplier252@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (253, 'ООО «МастерКомплект Томск»', 'supplier253@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (254, 'ООО «МастерКомплект Новосибирск»', 'supplier254@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (255, 'ООО «МастерКомплект Сургут»', 'supplier255@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (256, 'ООО «СтройЛиния Тюмень»', 'supplier256@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (257, 'ООО «СтройЛиния Тобольск»', 'supplier257@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (258, 'ООО «СтройЛиния Ишим»', 'supplier258@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (259, 'ООО «СтройЛиния Ялуторовск»', 'supplier259@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (260, 'ООО «СтройЛиния Екатеринбург»', 'supplier260@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (261, 'ООО «СтройЛиния Курган»', 'supplier261@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (262, 'ООО «СтройЛиния Челябинск»', 'supplier262@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (263, 'ООО «СтройЛиния Омск»', 'supplier263@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (264, 'ООО «СтройЛиния Пермь»', 'supplier264@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (265, 'ООО «СтройЛиния Уфа»', 'supplier265@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (266, 'ООО «СтройЛиния Казань»', 'supplier266@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (267, 'ООО «СтройЛиния Самара»', 'supplier267@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (268, 'ООО «СтройЛиния Томск»', 'supplier268@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (269, 'ООО «СтройЛиния Новосибирск»', 'supplier269@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (270, 'ООО «СтройЛиния Сургут»', 'supplier270@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (271, 'ООО «ПромРесурс Тюмень»', 'supplier271@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (272, 'ООО «ПромРесурс Тобольск»', 'supplier272@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (273, 'ООО «ПромРесурс Ишим»', 'supplier273@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (274, 'ООО «ПромРесурс Ялуторовск»', 'supplier274@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (275, 'ООО «ПромРесурс Екатеринбург»', 'supplier275@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (276, 'ООО «ПромРесурс Курган»', 'supplier276@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (277, 'ООО «ПромРесурс Челябинск»', 'supplier277@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (278, 'ООО «ПромРесурс Омск»', 'supplier278@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (279, 'ООО «ПромРесурс Пермь»', 'supplier279@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (280, 'ООО «ПромРесурс Уфа»', 'supplier280@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (281, 'ООО «ПромРесурс Казань»', 'supplier281@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (282, 'ООО «ПромРесурс Самара»', 'supplier282@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (283, 'ООО «ПромРесурс Томск»', 'supplier283@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (284, 'ООО «ПромРесурс Новосибирск»', 'supplier284@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (285, 'ООО «ПромРесурс Сургут»', 'supplier285@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (286, 'ООО «ДомКомплект Тюмень»', 'supplier286@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (287, 'ООО «ДомКомплект Тобольск»', 'supplier287@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (288, 'ООО «ДомКомплект Ишим»', 'supplier288@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (289, 'ООО «ДомКомплект Ялуторовск»', 'supplier289@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (290, 'ООО «ДомКомплект Екатеринбург»', 'supplier290@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (291, 'ООО «ДомКомплект Курган»', 'supplier291@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (292, 'ООО «ДомКомплект Челябинск»', 'supplier292@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (293, 'ООО «ДомКомплект Омск»', 'supplier293@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (294, 'ООО «ДомКомплект Пермь»', 'supplier294@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (295, 'ООО «ДомКомплект Уфа»', 'supplier295@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (296, 'ООО «ДомКомплект Казань»', 'supplier296@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (297, 'ООО «ДомКомплект Самара»', 'supplier297@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (298, 'ООО «ДомКомплект Томск»', 'supplier298@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (299, 'ООО «ДомКомплект Новосибирск»', 'supplier299@example.ru');
INSERT INTO public.supplier (supplier_id, name, email) OVERRIDING SYSTEM VALUE VALUES (300, 'ООО «ДомКомплект Сургут»', 'supplier300@example.ru');


--
-- Data for Name: supply; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (1, 1, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (2, 2, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (3, 3, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (4, 4, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (5, 5, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (6, 6, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (7, 7, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (8, 8, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (9, 9, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (10, 10, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (11, 11, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (12, 12, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (13, 13, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (14, 14, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (15, 15, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (16, 16, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (17, 17, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (18, 18, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (19, 19, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (20, 20, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (21, 21, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (22, 22, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (23, 23, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (24, 24, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (25, 25, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (26, 26, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (27, 27, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (28, 28, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (29, 29, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (30, 30, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (31, 31, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (32, 32, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (33, 33, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (34, 34, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (35, 35, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (36, 36, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (37, 37, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (38, 38, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (39, 39, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (40, 40, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (41, 41, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (42, 42, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (43, 43, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (44, 44, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (45, 45, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (46, 46, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (47, 47, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (48, 48, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (49, 49, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (50, 50, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (51, 51, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (52, 52, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (53, 53, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (54, 54, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (55, 55, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (56, 56, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (57, 57, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (58, 58, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (59, 59, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (60, 60, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (61, 61, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (62, 62, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (63, 63, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (64, 64, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (65, 65, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (66, 66, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (67, 67, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (68, 68, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (69, 69, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (70, 70, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (71, 71, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (72, 72, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (73, 73, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (74, 74, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (75, 75, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (76, 76, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (77, 77, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (78, 78, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (79, 79, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (80, 80, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (81, 81, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (82, 82, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (83, 83, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (84, 84, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (85, 85, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (86, 86, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (87, 87, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (88, 88, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (89, 89, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (90, 90, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (91, 91, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (92, 92, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (93, 93, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (94, 94, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (95, 95, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (96, 96, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (97, 97, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (98, 98, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (99, 99, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (100, 100, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (101, 101, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (102, 102, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (103, 103, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (104, 104, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (105, 105, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (106, 106, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (107, 107, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (108, 108, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (109, 109, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (110, 110, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (111, 111, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (112, 112, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (113, 113, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (114, 114, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (115, 115, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (116, 116, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (117, 117, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (118, 118, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (119, 119, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (120, 120, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (121, 121, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (122, 122, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (123, 123, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (124, 124, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (125, 125, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (126, 126, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (127, 127, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (128, 128, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (129, 129, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (130, 130, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (131, 131, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (132, 132, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (133, 133, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (134, 134, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (135, 135, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (136, 136, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (137, 137, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (138, 138, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (139, 139, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (140, 140, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (141, 141, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (142, 142, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (143, 143, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (144, 144, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (145, 145, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (146, 146, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (147, 147, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (148, 148, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (149, 149, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (150, 150, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (151, 151, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (152, 152, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (153, 153, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (154, 154, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (155, 155, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (156, 156, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (157, 157, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (158, 158, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (159, 159, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (160, 160, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (161, 161, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (162, 162, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (163, 163, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (164, 164, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (165, 165, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (166, 166, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (167, 167, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (168, 168, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (169, 169, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (170, 170, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (171, 171, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (172, 172, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (173, 173, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (174, 174, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (175, 175, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (176, 176, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (177, 177, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (178, 178, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (179, 179, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (180, 180, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (181, 181, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (182, 182, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (183, 183, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (184, 184, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (185, 185, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (186, 186, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (187, 187, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (188, 188, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (189, 189, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (190, 190, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (191, 191, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (192, 192, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (193, 193, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (194, 194, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (195, 195, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (196, 196, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (197, 197, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (198, 198, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (199, 199, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (200, 200, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (201, 201, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (202, 202, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (203, 203, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (204, 204, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (205, 205, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (206, 206, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (207, 207, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (208, 208, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (209, 209, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (210, 210, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (211, 211, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (212, 212, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (213, 213, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (214, 214, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (215, 215, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (216, 216, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (217, 217, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (218, 218, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (219, 219, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (220, 220, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (221, 221, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (222, 222, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (223, 223, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (224, 224, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (225, 225, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (226, 226, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (227, 227, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (228, 228, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (229, 229, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (230, 230, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (231, 231, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (232, 232, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (233, 233, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (234, 234, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (235, 235, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (236, 236, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (237, 237, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (238, 238, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (239, 239, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (240, 240, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (241, 241, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (242, 242, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (243, 243, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (244, 244, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (245, 245, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (246, 246, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (247, 247, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (248, 248, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (249, 249, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (250, 250, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (251, 251, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (252, 252, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (253, 253, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (254, 254, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (255, 255, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (256, 256, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (257, 257, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (258, 258, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (259, 259, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (260, 260, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (261, 261, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (262, 262, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (263, 263, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (264, 264, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (265, 265, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (266, 266, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (267, 267, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (268, 268, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (269, 269, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (270, 270, '2026-09-01');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (271, 271, '2026-09-02');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (272, 272, '2026-09-03');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (273, 273, '2026-09-04');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (274, 274, '2026-09-05');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (275, 275, '2026-09-06');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (276, 276, '2026-09-07');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (277, 277, '2026-09-08');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (278, 278, '2026-09-09');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (279, 279, '2026-09-10');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (280, 280, '2026-09-11');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (281, 281, '2026-09-12');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (282, 282, '2026-09-13');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (283, 283, '2026-09-14');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (284, 284, '2026-09-15');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (285, 285, '2026-09-16');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (286, 286, '2026-09-17');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (287, 287, '2026-09-18');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (288, 288, '2026-09-19');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (289, 289, '2026-09-20');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (290, 290, '2026-09-21');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (291, 291, '2026-09-22');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (292, 292, '2026-09-23');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (293, 293, '2026-09-24');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (294, 294, '2026-09-25');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (295, 295, '2026-09-26');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (296, 296, '2026-09-27');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (297, 297, '2026-09-28');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (298, 298, '2026-09-29');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (299, 299, '2026-09-30');
INSERT INTO public.supply (supply_id, supplier_id, supply_date) OVERRIDING SYSTEM VALUE VALUES (300, 300, '2026-09-01');


--
-- Data for Name: supply_product; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1, 101.00, NULL, 51.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (2, 2, 2, 102.00, NULL, 52.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (3, 3, 3, 103.00, NULL, 53.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (4, 4, 4, 104.00, NULL, 54.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (5, 5, 5, 105.00, NULL, 55.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (6, 6, 6, 106.00, NULL, 56.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (7, 7, 7, 107.00, NULL, 57.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (8, 8, 8, 108.00, NULL, 58.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (9, 9, 9, 109.00, NULL, 59.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (10, 10, 10, 110.00, NULL, 60.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (11, 11, 11, 111.00, NULL, 61.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (12, 12, 12, 112.00, NULL, 62.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (13, 13, 13, 113.00, NULL, 63.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (14, 14, 14, 114.00, NULL, 64.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (15, 15, 15, 115.00, NULL, 65.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (16, 16, 16, 116.00, NULL, 66.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (17, 17, 17, 117.00, NULL, 67.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (18, 18, 18, 118.00, NULL, 68.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (19, 19, 19, 119.00, NULL, 69.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (20, 20, 20, 120.00, NULL, 70.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (21, 21, 21, 121.00, NULL, 71.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (22, 22, 22, 122.00, NULL, 72.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (23, 23, 23, 123.00, NULL, 73.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (24, 24, 24, 124.00, NULL, 74.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (25, 25, 25, 125.00, NULL, 75.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (26, 26, 26, 126.00, NULL, 76.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (27, 27, 27, 127.00, NULL, 77.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (28, 28, 28, 128.00, NULL, 78.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (29, 29, 29, 129.00, NULL, 79.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (30, 30, 30, 130.00, NULL, 80.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (31, 31, 31, 131.00, NULL, 81.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (32, 32, 32, 132.00, NULL, 82.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (33, 33, 33, 133.00, NULL, 83.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (34, 34, 34, 134.00, NULL, 84.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (35, 35, 35, 135.00, NULL, 85.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (36, 36, 36, 136.00, NULL, 86.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (37, 37, 37, 137.00, NULL, 87.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (38, 38, 38, 138.00, NULL, 88.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (39, 39, 39, 139.00, NULL, 89.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (40, 40, 40, 140.00, NULL, 90.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (41, 41, 41, 141.00, NULL, 91.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (42, 42, 42, 142.00, NULL, 92.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (43, 43, 43, 143.00, NULL, 93.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (44, 44, 44, 144.00, NULL, 94.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (45, 45, 45, 145.00, NULL, 95.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (46, 46, 46, 146.00, NULL, 96.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (47, 47, 47, 147.00, NULL, 97.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (48, 48, 48, 148.00, NULL, 98.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (49, 49, 49, 149.00, NULL, 99.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (50, 50, 50, 150.00, NULL, 100.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (51, 51, 51, 151.00, NULL, 101.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (52, 52, 52, 152.00, NULL, 102.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (53, 53, 53, 153.00, NULL, 103.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (54, 54, 54, 154.00, NULL, 104.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (55, 55, 55, 155.00, NULL, 105.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (56, 56, 56, 156.00, NULL, 106.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (57, 57, 57, 157.00, NULL, 107.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (58, 58, 58, 158.00, NULL, 108.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (59, 59, 59, 159.00, NULL, 109.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (60, 60, 60, 160.00, NULL, 110.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (61, 61, 61, 161.00, NULL, 111.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (62, 62, 62, 162.00, NULL, 112.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (63, 63, 63, 163.00, NULL, 113.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (64, 64, 64, 164.00, NULL, 114.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (65, 65, 65, 165.00, NULL, 115.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (66, 66, 66, 166.00, NULL, 116.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (67, 67, 67, 167.00, NULL, 117.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (68, 68, 68, 168.00, NULL, 118.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (69, 69, 69, 169.00, NULL, 119.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (70, 70, 70, 170.00, NULL, 120.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (71, 71, 71, 171.00, NULL, 121.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (72, 72, 72, 172.00, NULL, 122.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (73, 73, 73, 173.00, NULL, 123.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (74, 74, 74, 174.00, NULL, 124.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (75, 75, 75, 175.00, NULL, 125.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (76, 76, 76, 176.00, NULL, 126.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (77, 77, 77, 177.00, NULL, 127.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (78, 78, 78, 178.00, NULL, 128.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (79, 79, 79, 179.00, NULL, 129.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (80, 80, 80, 180.00, NULL, 130.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (81, 81, 81, 181.00, NULL, 131.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (82, 82, 82, 182.00, NULL, 132.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (83, 83, 83, 183.00, NULL, 133.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (84, 84, 84, 184.00, NULL, 134.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (85, 85, 85, 185.00, NULL, 135.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (86, 86, 86, 186.00, NULL, 136.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (87, 87, 87, 187.00, NULL, 137.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (88, 88, 88, 188.00, NULL, 138.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (89, 89, 89, 189.00, NULL, 139.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (90, 90, 90, 190.00, NULL, 140.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (91, 91, 91, 191.00, NULL, 141.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (92, 92, 92, 192.00, NULL, 142.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (93, 93, 93, 193.00, NULL, 143.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (94, 94, 94, 194.00, NULL, 144.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (95, 95, 95, 195.00, NULL, 145.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (96, 96, 96, 196.00, NULL, 146.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (97, 97, 97, 197.00, NULL, 147.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (98, 98, 98, 198.00, NULL, 148.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (99, 99, 99, 199.00, NULL, 149.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (100, 100, 100, 200.00, NULL, 150.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (101, 101, 101, 201.00, NULL, 151.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (102, 102, 102, 202.00, NULL, 152.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (103, 103, 103, 203.00, NULL, 153.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (104, 104, 104, 204.00, NULL, 154.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (105, 105, 105, 205.00, NULL, 155.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (106, 106, 106, 206.00, NULL, 156.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (107, 107, 107, 207.00, NULL, 157.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (108, 108, 108, 208.00, NULL, 158.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (109, 109, 109, 209.00, NULL, 159.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (110, 110, 110, 210.00, NULL, 160.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (111, 111, 111, 211.00, NULL, 161.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (112, 112, 112, 212.00, NULL, 162.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (113, 113, 113, 213.00, NULL, 163.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (114, 114, 114, 214.00, NULL, 164.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (115, 115, 115, 215.00, NULL, 165.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (116, 116, 116, 216.00, NULL, 166.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (117, 117, 117, 217.00, NULL, 167.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (118, 118, 118, 218.00, NULL, 168.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (119, 119, 119, 219.00, NULL, 169.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (120, 120, 120, 220.00, NULL, 170.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (121, 121, 121, 221.00, NULL, 171.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (122, 122, 122, 222.00, NULL, 172.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (123, 123, 123, 223.00, NULL, 173.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (124, 124, 124, 224.00, NULL, 174.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (125, 125, 125, 225.00, NULL, 175.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (126, 126, 126, 226.00, NULL, 176.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (127, 127, 127, 227.00, NULL, 177.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (128, 128, 128, 228.00, NULL, 178.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (129, 129, 129, 229.00, NULL, 179.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (130, 130, 130, 230.00, NULL, 180.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (131, 131, 131, 231.00, NULL, 181.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (132, 132, 132, 232.00, NULL, 182.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (133, 133, 133, 233.00, NULL, 183.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (134, 134, 134, 234.00, NULL, 184.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (135, 135, 135, 235.00, NULL, 185.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (136, 136, 136, 236.00, NULL, 186.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (137, 137, 137, 237.00, NULL, 187.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (138, 138, 138, 238.00, NULL, 188.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (139, 139, 139, 239.00, NULL, 189.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (140, 140, 140, 240.00, NULL, 190.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (141, 141, 141, 241.00, NULL, 191.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (142, 142, 142, 242.00, NULL, 192.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (143, 143, 143, 243.00, NULL, 193.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (144, 144, 144, 244.00, NULL, 194.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (145, 145, 145, 245.00, NULL, 195.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (146, 146, 146, 246.00, NULL, 196.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (147, 147, 147, 247.00, NULL, 197.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (148, 148, 148, 248.00, NULL, 198.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (149, 149, 149, 249.00, NULL, 199.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (150, 150, 150, 250.00, NULL, 200.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (151, 151, 151, 251.00, NULL, 201.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (152, 152, 152, 252.00, NULL, 202.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (153, 153, 153, 253.00, NULL, 203.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (154, 154, 154, 254.00, NULL, 204.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (155, 155, 155, 255.00, NULL, 205.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (156, 156, 156, 256.00, NULL, 206.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (157, 157, 157, 257.00, NULL, 207.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (158, 158, 158, 258.00, NULL, 208.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (159, 159, 159, 259.00, NULL, 209.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (160, 160, 160, 260.00, NULL, 210.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (161, 161, 161, 261.00, NULL, 211.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (162, 162, 162, 262.00, NULL, 212.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (163, 163, 163, 263.00, NULL, 213.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (164, 164, 164, 264.00, NULL, 214.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (165, 165, 165, 265.00, NULL, 215.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (166, 166, 166, 266.00, NULL, 216.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (167, 167, 167, 267.00, NULL, 217.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (168, 168, 168, 268.00, NULL, 218.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (169, 169, 169, 269.00, NULL, 219.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (170, 170, 170, 270.00, NULL, 220.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (171, 171, 171, 271.00, NULL, 221.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (172, 172, 172, 272.00, NULL, 222.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (173, 173, 173, 273.00, NULL, 223.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (174, 174, 174, 274.00, NULL, 224.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (175, 175, 175, 275.00, NULL, 225.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (176, 176, 176, 276.00, NULL, 226.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (177, 177, 177, 277.00, NULL, 227.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (178, 178, 178, 278.00, NULL, 228.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (179, 179, 179, 279.00, NULL, 229.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (180, 180, 180, 280.00, NULL, 230.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (181, 181, 181, 281.00, NULL, 231.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (182, 182, 182, 282.00, NULL, 232.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (183, 183, 183, 283.00, NULL, 233.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (184, 184, 184, 284.00, NULL, 234.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (185, 185, 185, 285.00, NULL, 235.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (186, 186, 186, 286.00, NULL, 236.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (187, 187, 187, 287.00, NULL, 237.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (188, 188, 188, 288.00, NULL, 238.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (189, 189, 189, 289.00, NULL, 239.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (190, 190, 190, 290.00, NULL, 240.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (191, 191, 191, 291.00, NULL, 241.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (192, 192, 192, 292.00, NULL, 242.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (193, 193, 193, 293.00, NULL, 243.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (194, 194, 194, 294.00, NULL, 244.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (195, 195, 195, 295.00, NULL, 245.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (196, 196, 196, 296.00, NULL, 246.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (197, 197, 197, 297.00, NULL, 247.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (198, 198, 198, 298.00, NULL, 248.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (199, 199, 199, 299.00, NULL, 249.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (200, 200, 200, 300.00, NULL, 250.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (201, 201, 201, 301.00, NULL, 251.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (202, 202, 202, 302.00, NULL, 252.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (203, 203, 203, 303.00, NULL, 253.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (204, 204, 204, 304.00, NULL, 254.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (205, 205, 205, 305.00, NULL, 255.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (206, 206, 206, 306.00, NULL, 256.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (207, 207, 207, 307.00, NULL, 257.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (208, 208, 208, 308.00, NULL, 258.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (209, 209, 209, 309.00, NULL, 259.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (210, 210, 210, 310.00, NULL, 260.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (211, 211, 211, 311.00, NULL, 261.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (212, 212, 212, 312.00, NULL, 262.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (213, 213, 213, 313.00, NULL, 263.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (214, 214, 214, 314.00, NULL, 264.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (215, 215, 215, 315.00, NULL, 265.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (216, 216, 216, 316.00, NULL, 266.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (217, 217, 217, 317.00, NULL, 267.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (218, 218, 218, 318.00, NULL, 268.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (219, 219, 219, 319.00, NULL, 269.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (220, 220, 220, 320.00, NULL, 270.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (221, 221, 221, 321.00, NULL, 271.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (222, 222, 222, 322.00, NULL, 272.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (223, 223, 223, 323.00, NULL, 273.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (224, 224, 224, 324.00, NULL, 274.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (225, 225, 225, 325.00, NULL, 275.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (226, 226, 226, 326.00, NULL, 276.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (227, 227, 227, 327.00, NULL, 277.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (228, 228, 228, 328.00, NULL, 278.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (229, 229, 229, 329.00, NULL, 279.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (230, 230, 230, 330.00, NULL, 280.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (231, 231, 231, 331.00, NULL, 281.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (232, 232, 232, 332.00, NULL, 282.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (233, 233, 233, 333.00, NULL, 283.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (234, 234, 234, 334.00, NULL, 284.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (235, 235, 235, 335.00, NULL, 285.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (236, 236, 236, 336.00, NULL, 286.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (237, 237, 237, 337.00, NULL, 287.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (238, 238, 238, 338.00, NULL, 288.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (239, 239, 239, 339.00, NULL, 289.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (240, 240, 240, 340.00, NULL, 290.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (241, 241, 241, 341.00, NULL, 291.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (242, 242, 242, 342.00, NULL, 292.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (243, 243, 243, 343.00, NULL, 293.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (244, 244, 244, 344.00, NULL, 294.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (245, 245, 245, 345.00, NULL, 295.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (246, 246, 246, 346.00, NULL, 296.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (247, 247, 247, 347.00, NULL, 297.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (248, 248, 248, 348.00, NULL, 298.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (249, 249, 249, 349.00, NULL, 299.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (250, 250, 250, 350.00, NULL, 300.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (251, 251, 251, 351.00, NULL, 301.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (252, 252, 252, 352.00, NULL, 302.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (253, 253, 253, 353.00, NULL, 303.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (254, 254, 254, 354.00, NULL, 304.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (255, 255, 255, 355.00, NULL, 305.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (256, 256, 256, 356.00, NULL, 306.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (257, 257, 257, 357.00, NULL, 307.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (258, 258, 258, 358.00, NULL, 308.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (259, 259, 259, 359.00, NULL, 309.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (260, 260, 260, 360.00, NULL, 310.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (261, 261, 261, 361.00, NULL, 311.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (262, 262, 262, 362.00, NULL, 312.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (263, 263, 263, 363.00, NULL, 313.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (264, 264, 264, 364.00, NULL, 314.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (265, 265, 265, 365.00, NULL, 315.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (266, 266, 266, 366.00, NULL, 316.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (267, 267, 267, 367.00, NULL, 317.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (268, 268, 268, 368.00, NULL, 318.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (269, 269, 269, 369.00, NULL, 319.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (270, 270, 270, 370.00, NULL, 320.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (271, 271, 271, 371.00, NULL, 321.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (272, 272, 272, 372.00, NULL, 322.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (273, 273, 273, 373.00, NULL, 323.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (274, 274, 274, 374.00, NULL, 324.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (275, 275, 275, 375.00, NULL, 325.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (276, 276, 276, 376.00, NULL, 326.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (277, 277, 277, 377.00, NULL, 327.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (278, 278, 278, 378.00, NULL, 328.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (279, 279, 279, 379.00, NULL, 329.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (280, 280, 280, 380.00, NULL, 330.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (281, 281, 281, 381.00, NULL, 331.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (282, 282, 282, 382.00, NULL, 332.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (283, 283, 283, 383.00, NULL, 333.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (284, 284, 284, 384.00, NULL, 334.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (285, 285, 285, 385.00, NULL, 335.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (286, 286, 286, 386.00, NULL, 336.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (287, 287, 287, 387.00, NULL, 337.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (288, 288, 288, 388.00, NULL, 338.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (289, 289, 289, 389.00, NULL, 339.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (290, 290, 290, 390.00, NULL, 340.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (291, 291, 291, 391.00, NULL, 341.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (292, 292, 292, 392.00, NULL, 342.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (293, 293, 293, 393.00, NULL, 343.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (294, 294, 294, 394.00, NULL, 344.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (295, 295, 295, 395.00, NULL, 345.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (296, 296, 296, 396.00, NULL, 346.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (297, 297, 297, 397.00, NULL, 347.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (298, 298, 298, 398.00, NULL, 348.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (299, 299, 299, 399.00, NULL, 349.00);
INSERT INTO public.supply_product (record_id, supply_id, product_id, quantity, expiration_date, supplier_price) OVERRIDING SYSTEM VALUE VALUES (300, 300, 300, 400.00, NULL, 350.00);


--
-- Data for Name: write_off; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (2, 2, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (3, 3, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (4, 4, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (5, 5, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (6, 6, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (7, 7, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (8, 8, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (9, 9, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (10, 10, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (11, 11, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (12, 12, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (13, 13, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (14, 14, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (15, 15, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (16, 16, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (17, 17, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (18, 18, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (19, 19, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (20, 20, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (21, 21, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (22, 22, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (23, 23, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (24, 24, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (25, 25, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (26, 26, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (27, 27, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (28, 28, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (29, 29, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (30, 30, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (31, 31, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (32, 32, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (33, 33, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (34, 34, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (35, 35, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (36, 36, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (37, 37, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (38, 38, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (39, 39, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (40, 40, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (41, 41, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (42, 42, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (43, 43, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (44, 44, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (45, 45, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (46, 46, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (47, 47, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (48, 48, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (49, 49, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (50, 50, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (51, 51, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (52, 52, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (53, 53, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (54, 54, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (55, 55, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (56, 56, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (57, 57, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (58, 58, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (59, 59, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (60, 60, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (61, 61, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (62, 62, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (63, 63, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (64, 64, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (65, 65, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (66, 66, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (67, 67, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (68, 68, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (69, 69, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (70, 70, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (71, 71, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (72, 72, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (73, 73, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (74, 74, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (75, 75, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (76, 76, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (77, 77, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (78, 78, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (79, 79, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (80, 80, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (81, 81, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (82, 82, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (83, 83, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (84, 84, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (85, 85, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (86, 86, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (87, 87, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (88, 88, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (89, 89, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (90, 90, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (91, 91, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (92, 92, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (93, 93, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (94, 94, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (95, 95, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (96, 96, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (97, 97, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (98, 98, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (99, 99, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (100, 100, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (101, 101, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (102, 102, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (103, 103, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (104, 104, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (105, 105, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (106, 106, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (107, 107, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (108, 108, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (109, 109, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (110, 110, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (111, 111, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (112, 112, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (113, 113, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (114, 114, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (115, 115, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (116, 116, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (117, 117, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (118, 118, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (119, 119, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (120, 120, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (121, 121, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (122, 122, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (123, 123, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (124, 124, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (125, 125, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (126, 126, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (127, 127, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (128, 128, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (129, 129, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (130, 130, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (131, 131, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (132, 132, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (133, 133, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (134, 134, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (135, 135, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (136, 136, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (137, 137, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (138, 138, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (139, 139, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (140, 140, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (141, 141, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (142, 142, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (143, 143, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (144, 144, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (145, 145, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (146, 146, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (147, 147, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (148, 148, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (149, 149, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (150, 150, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (151, 151, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (152, 152, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (153, 153, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (154, 154, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (155, 155, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (156, 156, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (157, 157, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (158, 158, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (159, 159, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (160, 160, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (161, 161, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (162, 162, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (163, 163, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (164, 164, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (165, 165, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (166, 166, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (167, 167, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (168, 168, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (169, 169, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (170, 170, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (171, 171, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (172, 172, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (173, 173, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (174, 174, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (175, 175, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (176, 176, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (177, 177, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (178, 178, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (179, 179, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (180, 180, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (181, 181, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (182, 182, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (183, 183, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (184, 184, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (185, 185, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (186, 186, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (187, 187, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (188, 188, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (189, 189, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (190, 190, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (191, 191, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (192, 192, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (193, 193, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (194, 194, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (195, 195, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (196, 196, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (197, 197, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (198, 198, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (199, 199, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (200, 200, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (201, 201, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (202, 202, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (203, 203, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (204, 204, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (205, 205, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (206, 206, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (207, 207, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (208, 208, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (209, 209, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (210, 210, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (211, 211, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (212, 212, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (213, 213, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (214, 214, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (215, 215, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (216, 216, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (217, 217, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (218, 218, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (219, 219, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (220, 220, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (221, 221, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (222, 222, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (223, 223, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (224, 224, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (225, 225, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (226, 226, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (227, 227, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (228, 228, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (229, 229, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (230, 230, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (231, 231, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (232, 232, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (233, 233, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (234, 234, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (235, 235, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (236, 236, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (237, 237, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (238, 238, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (239, 239, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (240, 240, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (241, 241, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (242, 242, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (243, 243, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (244, 244, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (245, 245, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (246, 246, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (247, 247, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (248, 248, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (249, 249, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (250, 250, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (251, 251, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (252, 252, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (253, 253, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (254, 254, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (255, 255, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (256, 256, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (257, 257, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (258, 258, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (259, 259, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (260, 260, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (261, 261, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (262, 262, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (263, 263, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (264, 264, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (265, 265, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (266, 266, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (267, 267, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (268, 268, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (269, 269, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (270, 270, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (271, 271, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (272, 272, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (273, 273, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (274, 274, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (275, 275, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (276, 276, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (277, 277, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (278, 278, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (279, 279, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (280, 280, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (281, 281, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (282, 282, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (283, 283, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (284, 284, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (285, 285, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (286, 286, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (287, 287, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (288, 288, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (289, 289, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (290, 290, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (291, 291, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (292, 292, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (293, 293, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (294, 294, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (295, 295, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (296, 296, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (297, 297, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (298, 298, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (299, 299, 'Порча товара', '2026-10-25');
INSERT INTO public.write_off (write_off_id, employee_id, reason, write_off_date) OVERRIDING SYSTEM VALUE VALUES (300, 300, 'Порча товара', '2026-10-25');


--
-- Data for Name: write_off_product; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (2, 2, 2, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (3, 3, 3, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (4, 4, 4, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (5, 5, 5, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (6, 6, 6, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (7, 7, 7, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (8, 8, 8, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (9, 9, 9, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (10, 10, 10, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (11, 11, 11, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (12, 12, 12, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (13, 13, 13, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (14, 14, 14, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (15, 15, 15, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (16, 16, 16, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (17, 17, 17, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (18, 18, 18, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (19, 19, 19, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (20, 20, 20, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (21, 21, 21, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (22, 22, 22, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (23, 23, 23, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (24, 24, 24, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (25, 25, 25, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (26, 26, 26, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (27, 27, 27, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (28, 28, 28, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (29, 29, 29, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (30, 30, 30, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (31, 31, 31, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (32, 32, 32, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (33, 33, 33, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (34, 34, 34, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (35, 35, 35, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (36, 36, 36, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (37, 37, 37, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (38, 38, 38, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (39, 39, 39, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (40, 40, 40, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (41, 41, 41, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (42, 42, 42, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (43, 43, 43, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (44, 44, 44, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (45, 45, 45, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (46, 46, 46, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (47, 47, 47, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (48, 48, 48, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (49, 49, 49, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (50, 50, 50, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (51, 51, 51, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (52, 52, 52, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (53, 53, 53, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (54, 54, 54, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (55, 55, 55, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (56, 56, 56, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (57, 57, 57, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (58, 58, 58, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (59, 59, 59, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (60, 60, 60, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (61, 61, 61, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (62, 62, 62, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (63, 63, 63, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (64, 64, 64, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (65, 65, 65, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (66, 66, 66, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (67, 67, 67, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (68, 68, 68, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (69, 69, 69, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (70, 70, 70, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (71, 71, 71, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (72, 72, 72, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (73, 73, 73, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (74, 74, 74, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (75, 75, 75, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (76, 76, 76, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (77, 77, 77, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (78, 78, 78, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (79, 79, 79, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (80, 80, 80, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (81, 81, 81, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (82, 82, 82, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (83, 83, 83, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (84, 84, 84, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (85, 85, 85, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (86, 86, 86, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (87, 87, 87, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (88, 88, 88, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (89, 89, 89, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (90, 90, 90, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (91, 91, 91, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (92, 92, 92, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (93, 93, 93, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (94, 94, 94, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (95, 95, 95, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (96, 96, 96, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (97, 97, 97, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (98, 98, 98, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (99, 99, 99, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (100, 100, 100, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (101, 101, 101, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (102, 102, 102, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (103, 103, 103, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (104, 104, 104, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (105, 105, 105, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (106, 106, 106, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (107, 107, 107, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (108, 108, 108, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (109, 109, 109, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (110, 110, 110, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (111, 111, 111, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (112, 112, 112, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (113, 113, 113, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (114, 114, 114, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (115, 115, 115, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (116, 116, 116, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (117, 117, 117, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (118, 118, 118, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (119, 119, 119, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (120, 120, 120, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (121, 121, 121, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (122, 122, 122, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (123, 123, 123, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (124, 124, 124, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (125, 125, 125, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (126, 126, 126, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (127, 127, 127, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (128, 128, 128, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (129, 129, 129, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (130, 130, 130, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (131, 131, 131, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (132, 132, 132, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (133, 133, 133, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (134, 134, 134, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (135, 135, 135, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (136, 136, 136, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (137, 137, 137, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (138, 138, 138, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (139, 139, 139, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (140, 140, 140, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (141, 141, 141, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (142, 142, 142, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (143, 143, 143, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (144, 144, 144, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (145, 145, 145, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (146, 146, 146, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (147, 147, 147, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (148, 148, 148, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (149, 149, 149, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (150, 150, 150, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (151, 151, 151, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (152, 152, 152, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (153, 153, 153, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (154, 154, 154, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (155, 155, 155, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (156, 156, 156, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (157, 157, 157, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (158, 158, 158, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (159, 159, 159, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (160, 160, 160, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (161, 161, 161, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (162, 162, 162, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (163, 163, 163, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (164, 164, 164, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (165, 165, 165, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (166, 166, 166, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (167, 167, 167, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (168, 168, 168, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (169, 169, 169, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (170, 170, 170, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (171, 171, 171, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (172, 172, 172, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (173, 173, 173, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (174, 174, 174, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (175, 175, 175, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (176, 176, 176, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (177, 177, 177, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (178, 178, 178, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (179, 179, 179, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (180, 180, 180, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (181, 181, 181, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (182, 182, 182, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (183, 183, 183, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (184, 184, 184, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (185, 185, 185, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (186, 186, 186, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (187, 187, 187, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (188, 188, 188, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (189, 189, 189, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (190, 190, 190, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (191, 191, 191, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (192, 192, 192, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (193, 193, 193, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (194, 194, 194, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (195, 195, 195, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (196, 196, 196, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (197, 197, 197, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (198, 198, 198, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (199, 199, 199, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (200, 200, 200, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (201, 201, 201, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (202, 202, 202, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (203, 203, 203, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (204, 204, 204, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (205, 205, 205, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (206, 206, 206, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (207, 207, 207, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (208, 208, 208, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (209, 209, 209, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (210, 210, 210, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (211, 211, 211, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (212, 212, 212, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (213, 213, 213, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (214, 214, 214, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (215, 215, 215, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (216, 216, 216, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (217, 217, 217, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (218, 218, 218, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (219, 219, 219, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (220, 220, 220, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (221, 221, 221, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (222, 222, 222, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (223, 223, 223, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (224, 224, 224, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (225, 225, 225, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (226, 226, 226, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (227, 227, 227, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (228, 228, 228, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (229, 229, 229, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (230, 230, 230, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (231, 231, 231, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (232, 232, 232, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (233, 233, 233, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (234, 234, 234, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (235, 235, 235, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (236, 236, 236, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (237, 237, 237, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (238, 238, 238, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (239, 239, 239, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (240, 240, 240, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (241, 241, 241, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (242, 242, 242, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (243, 243, 243, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (244, 244, 244, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (245, 245, 245, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (246, 246, 246, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (247, 247, 247, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (248, 248, 248, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (249, 249, 249, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (250, 250, 250, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (251, 251, 251, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (252, 252, 252, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (253, 253, 253, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (254, 254, 254, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (255, 255, 255, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (256, 256, 256, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (257, 257, 257, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (258, 258, 258, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (259, 259, 259, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (260, 260, 260, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (261, 261, 261, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (262, 262, 262, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (263, 263, 263, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (264, 264, 264, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (265, 265, 265, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (266, 266, 266, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (267, 267, 267, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (268, 268, 268, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (269, 269, 269, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (270, 270, 270, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (271, 271, 271, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (272, 272, 272, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (273, 273, 273, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (274, 274, 274, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (275, 275, 275, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (276, 276, 276, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (277, 277, 277, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (278, 278, 278, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (279, 279, 279, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (280, 280, 280, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (281, 281, 281, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (282, 282, 282, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (283, 283, 283, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (284, 284, 284, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (285, 285, 285, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (286, 286, 286, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (287, 287, 287, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (288, 288, 288, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (289, 289, 289, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (290, 290, 290, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (291, 291, 291, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (292, 292, 292, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (293, 293, 293, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (294, 294, 294, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (295, 295, 295, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (296, 296, 296, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (297, 297, 297, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (298, 298, 298, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (299, 299, 299, 1.00);
INSERT INTO public.write_off_product (record_id, write_off_id, product_id, quantity) OVERRIDING SYSTEM VALUE VALUES (300, 300, 300, 1.00);


--
-- Name: employee_employee_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.employee_employee_id_seq', 301, true);


--
-- Name: position_ref_position_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.position_ref_position_id_seq', 301, true);


--
-- Name: product_category_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_category_category_id_seq', 301, true);


--
-- Name: product_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_product_id_seq', 301, true);


--
-- Name: return_doc_return_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.return_doc_return_id_seq', 301, true);


--
-- Name: return_product_record_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.return_product_record_id_seq', 301, true);


--
-- Name: sale_product_record_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sale_product_record_id_seq', 301, true);


--
-- Name: sale_sale_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sale_sale_id_seq', 304, true);


--
-- Name: supplier_supplier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supplier_supplier_id_seq', 301, true);


--
-- Name: supply_product_record_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supply_product_record_id_seq', 301, true);


--
-- Name: supply_supply_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.supply_supply_id_seq', 301, true);


--
-- Name: write_off_product_record_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.write_off_product_record_id_seq', 301, true);


--
-- Name: write_off_write_off_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.write_off_write_off_id_seq', 301, true);


--
-- Name: employee employee_inn_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee
    ADD CONSTRAINT employee_inn_key UNIQUE (inn);


--
-- Name: employee employee_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee
    ADD CONSTRAINT employee_pkey PRIMARY KEY (employee_id);


--
-- Name: position_ref position_ref_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.position_ref
    ADD CONSTRAINT position_ref_name_key UNIQUE (name);


--
-- Name: position_ref position_ref_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.position_ref
    ADD CONSTRAINT position_ref_pkey PRIMARY KEY (position_id);


--
-- Name: product product_category_id_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_category_id_name_key UNIQUE (category_id, name);


--
-- Name: product_category product_category_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_category
    ADD CONSTRAINT product_category_name_key UNIQUE (name);


--
-- Name: product_category product_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_category
    ADD CONSTRAINT product_category_pkey PRIMARY KEY (category_id);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (product_id);


--
-- Name: return_doc return_doc_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_doc
    ADD CONSTRAINT return_doc_pkey PRIMARY KEY (return_id);


--
-- Name: return_product return_product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_product
    ADD CONSTRAINT return_product_pkey PRIMARY KEY (record_id);


--
-- Name: return_product return_product_return_id_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_product
    ADD CONSTRAINT return_product_return_id_product_id_key UNIQUE (return_id, product_id);


--
-- Name: sale sale_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT sale_pkey PRIMARY KEY (sale_id);


--
-- Name: sale_product sale_product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_product
    ADD CONSTRAINT sale_product_pkey PRIMARY KEY (record_id);


--
-- Name: sale_product sale_product_sale_id_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_product
    ADD CONSTRAINT sale_product_sale_id_product_id_key UNIQUE (sale_id, product_id);


--
-- Name: supplier supplier_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier
    ADD CONSTRAINT supplier_email_key UNIQUE (email);


--
-- Name: supplier supplier_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier
    ADD CONSTRAINT supplier_name_key UNIQUE (name);


--
-- Name: supplier supplier_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier
    ADD CONSTRAINT supplier_pkey PRIMARY KEY (supplier_id);


--
-- Name: supply supply_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supply
    ADD CONSTRAINT supply_pkey PRIMARY KEY (supply_id);


--
-- Name: supply_product supply_product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supply_product
    ADD CONSTRAINT supply_product_pkey PRIMARY KEY (record_id);


--
-- Name: write_off write_off_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.write_off
    ADD CONSTRAINT write_off_pkey PRIMARY KEY (write_off_id);


--
-- Name: write_off_product write_off_product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.write_off_product
    ADD CONSTRAINT write_off_product_pkey PRIMARY KEY (record_id);


--
-- Name: write_off_product write_off_product_write_off_id_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.write_off_product
    ADD CONSTRAINT write_off_product_write_off_id_product_id_key UNIQUE (write_off_id, product_id);


--
-- Name: employee employee_position_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee
    ADD CONSTRAINT employee_position_id_fkey FOREIGN KEY (position_id) REFERENCES public.position_ref(position_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: product product_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.product_category(category_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: return_doc return_doc_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_doc
    ADD CONSTRAINT return_doc_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employee(employee_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: return_doc return_doc_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_doc
    ADD CONSTRAINT return_doc_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sale(sale_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: return_product return_product_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_product
    ADD CONSTRAINT return_product_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: return_product return_product_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.return_product
    ADD CONSTRAINT return_product_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.return_doc(return_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: sale sale_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT sale_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employee(employee_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: sale_product sale_product_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_product
    ADD CONSTRAINT sale_product_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: sale_product sale_product_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_product
    ADD CONSTRAINT sale_product_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sale(sale_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: supply_product supply_product_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supply_product
    ADD CONSTRAINT supply_product_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: supply_product supply_product_supply_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supply_product
    ADD CONSTRAINT supply_product_supply_id_fkey FOREIGN KEY (supply_id) REFERENCES public.supply(supply_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: supply supply_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supply
    ADD CONSTRAINT supply_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier(supplier_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: write_off write_off_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.write_off
    ADD CONSTRAINT write_off_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employee(employee_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: write_off_product write_off_product_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.write_off_product
    ADD CONSTRAINT write_off_product_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: write_off_product write_off_product_write_off_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.write_off_product
    ADD CONSTRAINT write_off_product_write_off_id_fkey FOREIGN KEY (write_off_id) REFERENCES public.write_off(write_off_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict YkSUoAT5ZeQLrxrddy8IGzepaW78H5ugUXmEm2r8hSIcUs73hx78hub3pd1JRae
