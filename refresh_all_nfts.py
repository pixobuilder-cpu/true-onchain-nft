import os, json, time, urllib.request, urllib.error

RPC_URL = os.getenv("BASE_RPC_URL", "")
OS_KEY = os.getenv("OPENSEA_API_KEY", "")
OS_HOST = "https://" + "api." + "opensea.io"

FACTORIES = [
    ("v1", "0x7491718dF194576450C4b423D18e311c64A40bA3"),
    ("v2", "0x7824832dd1508b51545C893CDC3252c3c9F3B9E0"),
]
EXTRA_CONTRACTS = [
    ("TrueOnChainManifesto", "0x3cd07FC17936c488d58f3A37396f5b05495e25D1", 10),
]

def eth_call(to_addr, data_hex):
    payload = json.dumps({
        "jsonrpc": "2.0",
        "id": 1,
        "method": "eth_call",
        "params": [{"to": to_addr, "data": data_hex}, "latest"]
    }).encode("utf-8")
    req = urllib.request.Request(RPC_URL, data=payload, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=15) as r:
        res = json.loads(r.read().decode())
    return res.get("result", "0x")

def decode_string(hex_res):
    if not hex_res or len(hex_res) < 130:
        return "Collection"
    raw = bytes.fromhex(hex_res[2:])
    length = int.from_bytes(raw[32:64], "big")
    return raw[64:64+length].decode("utf-8", errors="replace")

def refresh_token(contract, token_id):
    if OS_KEY:
        url = f"{OS_HOST}/api/v2/chain/base/contract/{contract}/nfts/{token_id}/refresh"
        req = urllib.request.Request(
            url,
            method="POST",
            headers={"Accept": "application/json", "X-API-KEY": OS_KEY, "User-Agent": "DynamicLab-BatchRefresh/1.0"}
        )
        try:
            with urllib.request.urlopen(req, timeout=15) as r:
                os_status = f"OpenSea {r.status}"
        except urllib.error.HTTPError as e:
            os_status = f"OpenSea HTTP {e.code}"
        except Exception as e:
            os_status = f"OpenSea Err ({e})"
    else:
        os_status = "OpenSea skipped (no key)"

    alch_status = ""
    if "alchemy.com" in RPC_URL:
        alch_url = f"{RPC_URL}/getNFTMetadata?contractAddress={contract}&tokenId={token_id}&refreshCache=true"
        try:
            with urllib.request.urlopen(alch_url, timeout=15) as r:
                alch_status = f" | Alchemy {r.status}"
        except Exception as e:
            alch_status = f" | Alchemy Err ({e})"

    print(f"  -> Token #{token_id}: {os_status}{alch_status}")
    time.sleep(0.4)

collections = []
for ver, fac in FACTORIES:
    total_hex = eth_call(fac, "0x18160ddd") # totalSupply / fallback
    total_hex = eth_call(fac, "0x61d9db2d") # totalCollections()
    total = int(total_hex, 16) if total_hex and total_hex != "0x" else 0
    print(f"Factory {ver} ({fac}): {total} collection(s)")
    for i in range(total):
        idx_hex = hex(i)[2:].zfill(64)
        col_hex = eth_call(fac, "0x31d9b409" + idx_hex) # deployedCollections(uint256)
        col_addr = "0x" + col_hex[-40:]
        name = decode_string(eth_call(col_addr, "0x06fdde03")) # name()
        supply_hex = eth_call(col_addr, "0x75794a3c") # nextTokenId()
        supply = int(supply_hex, 16) if supply_hex and supply_hex != "0x" else 1
        collections.append((f"{name} ({ver})", col_addr, supply))

for label, addr, max_scan in EXTRA_CONTRACTS:
    supply = 0
    for tid in range(max_scan):
        res = eth_call(addr, "0x6352211e" + hex(tid)[2:].zfill(64)) # ownerOf(uint256)
        if res and len(res) == 66:
            supply = tid + 1
        else:
            break
    if supply > 0:
        collections.append((label, addr, supply))

print("\n=== Rafraichissement Batch des Metadonnees ===")
for name, addr, supply in collections:
    print(f"\n[{name}] {addr} ({supply} token(s))")
    for tid in range(supply):
        refresh_token(addr, tid)

print("\nTermine !")
