#!/usr/bin/env bash
# Off-camera: prove final deliverables pass lint + unit (integration needs Postgres).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
D="$ROOT/deliverables"

cp "$D/final output 1.yml" "$ROOT/.github/workflows/ci.yml"
cp "$D/final output 2.js" "$ROOT/src/middleware/verifyWebhook.js"
cp "$D/final output 3.js" "$ROOT/tests/integration/webhook.test.js"
cp "$D/final output 4.js" "$ROOT/tests/helpers/signWebhook.js"
cp "$D/final output 5.js" "$ROOT/src/app.js"

npm run lint
npm run test:unit

if [[ "${SKIP_INTEGRATION:-}" == "1" ]]; then
  echo "SKIP_INTEGRATION=1 — start Postgres locally, then: npm run test:integration"
  exit 0
fi

if ! pg_isready -h 127.0.0.1 -p 5432 -U postgres &>/dev/null; then
  echo "Postgres not reachable on 127.0.0.1:5432 — lint+unit OK; run integration in CI or start Postgres."
  exit 0
fi

export WEBHOOK_SECRET=synthetic-fixture-secret-for-ci-only
export DATABASE_URL="${DATABASE_URL:-postgres://postgres:postgres@127.0.0.1:5432/webhooks}"
npm run test:integration
echo "Expert deliverables: all tests passed."