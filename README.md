# k8s-terraform-cicd-demo

[![CI](https://github.com/anjananiah/k8s-terraform-cicd-demo/actions/workflows/ci.yml/badge.svg)](https://github.com/anjananiah/k8s-terraform-cicd-demo/actions/workflows/ci.yml)

A small Python web API that is packaged with Docker, deployed to Kubernetes with Terraform, and tested and deployed automatically by a GitHub Actions CI/CD pipeline on every push.

## Pipeline

```mermaid
flowchart LR
    push([git push]) --> test[Run tests<br/>pytest]
    push --> tf[Check Terraform<br/>fmt · init · validate]
    test --> docker[Build and check container<br/>docker build · /health]
    docker --> deploy
    tf --> deploy
    subgraph deploy[Deploy to Kubernetes and smoke test]
        direction TB
        kind[Create kind cluster] --> load[Load image]
        load --> apply[terraform apply]
        apply --> ready[2/2 replicas ready]
        ready --> smoke[Smoke test via Service<br/>/health · version = commit]
        smoke --> destroy[terraform destroy]
    end
```

| Job | What it proves |
|---|---|
| **Run tests** | The API behaves as expected (`pytest`) |
| **Check Terraform** | Infrastructure code is formatted and valid |
| **Build and check container** | The Docker image builds and the container becomes healthy |
| **Deploy to Kubernetes and smoke test** | A real Kubernetes cluster ([kind](https://kind.sigs.k8s.io/)) runs the exact image from this commit, deployed by Terraform, with both replicas ready and the live app answering through its Service |

The image is tagged with the Git commit SHA, and the app reports that SHA as its version, so the smoke test confirms the cluster is running the code that was just pushed.

## The app

| Endpoint | Returns |
|---|---|
| `GET /` | A greeting, the app version and the hostname of the pod that answered |
| `GET /health` | `{"status": "ok"}`, used by Kubernetes readiness and liveness probes |

## Kubernetes with Terraform

The [`terraform/`](terraform) folder describes how the app runs on Kubernetes, as code:

| Resource | What it does |
|---|---|
| Namespace `demo` | Keeps the app's resources together |
| Deployment `k8s-demo` | Runs 2 replicas, with readiness and liveness probes on `/health`, CPU and memory requests/limits, and a hardened security context (non-root user 1000, no privilege escalation, all Linux capabilities dropped) |
| Service `k8s-demo` | A stable ClusterIP address in front of the pods (port 80 → 8000) |

Key settings are variables (`image`, `app_version`, `replicas`, `namespace`, `kube_context`), so the same code works for any cluster.

## Run it yourself

**Locally with Python** (Python 3.12):

```bash
python -m venv .venv
.venv\Scripts\activate          # Windows (macOS/Linux: source .venv/bin/activate)
pip install -r requirements-dev.txt
pytest -v
uvicorn app.main:app --reload   # http://127.0.0.1:8000 and /docs
```

**In Docker:**

```bash
docker build --build-arg APP_VERSION=local -t k8s-demo:local .
docker run -p 8000:8000 k8s-demo:local
```

**On a local Kubernetes cluster** (needs Docker, [kind](https://kind.sigs.k8s.io/), kubectl and Terraform):

```bash
kind create cluster --name k8s-demo
kind load docker-image k8s-demo:local --name k8s-demo
cd terraform
terraform init
terraform apply -var="image=k8s-demo:local" -var="kube_context=kind-k8s-demo"
kubectl -n demo port-forward svc/k8s-demo 8080:80   # then open http://127.0.0.1:8080
```

## Project structure

```
app/                  FastAPI application
tests/                pytest tests
terraform/            Kubernetes namespace, deployment and service
Dockerfile            Container image (python:3.12-slim, non-root, health check)
.github/workflows/    CI/CD pipeline
```

## Tech

Python · FastAPI · pytest · Docker · Kubernetes · kind · Terraform · GitHub Actions
