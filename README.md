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

- **PR:** https://github.com/namanjain2202/webhook-ingest-fixture/pull/3  
- Reset failing baseline: `./scripts/prepare-take5-recording.sh fix/webhook-ci-take5` then push  
- **Where to show 401 in Actions after the CI-only fix:** [docs/studio-recording-401.md](docs/studio-recording-401.md)
