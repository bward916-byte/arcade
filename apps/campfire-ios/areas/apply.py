#!/usr/bin/env python3
"""Turns the checked-out Quartzsite app into one of its sister apps, in place, just before a build.

    python3 areas/apply.py havasu

One codebase: every feature lands in apps/campfire-ios once. This script swaps the things that are baked in for
Quartzsite (names, colors, map centre, camping areas, the comparison) for the other area's. Each swap must match the
source exactly; if the source has changed the build stops here and names the swap, so nothing ships half-converted.
"""
import importlib.util, pathlib, shutil, sys

here = pathlib.Path(__file__).resolve().parent
root = here.parent
area = sys.argv[1]
spec = importlib.util.spec_from_file_location("area", here / area / "area.py")
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)

for name, swaps in mod.SWAPS.items():
    path = root / name
    text = path.read_text()
    for old, new, *count in swaps:
        want = count[0] if count else 1
        found = text.count(old)
        if found != want:
            sys.exit(f"{area}: {name}: expected {want} of {old[:70]!r}, found {found}")
        text = text.replace(old, new)
    path.write_text(text)
shutil.copyfile(here / area / "icon-1024.png", root / "Assets.xcassets" / "AppIcon.appiconset" / "icon-1024.png")
print(area, "applied to", len(mod.SWAPS), "files")
