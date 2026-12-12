# получение значений словарей в шаблонах таблиц
from django import template

register = template.Library()


@register.filter
def get_item(mapping, key):
    return mapping.get(key) if mapping else None


@register.filter
def lookup(mapping, key):
    return mapping.get(key) if mapping else None
