$p = "<PC_SERVER_DIR>\server.properties"
$motd = 'motd=\u00A72\u00A7l\u3010\u9032\u64CA\u7684\u5DE8\u4EBA\u3011\u00A7f\u30D1\u30E9\u30C7\u30A3\u5CF6\u8ABF\u67FB\u5175\u56E3 \u00A7a[AORUS 7900X]\n\u00A76\u2694 \u5FC3\u81D3\u3092\u6367\u3052\u3088\uFF01\u737B\u51FA\u5FC3\u81DF\u5427\uFF01 \u00A77\u7ACB\u4F53\u6A5F\u52D5\u88C5\u7F6E \u2022 \u4E5D\u5927\u5DE8\u4EBA'
$newLines = foreach ($line in (Get-Content $p -Encoding UTF8)) {
    if ($line -match '^motd=') { $motd } else { $line }
}
[System.IO.File]::WriteAllLines($p, $newLines, [System.Text.UTF8Encoding]::new($false))
