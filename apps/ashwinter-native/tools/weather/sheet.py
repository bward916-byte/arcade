# before / after sheet: the HEAD picture on the left of each pair, the file as it is now on the right
import sys, weather
from PIL import Image
out = sys.argv[1]; names = sys.argv[2:]; H = 150; cells = []
for n in names:
    a = weather.orig(n); b = Image.open(weather.ART + n).convert('RGBA'); s = H / max(a.height, 1); s = min(s, 190 / a.width)
    sz = (max(1, int(a.width * s)), max(1, int(a.height * s))); cells.append((a.resize(sz, Image.LANCZOS), b.resize(sz, Image.LANCZOS)))
cols = 4; rows = (len(cells) + cols - 1) // cols; W = 400
sh = Image.new('RGBA', (cols * W, rows * (H + 16)), (58, 54, 50, 255))
for i, (a, b) in enumerate(cells):
    x = (i % cols) * W; y = (i // cols) * (H + 16) + 8
    sh.alpha_composite(a, (x + 100 - a.width // 2, y + H - a.height)); sh.alpha_composite(b, (x + 300 - b.width // 2, y + H - b.height))
sh.convert('RGB').save(out)
