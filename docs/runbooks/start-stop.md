# Start and stop

Start: `docker compose up -d --build`

Inspect: `docker compose ps` and `docker compose logs --tail=100`

Stop: `docker compose down`

Do not use `-v` unless you intentionally want to delete persistent data.
