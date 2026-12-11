# DynamicLab: True On-Chain Generative Art & Decentralized L2 Identity
**Version 1.0 — December 2026**  
**Network:** Base Mainnet (Chain ID: `8453`)  
**Primary Domain:** `dynamiclab.art` | **ENS Root:** `dynamiclab.base.eth`  

---

## 1. Abstract
**DynamicLab** is a decentralized Web3 protocol, generative art engine, and Layer 2 identity infrastructure built natively on **Base Mainnet**. Unlike conventional NFT projects that rely on centralized servers or mutable off-chain IPFS pointers for media rendering, DynamicLab's core collection—**True On-Chain Manifesto**—stores its entire audiovisual execution engine directly inside immutable Ethereum Virtual Machine (EVM) bytecode. Furthermore, each token acts as a cryptographic key to claim a native Layer 2 Basename subname (`<tokenId>.dynamiclab.base.eth`), bridging generative on-chain art with verifiable decentralized identity and Farcaster Mini App interoperability.

---

## 2. Problem Statement
1. **Media Fragility ("Link Rot"):** The vast majority of NFTs store only a token ID and a URI pointing to external servers or unpinned IPFS gateways, resulting in permanent asset loss when infrastructure goes offline.
2. **Smart Wallet Minting Friction:** Account Abstraction (ERC-4337) and Smart Wallets (such as Coinbase Smart Wallet and Farcaster embedded wallets) frequently fail when interacting with legacy ERC-721 `_safeMint` implementations due to strict `onERC721Received` callback expectations.
3. **Disconnected Digital Identity:** Digital collectibles rarely confer native, programmable naming rights within the Ethereum Name Service (ENS) / Basenames ecosystem without complex off-chain signatures.

---

## 3. Protocol Architecture

DynamicLab resolves these limitations through a three-tier on-chain smart contract suite paired with permanent Arweave/Irys storage and a stateless Cloudflare Edge gateway.

### 3.1 On-Chain Smart Contracts (Base Mainnet)

| Contract Module | Contract Address | Key Function / Selector | Role & Mechanism |
| :--- | :--- | :--- | :--- |
| **TrueOnChainManifesto** (Core ERC-721) | `0x3cd07FC17936c488d58f3A37396f5b05495e25D1` | `tokenURI(uint256)` (`0xc87b56dd`)<br>`tokenSeeds(uint256)` (`0xc3753d70`) | Generates a deterministic `keccak256` seed per mint and compiles an HTML5 Canvas wave engine, fallback SVG, and Web Audio API pink noise synthesizer directly from Solidity bytecode. |
| **FarcasterMintRelayer** (Smart Wallet Adapter) | `0x5bF41cEA73dBf1888504F6E362a68A083c5B8139` | `mint()` (`0x1249c58b`) | Implements `IERC721Receiver` to safely accept `_safeMint` callbacks and atomically forwards the minted ERC-721 token to `msg.sender` via `transferFrom`. |
| **SubnameRegistrar** (L2 Basenames Resolver) | `0x45E0CBd9986B70eF9bD729115fa04702521c00F8` | `claimSubname(uint256)` (`0xc5e28333`) | Verifies `ownerOf(tokenId)` on-chain and registers `<tokenId>.dynamiclab.base.eth` via the Base ENS Registry (`0xb94704422c2a1e396835a571837aa5ae53285a95`). |

---

## 4. 100% On-Chain Audiovisual Engine
When `tokenURI(uint256)` is queried on `TrueOnChainManifesto.sol`, the EVM executes a deterministic rendering pipeline with zero external dependencies:
* **Cryptographic Seed Generation:** Each mint derives a unique 256-bit hash (`tokenSeeds`), dictating wave frequency, phase modulation, harmonic ratios, and color palettes.
* **Interactive HTML5 Canvas & Fallback SVG:** The contract returns a Base64-encoded JSON metadata payload (`data:application/json;base64,...`) containing both a static SVG preview for standard marketplace indexers and an interactive `animation_url` HTML document.
* **Web Audio API Synthesizer:** Embedded JavaScript inside the on-chain payload initializes a real-time procedural pink noise and harmonic audio synthesizer driven by the token's `keccak256` seed.

---

## 5. Decentralized Identity (`*.dynamiclab.base.eth`)
DynamicLab transforms every NFT into a self-sovereign Web3 username:
1. **Trustless Verification:** Any holder of Token `#X` can invoke `claimSubname(X)` on the `SubnameRegistrar` contract.
2. **Direct L2 Resolution:** The registrar interacts directly with the Basenames Registry and L2 Resolver (`0xC6d566A56A1aFf6508b41f6c90ff131615583BCD`) to bind `X.dynamiclab.base.eth` to the holder's Ethereum address—eliminating centralized APIs, off-chain signers, or recurring renewal fees.
3. **EIP-1577 Decentralized Web:** The root domain `dynamiclab.base.eth` resolves natively via EIP-1577 `contenthash` (`0x90b2ca05ed6a560e0cda980e4b0a18d670fc27ac0b9d7a2636ca97d449a106742cd77219`) to permanent storage, accessible through Web3 gateways (`dynamiclab.base.eth.limo`).

---

## 6. Permanent Storage & Farcaster Mini App Edge Layer
To ensure zero downtime and instant social distribution, DynamicLab combines permanent data storage with programmable edge routing:
* **Permanent Frontend Archival (Irys):** The core dApp interface is permanently stored on Irys (`7WpWDgzamA5LChjWcPwnrAudeiY2ypfUSaEGdCzXchn`), guaranteeing perpetual availability independent of traditional hosting providers.
* **Cloudflare Edge Gateway (`dynamiclab.art`):** A custom edge worker proxies the Irys frontend while injecting real-time OpenGraph cards (`/og/:id.svg`), read-only RPC caching (`/rpc`), and RESTful metadata endpoints (`/api/token/:id`).
* **Native Farcaster Integration:** Through `/.well-known/farcaster.json` (FID `3360123`) and runtime injection of the Farcaster Mini App SDK (`sdk.actions.ready()` and `sdk.wallet.getEthereumProvider()`), users can mint, inspect, and claim Basename subnames directly inside Farcaster feeds using EIP-1193 compliant transactions.

---

## 7. Tokenomics & Accessibility
* **Genesis Edition (Token `#0`):** Reserved as the protocol anchor (`0.dynamiclab.base.eth`), minted at `0.0025 ETH`.
* **Public Open Mint (Tokens `#1+`):** Free mint (`0 ETH`, network gas only) to maximize accessibility for collectors, artists, and Farcaster users on Base.
* **No Administrative Backdoors:** Token artwork, seed generation, and subname claiming logic are governed strictly by immutable smart contract rules.

---

## 8. Roadmap
* **Phase 1 — Core Protocol & Edge Deployment (Completed):** Deployment of `TrueOnChainManifesto`, `FarcasterMintRelayer`, and `SubnameRegistrar` on Base Mainnet; permanent Irys archival; Farcaster Mini App verification.
* **Phase 2 — On-Chain Gallery & Live Telemetry (In Progress):** Launch of the interactive Web3 Art Gallery grid, real-time protocol statistics endpoint (`/api/stats`), and consolidated Irys v4 frontend release.
* **Phase 3 — L2 Subname Marketplace & Composability:** Peer-to-peer trading interface for bundled NFT + Basename subname pairs and open SDK hooks for third-party Base dApps.
