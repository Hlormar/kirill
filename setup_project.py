# подготовка базы и каталога
import argparse
import os
import subprocess
import sys
from pathlib import Path

from pymongo.errors import PyMongoError

from catalog.bootstrap import check_catalog, find_mongod, prepare_database
from database import connection_uri

ROOT = Path(__file__).resolve().parent


def prepare(mongo_bin=None):
    if not os.getenv('MONGODB_URI'):
        executable = find_mongod(mongo_bin)
        runtime = ROOT / '.runtime'
        runtime.mkdir(exist_ok=True)
        (runtime / 'mongodb-bin.txt').write_text(str(executable), encoding='utf-8')
        os.environ['MONGODB_BIN'] = str(executable)
        print(f'MongoDB: {executable}', flush=True)
    elif mongo_bin:
        raise RuntimeError('Для внешней MongoDB задаётся MONGODB_URI; параметр --mongo-bin не требуется.')
    print('Подготовка MongoDB, индексов и начального каталога...', flush=True)
    db = prepare_database()
    try:
        address = 'внешняя MongoDB' if os.getenv('MONGODB_URI') else connection_uri()
        print(f'Подключение: {address}', flush=True)
        print(check_catalog(db), flush=True)
        tracks = sum(len(album.get('tracks', [])) for album in db.albums.find({}, {'tracks': 1}))
        print(f'Сохранено треков: {tracks}. Существующие документы не заменяются.', flush=True)
    finally:
        db.client.close()
    subprocess.run([sys.executable, str(ROOT / 'manage.py'), 'check'], cwd=ROOT, check=True)
    print('Подготовка завершена. Вход без логина и пароля.', flush=True)
    print(r'Запуск: .\.venv\Scripts\python.exe manage.py runserver 127.0.0.1:8014', flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Подготовка проекта ПЗ 13–14')
    parser.add_argument('--mongo-bin', help='Папка bin MongoDB или путь к mongod.exe')
    args = parser.parse_args()
    try:
        prepare(args.mongo_bin)
    except (RuntimeError, OSError, PyMongoError, subprocess.CalledProcessError) as error:
        print(f'Ошибка подготовки: {error}', file=sys.stderr)
        sys.exit(1)
