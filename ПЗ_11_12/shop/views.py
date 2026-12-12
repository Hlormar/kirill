# обработка запросов пользователя
from urllib.parse import urlencode

from django import forms
from django.contrib.auth.decorators import login_required, permission_required
from django.http import Http404, HttpResponse
from django.shortcuts import redirect, render
from django.urls import reverse
from django.views.decorators.http import require_GET

from .reports import REPORTS, dashboard_bounds, dashboard_data, in_worker, make_docx, make_pdf, preview_data, range_info
from .statistics_pdf import make_statistics_pdf

REPORT_PERMISSIONS = ("shop.view_saleproduct", "shop.view_supplyproduct")


class ReportPeriod(forms.Form):
    start = forms.DateField(required=False, label="С", widget=forms.DateInput(format="%Y-%m-%d", attrs={"type": "date"}))
    end = forms.DateField(required=False, label="По", widget=forms.DateInput(format="%Y-%m-%d", attrs={"type": "date"}))

    def clean(self):
        data = super().clean()
        if data.get("start") and data.get("end") and data["start"] > data["end"]:
            raise forms.ValidationError("Дата начала должна быть раньше даты окончания или совпадать с ней.")
        return data


class SupplyValueForm(forms.Form):
    min_total = forms.DecimalField(required=False, min_value=0, max_digits=18, decimal_places=2,
        label="Сумма поставки от, ₽", widget=forms.NumberInput(attrs={"step": "0.01", "placeholder": "Без минимума"}))
    max_total = forms.DecimalField(required=False, min_value=0, max_digits=18, decimal_places=2,
        label="До, ₽", widget=forms.NumberInput(attrs={"step": "0.01", "placeholder": "Без максимума"}))

    def clean(self):
        data = super().clean()
        minimum, maximum = data.get("min_total"), data.get("max_total")
        if minimum is not None and maximum is not None and minimum > maximum:
            raise forms.ValidationError("Минимальная сумма не должна превышать максимальную.")
        return data


class DashboardFilters(ReportPeriod):
    payment_method = forms.ChoiceField(required=False, label="Способ оплаты",
        choices=[("", "Все способы оплаты"), ("наличные", "Наличные"), ("безналичные", "Безналичные")])


def report_form(kind, data=None):
    return ReportPeriod(data) if kind == "sales" else SupplyValueForm(data)


def preview_context(kind, form, page=None):
    valid = not form.is_bound or form.is_valid()
    filters = (form.cleaned_data if form.is_bound else {}) if valid else None
    selections = {"sales": None, "supplies": None}
    selections[kind] = filters
    result = in_worker(preview_data, selections, page if kind == "sales" else None,
                       page if kind == "supplies" else None)
    query = urlencode({key: value for key, value in (filters or {}).items() if value is not None})
    result = result[kind + "_preview"]
    return {"preview": result, "kind": kind, "range_info": result["range_info"] if result else in_worker(range_info, kind, form.cleaned_data if form.is_bound else {}),
        "title": "Продажи для отчёта" if kind == "sales" else "Поставки для отчёта",
        "section_id": kind + "-data", "query": query,
        "preview_url": reverse("preview", args=[kind]), "invalid_form": form if not valid else None}


def render_reports(request, selected_forms=None, status=200):
    selected_forms = selected_forms or {}
    forms_by_kind = {}
    previews = {}
    for kind, keys in (("sales", ("start", "end")), ("supplies", ("min_total", "max_total"))):
        form = selected_forms.get(kind)
        if form is None:
            form = report_form(kind, request.GET if any(key in request.GET for key in keys) else None)
        forms_by_kind[kind] = form
        page = request.GET.get("page") if request.resolver_match and request.resolver_match.kwargs.get("kind") == kind else None
        previews[kind] = preview_context(kind, form, page)
        if form.is_bound and not form.is_valid():
            status = 400
    return render(request, "shop/reports.html", {
        "period": forms_by_kind["sales"], "supplies": forms_by_kind["supplies"],
        "sales_context": previews["sales"], "supplies_context": previews["supplies"],
    }, status=status)


@login_required
@require_GET
def index(request):
    if not request.user.has_perms(REPORT_PERMISSIONS):
        return redirect("table-index")
    return render_reports(request)


@login_required
@permission_required(REPORT_PERMISSIONS, raise_exception=True)
@require_GET
def preview(request, kind):
    if kind not in REPORTS:
        raise Http404
    form = report_form(kind, request.GET)
    context = preview_context(kind, form, request.GET.get("page"))
    status = 400 if context["invalid_form"] else 200
    if request.headers.get("X-Requested-With") == "XMLHttpRequest":
        return render(request, "shop/report_preview.html", {"data": context}, status=status)
    return render_reports(request, {kind: form}, status=status)


@login_required
@permission_required(REPORT_PERMISSIONS, raise_exception=True)
@require_GET
def dashboard(request):
    return dashboard_response(request)


@login_required
@permission_required(REPORT_PERMISSIONS, raise_exception=True)
@require_GET
def dashboard_export(request):
    return dashboard_response(request, export=True)


def dashboard_chart_state(request):
    """Normalize chart page/order query parameters shared by screen and PDF."""
    def page(name):
        try:
            return max(1, int(request.GET.get(name, "1")))
        except (TypeError, ValueError):
            return 1

    return {
        "products_page": page("dash-products-page"),
        "products_order": "asc" if request.GET.get("dash-products-order") == "asc" else "desc",
        "employees_page": page("dash-employees-page"),
        "employees_order": "asc" if request.GET.get("dash-employees-order") == "asc" else "desc",
    }


def dashboard_response(request, export=False):
    keys = ("dash-start", "dash-end", "dash-payment_method")
    chart_state = dashboard_chart_state(request)
    # An empty reset URL opens the default period from the first and last sale dates.
    initial = in_worker(dashboard_bounds)
    form = DashboardFilters(request.GET if any(key in request.GET for key in keys) else None,
                            prefix="dash", initial=initial)
    valid = not form.is_bound or form.is_valid()
    context = {"dashboard_form": form, "data_valid": valid, "dashboard_page": True}
    if valid:
        filters = form.cleaned_data if form.is_bound else initial
        if export:
            content = in_worker(make_statistics_pdf, **filters, **chart_state)
            return HttpResponse(content, content_type="application/pdf", headers={
                "Content-Disposition": 'attachment; filename="statistics.pdf"',
                "Cache-Control": "private, no-store",
            })
        context.update(in_worker(dashboard_data, filters.get("start"), filters.get("end"), filters.get("payment_method"), available=initial))
        context.update(chart_state)
        context["payment_label"] = dict(DashboardFilters.base_fields["payment_method"].choices).get(filters.get("payment_method") or "", "Все способы оплаты")
        query = urlencode({
            **{"dash-" + key: value if value is not None else "" for key, value in filters.items()},
            "dash-products-page": chart_state["products_page"],
            "dash-products-order": chart_state["products_order"],
            "dash-employees-page": chart_state["employees_page"],
            "dash-employees-order": chart_state["employees_order"],
        })
        context["statistics_export_url"] = reverse("dashboard_export") + "?" + query
    else:
        context["range_info"] = in_worker(range_info, "dashboard", form.cleaned_data if form.is_bound else {}, bounds=initial)
    return render(request, "shop/dashboard.html", context, status=200 if valid else 400)


@login_required
@permission_required(REPORT_PERMISSIONS, raise_exception=True)
@require_GET
def report(request, kind):
    if kind not in REPORTS:
        raise Http404
    form = report_form(kind, request.GET)
    if not form.is_valid():
        return render_reports(request, {kind: form}, status=400)
    builder = make_docx if kind == "sales" else make_pdf
    extension = "docx" if kind == "sales" else "pdf"
    content_type = "application/vnd.openxmlformats-officedocument.wordprocessingml.document" if kind == "sales" else "application/pdf"
    content = in_worker(builder, kind, **form.cleaned_data)
    return HttpResponse(content, content_type=content_type,
        headers={"Content-Disposition": f'attachment; filename="{kind}.{extension}"'})
