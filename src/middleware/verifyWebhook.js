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

  const rawBody = req.rawBody;
  if (rawBody === undefined) {
    return res.status(500).json({
      error: "misconfigured",
      detail: "raw_body_required"
    })
  }

  const provided = signatureHeader.slice("sha256=".length)
  const payload = Buffer.isBuffer(rawBody)
    ? rawBody
    : Buffer.from(rawBody, "utf8");
  const expected = crypto
    .createHmac("sha256", secret)
    .update(payload)
    .digest("hex")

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