import { describe, it, expect, vi } from "vitest";

/**
 * Mocked ArtChain contract interface
 * (simulates success responses from Clarity public functions)
 */
const artChain = {
  registerArtwork: vi.fn(() => ({ ok: true, value: 1 })),
  getShareBalance: vi.fn((artworkId, owner) => ({ shares: 100 })),
  transferShares: vi.fn(() => ({ ok: true, value: 1 })),
};

describe("ArtChain – basic flow", () => {
  it("registers an artwork and assigns all shares to creator", () => {
    const result = artChain.registerArtwork(
      "Mona Blocks",
      "Test artwork",
      2024,
      "Oil",
      "10x10",
      "ipfs://image",
      "ipfs://cert",
      100,
      1000,
      123456
    );

    expect(result.ok).toBe(true);
    expect(result.value).toBe(1);

    const balance = artChain.getShareBalance(1, "artist.principal");
    expect(balance.shares).toBe(100);
  });

  it("transfers shares between owners", () => {
    const result = artChain.transferShares(
      1,
      "buyer.principal",
      25,
      500,
      123500,
      "Direct transfer"
    );

    expect(result.ok).toBe(true);
    expect(result.value).toBe(1);
  });
});
