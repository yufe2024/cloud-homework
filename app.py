import os

from flask import Flask

app = Flask(__name__)


@app.get("/")
def index():
    return {"message": "Hello Flask", "version": os.getenv("APP_VERSION", "v1")}


@app.get("/health")
def health():
    if os.getenv("FAIL_HEALTH") == "1":
        return {"status": "unhealthy"}, 503
    return {"status": "ok", "version": os.getenv("APP_VERSION", "v1")}
