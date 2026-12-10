# фильтры шаблонов
from functools import lru_cache
import json

from django.conf import settings
from django import template
from catalog.formatting import duration

register = template.Library()
register.filter('duration', duration)


@lru_cache(maxsize=1)
def avatar_paths():
    source = settings.BASE_DIR / 'data' / 'artist_avatar_sources.json'
    with source.open(encoding='utf-8') as stream:
        return {name.casefold(): entry['path'] for name, entry in json.load(stream).items()}


@register.filter
def artist_avatar_path(name):
    return avatar_paths().get(name.casefold(), '')


@register.filter
def initials(value):
    return ''.join(word[0] for word in value.split()[:2]).upper()


@register.filter
def theme(value):
    return int(str(value)[-2:], 16) % 6
