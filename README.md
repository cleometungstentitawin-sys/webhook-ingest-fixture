# webhook-ingest-fixture

Small MIT-licensed Node.js service that accepts signed webhook POSTs and stores event metadata in Postgres.

**Status:** CI on pull requests is intentionally broken in places; integration tests expect partner-style `X-Hub-Signature-256` HMAC verification.

## Local development

```bash
npm ci
export WEBHOOK_SECRET=synthetic-fixture-secret-for-ci-only
export DATABASE_URL=postgres://postgres:postgres@127.0.0.1:5432/webhooks
npm test
```

## Environment

| Variable | Purpose |
|----------|---------|
| `WEBHOOK_SECRET` | HMAC key (synthetic only; not a production secret) |
| `DATABASE_URL` | Postgres connection for persisting events |
| `PORT` | HTTP port (default `3000`) |

## Recording (Mercor Studio yn5e21d0)

- **Repo:** https://github.com/cleometungstentitawin-sys/webhook-ingest-fixture  
- **Prep:** `./scripts/prepare-take5-recording.sh fix/webhook-ci-take8` then push (org remote only)  
- **Runbook:** `scripts/RECORDING_TAKE8.txt`  
- **401 in Actions (after CI-only commit):** `docs/studio-recording-401.md`