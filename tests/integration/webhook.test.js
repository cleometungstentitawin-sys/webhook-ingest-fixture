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

  it("accepts a partner-signed delivery", async () => {
    const payload = { action: "opened", number: 1 };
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
});