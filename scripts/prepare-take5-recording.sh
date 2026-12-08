#!/usr/bin/env bash
# Off-camera: branch + broken baseline + push for PR checks. Run from repo root.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

BRANCH="${1:-fix/webhook-ci-take8}"

git config user.name "webhook-fixture-maintainer"
git config user.email "maintainer@example.com"

"$ROOT/scripts/sync-deliverable-inputs.sh"

git checkout -B "$BRANCH"
git add .github/workflows/ci.yml src/app.js src/middleware/verifyWebhook.js \
  tests/integration/webhook.test.js tests/helpers/signWebhook.js
git commit -m "chore: frozen failing CI and webhook baseline for recording" || true

echo ""
echo "Next (off camera):"
echo "  git push -u origin $BRANCH"
echo "Open PR against main (or reuse existing PR if you reset the same branch)."
echo "Before TaskRecorder: df -h /  (need ~10GB free; full disk corrupts video.mp4)."
echo ""
echo "Checks before recording:"
echo "  • integration FAILING — often Postgres unhealthy (5433 vs 5432). No 401 yet."
echo ""
echo "Where to show 401 ON CAMERA (after you push CI-only fix, before webhook fix):"
echo "  PR → Checks → newest 'ci' run → job integration"
echo "  → expand step 'Run npm run test:integration' → search log for 401 / AssertionError"
echo "  (First baseline run usually never reaches this step.)"
echo ""
echo "Full runbook: scripts/RECORDING_TAKE8.txt"