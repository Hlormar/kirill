# настройки проекта и базы
import json
import os
import secrets
from pathlib import Path

from local_database import read_config, password

BASE_DIR = Path(__file__).resolve().parent.parent
RUNTIME_DIR = BASE_DIR / '.runtime'

LOCAL_SETTINGS_FILE = BASE_DIR / 'local_settings.json'
LOCAL_SETTINGS_KEYS = ('SHOP_USE_EXTERNAL_DB', 'PGHOST', 'PGPORT', 'PGDATABASE', 'PGUSER', 'PGPASSWORD')
if LOCAL_SETTINGS_FILE.is_file():
    local_settings = json.loads(LOCAL_SETTINGS_FILE.read_text(encoding='utf-8'))
    for key in LOCAL_SETTINGS_KEYS:
        if key in local_settings and not os.environ.get(key):
            os.environ[key] = str(local_settings[key])
RUNTIME_DIR.mkdir(exist_ok=True)
secret_file = RUNTIME_DIR / 'django-secret'
if not secret_file.exists():
    try:
        with secret_file.open('x', encoding='ascii') as stream:
            stream.write(secrets.token_urlsafe(48))
    except FileExistsError:
        pass

SECRET_KEY = os.environ.get("SHOP_SECRET_KEY") or secret_file.read_text(encoding='ascii')
DEBUG = False
ALLOWED_HOSTS = ["127.0.0.1", "localhost", "testserver"]
ROOT_URLCONF = "store.urls"

INSTALLED_APPS = [
    "django.contrib.auth", "django.contrib.contenttypes",
    "django.contrib.sessions", "django.contrib.messages", "django.contrib.staticfiles", "shop",
]
MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]
TEMPLATES = [{
    "BACKEND": "django.template.backends.django.DjangoTemplates",
    "DIRS": [BASE_DIR / "templates"],
    "APP_DIRS": True,
    "OPTIONS": {"context_processors": [
        "django.template.context_processors.request",
        "django.contrib.auth.context_processors.auth",
        "django.contrib.messages.context_processors.messages",
    ]},
}]
DATABASES = {"default": {
    "ENGINE": "django.db.backends.postgresql",
    "NAME": os.getenv("PGDATABASE", "stroitelny_magazin_11_12"),
    "USER": os.getenv("PGUSER", "shop_lab"),
    "PASSWORD": os.getenv("PGPASSWORD", ""),
    "HOST": os.getenv("PGHOST", "127.0.0.1"),
    "PORT": os.getenv("PGPORT", "55432"),
}}
local_database = read_config()
if local_database and os.environ.get('SHOP_USE_EXTERNAL_DB') != '1':
    DATABASES['default'].update({
        'NAME': local_database['database'], 'USER': local_database['user'], 'PASSWORD': password(),
        'HOST': local_database['host'], 'PORT': str(local_database['port']),
    })
LANGUAGE_CODE = "ru"
TIME_ZONE = "Asia/Yekaterinburg"
USE_TZ = True
STATIC_URL = "/static/"
LOGIN_URL = "/login/"
LOGIN_REDIRECT_URL = "/"
LOGOUT_REDIRECT_URL = "/login/"
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"
