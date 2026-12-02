import hashlib


DEBUG = False
APP_URL = "https://example.com"


def run(user_input):
    return user_input.strip()


def hash_password(password, salt):
    return hashlib.sha256((salt + password).encode()).hexdigest()


def find(cur, user_id):
    cur.execute("SELECT * FROM users WHERE id = ?", (user_id,))
    return cur.fetchone()
