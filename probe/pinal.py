# Pinal County, Arizona: parcel lines and parcel numbers from the county's own open data download.
# The county authorizes its downloadable shapefiles only (not its web services), and that download
# carries the boundary and parcel number and nothing else. Writes pinal.geojsonl.gz, one parcel a line.
import sys, os, json, gzip, zipfile, io, glob, subprocess, urllib.request, urllib.parse

out = sys.argv[1]
GROUP = "0a1002a6ad364cc3a0ab77657d24e307"

def get(url, raw=False):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (map data pull)"})
    with urllib.request.urlopen(req, timeout=300) as r:
        data = r.read()
    return data if raw else json.loads(data)

found = get("https://www.arcgis.com/sharing/rest/search?f=json&num=100&q=" + urllib.parse.quote("group:" + GROUP))
items = found.get("results", [])
for it in items:
    print(it["id"], "|", it["type"], "|", it["title"], "|", it.get("size"), "|", (it.get("licenseInfo") or "")[:200].replace("\n", " "), flush=True)
picks = [it for it in items if "parcel" in it["title"].lower() and it["type"].lower() in ("shapefile", "file geodatabase", "code sample", "zip")]
picks = sorted(picks, key=lambda it: 0 if it["type"].lower() == "shapefile" else 1)
if not picks:
    print("no parcel download found"); sys.exit(0)
it = picks[0]
print("using", it["id"], it["title"], it["type"], flush=True)
data = get("https://www.arcgis.com/sharing/rest/content/items/" + it["id"] + "/data", raw=True)
print("bytes", len(data), flush=True)
work = os.path.join(out, "_pinal"); os.makedirs(work, exist_ok=True)
zipfile.ZipFile(io.BytesIO(data)).extractall(work)
names = glob.glob(work + "/**/*", recursive=True)
print([os.path.relpath(n, work) for n in names][:40], flush=True)

subprocess.run([sys.executable, "-m", "pip", "install", "-q", "pyshp", "pyproj"], check=True)
import shapefile, pyproj
shps = [n for n in names if n.lower().endswith(".shp")]
shp = sorted(shps, key=lambda n: 0 if "parcel" in os.path.basename(n).lower() else 1)[0]
r = shapefile.Reader(shp)
fields = [f[0] for f in r.fields[1:]]
print("fields", fields, "count", len(r), flush=True)
prj = open(shp[:-4] + ".prj").read()
to = pyproj.Transformer.from_crs(pyproj.CRS.from_wkt(prj), "EPSG:4326", always_xy=True)
want = [f for f in fields if f.upper() in ("PARCELID", "PARCEL_ID", "APN", "PARCEL", "PARCELNO", "PARCEL_NO", "PARCELNUM", "PARCEL_NUM", "PARCELNUMB", "PIN")]
print("number field", want, flush=True)
key = want[0] if want else None
n = 0
with gzip.open(os.path.join(out, "pinal.geojsonl.gz"), "wt") as f:
    for sr in r.iterShapeRecords():
        g = sr.shape.__geo_interface__
        if g["type"] not in ("Polygon", "MultiPolygon"): continue
        def ring(pts):
            xs, ys = to.transform([p[0] for p in pts], [p[1] for p in pts])
            return [[round(x, 6), round(y, 6)] for x, y in zip(xs, ys)]
        if g["type"] == "Polygon": coords = [ring(x) for x in g["coordinates"]]
        else: coords = [[ring(x) for x in poly] for poly in g["coordinates"]]
        rec = sr.record.as_dict()
        pid = str(rec.get(key, "")).strip() if key else ""
        if n < 3: print(rec, flush=True)
        f.write(json.dumps({"type": "Feature", "properties": {"id": pid}, "geometry": {"type": g["type"], "coordinates": coords}}, separators=(",", ":")) + "\n")
        n += 1
print("wrote", n, flush=True)
import shutil; shutil.rmtree(work)
