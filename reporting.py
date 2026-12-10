# формирование отчётов pdf
from html import escape
from io import BytesIO
from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import LongTable, Paragraph, SimpleDocTemplate, Spacer, TableStyle

from catalog.formatting import duration

FONT = Path(__file__).parent / 'static/fonts/DejaVuSans.ttf'
pdfmetrics.registerFont(TTFont('Catalog', str(FONT)))


def make_pdf(kind, documents, form):
    title = 'Музыкальные альбомы' if kind == 'albums' else 'Исполнители'
    body = ParagraphStyle('body', fontName='Catalog', fontSize=9, leading=13)
    heading = ParagraphStyle('heading', fontName='Catalog', fontSize=22, leading=28)
    filters = []
    for field in (form['q'], form['genre'], form['year_from'], form['year_to']):
        if form.cleaned_data.get(field.name):
            filters.append(f'{field.label}: {form.cleaned_data[field.name]}')
    if kind == 'artists' and form.cleaned_data.get('country'):
        filters.append('Страна: ' + form.cleaned_data['country'])
    if kind == 'albums' and form.cleaned_data.get('artist_id'):
        filters.append('Исполнитель: ' + dict(form.fields['artist_id'].choices)[form.cleaned_data.get('artist_id')])
    records = []
    if kind == 'albums':
        headers = ['Альбом', 'Исполнитель', 'Дата выпуска', 'Жанры', 'Треков', 'Мин:сек']
        widths = [170, 150, 88, 140, 56, 70]
        for album in documents:
            records.append([album['title'], album['artist']['name'], album['release']['date'].strftime('%d.%m.%Y'),
                            ', '.join(album['genres']), str(album['track_count']), duration(album['duration_seconds'])])
    else:
        headers = ['Исполнитель', 'Страна', 'Тип', 'Начало', 'Жанры', 'Альбомов']
        widths = [180, 100, 90, 70, 164, 70]
        for artist in documents:
            records.append([artist['name'], artist['country'], 'Группа' if artist['kind'] == 'group' else 'Соло',
                            str(artist['start_year']), ', '.join(artist['genres']), str(artist['album_count'])])
    data = [[Paragraph(escape(str(value)), body) for value in row] for row in [headers, *records]]
    table = LongTable(data, colWidths=widths, repeatRows=1)
    table.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), colors.HexColor('#ece9e2')),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [colors.white, colors.HexColor('#f7f6f2')]),
        ('LINEBELOW', (0, 0), (-1, 0), 1, colors.HexColor('#8a887e')),
        ('VALIGN', (0, 0), (-1, -1), 'TOP'),
        ('TOPPADDING', (0, 0), (-1, -1), 8), ('BOTTOMPADDING', (0, 0), (-1, -1), 8),
    ]))
    output = BytesIO()
    doc = SimpleDocTemplate(output, pagesize=landscape(A4), leftMargin=34, rightMargin=34,
                            topMargin=32, bottomMargin=35, title=title)

    def footer(canvas, document):
        canvas.setFont('Catalog', 9)
        canvas.drawRightString(document.pagesize[0] - 34, 20, str(document.page))

    story = [Paragraph(title, heading), Spacer(1, 10),
             Paragraph(escape('; '.join(filters) if filters else 'Все документы'), body),
             Paragraph(f'Найдено документов: {len(documents)}', body)]
    if kind == 'albums':
        story.append(Paragraph('Количество треков и длительность рассчитаны по записям в каталоге. '
                               'Некоторые трек-листы приведены частично; подробности — в карточках альбомов.', body))
    doc.build([*story, Spacer(1, 14), table],
              onFirstPage=footer, onLaterPages=footer)
    return output.getvalue()
