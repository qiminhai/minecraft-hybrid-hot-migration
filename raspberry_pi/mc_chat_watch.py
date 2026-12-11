import subprocess, os, socket, struct

WAKE_SCRIPT = "/home/pi/wake.sh"
FLAG_FILE = "/mnt/ssd/minecraft/to_aorus.flag"

def rcon_reply(msg):
    try:
        s = socket.create_connection(("127.0.0.1", 25575), timeout=2)
        def pkt(i, t, p):
            payload = p.encode("utf-8")
            d = struct.pack("<ii", i, t) + payload + b"\x00\x00"
            s.sendall(struct.pack("<i", len(d)) + d)
        pkt(1, 3, "YOUR_RCON_PASSWORD"); s.recv(1024)
        pkt(2, 2, "say " + msg); s.recv(1024)
        s.close()
    except Exception as e:
        print("RCON err:", e, flush=True)

print("Journalctl Stream Watcher started!", flush=True)
proc = subprocess.Popen(
    ["journalctl", "-u", "minecraft", "-f", "-n", "0", "--no-pager"],
    stdout=subprocess.PIPE, text=True, encoding="utf-8", errors="ignore"
)

for line in proc.stdout:
    if "INFO]: [" in line and "[Rcon]" not in line and "[Server]" not in line:
        if "servertoaorus" in line:
            print("Matched servertoaorus!", flush=True)
            rcon_reply("\u00a76[\u00a7e\u7cfb\u7d71\u00a76] \u00a7f\u5df2\u6536\u5230\u6307\u4ee4\uff01\u6b63\u5728\u559a\u9192 \u00a7bAorus 7900X \u00a7f\u4e3b\u6a5f\u4e26\u9810\u8f09\u5730\u5716 (\u7d04 15 \u79d2)\uff0c\u8acb\u7559\u5728\u904a\u6232\u5167...")
            if os.path.exists(WAKE_SCRIPT): subprocess.run(["sh", WAKE_SCRIPT])
            open(FLAG_FILE, "w").close()
        elif "servertopi" in line:
            print("Matched servertopi!", flush=True)
            rcon_reply("\u00a76[\u00a7e\u7cfb\u7d71\u00a76] \u00a7f\u76ee\u524d\u5df2\u7d93\u5728 \u00a7aRaspberry Pi 4 \u00a7f\u4f3a\u670d\u5668\u4e0a\u904b\u884c\u56c9\uff01")