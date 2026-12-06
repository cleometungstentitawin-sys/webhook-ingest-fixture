#!/usr/bin/env bash
# After recording: copy repo state into deliverables/final output *.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
D="$ROOT/deliverables"

cp "$ROOT/.github/workflows/ci.yml" "$D/final output 1.yml"
cp "$ROOT/src/middleware/verifyWebhook.js" "$D/final output 2.js"
cp "$ROOT/tests/integration/webhook.test.js" "$D/final output 3.js"
cp "$ROOT/tests/helpers/signWebhook.js" "$D/final output 4.js"
cp "$ROOT/src/app.js" "$D/final output 5.js"

echo "Wrote final output 1–5 (5.js is app.js with json verify hook — include in zip if your idea lists only 1–4, append note in Final note)."