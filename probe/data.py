# Pulls public federal records for map layers and writes compact files. Run by .github/workflows/data.yml.
#   mining claims: BLM Mineral and Land Record System, claims that are not closed (public domain)
import gzip, json, sys, time, urllib.parse, urllib.request

out = sys.argv[1]
BASE = "https://nlsdbpubgis.blm.gov/arcgishub/rest/services/HUB/BLM_Natl_MLRS_Mining_Claims_Not_Closed/FeatureServer/0"

def get(url):
    for attempt in range(6):
        try:
            return json.load(urllib.request.urlopen(url, timeout=180))
        except Exception as e:
            print("  retry", attempt, str(e)[:120], flush=True)
            time.sleep(15)
    sys.exit("gave up: " + url[:200])

info = get(BASE + "?f=json")
print("layer", info.get("name"), info.get("geometryType"), "max", info.get("maxRecordCount"))
print("fields", [f["name"] for f in info.get("fields", [])])
print("count", get(BASE + "/query?where=1%3D1&returnCountOnly=true&f=json"))
oid = next((f["name"] for f in info.get("fields", []) if f.get("type") == "esriFieldTypeOID"), "OBJECTID")
step = min(int(info.get("maxRecordCount") or 1000), 2000)
offset, part, f, total = 0, 0, None, 0
while True:
    q = urllib.parse.urlencode({"where": "1=1", "outFields": "*", "f": "geojson", "outSR": 4326, "geometryPrecision": 5,
                                "orderByFields": oid, "resultOffset": offset, "resultRecordCount": step})
    got = get(BASE + "/query?" + q).get("features", [])
    if not got: break
    if total == 0: print("first", json.dumps(got[0])[:1500])
    for g in got:
        if total % 100000 == 0:
            if f: f.close()
            part += 1
            f = gzip.open("%s/claims-%d.jsonl.gz" % (out, part), "wt", encoding="utf-8")
        p = g.get("properties") or {}
        g["properties"] = {k: v for k, v in p.items() if v not in (None, "", " ") and not k.lower().startswith("shape")}
        f.write(json.dumps(g, separators=(",", ":")) + "\n")
        total += 1
    offset += len(got)
    if offset % 20000 == 0: print(offset, flush=True)
if f: f.close()
print("records", total)
