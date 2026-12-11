from app import app


def test_index(monkeypatch):
    monkeypatch.setenv("APP_VERSION", "test-release")
    response = app.test_client().get("/")
    assert response.status_code == 200
    assert response.get_json() == {"message": "Hello Flask", "version": "test-release"}


def test_health(monkeypatch):
    monkeypatch.delenv("FAIL_HEALTH", raising=False)
    response = app.test_client().get("/health")
    assert response.status_code == 200
    assert response.get_json()["status"] == "ok"


def test_unhealthy(monkeypatch):
    monkeypatch.setenv("FAIL_HEALTH", "1")
    response = app.test_client().get("/health")
    assert response.status_code == 503
    assert response.get_json()["status"] == "unhealthy"


def test_not_found():
    assert app.test_client().get("/missing").status_code == 404
