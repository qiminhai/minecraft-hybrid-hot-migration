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
            f'<a class="dl" href="{href}" download>漎?銝?</a></li>'
        )
    return "\n".join(items)

server_mods_html = get_jar_items(SERVER_DIR, "server", "tag-r", "敹?")
client_mods_html = get_jar_items(CLIENT_DIR, "client_only", "tag-o", "?貉?")

html_template = """<!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>?脫??楊鈭箝??羲撜嗉矽?亙??/title>
<link rel="icon" type="image/png" href="favicon.png?v=2">
<link rel="stylesheet" href="style.css?v=3">
</head>
<body>

<div class="banner">
  <img src="favicon.png?v=2" width="68" height="68" style="border-radius:8px;box-shadow:0 4px 12px rgba(0,0,0,0.6);" alt="?芰銋蕉">
  <div>
    <h1>撣?餈芸雀隤踵?萄? ??鞈???蝯虫葉敹?/h1>
    <div class="motto">?? 敹????嚗?箏??嚗???Minecraft Fabric 1.21.1<span class="jp-quote">???格?犖憿???箝??色艾???急???????????撜嗉矽?餃??/span></div>
  </div>
</div>

<div class="status-card">
  <div>
    <span class="dot" id="dot"></span><strong id="st">?菜葫銝?..</strong>
    <span class="badge" id="nd">--</span>
    <div id="pl" style="margin-top:8px;"></div>
  </div>
  <div style="text-align:right;">
    <small style="color:#9ca3af;">???萄??// ONLINE</small>
    <div style="font-size:1.35em;font-weight:bold;color:#4ade80;" id="cnt">- / -</div>
  </div>
</div>

<div class="ip-bar">
  <div>摨扳??芥?臬? (SERVER IP)嚗?code style="font-size:1.05em;">your-server.duckdns.org</code></div>
  <button class="btn" onclick="cp()">?? 摨扳??喋???/button>
</div>

<h2><img src="emblems/emblem1.jpeg" class="aot-emblem" style="border-radius:6px;object-fit:cover;">1. 隤踵?萄??乩?蝪∩???擃????span class="jp-sub">?洵銝雿嚗?憭矽?颯蝡?璈???/span></h2>
<div class="box">
  <p style="margin-top:0;">?祆??∠<strong>?蜓璈?抒?瑞宏?嗆?</strong>嚗像??24H 蝭?賣?璈???舐蝮怠?? Ryzen 9 7900X 擃??賭蜓璈???/p>
  <div class="grid">
    <div class="g-item"><h3>????撣?餈芸雀</h3>銝颱??蝝Ｗ??整?strong>蝣潮?喲??箄楚</strong>?脣撣?餈芸雀嚗?????撌冽璉格?嚗?撜嗅撠??strong>餈??單</strong>??喳?銝颱???/div>
    <div class="g-item"><h3>?? 蝡?璈? (ODM)</h3>???戎?????<kbd>R</kbd> 鋆‵嚗?敹?皞憛? <kbd>G</kbd> / <kbd>H</kbd> 撠?券嚗?kbd>A</kbd>/<kbd>D</kbd> ?啁??箇嚗?kbd>蝛箇??/kbd> ?游??行??敺銝??畾箝?/div>
    <div class="g-item"><h3>?? 蝜潭銋之撌其犖</h3>?函征???賢??∪撌其犖??擃雯??撠葆蝎??寞??畾?瘞?銵?菜釣撠??瘜典?????嚗?舐匱?輸脫?嚗?憭批?撌其犖銋???/div>
    <div class="g-item"><h3>??撌其犖霈澈????/h3>??<kbd>B</kbd> ?澈撌其犖嚗???<kbd>B</kbd> 敺?ａ??kbd>Shift</kbd> 閫?嚗?<kbd>X</kbd>/<kbd>C</kbd>/<kbd>V</kbd> ?賣??賬?憭拙恕??<code>servertoaorus</code> ?臬????銝餅???/div>
  </div>
</div>

<h2><img src="emblems/emblem2.jpeg" class="aot-emblem" style="border-radius:6px;object-fit:cover;">2. ?萄?敹?璅∠?嚗??<code style="color:#93c5fd;">%appdata%\.minecraft\mods</code><button class="copy-path-btn" onclick="cpPath(this)">?? 銴ˊ頝臬?</button>嚗?span class="jp-sub">?洵鈭?蝯佗??萄?嗅?鋆???/span></h2>
<div class="box">
  <ul>
__SERVER_MODS__
  </ul>
</div>

<h2><img src="emblems/emblem3.jpeg" class="aot-emblem" style="border-radius:6px;object-fit:cover;">3. 蝝恥?嗥垢閬死鋆撥嚗?梢鋆?<span class="jp-sub">?洵銝有皜穿?蝡?閬??∪撐??/span></h2>
<div class="box">
  <ul>
__CLIENT_MODS__
  </ul>
</div>

<h2><img src="emblems/emblem4.jpeg" class="aot-emblem" style="border-radius:6px;object-fit:cover;">4. 隤踵?萄?蝜?銝剜?瞍Ｗ?鞈???span class="jp-sub">?洵???莎??具??Ｗ???/span></h2>
<div class="box">
  <ul>
    <li><div><span class="tag-o">瞍Ｗ???/span><a class="link" href="../AOT_zh_TW.zip" download>AOT_zh_TW.zip嚗脫??楊鈭箇?擃葉??閮??</a></div><a class="dl" href="../AOT_zh_TW.zip" download>漎?銝?</a></li>
  </ul>
</div>

<script>
function cpPath(btn){
  navigator.clipboard.writeText("%appdata%\\.minecraft\\mods");
  const old = btn.textContent;
  btn.textContent = "??撌脰?鋆質楝敺?";
  setTimeout(() => btn.textContent = old, 2000);
}
function cp(){
  navigator.clipboard.writeText("your-server.duckdns.org");
  const b = document.querySelector(".btn");
  b.textContent = "??撌脰?鋆踝?";
  setTimeout(() => b.textContent = "?? 摨扳??喋???, 2000);
}
async function load(){
  try {
    const d = await (await fetch("status.json?t=" + Date.now())).json();
    document.getElementById("dot").className = "dot " + (d.online ? "on" : "off");
    document.getElementById("st").textContent = d.online ? "隡箸??典蝺?銵葉" : "蝬剛風???葉";
    document.getElementById("nd").textContent = d.node;
    document.getElementById("cnt").textContent = d.now + " / " + d.max;
    document.getElementById("pl").innerHTML = d.players.length
      ? d.players.map(p => `<span class="p-avatar" data-name="${p}"><img src="avatars/${p}.png" onerror="this.onerror=null;this.src='avatars/default.png'"></span>`).join("")
      : "<small style='color:#6b7280'>?桀?撠??函?</small>";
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

print("蝬脤?撌脣??湧?撱箔蒂??摰?嚗?)

