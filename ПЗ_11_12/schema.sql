-- структура базы данных
--
-- PostgreSQL database dump
--

\restrict cOxwAhNQmRKPH9CKmGGMMTFQP5UjimlsbqEK7gV63V4NiaBxvu7DFbuylXgjv6b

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

\unrestrict cOxwAhNQmRKPH9CKmGGMMTFQP5UjimlsbqEK7gV63V4NiaBxvu7DFbuylXgjv6b
