const crypto = require("crypto");

function signPayload(payload, secret) {
  const body = JSON.stringify(payload);
  const digest = crypto.createHmac("sha256", secret).update(body).digest("hex");
  return {
    body,
    headers: {
      "Content-Type": "application/json",
      "X-Hub-Signature-256": `sha256=${digest}`,
    },
  };
}

module.exports = { signPayload };