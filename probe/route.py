# Prints the line of a few BLM roads near Quartzsite, for a test drive along a real road.
import json, urllib.request, urllib.parse, math
base = "https://gis.blm.gov/arcgis/rest/services/transportation/BLM_Natl_GTLF_Public_Display/MapServer/"
def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (map data pull)"})
    with urllib.request.urlopen(req, timeout=120) as r: return json.loads(r.read())
def length(c): return sum(math.hypot((c[i+1][0]-c[i][0])*92, (c[i+1][1]-c[i][1])*111) for i in range(len(c)-1))
found = []
for layer in ["0", "1", "2", "3"]:
    q = {"where": "1=1", "geometry": "-114.33,33.56,-114.12,33.74", "geometryType": "esriGeometryEnvelope", "inSR": "4326", "outSR": "4326",
         "spatialRel": "esriSpatialRelIntersects", "outFields": "*", "returnGeometry": "true", "geometryPrecision": "5", "f": "geojson"}
    try:
        d = get(base + layer + "/query?" + urllib.parse.urlencode(q))
    except Exception as e:
        print("layer", layer, "failed", e); continue
    fs = d.get("features", [])
    print("layer", layer, len(fs), "features; fields", list((fs[0]["properties"] if fs else {}).keys())[:40])
    for f in fs:
        g = f.get("geometry") or {}
        lines = [g["coordinates"]] if g.get("type") == "LineString" else g.get("coordinates", []) if g.get("type") == "MultiLineString" else []
        for c in lines:
            p = f["properties"]
            name = next((str(p[k]) for k in p if "NM" in k.upper() or "NAME" in k.upper() if p[k]), "")
            found.append((length(c), layer, name, {k: p[k] for k in list(p)[:14]}, c))
found.sort(key=lambda x: -x[0])
for km, layer, name, p, c in found[:6]:
    print("ROUTE", round(km, 2), "km layer", layer, "|", name, "|", json.dumps(p)[:400])
    print("COORDS", json.dumps(c, separators=(",", ":")))
