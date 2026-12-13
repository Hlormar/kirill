# страницы просмотра и изменения таблиц магазина
import re

from django import forms
from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied, ValidationError
from django.core.paginator import Paginator
from django.db import IntegrityError, transaction
from django.db.models import DateField, DecimalField, F, IntegerField, Q
from django.db.models.functions import Collate, Lower
from django.forms import modelform_factory
from django.http import Http404, JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.utils import timezone
from django.views.decorators.http import require_GET, require_POST, require_http_methods
from django.db.models.deletion import ProtectedError

from . import models


TABLES = {
    "employees": {"model": models.Employee, "title": "Сотрудники", "columns": [("№", "pk"), ("Фамилия", "surname"), ("Имя", "first_name"), ("Отчество", "patronymic"), ("Должность", "position__name"), ("Телефон", "phone"), ("Дата приёма", "hire_date")], "search": ("surname", "first_name", "patronymic", "inn", "phone", "position__name"), "date": "hire_date"},
    "positions": {"model": models.PositionRef, "title": "Должности", "columns": [("№", "pk"), ("Наименование", "name"), ("Оклад", "salary")], "search": ("name",)},
    "products": {"model": models.Product, "title": "Товары", "columns": [("№", "pk"), ("Наименование", "name"), ("Категория", "category__name"), ("Цена", "price")], "search": ("name", "category__name")},
    "categories": {"model": models.ProductCategory, "title": "Категории товаров", "columns": [("№", "pk"), ("Наименование", "name")], "search": ("name",)},
    "returns": {"model": models.ReturnDoc, "title": "Возвраты", "columns": [("№", "pk"), ("Продажа", "sale__sale_id"), ("Сотрудник", "employee__surname"), ("Дата возврата", "return_date")], "search": ("sale__sale_id", "employee__surname", "employee__first_name"), "date": "return_date"},
    "return-items": {"model": models.ReturnProduct, "title": "Строки возвратов", "columns": [("№", "pk"), ("Возврат", "return_field__return_id"), ("Товар", "product__name"), ("Количество", "quantity"), ("Цена", "unit_price")], "search": ("return_field__return_id", "return_field__sale__sale_id", "product__name")},
    "sales": {"model": models.Sale, "title": "Продажи", "columns": [("№", "pk"), ("Дата", "sale_date"), ("Сотрудник", "employee__surname"), ("Оплата", "payment_method"), ("Маска карты", "masked_card")], "search": ("sale_id", "employee__surname", "employee__first_name", "payment_method"), "filters": ("payment_method",), "related_filters": ("employee",), "date": "sale_date"},
    "sale-items": {"model": models.SaleProduct, "title": "Строки продаж", "columns": [("№", "pk"), ("Продажа", "sale__sale_id"), ("Товар", "product__name"), ("Количество", "quantity"), ("Цена", "unit_price")], "search": ("sale__sale_id", "sale__employee__surname", "product__name"), "date": "sale__sale_date"},
    "suppliers": {"model": models.Supplier, "title": "Поставщики", "columns": [("№", "pk"), ("Наименование", "name"), ("Почта", "email")], "search": ("name", "email")},
    "supplies": {"model": models.Supply, "title": "Поставки", "columns": [("№", "pk"), ("Дата", "supply_date"), ("Поставщик", "supplier__name")], "search": ("supply_id", "supplier__name"), "date": "supply_date"},
    "supply-items": {"model": models.SupplyProduct, "title": "Строки поставок", "columns": [("№", "pk"), ("Поставка", "supply__supply_id"), ("Поставщик", "supply__supplier__name"), ("Товар", "product__name"), ("Количество", "quantity"), ("Цена закупки", "supplier_price")], "search": ("supply__supply_id", "supply__supplier__name", "product__name"), "date": "supply__supply_date"},
    "write-offs": {"model": models.WriteOff, "title": "Списания", "columns": [("№", "pk"), ("Дата", "write_off_date"), ("Причина", "reason")], "search": ("reason",), "date": "write_off_date"},
    "write-off-items": {"model": models.WriteOffProduct, "title": "Строки списаний", "columns": [("№", "pk"), ("Списание", "write_off__write_off_id"), ("Товар", "product__name"), ("Количество", "quantity")], "search": ("write_off__write_off_id", "product__name"), "date": "write_off__write_off_date"},
}

MODEL_SLUGS = {config["model"]: slug for slug, config in TABLES.items()}
LOOKUP_SEARCH = {
    models.Employee: ("surname", "first_name", "patronymic", "inn", "position__name"),
    models.PositionRef: ("name",), models.Product: ("name", "category__name"),
    models.ProductCategory: ("name",), models.ReturnDoc: ("return_id", "sale__sale_id", "employee__surname"),
    models.ReturnProduct: ("record_id", "product__name"), models.Sale: ("sale_id", "employee__surname", "employee__first_name", "payment_method"),
    models.SaleProduct: ("record_id", "sale__sale_id", "product__name"), models.Supplier: ("name", "email"),
    models.Supply: ("supply_id", "supplier__name"), models.SupplyProduct: ("record_id", "supply__supply_id", "product__name"),
    models.WriteOff: ("write_off_id", "reason"), models.WriteOffProduct: ("record_id", "write_off__write_off_id", "product__name"),
}
LOOKUP_COLUMNS = {
    models.Employee: [("№", "pk"), ("Фамилия", "surname"), ("Имя", "first_name"), ("Отчество", "patronymic"), ("Должность", "position__name")],
    models.PositionRef: [("№", "pk"), ("Должность", "name"), ("Оклад", "salary")],
    models.Product: [("№", "pk"), ("Товар", "name"), ("Категория", "category__name"), ("Цена", "price")],
    models.ProductCategory: [("№", "pk"), ("Категория", "name")],
    models.Sale: [("№", "pk"), ("Дата", "sale_date"), ("Сотрудник", "employee__surname"), ("Оплата", "payment_method")],
    models.Supplier: [("№", "pk"), ("Поставщик", "name"), ("Почта", "email")],
    models.Supply: [("№", "pk"), ("Дата", "supply_date"), ("Поставщик", "supplier__name")],
    models.ReturnDoc: [("№", "pk"), ("Дата", "return_date"), ("Продажа", "sale__sale_id"), ("Сотрудник", "employee__surname")],
    models.WriteOff: [("№", "pk"), ("Дата", "write_off_date"), ("Причина", "reason")],
    models.SaleProduct: [("№", "pk"), ("Продажа", "sale__sale_id"), ("Товар", "product__name"), ("Количество", "quantity")],
    models.SupplyProduct: [("№", "pk"), ("Поставка", "supply__supply_id"), ("Товар", "product__name"), ("Количество", "quantity")],
    models.ReturnProduct: [("№", "pk"), ("Возврат", "return_field__return_id"), ("Товар", "product__name"), ("Количество", "quantity")],
    models.WriteOffProduct: [("№", "pk"), ("Списание", "write_off__write_off_id"), ("Товар", "product__name"), ("Количество", "quantity")],
}


def get_table(slug):
    try:
        return TABLES[slug]
    except KeyError as exc:
        raise Http404 from exc


def allowed(user, slug, action="view"):
    model = get_table(slug)["model"]
    return user.has_perm(f"shop.{action}_{model._meta.model_name}")


def check_table_permission(user, slug, action="view"):
    if not allowed(user, slug, action):
        raise PermissionDenied


def value_at(obj, path):
    value = obj
    for part in path.split("__"):
        value = getattr(value, part, None)
        if value is None:
            return "—"
    return value if value != "" else "—"


def reference_label(obj):
    if isinstance(obj, models.Employee):
        return f"{obj.surname} {obj.first_name} · {obj.position.name} · №{obj.pk}"
    if isinstance(obj, models.Product):
        return f"{obj.name} · {obj.category.name} · №{obj.pk}"
    if isinstance(obj, models.Supplier):
        return f"{obj.name} · №{obj.pk}"
    return str(obj)


def with_related_columns(queryset, model, columns):
    paths = set()
    for _, path in columns:
        current_model = model
        parts = path.split("__")
        for index, part in enumerate(parts[:-1], start=1):
            field = current_model._meta.get_field(part)
            if not field.is_relation:
                break
            current_model = field.remote_field.model
            paths.add("__".join(parts[:index]))
    return queryset.select_related(*sorted(paths)) if paths else queryset


def record_number(value):
    if value and len(value) <= 10 and value.isdecimal():
        return int(value)
    return None

# добавлена возможность поиска по фамилии, имени, отчеству в любом порядке
def searchable(queryset, fields, query):
    if not query:
        return queryset
    number = record_number(query)
    aliases, int_fields = [], []
    model = queryset.model
    for index, field_path in enumerate(fields):
        field = None
        for part in field_path.split("__"):
            field = model._meta.get_field(part)
            if field.is_relation:
                model = field.remote_field.model
        if isinstance(field, IntegerField):
            int_fields.append(field_path)
        else:
            alias = f"_casefold_search_{index}"
            queryset = queryset.alias(**{alias: Lower(Collate(F(field_path), "ru-x-icu"))})
            aliases.append(alias)
        model = queryset.model

    condition = Q()
    for word in query.split():
        word_condition = Q()
        for alias in aliases:
            word_condition |= Q(**{f"{alias}__contains": word.lower()})
        condition &= word_condition

    # Номер записи — отдельная альтернатива тексту, а не обязательное условие.
    if number is not None:
        number_condition = Q(pk=number)
        for field_path in int_fields:
            number_condition |= Q(**{field_path: number})
        condition = number_condition | condition if aliases else number_condition
    return queryset.filter(condition)   


def filter_dates(params):
    dates = {}
    for key in ("date_from", "date_to"):
        if params.get(key):
            try:
                dates[key] = forms.DateField().clean(params[key])
            except ValidationError:
                raise ValidationError("Укажите корректные даты периода.")
    if len(dates) == 2 and dates["date_from"] > dates["date_to"]:
        raise ValidationError("Дата начала периода не может быть позже даты окончания.")
    return dates


def add_filters(queryset, config, request, dates):
    for field in config.get("filters", ()):
        value = request.GET.get(field, "")
        if not value:
            continue
        model_field = config["model"]._meta.get_field(field)
        target = model_field.remote_field.model if model_field.is_relation else None
        try:
            if target:
                value = int(value)
                queryset = queryset.filter(**{field + "_id": value})
            else:
                valid = {key for key, _ in model_field.choices}
                if value not in valid:
                    continue
                queryset = queryset.filter(**{field: value})
        except (TypeError, ValueError):
            continue
    for field in config.get("related_filters", ()):
        value = request.GET.get(f"{field}_id", "")
        if record_number(value) is not None:
            queryset = queryset.filter(**{f"{field}_id": int(value)})
    for key, value in dates.items():
        lookup = "gte" if key == "date_from" else "lte"
        queryset = queryset.filter(**{config["date"] + "__" + lookup: value})
    return queryset


def filter_context(config, request):
    result = []
    for field in config.get("filters", ()):
        model_field = config["model"]._meta.get_field(field)
        if model_field.is_relation:
            related = model_field.remote_field.model
            choices = [(item.pk, str(item), str(item.pk) == request.GET.get(field, "")) for item in related.objects.order_by("pk")]
            result.append({"name": field, "label": model_field.verbose_name, "choices": choices})
        else:
            result.append({"name": field, "label": model_field.verbose_name,
                           "choices": [(key, label, str(key) == request.GET.get(field, "")) for key, label in model_field.choices]})
    return result


@login_required
@require_GET
def table_index(request):
    accessible = [(slug, config) for slug, config in TABLES.items() if allowed(request.user, slug)]
    return render(request, "shop/table_index.html", {"tables": accessible, "table_page": True})


@login_required
@require_GET
def table_list(request, slug):
    config = get_table(slug)
    check_table_permission(request.user, slug)
    queryset = with_related_columns(config["model"].objects.all(), config["model"], config["columns"])
    queryset = searchable(queryset, config.get("search", ()), request.GET.get("q", "").strip())
    dates, error = {}, None
    try:
        if config.get("date"):
            dates = filter_dates(request.GET)
        queryset = add_filters(queryset, config, request, dates)
    except ValidationError as exc:
        error = exc.messages[0]
        queryset = queryset.none()
    valid_sort_fields = {field for _, field in config["columns"]}
    selected_sort = request.GET.get("sort", "pk")
    if selected_sort.removeprefix("-") not in valid_sort_fields:
        selected_sort = "pk"
    order_fields = [selected_sort]
    if selected_sort.lstrip("-") != "pk":
        order_fields.append("pk")
    paginator = Paginator(queryset.order_by(*order_fields), 25)
    page = paginator.get_page(request.GET.get("page"))
    rows = [(obj, [value_at(obj, path) for _, path in config["columns"]]) for obj in page.object_list]
    query_params = request.GET.copy()
    query_params.pop("page", None)
    sort_links = {}
    sort_directions = {}
    for _, field in config["columns"]:
        sort_directions[field] = ("desc" if selected_sort == f"-{field}" else "asc") if selected_sort.lstrip("-") == field else ""
        next_sort = f"-{field}" if selected_sort == field else field
        parameters = request.GET.copy()
        parameters.pop("page", None)
        parameters["sort"] = next_sort
        sort_links[field] = "?" + parameters.urlencode()
    return render(request, "shop/table_list.html", {
        "table_config": config, "slug": slug, "page_obj": page, "rows": rows,
        "filters": filter_context(config, request), "query": request.GET.get("q", ""),
        "query_string": query_params.urlencode(),
        "filter_error": error, "filter_dates": dates,
        "sort": selected_sort, "sort_links": sort_links, "sort_directions": sort_directions,
        "related_filters": related_filter_context(config, request),
        "table_page": True, "can_add": allowed(request.user, slug, "add"),
        "can_change": allowed(request.user, slug, "change"), "can_delete": allowed(request.user, slug, "delete"),
    }, status=400 if error else 200)


def related_metadata(form, instance):
    relations = {}
    for name, field in form.fields.items():
        if not isinstance(field, forms.ModelChoiceField):
            continue
        model = field.queryset.model
        slug = MODEL_SLUGS.get(model)
        if not slug:
            continue
        field.widget = forms.HiddenInput(attrs={"data-related-id": name})
        selected_id = form[name].value()
        selected_label = ""
        if selected_id:
            try:
                selected_label = reference_label(model.objects.select_related().get(pk=selected_id))
            except (model.DoesNotExist, ValueError, TypeError):
                pass
        relations[name] = {"slug": slug, "label": selected_label}
    return relations


def related_filter_context(config, request):
    result = []
    for name in config.get("related_filters", ()):
        model_field = config["model"]._meta.get_field(name)
        related_model = model_field.remote_field.model
        if not request.user.has_perm(f"shop.view_{related_model._meta.model_name}"):
            continue
        slug = MODEL_SLUGS.get(related_model)
        if not slug:
            continue
        value = request.GET.get(f"{name}_id", "")
        selected_label = f"Все: {model_field.verbose_name}"
        if record_number(value) is not None:
            try:
                selected_label = reference_label(related_model.objects.select_related().get(pk=int(value)))
            except related_model.DoesNotExist:
                value = ""
        else:
            value = ""
        result.append({
            "name": name, "parameter": f"{name}_id", "label": model_field.verbose_name,
            "slug": slug, "value": value, "selected_label": selected_label,
        })
    return result


class TableDecimalField(forms.DecimalField):
    widget = forms.TextInput

    def to_python(self, value):
        if value not in self.empty_values:
            value = str(value).strip().replace(",", ".")
            if not re.fullmatch(r"-?[0-9]+(?:\.[0-9]{1,2})?", value):
                raise ValidationError("Введите число, например 12 или 12,50. После запятой допустимо до двух цифр.")
        return super().to_python(value)


def table_field(field, **kwargs):
    if isinstance(field, DecimalField):
        kwargs.update(form_class=TableDecimalField, widget=forms.TextInput(attrs={"inputmode": "decimal"}))
    elif isinstance(field, DateField):
        attrs = {"type": "date"}
        if field.name in {"sale_date", "return_date", "supply_date", "write_off_date"}:
            attrs["max"] = timezone.localdate().isoformat()
        kwargs["widget"] = forms.DateInput(attrs=attrs, format="%Y-%m-%d")
    elif field.name == "phone":
        kwargs["widget"] = forms.TextInput(attrs={"type": "tel", "placeholder": "+7 (900) 123-45-67"})
    elif field.name == "inn":
        kwargs["widget"] = forms.TextInput(attrs={"inputmode": "numeric", "placeholder": "12 цифр"})
    elif field.name == "masked_card":
        kwargs["widget"] = forms.TextInput(attrs={"placeholder": "**** **** **** 1234", "autocomplete": "off"})
    return field.formfield(**kwargs)


def make_form(config):
    return modelform_factory(config["model"], fields="__all__", formfield_callback=table_field)


@login_required
@require_http_methods(["GET", "POST"])
@transaction.atomic
def table_form(request, slug, pk=None):
    config = get_table(slug)
    action = "change" if pk is not None else "add"
    check_table_permission(request.user, slug, action)
    model = config["model"]
    records = model.objects.all()
    if request.method == "POST":
        records = records.select_for_update()
    instance = get_object_or_404(records, pk=pk) if pk is not None else None
    if request.method == "POST" and model is models.ReturnProduct:
        # Одновременные возвраты проверяем по очереди под блокировкой строки чека.
        doc_id = record_number(request.POST.get("return_field"))
        product_id = record_number(request.POST.get("product"))
        if doc_id and product_id:
            doc = models.ReturnDoc.objects.select_for_update().filter(pk=doc_id).first()
            if doc:
                models.SaleProduct.objects.select_for_update().filter(
                    sale_id=doc.sale_id, product_id=product_id).first()
    form_class = make_form(config)
    form = form_class(request.POST if request.method == "POST" else None, instance=instance)
    if request.method == "POST" and "employee" in form.fields:
        # Не даём одновременно изменить период работы и провести документ за его пределами.
        employee = form.fields["employee"]
        employee.queryset = employee.queryset.select_for_update()
    relations = related_metadata(form, instance)
    if request.method == "POST" and form.is_valid():
        try:
            with transaction.atomic():
                form.save()
        except IntegrityError:
            form.add_error(None, "Запись уже существует или связанные данные изменились. Проверьте поля.")
        else:
            messages.success(request, f"Запись сохранена в таблице «{config['title']}».")
            return redirect("table-list", slug=slug)
    return render(request, "shop/table_form.html", {
        "table_config": config, "slug": slug, "form": form, "relations": relations,
        "instance": instance, "table_page": True,
    }, status=400 if request.method == "POST" and form.errors else 200)


@login_required
@require_POST
@transaction.atomic
def table_delete(request, slug, pk):
    config = get_table(slug)
    check_table_permission(request.user, slug, "delete")
    record = get_object_or_404(config["model"].objects.select_for_update(), pk=pk)
    if isinstance(record, models.SaleProduct) and models.returned_quantity(record.sale_id, record.product_id):
        messages.error(request, "По этому товару есть возвраты. Строку продажи удалить нельзя.")
        return redirect("table-list", slug=slug)
    try:
        record.delete()
    except (ProtectedError, IntegrityError):
        messages.error(request, "Эту запись нельзя удалить: на неё ссылаются другие таблицы.")
    else:
        messages.success(request, "Запись удалена.")
    return redirect("table-list", slug=slug)


def reference_options(model, params):
    queryset = model.objects.all()
    search_fields = LOOKUP_SEARCH.get(model, ())
    queryset = searchable(queryset, search_fields, params.get("q", "").strip())
    extra_filters = {}
    if model is models.Product and params.get("return_id"):
        return_id = record_number(params["return_id"])
        queryset = queryset.filter(saleproduct__sale__returndoc__pk=return_id) if return_id else queryset.none()
    elif model is models.Sale:
        choices = models.Sale._meta.get_field("payment_method").choices
        extra_filters["payment_method"] = choices
        if params.get("payment_method") in {key for key, _ in choices}:
            queryset = queryset.filter(payment_method=params["payment_method"])
        for key, value in filter_dates(params).items():
            lookup = "gte" if key == "date_from" else "lte"
            queryset = queryset.filter(**{"sale_date__" + lookup: value})
    queryset = with_related_columns(queryset, model, LOOKUP_COLUMNS[model])
    return queryset, extra_filters


@login_required
@require_GET
def table_lookup(request, slug):
    config = get_table(slug)
    model = config["model"]
    # Показать справочник разрешаем только если он используется в доступной для записи таблице.
    allowed_reference = any(
        request.user.has_perm(f"shop.{action}_{candidate._meta.model_name}")
        and any(field.is_relation and field.remote_field.model is model for field in candidate._meta.fields)
        for candidate in (entry["model"] for entry in TABLES.values())
        for action in ("add", "change")
    )
    can_view_reference = request.user.has_perm(f"shop.view_{model._meta.model_name}")
    if not allowed_reference and not can_view_reference:
        raise PermissionDenied
    try:
        queryset, extra_filters = reference_options(model, request.GET)
    except ValidationError as exc:
        return JsonResponse({"error": exc.messages[0]}, status=400)
    cols = LOOKUP_COLUMNS[model]
    # Сортируем всю отфильтрованную выборку до разбиения на страницы.
    valid_fields = {field for _, field in cols}
    sort = request.GET.get("sort", "pk")
    if sort.removeprefix("-") not in valid_fields:
        sort = "pk"
    ordering = [sort] if sort.removeprefix("-") == "pk" else [sort, "pk"]
    page = Paginator(queryset.order_by(*ordering), 12).get_page(request.GET.get("page"))
    payload = {
        "columns": [label for label, _ in cols],
        "sort_fields": [field for _, field in cols],
        "sort": sort,
        "rows": [{"id": obj.pk, "label": reference_label(obj), "cells": [str(value_at(obj, path)) for _, path in cols]} for obj in page.object_list],
        "page": page.number, "pages": page.paginator.num_pages, "count": page.paginator.count,
        "filters": {name: list(options) for name, options in extra_filters.items()},
        "date_filters": model is models.Sale,
    }
    return JsonResponse(payload)
