# Turns the burned land grid (one byte per cell, raw) into a small file the app can look a position up in.
# Layout: 4-byte header length, a JSON header, a table of row starts (4 bytes each, rows + 1), then each row as
# runs of (2-byte length, 1-byte code).
import json, struct, sys
import numpy as np

raw, cols, rows, lon0, lat0, dx, dy, codes, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4]), float(sys.argv[5]), float(sys.argv[6]), float(sys.argv[7]), sys.argv[8], sys.argv[9]
grid = np.memmap(raw, dtype=np.uint8, mode="r", shape=(rows, cols))
starts, body, at = [0], [], 0
counts = np.zeros(256, dtype=np.int64)
for r in range(rows):
    row = np.asarray(grid[r])
    counts += np.bincount(row, minlength=256)
    edges = np.flatnonzero(np.diff(row)) + 1
    begin = np.concatenate(([0], edges)); end = np.concatenate((edges, [cols]))
    parts = bytearray()
    for b, e in zip(begin.tolist(), end.tolist()):
        code, n = int(row[b]), e - b
        while n > 0:
            take = min(n, 65535)
            parts += struct.pack("<HB", take, code)
            n -= take
    body.append(bytes(parts)); at += len(parts); starts.append(at)
names = json.load(open(codes))
head = json.dumps({"lon0": lon0, "lat0": lat0, "dx": dx, "dy": dy, "cols": cols, "rows": rows, "codes": names}).encode()
with open(out, "wb") as f:
    f.write(struct.pack("<I", len(head))); f.write(head)
    f.write(struct.pack("<%dI" % len(starts), *starts))
    for b in body: f.write(b)
print("cells by code", {names[i] if i < len(names) else i: int(c) for i, c in enumerate(counts) if c})
print("bytes", at)
