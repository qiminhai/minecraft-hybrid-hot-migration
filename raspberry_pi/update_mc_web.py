import os, glob

srv = sorted([os.path.basename(f) for f in glob.glob("/var/www/html/mods/server/*.jar")])
cli = sorted([os.path.basename(f) for f in glob.glob("/var/www/html/mods/client_only/*.jar")])

html = """<!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>進擊的巨人 Minecraft 1.21.1 模組下載中心</title>
<style>
  body { font-family: "Microsoft JhengHei", sans-serif; background: #181a1b; color: #e8e6e3; max-width: 800px; margin: 40px auto; padding: 0 20px; line-height: 1.6; }
  h1 { color: #55ff55; border-bottom: 2px solid #333; padding-bottom: 10px; }
  h2 { color: #ffaa00; margin-top: 30px; }
  .box { background: #222526; padding: 15px 20px; border-radius: 8px; border: 1px solid #383c3e; }
  ul { list-style: none; padding: 0; }
  li { padding: 8px 0; border-bottom: 1px solid #2e3234; }
  li:last-child { border-bottom: none; }
  a { color: #55ffff; text-decoration: none; font-weight: bold; }
  a:hover { text-decoration: underline; color: #ffffff; }
  .tag { background: #2d4d2d; color: #88ff88; padding: 2px 8px; border-radius: 4px; font-size: 0.85em; margin-right: 8px; }
  .tag-opt { background: #4d3d2d; color: #ffcc88; padding: 2px 8px; border-radius: 4px; font-size: 0.85em; margin-right: 8px; }
</style>
</head>
<body>
  <h1>⚔ 帕拉迪島調查兵團 — 模組下載中心</h1>
  <p>伺服器位址：<strong>your-domain.duckdns.org</strong>（遊戲版本：<strong>Fabric 1.21.1</strong>）</p>
  <p>安裝方式：將下方所有「必裝模組」下載後，放入電腦的 <code>%appdata%\\.minecraft\\mods</code> 資料夾即可。</p>

  <h2>1. 伺服器必裝模組（所有玩家皆須安裝）</h2>
  <div class="box"><ul>
"""
for f in srv:
    html += f'    <li><span class="tag">必裝</span><a href="server/{f}" download>{f}</a></li>\n'

html += """  </ul></div>

  <h2>2. 純客戶端推薦模組（自由選裝，提升視角與畫質體驗）</h2>
  <div class="box"><ul>
"""
for f in cli:
    html += f'    <li><span class="tag-opt">選裝</span><a href="client_only/{f}" download>{f}</a></li>\n'

html += """  </ul></div>

  <h2>3. 繁體中文漢化資源包（進服會自動下載，亦可手動備用）</h2>
  <div class="box"><ul>
    <li><span class="tag-opt">資源包</span><a href="../aot_zhtw.zip" download>aot_zhtw.zip（進擊的巨人 繁體中文語言包）</a></li>
  </ul></div>
</body>
</html>
"""

with open("/var/www/html/mods/index.html", "w", encoding="utf-8") as out:
    out.write(html)

# 在子目錄放入空白擋板 index.html，防止直接開啟 /mods/server/ 或 /mods/client_only/ 探測檔案
open("/var/www/html/mods/client_only/index.html", "w").close()
print("已成功更新安全超連結首頁：/var/www/html/mods/index.html")