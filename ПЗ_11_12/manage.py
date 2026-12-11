# запуск и команды проекта
import json
import os
import sys
from pathlib import Path

from django.core.management import execute_from_command_line

SETTINGS_KEYS = ('SHOP_USE_EXTERNAL_DB', 'PGHOST', 'PGPORT', 'PGDATABASE', 'PGUSER', 'PGPASSWORD')
settings_file = Path(__file__).resolve().parent / 'local_settings.json'
if settings_file.is_file():
    settings_values = json.loads(settings_file.read_text(encoding='utf-8'))
    for key in SETTINGS_KEYS:
        if key in settings_values and not os.environ.get(key):
            os.environ[key] = str(settings_values[key])

if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "runserver" and os.getenv("SHOP_USE_EXTERNAL_DB") != "1":
        from local_database import ensure_running
        ensure_running()
    os.environ.setdefault("DJANGO_SETTINGS_MODULE", "store.settings")
    execute_from_command_line(sys.argv)
