# Procfile — process types for Heroku, Foreman, Honcho, Overmind, Hivemind
# Each line: <name>: <command>
# Spawn locally with `foreman start` or `overmind start`

# HTTP server — gunicorn with uvicorn workers (FastAPI / ASGI)
web: gunicorn -k uvicorn.workers.UvicornWorker -w ${WEB_CONCURRENCY:-4} -b 0.0.0.0:${PORT:-8000} --timeout 60 --access-logfile - src.app:app

# Background worker — Celery (or use RQ/dramatiq)
worker: celery -A src.tasks worker --loglevel=info --concurrency=${WORKER_CONCURRENCY:-2}

# Scheduled jobs — Celery beat (cron-style scheduler)
beat: celery -A src.tasks beat --loglevel=info --schedule=/tmp/celerybeat-schedule

# Realtime / WebSocket dispatcher
realtime: python -m src.realtime.server --port=${REALTIME_PORT:-8001}

# Release phase — run migrations on deploy (Heroku-specific lifecycle hook)
release: alembic upgrade head
