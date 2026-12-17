# Which parcel services carry a street (situs) address, and what one looks like.
import json, re, sys, urllib.request, urllib.parse
HEADERS = {"User-Agent": "TrailLog-layer-build/1.0"}
src = [s for s in json.load(open(sys.argv[1]))["sources"] if not re.match(r"^(fs_|blm_|wilderness|military|tribal|wildfires)", s["name"])]
ADDR = re.compile(r"(situs|site|prop|loc|phys|addr|street|house|st_?name|full_?add)", re.I)
def get(url):
    return json.load(urllib.request.urlopen(urllib.request.Request(url, headers=HEADERS), timeout=60))
for s in src:
    base = s["url"].rstrip("/")
    if base.endswith("FeatureServer"): base += "/0"
    try:
        info = get(base + "?f=json")
        names = [f["name"] for f in info.get("fields", [])]
        hits = [n for n in names if ADDR.search(n) and not re.search(r"own|mail|bill|tax_?add", n, re.I)]
        q = get(base + "/query?" + urllib.parse.urlencode({"where": "1=1", "outFields": ",".join(hits[:8]) or "*", "resultRecordCount": 2, "returnGeometry": "false", "f": "json"}))
        sample = [f.get("attributes") for f in q.get("features", [])][:2]
        print(s["name"], "|", hits, "|", json.dumps(sample)[:400], flush=True)
    except Exception as e:
        print(s["name"], "| ERROR", str(e)[:120], flush=True)
