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
        q = {"where": f"({where}) AND {oid} > {last}", "outFields": "*" if "*" in fields else ",".join([oid] + fields), "orderByFields": oid,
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
            for g in walk(FS + str(layer), "objectid", "1=1", ["*"], 2000, {"geometryPrecision": 5}):
                if not g.get("geometry"): continue
                p = g["properties"]
                # Seasonal routes carry the dates each kind of vehicle may use them, as "04/15-12/15".
                g["properties"] = {k: p[k] for k in p if p.get(k) and (k in ("id", "name", "mvum_symbol_name", "seasonal") or k.endswith("_datesopen"))}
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

# osm: fuel, drinking water and RV dump stations from OpenStreetMap (ODbL: credit "OpenStreetMap contributors").
if what == "osm":
    import urllib.error
    API = "https://overpass-api.de/api/interpreter"
    def ask(q):
        for attempt in range(6):
            try:
                req = urllib.request.Request(API, data=urllib.parse.urlencode({"data": q}).encode(), headers=AGENT)
                return json.load(urllib.request.urlopen(req, timeout=300))
            except Exception as e:
                print("  retry", attempt, str(e)[:100], flush=True); time.sleep(30 + attempt * 30)
        return {"elements": []}
    seen, counts = set(), {}
    fuel = gzip.open(f"{out}/osm_fuel.jsonl.gz", "wt", encoding="utf-8")
    water = gzip.open(f"{out}/osm_water.jsonl.gz", "wt", encoding="utf-8")
    for lat in range(24, 50, 4):
        for lon in range(-126, -66, 6):
            box = f"({lat},{lon},{lat + 4},{lon + 6})"
            q = f'[out:json][timeout:240];(nwr["amenity"="fuel"]{box};nwr["amenity"~"^(drinking_water|water_point|sanitary_dump_station)$"]{box};node["man_made"="water_tap"]{box};);out center tags;'
            got = ask(q).get("elements", [])
            for e in got:
                key = (e["type"], e["id"])
                if key in seen: continue
                seen.add(key)
                t = e.get("tags", {})
                if t.get("access") in ("private", "no") or t.get("disused") == "yes" or "disused:amenity" in t: continue
                la, lo = e.get("lat", (e.get("center") or {}).get("lat")), e.get("lon", (e.get("center") or {}).get("lon"))
                if la is None: continue
                a = t.get("amenity")
                if a not in ("fuel", "drinking_water", "water_point", "sanitary_dump_station"): a = "water_tap"
                if a == "fuel":
                    bits = [b for b in [t.get("brand") if t.get("name") and t.get("brand") != t.get("name") else None, "diesel" if t.get("fuel:diesel") == "yes" else None,
                                        "open 24 hours" if t.get("opening_hours") == "24/7" else None] if b]
                    p = {"name": t.get("name") or t.get("brand") or "Fuel", "kind": ", ".join(["Fuel"] + bits)}
                    f = fuel
                else:
                    label = {"drinking_water": "Drinking water", "water_point": "Water fill point", "sanitary_dump_station": "RV dump station", "water_tap": "Water tap"}[a]
                    if a == "water_tap" and t.get("drinking_water") == "no": label = "Water tap (not for drinking)"
                    if t.get("fee") == "yes": label += ", fee"
                    if t.get("seasonal") == "yes": label += ", seasonal"
                    p = {"name": t.get("name") or label.split(",")[0], "kind": label}
                    f = water
                counts[a] = counts.get(a, 0) + 1
                f.write(json.dumps({"type": "Feature", "properties": p, "geometry": {"type": "Point", "coordinates": [round(lo, 5), round(la, 5)]}}, separators=(",", ":")) + "\n")
            print(box, len(got), flush=True)
            time.sleep(4)
    fuel.close(); water.close()
    print("kept", counts, flush=True)

# fossils: BLM's Potential Fossil Yield Classification, how likely each rock formation is to hold fossils.
if what == "fossils":
    url = "https://gis.blm.gov/natlprograms/rest/services/geophysical/BLM_Natl_PFYC/MapServer/1"
    meta = get(url + "?f=json")
    oid = next((f["name"] for f in meta.get("fields", []) if f.get("type") == "esriFieldTypeOID"), "OBJECTID")
    keep = [f["name"] for f in meta.get("fields", []) if f.get("type") in ("esriFieldTypeString", "esriFieldTypeInteger", "esriFieldTypeSmallInteger") and not f["name"].lower().startswith("shape")]
    print("fields", keep, "count", get(url + "/query?where=1%3D1&returnCountOnly=true&f=json").get("count"), flush=True)
    n, first, stop = 0, None, time.time() + 100 * 60
    with gzip.open(f"{out}/blm_fossils.jsonl.gz", "wt", encoding="utf-8") as f:
        for g in walk(url, oid, "1=1", keep, 300, {"geometryPrecision": 4, "maxAllowableOffset": 0.0008}):
            if not g.get("geometry"): continue
            g["properties"] = {k: v for k, v in g["properties"].items() if v not in (None, "", " ") and k != oid}
            if first is None: first = g["properties"]; print("first", json.dumps(first)[:900], flush=True)
            f.write(json.dumps(g, separators=(",", ":")) + "\n")
            n += 1
            if n % 5000 == 0: print(n, flush=True)
            if time.time() > stop: print("STOPPED EARLY at", n, flush=True); break
    print("records", n, flush=True)

# msroads: tracks Microsoft's AI found in aerial imagery (ODbL), kept only where they are on public land open to driving
# (BLM, national forest, state trust, Reclamation) and where no OpenStreetMap road already runs. Southwest states.
if what == "msroads":
    import numpy as np, duckdb, struct, subprocess, os
    STATES = {"arizona": (-114.82, 31.33, -109.04, 37.00), "nevada": (-120.01, 35.0, -114.04, 42.0), "utah": (-114.05, 37.0, -109.04, 42.0),
              "new-mexico": (-109.05, 31.33, -103.0, 37.0), "california": (-124.45, 32.53, -114.13, 42.0)}
    W, S, E, N = -124.5, 31.3, -103.0, 42.0
    CELL = 0.00025                     # about 25 m
    KEEP = {"BLM", "USFS", "ST", "USBR"}

    # The land grid: who manages each ~110 m cell.
    g = open(sys.argv[3], "rb").read()
    hl = struct.unpack_from("<I", g, 0)[0]; head = json.loads(g[4:4 + hl]); table = 4 + hl
    body = table + (head["rows"] + 1) * 4
    starts = np.frombuffer(g, dtype="<u4", count=head["rows"] + 1, offset=table)
    row_cache = {}
    def row_runs(r):
        if r not in row_cache:
            a, b = body + int(starts[r]), body + int(starts[r + 1])
            raw = np.frombuffer(g[a:b], dtype=np.uint8).reshape(-1, 3)
            lens = raw[:, 0].astype(np.int64) | (raw[:, 1].astype(np.int64) << 8)
            row_cache[r] = (np.cumsum(lens), raw[:, 2])
        return row_cache[r]
    keep_codes = {i for i, c in enumerate(head["codes"]) if c in KEEP}
    def public(lon, lat):
        r = int((head["lat0"] - lat) // head["dy"]); c = int((lon - head["lon0"]) // head["dx"])
        if r < 0 or r >= head["rows"] or c < 0 or c >= head["cols"]: return False
        ends, codes = row_runs(r)
        i = int(np.searchsorted(ends, c, side="right"))
        return i < len(codes) and int(codes[i]) in keep_codes

    def cells(xs, ys):
        return ((np.floor((ys - S) / CELL).astype(np.int64)) * 200000 + np.floor((xs - W) / CELL).astype(np.int64))

    def sample(coords_list, step=0.0001):
        """Points every ~10 m along many lines."""
        p0, p1 = [], []
        for co in coords_list:
            if len(co) < 2: continue
            a = np.asarray(co, dtype=np.float64)[:, :2]
            p0.append(a[:-1]); p1.append(a[1:])
        if not p0: return np.zeros(0), np.zeros(0)
        a, b = np.concatenate(p0), np.concatenate(p1)
        d = b - a; seg = np.hypot(d[:, 0], d[:, 1]); n = np.maximum(1, np.ceil(seg / step)).astype(np.int64)
        idx = np.repeat(np.arange(len(seg)), n)
        t = (np.arange(int(n.sum())) - np.repeat(np.cumsum(n) - n, n)) / np.repeat(n, n)
        return a[idx, 0] + d[idx, 0] * t, a[idx, 1] + d[idx, 1] * t

    # OpenStreetMap roads and tracks, as a sorted list of occupied cells (with neighbours, so ~25-50 m slack).
    occupied = []
    for st in STATES:
        pbf = f"{out}/{st}.osm.pbf"
        subprocess.run(["curl", "-sSL", "-o", pbf, f"https://download.geofabrik.de/north-america/us/{st}-latest.osm.pbf"], check=True)
        subprocess.run(["osmium", "tags-filter", "-o", f"{out}/{st}-hw.pbf", "--overwrite", pbf, "w/highway"], check=True)
        subprocess.run(["osmium", "export", "-f", "geojsonseq", "-o", f"{out}/{st}-hw.geojsonseq", "--overwrite", "--geometry-types=linestring", f"{out}/{st}-hw.pbf"], check=True)
        os.remove(pbf); os.remove(f"{out}/{st}-hw.pbf")
        batch, count = [], 0
        def flush():
            xs, ys = sample(batch)
            if len(xs):
                c = cells(xs, ys)
                occupied.append(np.unique(c))
        with open(f"{out}/{st}-hw.geojsonseq") as f:
            for line in f:
                line = line.strip().lstrip("\x1e")
                if not line: continue
                geom = json.loads(line)["geometry"]
                if geom["type"] != "LineString": continue
                batch.append(geom["coordinates"]); count += 1
                if len(batch) >= 200000: flush(); batch = []
        flush()
        os.remove(f"{out}/{st}-hw.geojsonseq")
        print(st, "OSM ways", count, flush=True)
    occ = np.unique(np.concatenate(occupied)); del occupied
    print("OSM cells", len(occ), flush=True)
    def on_osm(c):
        hit = np.zeros(len(c), dtype=bool)
        for off in [dy * 200000 + dx for dy in (-1, 0, 1) for dx in (-1, 0, 1)]:
            q = c + off; i = np.minimum(np.searchsorted(occ, q), len(occ) - 1)
            hit |= occ[i] == q
        return hit

    # Microsoft's detections in the box.
    con = duckdb.connect()
    con.execute("INSTALL spatial; LOAD spatial;")
    q = f"""SELECT width_meters, ST_AsText(geometry) FROM read_parquet('{out}/USA.parquet')
            WHERE bbox.xmin >= {W} AND bbox.xmax <= {E} AND bbox.ymin >= {S} AND bbox.ymax <= {N}"""
    cur = con.execute(q)
    kept = 0; seen = 0; part = 0; in_part = 0
    outf = gzip.open(f"{out}/imagery_tracks_{part}.geojsonseq.gz", "wt")
    while True:
        rows = cur.fetchmany(100000)
        if not rows: break
        for width, wkt in rows:
            seen += 1
            if not wkt.startswith("LINESTRING"): continue
            co = [tuple(map(float, p.split())) for p in wkt[wkt.index("(") + 1:-1].split(",")]
            if len(co) < 2: continue
            a = np.asarray(co)
            length = np.hypot(np.diff(a[:, 0]) * 0.83, np.diff(a[:, 1])).sum() * 111000
            if length < 120: continue
            mid = a[len(a) // 2]
            if not public(mid[0], mid[1]): continue
            xs, ys = sample([co])
            covered = on_osm(cells(xs, ys)).mean()
            if covered > 0.4: continue
            outf.write(json.dumps({"type": "Feature", "properties": {"name": "Track seen in imagery", "info": f"Not a designated route. About {width:.0f} m wide." if width else "Not a designated route."},
                                   "geometry": {"type": "LineString", "coordinates": [[round(x, 5), round(y, 5)] for x, y in co]}}, separators=(",", ":")) + "\n")
            kept += 1; in_part += 1
            if in_part >= 300000:
                outf.close(); part += 1; in_part = 0
                outf = gzip.open(f"{out}/imagery_tracks_{part}.geojsonseq.gz", "wt")
        print("seen", seen, "kept", kept, flush=True)
    outf.close()
    os.remove(f"{out}/USA.parquet")
    print("done: seen", seen, "kept", kept, flush=True)
