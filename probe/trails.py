# Walking trails for the hiking layer, from the USGS trails collection (public domain): what each agency reports to USGS.
# Writes trails.*.jsonl.gz (name, who looks after it, who may use it) for build_trails.sh to turn into one map file.
import collections, concurrent.futures as cf, gzip, json, sys, time, urllib.parse, urllib.request

URL = "https://partnerships.nationalmap.gov/arcgis/rest/services/USGSTrails/MapServer/0/query?"
USES = ["hikerpedestrian", "bicycle", "packsaddle", "motorcycle", "ohvover50inches", "ohvisorunder50inches"]
FIELDS = ["objectid", "name", "maplabel", "trailnumber", "trailtype", "primarytrailmaintainer", "sourceoriginator", "nationaltraildesignation", "lengthmiles", "networklength", "seasonopen", "trailsurface"] + USES
out = sys.argv[1]

def ask(q):
    for attempt in range(7):
        try:
            req = urllib.request.Request(URL, data=urllib.parse.urlencode(q).encode(), headers={"User-Agent": "TrailLog-layer-build/1.0"})
            got = json.load(urllib.request.urlopen(req, timeout=240))
            if "error" in got: raise ValueError(str(got["error"])[:150])
            return got
        except Exception as e:
            print("  retry", attempt, str(e)[:120], flush=True); time.sleep(5 + attempt * 10)
    raise SystemExit("gave up: " + str(q)[:300])

ids = sorted(ask({"where": "1=1", "returnIdsOnly": "true", "f": "json"})["objectIds"])
total = len(ids)
print("records", total, flush=True)
jobs = [(ids[i], ids[min(i + 1500, total) - 1]) for i in range(0, total, 1500)]

def page(job):
    return ask({"where": f"objectid >= {job[0]} AND objectid <= {job[1]}", "outFields": ",".join(FIELDS), "outSR": 4326,
                "geometryPrecision": 5, "maxAllowableOffset": 0.00004, "f": "geojson"}).get("features", [])

kinds, types, got_all, noshape = collections.Counter(), collections.Counter(), 0, 0
part, count, f = 0, 0, None
with cf.ThreadPoolExecutor(5) as pool:
    for n, feats in enumerate(pool.map(page, jobs)):
        for g in feats:
            got_all += 1
            p = g["properties"]
            clean = {k: (v.strip() if isinstance(v, str) else v) for k, v in p.items()}
            clean = {k: v for k, v in clean.items() if v not in (None, "", "Null", "<Null>", "Unknown")}
            types[clean.get("trailtype")] += 1
            yes = lambda k: str(clean.get(k, "-"))[:3]
            motor = "Yes" if any(yes(k) == "Yes" for k in USES[3:]) else "-"
            kinds[(clean.get("sourceoriginator"), clean.get("trailtype"), yes("hikerpedestrian"), motor)] += 1
            if not g.get("geometry"): noshape += 1; continue
            if f is None or count >= 60000:
                if f: f.close()
                part += 1; count = 0
                f = gzip.open(f"{out}/trails.{part:02d}.jsonl.gz", "wt", encoding="utf-8")
            f.write(json.dumps({"type": "Feature", "properties": clean, "geometry": g["geometry"]}, separators=(",", ":")) + "\n")
            count += 1
        if n % 40 == 0: print(n, "of", len(jobs), flush=True)
f.close()
print("read", got_all, "of", total, "without a shape", noshape)
print("types", types.most_common(12))
for k, v in kinds.most_common(70): print(v, k)
