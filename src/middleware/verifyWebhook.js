const crypto = require("crypto");

function verifyWebhook(req, res, next) {
  const secret = process.env.WEBHOOK_SECRET;
  if (!secret) {
    return res.status(500).json({ error: "misconfigured" });
  }

  const signatureHeader = req.headers["x-hub-signature-256"];
  if (!signatureHeader || !signatureHeader.startsWith("sha256=")) {
    return res.status(401).json({ error: "missing_signature" });
  }

  const provided = signatureHeader.slice("sha256=".length);
  const bodyString =
    typeof req.body === "string" ? req.body : JSON.stringify(req.body || {});
  const expected = crypto
    .createHmac("sha256", secret)
    .update(req.rawBody || bodyString)
    .digest("hex");

  if (provided.length !== expected.length) {
    return res.status(401).json({ error: "invalid_signature" });
  }

  const a = Buffer.from(provided, "hex");
  const b = Buffer.from(expected, "hex");
  if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) {
    return res.status(401).json({ error: "invalid_signature" });
  }

  next();
}

module.exports = { verifyWebhook };