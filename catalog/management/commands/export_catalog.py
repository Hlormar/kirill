# экспорт документов каталога
from pathlib import Path
from bson import json_util
from django.core.management import BaseCommand
from catalog.bootstrap import start_database


class Command(BaseCommand):
    help = 'Экспортировать исполнителей и альбомы из MongoDB в Extended JSON.'

    def add_arguments(self, parser):
        parser.add_argument('--file', default='data/my_catalog.json')

    def handle(self, *args, **options):
        db = start_database()
        data = {'artists': list(db.artists.find().sort('_id', 1)), 'albums': list(db.albums.find().sort('_id', 1))}
        output = Path(options['file'])
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(json_util.dumps(data, ensure_ascii=False, indent=2), encoding='utf-8')
        self.stdout.write(f'Экспортировано в {output.resolve()}')
        db.client.close()
