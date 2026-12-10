# поиск и отбор документов
import re
from datetime import datetime, timezone
from bson import ObjectId
from database import album_pipeline


def build_query(kind, values):
    query = {}
    if values.get('q'):
        search = {'$regex': re.escape(values['q']), '$options': 'i'}
        if kind == 'albums':
            query['title'] = search
        else:
            query['$or'] = [{'name': search}, {'aliases': search}]
    if values.get('genre'):
        query['genres'] = {'$regex': '^' + re.escape(values['genre']) + '$', '$options': 'i'}
    if kind == 'artists' and values.get('country'):
        query['country'] = {'$regex': '^' + re.escape(values['country']) + '$', '$options': 'i'}
    if kind == 'albums' and values.get('artist_id'):
        query['artist_id'] = ObjectId(values['artist_id'])
    bounds = {}
    if values.get('year_from'):
        bounds['$gte'] = datetime(values['year_from'], 1, 1, tzinfo=timezone.utc) if kind == 'albums' else values['year_from']
    if values.get('year_to'):
        bounds['$lt' if kind == 'albums' else '$lte'] = datetime(values['year_to'] + 1, 1, 1, tzinfo=timezone.utc) if kind == 'albums' else values['year_to']
    if bounds:
        query['release.date' if kind == 'albums' else 'start_year'] = bounds
    return query


def present(document):
    result = dict(document, id=str(document['_id']))
    if 'artist' in result:
        result['artist'] = present(result['artist'])
    return result


def find_documents(db, kind, values):
    query = build_query(kind, values)
    records = db.albums.aggregate(album_pipeline(query)) if kind == 'albums' else db.artists.find(query).sort([('name', 1), ('_id', 1)])
    return [present(document) for document in records]
