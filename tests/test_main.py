from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_root_returns_message_and_version():
    response = client.get("/")
    assert response.status_code == 200
    body = response.json()
    assert body["message"] == "Hello from k8s-terraform-cicd-demo"
    assert "version" in body
    assert "hostname" in body


def test_health_is_ok():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_unknown_path_returns_404():
    response = client.get("/does-not-exist")
    assert response.status_code == 404
