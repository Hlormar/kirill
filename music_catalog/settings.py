# настройки проекта
import os
import secrets
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
RUNTIME_DIR = BASE_DIR / '.runtime'
RUNTIME_DIR.mkdir(exist_ok=True)
secret_file = RUNTIME_DIR / 'secret.key'
if not secret_file.exists():
    try:
        with secret_file.open('x', encoding='ascii') as stream:
            stream.write(secrets.token_hex(32))
    except FileExistsError:
        pass
SECRET_KEY = os.getenv('SECRET_KEY') or secret_file.read_text(encoding='ascii')
DEBUG = False
ALLOWED_HOSTS = ['127.0.0.1', 'localhost', '[::1]']
INSTALLED_APPS = ['catalog', 'django.contrib.messages', 'django.contrib.staticfiles']
MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
    'catalog.middleware.DatabaseErrorMiddleware',
]
ROOT_URLCONF = 'music_catalog.urls'
TEMPLATES = [{
    'BACKEND': 'django.template.backends.django.DjangoTemplates',
    'DIRS': [BASE_DIR / 'templates'],
    'APP_DIRS': True,
    'OPTIONS': {'context_processors': [
        'django.template.context_processors.request',
        'django.contrib.messages.context_processors.messages',
    ]},
}]
WSGI_APPLICATION = 'music_catalog.wsgi.application'
ASGI_APPLICATION = 'music_catalog.asgi.application'
# Documents are stored in MongoDB through PyMongo; no relational database is used.
DATABASES = {'default': {'ENGINE': 'django.db.backends.dummy'}}
MESSAGE_STORAGE = 'django.contrib.messages.storage.cookie.CookieStorage'
LANGUAGE_CODE = 'ru-ru'
TIME_ZONE = 'Asia/Yekaterinburg'
USE_I18N = True
USE_TZ = True
STATIC_URL = '/static/'
STATICFILES_DIRS = [BASE_DIR / 'static']
STATIC_ROOT = RUNTIME_DIR / 'staticfiles'
CSRF_FAILURE_VIEW = 'catalog.views.csrf_failure'
CSRF_COOKIE_SAMESITE = 'Lax'
DATA_UPLOAD_MAX_MEMORY_SIZE = 256 * 1024
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'
