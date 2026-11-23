import os
import secrets
import hashlib
import psycopg
from dotenv import load_dotenv

load_dotenv()

db_url = os.getenv("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/stroitelny_magazin")

def password_hash(password):
    salt = secrets.token_hex(16)
    value = hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), 240000).hex()
    return salt + "$" + value

users = [
    (os.getenv("ADMIN_USERNAME", "admin"), os.getenv("ADMIN_PASSWORD", "admin123"), "admin"),
    (os.getenv("VIEWER_USERNAME", "viewer"), os.getenv("VIEWER_PASSWORD", "viewer123"), "viewer"),
]
with psycopg.connect(db_url) as conn:
    for username, password, role in users:
        conn.execute("INSERT INTO app_user(username,password_hash,role) VALUES (%s,%s,%s) ON CONFLICT(username) DO NOTHING", (username, password_hash(password), role))
print("Добавлены учётные записи администратора и пользователя")
