import sys
mode = sys.argv[1] if len(sys.argv) > 1 else "pi"
path = "/mnt/ssd/minecraft/server.properties"

with open(path, "r", encoding="utf-8", errors="ignore") as f:
    lines = f.readlines()

if mode == "pc":
    motd = r"motd=\u00A72\u00A7l\u3010\u9032\u64CA\u7684\u5DE8\u4EBA\u3011\u00A7f\u30D1\u30E9\u30C7\u30A3\u5CF6\u8ABF\u67FB\u5175\u56E3 \u00A7a[AORUS 7900X]\n\u00A76\u2694 \u5FC3\u81D3\u3092\u6367\u3052\u3088\uFF01\u737B\u51FA\u5FC3\u81DF\u5427\uFF01 \u00A77\u7ACB\u4F53\u6A5F\u52D5\u88C5\u7F6E \u2022 \u4E5D\u5927\u5DE8\u4EBA" + "\n"
    cfg = {"max-players": "10", "view-distance": "12", "simulation-distance": "10", "entity-broadcast-range-percentage": "100", "accepts-transfers": "true", "server-port": "25565"}
else:
    motd = r"motd=\u00A72\u00A7l\u3010\u9032\u64CA\u7684\u5DE8\u4EBA\u3011\u00A7f\u30D1\u30E9\u30C7\u30A3\u5CF6\u8ABF\u67FB\u5175\u56E3 \u00A7e[Pi 4 24H\u639B\u6A5F]\n\u00A76\u2694 \u5FC3\u81D3\u3092\u6367\u3052\u3088\uFF01\u737B\u51FA\u5FC3\u81DF\u5427\uFF01 \u00A77\u7ACB\u4F53\u6A5F\u52D5\u88C5\u7F6E \u2022 \u4E5D\u5927\u5DE8\u4EBA" + "\n"
    cfg = {"max-players": "3", "view-distance": "6", "simulation-distance": "5", "entity-broadcast-range-percentage": "75", "accepts-transfers": "true", "server-port": "25565"}

new_lines = []
for line in lines:
    if line.startswith("motd="):
        new_lines.append(motd)
    else:
        key = line.split("=")[0]
        if key in cfg:
            new_lines.append(f"{key}={cfg[key]}\n")
        else:
            new_lines.append(line)

with open(path, "w", encoding="utf-8") as f:
    f.writelines(new_lines)