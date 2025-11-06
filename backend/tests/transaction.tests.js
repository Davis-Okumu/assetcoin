import request from "supertest";
import app from "../src/app.js";

describe("Transactions", () => {
  it("should create a transaction and return block hash", async () => {
    const res = await request(app)
      .post("/api/transactions")
      .set("Authorization", `Bearer testtoken`)
      .send({ token_id: 1, action: "transfer", to_user_id: 2 });

    expect(res.status).toBe(201);
    expect(res.body.transaction.block_hash).toBeDefined();
  });
});
