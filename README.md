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

## Run it in Docker

```bash
docker build --build-arg APP_VERSION=local -t k8s-demo .
docker run -p 8000:8000 k8s-demo
```

The image is based on `python:3.12-slim`, runs as a non-root user, and has a built-in health check on `/health`.

## Kubernetes with Terraform

The [`terraform/`](terraform) folder describes how the app runs on Kubernetes, as code:

| Resource | What it does |
|---|---|
| Namespace `demo` | Keeps the app's resources together |
| Deployment `k8s-demo` | Runs 2 replicas, with readiness and liveness probes on `/health`, CPU and memory requests/limits, and a hardened security context (non-root user 1000, no privilege escalation, all Linux capabilities dropped) |
| Service `k8s-demo` | A stable ClusterIP address in front of the pods (port 80 → 8000) |

Key settings are variables (`image`, `app_version`, `replicas`, `namespace`), so the same code works for any cluster. With a cluster in your kubeconfig:

```bash
cd terraform
terraform init
terraform apply -var="image=k8s-demo:local"
```

## Continuous integration

Every push to `main` and every pull request runs the [CI workflow](.github/workflows/ci.yml) on GitHub Actions:

1. **Run tests:** installs dependencies and runs `pytest`.
2. **Check Terraform:** `terraform fmt -check`, `terraform init` and `terraform validate`.
3. **Build and check container:** builds the Docker image tagged with the commit SHA, starts it, waits for `/health`, and checks that `/` reports the commit as its version.

## Tech

Python · FastAPI · pytest · Docker · Kubernetes · Terraform · GitHub Actions
