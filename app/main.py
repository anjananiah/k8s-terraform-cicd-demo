"""A small web API that we package, deploy to Kubernetes and test in CI."""

import os
import socket

from fastapi import FastAPI

APP_VERSION = os.getenv("APP_VERSION", "dev")

app = FastAPI(title="k8s-terraform-cicd-demo", version=APP_VERSION)


@app.get("/")
def root() -> dict:
    """Say hello and show which version and which container answered."""
    return {
        "message": "Hello from k8s-terraform-cicd-demo",
        "version": APP_VERSION,
        "hostname": socket.gethostname(),
    }


@app.get("/health")
def health() -> dict:
    """Health check used by Kubernetes to know the app is running."""
    return {"status": "ok"}
