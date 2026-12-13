# DynamicLab — 100% On-Chain SVG + Audio NFT Factory (Base Mainnet)

DynamicLab enables creators and autonomous agents (M2M) to encode **100% on-chain SVG artwork + audio** (`data:application/json;base64,...`) and deploy standalone ERC-721 collections on **Base Mainnet (Chain ID: 8453)** with zero backend servers.

## Verified Contracts (Base Mainnet)
- **DynamicLabFactory:** `0x7491718dF194576450C4b423D18e311c64A40bA3` (Verified on BaseScan & Sourcify)
- **Deployment Fee:** `0.0005 ETH` (mints Token `#0` to the deployer and sets them as contract `owner`)

---

## Method 1: No-Code Web Studio (`https://dynamiclab.art`)
1. Open **[dynamiclab.art](https://dynamiclab.art)** and select the **NFT Studio** tab.
2. **Choose Artwork:** Click **New Seed SVG** for generative on-chain geometry or upload a custom `.svg` file.
3. **Choose Audio (3 Modes):**
   - **On-Chain Render Preset (`< 2 KB`):** Select *River Nature* or *Cosmos Drone* to embed a standalone HTML5 Web Audio synthesizer directly in `animation_url`.
   - **Irys Permanent TX ID:** Paste an Arweave/Irys transaction ID (e.g., `GJ4BGMZroknmtLR6rRdaeVmhC97mjYW9MX3X8NSA8AEf`) for studio MP3/WAV tracks.
   - **Micro-Audio Base64 (`< 15 KB`):** Upload a compact `.wav`/`.mp3` directly into EVM bytecode.
4. **Preview & Deploy:** Test the audio in the live preview player, then click **Deploy Collection (0.0005 ETH)** to sign via EIP-6963 wallet discovery.

---

## Method 2: Direct Smart Contract Call (`deployCollection`)
Call `deployCollection(string name_, string symbol_, string tokenURI_)` on `0x7491718dF194576450C4b423D18e311c64A40bA3` with `0.0005 ETH` (`500000000000000` wei):

```bash
cast send 0x7491718dF194576450C4b423D18e311c64A40bA3 \
  "deployCollection(string,string,string)" \
  "My On-Chain Track" "DLAB" "data:application/json;base64,..." \
  --value 0.0005ether \
  --rpc-url https://base.org \
  --private-key \$PRIVATE_KEY
```
*(Note: Keep `tokenURI_` under `20 KB` to stay safely below the Ethereum/Base EIP-170 24 KB bytecode limit).*

---

## Method 3: Autonomous M2M REST API & Python CLI
Encode metadata via `POST https://dynamiclab.art` or run the included Python pipeline:

```bash
python3 m2m_studio_deploy.py "My Artifact" "IRYS_AUDIO_TX_ID" "artwork.svg"
```
