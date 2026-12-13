# экспорт статистики с диаграммами
from html import escape
from io import BytesIO
from math import ceil, log10

from django.utils import timezone
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfgen.canvas import Canvas
from reportlab.platypus import Paragraph

from .reports import dashboard_data, money, tick_indexes

GREEN = colors.HexColor("#1d5747")
INK = colors.HexColor("#182922")
MUTED = colors.HexColor("#64756b")
BORDER = colors.HexColor("#d9e4dd")
PALETTE = (colors.HexColor("#2c7862"), colors.HexColor("#dfb458"))
LEVELS = tuple(colors.HexColor(value) for value in ("#eef3ef", "#d7eadd", "#9dc7ae", "#579974", "#245f43"))


def text(canvas, x, y, value, size=8, color=INK, align="left"):
    canvas.setFont("Report", size)
    canvas.setFillColor(color)
    draw = {"left": canvas.drawString, "right": canvas.drawRightString, "center": canvas.drawCentredString}[align]
    draw(x, y, str(value))


def paragraph(canvas, x, top, value, width, size=7, leading=8):
    style = ParagraphStyle("statistics", fontName="Report", fontSize=size, leading=leading, textColor=INK)
    content = Paragraph(escape(str(value)), style)
    _, height = content.wrap(width, 1000)
    content.drawOn(canvas, x, top - height)
    return height


def panel(canvas, box, title, caption=None):
    x, y, width, height = box
    canvas.setFillColor(colors.white)
    canvas.setStrokeColor(BORDER)
    canvas.setLineWidth(.6)
    canvas.roundRect(x, y, width, height, 8, fill=1, stroke=1)
    text(canvas, x + 12, y + height - 20, title, 10)
    if caption:
        text(canvas, x + 12, y + height - 34, caption, 7, MUTED)


def empty(canvas, box):
    x, y, width, height = box
    text(canvas, x + width / 2, y + height / 2 - 10, "В выбранном периоде продаж нет.", 8, MUTED, "center")


def revenue_chart(canvas, box, chart):
    panel(canvas, box, "Динамика выручки", chart.get("grouping_caption", "Выручка по дням") + ", ₽")
    values, labels = chart["values"], chart["labels"]
    if not values:
        return empty(canvas, box)
    x, y, width, height = box
    left, bottom, plot_width, plot_height = x + 53, y + 28, width - 70, height - 79
    maximum = max(values) or 1
    unit = 10 ** int(log10(maximum))
    step = ceil(maximum / 4 / unit * 10) * unit / 10
    ceiling = step * 4
    points = [(left + plot_width * index / max(1, len(values) - 1), bottom + plot_height * value / ceiling)
              for index, value in enumerate(values)]
    area = canvas.beginPath()
    area.moveTo(points[0][0], bottom)
    for point in points:
        area.lineTo(*point)
    area.lineTo(points[-1][0], bottom)
    area.close()
    canvas.setFillColor(colors.HexColor("#e2efe7"))
    canvas.drawPath(area, fill=1, stroke=0)
    # Сетку рисуем поверх заливки, чтобы горизонтальные линии были видны сквозь график.
    for index in range(5):
        grid_y = bottom + plot_height * index / 4
        canvas.setStrokeColor(BORDER)
        canvas.setLineWidth(.4)
        canvas.line(left, grid_y, left + plot_width, grid_y)
        text(canvas, left - 6, grid_y - 2, f"{step * index:,.0f}".replace(",", " "), 6.5, MUTED, "right")
    line = canvas.beginPath()
    line.moveTo(*points[0])
    for point in points[1:]:
        line.lineTo(*point)
    canvas.setStrokeColor(GREEN)
    canvas.setLineWidth(1.7)
    canvas.drawPath(line)
    canvas.setFillColor(GREEN)
    for point in points:
        canvas.circle(*point, 1.8, fill=1, stroke=0)
    for index in chart.get("ticks") or tick_indexes(len(labels)):
        text(canvas, points[index][0], bottom - 14, labels[index], 6.5, MUTED, "center")


def payments_chart(canvas, box, data):
    panel(canvas, box, "Продажи и возвраты")
    summary = data["return_summary"]
    total = sum(item["count"] for item in summary)
    if not total:
        return empty(canvas, box)
    x, y, width, height = box
    center_x, center_y, radius = x + width / 2, y + height - 92, 43
    angle = 90
    for index, method in enumerate(summary):
        # ReportLab cannot draw a zero-degree wedge; omit empty series.
        if not method["count"]:
            continue
        extent = 360 * method["count"] / total
        canvas.setFillColor(PALETTE[index % len(PALETTE)])
        canvas.wedge(center_x - radius, center_y - radius, center_x + radius, center_y + radius,
                     startAng=angle, extent=extent, fill=1, stroke=0)
        angle += extent
    canvas.setFillColor(colors.white)
    canvas.circle(center_x, center_y, 30, fill=1, stroke=0)
    text(canvas, center_x, center_y + 1, data["metrics"]["orders"], 17, align="center")
    text(canvas, center_x, center_y - 12, "продаж", 7, MUTED, "center")
    for index, method in enumerate(summary):
        baseline = y + 46 - index * 20
        canvas.setFillColor(PALETTE[index % len(PALETTE)])
        canvas.circle(x + 15, baseline + 2, 3, fill=1, stroke=0)
        text(canvas, x + 23, baseline, method["name"], 7)
        percent = round(method["count"] * 100 / total) if total else 0
        text(canvas, x + width - 12, baseline, f'{percent}% · {method["count"]}', 7, MUTED, "right")


def paged_chart(chart, page, order, limit=5):
    """Apply the same bounded page/order state as the browser dashboard."""
    direction = 1 if order == "asc" else -1
    indexes = sorted(range(len(chart["labels"])), key=lambda index: direction * chart["values"][index])
    pages = max(1, (len(indexes) + limit - 1) // limit)
    page = min(max(1, page), pages)
    visible = indexes[(page - 1) * limit:page * limit]
    return ([chart["labels"][index] for index in visible], [chart["values"][index] for index in visible], page, pages)


def products_chart(canvas, box, chart, page=1, order="desc"):
    labels, values, page, pages = paged_chart(chart, page, order)
    panel(canvas, box, "Категории товаров по выручке", f"Страница {page} из {pages} · суммы продаж, ₽")
    if not values:
        return empty(canvas, box)
    x, y, width, height = box
    maximum = max(values) or 1
    for index, (name, value) in enumerate(zip(labels, values)):
        top = y + height - 46 - index * 30
        paragraph(canvas, x + 12, top, name, width - 24, 7, 8)
        canvas.setFillColor(colors.HexColor("#edf3ee"))
        canvas.roundRect(x + 12, top - 23, width - 90, 4, 2, fill=1, stroke=0)
        canvas.setFillColor(GREEN)
        bar_width = max(1, (width - 90) * value / maximum)
        canvas.roundRect(x + 12, top - 23, bar_width, 4, min(2, bar_width / 2), fill=1, stroke=0)
        text(canvas, x + width - 12, top - 23, money(value), 7, align="right")


def activity_chart(canvas, box, chart):
    panel(canvas, box, "Продажи и возвраты", f'{chart.get("grouping_caption", "Операции по дням")} · продаж {chart["total_sales"]}, возвратов {chart["total_returns"]}')
    if not chart["labels"]:
        return empty(canvas, box)
    x, y, width, height = box
    labels, sales, returns = chart["labels"], chart["sales"], chart["returns"]
    left, bottom, plot_width, plot_height = x + 30, y + 30, width - 42, height - 82
    maximum = max([*sales, *returns], default=1) or 1
    for index in range(5):
        grid_y = bottom + plot_height * index / 4
        canvas.setStrokeColor(BORDER)
        canvas.setLineWidth(.4)
        canvas.line(left, grid_y, left + plot_width, grid_y)
        text(canvas, left - 5, grid_y - 2, f"{maximum * index / 4:,.0f}".replace(",", " "), 6, MUTED, "right")
    slot = plot_width / len(labels)
    for index, label in enumerate(labels):
        center = left + slot * (index + .5)
        sale_width = max(1, slot * .72)
        return_width = max(1, slot * .38)
        canvas.setFillColor(colors.HexColor("#8dbbaa"))
        canvas.rect(center - sale_width / 2, bottom, sale_width, plot_height * sales[index] / maximum, fill=1, stroke=0)
        canvas.setFillColor(colors.HexColor("#ba6257"))
        canvas.rect(center - return_width / 2, bottom, return_width, plot_height * returns[index] / maximum, fill=1, stroke=0)
    for index in chart.get("ticks") or tick_indexes(len(labels)):
        text(canvas, left + slot * (index + .5), bottom - 14, labels[index], 6, MUTED, "center")
    # Keep the legend below the date labels so they cannot overlap in the PDF.
    legend_y = y + 3
    canvas.setFillColor(colors.HexColor("#8dbbaa"))
    canvas.rect(x + 12, legend_y, 7, 7, fill=1, stroke=0)
    text(canvas, x + 23, legend_y, f'Продажи · {chart["total_sales"]}', 6.5, MUTED)
    canvas.setFillColor(colors.HexColor("#ba6257"))
    canvas.rect(x + 105, legend_y, 7, 7, fill=1, stroke=0)
    text(canvas, x + 116, legend_y, f'Возвраты · {chart["total_returns"]}', 6.5, MUTED)


def employees_chart(canvas, box, chart, page=1, order="desc"):
    labels, values, page, pages = paged_chart(chart, page, order)
    panel(canvas, box, "Продажи по сотрудникам", f"Страница {page} из {pages} · количество продаж")
    if not values:
        return empty(canvas, box)
    x, y, width, height = box
    maximum = max(values) or 1
    for index, (name, value) in enumerate(zip(labels, values)):
        top = y + height - 46 - index * 30
        paragraph(canvas, x + 12, top, name, width - 24, 7, 8)
        canvas.setFillColor(colors.HexColor("#edf3ee"))
        canvas.roundRect(x + 12, top - 23, width - 90, 4, 2, fill=1, stroke=0)
        canvas.setFillColor(GREEN)
        bar_width = max(1, (width - 90) * value / maximum)
        canvas.roundRect(x + 12, top - 23, bar_width, 4, min(2, bar_width / 2), fill=1, stroke=0)
        text(canvas, x + width - 12, top - 23, f"{value:,}".replace(",", " "), 7, align="right")


def make_statistics_pdf(start=None, end=None, payment_method=None, products_page=1, products_order="desc",
                        employees_page=1, employees_order="desc"):
    data = dashboard_data(start, end, payment_method)
    output = BytesIO()
    width, height = landscape(A4)
    canvas = Canvas(output, pagesize=(width, height), pageCompression=1)
    canvas.setTitle("Статистика магазина")
    canvas.setAuthor("Строительный магазин")
    canvas.setFillColor(colors.HexColor("#f2f5f2"))
    canvas.rect(0, 0, width, height, fill=1, stroke=0)
    text(canvas, 24, height - 37, "Статистика магазина", 21)
    payment_label = payment_method.capitalize() if payment_method else "Все способы оплаты"
    text(canvas, 24, height - 55, f'{data["dashboard_period"]} · {payment_label}', 9, MUTED)
    info = data["range_info"]
    if info["message"]:
        text(canvas, 24, height - 68, info["message"] + (f' ({info["label"]})' if info.get("label") else ""), 8, MUTED)
    text(canvas, width - 24, height - 35, timezone.localtime().strftime("Сформировано %d.%m.%Y %H:%M"), 7, MUTED, "right")
    content_width = width - 48
    metric_width = (content_width - 30) / 4
    metrics = data["metrics"]
    for index, (label, value) in enumerate((("Выручка", metrics["revenue"] + " ₽"),
            ("Продажи", metrics["orders"]), ("Средний чек", metrics["average"] + " ₽"),
            ("Количество проданных товаров", metrics["quantity"]))):
        x = 24 + index * (metric_width + 10)
        canvas.setFillColor(GREEN if index == 0 else colors.white)
        canvas.setStrokeColor(GREEN if index == 0 else BORDER)
        canvas.roundRect(x, 459, metric_width, 54, 8, fill=1, stroke=1)
        text(canvas, x + 12, 496, label, 8, colors.HexColor("#c4dfd3") if index == 0 else MUTED)
        text(canvas, x + 12, 474, value, 17, colors.white if index == 0 else INK)
    revenue_chart(canvas, (24, 238, 340, 207), data["dashboard_charts"]["revenue"])
    payments_chart(canvas, (374, 238, 180, 207), data)
    products_chart(canvas, (564, 238, content_width - 540, 207), data["dashboard_charts"]["products"], products_page, products_order)
    half = (content_width - 10) / 2
    activity_chart(canvas, (24, 30, half, 196), data["dashboard_charts"]["activity"])
    employees_chart(canvas, (24 + half + 10, 30, half, 196), data["dashboard_charts"]["employees"], employees_page, employees_order)
    canvas.showPage()
    canvas.save()
    return output.getvalue()
