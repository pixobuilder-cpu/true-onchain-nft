# DynamicLab — On-Chain Generative Visual & Audio NFTs on Base

**DynamicLab** ([dynamiclab.art](https://dynamiclab.art)) is an on-chain NFT protocol and serverless creation studio deployed on **Base Mainnet** (Chain ID `8453`). Smart contracts store generative Canvas/SVG rendering logic and Web Audio synthesis payloads directly on-chain or via permanent Irys data references, allowing creators to deploy standalone ERC-721 collections in a single transaction.

---

## Architecture & Workflow

1. **Frontend & M2M Gateway (`dynamiclab-gateway`)**: Cloudflare Worker serving the web interface, SEO metadata, Irys whitepaper archive routing (`/whitepaper`), and machine-to-machine encoding endpoints (`/api/studio/encode`).
2. **Factory (`DynamicLabFactory` v1 & v2)**: Deploys isolated `DynamicLabCollection` ERC-721 contracts for a flat protocol fee of `0.0005 ETH`.
3. **Collection (`DynamicLabCollection`)**: Standalone ERC-721 contract supporting both collection-wide on-chain payloads and per-token custom metadata (`mintCustom(string)` / `mintCustomTo(address,string)` in v2) with EIP-4906 `MetadataUpdate` events.

---

## Core Protocol Contracts (Base Mainnet)

All core contracts are verified (`exact_match`) on BaseScan and Sourcify.

| Contract | Version | Address | Verification |
| :--- | :--- | :--- | :--- |
| `DynamicLabFactory` | v2 (Active) | `0x7824832dd1508b51545C893CDC3252c3c9F3B9E0` | [BaseScan](https://basescan.org) |
| `DynamicLabFactory` | v1 (Legacy) | `0x7491718dF194576450C4b423D18e311c64A40bA3` | [BaseScan](https://basescan.org) |
| `TrueOnChainManifesto` | v1 (Genesis) | `0x3cd07FC17936c488d58f3A37396f5b05495e25D1` | [BaseScan](https://basescan.org) |
| `FarcasterMintRelayer` | v1 | `0x5bF41cEA73dBf1888504F6E362a68A083c5B8139` | [BaseScan](https://basescan.org) |
| `SubnameRegistrar` | v1 | `0x45E0CBd9986B70eF9bD729115fa04702521c00F8` | [BaseScan](https://basescan.org) |

---

## Deployed Collections (v1 Showcase)

| ID & Name | Contract Address | Verification | Marketplace |
| :--- | :--- | :--- | :--- |
| `#0 (v2)` — Bluejay #1 | `0xb1702b54fd021a8226b60af29465d68f457c5fdf` | [BaseScan](https://basescan.org) | [OpenSea](https://opensea.io) |
| `#0` — DynamicLab M2M #1 | `0x893318CaBDa5e70CeD71A7206fBafC7320E560aB` | [BaseScan](https://basescan.org) | [OpenSea](https://opensea.io) |
| `#1` — Space Drum #1 | `0xb03FAEbDCa4F551859d549087805426f7CaeFC9B` | [BaseScan](https://basescan.org) | [OpenSea](https://opensea.io) |
| `#2` — Cosmic Steel Drum #1 | `0x67B901aa1Df21244B682165098f681D6026Eacbc` | [BaseScan](https://basescan.org) | [OpenSea](https://opensea.io) |
| `#3` — Orbit Echoes #1 | `0x42227bc7744E98b8A373Cae2338640d38a4B9946` | [BaseScan](https://basescan.org) | [OpenSea](https://opensea.io) |
| `#4` — Riverside Nature #1 | `0x13B4f941eA9fE457EF9C02EDC2518448E240938a` | [BaseScan](https://basescan.org) | [OpenSea](https://opensea.io) |
| `#5` — Riverside Nature #1 (v2) | `0x3A1E38a3a12FD73b7aD694FE98E2AEcf0Ce8E0c0` | [BaseScan](https://basescan.org) | [OpenSea](https://opensea.io) |

---

## Build, Test & Static Analysis

Requires [Foundry](https://getfoundry.sh) (`forge` / `cast`) and [Slither](https://github.com).

```bash
forge build --sizes
forge test -vvv
slither . --compile-force-framework foundry --filter-paths "lib|test"
```

---

## Security Self-Assessment & Risk Disclosure

1. **No External Third-Party Audit**: DynamicLab is an independent, solo-developed protocol. Contracts have undergone automated static analysis (`Slither v0.11.6`), unit testing (`Foundry`), and manual code review, but have **not** been audited by a formal external security firm.
2. **Static Analysis Results (`Slither v0.11.6`)**: `0 High`, `0 Medium`, `0 Low` findings across 102 detectors; `1 Informational` finding (`low-level-calls` on `owner().call{value: msg.value}("")` in `deployCollection`, which verifies the boolean return value via `require(sent)` after updating state and emitting `CollectionDeployed` following the Checks-Effects-Interactions pattern).
3. **Admin Privileges (`onlyOwner`)**: Each deployed `DynamicLabCollection` is owned by its creator (`msg.sender` at deployment time), who controls `mint()`, `mintCustom(string)`, and `mintCustomTo(address,string)`. `DynamicLabFactory` collects a `0.0005 ETH` deployment fee routed to the protocol owner (`dynamiclab.base.eth`).
4. **Contract Size & EIP-170 Compliance**: Compiled with `solc 0.8.33` (`evm_version = "cancun"`, optimizer `200` runs): `DynamicLabFactory` runtime bytecode is `8,646 bytes` (well below the `24,576`-byte EIP-170 limit). Studio UI enforces on-chain payloads under `20 KB`.
5. **Coexistence of Factory v1 and v2**: Collections `#0` through `#5` were deployed via `DynamicLabFactory v1` and remain immutable on-chain. `DynamicLabFactory v2` introduces `mintCustom(string)` and `mintCustomTo(address,string)` with EIP-4906 `MetadataUpdate` events for multi-track collections.
