-- дополнительные учебные продажи для проверки статистики за несколько лет
DO $dashboard_demo$
DECLARE
    seller_count integer;
BEGIN
    -- Повторный запуск не дублирует набор; существующие операции не удаляются.
    IF EXISTS (
        SELECT 1 FROM public.sale
        WHERE sale_id > 300 AND sale_date < DATE '2026-01-01'
    ) THEN
        RAISE NOTICE 'Многолетний демонстрационный набор уже загружен.';
        RETURN;
    END IF;

    SELECT count(*) INTO seller_count
    FROM public.employee e
    JOIN public.position_ref p ON p.position_id = e.position_id
    WHERE p.name LIKE 'Продавец%';
    IF seller_count < 3 THEN
        RAISE EXCEPTION 'Для демонстрационного набора нужны как минимум три сотрудника-продавца.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public.product) THEN
        RAISE EXCEPTION 'Невозможно создать демонстрационные продажи без товаров.';
    END IF;

    CREATE TEMP TABLE _dashboard_demo_sales ON COMMIT DROP AS
    WITH employee_pool AS (
        SELECT e.employee_id,
               row_number() OVER (ORDER BY e.employee_id)::integer AS employee_no
        FROM public.employee e
        JOIN public.position_ref p ON p.position_id = e.position_id
        WHERE p.name LIKE 'Продавец%'
    ),
    employee_summary AS (
        SELECT count(*)::integer AS total,
               greatest(1, ceil(count(*) * 0.15)::integer) AS top_count,
               greatest(1, ceil(count(*) * 0.30)::integer) AS middle_count
        FROM employee_pool
    ),
    product_pool AS (
        SELECT product_id, price,
               row_number() OVER (ORDER BY product_id)::integer AS product_no
        FROM public.product
    ),
    product_summary AS (
        SELECT count(*)::integer AS total FROM product_pool
    ),
    numbered AS (
        SELECT sample_no,
               CASE
                   WHEN sample_no % 10 < 5
                       THEN 1 + ((sample_no / 10) % employee_summary.top_count)
                   WHEN sample_no % 10 < 8
                       THEN employee_summary.top_count + 1
                            + ((sample_no / 10) % employee_summary.middle_count)
                   ELSE employee_summary.top_count + employee_summary.middle_count + 1
                        + ((sample_no / 10) % greatest(1, employee_summary.total
                              - employee_summary.top_count - employee_summary.middle_count))
               END AS employee_no,
               (sample_no * 37) % 1826 AS day_offset,
               1 + ((sample_no * 13) % product_summary.total) AS product_no,
               1 + ((sample_no * 7) % 8) AS quantity,
               sample_no % 4 = 0 AS is_card
        FROM generate_series(1, 1200) AS sample_no
        CROSS JOIN employee_summary
        CROSS JOIN product_summary
    )
    SELECT n.sample_no,
           nextval(pg_get_serial_sequence('public.sale', 'sale_id')::regclass)::integer AS sale_id,
           e.employee_id,
           DATE '2021-01-01' + n.day_offset AS sale_date,
           CASE WHEN n.is_card THEN 'безналичные' ELSE 'наличные' END::varchar(20) AS payment_method,
           CASE WHEN n.is_card
                THEN format('**** **** **** %s', lpad((1000 + n.sample_no % 9000)::text, 4, '0'))
                ELSE NULL
           END::varchar(25) AS masked_card,
           p.product_id,
           n.quantity::numeric(12,2) AS quantity,
           p.price::numeric(12,2) AS unit_price
    FROM numbered n
    JOIN employee_pool e ON e.employee_no = n.employee_no
    JOIN product_pool p ON p.product_no = n.product_no;

    INSERT INTO public.sale (sale_id, employee_id, sale_date, payment_method, masked_card)
    OVERRIDING SYSTEM VALUE
    SELECT sale_id, employee_id, sale_date, payment_method, masked_card
    FROM _dashboard_demo_sales
    ORDER BY sample_no;

    INSERT INTO public.sale_product (sale_id, product_id, quantity, unit_price)
    SELECT sale_id, product_id, quantity, unit_price
    FROM _dashboard_demo_sales
    ORDER BY sample_no;

    CREATE TEMP TABLE _dashboard_demo_returns ON COMMIT DROP AS
    SELECT sample_no,
           nextval(pg_get_serial_sequence('public.return_doc', 'return_id')::regclass)::integer AS return_id,
           sale_id, employee_id, product_id,
           sale_date + 1 + (sample_no % 30) AS return_date,
           least(quantity, (1 + sample_no % 3)::numeric(12,2)) AS quantity,
           unit_price
    FROM _dashboard_demo_sales
    WHERE sample_no % 10 = 0;

    INSERT INTO public.return_doc (return_id, sale_id, employee_id, return_date)
    OVERRIDING SYSTEM VALUE
    SELECT return_id, sale_id, employee_id, return_date
    FROM _dashboard_demo_returns
    ORDER BY sample_no;

    INSERT INTO public.return_product (return_id, product_id, quantity, unit_price)
    SELECT return_id, product_id, quantity, unit_price
    FROM _dashboard_demo_returns
    ORDER BY sample_no;

    RAISE NOTICE 'Добавлено 1200 продаж и 120 возвратов за 2021–2025 годы.';
END
$dashboard_demo$;

-- Исправляем даты и при повторной подготовке ранее загруженного набора.
WITH first_sale AS (
    SELECT employee_id, min(sale_date) AS first_day
    FROM public.sale
    WHERE sale_id > 300 AND sale_date BETWEEN DATE '2021-01-01' AND DATE '2025-12-31'
    GROUP BY employee_id
)
UPDATE public.employee AS e
SET hire_date = (s.first_day - make_interval(months => 2 + e.employee_id % 5))::date
FROM first_sale AS s
WHERE e.employee_id = s.employee_id
  AND e.hire_date > s.first_day;
