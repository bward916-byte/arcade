# Checks the parcel address lookups the app makes, at a few real spots.
import json, sys, urllib.request, urllib.parse
HEADERS = {"User-Agent": "TrailLog-layer-build/1.0"}
def get(url):
    try: return json.load(urllib.request.urlopen(urllib.request.Request(url, headers=HEADERS), timeout=60))
    except Exception as e: return {"error": str(e)[:150]}
def at(url, lon, lat):
    q = {"f": "json", "geometry": f"{lon},{lat}", "geometryType": "esriGeometryPoint", "inSR": "4326", "spatialRel": "esriSpatialRelIntersects", "outFields": "*", "returnGeometry": "false"}
    return get(url + "/query?" + urllib.parse.urlencode(q))
# La Paz: what the parcel layer calls the lot, and whether the Campfire address files hold it.
lp = at("https://azwatermaps.azwater.gov/arcgis/rest/services/General/Parcels/MapServer/6", -114.2262, 33.6640)
print("lapaz adwr:", json.dumps(lp.get("features", lp))[:700])
idx = get("https://qcampfire.com/parcels/index.json")
print("campfire index:", {k: (v if k != "cells" else len(v)) for k, v in idx.items()} if isinstance(idx, dict) else idx)
step = idx.get("step", 0.05) if isinstance(idx, dict) else 0.05
import math
cell = f"{math.floor(33.6640 / step)}_{math.floor(-114.2262 / step)}"
rows = get(f"https://qcampfire.com/parcels/{cell}.json")
print("cell", cell, "rows", len(rows) if isinstance(rows, list) else rows)
if isinstance(rows, list): print("sample rows:", [[r[0], r[2] if len(r) > 2 else None] for r in rows[:5]])
for name, url, lon, lat in [("ny", "https://nysgeohub.ny.gov/arcgis/rest/services/Parcels/NYS_Tax_Parcels_Public/FeatureServer/1", -73.7562, 42.6526),
                            ("co", "https://gis.colorado.gov/Public/rest/services/Address_and_Parcel/Colorado_Public_Parcels/MapServer/0", -104.9903, 39.7392),
                            ("mt", "https://gis.dnrc.mt.gov/arcgis/rest/services/DNRALL/Cadastral/FeatureServer/0", -111.0429, 45.6770),
                            ("az_cochise", "https://azwatermaps.azwater.gov/arcgis/rest/services/General/Parcels/MapServer/1", -110.2773, 31.5590)]:
    r = at(url, lon, lat)
    f = (r.get("features") or [{}])[0].get("attributes", r)
    keep = {k: v for k, v in f.items() if any(w in k.lower() for w in ("add", "situs", "city", "link", "acre", "loc", "parcel", "apn"))}
    print(name, json.dumps(keep)[:500])
