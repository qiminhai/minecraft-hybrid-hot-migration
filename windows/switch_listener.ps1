$flagToPc = "\\YOUR_PI_IP\nas\minecraft\to_aorus.flag"
$pcLog = "D:\mc_aot_pc\logs\latest.log"
$lastTriggered = ""

while ($true) {
    $pcRunning = Get-Process java -ErrorAction SilentlyContinue

    if (-not $pcRunning) {
        if (Test-Path $flagToPc) {
            Remove-Item $flagToPc -Force -ErrorAction SilentlyContinue
            & "C:\Windows\System32\GroupPolicy\Machine\Scripts\Startup\on_startup.bat"
        }
    } else {
        if (Test-Path $pcLog) {
            $lines = Get-Content $pcLog -Tail 5 -ErrorAction SilentlyContinue
            foreach ($line in $lines) {
                if ($line.Contains("INFO]: [") -and -not $line.Contains("[Rcon]") -and -not $line.Contains("[Server]")) {
                    if ($line.Contains("servertopi") -and $line -ne $lastTriggered) {
                        $lastTriggered = $line
                        & "C:\Windows\System32\GroupPolicy\Machine\Scripts\Shutdown\on_shutdown.bat"
                    } elseif ($line.Contains("servertoaorus") -and $line -ne $lastTriggered) {
                        $lastTriggered = $line
                        $msg = 'say ' + [char]0x00A7 + '6[' + [char]0x00A7 + 'e' + [char]0x7CFB + [char]0x7D71 + [char]0x00A7 + '6] ' + [char]0x00A7 + 'f' + [char]0x76EE + [char]0x524D + [char]0x5DF2 + [char]0x7D93 + [char]0x5728 + ' ' + [char]0x00A7 + 'bAorus 7900X ' + [char]0x00A7 + 'f' + [char]0x4E3B + [char]0x6A5F + [char]0x4E0A + [char]0x904B + [char]0x884C + [char]0x56C9 + [char]0xFF01
                        & "C:\mc_scripts\send_rcon.ps1" $msg
                    }
                }
            }
        }
    }
    Start-Sleep -Seconds 1
}
