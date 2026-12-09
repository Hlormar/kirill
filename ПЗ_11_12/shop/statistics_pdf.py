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

from .reports import dashboard_data, money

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
    panel(canvas, box, "Динамика выручки", "Выручка по дням, ₽")
    values, labels = chart["values"], chart["labels"]
    if not values:
        return empty(canvas, box)
    x, y, width, height = box
    left, bottom, plot_width, plot_height = x + 53, y + 28, width - 70, height - 79
    maximum = max(values) or 1
    unit = 10 ** int(log10(maximum))
    step = ceil(maximum / 4 / unit * 10) * unit / 10
    ceiling = step * 4
    for index in range(5):
        grid_y = bottom + plot_height * index / 4
        canvas.setStrokeColor(BORDER)
        canvas.setLineWidth(.4)
        canvas.line(left, grid_y, left + plot_width, grid_y)
        text(canvas, left - 6, grid_y - 2, f"{step * index:,.0f}".replace(",", " "), 6.5, MUTED, "right")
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
    indexes = sorted({round(index * (len(labels) - 1) / 4) for index in range(5)})
    for index in indexes:
        text(canvas, points[index][0], bottom - 14, labels[index], 6.5, MUTED, "center")


def payments_chart(canvas, box, data):
    panel(canvas, box, "Способы оплаты")
    if not data["metrics"]["orders"]:
        return empty(canvas, box)
    x, y, width, height = box
    center_x, center_y, radius = x + width / 2, y + height - 92, 43
    angle = 90
    methods = data["payment_methods"]
    for index, method in enumerate(methods):
        extent = 360 * method["count"] / data["metrics"]["orders"]
        canvas.setFillColor(PALETTE[index % len(PALETTE)])
        canvas.wedge(center_x - radius, center_y - radius, center_x + radius, center_y + radius,
                     startAng=angle, extent=extent, fill=1, stroke=0)
        angle += extent
    canvas.setFillColor(colors.white)
    canvas.circle(center_x, center_y, 30, fill=1, stroke=0)
    text(canvas, center_x, center_y + 1, data["metrics"]["orders"], 17, align="center")
    text(canvas, center_x, center_y - 12, "продаж", 7, MUTED, "center")
    for index, method in enumerate(methods):
        baseline = y + 46 - index * 20
        canvas.setFillColor(PALETTE[index % len(PALETTE)])
        canvas.circle(x + 15, baseline + 2, 3, fill=1, stroke=0)
        text(canvas, x + 23, baseline, method["name"], 7)
        text(canvas, x + width - 12, baseline, f'{method["percent"]}% · {method["count"]}', 7, MUTED, "right")


def products_chart(canvas, box, chart):
    panel(canvas, box, "Топ-5 товаров по выручке", "Суммы продаж, ₽")
    if not chart["values"]:
        return empty(canvas, box)
    x, y, width, height = box
    maximum = max(chart["values"]) or 1
    for index, (name, value) in enumerate(zip(chart["labels"], chart["values"])):
        top = y + height - 46 - index * 30
        paragraph(canvas, x + 12, top, name, width - 24, 7, 8)
        canvas.setFillColor(colors.HexColor("#edf3ee"))
        canvas.roundRect(x + 12, top - 23, width - 90, 4, 2, fill=1, stroke=0)
        canvas.setFillColor(GREEN)
        bar_width = max(1, (width - 90) * value / maximum)
        canvas.roundRect(x + 12, top - 23, bar_width, 4, min(2, bar_width / 2), fill=1, stroke=0)
        text(canvas, x + width - 12, top - 23, money(value), 7, align="right")


def activity_chart(canvas, box, days):
    panel(canvas, box, "Календарь продаж", "До 49 последних дней периода · дата / число продаж")
    if not days:
        return empty(canvas, box)
    x, y, width, height = box
    cell_width = (width - 24) / 7
    rows = ceil(len(days) / 7)
    cell_height = min(30, (height - 78) / rows)
    for index, name in enumerate(("Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс")):
        text(canvas, x + 12 + (index + .5) * cell_width, y + height - 49, name, 7, MUTED, "center")
    for index, day in enumerate(days):
        if day is None:
            continue
        cell_x = x + 12 + index % 7 * cell_width
        cell_y = y + height - 55 - (index // 7 + 1) * cell_height
        canvas.setFillColor(LEVELS[day["level"]])
        canvas.roundRect(cell_x + 1, cell_y + 1, cell_width - 3, cell_height - 3, 3, fill=1, stroke=0)
        color = colors.white if day["level"] >= 3 else INK
        label = f'{day["date"]:%d.%m} / {day["count"]}'
        text(canvas, cell_x + cell_width / 2, cell_y + cell_height / 2 - 2, label, 6.5, color, "center")
    text(canvas, x + 12, y + 10, "Светлее - меньше продаж, темнее - больше", 6.5, MUTED)


def stock_table(canvas, box, rows):
    panel(canvas, box, "Контроль остатков", "10 товаров с наименьшим остатком · на текущий момент")
    x, y, width, height = box
    top = y + height - 49
    text(canvas, x + 12, top, "Товар", 7, MUTED)
    text(canvas, x + width - 100, top, "Остаток", 7, MUTED, "right")
    text(canvas, x + width - 12, top, "Статус", 7, MUTED, "right")
    if not rows:
        text(canvas, x + 12, top - 20, "Товаров нет.", 8, MUTED)
    for index, row in enumerate(rows):
        baseline = top - 15 - index * 13
        paragraph(canvas, x + 12, baseline + 7, row["name"], width - 188, 6.5, 6.5)
        text(canvas, x + width - 100, baseline, row["quantity"], 7, align="right")
        color = {"good": GREEN, "warning": colors.HexColor("#855b10"), "danger": colors.HexColor("#913c33")}[row["tone"]]
        text(canvas, x + width - 12, baseline, row["status"], 7, color, "right")
        canvas.setStrokeColor(BORDER)
        canvas.setLineWidth(.3)
        canvas.line(x + 12, baseline - 4, x + width - 12, baseline - 4)


def make_statistics_pdf(start=None, end=None, payment_method=None):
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
    text(canvas, width - 24, height - 35, timezone.localtime().strftime("Сформировано %d.%m.%Y %H:%M"), 7, MUTED, "right")
    content_width = width - 48
    metric_width = (content_width - 30) / 4
    metrics = data["metrics"]
    for index, (label, value) in enumerate((("Выручка", metrics["revenue"] + " ₽"),
            ("Продажи", metrics["orders"]), ("Средний чек", metrics["average"] + " ₽"),
            ("Количество проданного", metrics["quantity"]))):
        x = 24 + index * (metric_width + 10)
        canvas.setFillColor(GREEN if index == 0 else colors.white)
        canvas.setStrokeColor(GREEN if index == 0 else BORDER)
        canvas.roundRect(x, 459, metric_width, 54, 8, fill=1, stroke=1)
        text(canvas, x + 12, 496, label, 8, colors.HexColor("#c4dfd3") if index == 0 else MUTED)
        text(canvas, x + 12, 474, value, 17, colors.white if index == 0 else INK)
    revenue_chart(canvas, (24, 238, 340, 207), data["dashboard_charts"]["revenue"])
    payments_chart(canvas, (374, 238, 180, 207), data)
    products_chart(canvas, (564, 238, content_width - 540, 207), data["dashboard_charts"]["products"])
    activity_chart(canvas, (24, 30, 310, 196), data["heatmap"])
    stock_table(canvas, (344, 30, content_width - 320, 196), data["stock"])
    text(canvas, 24, 15, "Показатели продаж учитывают выбранные фильтры. Остатки рассчитаны по всем складским операциям.", 6.5, MUTED)
    text(canvas, width - 24, 15, "1 / 1", 6.5, MUTED, "right")
    canvas.showPage()
    canvas.save()
    return output.getvalue()
