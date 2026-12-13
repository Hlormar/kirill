# выборки отчёты и расчёты
from concurrent.futures import ThreadPoolExecutor
from datetime import date, timedelta
from math import ceil
from decimal import Decimal
from html import escape
from io import BytesIO
from pathlib import Path

from django.core.paginator import Paginator
from django.db import connection
from django.db.models import Count, F, Max, Min, Sum
from django.db.models.functions import TruncDate, TruncMonth, TruncQuarter, TruncWeek, TruncYear
from django.utils import timezone
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import LongTable, Paragraph, SimpleDocTemplate, Spacer, TableStyle

from .models import ReturnDoc, Sale, SaleProduct, SupplyProduct

# Отдельный поток владеет подключением и формирует готовый результат.
executor = ThreadPoolExecutor(max_workers=1, thread_name_prefix="shop-report")
FONT_DIR = Path(__file__).with_name("fonts")
pdfmetrics.registerFont(TTFont("Report", str(FONT_DIR / "DejaVuSans.ttf")))

REPORTS = {
    "sales": ("Продажи по товарам", ("Продажа", "Дата", "Сотрудник", "Товар", "Кол-во", "Цена, ₽", "Сумма, ₽")),
    "supplies": ("Поставки по сумме документа", ("Поставка", "Дата", "Поставщик", "Товар", "Кол-во", "Цена, ₽", "Сумма, ₽")),
}


def tick_indexes(count, limit=6):
    """Индексы подписей оси X — общие для страницы и PDF: все категории, если места хватает, иначе с постоянным шагом."""
    if count <= limit:
        return list(range(count))
    step = ceil((count - 1) / (limit - 1))
    return list(range(0, count - 1, step)) + [count - 1]


def chart_plan(start, end):
    """Шаг группировки графиков: длиннее период — крупнее деление, но не меньше пяти точек."""
    days = (end - start).days + 1
    if days <= 31:
        return TruncDate, "%d.%m", "по дням"
    if days <= 120:
        return TruncWeek, "%d.%m", "по неделям"
    if days <= 366:
        return TruncMonth, "%m.%Y", "по месяцам"
    if days <= 1096:
        return TruncQuarter, "%m.%Y", "по кварталам"
    return TruncYear, "%Y", "по годам"


def period_begin(value, truncation):
    """Начало периода, в который попадает дата; те же границы, что отдаёт TruncX в базе."""
    if truncation is TruncWeek:
        return value - timedelta(days=value.weekday())
    if truncation is TruncMonth:
        return value.replace(day=1)
    if truncation is TruncQuarter:
        return value.replace(month=3 * ((value.month - 1) // 3) + 1, day=1)
    if truncation is TruncYear:
        return value.replace(month=1, day=1)
    return value


def next_period(value, truncation):
    if truncation is TruncWeek:
        return value + timedelta(days=7)
    if truncation is TruncMonth:
        return date(value.year + value.month // 12, value.month % 12 + 1, 1)
    if truncation is TruncQuarter:
        return date(value.year + (value.month == 10), 1 if value.month == 10 else value.month + 3, 1)
    if truncation is TruncYear:
        return date(value.year + 1, 1, 1)
    return value + timedelta(days=1)


def chart_periods(start, end, truncation):
    """Все периоды диапазона подряд, включая пустые: иначе ось рвётся и периоды не сравнить."""
    current, last = period_begin(start, truncation), period_begin(end, truncation)
    periods = []
    while current <= last:
        periods.append(current)
        current = next_period(current, truncation)
    return periods


def money(value):
    return f"{value:,.2f}".replace(",", " ").replace(".", ",")


def supply_totals():
    return SupplyProduct.objects.values("supply_id").annotate(
        total=Sum(F("quantity") * F("supplier_price")))


def range_info(kind, filters, empty=False, bounds=None):
    """Границы всей выборки и пояснение для выбранных условий."""
    if kind == "supplies":
        bounds = supply_totals().aggregate(start=Min("total"), end=Max("total"))
        lower, upper = filters.get("min_total"), filters.get("max_total")
        title = "Суммы поставок"
        no_data = "Нет данных по выбранным суммам."
        partial = "Часть диапазона выходит за пределы сумм поставок."
    else:
        if bounds is None:
            bounds = SaleProduct.objects.aggregate(start=Min("sale__sale_date"), end=Max("sale__sale_date"))
        lower, upper = filters.get("start"), filters.get("end")
        title = "Продажи и возвраты" if kind == "dashboard" else "Продажи"
        no_data = "Нет данных за выбранный период."
        partial = "Часть периода выходит за пределы доступных дат."

    first, last = bounds["start"], bounds["end"]
    if first is None:
        return {"message": "Нет данных для выбранных условий.", "empty": True}
    if kind == "supplies":
        label = f"{title} от {money(first)} до {money(last)} ₽"
        low, high = str(first), str(last)
    else:
        label = f"{title} с {first:%d.%m.%Y} по {last:%d.%m.%Y}"
        low, high = first.isoformat(), last.isoformat()
    outside = (lower is not None and lower > last) or (upper is not None and upper < first)
    overlaps = (lower is not None and lower < first) or (upper is not None and upper > last)
    message = no_data if empty or outside else partial if overlaps else ""
    return {"low": low, "high": high, "label": label, "no_data": no_data, "partial": partial,
            "empty": empty or outside, "message": message}


def rows_for(kind, start=None, end=None, min_total=None, max_total=None):
    if kind == "sales":
        qs = SaleProduct.objects.select_related("sale__employee", "product")
        date_field = "sale__sale_date"
    else:
        qs = SupplyProduct.objects.select_related("supply__supplier", "product")
        date_field = "supply__supply_date"
        if min_total is not None or max_total is not None:
            # Отбор по сумме всего документа, включая все его товарные строки.
            supplies = supply_totals()
            if min_total is not None:
                supplies = supplies.filter(total__gte=min_total)
            if max_total is not None:
                supplies = supplies.filter(total__lte=max_total)
            qs = qs.filter(supply_id__in=supplies.values("supply_id"))
    if start:
        qs = qs.filter(**{date_field + "__gte": start})
    if end:
        qs = qs.filter(**{date_field + "__lte": end})
    for row in qs.order_by(date_field, "pk"):
        if kind == "sales":
            doc = row.sale
            day, company, price = doc.sale_date, str(doc.employee), row.unit_price
        else:
            doc = row.supply
            day, company, price = doc.supply_date, str(doc.supplier), row.supplier_price
        yield doc.pk, day, company, row.product.name, row.quantity, price, row.quantity * price


def preview_data(filters, sales_page=None, supplies_page=None):
    previews = {}
    for kind, page_number in (("sales", sales_page), ("supplies", supplies_page)):
        if filters[kind] is None:
            previews[kind + "_preview"] = None
            continue
        rows = list(rows_for(kind, **filters[kind]))
        paginator = Paginator(rows, 15)
        previews[kind + "_preview"] = {
            "range_info": range_info(kind, filters[kind], empty=not rows),
            "page": paginator.get_page(page_number),
            "count": len(rows),
            "total": sum((row[-1] for row in rows), Decimal(0)),
            "headers": REPORTS[kind][1],
        }
    return previews


def make_pdf(kind, start=None, end=None, min_total=None, max_total=None):
    title, headers = REPORTS[kind]
    rows = list(rows_for(kind, start, end, min_total, max_total))
    total = sum((row[-1] for row in rows), Decimal(0))
    body = ParagraphStyle("body", fontName="Report", fontSize=9, leading=13)
    heading = ParagraphStyle("title", fontName="Report", fontSize=20, leading=25)
    data = [headers]
    for pk, day, partner, product, quantity, price, amount in rows:
        data.append([pk, day.strftime("%d.%m.%Y"), Paragraph(escape(partner), body),
                     Paragraph(escape(product), body), money(quantity), money(price), money(amount)])
    table = LongTable(data, colWidths=[66, 83, 153, 162, 66, 96, 112], repeatRows=1)
    table.setStyle(TableStyle([
        ("FONTNAME", (0, 0), (-1, -1), "Report"),
        ("FONTNAME", (0, 0), (-1, 0), "Report"),
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#173e35")),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.HexColor("#eef5f1"), colors.white]),
        ("ALIGN", (4, 0), (-1, -1), "RIGHT"),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("TOPPADDING", (0, 0), (-1, -1), 7),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 7),
    ]))
    since = start.strftime("%d.%m.%Y") if start else "начало"
    until = end.strftime("%d.%m.%Y") if end else "последняя дата"
    criteria = f"Период: {since} — {until}."
    if kind == "supplies":
        minimum = money(min_total) if min_total is not None else "0,00"
        maximum = money(max_total) + " ₽" if max_total is not None else "без ограничения"
        criteria = f"Сумма поставки: от {minimum} ₽ до {maximum}. Все поставщики."
        if start or end:
            criteria += f" Период: {since} — {until}."
    output = BytesIO()
    doc = SimpleDocTemplate(output, pagesize=landscape(A4), title=title,
                            leftMargin=44, rightMargin=44, topMargin=40, bottomMargin=42)

    def page_number(canvas, document):
        canvas.setFont("Report", 9)
        canvas.drawRightString(document.pagesize[0] - 44, 24, str(document.page))

    if not rows:
        info = range_info(kind, {"min_total": min_total, "max_total": max_total}, empty=True)
        criteria += " " + info["message"] + (f' ({info["label"]})' if info.get("label") else "")
    doc.build([
        Paragraph(title, heading), Spacer(1, 10),
        Paragraph(f"{criteria} Строк: {len(rows)}. Итого: {money(total)} ₽.", body),
        Spacer(1, 12), table,
    ], onFirstPage=page_number, onLaterPages=page_number)
    return output.getvalue()


def make_docx(kind, start=None, end=None):
    from docx import Document
    from docx.enum.section import WD_ORIENT
    from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT
    from docx.enum.text import WD_ALIGN_PARAGRAPH
    from docx.oxml import OxmlElement
    from docx.oxml.ns import qn
    from docx.shared import Mm, Pt, RGBColor

    title, headers = REPORTS[kind]
    rows = list(rows_for(kind, start, end))
    total = sum((row[-1] for row in rows), Decimal(0))
    document = Document()
    for border in document.styles.element.xpath(".//w:pBdr"):
        border.getparent().remove(border)
    section = document.sections[0]
    section.orientation = WD_ORIENT.LANDSCAPE
    section.page_width, section.page_height = Mm(297), Mm(210)
    section.top_margin = section.bottom_margin = Mm(15)
    section.left_margin = section.right_margin = Mm(15)
    normal = document.styles["Normal"]
    normal.font.name = "Arial"
    normal.font.size = Pt(9)
    normal.font.color.rgb = RGBColor(0, 0, 0)
    normal.paragraph_format.space_after = Pt(5)
    title_style = document.styles["Title"]
    title_style.font.name = "Arial"
    title_style.font.size = Pt(22)
    title_style.font.color.rgb = RGBColor(0, 0, 0)
    document.add_paragraph(title, style="Title")
    since = start.strftime("%d.%m.%Y") if start else "начало"
    until = end.strftime("%d.%m.%Y") if end else "последняя дата"
    document.add_paragraph(f"Период {since} — {until}")
    document.add_paragraph(f"Строк {len(rows)}. Итого {money(total)} ₽.")
    if not rows:
        info = range_info(kind, {"start": start, "end": end}, empty=True)
        document.add_paragraph(info["message"] + (f' ({info["label"]})' if info.get("label") else ""))


    table = document.add_table(rows=1, cols=len(headers))
    table.autofit = False
    widths = [20, 27, 48, 73, 24, 34, 41]
    for column, width in zip(table.columns, widths):
        column.width = Mm(width)
    borders = OxmlElement("w:tblBorders")
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        border = OxmlElement("w:" + edge)
        for key, value in (("val", "single"), ("sz", "4"), ("color", "D9D9D9")):
            border.set(qn("w:" + key), value)
        borders.append(border)
    table._tbl.tblPr.append(borders)
    margins = OxmlElement("w:tblCellMar")
    for side, size in (("top", "75"), ("bottom", "75"), ("left", "90"), ("right", "90")):
        margin = OxmlElement("w:" + side)
        margin.set(qn("w:w"), size)
        margin.set(qn("w:type"), "dxa")
        margins.append(margin)
    table._tbl.tblPr.append(margins)
    table.rows[0]._tr.get_or_add_trPr().append(OxmlElement("w:tblHeader"))

    records = [headers]
    records.extend((pk, day.strftime("%d.%m.%Y"), partner, product,
                    money(quantity), money(price), money(amount))
                   for pk, day, partner, product, quantity, price, amount in rows)
    for index, record in enumerate(records):
        row = table.rows[0] if index == 0 else table.add_row()
        row._tr.get_or_add_trPr().append(OxmlElement("w:cantSplit"))
        for column, (cell, value, width) in enumerate(zip(row.cells, record, widths)):
            cell.width = Mm(width)
            cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            paragraph = cell.paragraphs[0]
            paragraph.paragraph_format.space_after = Pt(0)
            paragraph.paragraph_format.line_spacing = 1.1
            paragraph.alignment = WD_ALIGN_PARAGRAPH.LEFT
            if column < 2:
                paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
            if column >= 4:
                paragraph.alignment = WD_ALIGN_PARAGRAPH.RIGHT
            run = paragraph.add_run(str(value))
            shading = OxmlElement("w:shd")
            shading.set(qn("w:fill"), "244658" if index == 0 else ("EEF3F7" if index % 2 else "FFFFFF"))
            cell._tc.get_or_add_tcPr().append(shading)
            if index == 0:
                run.bold = True
                run.font.color.rgb = RGBColor(255, 255, 255)
    footer = section.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    page = OxmlElement("w:fldSimple")
    page.set(qn("w:instr"), "PAGE")
    footer._p.append(page)
    document.core_properties.title = title
    output = BytesIO()
    document.save(output)
    return output.getvalue()


def operation_bounds(orders, returns):
    sales = orders.aggregate(start=Min("sale_date"), end=Max("sale_date"))
    refunds = returns.aggregate(start=Min("return_date"), end=Max("return_date"))
    return {
        "start": min(filter(None, (sales["start"], refunds["start"])), default=None),
        "end": max(filter(None, (sales["end"], refunds["end"])), default=None),
    }


def dashboard_bounds():
    return {**operation_bounds(Sale.objects.all(), ReturnDoc.objects.all()), "payment_method": ""}


def dashboard_data(start=None, end=None, payment_method=None, available=None):
    sale_amount = F("quantity") * F("unit_price")
    orders = Sale.objects.all()
    returns = ReturnDoc.objects.all()
    if payment_method:
        orders = orders.filter(payment_method=payment_method)
        returns = returns.filter(sale__payment_method=payment_method)
    if available is None:
        available = dashboard_bounds()
    if start:
        orders = orders.filter(sale_date__gte=start)
        returns = returns.filter(return_date__gte=start)
    if end:
        orders = orders.filter(sale_date__lte=end)
        returns = returns.filter(return_date__lte=end)
    sales = SaleProduct.objects.filter(sale__in=orders)

    totals = sales.aggregate(revenue=Sum(sale_amount), quantity=Sum("quantity"))
    revenue = totals["revenue"] or Decimal(0)
    order_count = orders.count()
    bounds = operation_bounds(orders, returns) if not (start and end) else available
    period_start = start or bounds.get("start")
    period_end = end or bounds.get("end")
    periods = None
    truncation, date_format, grouping_caption = TruncDate, "%d.%m", "по дням"
    if period_start and period_end:
        truncation, date_format, grouping_caption = chart_plan(period_start, period_end)
        # Полный календарь периода: пустые деления остаются на оси с нулевым значением.
        periods = chart_periods(period_start, period_end, truncation)

    revenue_rows = list(sales.annotate(chart_period=truncation("sale__sale_date")).values("chart_period")
                        .annotate(total=Sum(sale_amount)).order_by("chart_period"))
    revenue_by_period = {period_begin(row["chart_period"], truncation): row["total"] for row in revenue_rows}
    dates = [{"chart_period": value, "total": revenue_by_period.get(value, Decimal(0))}
             for value in periods or sorted(revenue_by_period)] if revenue_by_period else []
    products = list(sales.values("product__category__name").annotate(
        total=Sum(sale_amount)).order_by("-total", "product__category__name"))
    employees = list(orders.values(
        "employee_id", "employee__surname", "employee__first_name", "employee__patronymic",
    ).annotate(total=Count("pk")).order_by("-total", "employee_id"))
    methods = list(orders.values("payment_method").annotate(total=Count("pk")).order_by("payment_method"))
    period_order_count = sum(row["total"] for row in methods)
    method_counts = {row["payment_method"]: row["total"] for row in methods}
    payment_methods = [
        {"name": "Безналичные", "count": method_counts.get("безналичные", 0)},
        {"name": "Наличные", "count": method_counts.get("наличные", 0)},
    ]
    for method in payment_methods:
        method["percent"] = round(method["count"] * 100 / period_order_count) if period_order_count else 0

    return_count = returns.count()
    return_summary = [
        {"name": "Продажи", "count": order_count},
        {"name": "Возвраты", "count": return_count},
    ]
    activity_sales = list(orders.annotate(chart_period=truncation("sale_date")).values("chart_period")
                          .annotate(total=Count("pk")).order_by("chart_period"))
    activity_returns = list(returns.annotate(chart_period=truncation("return_date")).values("chart_period")
                            .annotate(total=Count("pk")).order_by("chart_period"))
    sales_by_period = {period_begin(row["chart_period"], truncation): row["total"] for row in activity_sales}
    returns_by_period = {period_begin(row["chart_period"], truncation): row["total"] for row in activity_returns}
    if periods and (sales_by_period or returns_by_period):
        activity_periods = periods
    elif periods:
        activity_periods = []
    else:
        activity_periods = sorted(set(sales_by_period) | set(returns_by_period))
    if period_start and period_end:
        period = f"{period_start:%d.%m.%Y} — {period_end:%d.%m.%Y}"
    elif period_start:
        period = f"С {period_start:%d.%m.%Y}"
    elif period_end:
        period = f"По {period_end:%d.%m.%Y}"
    else:
        period = "За всё время"

    return {
        "range_info": range_info("dashboard", {"start": start, "end": end},
                                 empty=not (order_count or return_count), bounds=available),
        "metrics": {"revenue": money(revenue), "orders": order_count,
                    "average": money(revenue / order_count if order_count else Decimal(0)),
                    "quantity": money(totals["quantity"] or Decimal(0))},
        "dashboard_period": period,
        "dashboard_updated": timezone.localtime().strftime("%H:%M"),
        "dashboard_charts": {
            "revenue": {"labels": [row["chart_period"].strftime(date_format) for row in dates],
                        "values": [float(row["total"]) for row in dates],
                        "ticks": tick_indexes(len(dates)),
                        "grouping_caption": f"Выручка {grouping_caption}"},
            "payments": {"labels": [row["payment_method"].capitalize() for row in methods],
                         "values": [row["total"] for row in methods]},
            "returns": {"labels": [item["name"] for item in return_summary],
                        "values": [item["count"] for item in return_summary]},
            "products": {"labels": [row["product__category__name"] for row in products],
                         "values": [float(row["total"]) for row in products]},
            "employees": {
                "labels": [" ".join(filter(None, (row["employee__surname"], row["employee__first_name"], row["employee__patronymic"]))) for row in employees],
                "values": [row["total"] for row in employees],
            },
            "activity": {
                "labels": [value.strftime(date_format) for value in activity_periods],
                "sales": [sales_by_period.get(value, 0) for value in activity_periods],
                "returns": [returns_by_period.get(value, 0) for value in activity_periods],
                "ticks": tick_indexes(len(activity_periods)),
                "grouping_caption": f"Операции {grouping_caption}",
                "total_sales": order_count,
                "total_returns": return_count,
            },
        },
        "payment_methods": payment_methods,
        "return_summary": return_summary,
    }


def in_worker(function, *args, **kwargs):
    def run():
        try:
            return function(*args, **kwargs)
        finally:
            connection.close()

    return executor.submit(run).result()
