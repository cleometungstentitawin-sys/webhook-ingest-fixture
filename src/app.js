const express = require("express");
const { initDb, insertEvent } = require("./db");
const { verifyWebhook } = require("./middleware/verifyWebhook");

function createApp() {
  const app = express();

  app.get("/health", (_req, res) => {
    res.json({ ok: true });
  });

  app.post(
    "/webhooks/github",
    express.raw({ type: "application/json" }),
    verifyWebhook,
    async (req, res) => {
      try {
        const payload = JSON.parse(req.body.toString("utf8"));
        await insertEvent(payload.action || "unknown", payload);
        res.status(202).json({ accepted: true });
      } catch (err) {
        console.error(err);
        res.status(500).json({ error: "storage_failed" });
      }
    }
  );

  return app;
}

async function prepareApp() {
  await initDb();
  return createApp();
}

module.exports = { createApp, prepareApp };