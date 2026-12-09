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
    SMA = "https://gis.blm.gov/arcgis/rest/services/lands/BLM_Natl_SMA_Cached_without_PriUnk/MapServer/1"
    CODES = json.load(open(sys.argv[3]))
    STATES = "AZ CA NV UT NM CO WY MT ID OR WA TX OK KS NE SD ND MN IA MO AR LA MS AL GA FL SC NC TN KY WV VA MD DE PA NJ NY CT RI MA VT NH ME OH IN IL MI WI DC".split()
    def state(st):
        n, seen = 0, {}
        with open(f"{out}/sma_{st}.geojsonl", "w") as f:
            for g in walk(SMA, "OBJECTID", f"ADMIN_ST = '{st}' AND ADMIN_AGENCY_CODE NOT IN ('UND','PVT')", ["ADMIN_AGENCY_CODE"], 400,
                          {"geometryPrecision": 4, "maxAllowableOffset": 0.0003}):
                if not g.get("geometry"): continue
                code = g["properties"]["ADMIN_AGENCY_CODE"]
                seen[code] = seen.get(code, 0) + 1
                g["properties"] = {"c": CODES.index(code) if code in CODES else CODES.index("OTHER")}
                f.write(json.dumps(g, separators=(",", ":")) + "\n")
                n += 1
        print(st, n, seen, flush=True)
    with cf.ThreadPoolExecutor(4) as ex: list(ex.map(state, STATES))
