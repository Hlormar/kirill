import csv
import hashlib
import hmac
import os
import secrets
import threading
from datetime import datetime
from pathlib import Path

import psycopg
from psycopg import sql
from flask import Flask, abort, flash, redirect, render_template, request, send_from_directory, session, url_for
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv("SECRET_KEY", "local-development-key-change-me")
app.config["DATABASE_URL"] = os.getenv("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/stroitelny_magazin")
REPORT_DIR = Path(__file__).parent / "reports"
REPORT_DIR.mkdir(exist_ok=True)

TABLES = {
    "supplier": ("Поставщики", "supplier_id"),
    "product_category": ("Категории товаров", "category_id"),
    "position_ref": ("Должности", "position_id"),
    "product": ("Товары", "product_id"),
    "employee": ("Сотрудники", "employee_id"),
    "supply": ("Поставки", "supply_id"),
    "supply_product": ("Состав поставок", "record_id"),
    "sale": ("Продажи", "sale_id"),
    "sale_product": ("Состав продаж", "record_id"),
    "return_doc": ("Возвраты", "return_id"),
    "return_product": ("Состав возвратов", "record_id"),
    "write_off": ("Списания", "write_off_id"),
    "write_off_product": ("Состав списаний", "record_id"),
}

def db():
    return psycopg.connect(app.config["DATABASE_URL"], row_factory=psycopg.rows.dict_row)

def make_hash(password, salt=None):
    salt = salt or secrets.token_hex(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), 240000).hex()
    return f"{salt}${digest}"

def check_hash(password, saved):
    salt, digest = saved.split("$", 1)
    return hmac.compare_digest(make_hash(password, salt).split("$", 1)[1], digest)

def current_user():
    return session.get("user")

def admin_required():
    if not current_user():
        return redirect(url_for("login"))
    if current_user()["role"] != "admin":
        abort(403)

@app.context_processor
def shared_values():
    return {"tables": TABLES, "user": current_user()}

@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        with db() as conn:
            user = conn.execute("SELECT username, password_hash, role FROM app_user WHERE username=%s AND is_active", (request.form.get("username", ""),)).fetchone()
        if user and check_hash(request.form.get("password", ""), user["password_hash"]):
            session["user"] = {"username": user["username"], "role": user["role"]}
            return redirect(url_for("index"))
        flash("Неверный логин или пароль", "error")
    return render_template("login.html")

@app.route("/logout", methods=["POST"])
def logout():
    session.clear()
    return redirect(url_for("login"))

@app.route("/")
def index():
    if not current_user():
        return redirect(url_for("login"))
    return render_template("dashboard.html")

@app.route("/data/<table>")
def data(table):
    if not current_user():
        return redirect(url_for("login"))
    if table not in TABLES:
        abort(404)
    name, pk = TABLES[table]
    columns = get_columns(table)
    filters = {c: request.args.get(c, "").strip() for c in columns if request.args.get(c, "").strip()}
    where = sql.SQL(" AND ").join(sql.SQL("CAST({} AS TEXT) ILIKE %s").format(sql.Identifier(c)) for c in filters)
    query = sql.SQL("SELECT * FROM {}{}").format(sql.Identifier(table), sql.SQL(" WHERE ") + where if filters else sql.SQL(""))
    query += sql.SQL(" ORDER BY {} LIMIT 200").format(sql.Identifier(pk))
    with db() as conn:
        rows = conn.execute(query, tuple(f"%{v}%" for v in filters.values())).fetchall()
    return render_template("table.html", table=table, title=name, pk=pk, columns=columns, rows=rows, filters=filters)

def get_columns(table):
    with db() as conn:
        rows = conn.execute("SELECT column_name, data_type, is_nullable, column_default, is_identity FROM information_schema.columns WHERE table_schema='public' AND table_name=%s ORDER BY ordinal_position", (table,)).fetchall()
    return rows

@app.route("/data/<table>/new", methods=["GET", "POST"])
def create_row(table):
    guard = admin_required()
    if guard:
        return guard
    if table not in TABLES:
        abort(404)
    name, pk = TABLES[table]
    columns = [c for c in get_columns(table) if c["column_name"] != pk and c["is_identity"] != "YES" and not c["column_default"]]
    if request.method == "POST":
        try:
            save_row(table, columns, request.form)
            flash("Запись добавлена", "ok")
            return redirect(url_for("data", table=table))
        except Exception as exc:
            flash(f"Не удалось сохранить запись: {exc}", "error")
    return render_template("form.html", title=f"Новая запись: {name}", table=table, pk=pk, columns=columns, values={})

@app.route("/data/<table>/<int:row_id>/edit", methods=["GET", "POST"])
def edit_row(table, row_id):
    guard = admin_required()
    if guard:
        return guard
    if table not in TABLES:
        abort(404)
    name, pk = TABLES[table]
    columns = [c for c in get_columns(table) if c["column_name"] != pk and c["is_identity"] != "YES" and not c["column_default"]]
    with db() as conn:
        row = conn.execute(sql.SQL("SELECT * FROM {} WHERE {}=%s").format(sql.Identifier(table), sql.Identifier(pk)), (row_id,)).fetchone()
    if not row:
        abort(404)
    if request.method == "POST":
        try:
            save_row(table, columns, request.form, row_id)
            flash("Изменения сохранены", "ok")
            return redirect(url_for("data", table=table))
        except Exception as exc:
            flash(f"Не удалось сохранить изменения: {exc}", "error")
    return render_template("form.html", title=f"Изменение: {name}", table=table, pk=pk, columns=columns, values=row)

def save_row(table, columns, form, row_id=None):
    fields, values = [], []
    for col in columns:
        key = col["column_name"]
        value = form.get(key, "").strip()
        if value == "" and col["is_nullable"] == "YES":
            value = None
        elif value == "" and col["is_nullable"] != "YES":
            raise ValueError(f"Поле {key} обязательно")
        fields.append(key)
        values.append(value)
    with db() as conn:
        if row_id is None:
            query = sql.SQL("INSERT INTO {} ({}) VALUES ({})").format(sql.Identifier(table), sql.SQL(",").join(map(sql.Identifier, fields)), sql.SQL(",").join(sql.Placeholder() for _ in fields))
            conn.execute(query, values)
        else:
            updates = sql.SQL(",").join(sql.SQL("{}=%s").format(sql.Identifier(field)) for field in fields)
            query = sql.SQL("UPDATE {} SET {} WHERE {}=%s").format(sql.Identifier(table), updates, sql.Identifier(TABLES[table][1]))
            conn.execute(query, values + [row_id])

@app.route("/data/<table>/<int:row_id>/delete", methods=["POST"])
def delete_row(table, row_id):
    guard = admin_required()
    if guard:
        return guard
    if table not in TABLES:
        abort(404)
    with db() as conn:
        conn.execute(sql.SQL("DELETE FROM {} WHERE {}=%s").format(sql.Identifier(table), sql.Identifier(TABLES[table][1])), (row_id,))
    flash("Запись удалена", "ok")
    return redirect(url_for("data", table=table))

@app.get("/api/dashboard")
def dashboard_data():
    if not current_user():
        abort(401)
    queries = {
        "sales_by_day": "SELECT s.sale_date::text AS label, SUM(sp.quantity*sp.unit_price)::numeric(14,2) AS value FROM sale s JOIN sale_product sp USING(sale_id) JOIN employee e USING(employee_id) GROUP BY s.sale_date ORDER BY s.sale_date",
        "payment": "SELECT payment_method AS label, COUNT(*) AS value FROM sale GROUP BY payment_method ORDER BY payment_method",
        "employee_sales": "SELECT e.surname || ' ' || e.first_name AS label, SUM(sp.quantity*sp.unit_price)::numeric(14,2) AS value FROM employee e JOIN sale s USING(employee_id) JOIN sale_product sp USING(sale_id) GROUP BY e.employee_id ORDER BY value DESC LIMIT 8",
        "top_products": "SELECT p.name AS label, SUM(sp.quantity)::numeric(12,2) AS value FROM product p JOIN sale_product sp USING(product_id) JOIN sale s USING(sale_id) GROUP BY p.product_id ORDER BY value DESC LIMIT 8",
        "stock": "SELECT p.name AS label, COALESCE(sup.amount,0)+COALESCE(ret.amount,0)-COALESCE(sold.amount,0)-COALESCE(wo.amount,0) AS value FROM product p LEFT JOIN (SELECT product_id,SUM(quantity) amount FROM supply_product GROUP BY product_id) sup USING(product_id) LEFT JOIN (SELECT product_id,SUM(quantity) amount FROM return_product GROUP BY product_id) ret USING(product_id) LEFT JOIN (SELECT product_id,SUM(quantity) amount FROM sale_product GROUP BY product_id) sold USING(product_id) LEFT JOIN (SELECT product_id,SUM(quantity) amount FROM write_off_product GROUP BY product_id) wo USING(product_id) ORDER BY value DESC LIMIT 8",
    }
    with db() as conn:
        result = {key: conn.execute(query).fetchall() for key, query in queries.items()}
    return result

REPORTS = {
    "sales": ("Продажи по сотрудникам", "SELECT s.sale_id,s.sale_date,e.surname,e.first_name,SUM(sp.quantity*sp.unit_price) AS total FROM sale s JOIN employee e USING(employee_id) JOIN sale_product sp USING(sale_id) GROUP BY s.sale_id,e.surname,e.first_name ORDER BY s.sale_date DESC"),
    "stock": ("Остатки и поставки", "SELECT p.name AS product,s.name AS supplier,COALESCE(incoming.supplied,0) AS supplied,COALESCE(outgoing.sold,0) AS sold,COALESCE(incoming.supplied,0)-COALESCE(outgoing.sold,0) AS balance FROM product p JOIN (SELECT sup.product_id,sh.supplier_id,SUM(sup.quantity) AS supplied FROM supply_product sup JOIN supply sh USING(supply_id) GROUP BY sup.product_id,sh.supplier_id) incoming USING(product_id) JOIN supplier s USING(supplier_id) LEFT JOIN (SELECT product_id,SUM(quantity) AS sold FROM sale_product GROUP BY product_id) outgoing USING(product_id) ORDER BY balance ASC"),
}

def write_report(report_id):
    title, query = REPORTS[report_id]
    with db() as conn:
        rows = conn.execute(query).fetchall()
    stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    path = REPORT_DIR / f"{report_id}_{stamp}.csv"
    with path.open("w", newline="", encoding="utf-8-sig") as file:
        writer = csv.DictWriter(file, fieldnames=list(rows[0].keys()) if rows else ["результат"])
        writer.writeheader()
        writer.writerows(rows)
    return path.name

@app.route("/reports", methods=["GET", "POST"])
def reports():
    if not current_user():
        return redirect(url_for("login"))
    if request.method == "POST":
        kind = request.form.get("kind")
        if kind not in REPORTS:
            abort(400)
        def run_job(report_kind):
            try:
                filename = write_report(report_kind)
                print(f"Отчёт {filename} сохранён")
            except Exception as exc:
                print(f"Ошибка формирования отчёта: {exc}")
        threading.Thread(target=run_job, args=(kind,), daemon=True).start()
        flash("Отчёт формируется в отдельном потоке. Обновите страницу через несколько секунд.", "ok")
        return redirect(url_for("reports"))
    files = sorted((p.name for p in REPORT_DIR.glob("*.csv")), reverse=True)
    return render_template("reports.html", reports=REPORTS, files=files)

@app.get("/reports/download/<path:filename>")
def report_download(filename):
    if not current_user():
        return redirect(url_for("login"))
    return send_from_directory(REPORT_DIR, filename, as_attachment=True)

if __name__ == "__main__":
    app.run(debug=True)
