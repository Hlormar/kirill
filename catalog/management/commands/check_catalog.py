# проверка данных и обложек
from django.core.management import BaseCommand
from catalog.bootstrap import start_database, check_catalog


class Command(BaseCommand):
    help = 'Проверить связи MongoDB, счётчики альбомов и наличие обложек.'

    def handle(self, *args, **options):
        db = start_database()
        self.stdout.write(check_catalog(db))
        db.client.close()
