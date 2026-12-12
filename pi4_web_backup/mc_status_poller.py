import socket, struct, json, time

def ping_server(ip, port, default_node):
    s = socket.create_connection((ip, port), timeout=2)
    host = ip.encode("utf-8")
    data = b"\x00\x00" + struct.pack("B", len(host)) + host + struct.pack(">H", port) + b"\x01"
    s.sendall(struct.pack("B", len(data)) + data)
    s.sendall(b"\x01\x00")
    def varint():
        num = 0
        for i in range(5):
            b = s.recv(1)
            if not b: break
            num |= (b[0] & 0x7F) << (7 * i)
            if not (b[0] & 0x80): break
        return num
    _ = varint(); _ = varint(); l = varint()
    raw = b""
    while len(raw) < l: raw += s.recv(l - len(raw))
    s.close()
    info = json.loads(raw.decode("utf-8"))
    desc = str(info.get("description", ""))
    node = "AORUS 7900X (擃??賣芋撘?" if ("AORUS" in desc or port == 25566) else default_node
    pl = info.get("players", {})
    return {"online": True, "node": node, "now": pl.get("online", 0), "max": pl.get("max", 0), "players": [p.get("name", "") for p in pl.get("sample", [])]}

def query_mc():
    # 1. ?芸??菜葫 AORUS 7900X 擃??賭蜓璈?    try:
        return ping_server("192.168.X.X", 25566, "AORUS 7900X (擃??賣芋撘?")
    except Exception:
        pass
    # 2. ??AORUS ??嚗?菜葫 Raspberry Pi 4
    try:
        return ping_server("127.0.0.1", 25565, "Raspberry Pi 4 (24H 蝭?賣?璈?")
    except Exception:
        return {"online": False, "node": "隡箸??券???蝬剛風銝?, "now": 0, "max": 0, "players": []}

while True:
    with open("/var/www/html/mods/status.json", "w", encoding="utf-8") as f:
        json.dump(query_mc(), f, ensure_ascii=False)
    time.sleep(10)

