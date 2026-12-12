param(
    [string]$Action = "export",
    [string]$TargetPlayer = "@a",
    [string]$LogPath = "<PC_SERVER_DIR>\logs\latest.log",
    [string]$NasChat = "\\<PI_IP>\nas\minecraft\chat_history.txt"
)

$exclude = "Starting minecraft server|Loading properties|Default game type|Generating keypair|Starting GS4|Starting remote control|Thread RCON|Preparing level|Preparing start region|Time elapsed|Done \(|For help, type|Stopping the server|Stopping server|Saving chunks|Saving players|Saving the game|Saved the game|ThreadedAnvilChunkStorage|lost connection:|logged in with entity id|left the game|joined the game|UUID of player|Can't keep up!|Moved too quickly|Fetching packet|--- 歷史聊天與死亡紀錄 ---|----------------------------"

if ($Action -eq "export") {
    if (Test-Path $LogPath) {
        $lines = Get-Content $LogPath -Tail 200 -Encoding UTF8 | Where-Object {
            $_ -match "\[Server thread/INFO\]: " -and $_ -notmatch $exclude
        } | Select-Object -Last 15
        $clean = $lines | ForEach-Object { $_ -replace "^.*?\[Server thread/INFO\]: ", "" }
        [System.IO.File]::WriteAllLines($NasChat, $clean, [System.Text.UTF8Encoding]::new($false))
    }
}
elseif ($Action -eq "import") {
    # 優先從本機最新日誌抓取，若無則讀取 NAS 跨服紀錄
    $history = @()
    if (Test-Path $LogPath) {
        $lines = Get-Content $LogPath -Tail 200 -Encoding UTF8 | Where-Object {
            $_ -match "\[Server thread/INFO\]: " -and $_ -notmatch $exclude
        } | Select-Object -Last 15
        $history = $lines | ForEach-Object { $_ -replace "^.*?\[Server thread/INFO\]: ", "" }
    }
    if ($history.Count -eq 0 -and (Test-Path $NasChat)) {
        $history = Get-Content $NasChat -Encoding UTF8
    }
    if ($history.Count -gt 0) {
        & "C:\mc_scripts\send_rcon.ps1" "tellraw $TargetPlayer {`"text`":`"--- 歷史聊天與死亡紀錄 ---`",`"color`":`"dark_gray`"}"
        foreach ($msg in $history) {
            if ($msg.Trim() -ne "") {
                $escaped = $msg.Replace('\', '\\').Replace('"', '\"')
                & "C:\mc_scripts\send_rcon.ps1" "tellraw $TargetPlayer {`"text`":`"$escaped`",`"color`":`"gray`"}"
            }
        }
        & "C:\mc_scripts\send_rcon.ps1" "tellraw $TargetPlayer {`"text`":`"----------------------------`",`"color`":`"dark_gray`"}"
    }
}