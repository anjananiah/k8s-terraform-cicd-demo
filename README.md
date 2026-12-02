# k8s-terraform-cicd-demo

A small Python web API that is packaged with Docker, deployed to Kubernetes with Terraform, and tested and deployed automatically by a GitHub Actions pipeline.

> Work in progress. Built step by step: app and tests → Docker → Kubernetes with Terraform → CI/CD with GitHub Actions.

## The app

| Endpoint | Returns |
|---|---|
| `GET /` | A greeting, the app version and the hostname of the container that answered |
| `GET /health` | `{"status": "ok"}`, used by Kubernetes to check the app is healthy |

## Run it locally

Requires Python 3.12.

```bash
python -m venv .venv
.venv\Scripts\activate          # Windows (macOS/Linux: source .venv/bin/activate)
pip install -r requirements-dev.txt
pytest -v                       # run the tests
uvicorn app.main:app --reload   # start the API on http://127.0.0.1:8000
```

Interactive API docs are available at http://127.0.0.1:8000/docs while the app is running.

## Tech

Python · FastAPI · pytest
