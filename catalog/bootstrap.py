# запуск и подготовка mongodb
import os
import json
import shutil
import socket
import subprocess
import time
from pathlib import Path

from bson import json_util
from pymongo import MongoClient
from pymongo.errors import OperationFailure, PyMongoError

from database import album_pipeline, connect, initialize, transaction

ROOT = Path(__file__).resolve().parent.parent


def find_mongod(preferred=None):
    saved = ROOT / '.runtime/mongodb-bin.txt'
    candidates = [preferred, os.getenv('MONGODB_BIN')]
    if saved.is_file():
        candidates.append(saved.read_text(encoding='utf-8').strip())
    candidates.append(shutil.which('mongod'))
    installed = Path(os.getenv('ProgramFiles', 'C:/Program Files'))
    candidates.extend(sorted(installed.glob('MongoDB/Server/*/bin/mongod.exe'), reverse=True))
    for candidate in candidates:
        if not candidate:
            continue
        path = Path(candidate)
        if path.is_dir():
            path = path / ('mongod.exe' if os.name == 'nt' else 'mongod')
        if path.is_file():
            return path.resolve()
    raise RuntimeError('Не найден MongoDB Community Server. Установите его и повторите setup.ps1. '
                       'Для нестандартного пути укажите -MongoBin "D:\\MongoDB\\bin".')


def database_directory(client):
    options = client.admin.command('getCmdLineOpts').get('parsed', {})
    path = options.get('storage', {}).get('dbPath')
    return Path(path).resolve() if path else None


def local_database_config():
    config_file = ROOT / '.runtime/mongodb-config.json'
    data_dir = (ROOT / '.runtime/mongodb').resolve()
    if config_file.is_file():
        return json.loads(config_file.read_text(encoding='utf-8'))
    legacy_data = (data_dir / 'WiredTiger').is_file()
    for port in range(27019, 27020 if legacy_data else 27119):
        with socket.socket() as probe:
            if os.name == 'nt':
                probe.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
            try:
                probe.bind(('127.0.0.1', port))
                break
            except OSError:
                client = MongoClient(f'mongodb://127.0.0.1:{port}/?directConnection=true',
                                     serverSelectionTimeoutMS=700)
                try:
                    if database_directory(client) == data_dir:
                        break
                except PyMongoError:
                    pass
                finally:
                    client.close()
    else:
        if legacy_data:
            raise RuntimeError('Порт существующей базы 27019 занят другой программой. Данные сохранены.')
        raise RuntimeError('Не найден свободный локальный порт MongoDB.')
    config = {'port': port, 'uri': f'mongodb://127.0.0.1:{port}/?replicaSet=music_catalog_rs'}
    config_file.parent.mkdir(exist_ok=True)
    temporary = config_file.with_suffix('.tmp')
    temporary.write_text(json.dumps(config, indent=2), encoding='utf-8')
    temporary.replace(config_file)
    return config


def start_database():
    if os.getenv('MONGODB_URI'):
        db = connect()
        db.command('ping')
        return db
    config = local_database_config()
    port = config['port']
    direct = MongoClient(f'mongodb://127.0.0.1:{port}/?directConnection=true', serverSelectionTimeoutMS=700)
    try:
        direct.admin.command('ping')
    except PyMongoError:
        executable = str(find_mongod())
        data_dir = ROOT / '.runtime/mongodb'
        data_dir.mkdir(parents=True, exist_ok=True)
        subprocess.Popen([executable, '--dbpath', str(data_dir), '--logpath', str(data_dir / 'mongodb.log'),
                          '--logappend', '--bind_ip', '127.0.0.1', '--port', str(port),
                          '--replSet', 'music_catalog_rs', '--oplogSize', '64'],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                         creationflags=subprocess.CREATE_NO_WINDOW if os.name == 'nt' else 0)
        for _ in range(50):
            try:
                direct.admin.command('ping')
                break
            except PyMongoError:
                time.sleep(0.2)
        else:
            raise RuntimeError('MongoDB не запустилась. Проверьте .runtime/mongodb/mongodb.log.')
    if database_directory(direct) != (ROOT / '.runtime/mongodb').resolve():
        direct.close()
        raise RuntimeError(f'Порт {port} занят MongoDB другой копии проекта. Данные сохранены.')
    hello = direct.admin.command('hello')
    if hello.get('setName') not in (None, 'music_catalog_rs'):
        raise RuntimeError(f'Порт {port} занят другим набором MongoDB.')
    if not hello.get('setName'):
        try:
            direct.admin.command('replSetInitiate', {'_id': 'music_catalog_rs', 'members': [{'_id': 0, 'host': f'127.0.0.1:{port}'}]})
        except OperationFailure as error:
            if error.code != 23:
                raise
    for _ in range(80):
        if direct.admin.command('hello').get('isWritablePrimary'):
            break
        time.sleep(0.2)
    else:
        raise RuntimeError('MongoDB не выбрала основной узел.')
    direct.close()
    return connect()


def seed_database(db):
    if db.albums.count_documents({}) or db.artists.count_documents({}):
        return False
    data = json_util.loads((ROOT / 'data/catalog.json').read_text(encoding='utf-8'))

    def insert(session):
        if db.albums.count_documents({}, session=session) or db.artists.count_documents({}, session=session):
            return False
        db.artists.insert_many(data['artists'], session=session)
        db.albums.insert_many(data['albums'], session=session)
        return True
    return transaction(db, insert)



def prepare_database():
    db = start_database()
    initialize(db)
    seed_database(db)
    return db


def check_catalog(db):
    for artist in db.artists.find():
        if artist['album_count'] != db.albums.count_documents({'artist_id': artist['_id']}):
            raise RuntimeError(f'Неверный счётчик альбомов: {artist["name"]}')
    joined = list(db.albums.aggregate([*album_pipeline(), {'$count': 'total'}]))
    total = joined[0]['total'] if joined else 0
    if total != db.albums.count_documents({}):
        raise RuntimeError('Есть альбомы без исполнителя.')
    for album in db.albums.find():
        if album.get('cover_path') and not (ROOT / 'static' / album['cover_path']).is_file():
            raise RuntimeError(f'Не найдена обложка: {album["title"]}')
    return f'Проверено: {db.artists.count_documents({})} исполнителей, {total} релизов. Связи и обложки корректны.'
