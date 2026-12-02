# Makes counties.geojson (every US county, simplified to 5 decimals) from the Census cartographic boundary file.
import io, json, sys, urllib.request, zipfile, subprocess
subprocess.run([sys.executable, "-m", "pip", "install", "-q", "--user", "pyshp"], check=True)
import site; sys.path.append(site.getusersitepackages())
import shapefile
url = "https://www2.census.gov/geo/tiger/GENZ2024/shp/cb_2024_us_county_500k.zip"
data = urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"}), timeout=300).read()
z = zipfile.ZipFile(io.BytesIO(data))
base = [n for n in z.namelist() if n.endswith(".shp")][0][:-4]
r = shapefile.Reader(shp=io.BytesIO(z.read(base + ".shp")), dbf=io.BytesIO(z.read(base + ".dbf")), shx=io.BytesIO(z.read(base + ".shx")))
names = [f[0] for f in r.fields[1:]]
out = []
for sr in r.iterShapeRecords():
    p = dict(zip(names, sr.record))
    g = sr.shape.__geo_interface__
    def rnd(c):
        return [round(c[0], 5), round(c[1], 5)] if isinstance(c[0], (int, float)) else [rnd(x) for x in c]
    out.append({"type": "Feature", "properties": {"st": p["STUSPS"], "name": p["NAME"], "geoid": p["GEOID"]}, "geometry": {"type": g["type"], "coordinates": rnd(g["coordinates"])}})
json.dump({"type": "FeatureCollection", "features": out}, open(sys.argv[1], "w"), separators=(",", ":"))
print(len(out), "counties")
