const crypto = require("crypto");

function signPayload(payload, secret) {
  const body = JSON.stringify(payload);
  const wire = Buffer.from(body, "utf8");
  const digest = crypto.createHmac("sha256", secret).update(wire).digest("hex");
  return {
    body,
    headers: {
      "Content-Type": "application/json",
      "X-Hub-Signature-256": `sha256=${digest}`,
    },
  };
}

module.exports = { signPayload };