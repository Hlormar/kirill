# поиск и отбор документов
import re
from datetime import datetime, timezone
from operator import itemgetter
from bson import ObjectId
from database import album_pipeline


SORT_FIELDS = {
    'albums': [('title', 'Альбом', itemgetter('title')), ('artist', 'Исполнитель', lambda a: a['artist']['name']),
               ('date', 'Дата выпуска', lambda a: a['release']['date']), ('genre', 'Жанры', lambda a: ', '.join(a['genres'])),
               ('tracks', 'Треков', itemgetter('track_count')), ('duration', 'Мин:сек', itemgetter('duration_seconds'))],
    'artists': [('artist', 'Исполнитель', itemgetter('name')), ('country', 'Страна', itemgetter('country')),
                ('kind', 'Тип', itemgetter('kind')), ('year', 'Год начала', itemgetter('start_year')),
                ('genre', 'Жанры', lambda a: ', '.join(a['genres'])), ('albums', 'Альбомов', itemgetter('album_count'))],
}


def sort_headers(kind, value):
    headers = []
    for key, label, _ in SORT_FIELDS[kind]:
        direction = 'ascending' if value == key else 'descending' if value == '-' + key else 'none'
        headers.append({'label': label, 'direction': direction, 'next': '-' + key if value == key else key})
    return headers


def contains(text):
    return {'$regex': re.escape(text), '$options': 'i'}


def build_query(kind, values):
    query = {}
    if kind == 'artists' and values.get('q'):
        query['$or'] = [{field: contains(values['q'])} for field in ('name', 'aliases')]
    if values.get('genre'):
        query['genres'] = contains(values['genre'])
    if kind == 'artists' and values.get('country'):
        query['country'] = contains(values['country'])
    if values.get('artist_id'):
        query['artist_id' if kind == 'albums' else '_id'] = ObjectId(values['artist_id'])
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
    if kind == 'albums':
        joined = {}
        if values.get('q'):
            joined['$or'] = [{field: contains(values['q'])} for field in ('title', 'artist.name', 'artist.aliases')]
        if values.get('country'):
            joined['artist.country'] = contains(values['country'])
        records = db.albums.aggregate(album_pipeline(query, joined))
    else:
        records = db.artists.find(query).sort([('name', 1), ('_id', 1)])
    rows = [present(document) for document in records]
    order = values.get('sort', '')
    for field, _, getter in SORT_FIELDS[kind]:
        if order in (field, '-' + field):
            def sort_key(row):
                value = getter(row)
                return value.casefold() if isinstance(value, str) else value
            rows.sort(key=sort_key, reverse=order.startswith('-'))
            break
    return rows
