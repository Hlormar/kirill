# основные адреса страниц
from django.urls import include, path

urlpatterns = [path('', include('catalog.urls'))]
handler404 = 'catalog.views.not_found'
handler400 = 'catalog.views.bad_request'
handler500 = 'catalog.views.server_error'
