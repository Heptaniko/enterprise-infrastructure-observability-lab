import os
import time
from contextlib import contextmanager
from typing import Iterator

import psycopg
from fastapi import FastAPI, HTTPException, Response
from pydantic import BaseModel, Field
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

app = FastAPI(title="Operations Lab API")
requests_total = Counter("ops_lab_requests_total", "HTTP requests", ["method", "path", "status_code"])
request_duration = Histogram("ops_lab_request_duration_seconds", "HTTP request latency", ["path"])
started_at = time.time()


class EventIn(BaseModel):
    message: str = Field(min_length=1, max_length=500)


def database_url() -> str:
    value = os.getenv("DATABASE_URL")
    if not value:
        raise HTTPException(status_code=503, detail="DATABASE_URL is not configured")
    return value


@contextmanager
def database_connection() -> Iterator[psycopg.Connection]:
    try:
        with psycopg.connect(database_url(), connect_timeout=3) as connection:
            yield connection
    except psycopg.Error as exc:
        raise HTTPException(status_code=503, detail="Database unavailable") from exc


def ensure_events_table(connection: psycopg.Connection) -> None:
    connection.execute(
        """
        CREATE TABLE IF NOT EXISTS operations_events (
            id BIGSERIAL PRIMARY KEY,
            message TEXT NOT NULL,
            created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        )
        """
    )


@app.middleware("http")
async def instrument_requests(request, call_next):
    started = time.perf_counter()
    response = await call_next(request)
    route = request.scope.get("route")
    path = route.path if route is not None else "unmatched"
    request_duration.labels(path).observe(time.perf_counter() - started)
    requests_total.labels(request.method, path, str(response.status_code)).inc()
    return response


@app.get("/")
def index():
    return {"service": "operations-lab-api", "status": "running"}


@app.get("/health")
def health():
    return {"status": "healthy", "uptime_seconds": round(time.time() - started_at, 2)}


@app.get("/db/health")
def database_health():
    with database_connection() as connection:
        connection.execute("SELECT 1")
    return {"status": "healthy", "database": "connected"}


@app.post("/events", status_code=201)
def create_event(event: EventIn):
    with database_connection() as connection:
        ensure_events_table(connection)
        row = connection.execute(
            "INSERT INTO operations_events (message) VALUES (%s) RETURNING id, message, created_at",
            (event.message,),
        ).fetchone()
    return {"id": row[0], "message": row[1], "created_at": row[2].isoformat()}


@app.get("/events")
def list_events():
    with database_connection() as connection:
        ensure_events_table(connection)
        rows = connection.execute(
            "SELECT id, message, created_at FROM operations_events ORDER BY id DESC LIMIT 100"
        ).fetchall()
    return [
        {"id": row[0], "message": row[1], "created_at": row[2].isoformat()}
        for row in rows
    ]


@app.get("/metrics")
def metrics():
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
