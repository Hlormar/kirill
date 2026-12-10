# обработка ошибок базы
import logging
from django.shortcuts import render
from pymongo.errors import ServerSelectionTimeoutError


class DatabaseErrorMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        return self.get_response(request)

    def process_exception(self, request, exception):
        if isinstance(exception, ServerSelectionTimeoutError):
            logging.getLogger(__name__).error('MongoDB unavailable: %s', exception)
            return render(request, 'error.html', {'title': 'База данных недоступна',
                          'message': 'Запустите проект через run.ps1, чтобы включить MongoDB и приложение.'}, status=503)
