INSERT INTO product_category(name)
SELECT 'Категория ' || g FROM generate_series(1,300) g
ON CONFLICT (name) DO NOTHING;
INSERT INTO position_ref(name,salary)
SELECT 'Должность ' || g, 40000 + g FROM generate_series(1,300) g
ON CONFLICT (name) DO NOTHING;
INSERT INTO supplier(name,email)
SELECT 'Поставщик ' || g, 'supplier' || g || '@example.ru' FROM generate_series(1,300) g
ON CONFLICT (name) DO NOTHING;
INSERT INTO product(category_id,name,price)
SELECT c.category_id, 'Товар ' || g, 100 + g FROM generate_series(1,300) g JOIN product_category c ON c.name='Категория ' || g
ON CONFLICT (category_id,name) DO NOTHING;
INSERT INTO employee(position_id,surname,first_name,patronymic,inn,phone,hire_date)
SELECT p.position_id, 'Фамилия' || g, 'Имя' || g, 'Отчество' || g, lpad(g::text,12,'0'), '+7-900-' || lpad(g::text,7,'0'), DATE '2026-01-01' + (g % 250) FROM generate_series(1,300) g JOIN position_ref p ON p.name='Должность ' || g
ON CONFLICT (inn) DO NOTHING;
INSERT INTO supply(supplier_id,supply_date)
SELECT s.supplier_id, DATE '2026-09-01' + (g % 30) FROM generate_series(1,300) g JOIN supplier s ON s.name='Поставщик ' || g
ON CONFLICT DO NOTHING;
INSERT INTO supply_product(supply_id,product_id,quantity,supplier_price)
SELECT sh.supply_id,p.product_id,100+g,50+g FROM generate_series(1,300) g JOIN product p ON p.name='Товар ' || g JOIN supply sh ON sh.supply_id=g
ON CONFLICT DO NOTHING;
INSERT INTO sale(employee_id,sale_date,payment_method,masked_card)
SELECT e.employee_id,DATE '2026-10-01' + (g % 20),CASE WHEN g%2=0 THEN 'безналичные' ELSE 'наличные' END,CASE WHEN g%2=0 THEN '**** **** **** ' || lpad(g::text,4,'0') ELSE NULL END FROM generate_series(1,300) g JOIN employee e ON e.employee_id=g
ON CONFLICT DO NOTHING;
INSERT INTO sale_product(sale_id,product_id,quantity,unit_price)
SELECT g,p.product_id,1+(g%5),100+g FROM generate_series(1,300) g JOIN product p ON p.name='Товар ' || g
ON CONFLICT (sale_id,product_id) DO NOTHING;
INSERT INTO return_doc(sale_id,employee_id,return_date)
SELECT g,g,DATE '2026-10-21' + (g % 5) FROM generate_series(1,300) g
ON CONFLICT DO NOTHING;
INSERT INTO return_product(return_id,product_id,quantity,unit_price)
SELECT g,p.product_id,1,100+g FROM generate_series(1,300) g JOIN product p ON p.name='Товар ' || g
ON CONFLICT (return_id,product_id) DO NOTHING;
INSERT INTO write_off(employee_id,reason,write_off_date)
SELECT g,'Порча товара',DATE '2026-10-25' FROM generate_series(1,300) g
ON CONFLICT DO NOTHING;
INSERT INTO write_off_product(write_off_id,product_id,quantity)
SELECT g,p.product_id,1 FROM generate_series(1,300) g JOIN product p ON p.name='Товар ' || g
ON CONFLICT (write_off_id,product_id) DO NOTHING;
