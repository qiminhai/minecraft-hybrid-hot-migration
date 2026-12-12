import os

MOD_BASE = "/var/www/html/mods"
SERVER_DIR = os.path.join(MOD_BASE, "server")
CLIENT_DIR = os.path.join(MOD_BASE, "client_only")

def get_jar_items(directory, rel_prefix, tag_class, tag_text):
    if not os.path.exists(directory):
        return ""
    files = sorted([f for f in os.listdir(directory) if f.endswith(".jar")])
    items = []
    for f in files:
        href = f"{rel_prefix}/{f}"
        items.append(
            f'<li><div><span class="{tag_class}">{tag_text}</span>'
            f'<a class="link" href="{href}" download>{f}</a></div>'
            f'<a class="dl" href="{href}" download>⬇ 下載</a></li>'
        )
    return "\n".join(items)

server_mods_html = get_jar_items(SERVER_DIR, "server", "tag-r", "必裝")
client_mods_html = get_jar_items(CLIENT_DIR, "client_only", "tag-o", "選裝")

html_template = """<!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>【進擊的巨人】帕拉迪島調查兵團</title>
<link rel="icon" type="image/png" href="favicon.png?v=2">
<link rel="stylesheet" href="style.css?v=3">
</head>
<body>

<div class="banner">
  <img src="favicon.png?v=2" width="68" height="68" style="border-radius:8px;box-shadow:0 4px 12px rgba(0,0,0,0.6);" alt="自由之翼">
  <div>
    <h1>帕拉迪島調查兵團 — 資訊與補給中心</h1>
    <div class="motto">⚔️ 心臓を捧げよ！献出心臟吧！ • Minecraft Fabric 1.21.1<span class="jp-quote">「その日、人類は思い出した……ヤツらに支配されていた恐怖を」— パラディ島調査兵団</span></div>
  </div>
</div>

<div class="status-card">
  <div>
    <span class="dot" id="dot"></span><strong id="st">偵測中...</strong>
    <span class="badge" id="nd">--</span>
    <div id="pl" style="margin-top:8px;"></div>
  </div>
  <div style="text-align:right;">
    <small style="color:#9ca3af;">生存兵団員 // ONLINE</small>
    <div style="font-size:1.35em;font-weight:bold;color:#4ade80;" id="cnt">- / -</div>
  </div>
</div>

<div class="ip-bar">
  <div>座標リンク先 (SERVER IP)：<code style="font-size:1.05em;">qiminhai.duckdns.org</code></div>
  <button class="btn" onclick="cp()">📋 座標コピー</button>
</div>

<h2><img src="emblems/emblem1.jpeg" class="aot-emblem" style="border-radius:6px;object-fit:cover;">1. 調查兵團入伍簡介與立體機動攻略<span class="jp-sub">【第一作戦：壁外調査と立体機動】</span></h2>
<div class="box">
  <p style="margin-top:0;">本服採用<strong>雙主機智慧熱遷移架構</strong>（平日 24H 節能掛機，團戰可無縫切換至 Ryzen 9 7900X 高效能主機）。</p>
  <div class="grid">
    <div class="g-item"><h3>⚓ 前往帕拉迪島</h3>主世界探索尋找「<strong>碼頭傳送門遺跡</strong>」進入帕拉迪島（三道城牆與巨木森林）；島內尋找「<strong>返回石柱</strong>」可傳回主世界。</div>
    <div class="g-item"><h3>🪝 立體機動 (ODM)</h3>背包備妥刀刃後按 <kbd>R</kbd> 裝填；準心對準方塊按 <kbd>G</kbd> / <kbd>H</kbd> 射出錨鉤，<kbd>A</kbd>/<kbd>D</kbd> 環繞擺盪，<kbd>空白鍵</kbd> 噴射瓦斯瞄準後頸一擊必殺。</div>
    <div class="g-item"><h3>💉 繼承九大巨人</h3>用空針筒抽取無垢巨人「脊髓液」，對帶粒子特效的特殊村民潛行右鍵注射（或自注後吃掉村民）即可繼承進擊／超大型巨人之力。</div>
    <div class="g-item"><h3>⚡ 巨人變身與切換</h3>按 <kbd>B</kbd> 化身巨人（再按 <kbd>B</kbd> 後頸探頭、<kbd>Shift</kbd> 解除），<kbd>X</kbd>/<kbd>C</kbd>/<kbd>V</kbd> 施放技能。聊天室打 <code>servertoaorus</code> 可喚醒高效能主機。</div>
  </div>
</div>

<h2><img src="emblems/emblem2.jpeg" class="aot-emblem" style="border-radius:6px;object-fit:cover;">2. 兵團必裝模組（放入 <code style="color:#93c5fd;">%appdata%\.minecraft\mods</code><button class="copy-path-btn" onclick="cpPath(this)">📋 複製路徑</button>）<span class="jp-sub">【第二補給：兵団制式装備】</span></h2>
<div class="box">
  <ul>
__SERVER_MODS__
  </ul>
</div>

<h2><img src="emblems/emblem3.jpeg" class="aot-emblem" style="border-radius:6px;object-fit:cover;">3. 純客戶端視覺補強（自由選裝）<span class="jp-sub">【第三観測：立体視覚拡張】</span></h2>
<div class="box">
  <ul>
__CLIENT_MODS__
  </ul>
</div>

<h2><img src="emblems/emblem4.jpeg" class="aot-emblem" style="border-radius:6px;object-fit:cover;">4. 調查兵團繁體中文漢化資源包<span class="jp-sub">【第四記録：エルディア古文書】</span></h2>
<div class="box">
  <ul>
    <li><div><span class="tag-o">漢化包</span><a class="link" href="../AOT_zh_TW.zip" download>AOT_zh_TW.zip（進擊的巨人繁體中文語言包）</a></div><a class="dl" href="../AOT_zh_TW.zip" download>⬇ 下載</a></li>
  </ul>
</div>

<script>
function cpPath(btn){
  navigator.clipboard.writeText("%appdata%\\.minecraft\\mods");
  const old = btn.textContent;
  btn.textContent = "✅ 已複製路徑！";
  setTimeout(() => btn.textContent = old, 2000);
}
function cp(){
  navigator.clipboard.writeText("qiminhai.duckdns.org");
  const b = document.querySelector(".btn");
  b.textContent = "✅ 已複製！";
  setTimeout(() => b.textContent = "📋 座標コピー", 2000);
}
async function load(){
  try {
    const d = await (await fetch("status.json?t=" + Date.now())).json();
    document.getElementById("dot").className = "dot " + (d.online ? "on" : "off");
    document.getElementById("st").textContent = d.online ? "伺服器在線運行中" : "維護或切換中";
    document.getElementById("nd").textContent = d.node;
    document.getElementById("cnt").textContent = d.now + " / " + d.max;
    document.getElementById("pl").innerHTML = d.players.length
      ? d.players.map(p => `<span class="p-avatar" data-name="${p}"><img src="avatars/${p}.png" onerror="this.onerror=null;this.src='avatars/default.png'"></span>`).join("")
      : "<small style='color:#6b7280'>目前尚無隊員在線</small>";
  } catch(e) {}
}
load();
setInterval(load, 15000);
</script>
</body>
</html>
"""

final_html = html_template.replace("__SERVER_MODS__", server_mods_html).replace("__CLIENT_MODS__", client_mods_html)
with open(os.path.join(MOD_BASE, "index.html"), "w", encoding="utf-8") as f:
    f.write(final_html)

print("網頁已完整重建並升級完成！")
