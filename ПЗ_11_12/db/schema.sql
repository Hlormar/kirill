CREATE TABLE IF NOT EXISTS supplier (
    supplier_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(120) NOT NULL UNIQUE,
    email varchar(160) NOT NULL UNIQUE CHECK (position('@' in email) > 1)
);
CREATE TABLE IF NOT EXISTS product_category (
    category_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(100) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS position_ref (
    position_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(80) NOT NULL UNIQUE,
    salary numeric(12,2) NOT NULL CHECK (salary >= 0)
);
CREATE TABLE IF NOT EXISTS product (
    product_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id integer NOT NULL REFERENCES product_category(category_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    name varchar(160) NOT NULL,
    price numeric(12,2) NOT NULL CHECK (price >= 0),
    UNIQUE(category_id,name)
);
CREATE TABLE IF NOT EXISTS employee (
    employee_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    position_id integer NOT NULL REFERENCES position_ref(position_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    surname varchar(80) NOT NULL,
    first_name varchar(80) NOT NULL,
    patronymic varchar(80),
    inn varchar(12) UNIQUE,
    phone varchar(30),
    hire_date date NOT NULL,
    dismissal_date date,
    CHECK (dismissal_date IS NULL OR dismissal_date >= hire_date)
);
CREATE TABLE IF NOT EXISTS supply (
    supply_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id integer NOT NULL REFERENCES supplier(supplier_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    supply_date date NOT NULL
);
CREATE TABLE IF NOT EXISTS supply_product (
    record_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supply_id integer NOT NULL REFERENCES supply(supply_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    product_id integer NOT NULL REFERENCES product(product_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    quantity numeric(12,2) NOT NULL CHECK (quantity > 0),
    expiration_date date,
    supplier_price numeric(12,2) NOT NULL CHECK (supplier_price >= 0)
);
CREATE TABLE IF NOT EXISTS sale (
    sale_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id integer NOT NULL REFERENCES employee(employee_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    sale_date date NOT NULL,
    payment_method varchar(20) NOT NULL CHECK (payment_method IN ('наличные','безналичные')),
    masked_card varchar(25),
    CHECK ((payment_method='безналичные' AND masked_card IS NOT NULL) OR (payment_method='наличные' AND masked_card IS NULL))
);
CREATE TABLE IF NOT EXISTS sale_product (
    record_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sale_id integer NOT NULL REFERENCES sale(sale_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    product_id integer NOT NULL REFERENCES product(product_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    quantity numeric(12,2) NOT NULL CHECK (quantity > 0),
    unit_price numeric(12,2) NOT NULL CHECK (unit_price >= 0),
    UNIQUE(sale_id,product_id)
);
CREATE TABLE IF NOT EXISTS return_doc (
    return_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sale_id integer NOT NULL REFERENCES sale(sale_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    employee_id integer NOT NULL REFERENCES employee(employee_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    return_date date NOT NULL
);
CREATE TABLE IF NOT EXISTS return_product (
    record_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    return_id integer NOT NULL REFERENCES return_doc(return_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    product_id integer NOT NULL REFERENCES product(product_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    quantity numeric(12,2) NOT NULL CHECK (quantity > 0),
    unit_price numeric(12,2) NOT NULL CHECK (unit_price >= 0),
    UNIQUE(return_id,product_id)
);
CREATE TABLE IF NOT EXISTS write_off (
    write_off_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id integer NOT NULL REFERENCES employee(employee_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    reason varchar(200) NOT NULL,
    write_off_date date NOT NULL
);
CREATE TABLE IF NOT EXISTS write_off_product (
    record_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    write_off_id integer NOT NULL REFERENCES write_off(write_off_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    product_id integer NOT NULL REFERENCES product(product_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    quantity numeric(12,2) NOT NULL CHECK (quantity > 0),
    UNIQUE(write_off_id,product_id)
);
CREATE TABLE IF NOT EXISTS app_user (
    user_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username varchar(80) NOT NULL UNIQUE,
    password_hash varchar(200) NOT NULL,
    role varchar(20) NOT NULL CHECK (role IN ('admin','viewer')),
    is_active boolean NOT NULL DEFAULT true
);
