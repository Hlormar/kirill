# документы связи и транзакции
import os
import json
from datetime import datetime, timezone
from pathlib import Path

from bson import ObjectId
from pymongo import ASCENDING, MongoClient, ReturnDocument
from pymongo.read_concern import ReadConcern
from pymongo.write_concern import WriteConcern

DEFAULT_URI = 'mongodb://127.0.0.1:27019/?replicaSet=music_catalog_rs'


class CatalogError(Exception):
    pass


def connection_uri():
    if os.getenv('MONGODB_URI'):
        return os.environ['MONGODB_URI']
    config = Path(__file__).resolve().parent / '.runtime/mongodb-config.json'
    if config.is_file():
        return json.loads(config.read_text(encoding='utf-8'))['uri']
    return DEFAULT_URI


def connect():
    client = MongoClient(connection_uri(), serverSelectionTimeoutMS=5000)
    return client[os.getenv('MONGODB_DATABASE', 'music_albums_19')]


def name_key(value):
    return ' '.join(value.split()).casefold()


def initialize(db):
    artist_schema = {
        'bsonType': 'object',
        'required': ['name', 'name_key', 'country', 'kind', 'start_year', 'genres', 'members', 'album_count', 'version'],
        'properties': {
            'name': {'bsonType': 'string', 'minLength': 1},
            'name_key': {'bsonType': 'string'}, 'country': {'bsonType': 'string', 'minLength': 1},
            'aliases': {'bsonType': 'array', 'items': {'bsonType': 'string'}},
            'kind': {'enum': ['group', 'solo']}, 'start_year': {'bsonType': 'int', 'minimum': 1800, 'maximum': 2100},
            'genres': {'bsonType': 'array', 'minItems': 1, 'items': {'bsonType': 'string'}},
            'members': {'bsonType': 'array', 'items': {'bsonType': 'string'}},
            'album_count': {'bsonType': 'int', 'minimum': 0}, 'version': {'bsonType': 'int', 'minimum': 1},
        },
    }
    album_schema = {
        'bsonType': 'object',
        'required': ['title', 'title_key', 'artist_id', 'release', 'genres', 'tracks', 'version'],
        'properties': {
            'title': {'bsonType': 'string', 'minLength': 1}, 'title_key': {'bsonType': 'string'},
            'notes': {'bsonType': 'string'},
            'cover_path': {'bsonType': 'string'},
            'cover_source_url': {'bsonType': 'string'},
            'artist_id': {'bsonType': 'objectId'}, 'genres': {'bsonType': 'array', 'minItems': 1, 'items': {'bsonType': 'string'}},
            'release': {'bsonType': 'object', 'required': ['date', 'label', 'language'], 'properties': {
                'date': {'bsonType': 'date'}, 'label': {'bsonType': 'string'}, 'language': {'bsonType': 'string'},
            }},
            'tracks': {'bsonType': 'array', 'minItems': 1, 'items': {
                'bsonType': 'object', 'required': ['number', 'title', 'duration_seconds'], 'properties': {
                    'number': {'bsonType': 'int', 'minimum': 1}, 'title': {'bsonType': 'string', 'minLength': 1},
                    'duration_seconds': {'bsonType': 'int', 'minimum': 1},
                },
            }},
            'version': {'bsonType': 'int', 'minimum': 1},
        },
    }
    for name, schema in [('artists', artist_schema), ('albums', album_schema)]:
        validator = {'$jsonSchema': schema}
        if name in db.list_collection_names():
            db.command('collMod', name, validator=validator, validationLevel='strict')
        else:
            db.create_collection(name, validator=validator)
    db.artists.create_index('name_key', unique=True)
    db.artists.create_index([('country', ASCENDING), ('start_year', ASCENDING)])
    db.artists.create_index('genres')
    db.albums.create_index([('artist_id', ASCENDING), ('title_key', ASCENDING), ('release.date', ASCENDING)], unique=True)
    db.albums.create_index('release.date')
    db.albums.create_index('genres')


def transaction(db, callback):
    with db.client.start_session() as session:
        return session.with_transaction(callback, read_concern=ReadConcern('snapshot'), write_concern=WriteConcern('majority'))


def save_artist(db, values, artist_id=None, version=None):
    values = dict(values, name_key=name_key(values['name']), updated_at=datetime.now(timezone.utc))
    if artist_id is None:
        return db.artists.insert_one(dict(values, album_count=0, version=1, created_at=values['updated_at'])).inserted_id
    result = db.artists.update_one({'_id': artist_id, 'version': version}, {'$set': values, '$inc': {'version': 1}})
    if not result.matched_count:
        raise CatalogError('Запись уже изменена или удалена. Откройте её заново.')
    return artist_id


def save_album(db, values, album_id=None, version=None):
    values = dict(values, title_key=name_key(values['title']), updated_at=datetime.now(timezone.utc))
    new_id = album_id or ObjectId()

    def save(session):
        old = None
        if album_id is not None:
            old = db.albums.find_one({'_id': album_id, 'version': version}, session=session)
            if old is None:
                raise CatalogError('Альбом уже изменён или удалён. Откройте его заново.')
        if old is None or old['artist_id'] != values['artist_id']:
            artist = db.artists.find_one_and_update({'_id': values['artist_id']}, {'$inc': {'album_count': 1}},
                                                   return_document=ReturnDocument.AFTER, session=session)
            if artist is None:
                raise CatalogError('Исполнитель уже удалён. Выберите другого исполнителя.')
            if old is not None:
                db.artists.update_one({'_id': old['artist_id']}, {'$inc': {'album_count': -1}}, session=session)
        if old is None:
            db.albums.insert_one(dict(values, _id=new_id, version=1, created_at=values['updated_at']), session=session)
        else:
            db.albums.update_one({'_id': album_id, 'version': version}, {'$set': values, '$inc': {'version': 1}}, session=session)
        return new_id

    return transaction(db, save)


def delete_album(db, album_id, version):
    def delete(session):
        old = db.albums.find_one_and_delete({'_id': album_id, 'version': version}, session=session)
        if old is None:
            raise CatalogError('Альбом уже изменён или удалён. Откройте его заново.')
        db.artists.update_one({'_id': old['artist_id']}, {'$inc': {'album_count': -1}}, session=session)
    transaction(db, delete)


def delete_artist(db, artist_id, version):
    result = db.artists.delete_one({'_id': artist_id, 'version': version, 'album_count': 0})
    if not result.deleted_count:
        raise CatalogError('Удаление недоступно. У исполнителя есть альбомы либо запись уже изменена. Обновите страницу.')


def album_pipeline(query=None, joined=None):
    return [
        {'$match': query or {}},
        {'$lookup': {'from': 'artists', 'localField': 'artist_id', 'foreignField': '_id', 'as': 'artist'}},
        {'$unwind': '$artist'},
        *([{'$match': joined}] if joined else []),
        {'$addFields': {'duration_seconds': {'$sum': '$tracks.duration_seconds'}, 'track_count': {'$size': '$tracks'}}},
        {'$sort': {'release.date': -1, 'title': 1, '_id': 1}},
    ]
