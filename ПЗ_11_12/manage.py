# запуск и команды проекта
import os
import sys

from django.core.management import execute_from_command_line

if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "runserver" and os.getenv("SHOP_USE_EXTERNAL_DB") != "1":
        from local_database import ensure_running
        ensure_running()
    os.environ.setdefault("DJANGO_SETTINGS_MODULE", "store.settings")
    execute_from_command_line(sys.argv)
