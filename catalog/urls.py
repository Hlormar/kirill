# адреса страниц каталога
from django.urls import path
from . import views

urlpatterns = [
    path('', views.showcase, name='showcase'),
    path('albums', views.albums, name='albums'),
    path('artists', views.artists, name='artists'),
    path('albums/new', views.album_edit, name='album_new'),
    path('albums/<str:identifier>/edit', views.album_edit, name='album_edit'),
    path('albums/<str:identifier>', views.album_detail, name='album_detail'),
    path('artists/new', views.artist_edit, name='artist_new'),
    path('artists/<str:identifier>/edit', views.artist_edit, name='artist_edit'),
    path('<str:kind>/<str:identifier>/delete', views.delete, name='delete'),
    path('reports', views.reports, name='reports'),
]
