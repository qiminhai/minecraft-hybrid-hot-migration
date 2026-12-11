$clientDir = "$env:APPDATA\.minecraft\mods"
$serverDir = "D:\mc_aot_pc\mods"
$sshKey = "C:\Users\YOUR_USER\.ssh\id_ed25519"
$piHost = "pi@YOUR_PI_IP"

function Sync-ModsToWeb {
    # 1. 確保遠端資料夾結構存在
    ssh -i $sshKey -o StrictHostKeyChecking=no $piHost "sudo mkdir -p /var/www/html/mods/client_only && sudo chown -R pi:pi /var/www/html/mods/client_only" 2>$null

    # 2. 比對並增量上傳純客戶端模組，同時刪除遠端已移除的舊純客戶端模組
    $serverNames = if (Test-Path $serverDir) { (Get-ChildItem "$serverDir\*.jar").Name } else { @() }
    $clientFiles = if (Test-Path $clientDir) { Get-ChildItem "$clientDir\*.jar" | Where-Object { $serverNames -notcontains $_.Name } } else { @() }
    $clientNames = $clientFiles.Name

    # 取得遠端現有純客戶端檔案清單
    $remoteRaw = ssh -i $sshKey -o StrictHostKeyChecking=no $piHost "ls -1 /var/www/html/mods/client_only/*.jar 2>/dev/null"
    $remoteNames = $remoteRaw | ForEach-Object { Split-Path $_ -Leaf }

    # 上傳新增的純客戶端模組
    foreach ($file in $clientFiles) {
        if ($remoteNames -notcontains $file.Name) {
            scp -i $sshKey -o StrictHostKeyChecking=no $file.FullName "${piHost}:/var/www/html/mods/client_only/" 2>$null
        }
    }

    # 刪除遠端多餘的舊純客戶端模組
    foreach ($rName in $remoteNames) {
        if ($rName -and ($clientNames -notcontains $rName)) {
            ssh -i $sshKey -o StrictHostKeyChecking=no $piHost "rm -f '/var/www/html/mods/client_only/$rName'" 2>$null
        }
    }

    # 3. 觸發 Pi 4 自動更新 index.html 與權限
    ssh -i $sshKey -o StrictHostKeyChecking=no $piHost "sudo python3 ~/update_mc_web.py && sudo chmod -R o+rX /var/www/html/mods /mnt/ssd/minecraft/mods" 2>$null
}

# 啟動時先執行一次完整同步
Sync-ModsToWeb

# 建立 FileSystemWatcher 即時監控本機客戶端與伺服器 mods 資料夾
$watchers = @()
foreach ($path in @($clientDir, $serverDir)) {
    if (Test-Path $path) {
        $w = New-Object System.IO.FileSystemWatcher
        $w.Path = $path
        $w.Filter = "*.jar"
        $w.IncludeSubdirectories = $false
        $w.EnableRaisingEvents = $true
        $watchers += $w
    }
}

$lastSync = [DateTime]::MinValue
while ($true) {
    $changed = $false
    foreach ($w in $watchers) {
        $res = $w.WaitForChanged([System.IO.WatcherChangeTypes]::All, 500)
        if (-not $res.TimedOut) { $changed = $true }
    }
    if ($changed -and ((Get-Date) - $lastSync).TotalSeconds -gt 3) {
        Start-Sleep -Seconds 2
        Sync-ModsToWeb
        $lastSync = Get-Date
    }
}
