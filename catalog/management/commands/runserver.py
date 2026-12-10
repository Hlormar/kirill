# запуск сервера с mongodb
from django.contrib.staticfiles.management.commands.runserver import Command as RunserverCommand
from catalog.bootstrap import prepare_database


class Command(RunserverCommand):
    default_port = '8014'

    def handle(self, *args, **options):
        db = prepare_database()
        db.client.close()
        # This command serves the local teaching project and its bundled covers.
        options['insecure_serving'] = True
        return super().handle(*args, **options)
