# Snow lying on each dead vehicle, made from the vehicle's own outline: it gathers on the flat tops (roof, bonnet, boot),
# thins on the slopes (the glass), is lumpy, lit on top and blue underneath, with a little slid down and hanging at the edges.
# Writes <name>_snow@3x.png the same size as <name>@3x.png, laid over it by the game. Run: python3 carsnow.py <Art folder>
import sys, random
import numpy as np
import cv2
from PIL import Image

NAMES = ["car_0", "car_1", "car_2", "car_3", "car_burnt", "lib_minivan", "lib_van", "lib_oldcar", "lib_pickup", "lib_camper", "lib_bus"]


def snow_for(path, seed):
    rnd = random.Random(seed); im = np.array(Image.open(path).convert("RGBA")); h, w = im.shape[:2]
    solid = (im[:, :, 3] > 150).astype(np.uint8)
    solid = cv2.morphologyEx(solid, cv2.MORPH_OPEN, np.ones((7, 7), np.uint8))          # aerials, racks and mirrors carry none
    cols = solid.any(axis=0); top = np.where(cols, solid.argmax(axis=0), -1).astype(np.float32)
    xs = np.where(cols)[0]
    if len(xs) < 20: return None
    x0, x1 = xs[0], xs[-1]
    ts = top.copy(); ts[x0:x1 + 1] = cv2.GaussianBlur(top[x0:x1 + 1].reshape(1, -1), (0, 0), 2.0).ravel()
    slope = np.zeros(w, np.float32); slope[x0 + 4:x1 - 3] = np.abs(ts[x0 + 8:x1 + 1] - ts[x0:x1 - 7]) / 8.0
    flat = np.clip(1.0 - slope * 1.9, 0, 1)                                              # 1 on the level, 0 on anything steeper than about 30 degrees
    lump = np.array([rnd.random() for _ in range(w)], np.float32); lump = cv2.GaussianBlur(lump.reshape(1, -1), (0, 0), 9).ravel(); lump = (lump - lump.min()) / max(1e-6, lump.max() - lump.min())
    thick = flat * (8.0 + 6.5 * lump)                                                    # pixels at three to a point
    ends = np.clip(np.minimum(np.arange(w) - x0, x1 - np.arange(w)) / 10.0, 0, 1); thick *= ends
    low = ts > (ts[x0:x1 + 1].min() + (h - ts[x0:x1 + 1].min()) * 0.62); thick[low] *= 0.0   # nothing down at bumper height
    thick = cv2.GaussianBlur(thick.reshape(1, -1), (0, 0), 3.0).ravel(); thick[~cols] = 0
    a = np.zeros((h, w), np.float32); shade = np.zeros((h, w), np.float32)
    for x in range(x0, x1 + 1):
        t = thick[x]
        if t < 1.2: continue
        y_top = ts[x] - t * 0.8; y_bot = ts[x] + t * 0.22
        ya, yb = int(np.floor(y_top)), int(np.ceil(y_bot))
        for y in range(max(0, ya), min(h, yb + 1)):
            cov = min(1.0, y + 1 - y_top) if y == ya else (min(1.0, y_bot - y + 0.0) if y >= yb - 1 else 1.0)
            a[y, x] = max(0.0, cov); shade[y, x] = np.clip((y - y_top) / max(1.0, t), 0, 1)
    for _ in range(max(2, (x1 - x0) // 60)):                                             # here and there a tongue of it has slid over the edge
        x = rnd.randint(x0 + 12, x1 - 12)
        if thick[x] < 5: continue
        ln = rnd.randint(5, 11); wd = rnd.randint(3, 6)
        for dx in range(-wd, wd + 1):
            l2 = int(ln * (1 - (dx / (wd + 0.5)) ** 2)); xx = x + dx
            if 0 <= xx < w:
                y0 = int(ts[xx] + thick[xx] * 0.2)
                a[y0:min(h, y0 + l2), xx] = 1.0; shade[y0:min(h, y0 + l2), xx] = 0.85
    a = cv2.GaussianBlur(a, (0, 0), 0.7); shade = cv2.GaussianBlur(shade, (0, 0), 1.2)
    grain = cv2.GaussianBlur(np.random.RandomState(seed).rand(h, w).astype(np.float32), (0, 0), 0.8) - 0.5
    lit = np.array([0.90, 0.93, 0.96], np.float32); under = np.array([0.50, 0.58, 0.70], np.float32)
    k = np.clip(shade * 1.25 - 0.2, 0, 1)[:, :, None]
    rgb = lit * (1 - k) + under * k + grain[:, :, None] * 0.05
    out = np.dstack([np.clip(rgb, 0, 1), np.clip(a, 0, 1) * 0.96])
    return Image.fromarray((out * 255).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    art = sys.argv[1].rstrip("/")
    for i, n in enumerate(NAMES):
        s = snow_for("%s/%s@3x.png" % (art, n), 40 + i)
        if s is not None: s.save("%s/%s_snow@3x.png" % (art, n))
