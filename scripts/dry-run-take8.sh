#!/usr/bin/env bash
# Rehearse the full fix on GitHub Actions, then rewind branch to broken baseline for recording.
# Usage: ./scripts/dry-run-take8.sh
# Requires: git remote "expert" → cleometungstentitawin-sys/webhook-ingest-fixture
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
D="$ROOT/deliverables"
BRANCH="fix/webhook-ci-take8"
REMOTE="${DRY_RUN_REMOTE:-expert}"
MARKER="$ROOT/.recording-baseline-sha"

if ! git remote get-url "$REMOTE" &>/dev/null; then
  echo "Missing git remote '$REMOTE'. Set DRY_RUN_REMOTE or add expert remote."
  exit 1
fi

echo "=== 1/7 Sync broken baseline into working tree ==="
"$ROOT/scripts/sync-deliverable-inputs.sh"

echo "=== 2/7 Commit broken baseline + fixture assets on $BRANCH ==="
git checkout -B "$BRANCH"
git add scripts/ README.md docs/ .github/workflows/ci.yml \
  src/app.js src/middleware/verifyWebhook.js tests/
# deliverables/ and Deliverables.zip are gitignored — Studio upload only
git status -sb
if git diff --cached --quiet; then
  echo "Nothing to commit for baseline — using HEAD."
else
  git commit -m "chore: frozen failing CI baseline for Dawn take8 recording"
fi
git rev-parse HEAD > "$MARKER"
echo "Baseline SHA: $(cat "$MARKER")"

echo "=== 3/7 Push broken baseline (PR should show failing integration) ==="
"$ROOT/scripts/git-push-org.sh" --force-with-lease

echo "=== 4/7 Commit 1 — CI workflow only (matches recording phase 2) ==="
cp "$D/final output 1.yml" "$ROOT/.github/workflows/ci.yml"
git add .github/workflows/ci.yml
git commit -m "ci: fix postgres health, concurrency, and integration env"

echo "=== 5/7 Commit 2 — raw-body HMAC + tests (matches recording phase 4) ==="
cp "$D/final output 2.js" "$ROOT/src/middleware/verifyWebhook.js"
cp "$D/final output 3.js" "$ROOT/tests/integration/webhook.test.js"
cp "$D/final output 4.js" "$ROOT/tests/helpers/signWebhook.js"
cp "$D/final output 5.js" "$ROOT/src/app.js"
git add src/ tests/
git commit -m "fix: HMAC raw request body; expand integration coverage"

echo "=== 6/7 Push fix commits and wait for Actions (real env) ==="
"$ROOT/scripts/git-push-org.sh"
echo ""
echo "Watch CI: https://github.com/cleometungstentitawin-sys/webhook-ingest-fixture/actions"
if command -v gh &>/dev/null; then
  gh run list --repo cleometungstentitawin-sys/webhook-ingest-fixture --branch "$BRANCH" --limit 1
  echo "Waiting for latest workflow run (up to ~6 min)..."
  gh run watch --repo cleometungstentitawin-sys/webhook-ingest-fixture "$(gh run list --repo cleometungstentitawin-sys/webhook-ingest-fixture --branch "$BRANCH" --limit 1 --json databaseId -q '.[0].databaseId')" --exit-status || {
    echo "CI did not pass — fix deliverables before recording. Branch left at FIXED tip for debugging."
    exit 1
  }
  echo "CI passed on real runners."
else
  echo "Install gh CLI or watch Actions in browser; then re-run with REVERT_ONLY=1 after green."
  read -r -p "Press Enter when integration is green to revert baseline..."
fi

BASELINE_SHA="$(cat "$MARKER")"
echo "=== 7/7 Revert local + remote to broken baseline $BASELINE_SHA ==="
git reset --hard "$BASELINE_SHA"
"$ROOT/scripts/sync-deliverable-inputs.sh"
"$ROOT/scripts/git-push-org.sh" --force-with-lease

echo ""
echo "Done. Branch $BRANCH is back to BROKEN state for TaskRecorder."
echo "Replay: open $ROOT/scripts/RECORDING_TAKE8.txt"