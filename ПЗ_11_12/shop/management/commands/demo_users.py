import os

from django.contrib.auth.models import Group, Permission, User
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction


class Command(BaseCommand):
    help = "Создаёт демонстрационные группы и учётные записи."

    @transaction.atomic
    def handle(self, *args, **options):
        for login, group_name, actions in (
            ("lab_admin", "Администраторы магазина", ("view", "add", "change", "delete")),
            ("lab_reader", "Пользователи магазина", ("view",)),
        ):
            password = os.environ.get(login.upper() + "_PASSWORD")
            if not password:
                raise CommandError("Задайте LAB_ADMIN_PASSWORD и LAB_READER_PASSWORD.")
            group, _ = Group.objects.get_or_create(name=group_name)
            codenames = Permission.objects.filter(content_type__app_label="shop")
            group.permissions.set([p for p in codenames if p.codename.split("_", 1)[0] in actions])
            user, _ = User.objects.get_or_create(username=login)
            user.is_staff = True
            user.is_active = True
            user.is_superuser = False
            user.set_password(password)
            user.save()
            user.user_permissions.clear()
            user.groups.set([group])
        self.stdout.write(self.style.SUCCESS("Созданы lab_admin и lab_reader."))
