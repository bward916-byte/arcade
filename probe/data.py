# Pulls public federal records for map layers and writes compact files. Run by .github/workflows/data.yml.
#   routes: Forest Service Motor Vehicle Use Map roads and trails (public domain)
#   land:   BLM Surface Management Agency polygons for the lower 48, later burned into a grid of who manages what
import gzip, json, sys, time, urllib.parse, urllib.request, concurrent.futures as cf

what, out = sys.argv[1], sys.argv[2]
AGENT = {"User-Agent": "TrailLog-layer-build/1.0"}

def get(url):
    for attempt in range(6):
        try:
            return json.load(urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=240))
        except Exception as e:
            print("  retry", attempt, str(e)[:120], flush=True)
            time.sleep(10 + attempt * 10)
    raise SystemExit("gave up: " + url[:300])

# Every record matching `where`, walked by object id so no page depends on a long offset.
def walk(base, oid, where, fields, page, extra=None):
    last = -1
    while True:
        q = {"where": f"({where}) AND {oid} > {last}", "outFields": ",".join([oid] + fields), "orderByFields": oid,
             "resultRecordCount": page, "outSR": 4326, "f": "geojson"}
        q.update(extra or {})
        got = get(base + "/query?" + urllib.parse.urlencode(q)).get("features", [])
        if not got: return
        for g in got: yield g
        # GeoJSON carries the object id as the feature's own id.
        last = max(g["properties"].get(oid, g.get("id")) for g in got)

if what == "routes":
    FS = "https://apps.fs.usda.gov/arcx/rest/services/EDW/EDW_MVUM_01/MapServer/"
    for name, layer in (("fs_roads", 1), ("fs_trails", 2)):
        n = 0
        with gzip.open(f"{out}/{name}.jsonl.gz", "wt", encoding="utf-8") as f:
            for g in walk(FS + str(layer), "objectid", "1=1", ["id", "name", "mvum_symbol_name", "seasonal"], 2000, {"geometryPrecision": 5}):
                if not g.get("geometry"): continue
                p = g["properties"]
                g["properties"] = {k: p[k] for k in ("id", "name", "mvum_symbol_name", "seasonal") if p.get(k)}
                f.write(json.dumps(g, separators=(",", ":")) + "\n")
                n += 1
                if n % 20000 == 0: print(name, n, flush=True)
        print(name, "records", n, flush=True)

if what == "land":
    SMA = "https://gis.blm.gov/natl/rest/services/lands/BLM_Natl_SMA_Cached_without_PriUnk/MapServer/1"
    CODES = json.load(open(sys.argv[3]))
    # The layer files land under the BLM office that looks after them ("ES" is every eastern state), so it is read whole.
    # Alaska is outside the grid.
    n, seen = 0, {}
    with open(f"{out}/sma_all.geojsonl", "w") as f:
        for g in walk(SMA, "OBJECTID", "ADMIN_AGENCY_CODE NOT IN ('UND','PVT') AND ADMIN_ST <> 'AK'", ["ADMIN_AGENCY_CODE", "ADMIN_ST"], 200,
                      {"geometryPrecision": 4, "maxAllowableOffset": 0.0003}):
            if not g.get("geometry"): continue
            code, st = g["properties"]["ADMIN_AGENCY_CODE"], g["properties"].get("ADMIN_ST")
            seen[st] = seen.get(st, 0) + 1
            g["properties"] = {"c": CODES.index(code) if code in CODES else CODES.index("OTHER")}
            f.write(json.dumps(g, separators=(",", ":")) + "\n")
            n += 1
            if n % 1000 == 0: print(n, flush=True)
    print("records", n, seen, flush=True)

# extras: more BLM national layers, pulled whole with every field so the useful ones can be chosen afterwards.
if what == "extras":
    N = "https://gis.blm.gov/natl/rest/services/"
    P = "https://gis.blm.gov/natlprograms/rest/services/"
    LAYERS = [
        ("blm_places", N + "recreation/BLM_Natl_Recs_pts/MapServer/23", 1000, None),
        ("blm_acec", N + "lands/BLM_Natl_ACEC/MapServer/0", 100, 0.0002),
        ("blm_wild_rivers", N + "lands/BLM_Natl_NLCS_WSR/MapServer/0", 200, 0.0001),
        ("blm_horse_areas", P + "range/BLM_Natl_WHB/MapServer/0", 50, 0.0003),
        ("blm_access_lines", P + "lands/BLM_Natl_PLAD/MapServer/0", 1000, 0.00005),
        ("blm_access_areas", P + "lands/BLM_Natl_PLAD/MapServer/1", 200, 0.0001),
        ("blm_easement_lines", P + "recreation/BLM_Natl_MapLand/MapServer/0", 1000, 0.00005),
        ("blm_easement_areas", P + "recreation/BLM_Natl_MapLand/MapServer/1", 200, 0.0001),
    ]
    for name, url, page, loose in LAYERS:
        try:
            meta = get(url + "?f=json")
            oid = next((f["name"] for f in meta.get("fields", []) if f.get("type") == "esriFieldTypeOID"), "OBJECTID")
            keep = [f["name"] for f in meta.get("fields", []) if f.get("type") in ("esriFieldTypeString", "esriFieldTypeInteger", "esriFieldTypeSmallInteger", "esriFieldTypeDouble") and not f["name"].lower().startswith("shape")]
            extra = {"geometryPrecision": 5}
            if loose: extra["maxAllowableOffset"] = loose
            n, first = 0, None
            with gzip.open(f"{out}/{name}.jsonl.gz", "wt", encoding="utf-8") as f:
                for g in walk(url, oid, "1=1", keep, page, extra):
                    if not g.get("geometry"): continue
                    g["properties"] = {k: v for k, v in g["properties"].items() if v not in (None, "", " ") and k != oid}
                    if first is None: first = g["properties"]
                    f.write(json.dumps(g, separators=(",", ":")) + "\n")
                    n += 1
            print(name, "records", n, "of", get(url + "/query?where=1%3D1&returnCountOnly=true&f=json").get("count"), "| first:", json.dumps(first)[:900], flush=True)
        except BaseException as e:
            print(name, "FAILED", type(e).__name__, str(e)[:200], flush=True)
