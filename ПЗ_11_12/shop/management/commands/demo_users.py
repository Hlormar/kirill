# создание пользователей и прав
import os

from django.contrib.auth.models import Group, Permission, User
from django.core.management.base import BaseCommand
from django.db import transaction


DEMO_PASSWORDS = {
    "lab_admin": "2735e683c08245d0",
    "lab_reader": "08272fd5f66d4c52",
}


class Command(BaseCommand):
    help = "Создаёт демонстрационные группы и учётные записи."

    @transaction.atomic
    def handle(self, *args, **options):
        for login, group_name, actions in (
            ("lab_admin", "Администраторы магазина", ("view", "add", "change", "delete")),
            ("lab_reader", "Пользователи магазина", ("view",)),
        ):
            password = os.environ.get(login.upper() + "_PASSWORD") or DEMO_PASSWORDS[login]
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
