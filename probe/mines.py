# Pulls the USGS mine and prospect records (Mineral Resources Data System, public domain) for the United States
# and writes them as one GeoJSON file. Run by .github/workflows/mines.yml.
import json, sys, time, urllib.parse, urllib.request

BASE = "https://energy.usgs.gov/arcgis/rest/services/Hosted/Mineral_Resource_Data_System/FeatureServer/0/query"
out, offset = [], 0
while True:
    q = urllib.parse.urlencode({
        "where": "1=1", "outFields": "site_name,dev_stat,code_list", "f": "geojson", "outSR": 4326,
        "geometry": "-180,17,-64,72", "geometryType": "esriGeometryEnvelope", "inSR": 4326, "spatialRel": "esriSpatialRelIntersects",
        "orderByFields": "objectid_1", "resultOffset": offset, "resultRecordCount": 2000})
    for attempt in range(5):
        try:
            page = json.load(urllib.request.urlopen(BASE + "?" + q, timeout=120))
            break
        except Exception as e:
            print("retry", offset, e, flush=True)
            time.sleep(10)
    else:
        sys.exit("gave up at offset %d" % offset)
    got = page.get("features", [])
    if not got:
        print("last page", json.dumps(page)[:300])
        break
    out += got
    offset += len(got)
    if offset % 20000 == 0: print(offset, flush=True)
print("records", len(out))
json.dump({"type": "FeatureCollection", "features": out}, open(sys.argv[1], "w"), separators=(",", ":"))
