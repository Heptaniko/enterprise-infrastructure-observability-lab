import os
import uuid

import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)
HAS_DATABASE = bool(os.getenv("DATABASE_URL"))


def test_root():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["status"] == "running"


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_metrics_endpoint():
    response = client.get("/metrics")
    assert response.status_code == 200
    assert "ops_lab_requests_total" in response.text


@pytest.mark.skipif(not HAS_DATABASE, reason="DATABASE_URL is not configured")
def test_database_health():
    response = client.get("/db/health")
    assert response.status_code == 200
    assert response.json()["database"] == "connected"


@pytest.mark.skipif(not HAS_DATABASE, reason="DATABASE_URL is not configured")
def test_event_persistence():
    message = f"CI persistence test {uuid.uuid4()}"
    created = client.post("/events", json={"message": message})
    assert created.status_code == 201
    event_id = created.json()["id"]

    listed = client.get("/events")
    assert listed.status_code == 200
    assert any(event["id"] == event_id and event["message"] == message for event in listed.json())
