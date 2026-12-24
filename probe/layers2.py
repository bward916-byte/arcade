# Pulls the public records behind the second set of layers and writes them raw, one file each, for build_layers2.py.
#   National Register of Historic Places (National Park Service), past fire outlines (National Interagency Fire Center),
#   thermal springs (NOAA list), BLM recreation sites and their outlines, place names (USGS), and from OpenStreetMap:
#   propane, hot springs and rock art sites.
import gzip, json, sys, time, urllib.parse, urllib.request

out = sys.argv[1]
AGENT = {"User-Agent": "TrailLog-layer-build/1.0"}

def get(url, tries=6):
    for attempt in range(tries):
        try:
            return json.load(urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=240))
        except Exception as e:
            print("  retry", attempt, str(e)[:120], flush=True)
            time.sleep(10 + attempt * 10)
    raise RuntimeError("gave up: " + url[:300])

# Every record matching `where`, walked by object id so no page depends on a long offset.
def walk(base, oid, where, fields, page, extra=None):
    last = -1
    while True:
        # One server refuses a query that carries "1=1 AND", so the plain case asks by object id alone.
        q = {"where": f"{oid} > {last}" if where == "1=1" else f"({where}) AND {oid} > {last}", "outFields": ",".join([oid] + [f for f in fields if f != oid]), "orderByFields": oid,
             "resultRecordCount": page, "outSR": 4326, "f": "geojson"}
        q.update(extra or {})
        got = get(base + "/query?" + urllib.parse.urlencode(q)).get("features", [])
        if not got: return
        for g in got: yield g
        last = max(g["properties"].get(oid, g.get("id")) for g in got)

def pull(name, url, where="1=1", page=1000, loose=None, fields=None):
    try:
        meta = get(url + "?f=json")
        oid = next((f["name"] for f in meta.get("fields", []) if f.get("type") == "esriFieldTypeOID"), "OBJECTID")
        keep = fields or [f["name"] for f in meta.get("fields", []) if f.get("type") in ("esriFieldTypeString", "esriFieldTypeInteger", "esriFieldTypeSmallInteger", "esriFieldTypeDouble", "esriFieldTypeDate") and not f["name"].lower().startswith("shape")]
        extra = {"geometryPrecision": 5}
        if loose: extra["maxAllowableOffset"] = loose
        n, first = 0, None
        with gzip.open(f"{out}/{name}.jsonl.gz", "wt", encoding="utf-8") as f:
            for g in walk(url, oid, where, keep, page, extra):
                if not g.get("geometry"): continue
                g["properties"] = {k: v for k, v in g["properties"].items() if v not in (None, "", " ") and k != oid}
                if first is None: first = g["properties"]
                f.write(json.dumps(g, separators=(",", ":")) + "\n")
                n += 1
                if n % 10000 == 0: print(" ", name, n, flush=True)
        print(name, "records", n, "| first:", json.dumps(first)[:700], flush=True)
    except BaseException as e:
        print(name, "FAILED", type(e).__name__, str(e)[:200], flush=True)

NPS = "https://mapservices.nps.gov/arcgis/rest/services/cultural_resources/nrhp_locations/MapServer/"
KEEP = ["RESNAME", "ResType", "City", "County", "State", "Is_NHL", "CertDate", "STATUS", "IS_EXTANT", "NARA_URL", "NRIS_Refnum"]
pull("nrhp_points", NPS + "0", page=2000, fields=KEEP)
pull("nrhp_areas", NPS + "1", page=300, loose=0.003, fields=KEEP)
if len(sys.argv) > 2: raise SystemExit
pull("burn_scars", "https://services3.arcgis.com/T4QMspbfLg3qTGWY/arcgis/rest/services/InterAgencyFirePerimeterHistory_All_Years_View/FeatureServer/0",
     where="FIRE_YEAR_INT >= 2000 AND GIS_ACRES >= 300", page=150, loose=0.0006, fields=["INCIDENT", "GIS_ACRES", "FIRE_YEAR_INT", "FEATURE_CA", "AGENCY"])
pull("thermal_springs", "https://services4.arcgis.com/3Gy6zyvWSR2Q8akX/arcgis/rest/services/thermal_springs_50_states/FeatureServer/0")
BLM = "https://gis.blm.gov/natl/rest/services/recreation/"
pull("blm_sites_all", BLM + "BLM_Natl_Recreation_Sites_Facilities/MapServer/1", page=200)
pull("blm_site_areas", BLM + "BLM_Natl_Recs_poly/MapServer/0", page=100, loose=0.0002)
pull("blm_az_site_areas", "https://gis.blm.gov/azarcgis/rest/services/recreation/BLM_AZ_RECS/MapServer/1", page=100, loose=0.0002)

# Place names that point at rock art or hot water. The names service keeps each kind of place in its own layer.
GN = "https://carto.nationalmap.gov/arcgis/rest/services/geonames/MapServer/"
WORDS = ["Petroglyph", "Pictograph", "Painted Rock", "Picture Rock", "Painted Cave", "Newspaper Rock", "Inscription", "Rock Art", "Hieroglyphic", "Indian Writing", "Hot Spring", "Warm Spring"]
where = " OR ".join(f"gaz_name LIKE '%{w}%'" for w in WORDS)
n = 0
with gzip.open(f"{out}/gnis_names.jsonl.gz", "wt", encoding="utf-8") as f:
    for layer in range(1, 40):
        try:
            got = get(GN + f"{layer}/query?" + urllib.parse.urlencode({"where": where, "outFields": "gaz_id,gaz_name,gaz_featureclass,state_alpha,county_name", "outSR": 4326, "f": "geojson"}), tries=2).get("features", [])
        except Exception as e:
            print("  names layer", layer, "skipped", str(e)[:80], flush=True); continue
        for g in got:
            if g.get("geometry"): f.write(json.dumps(g, separators=(",", ":")) + "\n"); n += 1
        print("  names layer", layer, len(got), flush=True)
print("gnis_names records", n, flush=True)

# OpenStreetMap (ODbL: credit "OpenStreetMap contributors").
APIS = ["https://overpass-api.de/api/interpreter", "https://overpass.kumi.systems/api/interpreter", "https://overpass.private.coffee/api/interpreter"]
START, missed = time.time(), []
def ask(q, box):
    # The public servers are often busy, so each box is tried on each of them, and the whole pull stops at 40 minutes.
    for attempt in range(6):
        if time.time() - START > 2400: break
        try:
            req = urllib.request.Request(APIS[attempt % len(APIS)], data=urllib.parse.urlencode({"data": q}).encode(), headers=AGENT)
            return json.load(urllib.request.urlopen(req, timeout=200))
        except Exception as e:
            print("  retry", attempt, str(e)[:100], flush=True); time.sleep(8 + attempt * 6)
    missed.append(box)
    return {"elements": []}
seen, n = set(), 0
with gzip.open(f"{out}/osm_more.jsonl.gz", "wt", encoding="utf-8") as f:
    for lon in range(-126, -66, 6):
        for lat in range(24, 50, 4):
            box = f"({lat},{lon},{lat + 4},{lon + 6})"
            q = (f'[out:json][timeout:180];(nwr["fuel:lpg"="yes"]{box};nwr["fuel:propane"="yes"]{box};nwr["shop"="gas"]{box};'
                 f'nwr["natural"="hot_spring"]{box};nwr["site_type"~"rock_art|petroglyph|pictograph"]{box};'
                 f'nwr["archaeological_site"~"rock_art|petroglyph|pictograph"]{box};nwr["historic"="rock_art"]{box};'
                 f'nwr["name"~"[Pp]etroglyph|[Pp]ictograph|Rock Art"]["historic"]{box};nwr["name"~"[Pp]etroglyph|[Pp]ictograph"]["tourism"]{box};);out center tags;')
            for e in ask(q, box).get("elements", []):
                key = (e["type"], e["id"])
                if key in seen: continue
                seen.add(key)
                at = e.get("center") or e
                if "lat" not in at: continue
                f.write(json.dumps({"t": e["type"], "id": e["id"], "lat": at["lat"], "lon": at["lon"], "tags": e.get("tags", {})}, separators=(",", ":")) + "\n"); n += 1
            print("  osm", box, n, flush=True)
            time.sleep(2)
print("osm_more records", n, "| boxes missed:", missed, flush=True)
