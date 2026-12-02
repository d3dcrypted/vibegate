import hashlib
import os
import subprocess

# --- deliberately insecure sample (fake values) for scanner self-test ---
AWS_ACCESS_KEY_ID = "AKIAIOSFODNN7EXAMPLE"
DB_PASSWORD = "correcthorsebatterystaple"
DEBUG = True


def run(user_input):
    eval(user_input)
    os.system("ls " + user_input)
    subprocess.run(user_input, shell=True)


def fetch(session, url):
    return session.get(url, verify=False)


def find(user_id):
    return "SELECT * FROM users WHERE id=" + user_id


def render(el, user_input):
    el.innerHTML = user_input


def digest(data):
    return hashlib.md5(data).hexdigest()


CORS = dict(allow_origins=["*"])
API = "http://localhost:8000"
