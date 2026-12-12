# проверка значений в таблицах магазина
import re
from unicodedata import category

from django.core.exceptions import ValidationError
from django.utils import timezone


def validate_person_name(value):
    # Допускаем составные имена и буквы с диакритическими знаками.
    for part in re.split(r"[- ‐‑'’ʼ]", value):
        if not part or not part[0].isalpha() or any(
            not char.isalpha() and not category(char).startswith("M") for char in part
        ):
            raise ValidationError("Используйте буквы. Между частями допустимы пробел, дефис или апостроф.")


def validate_text(value):
    if not any(char.isalpha() for char in value):
        raise ValidationError("Добавьте текст. Одних цифр или знаков недостаточно.")
    if any(category(char).startswith("C") for char in value) or re.search(r"<[^>]*>", value):
        raise ValidationError("Удалите служебные символы и HTML-теги.")


def validate_phone(value):
    message = "Проверьте телефон. Например, +7 (900) 123-45-67 или 89001234567."
    if not re.fullmatch(r"\+?(?:[0-9]+[ -]?)?(?:\([0-9]{1,5}\)[ -]?)?[0-9]+(?:[ -][0-9]+)*", value):
        raise ValidationError(message)
    digits = re.sub(r"[^0-9]", "", value)
    if value.startswith("+"):
        valid = value[1].isdigit() and not digits.startswith("0") and 8 <= len(digits) <= 15
        if digits.startswith("7"):
            valid = valid and len(digits) == 11
    else:
        valid = len(digits) == 10 or (len(digits) == 11 and digits[0] in "78")
    if not valid:
        raise ValidationError(message)


def validate_operation_day(value):
    if value > timezone.localdate():
        raise ValidationError("Дата операции не может быть позже сегодняшнего дня.")
