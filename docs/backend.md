# FinTrack Backend — Technical Design Document
> Phase 0 — Foundation & Auth
> Last updated: 2026-03-30

---

## Overview

FastAPI + Python 3.13 async backend. Serves the FinTrack Flutter app over REST.

**Key decisions:**
- All DB operations are async (SQLAlchemy 2.0 + asyncpg)
- Firebase verifies identity; FinTrack issues its own JWT (15 min) + opaque refresh token (30 days)
- Refresh tokens stored in Redis; access token blacklist also in Redis
- SQLite used in tests (in-memory) — no Docker needed for unit tests

---

## Directory Structure

```
fintrack_api/
├── app/
│   ├── main.py                   # FastAPI app factory, lifespan, CORS, error handler
│   ├── api/
│   │   ├── deps.py               # Shared FastAPI dependencies (get_current_user, DB)
│   │   └── v1/
│   │       ├── router.py         # Mounts all endpoint routers under /api/v1
│   │       └── endpoints/
│   │           ├── auth.py       # POST /auth/google, /auth/phone/verify, /auth/refresh, DELETE /auth/logout
│   │           └── users.py      # GET /users/me, PATCH /users/me
│   ├── core/
│   │   ├── config.py             # Pydantic Settings — all env vars, loaded from .env
│   │   ├── database.py           # Async SQLAlchemy engine + session factory + get_db dep
│   │   ├── redis.py              # Redis client + helpers: refresh tokens, blacklist
│   │   ├── security.py           # JWT create/decode, opaque refresh token generation
│   │   ├── firebase.py           # Firebase Admin SDK init + verify_firebase_token()
│   │   ├── exceptions.py         # Typed HTTP exceptions (Unauthorized, NotFound, etc.)
│   │   └── logging.py            # Structlog setup (pretty in dev, JSON in prod)
│   ├── models/
│   │   └── user.py               # SQLAlchemy User ORM model
│   ├── schemas/
│   │   ├── auth.py               # FirebaseTokenRequest, TokenResponse, Refresh/Logout schemas
│   │   └── user.py               # UserResponse, UserUpdateRequest
│   └── services/
│       └── auth_service.py       # Business logic: get_or_create_user, issue_tokens, refresh, logout
├── alembic/
│   ├── env.py                    # Async Alembic runner — imports all models for autogenerate
│   ├── script.py.mako            # Migration template
│   └── versions/
│       └── 001_create_users_table.py  # Initial migration
├── tests/
│   ├── conftest.py               # Test fixtures: in-memory SQLite, patched Firebase + Redis, HTTP client
│   ├── test_security.py          # Unit tests: JWT create/decode, refresh token uniqueness
│   ├── test_auth_endpoints.py    # Integration tests: /auth/google, /phone/verify, /refresh, /logout
│   └── test_users_endpoints.py   # Integration tests: GET/PATCH /users/me, auth guards
├── .env                          # Local dev secrets (gitignored)
├── alembic.ini
├── pytest.ini
├── requirements.txt
└── requirements-dev.txt
```

---

## File Dependency Map

```
main.py
  └── api/v1/router.py
        ├── endpoints/auth.py
        │     ├── core/firebase.py     (verify_firebase_token)
        │     └── services/auth_service.py
        │           ├── models/user.py
        │           ├── core/security.py
        │           └── core/redis.py
        └── endpoints/users.py
              └── api/deps.py          (get_current_user)
                    ├── core/security.py
                    └── core/redis.py  (blacklist check)

core/config.py   ← loaded at module import time; all other modules depend on it
core/database.py ← engine + get_db; used by all endpoints via deps.py
```

---

## Auth Flow

```
Flutter (Google Sign-In)
  → Firebase ID token
  → POST /api/v1/auth/google { firebase_token }
  → Backend: verify_firebase_token (Firebase Admin SDK)
  → get_or_create_user (PostgreSQL upsert on firebase_uid)
  → create_access_token (JWT, 15 min) + create_refresh_token (UUID, 30 days)
  → save_refresh_token → Redis (key: fintrack:refresh:<token>, value: user_id)
  → 200 { access_token, refresh_token, token_type, expires_in }

Token Refresh:
  → POST /api/v1/auth/refresh { refresh_token }
  → Redis lookup → user_id
  → Delete old refresh token (rotation)
  → Issue new access + refresh token pair

Logout:
  → DELETE /api/v1/auth/logout { refresh_token }
  → Delete refresh token from Redis
  → Access token expires naturally after 15 min

Protected Routes:
  → Bearer <access_token> in Authorization header
  → deps.py: decode JWT → check blacklist (Redis) → fetch user (PostgreSQL)
```

---

## Database

**ORM:** SQLAlchemy 2.0 async with `asyncpg` driver.

**Migrations:** Alembic with async support.

### Phase 0 tables

| Table | Description |
|---|---|
| `users` | Core user profiles. firebase_uid is the unique key. |

### Running migrations (once PostgreSQL is up via Docker)
```bash
cd fintrack_api
alembic upgrade head
```

---

## Environment Variables

See [.env.example](../.env.example) for all variables.

Required for Phase 0:
- `DATABASE_URL` — PostgreSQL async connection string
- `REDIS_URL` — Redis connection
- `JWT_SECRET_KEY` — min 32 chars, change in prod
- `FIREBASE_CREDENTIALS_PATH` — path to firebase-admin-key.json
- `FIREBASE_PROJECT_ID` — Firebase project ID

---

## Running Locally

```bash
# 1. Start services
docker compose up -d

# 2. Activate venv
cd fintrack_api
.venv/Scripts/activate   # Windows
source .venv/bin/activate # Mac/Linux

# 3. Run migrations
alembic upgrade head

# 4. Start server
uvicorn app.main:app --reload --port 8000

# 5. API docs (dev only)
open http://localhost:8000/docs
```

---

## Running Tests

```bash
cd fintrack_api
.venv/Scripts/pytest tests/ -v
# Expected: 26 passed
```

Tests use **in-memory SQLite** + mocked Firebase + mocked Redis.
No live PostgreSQL or Redis needed for unit/integration tests.

---

## Phase 0 Sign-off Checklist

- [x] FastAPI scaffold with folder structure
- [x] PostgreSQL + Alembic migration (users table)
- [x] Redis setup (local Docker)
- [x] Firebase Admin SDK integration
- [x] JWT auth middleware (Google SSO + phone)
- [x] `/api/v1/auth/*` endpoints
- [x] `/api/v1/users/me` endpoint
- [x] Logging, error handling middleware
- [x] Docker Compose for full local dev environment
- [x] 26 tests passing (JWT unit + endpoint integration)
