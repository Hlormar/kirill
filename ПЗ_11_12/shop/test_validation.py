# проверка правил ввода без подключения к базе
from datetime import date, timedelta

from django.core.exceptions import ValidationError
from django.db.models.functions import TruncDate, TruncMonth, TruncQuarter, TruncWeek, TruncYear
from django.test import SimpleTestCase
from django.utils import timezone

from . import models
from .reports import chart_periods, chart_plan
from .table_views import TABLES, make_form


class TableValidationTests(SimpleTestCase):
    def test_names(self):
        for name in ("surname", "first_name", "patronymic"):
            field = models.Employee._meta.get_field(name)
            for value in ("Анна-Мария", "Анна Мария", "О’Нил", "Де ла Крус", "Фёдор"):
                with self.subTest(name=name, value=value):
                    self.assertEqual(field.clean(value, None), value)
            for value in ("Анна2", "Иван²", "-Иван", "Анна--Мария", "Анна-", "Анна  Мария", "Имя!"):
                with self.subTest(name=name, value=value), self.assertRaises(ValidationError):
                    field.clean(value, None)
        self.assertIsNone(models.Employee._meta.get_field("patronymic").clean(None, None))

    def test_contacts(self):
        for name, good, bad in (
            ("phone", "+7 (900) 123-45-67", "8-900-abcdefg"),
            ("inn", "000000000027", "00000000002A"),
            ("inn", "123456789012", "1234567890"),
        ):
            field = models.Employee._meta.get_field(name)
            self.assertEqual(field.clean(good, None), good)
            with self.assertRaises(ValidationError):
                field.clean(bad, None)

    def test_descriptions(self):
        for model in (models.Product, models.ProductCategory, models.PositionRef, models.Supplier, models.WriteOff):
            field = model._meta.get_field("reason" if model is models.WriteOff else "name")
            for value in ("123", "!!!", "<b>текст</b>"):
                with self.subTest(model=model, value=value), self.assertRaises(ValidationError):
                    field.clean(value, None)
        models.Product._meta.get_field("name").clean("Плитка 30×30 см, 1 м²", None)

    def test_decimal_input(self):
        price = make_form(TABLES["products"]).base_fields["price"]
        self.assertEqual(price.clean("12,50"), price.clean("12.50"))
        for value in ("12.001", "1e4", "1_000", "NaN"):
            with self.subTest(value=value), self.assertRaises(ValidationError):
                price.clean(value)

    def test_future_dates(self):
        tomorrow = timezone.localdate() + timedelta(days=1)
        for model, name in ((models.Sale, "sale_date"), (models.ReturnDoc, "return_date"),
                            (models.Supply, "supply_date"), (models.WriteOff, "write_off_date")):
            with self.subTest(name=name), self.assertRaises(ValidationError):
                model._meta.get_field(name).clean(tomorrow, None)
        models.SupplyProduct._meta.get_field("expiration_date").clean(tomorrow, None)

    def test_chart_plan(self):
        cases = [
            (date(2023, 2, 1), date(2023, 2, 28), TruncDate, 28),
            (date(2023, 2, 1), date(2023, 3, 31), TruncWeek, 9),
            (date(2023, 1, 1), date(2023, 12, 31), TruncMonth, 12),
            (date(2023, 1, 1), date(2024, 1, 1), TruncMonth, 13),
            (date(2023, 1, 1), date(2024, 12, 1), TruncQuarter, 8),
            (date(2021, 1, 1), date(2026, 12, 31), TruncYear, 6),
        ]
        for start, end, truncation, count in cases:
            with self.subTest(start=start, end=end):
                self.assertIs(chart_plan(start, end)[0], truncation)
                periods = chart_periods(start, end, truncation)
                self.assertEqual(len(periods), count)
                self.assertEqual(periods, sorted(set(periods)))
        # Неделя начинается с понедельника, поэтому первый период может быть раньше начала.
        self.assertEqual(chart_periods(date(2023, 2, 1), date(2023, 3, 31), TruncWeek)[0], date(2023, 1, 30))

    def test_pdf_tick_labels(self):
        from .reports import tick_indexes

        # Шесть годов должны быть подписаны все: раньше 2024 терялся из-за банковского округления.
        self.assertEqual(tick_indexes(6), [0, 1, 2, 3, 4, 5])
        for count in (10, 12, 30):
            indexes = tick_indexes(count)
            with self.subTest(count=count):
                self.assertEqual(indexes, sorted(set(indexes)))
                self.assertEqual(indexes[0], 0)
                self.assertEqual(indexes[-1], count - 1)
                self.assertLessEqual(len(indexes), 6)
