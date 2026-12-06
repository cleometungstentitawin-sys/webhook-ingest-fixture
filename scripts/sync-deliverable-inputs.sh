#!/usr/bin/env bash
# Copy frozen starting inputs from deliverables/ into the live repo (broken baseline).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
D="$ROOT/deliverables"

for f in "input 1.yml" "input 2.js" "input 3.js" "input 4.js"; do
  if [[ ! -f "$D/$f" ]]; then
    echo "Missing $D/$f"
    exit 1
  fi
done

cp "$D/input 1.yml" "$ROOT/.github/workflows/ci.yml"
cp "$D/input 2.js" "$ROOT/src/middleware/verifyWebhook.js"
cp "$D/input 3.js" "$ROOT/tests/integration/webhook.test.js"
cp "$D/input 4.js" "$ROOT/tests/helpers/signWebhook.js"

# Broken app: JSON parser only — no rawBody capture (fixed on camera in take 5).
cat > "$ROOT/src/app.js" <<'EOF'
const express = require("express");
const { initDb, insertEvent } = require("./db");
const { verifyWebhook } = require("./middleware/verifyWebhook");

function createApp() {
  const app = express();

  app.get("/health", (_req, res) => {
    res.json({ ok: true });
  });

  app.use(express.json());
  app.use("/webhooks", verifyWebhook);

  app.post("/webhooks/github", async (req, res) => {
    try {
      await insertEvent(req.body.action || "unknown", req.body);
      res.status(202).json({ accepted: true });
    } catch (err) {
      console.error(err);
      res.status(500).json({ error: "storage_failed" });
    }
  });

  return app;
}

async function prepareApp() {
  await initDb();
  return createApp();
}

module.exports = { createApp, prepareApp };
EOF

echo "Synced deliverable inputs into repo (broken baseline for recording)."