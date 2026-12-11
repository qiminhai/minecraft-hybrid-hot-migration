param([string]$Command)
try {
    $tcp = New-Object System.Net.Sockets.TcpClient("127.0.0.1", 25575)
    $stream = $tcp.GetStream()
    function Send-Pkt([int]$id, [int]$type, [string]$payload) {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
        $len = 4 + 4 + $bytes.Length + 2
        $buf = New-Object byte[] ($len + 4)
        [BitConverter]::GetBytes($len).CopyTo($buf, 0)
        [BitConverter]::GetBytes($id).CopyTo($buf, 4)
        [BitConverter]::GetBytes($type).CopyTo($buf, 8)
        $bytes.CopyTo($buf, 12)
        $stream.Write($buf, 0, $buf.Length)
        $resp = New-Object byte[] 1024
        $null = $stream.Read($resp, 0, $resp.Length)
    }
    Send-Pkt 1 3 "YOUR_RCON_PASSWORD"
    Send-Pkt 2 2 $Command
    $tcp.Close()
} catch {}
