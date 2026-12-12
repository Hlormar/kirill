# адреса страниц проекта
from django.contrib.auth.views import LoginView, LogoutView
from django.contrib.staticfiles.views import serve
from django.urls import path, re_path
from shop import table_views, views

urlpatterns = [
    path("login/", LoginView.as_view(template_name="shop/login.html", redirect_authenticated_user=True), name="login"),
    path("logout/", LogoutView.as_view(next_page="login"), name="logout"),
    path("", views.index, name="index"),
    path("dashboard/", views.dashboard, name="dashboard"),
    path("dashboard/export/", views.dashboard_export, name="dashboard_export"),
    path("preview/<str:kind>/", views.preview, name="preview"),
    path("reports/<str:kind>/", views.report, name="report"),
    path("tables/", table_views.table_index, name="table-index"),
    path("tables/<slug:slug>/", table_views.table_list, name="table-list"),
    path("tables/<slug:slug>/new/", table_views.table_form, name="table-add"),
    path("tables/<slug:slug>/<int:pk>/edit/", table_views.table_form, name="table-edit"),
    path("tables/<slug:slug>/<int:pk>/delete/", table_views.table_delete, name="table-delete"),
    path("table-lookup/<slug:slug>/", table_views.table_lookup, name="table-lookup"),
    re_path(r"^static/(?P<path>.+)$", serve, {"insecure": True}),
]
