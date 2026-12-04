# обработка запросов пользователя
from django import forms
from django.contrib.auth.decorators import permission_required
from django.http import Http404, HttpResponse
from django.shortcuts import render

from .models import Supplier
from .reports import REPORTS, dashboard_data, in_worker, make_docx, make_pdf, preview_data


class ReportPeriod(forms.Form):
    start = forms.DateField(required=False, label="С", widget=forms.DateInput(attrs={"type": "date"}))
    end = forms.DateField(required=False, label="По", widget=forms.DateInput(attrs={"type": "date"}))

    def clean(self):
        data = super().clean()
        start, end = data.get("start"), data.get("end")
        if start and end and start > end:
            raise forms.ValidationError("Дата начала должна быть раньше даты окончания или совпадать с ней.")
        return data


class SupplierReportForm(forms.Form):
    supplier = forms.TypedChoiceField(
        required=False, coerce=int, empty_value=None, label="Поставщик",
    )

    def __init__(self, *args, suppliers, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["supplier"].choices = [("", "Все поставщики"), *suppliers]


def supplier_choices():
    return list(Supplier.objects.order_by("name", "pk").values_list("pk", "name"))


def render_reports(request, period=None, supplies=None, show_dashboard=False, status=200):
    period = period if period is not None else ReportPeriod(request.GET or None)
    supplies = supplies if supplies is not None else SupplierReportForm(
        request.GET or None, suppliers=in_worker(supplier_choices),
    )
    sales_filters = {}
    if period.is_bound:
        sales_filters = period.cleaned_data if period.is_valid() else None
    supply_filters = {}
    if supplies.is_bound:
        supply_filters = {"supplier_id": supplies.cleaned_data["supplier"]} if supplies.is_valid() else None
    if sales_filters is None or supply_filters is None:
        status = 400
    sales_query = request.GET.copy()
    sales_query.pop("sales_page", None)
    supplies_query = request.GET.copy()
    supplies_query.pop("supplies_page", None)
    show_dashboard = show_dashboard and sales_filters is not None and supply_filters is not None
    context = {
        "period": period,
        "supplies": supplies,
        "sales_query": sales_query.urlencode(),
        "supplies_query": supplies_query.urlencode(),
        "show_dashboard": show_dashboard,
    }
    context.update(in_worker(
        preview_data, {"sales": sales_filters, "supplies": supply_filters},
        request.GET.get("sales_page"), request.GET.get("supplies_page"),
    ))
    if show_dashboard:
        context.update(in_worker(dashboard_data, sales_filters.get("start"), sales_filters.get("end")))
    return render(request, "shop/dashboard.html", context, status=status)


@permission_required(("shop.view_saleproduct", "shop.view_supplyproduct"), raise_exception=False)
def index(request):
    return render_reports(request)


@permission_required(("shop.view_saleproduct", "shop.view_supplyproduct"), raise_exception=False)
def dashboard(request):
    return render_reports(request, show_dashboard=True)


@permission_required(("shop.view_saleproduct", "shop.view_supplyproduct"), raise_exception=False)
def report(request, kind):
    if kind not in REPORTS:
        raise Http404
    if kind == "sales":
        form = ReportPeriod(request.GET)
        form_key = "period"
    else:
        form = SupplierReportForm(request.GET, suppliers=in_worker(supplier_choices))
        form_key = "supplies"
    if not form.is_valid():
        return render_reports(request, **{form_key: form}, status=400)
    builder = make_docx if kind == "sales" else make_pdf
    extension = "docx" if kind == "sales" else "pdf"
    content_type = "application/vnd.openxmlformats-officedocument.wordprocessingml.document" if kind == "sales" else "application/pdf"
    content = in_worker(
        builder, kind, form.cleaned_data.get("start"), form.cleaned_data.get("end"),
        form.cleaned_data.get("supplier"),
    )
    return HttpResponse(content, content_type=content_type,
                        headers={"Content-Disposition": f'attachment; filename="{kind}.{extension}"'})
