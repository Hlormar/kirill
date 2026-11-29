from django import template
from catalog.formatting import duration

register = template.Library()
register.filter('duration', duration)


@register.filter
def initials(value):
    return ''.join(word[0] for word in value.split()[:2]).upper()


@register.filter
def theme(value):
    return int(str(value)[-2:], 16) % 6
