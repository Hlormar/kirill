# начальная загрузка каталога
from django.core.management import BaseCommand
from catalog.bootstrap import prepare_database


class Command(BaseCommand):
    help = 'Запустить MongoDB и заполнить только пустой каталог.'

    def handle(self, *args, **options):
        db = prepare_database()
        self.stdout.write(f'Каталог готов: {db.artists.count_documents({})} исполнителей, {db.albums.count_documents({})} релизов.')
        db.client.close()
