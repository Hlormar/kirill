# запуск сайта и базы
import os
from django.core.management import BaseCommand, call_command


class Command(BaseCommand):
    help = 'Запустить MongoDB и Django на локальном порту 8014.'

    def handle(self, *args, **options):
        call_command('runserver', '127.0.0.1:' + os.getenv('PORT', '8014'), use_reloader=False)
