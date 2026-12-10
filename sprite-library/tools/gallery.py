#!/usr/bin/env python3
"""Turn the rendered sprite sheets into the gallery page.

    python3 gallery.py <rendered dir with manifest.json> <site dir>

Writes <site>/index.html, <site>/sprites.json and one pack per game (<site>/p<n>.json: each sheet as a
lossless WebP data URI), so the page is a handful of files.
"""
import base64, io, json, sys, pathlib
from PIL import Image

src, site = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
site.mkdir(parents=True, exist_ok=True)
packs = {}
items = json.loads((src / "manifest.json").read_text())
out = []
for i, m in enumerate(items):
    png = src / m["file"]
    if not png.exists():
        continue
    buf = io.BytesIO()
    Image.open(png).save(buf, "WEBP", lossless=True, method=6)
    games = list(dict.fromkeys(x["game"] for x in items))
    pack = f"p{games.index(m['game'])}.json"
    packs.setdefault(pack, {})[m["id"]] = "data:image/webp;base64," + base64.b64encode(buf.getvalue()).decode()
    out.append({"id": m["id"], "game": m["game"], "name": m["name"], "group": m["group"], "w": m["w"], "h": m["h"],
                "frames": m["frames"], "fps": round(m["fps"], 3), "scale": m["scale"], "pack": pack})
for name, d in packs.items():
    (site / name).write_text(json.dumps(d, separators=(",", ":")))
(site / "sprites.json").write_text(json.dumps(out, separators=(",", ":")))
page = (pathlib.Path(__file__).parent / "gallery.html").read_text()
(site / "index.html").write_text(page)
print(len(out), "sprites")
