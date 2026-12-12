import os, json, base64, urllib.request, io
from PIL import Image

AVATAR_DIR = "/var/www/html/mods/avatars"
os.makedirs(AVATAR_DIR, exist_ok=True)

def crop_head_from_skin(skin_bytes, save_path):
    img = Image.open(io.BytesIO(skin_bytes)).convert("RGBA")
    face = img.crop((8, 8, 16, 16))
    if img.height >= 64:
        hat = img.crop((40, 8, 48, 16))
        face.paste(hat, (0, 0), hat)
    face = face.resize((32, 32), Image.Resampling.NEAREST)
    face.save(save_path, "PNG")
    os.chmod(save_path, 0o644)

def sync_player_avatar(player_name):
    out_file = os.path.join(AVATAR_DIR, f"{player_name}.png")
    if os.path.exists(out_file):
        return

    # 1. ?岫?? Mojang 甇???迂 API ?? UUID ???    try:
        u_req = urllib.request.urlopen(f"https://api.mojang.com/users/profiles/minecraft/{player_name}", timeout=3)
        uuid_str = json.loads(u_req.read().decode("utf-8")).get("id")
        if uuid_str:
            p_req = urllib.request.urlopen(f"https://sessionserver.mojang.com/session/minecraft/profile/{uuid_str}", timeout=3)
            prof = json.loads(p_req.read().decode("utf-8"))
            for prop in prof.get("properties", []):
                if prop.get("name") == "textures":
                    tex_json = json.loads(base64.b64decode(prop["value"]).decode("utf-8"))
                    skin_url = tex_json["textures"]["SKIN"]["url"]
                    crop_head_from_skin(urllib.request.urlopen(skin_url, timeout=3).read(), out_file)
                    return
    except Exception:
        pass

    # 2. ?岫敺?LittleSkin 憭蔭?株?蝡???    try:
        csl_req = urllib.request.urlopen(f"https://littleskin.cn/csl/{player_name}.json", timeout=3)
        skins = json.loads(csl_req.read().decode("utf-8")).get("skins", {})
        if skins:
            tex_hash = list(skins.values())[0]
            skin_url = f"https://littleskin.cn/textures/{tex_hash}"
            crop_head_from_skin(urllib.request.urlopen(skin_url, timeout=3).read(), out_file)
            return
    except Exception:
        pass

