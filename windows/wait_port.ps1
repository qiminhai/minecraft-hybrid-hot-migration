param([string]$TargetHost, [int]$Port, [int]$TimeoutSec = 120)
$sw = [Diagnostics.Stopwatch]::StartNew()
while ($sw.Elapsed.TotalSeconds -lt $TimeoutSec) {
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $ar = $tcp.BeginConnect($TargetHost, $Port, $null, $null)
        if ($ar.AsyncWaitHandle.WaitOne(500, $false) -and $tcp.Connected) {
            $tcp.Close()
            Start-Sleep -Seconds 5
            exit 0
        }
        $tcp.Close()
    } catch {}
    Start-Sleep -Seconds 1
}
exit 1
