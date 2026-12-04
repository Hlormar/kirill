# формы таблиц и фильтры
from django.contrib import admin

from . import models


class TableAdmin(admin.ModelAdmin):
    list_per_page = 25
    empty_value_display = "—"

    def get_list_display(self, request):
        # У каждой таблицы показываем первичный ключ и предметные поля.
        return tuple(field.name for field in self.model._meta.fields)


@admin.register(models.Product)
class ProductAdmin(TableAdmin):
    search_fields = ("name", "category__name")
    list_filter = ("category",)


@admin.register(models.Sale)
class SaleAdmin(TableAdmin):
    search_fields = ("=sale_id", "employee__surname")
    list_filter = ("payment_method", "sale_date")


@admin.register(models.Supply)
class SupplyAdmin(TableAdmin):
    search_fields = ("=supply_id", "supplier__name")
    list_filter = ("supply_date", "supplier")


@admin.register(models.ReturnDoc)
class ReturnAdmin(TableAdmin):
    search_fields = ("=return_id", "=sale__sale_id")
    list_filter = ("return_date",)


@admin.register(models.WriteOff)
class WriteOffAdmin(TableAdmin):
    search_fields = ("reason", "employee__surname")
    list_filter = ("write_off_date",)


@admin.register(models.Employee)
class EmployeeAdmin(TableAdmin):
    search_fields = ("surname", "first_name")
    list_filter = ("position", "hire_date")


@admin.register(models.Supplier)
class SupplierAdmin(TableAdmin):
    search_fields = ("name", "email")


for model in (models.ProductCategory, models.PositionRef, models.SaleProduct,
              models.SupplyProduct, models.ReturnProduct, models.WriteOffProduct):
    admin.site.register(model, TableAdmin)
