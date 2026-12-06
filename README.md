# True On-Chain Manifesto (ONCHAIN)

> *"Decentralized, or truly on-chain: that is the question."*

A **100% Fully On-Chain** ERC-721 smart contract deployed on **Base Mainnet** that renders an interactive HTML5 Canvas comparison chart, a static fallback SVG, and a real-time Web Audio API pink noise synthesizer directly from Solidity bytecode—with **zero external dependencies** (no IPFS, no Arweave, no servers).

## Contract Details (Base Mainnet)
- **Contract Address:** `0x3cd07FC17936c488d58f3A37396f5b05495e25D1`
- **Network:** Base Mainnet (Chain ID: `8453`)
- **Status:** Verified on BaseScan (Exact Match)
- **Supply & Mint:** Unlimited open mint (gas only, `< $0.01`)

## How It Works
1. **Deterministic Generative Art (`keccak256`):** Each mint generates a 32-byte `keccak256` seed stored on-chain, driving the wave frequency, amplitude, and low-pass audio filter unique to each token.
2. **Self-Contained Metadata (`tokenURI`):** Both `image` (SVG) and `animation_url` (HTML5 + JS) are assembled and Base64-encoded on the fly inside Solidity.
3. **Interactive Pink Noise Synth:** Clicking the pink `CLICK` button initializes a pure JavaScript Paul Kellet pink noise generator tuned to the token's hash.

## Mint Directly via BaseScan
1. Go to the contract page on BaseScan (`0x3cd07FC17936c488d58f3A37396f5b05495e25D1`).
2. Open **Contract** -> **Write Contract** and connect your wallet on Base.
3. Click **Write** under `mint` to mint your own unique token.
