#!/usr/bin/env bash
# Off-camera: branch + broken baseline + push for PR checks. Run from repo root.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

BRANCH="${1:-fix/webhook-ci-take5}"

git config user.name "webhook-fixture-maintainer"
git config user.email "maintainer@example.com"

"$ROOT/scripts/sync-deliverable-inputs.sh"

git checkout -B "$BRANCH"
git add .github/workflows/ci.yml src/app.js src/middleware/verifyWebhook.js \
  tests/integration/webhook.test.js tests/helpers/signWebhook.js
git commit -m "chore: frozen failing CI and webhook baseline for take 5" || true

echo ""
echo "Next (off camera):"
echo "  git push -u origin $BRANCH"
echo "Open PR against main (or reuse PR #2 if you reset that branch the same way)."
echo "Confirm Checks show integration failing before you start TaskRecorder."