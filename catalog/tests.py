# проверки работы каталога
import re
from uuid import uuid4
from unittest.mock import patch

from django.test import Client, SimpleTestCase, override_settings
from pymongo.errors import ServerSelectionTimeoutError

from database import connect, initialize
from catalog.bootstrap import seed_database
from catalog.formatting import duration


@override_settings(ALLOWED_HOSTS=['testserver', '127.0.0.1', 'localhost'])
class CatalogTests(SimpleTestCase):
    """Exercise Django against an isolated, disposable MongoDB database."""

    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        cls.mongo_client = connect().client
        cls.database_name = 'music_django_test_' + uuid4().hex
        cls.db = cls.mongo_client[cls.database_name]
        initialize(cls.db)

    @classmethod
    def tearDownClass(cls):
        cls.mongo_client.drop_database(cls.database_name)
        cls.mongo_client.close()
        super().tearDownClass()

    def setUp(self):
        self.db.albums.delete_many({})
        self.db.artists.delete_many({})
        seed_database(self.db)
        self.db_patch = patch('catalog.views.get_database', return_value=self.db)
        self.db_patch.start()
        self.addCleanup(self.db_patch.stop)
        self.browser = Client(enforce_csrf_checks=True)

    def token(self, path):
        response = self.browser.get(path)
        self.assertEqual(response.status_code, 200)
        return re.search(r'name="csrfmiddlewaretoken" value="([^"]+)"', response.content.decode())[1]

    def artist_data(self, name='Проверка Django'):
        return {'csrfmiddlewaretoken': self.token('/artists/new'), 'name': name, 'aliases': 'Проверочный псевдоним',
                'kind': 'solo', 'country': 'Россия', 'start_year': '2020', 'genres': 'Джаз, Соул', 'members': '', 'bio': 'Тест'}

    def album_data(self, album, path=None):
        path = path or f'/albums/{album["_id"]}/edit'
        tracks = album['tracks']
        data = {'csrfmiddlewaretoken': self.token(path), 'version': album.get('version', ''), 'title': album['title'],
                'artist_id': str(album['artist_id']), 'release_date': album['release']['date'].strftime('%Y-%m-%d'),
                'genres': ', '.join(album['genres']), 'label': album['release']['label'], 'language': album['release']['language'],
                'notes': album.get('notes', ''), 'tracks-TOTAL_FORMS': str(len(tracks)), 'tracks-INITIAL_FORMS': str(len(tracks)),
                'tracks-MIN_NUM_FORMS': '1', 'tracks-MAX_NUM_FORMS': '100'}
        for i, track in enumerate(tracks):
            data[f'tracks-{i}-title'] = track['title']
            data[f'tracks-{i}-duration'] = duration(track['duration_seconds'])
        return data

    def assert_counts(self):
        for artist in self.db.artists.find():
            self.assertEqual(artist['album_count'], self.db.albums.count_documents({'artist_id': artist['_id']}))

    def test_pages_seed_and_original_covers(self):
        before = list(self.db.albums.find().sort('_id', 1))
        for path in ['/', '/albums', '/artists', '/reports', '/albums/new', '/artists/new']:
            self.assertEqual(self.browser.get(path).status_code, 200, path)
        home = self.browser.get('/')
        self.assertContains(home, 'Альбомов: 9 · Исполнителей: 8')
        self.assertContains(home, 'class="album-card"', count=9)
        self.assertContains(home, 'class="album-card showcase-artist"', count=8)
        self.assertNotContains(home, '<table')
        self.assertContains(self.browser.get('/albums'), 'Найдено 9')
        self.assertContains(self.browser.get('/artists'), 'Найдено 8')
        self.assertFalse(seed_database(self.db))
        self.assertEqual(self.db.artists.count_documents({}), 8)
        self.assertEqual(sum(len(a['tracks']) for a in before), 90)
        for album in before:
            response = self.browser.get(f'/albums/{album["_id"]}')
            self.assertContains(response, '/static/' + album['cover_path'])
            self.assertContains(response, album['tracks'][0]['title'])
            self.assertContains(response, album['release']['date'].strftime('%d.%m.%Y'))
        self.assertEqual(before, list(self.db.albums.find().sort('_id', 1)))

    def test_alias_filters_and_reports_for_both_document_types(self):
        for alias, expected in [('шипы', 'ONDA ANDAR'), ('CODE10', 'CODE80'), ('королевский17', 'королевский XVII'), ('dj zup raii', 'DJ ZUP RAIii')]:
            response = self.browser.get('/artists', {'q': alias})
            self.assertContains(response, 'Найдено 1')
            self.assertContains(response, expected)
        artist = self.db.artists.find_one({'name': 'DJ ZUP RAIii'})
        self.assertContains(self.browser.get('/albums', {'artist_id': str(artist['_id'])}), 'Найдено 2')
        self.assertContains(self.browser.get('/albums', {'year_from': '2026'}), 'Найдено 2')
        self.assertContains(self.browser.get('/artists', {'country': 'Швеция'}), 'Найдено 1')
        self.assertContains(self.browser.get('/artists', {'genre': 'Трэп'}), 'Найдено 2')
        self.assertContains(self.browser.get('/albums', {'q': '(?='}), 'Найдено 0')
        for values in [{'document_type': 'albums', 'artist_id': str(artist['_id'])}, {'document_type': 'artists', 'q': 'ШИПЫ'}, {'document_type': 'artists', 'country': 'Швеция'}]:
            self.assertEqual(self.browser.get('/reports', values).status_code, 200)
            pdf = self.browser.get('/reports', dict(values, format='pdf'))
            self.assertEqual(pdf.status_code, 200)
            self.assertTrue(pdf.content.startswith(b'%PDF'))
            self.assertIn('attachment;', pdf['Content-Disposition'])

    def test_showcase_search_matches_both_collections_and_aliases(self):
        for text, albums, artists in [('макАн', 1, 1), ('шип', 1, 1), ('dj zup', 2, 1),
                                      ('кЛасс', 1, 0), ('2002+', 1, 0), ('.*', 0, 0)]:
            with self.subTest(text=text):
                page = self.browser.get('/', {'q': text})
                self.assertContains(page, f'Альбомов: {albums} · Исполнителей: {artists}')
                self.assertContains(page, 'class="album-card"', count=albums)
                self.assertContains(page, 'class="album-card showcase-artist"', count=artists)
        self.assertContains(self.browser.get('/', {'q': '   '}), 'Альбомов: 9 · Исполнителей: 8')

    def test_partial_case_insensitive_filters_and_pdf(self):
        for kind in ('albums', 'artists'):
            for country in ('шве', 'ВЕц', ' ШВЕЦИЯ '):
                params = {'document_type': kind, 'country': country, 'genre': 'аЛьТер'}
                for url in ('/' + kind, '/reports'):
                    response = self.browser.get(url, params)
                    self.assertContains(response, 'Найдено 1')
                    self.assertContains(response, 'Ecco2k')
            self.assertContains(self.browser.get('/reports', dict(params, genre='.*')), 'Найдено 0')
            pdf = self.browser.get('/reports', dict(params, format='pdf'))
            self.assertTrue(pdf.content.startswith(b'%PDF'))
        artist = self.db.artists.find_one({'name': 'MACAN'})
        response = self.browser.get('/reports', {'document_type': 'artists', 'artist_id': str(artist['_id'])})
        self.assertContains(response, 'Найдено 1')

    def test_sorting_in_catalog_and_report(self):
        from .queries import SORT_FIELDS
        for kind, columns in SORT_FIELDS.items():
            for field, _, getter in columns:
                for sign in ('', '-'):
                    with self.subTest(kind=kind, sort=sign + field):
                        params = {'document_type': kind, 'sort': sign + field}
                        report = self.browser.get('/reports', params)
                        rows = report.context['rows']
                        self.assertTrue(rows)
                        values = [getter(row) for row in rows]
                        self.assertEqual(values, sorted(values, key=lambda x: x.casefold() if isinstance(x, str) else x,
                                                       reverse=bool(sign)))
                        self.assertEqual(self.browser.get('/' + kind, params).context['result']['items'], rows)
        response = self.browser.get('/reports', {'genre': 'хип', 'sort': 'title'})
        self.assertContains(response, 'sort=-title')
        self.assertContains(response, 'Найдено 4')

    def test_lookups_use_current_documents_and_survive_validation(self):
        for url in ('/artists/new', '/albums/new', '/reports', '/artists', '/albums'):
            response = self.browser.get(url)
            self.assertContains(response, 'id="lookup-data"')
            self.assertEqual(len(response.context['lookup']['artists']), 8)
        data = self.artist_data()
        data.update(country='Новая страна', genres='Тестовый жанр, Рок', start_year='100')
        self.assertContains(self.browser.post('/artists/new', data), data['genres'], status_code=400)
        data['start_year'] = '2020'
        self.assertEqual(self.browser.post('/artists/new', data).status_code, 302)
        page = self.browser.get('/reports')
        self.assertTrue(any(a['country'] == data['country'] and 'Рок' in a['genres']
                            for a in page.context['lookup']['artists']))

    def test_artist_create_rename_aliases_duplicates_and_stale_edit(self):
        data = self.artist_data()
        self.assertEqual(self.browser.post('/artists/new', data).status_code, 302)
        artist = self.db.artists.find_one({'name': data['name']})
        self.assertEqual(artist['aliases'], ['Проверочный псевдоним'])
        self.assertEqual(self.browser.post('/artists/new', data).status_code, 400)
        url = f'/artists/{artist["_id"]}/edit'
        data.update(csrfmiddlewaretoken=self.token(url), name='Новое имя', version=artist['version'])
        self.assertEqual(self.browser.post(url, data).status_code, 302)
        self.assertEqual(self.browser.post(url, data).status_code, 409)
        self.assertContains(self.browser.get('/artists', {'q': 'Проверочный псевдоним'}), 'Новое имя')
        current = self.db.artists.find_one({'_id': artist['_id']})
        delete_url = f'/artists/{artist["_id"]}/delete'
        self.assertEqual(self.browser.post(delete_url, {'csrfmiddlewaretoken': self.token(delete_url), 'version': current['version']}).status_code, 302)
        self.assertIsNone(self.db.artists.find_one({'_id': artist['_id']}))

    def test_album_edit_preserves_cover_source_notes_and_track_numbering(self):
        album = self.db.albums.find_one({'title': 'Назад в будущее'})
        url = f'/albums/{album["_id"]}/edit'
        data = self.album_data(album)
        data['notes'] += ' Проверка редактирования.'
        self.assertEqual(self.browser.post(url, data).status_code, 302)
        updated = self.db.albums.find_one({'_id': album['_id']})
        for field in ['tracks', 'cover_path', 'cover_source_url', 'source_url', 'source_album_id', 'source_track_count']:
            self.assertEqual(updated[field], album[field], field)
        self.assertEqual(updated['notes'], data['notes'])
        self.assertEqual(self.browser.post(url, data).status_code, 409)
        self.assert_counts()

    def test_album_create_move_delete_and_transactional_counters(self):
        original = self.db.albums.find_one({'title': 'KIDSCRY2DAY'})
        data = self.album_data(original, '/albums/new')
        data.update(title='Проверочный альбом', **{'tracks-TOTAL_FORMS': '2', 'tracks-INITIAL_FORMS': '0'})
        data = {key: value for key, value in data.items() if not re.match(r'tracks-(?:[2-9]|\d{2,})-', key)}
        response = self.browser.post('/albums/new', data)
        self.assertEqual(response.status_code, 302)
        album = self.db.albums.find_one({'title': 'Проверочный альбом'})
        self.assertEqual(len(album['tracks']), 2)
        self.assert_counts()
        self.assertEqual(self.browser.post('/albums/new', data).status_code, 400)
        self.assert_counts()
        target = self.db.artists.find_one({'name': 'MACAN'})
        edit = f'/albums/{album["_id"]}/edit'
        moved = self.album_data(album)
        moved['artist_id'] = str(target['_id'])
        self.assertEqual(self.browser.post(edit, moved).status_code, 302)
        self.assert_counts()
        album = self.db.albums.find_one({'_id': album['_id']})
        delete = f'/albums/{album["_id"]}/delete'
        self.assertEqual(self.browser.get(delete).status_code, 200)
        self.assertIsNotNone(self.db.albums.find_one({'_id': album['_id']}))
        self.assertEqual(self.browser.post(delete, {'csrfmiddlewaretoken': self.token(delete), 'version': album['version']}).status_code, 302)
        self.assertIsNone(self.db.albums.find_one({'_id': album['_id']}))
        self.assert_counts()

    def test_artist_with_albums_is_protected_and_rename_is_visible(self):
        artist = self.db.artists.find_one({'name': 'MACAN'})
        url = f'/artists/{artist["_id"]}/delete'
        self.assertEqual(self.browser.post(url, {'csrfmiddlewaretoken': self.token(url), 'version': artist['version']}).status_code, 409)
        edit = f'/artists/{artist["_id"]}/edit'
        data = self.artist_data('MACAN обновлён')
        data.update(version=artist['version'], csrfmiddlewaretoken=self.token(edit))
        self.assertEqual(self.browser.post(edit, data).status_code, 302)
        album = self.db.albums.find_one({'artist_id': artist['_id']})
        self.assertContains(self.browser.get(f'/albums/{album["_id"]}'), 'MACAN обновлён')

    def test_validation_formset_limits_and_invalid_requests(self):
        artist_data = self.artist_data()
        for change in [{'start_year': 'abc'}, {'start_year': '1700'}, {'name': '   '}, {'genres': ', ,'}]:
            self.assertEqual(self.browser.post('/artists/new', dict(artist_data, **change)).status_code, 400)
        album = self.db.albums.find_one()
        data = self.album_data(album)
        edit = f'/albums/{album["_id"]}/edit'
        invalid = [{'tracks-0-duration': '1:99'}, {'tracks-0-duration': '0:00'}, {'tracks-0-title': '  '},
                   {'tracks-TOTAL_FORMS': '0'}, {'tracks-TOTAL_FORMS': '101'}, {'release_date': 'bad'},
                   {'artist_id': 'bad'}, {'version': ''}, {'version': '-1'}]
        for change in invalid:
            self.assertEqual(self.browser.post(edit, dict(data, **change)).status_code, 400, change)
        missing = {key: value for key, value in data.items() if key != 'tracks-TOTAL_FORMS'}
        self.assertEqual(self.browser.post(edit, missing).status_code, 400)
        self.assertEqual(self.db.albums.find_one({'_id': album['_id']}), album)
        for path in ['/albums?year_from=2026&year_to=2000', '/albums?year_from=abc', '/reports?document_type=bad', '/albums?artist_id=bad']:
            self.assertEqual(self.browser.get(path).status_code, 400, path)
        for path in ['/albums/bad', '/albums/000000000000000000000001', '/unknown']:
            self.assertEqual(self.browser.get(path).status_code, 404, path)
        self.assertEqual(self.browser.post('/reports').status_code, 403)

    def test_csrf_rejects_writes_and_database_errors_are_readable(self):
        before = list(self.db.albums.find().sort('_id', 1))
        album = before[0]
        for path in ['/artists/new', '/albums/new', f'/albums/{album["_id"]}/delete']:
            self.assertEqual(self.browser.post(path, {'version': album['version']}).status_code, 403)
        self.assertEqual(before, list(self.db.albums.find().sort('_id', 1)))
        with patch('catalog.views.get_database', side_effect=ServerSelectionTimeoutError('test outage')):
            response = self.browser.get('/')
            self.assertContains(response, 'База данных недоступна', status_code=503)
