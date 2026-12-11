import socket, struct, subprocess, os, json, time

PC_IP = "YOUR_PC_IP"
PI_IP = "YOUR_PI_IP"
PORT = 25565
PC_PORT = 25566
WAKE_SCRIPT = "/home/pi/wake.sh"
SWITCH_SCRIPT = "/home/pi/minecraft_switch.sh"

def is_port_open(ip, port, timeout=1.5):
    try:
        with socket.create_connection((ip, port), timeout=timeout):
            return True
    except:
        return False

def get_pi_players():
    try:
        with socket.create_connection((PI_IP, PORT), timeout=2) as s:
            host = PI_IP.encode('utf-8')
            data = b'\x00\x00' + struct.pack('B', len(host)) + host + struct.pack('>H', PORT) + b'\x01'
            s.sendall(struct.pack('B', len(data)) + data + b'\x01\x00')
            def read_varint():
                res = 0
                for i in range(5):
                    b = ord(s.recv(1))
                    res |= (b & 0x7F) << (7 * i)
                    if not (b & 0x80): break
                return res
            read_varint(); read_varint()
            length = read_varint()
            payload = b''
            while len(payload) < length:
                payload += s.recv(length - len(payload))
            return json.loads(payload.decode('utf-8'))['players']['online']
    except:
        return 0

def is_forwarded_to_pc():
    return subprocess.run(["sudo", "nft", "list", "table", "ip", "mc_nat"], capture_output=True).returncode == 0

if __name__ == "__main__":
    if is_forwarded_to_pc():
        # 若距離切換給 Aorus 未滿 45 秒（Aorus 開服需 21.6 秒），跳過檢查避免誤搶
        if os.path.exists("/tmp/pc_boot_ts"):
            try:
                if time.time() - float(open("/tmp/pc_boot_ts").read().strip()) < 25:
                    exit(0)
            except:
                pass
        alive = any(is_port_open(PC_IP, PC_PORT) for _ in range(3))
        if not alive:
            subprocess.run([SWITCH_SCRIPT, "to_pi"])
    else:
        if get_pi_players() >= 2 and os.path.exists(WAKE_SCRIPT):
            subprocess.run(["bash", WAKE_SCRIPT])