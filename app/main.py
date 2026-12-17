import time

from fastapi import FastAPI, Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

app = FastAPI(title="Operations Lab API")
requests_total = Counter("ops_lab_requests_total", "HTTP requests", ["method", "path"])
request_duration = Histogram("ops_lab_request_duration_seconds", "HTTP request latency", ["path"])
started_at = time.time()


@app.middleware("http")
async def instrument_requests(request, call_next):
    started = time.perf_counter()
    response = await call_next(request)
    request_duration.labels(request.url.path).observe(time.perf_counter() - started)
    requests_total.labels(request.method, request.url.path).inc()
    return response


@app.get("/")
def index():
    return {"service": "operations-lab-api", "status": "running"}


@app.get("/health")
def health():
    return {"status": "healthy", "uptime_seconds": round(time.time() - started_at, 2)}


@app.get("/metrics")
def metrics():
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
