# таблицы связи и проверки
from decimal import Decimal

from django.core.exceptions import ValidationError
from django.core.validators import MinValueValidator, RegexValidator
from django.db import models

from .validators import validate_operation_day, validate_person_name, validate_phone, validate_text


class Employee(models.Model):
    employee_id = models.AutoField(primary_key=True, verbose_name="№")
    position = models.ForeignKey('PositionRef', models.PROTECT, verbose_name="Должность")
    surname = models.CharField(max_length=80, verbose_name="Фамилия", validators=[validate_person_name])
    first_name = models.CharField(max_length=80, verbose_name="Имя", validators=[validate_person_name])
    patronymic = models.CharField(max_length=80, blank=True, null=True, verbose_name="Отчество", validators=[validate_person_name])
    inn = models.CharField(unique=True, max_length=12, blank=True, null=True, verbose_name="ИНН", validators=[RegexValidator(r"\A[0-9]{12}\Z", "ИНН сотрудника должен содержать 12 цифр.")])
    phone = models.CharField(max_length=30, blank=True, null=True, verbose_name="Телефон", validators=[validate_phone])
    hire_date = models.DateField(verbose_name="Дата приёма")
    dismissal_date = models.DateField(blank=True, null=True, verbose_name="Дата увольнения")

    def __str__(self):
        return f"{self.surname} {self.first_name}"

    def clean(self):
        if self.dismissal_date and self.hire_date and self.dismissal_date < self.hire_date:
            raise ValidationError({"dismissal_date": "Дата увольнения предшествует дате приёма."})
        if not self.pk or not self.hire_date:
            return
        # Кадровые даты должны охватывать все документы сотрудника.
        errors = {}
        for records, field in ((self.sale_set, "sale_date"), (self.returndoc_set, "return_date"),
                               (self.writeoff_set, "write_off_date")):
            dates = records.aggregate(first=models.Min(field), last=models.Max(field))
            if dates["first"] and self.hire_date > dates["first"]:
                errors["hire_date"] = "У сотрудника уже есть операции до этой даты."
            if self.dismissal_date and dates["last"] and self.dismissal_date < dates["last"]:
                errors["dismissal_date"] = "У сотрудника уже есть операции после этой даты."
        if errors:
            raise ValidationError(errors)

    def check_operation_date(self, field, day):
        if day and day < self.hire_date:
            raise ValidationError({field: f"Сотрудник принят на работу {self.hire_date:%d.%m.%Y}. Выберите более позднюю дату или другого сотрудника."})
        if day and self.dismissal_date and day > self.dismissal_date:
            raise ValidationError({field: f"Сотрудник уволен {self.dismissal_date:%d.%m.%Y}. Выберите более раннюю дату или другого сотрудника."})

    class Meta:
        verbose_name = 'Сотрудник'
        verbose_name_plural = 'Сотрудники'
        ordering = ['pk']
        managed = False
        db_table = 'employee'


class PositionRef(models.Model):
    position_id = models.AutoField(primary_key=True, verbose_name="№")
    name = models.CharField(unique=True, max_length=80, verbose_name="Наименование", validators=[validate_text])
    salary = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Оклад", validators=[MinValueValidator(Decimal("0.01"))])

    def __str__(self):
        return self.name

    class Meta:
        verbose_name = 'Должность'
        verbose_name_plural = 'Должности'
        ordering = ['pk']
        managed = False
        db_table = 'position_ref'


class Product(models.Model):
    product_id = models.AutoField(primary_key=True, verbose_name="№")
    category = models.ForeignKey('ProductCategory', models.PROTECT, verbose_name="Категория")
    name = models.CharField(max_length=160, verbose_name="Наименование", validators=[validate_text])
    price = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Цена", validators=[MinValueValidator(Decimal("0"))])

    def __str__(self):
        return self.name

    class Meta:
        verbose_name = 'Товар'
        verbose_name_plural = 'Товары'
        ordering = ['pk']
        managed = False
        db_table = 'product'
        unique_together = (('category', 'name'),)


class ProductCategory(models.Model):
    category_id = models.AutoField(primary_key=True, verbose_name="№")
    name = models.CharField(unique=True, max_length=100, verbose_name="Наименование", validators=[validate_text])

    def __str__(self):
        return self.name

    class Meta:
        verbose_name = 'Категория'
        verbose_name_plural = 'Категории'
        ordering = ['pk']
        managed = False
        db_table = 'product_category'


class ReturnDoc(models.Model):
    return_id = models.AutoField(primary_key=True, verbose_name="№")
    sale = models.ForeignKey('Sale', models.PROTECT, verbose_name="Продажа")
    employee = models.ForeignKey(Employee, models.PROTECT, verbose_name="Сотрудник")
    return_date = models.DateField(verbose_name="Дата возврата", validators=[validate_operation_day])

    def __str__(self):
        return f"Возврат №{self.pk} от {self.return_date:%d.%m.%Y}"

    def clean(self):
        if self.employee_id:
            self.employee.check_operation_date("return_date", self.return_date)
        if self.sale_id and self.return_date and self.return_date < self.sale.sale_date:
            raise ValidationError({"return_date": "Возврат не может быть раньше продажи."})
        if self.pk and self.returnproduct_set.exists() and ReturnDoc.objects.filter(
                pk=self.pk).exclude(sale_id=self.sale_id).exists():
            raise ValidationError({"sale": "Сначала удалите товарные строки этого возврата."})

    class Meta:
        verbose_name = 'Возврат'
        verbose_name_plural = 'Возвраты'
        ordering = ['pk']
        managed = False
        db_table = 'return_doc'


class ReturnProduct(models.Model):
    record_id = models.AutoField(primary_key=True, verbose_name="№")
    return_field = models.ForeignKey(ReturnDoc, models.PROTECT, db_column='return_id', verbose_name="Возврат")
    product = models.ForeignKey(Product, models.PROTECT, verbose_name="Товар")
    quantity = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Количество", validators=[MinValueValidator(Decimal("0.01"))])
    unit_price = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Цена за единицу", validators=[MinValueValidator(Decimal("0"))])

    def __str__(self):
        return f"{self.return_field} · {self.product}"

    def clean(self):
        if not self.return_field_id or not self.product_id:
            return
        sale_id = self.return_field.sale_id
        line = SaleProduct.objects.filter(sale_id=sale_id, product_id=self.product_id).first()
        if line is None:
            raise ValidationError({"product": "Этого товара нет в выбранной продаже."})
        returned = returned_quantity(sale_id, self.product_id, exclude=self.pk)
        available = line.quantity - returned
        errors = {}
        if self.quantity is not None and self.quantity > available:
            errors["quantity"] = f"Доступно к возврату: {available:.2f}."
        if self.unit_price is not None and self.unit_price > line.unit_price:
            errors["unit_price"] = f"Цена возврата не может превышать цену в чеке ({line.unit_price:.2f} ₽)."
        if errors:
            raise ValidationError(errors)

    class Meta:
        verbose_name = 'Строка возврата'
        verbose_name_plural = 'Строки возвратов'
        ordering = ['pk']
        managed = False
        db_table = 'return_product'
        unique_together = (('return_field', 'product'),)


def returned_quantity(sale_id, product_id, exclude=None):
    rows = ReturnProduct.objects.filter(return_field__sale_id=sale_id, product_id=product_id)
    if exclude is not None:
        rows = rows.exclude(pk=exclude)
    return rows.aggregate(total=models.Sum("quantity", default=0))["total"]


class Sale(models.Model):
    sale_id = models.AutoField(primary_key=True, verbose_name="№")
    employee = models.ForeignKey(Employee, models.PROTECT, verbose_name="Сотрудник")
    sale_date = models.DateField(verbose_name="Дата продажи", validators=[validate_operation_day])
    payment_method = models.CharField(max_length=20, verbose_name="Способ оплаты", choices=[("наличные", "Наличные"), ("безналичные", "Безналичные")])
    masked_card = models.CharField(max_length=25, blank=True, null=True, verbose_name="Маска карты", validators=[RegexValidator(r"^\*{4} \*{4} \*{4} [0-9]{4}$", "Формат маски: **** **** **** 1234.")])

    def __str__(self):
        return f"Продажа №{self.pk} от {self.sale_date:%d.%m.%Y}"

    def clean(self):
        if self.employee_id:
            self.employee.check_operation_date("sale_date", self.sale_date)
        if self.pk and self.sale_date and self.returndoc_set.filter(return_date__lt=self.sale_date).exists():
            raise ValidationError({"sale_date": "Продажа не может быть позже оформленного возврата."})
        if self.payment_method == "безналичные" and not self.masked_card:
            raise ValidationError({"masked_card": "Укажите маску карты для безналичной оплаты."})
        if self.payment_method == "наличные" and self.masked_card:
            raise ValidationError({"masked_card": "Для наличной оплаты оставьте поле пустым."})

    class Meta:
        verbose_name = 'Продажа'
        verbose_name_plural = 'Продажи'
        ordering = ['pk']
        managed = False
        db_table = 'sale'


class SaleProduct(models.Model):
    record_id = models.AutoField(primary_key=True, verbose_name="№")
    sale = models.ForeignKey(Sale, models.PROTECT, verbose_name="Продажа")
    product = models.ForeignKey(Product, models.PROTECT, verbose_name="Товар")
    quantity = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Количество", validators=[MinValueValidator(Decimal("0.01"))])
    unit_price = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Цена за единицу", validators=[MinValueValidator(Decimal("0"))])

    def __str__(self):
        return f"{self.sale} · {self.product}"

    def clean(self):
        if not self.pk:
            return
        original = SaleProduct.objects.filter(pk=self.pk).first()
        if not original:
            return
        returned = returned_quantity(original.sale_id, original.product_id)
        if returned and (original.sale_id, original.product_id) != (self.sale_id, self.product_id):
            raise ValidationError("По этой строке уже есть возвраты. Нельзя менять продажу или товар.")
        if returned and self.unit_price is not None and ReturnProduct.objects.filter(
            return_field__sale_id=self.sale_id, product_id=self.product_id, unit_price__gt=self.unit_price
        ).exists():
            raise ValidationError({"unit_price": "Цена ниже суммы за единицу в уже оформленном возврате."})
        if self.quantity is not None and self.quantity < returned:
            raise ValidationError({"quantity": f"Уже возвращено: {returned:.2f}."})

    class Meta:
        verbose_name = 'Строка продажи'
        verbose_name_plural = 'Строки продаж'
        ordering = ['pk']
        managed = False
        db_table = 'sale_product'
        unique_together = (('sale', 'product'),)


class Supplier(models.Model):
    supplier_id = models.AutoField(primary_key=True, verbose_name="№")
    name = models.CharField(unique=True, max_length=120, verbose_name="Наименование", validators=[validate_text])
    email = models.EmailField(unique=True, max_length=160, verbose_name="Электронная почта")

    def __str__(self):
        return self.name

    def clean(self):
        if self.email and Supplier.objects.filter(email__iexact=self.email).exclude(pk=self.pk).exists():
            raise ValidationError({"email": "Этот адрес уже указан у другого поставщика."})

    class Meta:
        verbose_name = 'Поставщик'
        verbose_name_plural = 'Поставщики'
        ordering = ['pk']
        managed = False
        db_table = 'supplier'


class Supply(models.Model):
    supply_id = models.AutoField(primary_key=True, verbose_name="№")
    supplier = models.ForeignKey(Supplier, models.PROTECT, verbose_name="Поставщик")
    supply_date = models.DateField(verbose_name="Дата поставки", validators=[validate_operation_day])

    def __str__(self):
        return f"Поставка №{self.pk} от {self.supply_date:%d.%m.%Y}"

    def clean(self):
        if self.pk and self.supply_date and self.supplyproduct_set.filter(expiration_date__lt=self.supply_date).exists():
            raise ValidationError({"supply_date": "Дата поставки позже срока годности одного из товаров."})

    class Meta:
        verbose_name = 'Поставка'
        verbose_name_plural = 'Поставки'
        ordering = ['pk']
        managed = False
        db_table = 'supply'


class SupplyProduct(models.Model):
    record_id = models.AutoField(primary_key=True, verbose_name="№")
    supply = models.ForeignKey(Supply, models.PROTECT, verbose_name="Поставка")
    product = models.ForeignKey(Product, models.PROTECT, verbose_name="Товар")
    quantity = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Количество", validators=[MinValueValidator(Decimal("0.01"))])
    expiration_date = models.DateField(blank=True, null=True, verbose_name="Срок годности")
    supplier_price = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Закупочная цена", validators=[MinValueValidator(Decimal("0"))])

    def __str__(self):
        return f"{self.supply} · {self.product}"

    def clean(self):
        if self.supply_id and self.expiration_date and self.expiration_date < self.supply.supply_date:
            raise ValidationError({"expiration_date": "Срок годности истёк до даты поставки."})

    class Meta:
        verbose_name = 'Строка поставки'
        verbose_name_plural = 'Строки поставок'
        ordering = ['pk']
        managed = False
        db_table = 'supply_product'


class WriteOff(models.Model):
    write_off_id = models.AutoField(primary_key=True, verbose_name="№")
    employee = models.ForeignKey(Employee, models.PROTECT, verbose_name="Сотрудник")
    reason = models.CharField(max_length=200, verbose_name="Причина", validators=[validate_text])
    write_off_date = models.DateField(verbose_name="Дата списания", validators=[validate_operation_day])

    def __str__(self):
        return f"Списание №{self.pk} от {self.write_off_date:%d.%m.%Y}"

    def clean(self):
        if self.employee_id:
            self.employee.check_operation_date("write_off_date", self.write_off_date)

    class Meta:
        verbose_name = 'Списание'
        verbose_name_plural = 'Списания'
        ordering = ['pk']
        managed = False
        db_table = 'write_off'


class WriteOffProduct(models.Model):
    record_id = models.AutoField(primary_key=True, verbose_name="№")
    write_off = models.ForeignKey(WriteOff, models.PROTECT, verbose_name="Списание")
    product = models.ForeignKey(Product, models.PROTECT, verbose_name="Товар")
    quantity = models.DecimalField(max_digits=12, decimal_places=2, verbose_name="Количество", validators=[MinValueValidator(Decimal("0.01"))])

    def __str__(self):
        return f"{self.write_off} · {self.product}"

    class Meta:
        verbose_name = 'Строка списания'
        verbose_name_plural = 'Строки списаний'
        ordering = ['pk']
        managed = False
        db_table = 'write_off_product'
        unique_together = (('write_off', 'product'),)
