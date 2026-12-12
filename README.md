# Minecraft 雙主機混合熱遷移架構 (PC High-Performance Host ↔ Raspberry Pi 4)

本專案實現了 **高效能 Windows 主機（日常遊玩）** 與 **低功耗 Raspberry Pi 4（24 小時待機）** 之間的 Minecraft 1.21.1+ 原生 `transfer` 無縫熱遷移架構。具備背景靜默執行（無黑框）、Windows 系統右下角進度通知、防重複觸發鎖、以及跨服歷史聊天與死亡訊息自動重播功能。

---

## 一、 詳細開關機與切換操作指南

本架構已捨棄會導致 Windows 關機卡死的群組原則（GPO）腳本，改由 **Windows 工作排程器常駐監聽（Watchdog）** 與 **桌面專用關機捷徑** 控管所有生命週期：

### 1. 開機自動接管（Pi 4 ➔ PC 主機）
* **操作方式**：正常按下 PC 主機電源鍵開機並登入 Windows 桌面即可，**無需手動點擊任何程式**。
* **背景運作細節**：
  1. 登入後，`Minecraft Switch Watchdog` 排程任務會透過 `run_hidden.vbs` 在背景靜默啟動 `switch_listener.ps1`（無 CMD 黑框）。
  2. 監聽器等待 8 秒確認網路磁碟機就緒後，自動偵測 NAS 共用目錄是否存在 `to_aorus.flag` 旗標檔，或直接探測 Pi 4（Port `25565`）是否正在開服。
  3. 確認 Pi 4 運行中後，自動在背景執行 `on_startup.bat`：
     * 彈出右下角中文通知：「正在背景將伺服器從 Raspberry Pi 4 切回 PC 主機...」。
     * 透過 SSH 呼叫 Pi 4 執行 `minecraft_switch.sh flush` 強制寫入最新世界存檔。
     * 透過 `robocopy /MIR` 將最新世界存檔同步回本機（自動排除 `session.lock` 與 `DistantHorizons.sqlite*`）。
     * 自動調整本機 `server.properties`（切換為 Port `25566`、開啟 `accepts-transfers=true`）並呼叫 `fix_pc_motd.ps1` 修正彩色 MOTD 標題。
     * 啟動本機 Java 伺服器並透過 `wait_port.ps1` 確認 `25566` 就緒後，同步最新 `playerdata` 並呼叫 Pi 4 執行 `handoff_to_pc`，透過原生 `transfer` 指令將線上玩家無縫傳送回 PC 主機。
     * 延遲 3 秒後呼叫 `replay_chat.ps1 -Action import`，在左下角聊天室重播切換前的歷史對話與死亡訊息。

### 2. 遊戲內指令切換（PC ➔ Pi 4，僅轉移伺服器、不關電腦）
* **操作方式**：玩家在遊戲內聊天室輸入 `servertopi`（不需斜線，直接發送文字即可）。
* **適用情境**：暫時不玩遊戲、想讓電腦專心跑其他重度任務或省電，但電腦本身仍需保持開機。
* **背景運作細節**：
  1. `switch_listener.ps1` 監控本機 `latest.log`，偵測到玩家輸入 `servertopi` 後，在背景無黑框觸發 `on_shutdown.bat`（不帶關機參數）。
  2. 遊戲內發送系統公告提示預載約 150 秒，本機執行 `save-all flush` 並同步世界存檔至 NAS。
  3. SSH 通知 Pi 4 執行 `prestart_pi` 預載地圖，待 Pi 4 Port `25565` 就緒並穩定 60 秒後，同步最後一秒的 `playerdata` 與 `level.dat`。
  4. 呼叫 `replay_chat.ps1 -Action export` 將 PC 端的聊天與死亡紀錄匯出至 NAS 共用檔。
  5. 執行 `transfer <YOUR_DOMAIN> 25565 @a` 將全體玩家無縫轉移至 Pi 4，並關閉本機 `java.exe` 釋放記憶體，PC 保持正常開機。

### 3. 遷移伺服器並關閉電腦（PC ➔ Pi 4 並自動斷電）
* **操作方式**：雙擊桌面上的 **「遷移伺服器並關機」** 捷徑。
* **適用情境**：準備關機休息，但伺服器上仍有朋友在遊玩，或希望伺服器轉移回 Pi 4 維持 24 小時運作。
* **背景運作細節**：
  1. 捷徑透過 `wscript.exe` 呼叫 `run_hidden.vbs` 啟動 `shutdown_pc_with_migration.bat`，傳入 `SHUTDOWN_PC` 參數呼叫 `on_shutdown.bat`。
  2. 完整執行上述玩家轉移、存檔與聊天紀錄同步、以及關閉本機 Java 伺服器的流程（全程無黑框，進度由右下角通知顯示）。
  3. 確認 `migrating.lock` 清除後，自動執行 `shutdown /s /f /t 0` 安全關閉電腦電源。

### 4. 一般 Windows 關機 / 重新啟動
* **操作方式**：直接點擊 Windows 開始功能表的「關機」或「重新啟動」。
* **運作說明**：當本機未運行 Minecraft 伺服器時，系統會直接執行標準關機流程，不會被任何背景腳本攔截或卡在「正在重新啟動」畫面。

---

## 二、 核心元件與檔案結構說明 (`pc_scripts/`)

| 檔案名稱 | 角色定位 | 詳細功能說明 |
| :--- | :--- | :--- |
| **`switch_listener.ps1`** | 常駐監聽守護進程 | 由工作排程器在登入時啟動。負責偵測開機接管條件、監聽遊戲內 `servertopi` / `servertoaorus` 指令，以及偵測 `joined the game` 事件觸發歷史紀錄重播。 |
| **`on_startup.bat`** | Pi 4 ➔ PC 切換腳本 | 負責從 Pi 4 同步存檔、設定 Port `25566` 與 MOTD、啟動本機 Java 伺服器並接回玩家，具備 `migrating.lock` 防重複執行鎖。 |
| **`on_shutdown.bat`** | PC ➔ Pi 4 切換腳本 | 負責世界與玩家資料雙階段熱同步、匯出聊天紀錄、透過 `transfer` 轉移玩家並關閉本機伺服器；支援 `SHUTDOWN_PC` 參數決定是否關閉電腦。 |
| **`shutdown_pc_with_migration.bat`** | 關機捷徑入口 | 呼叫 `on_shutdown.bat SHUTDOWN_PC`，專供桌面關機捷徑使用。 |
| **`replay_chat.ps1`** | 跨服歷史紀錄同步模組 | 過濾後台啟動雜訊，僅提取玩家對話、死亡訊息、成就與 `[系統]` 公告。支援跨服匯出（`export`）與玩家進服私訊重播（`import`）。 |
| **`notify.ps1`** | Windows 系統通知模組 | 內建繁體中文狀態對照表，透過 `System.Windows.Forms.NotifyIcon` 在螢幕右下角顯示非阻斷式氣泡通知。 |
| **`run_hidden.vbs`** | 靜默執行包裝器 | 以 `WScript.Shell` 視窗模式 `0` 啟動批次檔，徹底消除背景執行時彈出 CMD 黑框干擾遊戲畫面的問題。 |
| **`fix_pc_motd.ps1`** | MOTD 編碼修正腳本 | 寫入 Unicode 跳脫序列的彩色雙行伺服器標題，避免 PowerShell 修改 `server.properties` 時破壞特殊符號。 |
| **`auto_sync_mods.ps1`** | 模組自動分類同步器 | 即時監控本機客戶端與伺服器 `mods` 資料夾，自動比對差異並將純客戶端模組同步至 Pi 4 網頁下載目錄。 |