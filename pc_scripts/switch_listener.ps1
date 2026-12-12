$flagToPc = "\\<PI_IP>\nas\minecraft\to_aorus.flag"
$pcLog = "<PC_SERVER_DIR>\logs\latest.log"
$lastTriggered = ""
$lastJoinLine = ""
$lockFile = "C:\mc_scripts\migrating.lock"

Start-Sleep -Seconds 8
$initRunning = Get-Process java -ErrorAction SilentlyContinue
if (-not $initRunning -and -not (Test-Path $lockFile)) {
    if (Test-Path $flagToPc) {
        Remove-Item $flagToPc -Force -ErrorAction SilentlyContinue
        Start-Process "wscript.exe" -ArgumentList '"C:\mc_scripts\run_hidden.vbs" "C:\mc_scripts\on_startup.bat"'
    } else {
        $tcp = New-Object System.Net.Sockets.TcpClient
        try {
            $iar = $tcp.BeginConnect("<PI_IP>", 25565, $null, $null)
            if ($iar.AsyncWaitHandle.WaitOne(1500, $false) -and $tcp.Connected) {
                $tcp.Close()
                Start-Process "wscript.exe" -ArgumentList '"C:\mc_scripts\run_hidden.vbs" "C:\mc_scripts\on_startup.bat"'
            }
        } catch {} finally { if ($tcp) { $tcp.Dispose() } }
    }
}

while ($true) {
    if (-not (Test-Path $lockFile)) {
        $pcRunning = Get-Process java -ErrorAction SilentlyContinue
        if (-not $pcRunning) {
            if (Test-Path $flagToPc) {
                Remove-Item $flagToPc -Force -ErrorAction SilentlyContinue
                Start-Process "wscript.exe" -ArgumentList '"C:\mc_scripts\run_hidden.vbs" "C:\mc_scripts\on_startup.bat"'
            }
        } else {
            if (Test-Path $pcLog) {
                $lines = Get-Content $pcLog -Tail 8 -ErrorAction SilentlyContinue
                foreach ($line in $lines) {
                    if ($line -match "\[Server thread/INFO\]: ([A-Za-z0-9_]+) joined the game" -and $line -ne $lastJoinLine) {
                        $lastJoinLine = $line
                        $playerName = $matches[1]
                        Start-Sleep -Seconds 1
                        & "C:\mc_scripts\replay_chat.ps1" -Action import -TargetPlayer $playerName
                    }
                    elseif ($line.Contains("INFO]: [") -and -not $line.Contains("[Rcon]") -and -not $line.Contains("[Server]")) {
                        if ($line.Contains("servertopi") -and $line -ne $lastTriggered) {
                            $lastTriggered = $line
                            Start-Process "wscript.exe" -ArgumentList '"C:\mc_scripts\run_hidden.vbs" "C:\mc_scripts\on_shutdown.bat"'
                        } elseif ($line.Contains("servertoaorus") -and $line -ne $lastTriggered) {
                            $lastTriggered = $line
                            $msg = 'say ' + [char]0x00A7 + '6[' + [char]0x00A7 + 'e' + [char]0x7CFB + [char]0x7D71 + [char]0x00A7 + '6] ' + [char]0x00A7 + 'f' + [char]0x76EE + [char]0x524D + [char]0x5DF2 + [char]0x7D93 + [char]0x5728 + ' ' + [char]0x00A7 + 'bAorus 7900X ' + [char]0x00A7 + 'f' + [char]0x4E3B + [char]0x6A5F + [char]0x4E0A + [char]0x904B + [char]0x884C + [char]0x56C9 + [char]0xFF01
                            & "C:\mc_scripts\send_rcon.ps1" $msg
                        }
                    }
                }
            }
        }
    }
    Start-Sleep -Seconds 1
}