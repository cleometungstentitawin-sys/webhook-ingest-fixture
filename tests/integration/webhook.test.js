const { describe, it, before } = require("node:test");
const assert = require("node:assert/strict");
const request = require("supertest");
const { prepareApp } = require("../../src/app");
const { signPayload } = require("../helpers/signWebhook");

describe("POST /webhooks/github", () => {
  let app;

  before(async () => {
    process.env.WEBHOOK_SECRET =
      process.env.WEBHOOK_SECRET || "synthetic-fixture-secret-for-ci-only";
    process.env.DATABASE_URL =
      process.env.DATABASE_URL ||
      "postgres://postgres:postgres@127.0.0.1:5432/webhooks";
    app = await prepareApp();
  });

  it("accepts a partner-signed delivery with stable key order on the wire", async () => {
    const payload = { number: 1, action: "opened" };
    const { body, headers } = signPayload(
      payload,
      process.env.WEBHOOK_SECRET
    );

    const res = await request(app)
      .post("/webhooks/github")
      .set(headers)
      .send(body);

    assert.equal(res.status, 202);
    assert.equal(res.body.accepted, true);
  });

  it("rejects a delivery when the signature does not match the wire body", async () => {
    const payload = { action: "closed", number: 99 };
    const { body, headers } = signPayload(
      payload,
      process.env.WEBHOOK_SECRET
    );

    const tamperedBody = {
      ...headers,
      "X-Hub-Signature-256": headers["X-Hub-Signature-256"].replace(
        /[0-9a-f]/,
        "0"
      ),
    }
    const res = await request(app)
      .post("/webhooks/github")
      .set(tamperedBody)
      .send(body);

    assert.equal(res.status, 401);
    assert.equal(res.body.error, "invalid_signature");
  });
});