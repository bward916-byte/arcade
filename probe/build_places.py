# Builds places.bin: the names and positions of everything in the point layers, plus hiking trails, in one small file the
# app searches on the phone (Near me, and finding by name with no signal).
#   python3 build_places.py OUT.bin  name=file.pmtiles|file.geojsonl ...
# Format "PL1": u32 layer count; per layer 24 bytes of name, u32 count; then records of 12 bytes each, layer by layer
# (i32 lat*1e5, i32 lon*1e5, u32 offset of the name); then the names, each ended by a zero byte.
import gzip, json, math, struct, sys
import mapbox_vector_tile
from pmtiles.reader import Reader, MmapSource, all_tiles

def from_pmtiles(path):
    with open(path, "rb") as fh:
        src = MmapSource(fh)
        z_max = Reader(src).header()["max_zoom"]
        for (z, x, y), data in all_tiles(src):
            if z != z_max: continue
            tile = mapbox_vector_tile.decode(gzip.decompress(data) if data[:2] == b"\x1f\x8b" else data, default_options={"y_coord_down": True})
            for layer in tile.values():
                extent = layer.get("extent", 4096)
                for f in layer["features"]:
                    g = f["geometry"]
                    if g["type"] != "Point": continue
                    px, py = g["coordinates"]
                    if not (0 <= px < extent and 0 <= py < extent): continue      # copies in the tile's margin
                    n = 2 ** z
                    lon = (x + px / extent) / n * 360 - 180
                    lat = math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * (y + py / extent) / n))))
                    yield f["properties"].get("name") or "", lon, lat

def from_geojsonl(path, lines_as_trails=False):
    seen = set()
    for l in open(path):
        g = json.loads(l)
        name = g["properties"].get("name") or ""
        c = g["geometry"]["coordinates"]
        if g["geometry"]["type"] == "Point": yield name, c[0], c[1]; continue
        if not name: continue
        while isinstance(c[0][0], list): c = c[0]
        lon, lat = c[len(c) // 2][:2]
        key = (name, round(lon / 0.15), round(lat / 0.15))       # one entry per trail per ten miles or so
        if key in seen: continue
        seen.add(key)
        yield name, lon, lat

layers = []
for arg in sys.argv[2:]:
    name, path = arg.split("=")
    rows = list(from_pmtiles(path) if path.endswith(".pmtiles") else from_geojsonl(path))
    existing = next((l for l in layers if l[0] == name), None)
    if existing: existing[1].extend(rows)
    else: layers.append((name, rows))
    print(name, path, len(rows))

names, records = bytearray(), bytearray()
head = struct.pack("<3sxI", b"PL1", len(layers))
for name, rows in layers:
    head += struct.pack("<24sI", name.encode(), len(rows))
    for text, lon, lat in rows:
        records += struct.pack("<iiI", round(lat * 1e5), round(lon * 1e5), len(names))
        names += text.replace("\x00", " ").strip().encode("utf-8") + b"\x00"
open(sys.argv[1], "wb").write(head + records + names)
print(sys.argv[1], sum(len(r) for _, r in layers), "places,", len(head) + len(records) + len(names), "bytes")
