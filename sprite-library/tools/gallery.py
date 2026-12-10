#!/usr/bin/env python3
"""Turn the rendered sprite sheets into the gallery page.

    python3 gallery.py <rendered dir with manifest.json> <site dir>

Writes <site>/index.html, <site>/sprites.json and <site>/s/<n>.webp (one lossless sheet per sprite).
"""
import json, sys, pathlib
from PIL import Image

src, site = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
(site / "s").mkdir(parents=True, exist_ok=True)
items = json.loads((src / "manifest.json").read_text())
out = []
for i, m in enumerate(items):
    png = src / m["file"]
    if not png.exists():
        continue
    im = Image.open(png)
    name = f"{i:04d}.webp"
    im.save(site / "s" / name, "WEBP", lossless=True, method=6)
    out.append({"id": m["id"], "game": m["game"], "name": m["name"], "group": m["group"], "w": m["w"], "h": m["h"],
                "frames": m["frames"], "fps": round(m["fps"], 3), "scale": m["scale"], "src": "s/" + name})
(site / "sprites.json").write_text(json.dumps(out, separators=(",", ":")))
page = (pathlib.Path(__file__).parent / "gallery.html").read_text()
(site / "index.html").write_text(page)
print(len(out), "sprites")
