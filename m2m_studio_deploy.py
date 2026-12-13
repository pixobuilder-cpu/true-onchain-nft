import os, sys, json, subprocess, urllib.request

API_URL = "https://" + "dynamiclab.art/api/studio/encode"

def encode_artifact(name, description, irys_audio_id="", svg_path=""):
    payload = {"name": name, "description": description}
    if irys_audio_id:
        payload["irysAudioId"] = irys_audio_id
    if svg_path and os.path.exists(svg_path):
        with open(svg_path, "r", encoding="utf-8") as f:
            payload["svg"] = f.read()
    req = urllib.request.Request(
        API_URL,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", "User-Agent": "DynamicLab-M2M/1.1"}
    )
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.loads(resp.read().decode("utf-8"))

def deploy_via_cast(factory_addr, name, symbol, token_uri, fee_wei="500000000000000"):
    rpc = os.environ.get("ALCHEMY_BASE_RPC") or ("https://mainnet." + "base.org")
    pk = os.environ.get("PRIVATE_KEY")
    if not pk:
        raise RuntimeError("Variable PRIVATE_KEY manquante dans .env")
    cast_bin = os.path.expanduser("~/.foundry/bin/cast")
    cmd = [
        cast_bin, "send", factory_addr,
        "deployCollection(string,string,string)",
        name, symbol, token_uri,
        "--value", fee_wei,
        "--rpc-url", rpc,
        "--private-key", pk,
        "--json"
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, check=True)
    data = json.loads(res.stdout)
    logs = data.get("logs", [])
    col_addr = "0x" + logs[-1]["topics"][2][-40:] if logs else "Inconnue"
    return data.get("transactionHash"), col_addr

if __name__ == "__main__":
    art_name = sys.argv[1] if len(sys.argv) > 1 else "DynamicLab M2M Genesis"
    irys_id = sys.argv[2] if len(sys.argv) > 2 else ""
    svg_file = sys.argv[3] if len(sys.argv) > 3 else ""
    factory = os.environ.get("FACTORY_ADDRESS", "0x7491718dF194576450C4b423D18e311c64A40bA3")

    print(f"[1/2] Encodage via {API_URL}...")
    encoded = encode_artifact(art_name, "100% On-Chain Artifact via DynamicLab Studio", irys_id, svg_file)
    token_uri = encoded["tokenURI"]
    print(f"      OK -> Taille tokenURI : {len(token_uri)} octets")

    print(f"[2/2] Deploiement on-chain sur Factory {factory}...")
    tx_hash, col_addr = deploy_via_cast(factory, art_name, "DLAB", token_uri)
    print(f"      Tx Hash  : {tx_hash}")
    print(f"      Contrat  : {col_addr}")
