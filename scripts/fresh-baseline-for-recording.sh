#!/usr/bin/env bash
# One clean broken baseline on fix/webhook-ci-take8 and force-push to org (for a "fresh" PR state).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
BRANCH="fix/webhook-ci-take8"

git remote get-url expert | grep -q github-cleo || {
  echo "Set expert first: git remote set-url expert git@github-cleo:cleometungstentitawin-sys/webhook-ingest-fixture.git"
  exit 1
}

"$ROOT/scripts/sync-deliverable-inputs.sh"

git checkout -B "$BRANCH"
git add .github/workflows/ci.yml src/app.js src/middleware/verifyWebhook.js \
  tests/integration/webhook.test.js tests/helpers/signWebhook.js \
  package.json package-lock.json eslint.config.js LICENSE README.md src/ tests/ docs/ scripts/
git status -sb
if ! git diff --cached --quiet; then
  git commit -m "chore: broken CI baseline for Dawn recording (postgres 5433, bad HMAC)"
fi

git fetch expert
git push expert "$BRANCH" --force-with-lease

echo ""
echo "Fresh baseline pushed. Open PR Checks — integration should fail (postgres health)."
echo "Repo: https://github.com/cleometungstentitawin-sys/webhook-ingest-fixture/pull/1"