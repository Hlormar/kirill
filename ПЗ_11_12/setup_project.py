# подготовка базы и аккаунтов
"""Create the database, load the bundled SQL and configure Django accounts."""
import argparse
import os
import sys

import psycopg
from psycopg import sql

from local_database import ROOT, RUNTIME, database_options, run_process, setup_instance

TABLES = ('employee', 'position_ref', 'product', 'product_category', 'sale', 'sale_product',
          'supplier', 'supply', 'supply_product', 'return_doc', 'return_product', 'write_off', 'write_off_product')


def prepare(postgres_bin=None):
    config = setup_instance(postgres_bin)
    options = database_options(config)
    with psycopg.connect(**dict(options, dbname='postgres'), autocommit=True) as connection:
        exists = connection.execute('SELECT 1 FROM pg_database WHERE datname = %s', (config['database'],)).fetchone()
        if not exists:
            connection.execute(sql.SQL('CREATE DATABASE {}').format(sql.Identifier(config['database'])))
    with psycopg.connect(**options) as connection:
        tables = {row[0] for row in connection.execute("SELECT tablename FROM pg_tables WHERE schemaname = 'public'")}
    existing = tables.intersection(TABLES)
    if existing and existing != set(TABLES):
        raise RuntimeError('База содержит только часть предметных таблиц. Автоматическое удаление данных не выполняется.')
    environment = os.environ.copy()
    for key in list(environment):
        if key.startswith('PG') or key in ['LAB_ADMIN_PASSWORD', 'LAB_READER_PASSWORD', 'LAB_EMPLOYEE_PASSWORD', 'SHOP_USE_EXTERNAL_DB']:
            environment.pop(key)
    environment.update(PGHOST=config['host'], PGPORT=str(config['port']), PGDATABASE=config['database'],
                       PGUSER=config['user'], PGPASSWORD=options['password'], PYTHONUTF8='1', PYTHONIOENCODING='utf-8')
    if not existing:
        print('Загрузка схемы и исходных данных из database.sql...', flush=True)
        run_process([config['bin'] + '/psql.exe', '-X', '-v', 'ON_ERROR_STOP=1', '-1',
                     '-d', config['database'], '-f', ROOT / 'database.sql'], env=environment, log=RUNTIME / 'import.log')
    else:
        print('Предметные таблицы уже существуют: записи сохраняются.', flush=True)
    print('Проверка многолетнего набора для статистики...', flush=True)
    run_process([config['bin'] + '/psql.exe', '-X', '-v', 'ON_ERROR_STOP=1', '-1',
                 '-d', config['database'], '-f', ROOT / 'dashboard_demo.sql'],
                env=environment, log=RUNTIME / 'dashboard-demo-data.log')
    for arguments in [('migrate', '--noinput'), ('demo_users',), ('check',)]:
        result = run_process([sys.executable, ROOT / 'manage.py', *arguments], env=environment)
        print(result.stdout, end='', flush=True)
    with psycopg.connect(**options) as connection:
        counts = {table: connection.execute(sql.SQL('SELECT count(*) FROM {}').format(sql.Identifier(table))).fetchone()[0]
                  for table in TABLES}
    print(f'Готово: {len(counts)} предметных таблиц, {sum(counts.values())} записей.', flush=True)
    print('Аккаунты lab_admin, lab_reader и lab_employee созданы. Пароли указаны в shop/management/commands/demo_users.py.', flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Подготовка проекта ПЗ 11–12')
    parser.add_argument('--postgres-bin')
    arguments = parser.parse_args()
    try:
        prepare(arguments.postgres_bin)
    except (RuntimeError, psycopg.Error, OSError) as error:
        print(f'Ошибка подготовки: {error}', file=sys.stderr)
        sys.exit(1)
