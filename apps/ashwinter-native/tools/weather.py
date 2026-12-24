# Worn-in pass for the flat painted props: light from above, shade gathering at the base and inside the outline,
# blotchy dirt and a fine grain. Reads the picture from git HEAD so running it twice does not stack.
import sys, subprocess, io, zlib, numpy as np, cv2
from PIL import Image
ART = '/home/claude/arcade/apps/ashwinter-native/Art/'
def orig(name):
    b = subprocess.run(['git', '-C', ART, 'show', 'HEAD:./' + name], capture_output=True).stdout
    return Image.open(io.BytesIO(b)).convert('RGBA')
def worn(im, seed, k=1.0):
    a = np.asarray(im).astype(np.float32); h, w = a.shape[:2]; al = a[:, :, 3] / 255.0
    rng = np.random.default_rng(seed)
    yy = np.linspace(0, 1, h, dtype=np.float32)[:, None]
    light = 1.06 - 0.20 * k * yy ** 1.6                       # lit from above, darker toward the floor
    r = max(3, int(min(w, h) * 0.07)) | 1
    inner = cv2.GaussianBlur(al, (0, 0), r / 2.0)              # falls off toward the outline
    occ = 1 - 0.22 * k * np.clip(1 - inner, 0, 1) ** 1.3
    n = rng.random((max(2, h // 22), max(2, w // 22))).astype(np.float32)
    blot = cv2.resize(n, (w, h), interpolation=cv2.INTER_CUBIC)
    n2 = rng.random((max(2, h // 7), max(2, w // 7))).astype(np.float32)
    blot = 0.65 * blot + 0.35 * cv2.resize(n2, (w, h), interpolation=cv2.INTER_CUBIC)
    dirt = np.clip((blot - 0.5) * 2.2, 0, 1) * 0.16 * k        # patches only, not an even film
    grain = 1 + (rng.random((h, w)).astype(np.float32) - 0.5) * 0.07
    tint = np.array([0.80, 0.93, 1.10], np.float32)            # dirt takes blue out first: brown
    out = a.copy()
    for c in range(3):
        v = a[:, :, c] * light * occ * grain * (1 - dirt * tint[c])
        out[:, :, c] = np.clip(v, 0, 255)
    return Image.fromarray(out.astype(np.uint8), 'RGBA')
if __name__ == '__main__':
    k = float(sys.argv[1])
    for name in sys.argv[2:]:
        im = worn(orig(name), zlib.crc32(name.encode()), k); im.save(ART + name)
    print(len(sys.argv) - 2, 'pictures')
