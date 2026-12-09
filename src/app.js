const express = require("express");
const { initDb, insertEvent } = require("./db");
const { verifyWebhook } = require("./middleware/verifyWebhook");

function createApp() {
  const app = express();

  app.get("/health", (_req, res) => {
    res.json({ ok: true });
  });

  app.use(
    express.json({
    verify: (req, _res, buf) => {
      req.rawBody = buf;
    },
    })
  );
  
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
