# адреса страниц проекта
from django.contrib import admin
from django.urls import path, re_path
from django.contrib.staticfiles.views import serve
from shop import views

admin.site.site_header = "Строительный магазин"
admin.site.site_title = "Строительный магазин"
admin.site.index_title = "Таблицы и управление"
admin.site.site_url = "/"

urlpatterns = [
    path("", views.index, name="index"),
    path("dashboard/", views.dashboard, name="dashboard"),
    path("dashboard/export/", views.dashboard_export, name="dashboard_export"),
    path("preview/<str:kind>/", views.preview, name="preview"),
    path("reports/<str:kind>/", views.report, name="report"),
    path("admin/", admin.site.urls),
    # Статические файлы для демонстрации на локальном сервере.
    re_path(r"^static/(?P<path>.+)$", serve, {"insecure": True}),
]
