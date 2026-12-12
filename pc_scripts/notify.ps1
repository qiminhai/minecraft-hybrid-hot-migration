param([string]$Code)
$map = @{
    "start_to_pc"   = @("Minecraft 熱遷移", "正在背景將伺服器從 Raspberry Pi 4 切回 AORUS 7900X...")
    "err_to_pc"     = @("Minecraft 啟動失敗", "本機伺服器未能在 45 秒內就緒，已中止切換。")
    "done_to_pc"    = @("Minecraft 切換完成", "伺服器已無縫切回 AORUS 7900X 主機運行！")
    "start_to_pi"   = @("Minecraft 熱遷移", "收到 servertopi 指令，正在背景將伺服器轉移至 Pi 4 (約 150 秒)...")
    "start_shutdown"= @("Minecraft 關機遷移", "正在背景轉移玩家至 Pi 4 (約 150 秒)，完成後將自動關閉電腦...")
    "done_to_pi"    = @("Minecraft 遷移完成", "玩家已無縫轉移至 Pi 4，本機伺服器已關閉！")
    "done_shutdown" = @("Minecraft 關機遷移完成", "玩家已轉移至 Pi 4，電腦即將自動關機...")
}
$info = if ($map.ContainsKey($Code)) { $map[$Code] } else { @("Minecraft 系統通知", $Code) }
Add-Type -AssemblyName System.Windows.Forms
$n = New-Object System.Windows.Forms.NotifyIcon
$n.Icon = [System.Drawing.SystemIcons]::Information
$n.Visible = $true
$n.ShowBalloonTip(5000, $info[0], $info[1], [System.Windows.Forms.ToolTipIcon]::Info)
Start-Sleep -Seconds 5
$n.Dispose()