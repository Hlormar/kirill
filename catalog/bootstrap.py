import os
import shutil
import subprocess
import time
from pathlib import Path

from bson import json_util
from pymongo import MongoClient
from pymongo.errors import OperationFailure, PyMongoError

from database import DEFAULT_URI, album_pipeline, connect, initialize, transaction

ROOT = Path(__file__).resolve().parent.parent


def start_database():
    uri = os.getenv('MONGODB_URI', DEFAULT_URI)
    if uri != DEFAULT_URI:
        db = connect()
        db.command('ping')
        return db
    direct = MongoClient('mongodb://127.0.0.1:27019/?directConnection=true', serverSelectionTimeoutMS=700)
    try:
        direct.admin.command('ping')
    except PyMongoError:
        executable = shutil.which('mongod')
        if executable is None:
            matches = sorted(Path(os.getenv('ProgramFiles', 'C:/Program Files')).glob('MongoDB/Server/*/bin/mongod.exe'), reverse=True)
            if not matches:
                raise RuntimeError('Установите MongoDB Community Server. mongod.exe не найден.')
            executable = str(matches[0])
        data_dir = ROOT / '.runtime/mongodb'
        data_dir.mkdir(parents=True, exist_ok=True)
        subprocess.Popen([executable, '--dbpath', str(data_dir), '--logpath', str(data_dir / 'mongodb.log'),
                          '--logappend', '--bind_ip', '127.0.0.1', '--port', '27019',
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
    hello = direct.admin.command('hello')
    if hello.get('setName') not in (None, 'music_catalog_rs'):
        raise RuntimeError('Порт 27019 занят другим набором MongoDB.')
    if not hello.get('setName'):
        try:
            direct.admin.command('replSetInitiate', {'_id': 'music_catalog_rs', 'members': [{'_id': 0, 'host': '127.0.0.1:27019'}]})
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
