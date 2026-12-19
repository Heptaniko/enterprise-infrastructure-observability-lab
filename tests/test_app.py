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
    assert "status_code" in response.text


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


def test_event_rejects_empty_message():
    response = client.post("/events", json={"message": ""})
    assert response.status_code == 422


def test_event_rejects_message_over_limit():
    response = client.post("/events", json={"message": "x" * 501})
    assert response.status_code == 422


def test_event_requires_message():
    response = client.post("/events", json={})
    assert response.status_code == 422

def test_unmatched_request_is_counted_with_bounded_path_label():
    response = client.get("/route-that-does-not-exist")
    assert response.status_code == 404
    metrics_response = client.get("/metrics")
    assert 'path="unmatched"' in metrics_response.text
    assert 'status_code="404"' in metrics_response.text


def test_restore_refuses_corrupt_backup_before_database_changes(tmp_path):
    import subprocess
    from pathlib import Path

    backup = tmp_path / "corrupt.sql.gz"
    backup.write_bytes(b"not a gzip archive")
    script = Path(__file__).resolve().parents[1] / "scripts" / "restore-postgres.sh"

    result = subprocess.run(
        ["bash", str(script), str(backup)],
        input="RESTORE\\n",
        text=True,
        capture_output=True,
        check=False,
    )

    assert result.returncode != 0
    assert "Backup archive is corrupt" in result.stderr
