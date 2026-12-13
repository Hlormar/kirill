# формы и проверки ввода
import re
from django import forms
from django.forms import BaseFormSet, formset_factory


def clean_list(value):
    return list(dict.fromkeys(item.strip() for item in value.split(',') if item.strip()))


class GenresMixin:
    def clean_genres(self):
        value = self.cleaned_data['genres']
        if not clean_list(value):
            raise forms.ValidationError('Укажите хотя бы один жанр.')
        return value


class TrackForm(forms.Form):
    title = forms.CharField(label='Название трека', max_length=160)
    duration = forms.CharField(label='Длительность', max_length=8, widget=forms.TextInput(attrs={'placeholder': '3:45'}))

    def clean_duration(self):
        value = self.cleaned_data['duration']
        if not re.fullmatch(r'\d{1,4}:[0-5]\d', value):
            raise forms.ValidationError('Введите длительность в формате 3:45.')
        minutes, seconds = map(int, value.split(':'))
        if minutes * 60 + seconds <= 0:
            raise forms.ValidationError('Длительность должна быть больше нуля.')
        return value


class RequiredTracks(BaseFormSet):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        for form in self.forms:
            form.empty_permitted = False


TrackFormSet = formset_factory(TrackForm, formset=RequiredTracks, extra=0, min_num=1, max_num=100,
                              validate_min=True, validate_max=True, absolute_max=100)


class AlbumForm(GenresMixin, forms.Form):
    version = forms.IntegerField(required=False, min_value=1, widget=forms.HiddenInput)
    title = forms.CharField(label='Название альбома', max_length=160)
    artist_id = forms.ChoiceField(label='Исполнитель')
    release_date = forms.DateField(label='Дата выпуска', input_formats=['%Y-%m-%d'],
                                   widget=forms.DateInput(format='%Y-%m-%d', attrs={'type': 'date'}))
    genres = forms.CharField(label='Жанры', max_length=250, widget=forms.TextInput(attrs={'placeholder': 'Один или несколько через запятую'}))
    label = forms.CharField(label='Лейбл', max_length=120)
    language = forms.CharField(label='Язык', max_length=80)
    notes = forms.CharField(label='Примечание к альбому', max_length=1000, required=False, widget=forms.Textarea)

    def __init__(self, *args, artist_choices=(), editing=False, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields['artist_id'].choices = artist_choices
        self.fields['version'].required = editing

    def clean_release_date(self):
        value = self.cleaned_data['release_date']
        if not 1800 <= value.year <= 2100:
            raise forms.ValidationError('Год должен быть в диапазоне 1800–2100.')
        return value


class ArtistForm(GenresMixin, forms.Form):
    version = forms.IntegerField(required=False, min_value=1, widget=forms.HiddenInput)
    name = forms.CharField(label='Имя или название', max_length=160)
    aliases = forms.CharField(label='Другие псевдонимы через запятую', max_length=500, required=False)
    kind = forms.ChoiceField(label='Тип', choices=[('group', 'Группа'), ('solo', 'Сольный исполнитель')], initial='solo')
    country = forms.CharField(label='Страна', max_length=80)
    start_year = forms.IntegerField(label='Год начала деятельности', min_value=1800, max_value=2100)
    genres = forms.CharField(label='Жанры', max_length=250, widget=forms.TextInput(attrs={'placeholder': 'Один или несколько через запятую'}))
    members = forms.CharField(label='Участники — по одному на строке', max_length=3000, required=False, widget=forms.Textarea)
    bio = forms.CharField(label='Описание', max_length=3000, required=False, widget=forms.Textarea)

    def __init__(self, *args, editing=False, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields['version'].required = editing


class DeleteForm(forms.Form):
    version = forms.IntegerField(min_value=1, widget=forms.HiddenInput)


class FilterForm(forms.Form):
    sort = forms.CharField(required=False, widget=forms.HiddenInput)
    q = forms.CharField(label='Поиск', max_length=160, required=False)
    genre = forms.CharField(label='Жанр', max_length=80, required=False)
    country = forms.CharField(label='Страна', max_length=80, required=False)
    year_from = forms.IntegerField(label='Год с', min_value=1800, max_value=2100, required=False)
    year_to = forms.IntegerField(label='Год по', min_value=1800, max_value=2100, required=False)
    artist_id = forms.ChoiceField(label='Исполнитель', choices=[('', 'Все исполнители')], required=False)
    document_type = forms.ChoiceField(label='Тип документов', choices=[('albums', 'Альбомы'), ('artists', 'Исполнители')])

    def __init__(self, data=None, *, artist_choices=(), **kwargs):
        data = data.copy() if data is not None else {}
        if 'document_type' not in data:
            data['document_type'] = 'albums'
        super().__init__(data=data, **kwargs)
        self.fields['artist_id'].choices = [('', 'Все исполнители'), *artist_choices]

    def clean(self):
        values = super().clean()
        if values.get('year_from') and values.get('year_to') and values['year_from'] > values['year_to']:
            self.add_error('year_to', 'Конечный год должен быть не раньше начального.')
        return values
