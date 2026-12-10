#!/usr/bin/env python3
"""Copy each native game's drawing code into the sprite library.

Run from the arcade repo root after fetching the game branches:
    python3 sprite-library/tools/vendor.py
The copies are made internal (private -> internal) so each module's Sprites.swift
can call the game's own drawing functions. App.swift (the app entry point) is left out.
"""
import re, subprocess, pathlib

GAMES = {
    "Dustfall3Art":  ("dustfall3-native",  "apps/dustfall3-native/Sources"),
    "DunefallArt":   ("dunefall-native",   "apps/dunefall-native/Sources"),
    "QuartzsiteArt": ("quartzsite-native", "apps/quartzsite-native/Sources"),
    "FloorZeroArt":  ("floorzero-native",  "apps/floorzero-native/Sources"),
    "FarHorizonArt": ("farhorizon-native", "apps/farhorizon-native/Sources"),
    "BroadsideArt":  ("broadside-native",  "apps/broadside-native/Sources"),
}
SKIP = {"App.swift"}
WITH_ART = {"FloorZeroArt", "BroadsideArt", "FarHorizonArt"}   # must match withArt in Package.swift
EXTRA_ART = {"FarHorizonArt": "apps/farhorizon-native/Art"}   # pictures kept beside the code
ROOT = pathlib.Path(__file__).resolve().parents[1] / "Sources"

def git(*a):
    return subprocess.run(["git", *a], check=True, capture_output=True).stdout

for mod, (branch, src) in GAMES.items():
    ref = f"origin/{branch}"
    sha = git("rev-parse", "--short", ref).decode().strip()
    out = ROOT / mod / "Vendor"
    res = ROOT / mod / "Res"
    for d in (out, res):
        d.mkdir(parents=True, exist_ok=True)
        for old in d.glob("*"):
            old.unlink()
    names = git("ls-tree", "--name-only", f"{ref}:{src}").decode().split()
    for n in names:
        if n in SKIP:
            continue
        data = git("show", f"{ref}:{src}/{n}")
        if n.endswith(".swift"):
            t = data.decode()
            t = re.sub(r"\b(fileprivate|private)(\(set\))? ", "", t)
            # pictures that ship with the game are found in the package's own bundle
            if mod in WITH_ART:
                t = t.replace("Bundle.main", "Bundle.module")
                t = re.sub(r"UIImage\(named: ([^)]*)\)", r"UIImage(named: \1, in: Bundle.module, with: nil)", t)
            data = (f"// Vendored from {branch} @ {sha}: {src}/{n}\n" + t).encode()
            (out / n).write_bytes(data)
        else:
            (res / n).write_bytes(data)
    if mod in EXTRA_ART:
        for n in git("ls-tree", "--name-only", f"{ref}:{EXTRA_ART[mod]}").decode().split():
            (res / n).write_bytes(git("show", f"{ref}:{EXTRA_ART[mod]}/{n}"))
    print(mod, sha, len(names))

# ---- games whose sprites are pictures already: copy the pictures and list them
import struct

PICTURES = {
    "AshwinterArt": ("ashwinter-native", "apps/ashwinter-native/Art", "Ashwinter", lambda n: n.endswith(".png")),
    "MarbleDescentArt": ("marbledescent-native", "apps/marbledescent-native/Sources", "Marble Descent", lambda n: n.startswith("c_") and n.endswith(".png")),
}
GROUPS = {"car": "Vehicles", "dress": "Room dressing", "prop": "Furniture", "street": "Street", "st": "Home fixtures",
          "hide": "Hiding places", "drum": "Street", "c": "Foliage"}

def nice(stem):
    words = stem.split("_")[1:] or stem.split("_")
    return " ".join(words).replace("  ", " ").strip().capitalize()

for mod, (branch, src, title, keep) in PICTURES.items():
    ref = f"origin/{branch}"
    sha = git("rev-parse", "--short", ref).decode().strip()
    res = ROOT / mod / "Res"
    res.mkdir(parents=True, exist_ok=True)
    for old in res.glob("*"):
        old.unlink()
    rows = []
    for n in git("ls-tree", "--name-only", f"{ref}:{src}").decode().split():
        if not keep(n):
            continue
        data = git("show", f"{ref}:{src}/{n}")
        (res / n).write_bytes(data)
        w, h = struct.unpack(">II", data[16:24])
        stem = n[:-4]
        k = 1
        if "@" in stem:
            stem, f = stem.split("@")
            k = int(f[0])
        if mod == "MarbleDescentArt":
            k = 4     # ground textures: show them at a quarter size
        group = GROUPS.get(stem.split("_")[0], "Props")
        rows.append(f'        ("{nice(stem)}", "{group}", "{n[:-4]}", {max(1, w // k)}, {max(1, h // k)}, {k}),')
    body = "\n".join(sorted(rows, key=lambda r: (r.split('"')[3], r.split('"')[1])))
    (ROOT / mod / "Pictures.swift").write_text(
        f"// Made by tools/vendor.py from {branch} @ {sha}: {src}\n"
        f"/// name, group, file (without .png), width and height in points, pixels per point\n"
        f"let PICTURES: [(String, String, String, Int, Int, Int)] = [\n{body}\n]\n")
    print(mod, sha, len(rows))
