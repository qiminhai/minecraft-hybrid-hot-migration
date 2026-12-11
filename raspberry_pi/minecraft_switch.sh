#!/bin/bash
PI_IP="YOUR_PI_IP"
PC_IP="YOUR_PC_IP"
EXT_PORT="25565"
PC_PORT="25566"

rcon_pi() {
    python3 -c "
import socket, struct
s = socket.create_connection(('127.0.0.1', 25575), timeout=2)
def pkt(i, t, p):
    d = struct.pack('<ii', i, t) + p.encode('utf-8') + b'\x00\x00'
    s.sendall(struct.pack('<i', len(d)) + d)
pkt(1, 3, 'YOUR_RCON_PASSWORD'); s.recv(1024)
pkt(2, 2, '''$1'''); s.recv(1024)
s.close()
" 2>/dev/null
}

if [ "$1" == "flush" ]; then
    rcon_pi "save-all flush"

elif [ "$1" == "handoff_to_pc" ]; then
    date +%s > /tmp/pc_boot_ts
    python3 ~/fix_motd.py pc
    rcon_pi "say \u00a76[\u00a7e\u7cfb\u7d71\u00a76] \u00a7bAorus 7900X \u00a7f\u4e3b\u6a5f\u5df2\u5c31\u7dd2\uff01\u6b63\u5728\u7121\u7e2b\u8f49\u79fb\u4f3a\u670d\u5668..."
    rcon_pi "save-all flush"
    sleep 1
    sudo nft delete table ip mc_nat 2>/dev/null
    sudo nft add table ip mc_nat
    sudo nft add chain ip mc_nat prerouting { type nat hook prerouting priority -110 \; }
    sudo nft add chain ip mc_nat postrouting { type nat hook postrouting priority 90 \; }
    sudo nft add rule ip mc_nat prerouting tcp dport $EXT_PORT dnat to $PC_IP:$PC_PORT
    sudo nft add rule ip mc_nat prerouting udp dport $EXT_PORT dnat to $PC_IP:$PC_PORT
    sudo nft add rule ip mc_nat postrouting ip daddr $PC_IP tcp dport $PC_PORT snat to $PI_IP
    sudo nft add rule ip mc_nat postrouting ip daddr $PC_IP udp dport $PC_PORT snat to $PI_IP
    rcon_pi "transfer your-domain.duckdns.org 25565 @a"
    sleep 2
    sudo systemctl stop minecraft

elif [ "$1" == "prestart_pi" ]; then
    python3 ~/fix_motd.py pi
    sudo systemctl start minecraft

elif [ "$1" == "cutover_to_pi" ]; then
    sudo nft delete table ip mc_nat 2>/dev/null

elif [ "$1" == "to_pi" ]; then
    sudo nft delete table ip mc_nat 2>/dev/null
    python3 ~/fix_motd.py pi
    sudo systemctl start minecraft
fi