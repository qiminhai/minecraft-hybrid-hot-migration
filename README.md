# 雙機異質架構下之零斷線 Minecraft 動態熱遷移系統
### Zero-Downtime Hybrid Minecraft Server Architecture with Dynamic Hot-Migration & Failover

---

## 1. 摘要 (Abstract)
針對自架多人模組伺服器（Fabric 1.21.1）在「24 小時全天候在線」與「高負載高效能運算」之間的硬體成本與功耗矛盾，本專案提出並實作一套**異質雙節點動態熱遷移系統（Heterogeneous Dual-Node Hot-Migration System）**。

To balance 24/7 availability with high-performance computing for modded Minecraft servers (Fabric 1.21.1), this project implements a **Heterogeneous Dual-Node Hot-Migration System**.

- **常駐節能閘道 (Always-On Gateway)**：Raspberry Pi 4 (ARM64) + SSD，負責 24 小時節能掛機、`nftables` DNAT/SNAT 動態路由轉發、Wake-on-LAN 網路喚醒與自動斷線備援（Failover）。
- **高效能運算節點 (High-Performance Compute Node)**：Aorus Ryzen 9 7900X (Windows 11 + Java 21 ZGC)，按需喚醒並透過 Minecraft 1.21 原生 `/transfer` 協定實現零斷線無縫熱遷移（Zero-Disconnect Hot-Migration）。

---

## 2. 系統架構 (System Architecture)
```text
                    [ 外部玩家客戶端 / External Clients ]
                                     |
                      your-domain.duckdns.org:25565
                                     v
      +-------------------------------------------------------------+

      |        Raspberry Pi 4 (YOUR_PI_IP) [常駐閘道 Gateway]       |
      |  * OS: Raspbian (ARM64) + SSD (/mnt/ssd/minecraft)          |
      |  * nftables 動態封包轉發 (25565 -> 25565 / 25566)           |
      |  * 24H 節能配置 (3人上限 / 視距6 / 模擬距離5)               |
      |  * journalctl 即時串流監聽 & 自動故障轉移守護 (Failover)    |
      +------------------------------+------------------------------+
                                     |
                 +-------------------+-------------------+

                 |  1. Wake-on-LAN 喚醒 / SSH 遠端控制   |
                 |  2. Two-Phase 兩階段增量存檔鏡像同步  |
                 |  3. Native /transfer 零斷線無縫轉移   |
                 +-------------------+-------------------+
                                     v
      +-------------------------------------------------------------+

      |       Aorus Ryzen 9 7900X (YOUR_PC_IP) [運算節點 Compute]   |
      |  * OS: Windows 11 + Java 21 (Generational ZGC)              |
      |  * 獨立本地高速工作區 (Port 25566, 避開 session.lock 衝突)  |
      |  * 高效能配置 (10人上限 / 視距12 / 模擬距離10)              |
      +-------------------------------------------------------------+
```

---

## 3. 專案目錄結構 (Repository Structure)
- `windows/`：高效能計算節點自動化腳本 (Compute Node Scripts)
  - `switch_listener.ps1`：常駐無介面聊天日誌與信號監聽器
  - `on_startup.bat`：開機自動預熱、兩階段存檔同步與接手腳本
  - `on_shutdown.bat`：關機／指令觸發 Pi 4 預熱、原子級存檔回傳與無縫轉移腳本
  - `send_rcon.ps1`：原生 UTF-8 TCP RCON 封包發送器
  - `wait_port.ps1`：TCP 連接埠就緒偵測器
- `raspberry_pi/`：常駐閘道與節能節點自動化腳本 (Gateway & Low-Power Node Scripts)
  - `mc_chat_watch.py`：`journalctl` 即時日誌串流指令監聽與繁體中文回覆器
  - `minecraft_switch.sh`：`nftables` DNAT/SNAT 毫秒級路由切換與原生 `/transfer` 移交腳本
  - `minecraft_guard.py`：每分鐘節點健康巡檢與自動斷線備援守護進程
  - `fix_motd.py`：跨平台安全 Unicode MOTD 與硬體效能參數覆寫器
  - `mc_cli.py`：免外部依賴之 Python RCON 互動控制台
  - `wake.sh`：Wake-on-LAN 網路喚醒腳本

---

## 4. 效能實測與時序校準 (Benchmarks & Timing Calibration)

| 測試節點 (Node) | 硬體架構 / JVM 配置 (Hardware & JVM) | 實測冷啟動耗時 (`Done`) | 預熱安全緩衝 (Buffer) | 總切換過場時間 (Total) |
| :--- | :--- | :---: | :---: | :---: |
| **Aorus 運算節點** | Ryzen 9 7900X / Java 21 ZGC (`-Xmx8G`) | **8.9 秒** | `+ 5 秒` | **約 14 秒** |
| **Raspberry Pi 4** | BCM2711 / OpenJDK 21 (`-Xmx2G`) | **75.1 秒** | `+ 60 秒` | **約 135 秒** |

---

## 5. 遊戲內控制指令 (In-Game OP Commands)
- **切換至高效能節點（含防呆偵測）**：`/say servertoaorus`
- **切換至 24H 節能節點（含防呆偵測）**：`/say servertopi`
