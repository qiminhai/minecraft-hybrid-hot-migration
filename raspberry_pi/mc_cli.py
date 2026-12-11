import socket, struct, sys
HOST, PORT, PASS = "your-domain.duckdns.org", 25575, "YOUR_RCON_PASSWORD"
def pkt(s, i, t, p):
    d = struct.pack('<ii', i, t) + p.encode() + b'\x00\x00'
    s.sendall(struct.pack('<i', len(d)) + d)
def recv(s):
    r = s.recv(4)
    if not r: return None, ""
    l = struct.unpack('<i', r)[0]
    b = b''
    while len(b) < l: b += s.recv(l - len(b))
    return struct.unpack('<ii', b[:8])[0], b[8:-2].decode('utf-8', 'replace')
try:
    s = socket.create_connection((HOST, PORT), timeout=3)
    pkt(s, 1, 3, PASS); recv(s)
    print("已連線至 Pi 4 伺服器控制台 (輸入 exit 離開，指令免加 /)：")
    while True:
        c = input("> ").strip()
        if not c: continue
        if c.lower() in ("exit", "quit"): break
        pkt(s, 2, 2, c); _, out = recv(s)
        if out: print(out)
except Exception as e:
    print(f"連線失敗 (Pi 伺服器目前可能未運行): {e}")