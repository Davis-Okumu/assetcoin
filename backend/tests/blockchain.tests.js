import BlockchainService from "../src/services/blockchain.service.js";

describe("Blockchain verification", () => {
  it("should verify all blocks hash correctly", async () => {
    const isValid = await BlockchainService.verifyChain();
    expect(isValid).toBe(true);
  });
});
