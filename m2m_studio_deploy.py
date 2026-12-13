import os, sys, json, subprocess, urllib.request

API_URL = "https://" + "dynamiclab.art/api/studio/encode"

def encode_artifact(name, description, irys_audio_id=""):
    payload = {"name": name, "description": description}
    if irys_audio_id:
        payload["irysAudioId"] = irys_audio_id
    req = urllib.request.Request(
        API_URL,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", "User-Agent": "DynamicLab-M2M/1.0"}
    )
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.loads(resp.read().decode("utf-8"))

def deploy_via_cast(factory_addr, name, symbol, token_uri, fee_wei="500000000000000"):
    rpc = os.environ.get("ALCHEMY_BASE_RPC") or "https://mainnet." + "base.org"
    pk = os.environ.get("PRIVATE_KEY")
    if not rpc or not pk:
        raise RuntimeError("Variables ALCHEMY_BASE_RPC ou PRIVATE_KEY manquantes dans l'environnement.")
    cmd = [
        "cast", "send", factory_addr,
        "deployCollection(string,string,string)",
        name, symbol, token_uri,
        "--value", fee_wei,
        "--rpc-url", rpc,
        "--private-key", pk,
        "--json"
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, check=True)
    return json.loads(res.stdout)

if __name__ == "__main__":
    art_name = sys.argv[1] if len(sys.argv) > 1 else "DynamicLab M2M Genesis"
    irys_id = sys.argv[2] if len(sys.argv) > 2 else ""
    factory = os.environ.get("FACTORY_ADDRESS", "")

    print(f"[1/2] Encodage via {API_URL}...")
    encoded = encode_artifact(art_name, "100% On-Chain Artifact generated via DynamicLab M2M API", irys_id)
    token_uri = encoded["tokenURI"]
    print(f"      OK -> Taille tokenURI : {len(token_uri)} octets")

    if factory:
        print(f"[2/2] Deploiement on-chain sur Factory {factory}...")
        tx = deploy_via_cast(factory, art_name, "DLAB", token_uri)
        print(f"      Tx Hash : {tx.get('transactionHash')}")
    else:
        print("[2/2] Mode simulation (ajoute FACTORY_ADDRESS dans .env pour diffuser sur Base).")
