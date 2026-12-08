# Pulls public federal records for map layers and writes compact files. Run by .github/workflows/data.yml.
#   place names: USGS Geographic Names Information System (springs and historical places)
import csv, gzip, io, sys, zipfile, collections, urllib.request

out = sys.argv[1]
csv.field_size_limit(10**9)

url = "https://prd-tnm.s3.amazonaws.com/StagedProducts/GeographicNames/DomesticNames/DomesticNames_National_Text.zip"
print("names:", url, flush=True)
data = urllib.request.urlopen(url, timeout=600).read()
print("  bytes", len(data))
z = zipfile.ZipFile(io.BytesIO(data))
print("  files", [(i.filename, i.file_size) for i in z.infolist()])
name = max(z.infolist(), key=lambda i: i.file_size).filename
rows = csv.reader(io.TextIOWrapper(z.open(name), encoding="utf-8-sig", errors="replace"), delimiter="|", quoting=csv.QUOTE_NONE)
head = next(rows)
print("  header", head)
col = {h.lower(): i for i, h in enumerate(head)}
def find(*parts): return next(i for h, i in col.items() if all(p in h for p in parts))
n, c, s, la, lo = find("feature", "name"), find("class"), find("state", "name"), find("prim", "lat", "dec"), find("prim", "long", "dec")
classes, old = collections.Counter(), collections.Counter()
kept = 0
with gzip.open(out + "/names.csv.gz", "wt", encoding="utf-8", newline="") as f:
    w = csv.writer(f)
    w.writerow(["name", "class", "state", "lat", "lon"])
    for i, r in enumerate(rows):
        if len(r) <= max(n, c, s, la, lo): continue
        if i < 3: print("  row", r)
        classes[r[c]] += 1
        historical = "(historical)" in r[n]
        if historical: old[r[c]] += 1
        if historical or r[c] == "Spring":
            w.writerow([r[n], r[c], r[s], r[la], r[lo]]); kept += 1
print("  classes", classes.most_common(80))
print("  historical by class", old.most_common(80))
print("  kept", kept)
