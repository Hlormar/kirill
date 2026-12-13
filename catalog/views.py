# обработка запросов пользователя
from datetime import datetime, timezone
from functools import lru_cache
from itertools import zip_longest

from bson import ObjectId
from bson.errors import InvalidId
from django.contrib import messages
from django.core.paginator import Paginator
from django.http import Http404, HttpResponse
from django.shortcuts import redirect, render
from django.views.decorators.http import require_GET, require_http_methods
from pymongo.errors import DuplicateKeyError

from database import CatalogError, album_pipeline, connect, delete_album, delete_artist, save_album, save_artist
from .formatting import duration
from .forms import AlbumForm, ArtistForm, DeleteForm, FilterForm, TrackFormSet, clean_list
from .queries import find_documents, present, sort_headers


@lru_cache(maxsize=1)
def get_database():
    return connect()


def object_id(value):
    try:
        return ObjectId(value)
    except (InvalidId, TypeError):
        raise Http404('Некорректный идентификатор документа.')


def load(db, collection, identifier):
    document = db[collection].find_one({'_id': object_id(identifier)})
    if document is None:
        raise Http404('Документ не найден.')
    return document


def lookup_data(db):
    fields = dict(name=1, aliases=1, country=1, genres=1, kind=1, album_count=1)
    artists = []
    for row in db.artists.find({}, fields).sort('name', 1):
        row['id'] = str(row.pop('_id'))
        artists.append(row)
    album_genres = list(db.albums.aggregate([
        {'$unwind': '$genres'}, {'$group': {'_id': '$genres', 'count': {'$sum': 1}}},
    ]))
    return {'artists': artists, 'albumGenres': album_genres}


def artist_choices(lookup):
    return [(a['id'], a['name']) for a in lookup['artists']]


def pagination(request, rows):
    try:
        number = max(1, int(request.GET.get('page', 1)))
    except ValueError:
        number = 1
    paginator = Paginator(rows, 12)
    page = paginator.get_page(min(number, paginator.num_pages))

    def link(number):
        params = request.GET.copy()
        params['page'] = number
        return request.path + '?' + params.urlencode()

    return {'items': list(page), 'total': paginator.count, 'page': page.number, 'pages': paginator.num_pages,
            'previous': link(page.previous_page_number()) if page.has_previous() else None,
            'next': link(page.next_page_number()) if page.has_next() else None}


def catalog_page(request, kind):
    db = get_database()
    lookup = lookup_data(db)
    form = FilterForm(request.GET, artist_choices=artist_choices(lookup))
    valid = form.is_valid()
    rows = find_documents(db, kind, form.cleaned_data) if valid else []
    return render(request, 'catalog.html', {'kind': kind, 'title': 'Музыкальные альбомы' if kind == 'albums' else 'Исполнители',
                  'form': form, 'result': pagination(request, rows), 'artists_count': len(lookup['artists']),
                  'lookup': lookup, 'headers': sort_headers(kind, form.cleaned_data.get('sort'))},
                  status=200 if valid else 400)


@require_GET
def showcase(request):
    db = get_database()
    query = request.GET.get('q', '').strip()[:160]
    albums = find_documents(db, 'albums', {'q': query})
    artists = find_documents(db, 'artists', {'q': query})
    cards = []
    for album, artist in zip_longest(albums, artists):
        if album is not None:
            cards.append({'kind': 'album', 'item': album})
        if artist is not None:
            cards.append({'kind': 'artist', 'item': artist})
    return render(request, 'showcase.html', {
        'cards': cards, 'album_count': len(albums), 'artist_count': len(artists), 'query': query,
    })


@require_GET
def albums(request):
    return catalog_page(request, 'albums')


@require_GET
def artists(request):
    return catalog_page(request, 'artists')


@require_GET
def album_detail(request, identifier):
    rows = list(get_database().albums.aggregate(album_pipeline({'_id': object_id(identifier)})))
    if not rows:
        raise Http404('Альбом не найден.')
    return render(request, 'album.html', {'album': present(rows[0])})


@require_http_methods(['GET', 'POST'])
def album_edit(request, identifier=None):
    db = get_database()
    old = load(db, 'albums', identifier) if identifier else None
    initial = None
    tracks_initial = None
    if old:
        initial = {'title': old['title'], 'artist_id': str(old['artist_id']), 'version': old['version'],
                   'release_date': old['release']['date'].date(), 'genres': ', '.join(old['genres']),
                   'label': old['release']['label'], 'language': old['release']['language'], 'notes': old.get('notes', '')}
        tracks_initial = [{'title': t['title'], 'duration': duration(t['duration_seconds'])} for t in old['tracks']]
    data = request.POST if request.method == 'POST' else None
    lookup = lookup_data(db)
    form = AlbumForm(data, initial=initial, artist_choices=artist_choices(lookup), editing=bool(old))
    tracks = TrackFormSet(data, initial=tracks_initial, prefix='tracks')
    status = 200
    if request.method == 'POST':
        valid_form, valid_tracks = form.is_valid(), tracks.is_valid()
        status = 400
        if valid_form and valid_tracks:
            values = form.cleaned_data
            album_values = {'title': values['title'], 'artist_id': object_id(values['artist_id']), 'notes': values['notes'],
                            'genres': clean_list(values['genres']), 'release': {
                                'date': datetime.combine(values['release_date'], datetime.min.time(), tzinfo=timezone.utc),
                                'label': values['label'], 'language': values['language']},
                            'tracks': [{'number': i + 1, 'title': track['title'],
                                        'duration_seconds': sum(int(v) * n for v, n in zip(track['duration'].split(':'), [60, 1]))}
                                       for i, track in enumerate(tracks.cleaned_data)]}
            # Preserve the original numbering of a selected track list unless rows changed.
            if old and len(old['tracks']) == len(album_values['tracks']):
                for new, existing in zip(album_values['tracks'], old['tracks']):
                    if new['title'] != existing['title']:
                        break
                else:
                    for new, existing in zip(album_values['tracks'], old['tracks']):
                        new['number'] = existing['number']
            try:
                key = save_album(db, album_values, old['_id'] if old else None, values['version'] if old else None)
                messages.success(request, 'Альбом сохранён.')
                return redirect('album_detail', identifier=str(key))
            except DuplicateKeyError:
                form.add_error(None, 'Такой альбом этого исполнителя с этой датой выпуска уже существует.')
            except CatalogError as error:
                form.add_error(None, str(error))
                status = 409
    return render(request, 'album_form.html', {'form': form, 'lookup': lookup, 'tracks': tracks, 'old': present(old) if old else None}, status=status)


@require_http_methods(['GET', 'POST'])
def artist_edit(request, identifier=None):
    db = get_database()
    old = load(db, 'artists', identifier) if identifier else None
    initial = dict(old, genres=', '.join(old['genres']), aliases=', '.join(old.get('aliases', [])),
                   members='\n'.join(old['members'])) if old else None
    form = ArtistForm(request.POST if request.method == 'POST' else None, initial=initial, editing=bool(old))
    status = 200
    if request.method == 'POST':
        status = 400
        if form.is_valid():
            values = form.cleaned_data
            artist_values = {'name': values['name'], 'kind': values['kind'], 'country': values['country'],
                             'aliases': clean_list(values['aliases']), 'start_year': values['start_year'],
                             'genres': clean_list(values['genres']), 'members': [v.strip() for v in values['members'].splitlines() if v.strip()],
                             'bio': values['bio']}
            try:
                save_artist(db, artist_values, old['_id'] if old else None, values['version'] if old else None)
                messages.success(request, 'Исполнитель сохранён.')
                return redirect('artists')
            except DuplicateKeyError:
                form.add_error(None, 'Исполнитель с таким именем уже существует.')
            except CatalogError as error:
                form.add_error(None, str(error))
                status = 409
    return render(request, 'artist_form.html', {'form': form, 'lookup': lookup_data(db), 'old': present(old) if old else None}, status=status)


@require_http_methods(['GET', 'POST'])
def delete(request, kind, identifier):
    if kind not in ('albums', 'artists'):
        raise Http404
    db = get_database()
    document = load(db, kind, identifier)
    form = DeleteForm(request.POST if request.method == 'POST' else None, initial={'version': document['version']})
    status = 200
    if request.method == 'POST':
        status = 400
        if form.is_valid():
            try:
                if kind == 'albums':
                    delete_album(db, document['_id'], form.cleaned_data['version'])
                else:
                    delete_artist(db, document['_id'], form.cleaned_data['version'])
                messages.success(request, 'Запись удалена.')
                return redirect(kind)
            except CatalogError as error:
                form.add_error(None, str(error))
                status = 409
    return render(request, 'delete.html', {'document': present(document), 'kind': kind, 'form': form}, status=status)


@require_GET
def reports(request):
    db = get_database()
    lookup = lookup_data(db)
    form = FilterForm(request.GET, artist_choices=artist_choices(lookup))
    valid = form.is_valid()
    kind = form.cleaned_data.get('document_type', 'albums')
    rows = find_documents(db, kind, form.cleaned_data) if valid else []
    if valid and request.GET.get('format') == 'pdf':
        from reporting import make_pdf
        response = HttpResponse(make_pdf(kind, rows, form), content_type='application/pdf')
        response['Content-Disposition'] = f'attachment; filename="music_{kind}_report.pdf"'
        return response
    return render(request, 'reports.html', {
        'form': form, 'kind': kind, 'rows': rows, 'lookup': lookup,
        'headers': sort_headers(kind, form.cleaned_data.get('sort')),
    }, status=200 if valid else 400)


def csrf_failure(request, reason=''):
    return render(request, 'error.html', {'title': 'Форма устарела', 'message': 'Обновите страницу и отправьте форму ещё раз.'}, status=403)


def not_found(request, exception=None):
    return render(request, 'error.html', {'title': 'Запись не найдена', 'message': 'Документ мог быть удалён. Вернитесь в каталог.'}, status=404)


def bad_request(request, exception=None):
    return render(request, 'error.html', {'title': 'Некорректный запрос', 'message': 'Проверьте введённые данные и повторите запрос.'}, status=400)


def server_error(request):
    return render(request, 'error.html', {'title': 'Ошибка приложения', 'message': 'Не удалось выполнить операцию. Проверьте журнал приложения.'}, status=500)
