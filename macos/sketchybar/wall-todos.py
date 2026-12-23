#!/usr/bin/env python3 -I
"""Pone <imagen> como fondo en TODOS los Spaces de yabai de una vez.

AppleScript ("tell every desktop") solo toca el Space visible de cada pantalla; el
resto se actualizaba recién al visitarlo. Esto escribe la elección directo en el
índice de com.apple.wallpaper (por UUID de Space y pantalla) y reinicia
WallpaperAgent para que lo relea. Uso: wall-todos.py /ruta/imagen.png
"""
import copy, fcntl, json, os, plistlib, subprocess, sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import quote

INDEX = Path.home() / "Library/Application Support/com.apple.wallpaper/Store/Index.plist"
img = Path(sys.argv[1]).resolve()
url = "file://" + quote(str(img))

# Alt+Shift+W lanza esto en segundo plano: un lock evita que dos h/l seguidos se pisen
lock = open(Path.home() / ".cache/wall.lock", "w")
fcntl.flock(lock, fcntl.LOCK_EX)
if Path.home().joinpath(".cache/wall").read_text().strip() != str(img):
    sys.exit(0)   # mientras esperaba el lock ya se eligió otro fondo

d = plistlib.load(INDEX.open("rb"))
config = plistlib.dumps({"type": "imageFile", "url": {"relative": url}}, fmt=plistlib.FMT_BINARY)
now = datetime.now(timezone.utc).replace(tzinfo=None)
desktop = {"LastSet": now, "LastUse": now, "Content": {
    "Choices": [{"Provider": "com.apple.wallpaper.choice.image", "Files": [], "Configuration": config}],
    "Shuffle": "$null", "EncodedOptionValues": "$null"}}
idle_default = d["AllSpacesAndDisplays"].get("Idle")

yabai = os.path.expanduser("~/.local/bin/yabai")
spaces = json.loads(subprocess.run([yabai, "-m", "query", "--spaces"], capture_output=True, text=True).stdout or "[]")
displays = list(d.get("Displays", {}).keys())

# El Space original de cada pantalla tiene UUID vacío: su fondo vive en d["Spaces"][""]
for s in spaces:
    entry = d["Spaces"].setdefault(s.get("uuid", ""), {})
    for slot in [entry.setdefault("Default", {})] + [entry.setdefault("Displays", {}).setdefault(k, {}) for k in displays]:
        slot["Type"] = "individual"
        slot["Desktop"] = copy.deepcopy(desktop)
        if idle_default and "Idle" not in slot:
            slot["Idle"] = copy.deepcopy(idle_default)

tmp = INDEX.with_suffix(".tmp")
plistlib.dump(d, tmp.open("wb"), fmt=plistlib.FMT_BINARY)
os.replace(tmp, INDEX)
subprocess.run(["killall", "WallpaperAgent"], capture_output=True)
