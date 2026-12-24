# Round: the last of the room pieces: small things, hanging things and a few more big ones.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress3 import bar  # noqa: F401
from dress5 import ball, wheel  # noqa: F401
from dress6 import label, disc  # noqa: F401
from dress7 import case, rivets, gauge  # noqa: F401
from dress8 import poly  # noqa: F401

WOOD = (0.36, 0.24, 0.14)
STEEL = (0.58, 0.60, 0.62)
BRASS = (0.74, 0.60, 0.24)
IRON = (0.17, 0.18, 0.19)
RED = (0.58, 0.13, 0.11)


@piece("barrow2", 58, 43, 26, 38)
def barrow2(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 26); gr = (0.22, 0.42, 0.24)
    bar(c, 20, gy - 12, 56, gy - 20, 1.6, mul(WOOD, 1.4)); rrect(c, 50, gy - 22, 7, 3, 1.4); roundy(c, gy - 22, gy - 19, (0.10, 0.10, 0.10), hi=2.4)   # handles, legs, the wheel
    bar(c, 38, gy - 14, 42, gy - 0.6, 1.3, IRON); bar(c, 12, gy - 8, 24, gy - 14, 1.2, IRON); wheel(c, 10, gy - 7, 7, spokes=6)
    def tub(): c.move_to(6, gy - 26); c.line_to(46, gy - 26); c.line_to(40, gy - 12); c.line_to(16, gy - 12); c.close_path()
    tub(); lin(c, 6, gy - 26, 46, gy - 12, [(0, mul(gr, 1.6)), (0.5, gr), (1, mul(gr, 0.45))]); c.fill(); c.rectangle(5, gy - 27.4, 42, 1.8); roundy(c, gy - 27.4, gy - 25.6, mul(gr, 1.2), hi=1.7)
    c.move_to(8, gy - 27); c.curve_to(14, gy - 36, 30, gy - 38, 44, gy - 27); c.close_path(); lin(c, 0, gy - 38, 0, gy - 27, [(0, (0.34, 0.25, 0.16)), (1, (0.14, 0.10, 0.06))]); c.fill()   # a load of soil, a trowel stuck in it, two seed potatoes
    for _ in range(40): c.set_source_rgba(0.5, 0.4, 0.28, 0.4); c.arc(10 + rnd.random() * 32, gy - 28 - rnd.random() * 7, 0.4, 0, TAU); c.fill()
    bar(c, 30, gy - 34, 34, gy - 41, 1.2, mul(WOOD, 1.5)); ball(c, 20, gy - 33.4, 1.5, (0.66, 0.54, 0.34)); ball(c, 24, gy - 34.6, 1.3, (0.62, 0.50, 0.32))
    wear(c, rnd, W, H, gy, rust=8, dirt=0.3)


@piece("bowl", 24, 13, 12, 9)
def bowl(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 11)
    poly(c, [(3, gy), (21, gy), (18.4, gy - 6), (5.6, gy - 6)]); lin(c, 3, 0, 21, 0, [(0, mul(RED, 0.8)), (0.3, mul(RED, 1.7)), (1, mul(RED, 0.45))]); c.fill()   # a dog's bowl, licked clean, DOG on the side
    ell(c, cx, gy - 6, 6.4, 1.5); c.set_source_rgb(*mul(RED, 0.5)); c.fill(); ell(c, cx, gy - 5.8, 5.2, 1.0); c.set_source_rgb(0.74, 0.76, 0.78); c.fill()
    label(c, 8, gy - 1.4, "REX", 3, (0.94, 0.90, 0.80), a=0.85)
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)


@piece("bulb", 15, 37, 7, 5)
def bulb(c, rnd, W, H, cx, top):
    c.set_source_rgb(0.06, 0.06, 0.06); c.set_line_width(0.8); c.move_to(cx, 0); c.curve_to(cx + 0.6, 8, cx - 0.6, 16, cx, 22); c.stroke()   # twisted flex, a brass holder, a bare bulb gone dark
    c.rectangle(cx - 1.8, 21, 3.6, 4.4); roundx(c, cx - 1.8, cx + 1.8, BRASS, hi=1.7)
    c.move_to(cx - 1.6, 25.4); c.curve_to(cx - 5.4, 28, cx - 5, 34.6, cx, 34.6); c.curve_to(cx + 5, 34.6, cx + 5.4, 28, cx + 1.6, 25.4); c.close_path()
    g = cairo.RadialGradient(cx - 1.6, 29, 0.5, cx, 30.6, 5); g.add_color_stop_rgba(0, 0.96, 0.96, 0.90, 0.85); g.add_color_stop_rgba(0.6, 0.60, 0.62, 0.58, 0.55); g.add_color_stop_rgba(1, 0.20, 0.20, 0.20, 0.7); c.set_source(g); c.fill()
    c.set_source_rgba(0.10, 0.10, 0.10, 0.8); c.set_line_width(0.3); c.move_to(cx - 1, 26); c.line_to(cx - 1.4, 30); c.line_to(cx + 1.4, 30); c.line_to(cx + 1, 26); c.stroke()
    ell(c, cx - 2, 28.6, 0.8, 1.6); c.set_source_rgba(1, 1, 1, 0.5); c.fill()


@piece("cellbars", 76, 120, 38, 116)
def cellbars(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 36); L, R, T = 3, 73, gy - 112
    c.rectangle(L, T, R - L, 112); c.set_source_rgba(0.02, 0.02, 0.03, 0.5); c.fill()                                                     # the dark of the cell; a bunk and a bucket in it
    c.rectangle(L + 4, gy - 30, 34, 3); c.set_source_rgb(0.22, 0.22, 0.23); c.fill(); c.rectangle(L + 4, gy - 34, 34, 4); c.set_source_rgb(0.36, 0.36, 0.32); c.fill()
    rrect(c, 58, gy - 11, 8, 11, 1); roundx(c, 58, 66, (0.30, 0.31, 0.32))
    c.set_source_rgba(0.80, 0.80, 0.76, 0.6); c.set_line_width(0.4)                                                                         # tally marks scratched on the back wall
    for k in range(11): x = 12 + k * 2 + (k // 5) * 2; c.move_to(x, T + 30); c.line_to(x, T + 36); c.stroke()
    c.move_to(11, T + 35); c.line_to(21, T + 31); c.stroke(); c.move_to(23, T + 35); c.line_to(33, T + 31); c.stroke()
    for k in range(15):                                                                                                                    # the bars; the door is the right-hand part, standing ajar
        x = L + 2 + k * 4.8
        if k >= 9: continue
        c.rectangle(x, T, 2, 112); roundx(c, x, x + 2, (0.34, 0.35, 0.37), hi=1.9)
    for y in (T, gy - 60, gy - 4): c.rectangle(L, y, 44, 4); roundy(c, y, y + 4, (0.28, 0.29, 0.31), hi=1.9); rivets(c, L + 3, y + 2, L + 41, 9, 0.5)
    c.rectangle(L - 1, T - 2, R - L + 2, 4); roundy(c, T - 2, T + 2, (0.24, 0.25, 0.26), hi=2); c.rectangle(R - 3, T, 4, 112); roundx(c, R - 3, R + 1, (0.28, 0.29, 0.31), hi=1.9)
    c.save(); c.translate(R - 3, T + 4); c.transform(cairo.Matrix(-0.62, 0.10, 0, 1, 0, 0))                                                 # the door swung open toward us
    for k in range(7): c.rectangle(k * 4.6, 0, 2, 104); roundx(c, k * 4.6, k * 4.6 + 2, (0.44, 0.45, 0.47), hi=1.8)
    for y in (0, 50, 100): c.rectangle(0, y, 30, 4); lin(c, 0, y, 0, y + 4, [(0, (0.56, 0.58, 0.60)), (1, (0.20, 0.20, 0.22))]); c.fill()
    rrect(c, 24, 44, 9, 14, 1); lin(c, 24, 44, 33, 58, [(0, (0.50, 0.52, 0.54)), (1, (0.16, 0.16, 0.17))]); c.fill(); c.arc(28.5, 50, 1.3, 0, TAU); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
    c.restore()
    ball(c, 50, gy - 1.6, 1.6, BRASS); c.set_source_rgb(*BRASS); c.set_line_width(0.6); c.arc(50, gy - 1.6, 3, 0, TAU); c.stroke(); bar(c, 52, gy - 1, 57, gy - 1.4, 0.7, BRASS)   # the ring of keys on the floor
    wear(c, rnd, W, H, gy, rust=14, dirt=0.2)


@piece("cobweb", 44, 35, 20, 4)
def cobweb(c, rnd, W, H, cx, top):
    ox, oy = 2, 2; c.set_line_cap(cairo.LINE_CAP_ROUND)                                                                                     # a corner web: spokes fanning out, sagging rungs, dust caught in it, the spider
    spokes = [0.06, 0.34, 0.62, 0.92, 1.2, 1.46]
    c.set_source_rgba(0.86, 0.88, 0.90, 0.55); c.set_line_width(0.3)
    for a in spokes: ln = 38 - abs(a - 0.76) * 12; c.move_to(ox, oy); c.line_to(ox + math.cos(a) * ln, oy + math.sin(a) * ln * 0.86); c.stroke()
    for r in range(1, 8):
        d = r * 4.6
        for i in range(len(spokes) - 1):
            a0, a1 = spokes[i], spokes[i + 1]; l0 = min(d, 38 - abs(a0 - 0.76) * 12); l1 = min(d, 38 - abs(a1 - 0.76) * 12)
            x0, y0 = ox + math.cos(a0) * l0, oy + math.sin(a0) * l0 * 0.86; x1, y1 = ox + math.cos(a1) * l1, oy + math.sin(a1) * l1 * 0.86
            if (r * 3 + i) % 11 == 0: continue                                                                                             # a torn rung here and there
            mx, my = (x0 + x1) / 2 - math.cos((a0 + a1) / 2) * 1.2, (y0 + y1) / 2 - math.sin((a0 + a1) / 2) * 1.2 + 0.8
            c.set_source_rgba(0.86, 0.88, 0.90, 0.42); c.set_line_width(0.22); c.move_to(x0, y0); c.curve_to(mx, my, mx, my, x1, y1); c.stroke()
    for _ in range(22): a = rnd.random() * 1.4; d = 6 + rnd.random() * 26; c.set_source_rgba(0.70, 0.70, 0.66, 0.4); c.arc(ox + math.cos(a) * d, oy + math.sin(a) * d * 0.86, 0.3 + rnd.random() * 0.4, 0, TAU); c.fill()
    c.set_source_rgba(0.86, 0.88, 0.90, 0.5); c.set_line_width(0.22); c.move_to(22, 16); c.line_to(22, 27); c.stroke(); ball(c, 22, 28, 1.3, (0.10, 0.09, 0.08))
    c.set_source_rgb(0.08, 0.07, 0.06); c.set_line_width(0.25)
    for s_ in (-1, 1):
        for k in range(4): c.move_to(22, 28); c.line_to(22 + s_ * (1.6 + k * 0.4), 26.4 + k * 1.0); c.line_to(22 + s_ * (2.6 + k * 0.3), 27.6 + k * 1.1); c.stroke()


def pipe(c, x0, x1, y, r, col, flanges=()):
    c.rectangle(x0, y - r, x1 - x0, r * 2); roundy(c, y - r, y + r, col, hi=1.7, lo=0.32)
    for fx in flanges: c.rectangle(fx - 1.6, y - r - 1.4, 3.2, r * 2 + 2.8); roundy(c, y - r - 1.4, y + r + 1.4, mul(col, 0.8), hi=1.9); rivets(c, fx, y - r - 0.4, fx, 1, 0.4); rivets(c, fx, y + r + 0.4, fx, 1, 0.4)


@piece("coolpipes", 88, 62, 44, 1)
def coolpipes(c, rnd, W, H, cx, top):
    for hx in (14, 70):                                                                                                                    # hangers from the ceiling
        c.rectangle(hx - 0.8, 0, 1.6, 46); c.set_source_rgb(0.12, 0.12, 0.13); c.fill(); c.rectangle(hx - 4, 0, 8, 1.6); c.fill()
    pipe(c, 0, 88, 9, 6, (0.34, 0.50, 0.48), flanges=(26, 58)); pipe(c, 0, 88, 26, 7, (0.56, 0.46, 0.28), flanges=(40,)); pipe(c, 0, 88, 42, 4.4, (0.30, 0.40, 0.52), flanges=(20, 66))
    c.save(); c.rectangle(0, 19, 88, 14); c.clip(); c.set_source_rgba(0, 0, 0, 0.2); c.set_line_width(0.5)                                  # the middle one lagged and bandaged; the lagging split and hanging
    for k in range(34): c.move_to(k * 3, 19); c.line_to(k * 3 + 3, 33); c.stroke()
    c.restore()
    poly(c, [(52, 33), (62, 33), (60, 40), (57, 37), (54, 42)]); c.set_source_rgb(0.80, 0.78, 0.68); c.fill()
    c.rectangle(43, 46.4, 2.4, 6); roundx(c, 43, 45.4, STEEL); c.set_source_rgb(*RED); c.set_line_width(1.6); ell(c, 44.2, 55, 5, 5); c.stroke(); c.set_line_width(1.0); c.move_to(39.4, 55); c.line_to(49, 55); c.stroke(); ball(c, 44.2, 55, 1.2, IRON)   # a red hand-wheel valve on the small pipe
    c.set_source_rgba(0.50, 0.66, 0.74, 0.85); c.move_to(66, 46.4); c.curve_to(65, 49, 65.6, 50.6, 66, 51); c.curve_to(66.4, 50.6, 67, 49, 66, 46.4); c.fill(); ell(c, 66, 56, 0.8, 1.3); c.fill()   # a joint dripping
    label(c, 4, 11, "CHILLED", 3.2, (0.90, 0.92, 0.90), a=0.7); c.set_source_rgba(0.90, 0.92, 0.90, 0.7); poly(c, [(22, 7), (26, 9), (22, 11)]); c.fill()
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(18): x = rnd.random() * 88; y = rnd.choice((14, 32, 46)); lin(c, 0, y - 3, 0, y, [(0, (0.36, 0.17, 0.07, 0)), (1, (0.36, 0.17, 0.07, 0.6))]); c.rectangle(x, y - 4, 1 + rnd.random() * 2, 4); c.fill()
    c.restore()
    wear(c, rnd, W, H, 62, rust=10, dirt=0.0)


@piece("deadtree", 44, 76, 22, 72)
def deadtree(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 16)
    poly(c, [(14, gy), (30, gy), (28, gy - 9), (16, gy - 9)]); roundx(c, 14, 30, (0.56, 0.14, 0.12), hi=1.6); c.rectangle(15, gy - 10.4, 14, 1.8); roundx(c, 15, 29, (0.66, 0.18, 0.14))   # a red bucket of bricks to stand it in
    c.rectangle(cx - 1, gy - 62, 2, 52); roundx(c, cx - 1, cx + 1, (0.30, 0.20, 0.12), hi=1.6)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    for k in range(9):                                                                                                                     # a Christmas tree long dead: bare drooping branches, a few brown needles hanging on
        y = gy - 58 + k * 5.2; ln = 4 + k * 1.9
        for s_ in (-1, 1):
            ex, ey = cx + s_ * ln, y + 3 + k * 0.5; c.set_source_rgb(0.26, 0.18, 0.10); c.set_line_width(0.7); c.move_to(cx, y); c.curve_to(cx + s_ * ln * 0.5, y - 0.6, cx + s_ * ln * 0.8, y + 1, ex, ey); c.stroke()
            c.set_source_rgba(0.42, 0.34, 0.14, 0.85); c.set_line_width(0.3)
            for j in range(int(ln * 0.9)): t = (j + 1) / (ln * 0.9 + 1); px = cx + s_ * ln * t; py = y + (ey - y) * t * t; c.move_to(px, py); c.line_to(px + s_ * 0.8, py + 1.6 + rnd.random()); c.stroke()
    for (bx, by, col) in ((16, gy - 34, (0.70, 0.14, 0.12)), (28, gy - 42, (0.20, 0.40, 0.66)), (25, gy - 24, (0.80, 0.64, 0.20)), (13, gy - 20, (0.60, 0.62, 0.64)), (20, gy - 50, (0.70, 0.14, 0.12))):   # baubles still on it
        c.set_source_rgba(0.8, 0.8, 0.8, 0.6); c.set_line_width(0.2); c.move_to(bx, by - 2.4); c.line_to(bx, by - 1.4); c.stroke(); ball(c, bx, by, 1.5, col)
    c.set_source_rgba(0.80, 0.82, 0.84, 0.55); c.set_line_width(0.5); c.move_to(14, gy - 40); c.curve_to(18, gy - 34, 26, gy - 36, 30, gy - 30); c.curve_to(26, gy - 24, 16, gy - 26, 12, gy - 18); c.stroke()   # a loop of tinsel; the star, bent over
    c.save(); c.translate(cx + 1.6, gy - 64.6); c.rotate(0.5); pts = []
    for k in range(10): a = k * TAU / 10 - TAU / 4; r = 3.4 if k % 2 == 0 else 1.4; pts.append((math.cos(a) * r, math.sin(a) * r))
    poly(c, pts); lin(c, -3, -3, 3, 3, [(0, (0.96, 0.84, 0.36)), (1, (0.56, 0.42, 0.10))]); c.fill(); c.restore()
    c.set_source_rgba(0.40, 0.32, 0.14, 0.8)                                                                                                # the needles, all round it on the floor; one present, never opened
    for _ in range(60): nx = 4 + rnd.random() * 36; c.rectangle(nx, gy - 0.2 + rnd.random() * 1.6, 1.4, 0.3); c.fill()
    c.rectangle(31, gy - 7, 9, 7); lin(c, 31, gy - 7, 40, gy, [(0, (0.24, 0.44, 0.30)), (1, (0.10, 0.20, 0.14))]); c.fill(); c.rectangle(34.8, gy - 7, 1.4, 7); c.rectangle(31, gy - 4.2, 9, 1.2); c.set_source_rgb(0.80, 0.64, 0.20); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.15)


@piece("gallery", 85, 107, 42, 102)
def gallery(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 42); L, R, T = 3, 82, gy - 96
    c.rectangle(L, T + 12, R - L, 50); lin(c, 0, T + 12, 0, T + 62, [(0, (0.10, 0.06, 0.06)), (1, (0.20, 0.10, 0.09))]); c.fill()             # the back of the stall: three rails of tin ducks, a few shot flat, prizes on a shelf
    for j in range(3):
        y = T + 24 + j * 13; c.rectangle(L + 3, y, R - L - 6, 1.6); roundy(c, y, y + 1.6, STEEL)
        for i in range(6):
            x = L + 9 + i * 12 + (j % 2) * 5
            if x > R - 10: continue
            if (i * 2 + j * 3) % 7 == 0: c.rectangle(x - 3.4, y - 1, 7, 1); c.set_source_rgb(0.56, 0.46, 0.14); c.fill(); continue           # knocked down
            c.save(); c.translate(x, y - 3.4)
            ell(c, 0, 0, 3.8, 2.8); lin(c, -4, -3, 4, 3, [(0, (0.98, 0.84, 0.30)), (1, (0.60, 0.44, 0.08))]); c.fill(); ball(c, 2.8, -2.6, 1.9, (0.92, 0.76, 0.22)); poly(c, [(4.4, -2.8), (6.4, -2.2), (4.4, -1.6)]); c.set_source_rgb(0.86, 0.36, 0.12); c.fill(); c.arc(3.2, -3, 0.35, 0, TAU); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
            if (i + j) % 4 == 1: c.arc(-0.6, 0.2, 0.7, 0, TAU); c.set_source_rgb(0.05, 0.03, 0.02); c.fill()                                 # a pellet hole
            c.restore()
    for k, (px, col) in enumerate(((L + 10, (0.80, 0.50, 0.60)), (L + 22, (0.50, 0.36, 0.22)), (R - 22, (0.30, 0.50, 0.70)), (R - 11, (0.86, 0.80, 0.60)))):   # stuffed prizes along the top
        ball(c, px, T + 17, 3.2, col); ball(c, px, T + 12.6, 2.2, col); ball(c, px - 1.8, T + 11, 0.9, col); ball(c, px + 1.8, T + 11, 0.9, col)
    poly(c, [(L - 2, T + 12), (R + 2, T + 12), (R - 2, T), (L + 2, T)]); lin(c, 0, T, 0, T + 12, [(0, mul(RED, 1.6)), (1, mul(RED, 0.8))]); c.fill()   # a striped pelmet with a scalloped edge, the sign across it
    c.save(); poly(c, [(L - 2, T + 12), (R + 2, T + 12), (R - 2, T), (L + 2, T)]); c.clip()
    for k in range(0, 14, 2): c.rectangle(L - 2 + k * 6, T, 6, 12); c.set_source_rgba(0.94, 0.90, 0.78, 0.9); c.fill()
    c.restore()
    for k in range(14): c.arc(L + 1 + k * 6, T + 12, 3, 0, TAU / 2); c.set_source_rgb(*(mul(RED, 1.1) if k % 2 else (0.90, 0.86, 0.74))); c.fill()
    rrect(c, L + 14, T + 1.4, R - L - 28, 8, 1); c.set_source_rgb(0.10, 0.10, 0.20); c.fill(); label(c, L + 17, T + 7.6, "3 SHOTS A PENNY", 4.4, (0.96, 0.84, 0.36))
    for fx in (L, R - 3): c.rectangle(fx, T + 12, 3, 84); roundx(c, fx, fx + 3, mul(RED, 1.1), hi=1.6)
    case(c, L - 1, gy - 36, R - L + 2, 36, (0.34, 0.12, 0.12), 1); c.rectangle(L - 3, gy - 39, R - L + 6, 3.4); roundy(c, gy - 39, gy - 35.6, mul(WOOD, 1.5))   # the counter: a cork rifle chained to it, a dish of corks, pennies
    for k in range(9): c.set_source_rgba(0, 0, 0, 0.25); c.rectangle(L + 6 + k * 8.4, gy - 35, 0.5, 34); c.fill()
    bar(c, 20, gy - 41.6, 52, gy - 43, 1.6, (0.14, 0.14, 0.15)); poly(c, [(8, gy - 39.4), (22, gy - 43.4), (22, gy - 40.4), (10, gy - 37.6)]); lin(c, 8, gy - 43, 22, gy - 38, [(0, mul(WOOD, 1.7)), (1, mul(WOOD, 0.8))]); c.fill()
    c.set_source_rgb(0.40, 0.41, 0.42); c.set_line_width(0.5); c.set_dash([1.0, 0.7]); c.move_to(14, gy - 39); c.curve_to(12, gy - 30, 6, gy - 30, 6, gy - 36); c.stroke(); c.set_dash([])
    ell(c, 64, gy - 40, 5, 1.2); c.set_source_rgb(0.86, 0.84, 0.76); c.fill()
    for k in range(5): ball(c, 61 + k * 1.5, gy - 40.6, 0.8, (0.70, 0.54, 0.34))
    for k in range(4): ell(c, 72 + k * 1.6, gy - 39.6 - k * 0.3, 1.1, 0.4); c.set_source_rgb(0.62, 0.40, 0.20); c.fill()
    wear(c, rnd, W, H, gy, rust=4, dirt=0.25, col=(0.14, 0.08, 0.05))


@piece("grille", 68, 102, 34, 97)
def grille(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 34); wood = (0.28, 0.17, 0.10); L, R = 3, 65
    case(c, L, gy - 44, R - L, 44, wood, 1); c.rectangle(L - 2, gy - 47, R - L + 4, 3.4); roundy(c, gy - 47, gy - 43.6, mul(wood, 1.6))        # the teller's counter in panelled wood
    for px in (L + 4, L + 33): c.rectangle(px, gy - 39, 25, 32); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(px + 0.7, gy - 38.3, 23.6, 30.6); lin(c, px, gy - 39, px + 25, gy - 7, [(0, mul(wood, 1.3)), (1, mul(wood, 0.6))]); c.fill()
    T = gy - 92
    c.rectangle(L + 1, T, R - L - 2, 45); c.set_source_rgba(0.02, 0.02, 0.03, 0.4); c.fill()                                                # the brass grille above it: turned bars, a rail, the arched pay window with its sliding gate half down
    for k in range(15):
        x = L + 2 + k * 4.2
        if 5 <= k <= 9: c.rectangle(x, T, 1.3, 18); roundx(c, x, x + 1.3, BRASS, hi=1.7); continue
        c.rectangle(x, T, 1.3, 45); roundx(c, x, x + 1.3, BRASS, hi=1.7)
    for y in (T, T + 18): c.rectangle(L, y, R - L, 2.2); roundy(c, y, y + 2.2, BRASS, hi=1.6)
    c.rectangle(L, T - 3, R - L, 3.4); roundy(c, T - 3, T + 0.4, mul(wood, 1.6))
    wx0, wx1 = L + 2 + 5 * 4.2 - 1, L + 2 + 9 * 4.2 + 2.3
    c.rectangle(wx0, T + 20, wx1 - wx0, 25); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    for k in range(5): c.rectangle(wx0 + 1.6 + k * 4, T + 20, 1, 12); roundx(c, wx0 + 1.6 + k * 4, wx0 + 2.6 + k * 4, STEEL)
    c.rectangle(wx0, T + 31.4, wx1 - wx0, 1.4); c.set_source_rgb(*STEEL); c.fill()
    rrect(c, wx0 + 2, T + 6, wx1 - wx0 - 4, 9, 0.8); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); label(c, wx0 + 4, T + 12.4, "CLOSED", 3.6, BRASS)
    ell(c, cx, gy - 47, 9, 1.4); c.set_source_rgb(0.10, 0.08, 0.06); c.fill()                                                               # the worn dip of the coin tray; a pen on its chain; a bell; slips blown about
    c.set_source_rgb(0.50, 0.52, 0.54); c.set_line_width(0.4); c.set_dash([0.8, 0.6]); c.move_to(14, gy - 47); c.curve_to(12, gy - 38, 18, gy - 34, 16, gy - 30); c.stroke(); c.set_dash([]); bar(c, 16, gy - 30, 16.6, gy - 25, 0.7, (0.10, 0.10, 0.20))
    c.arc(54, gy - 47.4, 3.2, TAU / 2, TAU); lin(c, 51, 0, 57, 0, [(0, (0.96, 0.84, 0.44)), (1, (0.50, 0.38, 0.12))]); c.fill(); ball(c, 54, gy - 51, 0.8, BRASS)
    for (px, a) in ((8, 0.2), (26, -0.2), (44, 0.3), (56, -0.1)): c.save(); c.translate(px, gy - 0.9); c.rotate(a); c.rectangle(0, -0.5, 7, 1); c.set_source_rgb(0.86, 0.88, 0.80); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=3, dirt=0.25, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, gy - 44, R - L, 44, 10, col=(0.60, 0.44, 0.30), a=0.4)


@piece("hoist", 104, 104, 52, 98)
def hoist(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 50); yel = (0.80, 0.62, 0.12)
    for px in (10, 86):                                                                                                                    # a two-post car lift: posts on bolted feet, the cross beam, carriages and four swing arms
        c.rectangle(px - 4, gy - 3, 16, 3); roundy(c, gy - 3, gy, mul(yel, 0.7), hi=1.6); rivets(c, px - 2, gy - 1.5, px + 10, 4, 0.6)
        c.rectangle(px, gy - 92, 8, 89); roundx(c, px, px + 8, yel, hi=1.5, lo=0.4); c.rectangle(px + 2.6, gy - 88, 2.8, 80); c.set_source_rgba(0, 0, 0, 0.45); c.fill()
    c.rectangle(8, gy - 96, 88, 6); roundy(c, gy - 96, gy - 90, yel, hi=1.5); rivets(c, 12, gy - 93, 92, 14, 0.5)
    c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(0.9); c.move_to(18, gy - 90); c.curve_to(40, gy - 84, 64, gy - 84, 86, gy - 90); c.stroke()   # hydraulic hose slung across
    ay = gy - 44
    for px, s_ in ((10, 1), (86, -1)):
        rrect(c, px - 1.6, ay - 7, 11.2, 14, 1); lin(c, px, ay - 7, px + 10, ay + 7, [(0, (0.34, 0.35, 0.37)), (1, (0.10, 0.10, 0.11))]); c.fill()
        x0 = px + (8 if s_ > 0 else 0); bar(c, x0, ay + 1, x0 + s_ * 30, ay + 3, 3.0, (0.20, 0.21, 0.23)); bar(c, x0, ay - 2, x0 + s_ * 22, ay - 5, 2.6, (0.16, 0.17, 0.19))
        for dx, dy in ((30, 3), (22, -5)): ell(c, x0 + s_ * dx, ay + dy - 2.6, 3, 1); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()             # rubber pads
    rrect(c, 2, gy - 66, 8, 14, 1); c.set_source_rgb(0.12, 0.12, 0.13); c.fill(); ball(c, 6, gy - 62, 1.6, (0.14, 0.50, 0.20)); ball(c, 6, gy - 56.6, 1.6, (0.70, 0.14, 0.10))   # the control box
    c.rectangle(20, gy - 80, 16, 10); c.set_source_rgb(0.90, 0.88, 0.78); c.fill(); label(c, 21, gy - 76, "SWL 3 TON", 2.6); label(c, 21, gy - 72.4, "do not use", 2.4, (0.62, 0.12, 0.10), bold=False, italic=True)
    ell(c, cx, gy - 0.8, 24, 2.0); c.set_source_rgba(0.02, 0.02, 0.02, 0.7); c.fill()                                                        # the oil it leaked; an axle stand and a wheel brace on the floor
    poly(c, [(60, gy), (70, gy), (66.6, gy - 12), (63.4, gy - 12)]); lin(c, 60, 0, 70, 0, [(0, (0.70, 0.16, 0.12)), (1, (0.30, 0.07, 0.05))]); c.fill(); c.rectangle(63.6, gy - 17, 2.8, 5); roundx(c, 63.6, 66.4, STEEL)
    bar(c, 34, gy - 1, 48, gy - 1.6, 1.0, (0.74, 0.76, 0.78)); bar(c, 41, gy - 0.4, 41.6, gy - 4, 1.0, (0.74, 0.76, 0.78))
    wear(c, rnd, W, H, gy, rust=14, dirt=0.2); scuffs(c, rnd, 8, gy - 96, 88, 94, 16, col=(0.20, 0.18, 0.12))


@piece("hooks", 77, 34, 38, 4)
def hooks(c, rnd, W, H, cx, top):
    for hx in (8, 69): c.rectangle(hx - 0.8, 0, 1.6, 6); c.set_source_rgb(0.20, 0.20, 0.21); c.fill()
    c.rectangle(2, 4, 73, 3.4); roundy(c, 4, 7.4, STEEL, hi=1.5)                                                                             # the butcher's rail and its sliding hooks; one still carries a rag of something, one a chain
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    for k, x in enumerate((9, 19, 29, 39, 49, 59, 68)):
        rrect(c, x - 1.6, 3, 3.2, 5.4, 0.8); roundx(c, x - 1.6, x + 1.6, (0.30, 0.31, 0.32), hi=2)
        dx = (0, 0.6, -0.4, 0, 0.5, -0.6, 0)[k]
        for wd, col in ((1.9, (0.24, 0.25, 0.26)), (1.3, (0.76, 0.78, 0.80))):
            c.set_source_rgb(*col); c.set_line_width(wd); c.move_to(x, 8); c.line_to(x + dx, 22); c.curve_to(x + dx, 30, x + dx + 6, 30, x + dx + 6, 24.6); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.5); c.set_line_width(0.3); c.move_to(x - 0.4, 9); c.line_to(x + dx - 0.4, 21); c.stroke()
        c.set_source_rgba(0.34, 0.07, 0.06, 0.6); c.arc(x + dx + 3, 28.6, 1.1, 0, TAU / 2); c.fill()                                           # old blood in the bend
    poly(c, [(33, 24), (35.6, 24), (36, 32), (34.4, 30.4), (33.4, 33)]); c.set_source_rgb(0.30, 0.12, 0.10); c.fill()
    c.set_source_rgb(0.40, 0.41, 0.42); c.set_line_width(0.6); c.set_dash([1.1, 0.7]); c.move_to(64.4, 25); c.line_to(64.4, 33.6); c.stroke(); c.set_dash([])
    wear(c, rnd, W, H, 34, rust=8, dirt=0.0)


@piece("paperroll", 71, 52, 33, 48)
def paperroll(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 32); paper = (0.86, 0.83, 0.74); ox, oy, r = 26, gy - 21, 21
    poly(c, [(4, gy), (14, gy), (12, gy - 5), (7, gy - 5)]); c.set_source_rgb(*mul(WOOD, 0.8)); c.fill(); poly(c, [(38, gy), (48, gy), (45, gy - 5), (40, gy - 5)]); c.fill()   # chocks
    g = cairo.RadialGradient(ox - 7, oy - 8, 2, ox, oy, r); g.add_color_stop_rgb(0, *mul(paper, 1.12)); g.add_color_stop_rgb(0.7, *paper); g.add_color_stop_rgb(1, *mul(paper, 0.5)); c.arc(ox, oy, r, 0, TAU); c.set_source(g); c.fill()   # a reel of newsprint end on: the wound layers, the core, a brown wrapper torn back
    c.set_line_width(0.25)
    for k in range(14): c.set_source_rgba(0.30, 0.26, 0.18, 0.22); c.arc(ox, oy, 6 + k * 1.1, 0, TAU); c.stroke()
    ball(c, ox, oy, 5, (0.56, 0.44, 0.28)); c.arc(ox, oy, 3, 0, TAU); c.set_source_rgb(0.04, 0.03, 0.03); c.fill()
    c.set_source_rgb(0.50, 0.38, 0.22); c.set_line_width(2.4); c.arc(ox, oy, r - 0.6, TAU * 0.3, TAU * 0.74); c.stroke()
    c.rectangle(ox - 10, oy + 9, 12, 6); c.set_source_rgba(0.90, 0.88, 0.80, 0.9); c.fill(); label(c, ox - 9.2, oy + 13.4, "52 gsm", 2.6)
    c.move_to(ox + 14, oy + 15.6); c.curve_to(ox + 22, gy - 2, 54, gy - 5, 68, gy - 1.4); c.line_to(68, gy); c.line_to(ox + 10, gy); c.close_path(); lin(c, 0, gy - 8, 0, gy, [(0, mul(paper, 1.05)), (1, mul(paper, 0.6))]); c.fill()   # the web run out across the floor, torn off, boot-printed
    c.set_source_rgba(0.14, 0.12, 0.10, 0.5)
    for k in range(3): ell(c, 46 + k * 7, gy - 1.6 - (k % 2) * 0.6, 1.8, 0.5); c.fill()
    poly(c, [(66, gy - 1.6), (70, gy - 4), (69, gy - 0.4)]); c.set_source_rgb(*mul(paper, 0.9)); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)


@piece("papers", 42, 12, 24, 7)
def papers(c, rnd, W, H, cx, gy):
    sheets = ((4, gy + 0.6, 0.10, 0), (13, gy - 0.6, -0.22, 1), (22, gy + 1.4, 0.3, 0), (29, gy - 0.4, -0.08, 2), (9, gy + 2.6, -0.4, 0))      # loose sheets on the floor: a form, a letterhead, a page with a boot print, one face down
    for x, y, a, kind in sheets:
        c.save(); c.translate(x, y); c.rotate(a); poly(c, [(0, 0), (10, -0.6), (11.4, 1.6), (1.4, 2.2)]); lin(c, 0, -1, 11, 2, [(0, (0.92, 0.90, 0.82)), (1, (0.60, 0.58, 0.50))]); c.fill()
        c.set_source_rgba(0.10, 0.10, 0.12, 0.6)
        if kind == 0:
            for k in range(3): c.rectangle(2 + k * 0.3, 0.3 + k * 0.5, 6.6, 0.18); c.fill()
        elif kind == 1: c.set_source_rgba(0.56, 0.12, 0.10, 0.8); c.rectangle(2, 0.2, 3, 0.4); c.fill(); c.set_source_rgba(0.10, 0.10, 0.12, 0.6); c.rectangle(2.4, 1, 6, 0.18); c.fill()
        else: ell(c, 6, 0.8, 2.6, 0.6); c.set_source_rgba(0.14, 0.12, 0.10, 0.5); c.fill()
        c.restore()
    c.save(); c.translate(34, gy - 2); c.rotate(-0.5); poly(c, [(0, 0), (6, -1), (5, 2.6)]); c.set_source_rgb(0.80, 0.78, 0.68); c.fill(); c.restore()   # one curled up against the wall


@piece("pipes", 88, 16, 44, -3)
def pipes(c, rnd, W, H, cx, top):
    for hx in (20, 68):                                                                                                                    # a run of iron pipe under the ceiling on strap hangers, a joint weeping rust
        c.set_source_rgb(0.14, 0.14, 0.15); c.set_line_width(1.0); c.move_to(hx - 4.6, 0); c.line_to(hx - 4.6, 8); c.arc(hx, 8, 4.6, TAU / 2, 0); c.line_to(hx + 4.6, 0); c.stroke()
    pipe(c, 0, 88, 8, 3.6, (0.44, 0.45, 0.46), flanges=(34, 56))
    c.rectangle(40, 3.4, 10, 9.2); roundy(c, 3.4, 12.6, (0.50, 0.30, 0.16), hi=1.6)
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(16): x = rnd.random() * 88; c.set_source_rgba(0.40, 0.19, 0.08, 0.5); c.rectangle(x, 8 + rnd.random() * 2, 1 + rnd.random() * 2.4, 2); c.fill()
    c.restore()
    c.set_source_rgba(0.40, 0.19, 0.08, 0.8); c.rectangle(44.6, 12.6, 0.8, 2.6); c.fill()
    wear(c, rnd, W, H, 16, rust=6, dirt=0.0)


@piece("planter", 81, 69, 40, 65)
def planter(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 40); terra = (0.66, 0.34, 0.20)
    for lx in (6, 72): c.rectangle(lx, gy - 34, 3, 34); roundx(c, lx, lx + 3, WOOD, hi=1.5)                                                   # a potting bench in rough timber: a slatted top, a shelf under, a back rail of hooks
    for lx in (8, 70): c.rectangle(lx, gy - 60, 2.4, 26); roundx(c, lx, lx + 2.4, WOOD, hi=1.5)
    c.rectangle(6, gy - 62, 69, 3); roundy(c, gy - 62, gy - 59, mul(WOOD, 1.3)); c.rectangle(3, gy - 37, 75, 3.4); roundy(c, gy - 37, gy - 33.6, mul(WOOD, 1.5)); c.rectangle(6, gy - 14, 69, 2.4); roundy(c, gy - 14, gy - 11.6, mul(WOOD, 1.2))
    for k in range(7): c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(12 + k * 9.6, gy - 37, 0.5, 3.4); c.fill()

    def pot(x, y, s, plant):
        poly(c, [(x - 3.4 * s, y - 6 * s), (x + 3.4 * s, y - 6 * s), (x + 2.4 * s, y), (x - 2.4 * s, y)]); roundx(c, x - 3.4 * s, x + 3.4 * s, terra, hi=1.5)
        c.rectangle(x - 3.8 * s, y - 7.2 * s, 7.6 * s, 1.6 * s); roundx(c, x - 3.8 * s, x + 3.8 * s, mul(terra, 1.1), hi=1.5); ell(c, x, y - 7.2 * s, 3.4 * s, 0.7 * s); c.set_source_rgb(0.14, 0.10, 0.06); c.fill()
        c.set_line_cap(cairo.LINE_CAP_ROUND)
        if plant == 1:                                                                                                                     # a seedling that made it
            c.set_source_rgb(0.24, 0.46, 0.20); c.set_line_width(0.6); c.move_to(x, y - 7 * s); c.curve_to(x - 0.6, y - 11 * s, x + 0.6, y - 13 * s, x, y - 15 * s); c.stroke()
            for s_ in (-1, 1): ell(c, x + s_ * 1.8, y - 14 * s, 1.9, 0.9); c.set_source_rgb(0.30, 0.56, 0.24); c.fill()
        elif plant == 2:                                                                                                                   # one that did not: brown and bent over
            c.set_source_rgb(0.40, 0.30, 0.14); c.set_line_width(0.5); c.move_to(x, y - 7 * s); c.curve_to(x + 0.6, y - 12 * s, x + 3, y - 12 * s, x + 4, y - 8 * s); c.stroke()
        elif plant == 3:                                                                                                                   # onion tops
            c.set_source_rgb(0.34, 0.52, 0.26); c.set_line_width(0.7)
            for k in range(3): c.move_to(x - 1 + k, y - 7 * s); c.curve_to(x - 2 + k * 1.4, y - 14 * s, x - 3 + k * 2.6, y - 17 * s, x - 4 + k * 3.6, y - 19 * s); c.stroke()
    for k, pl in enumerate((1, 2, 3, 0, 1, 2, 1)): pot(12 + k * 9.6, gy - 37, 1.0, pl)
    c.save(); c.translate(62, gy - 15.4); c.rotate(1.2); pot(0, 0, 0.9, 0); c.restore(); pot(16, gy - 14, 0.9, 0); pot(26, gy - 14, 0.9, 0)        # spares on the shelf, one tipped; a bag of compost slumped beside them
    poly(c, [(36, gy - 14), (37, gy - 26), (52, gy - 27), (54, gy - 14)]); lin(c, 36, gy - 27, 54, gy - 14, [(0, (0.24, 0.44, 0.26)), (1, (0.10, 0.20, 0.12))]); c.fill(); label(c, 39, gy - 18.6, "COMPOST", 2.6, (0.90, 0.88, 0.70))
    for k, hx in enumerate((18, 30, 44, 58)):                                                                                              # tools on the rail: trowel, fork, a ball of twine, seed packets pegged up
        c.rectangle(hx - 0.3, gy - 59, 0.6, 2); c.set_source_rgb(*STEEL); c.fill()
        if k == 0: bar(c, hx, gy - 57, hx, gy - 52, 1.2, mul(WOOD, 1.6)); poly(c, [(hx - 1.6, gy - 52), (hx + 1.6, gy - 52), (hx, gy - 45)]); c.set_source_rgb(0.56, 0.58, 0.60); c.fill()
        elif k == 1:
            bar(c, hx, gy - 57, hx, gy - 52, 1.2, mul(WOOD, 1.6))
            for d in (-1.4, 0, 1.4): bar(c, hx + d, gy - 52, hx + d, gy - 46, 0.5, STEEL)
        elif k == 2: ball(c, hx, gy - 54.6, 2.6, (0.72, 0.62, 0.40))
        else:
            for j in range(2): c.rectangle(hx - 4 + j * 5, gy - 57, 4, 5.6); c.set_source_rgb(*((0.90, 0.86, 0.70), (0.80, 0.50, 0.20))[j]); c.fill(); ball(c, hx - 2 + j * 5, gy - 54, 1, ((0.70, 0.16, 0.12), (0.30, 0.50, 0.22))[j])
    rrect(c, 60, gy - 10, 12, 10, 1); roundx(c, 60, 72, (0.30, 0.44, 0.30)); c.set_source_rgb(0.30, 0.44, 0.30); c.set_line_width(1.0); c.move_to(72, gy - 7); c.curve_to(78, gy - 9, 78, gy - 13, 80, gy - 13.6); c.stroke(); c.arc(66, gy - 10, 5, TAU / 2, TAU); c.stroke()   # a watering can
    for _ in range(40): c.set_source_rgba(0.26, 0.19, 0.12, 0.7); c.arc(8 + rnd.random() * 60, gy - 0.3 + rnd.random() * 1.2, 0.4, 0, TAU); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.14, 0.09, 0.05))


@piece("pupil", 49, 50, 7, 27)
def pupil(c, rnd, W, H, cx, gy):
    # a school desk and its chair thrown over on their sides, an exercise book and a pencil beside them
    tube = (0.46, 0.48, 0.50); top = (0.66, 0.50, 0.26)
    c.save(); c.translate(22, 16); c.rotate(-0.16)                                                                                         # the desk on its side: the frame, the lid seen edge on, the book box
    for (x0, y0, x1, y1) in ((-18, -10, 14, -10), (-18, 10, 14, 10), (-18, -10, -18, 10), (-4, -10, -4, 10)): bar(c, x0, y0, x1, y1, 1.6, tube)
    c.rectangle(14, -13, 4, 26); lin(c, 14, 0, 18, 0, [(0, mul(top, 1.4)), (1, mul(top, 0.6))]); c.fill(); c.rectangle(7, -9, 7, 18); lin(c, 7, -9, 14, 9, [(0, (0.30, 0.31, 0.33)), (1, (0.12, 0.12, 0.13))]); c.fill()
    for fy in (-10, 10): ball(c, -18, fy, 1.3, (0.08, 0.08, 0.08))
    c.restore()
    c.save(); c.translate(24, 38); c.rotate(0.14)                                                                                          # the chair below it, flat on its back
    for (x0, y0, x1, y1) in ((-16, -4, 6, -4), (-16, 4, 6, 4), (-16, -4, -16, 4), (6, -4, 6, 4), (6, 0, 20, 0)): bar(c, x0, y0, x1, y1, 1.4, tube)
    rrect(c, 2, -5.4, 4, 10.8, 1); lin(c, 2, 0, 6, 0, [(0, mul(top, 1.4)), (1, mul(top, 0.6))]); c.fill(); rrect(c, 16, -5, 7, 10, 1.2); lin(c, 16, -5, 23, 5, [(0, mul(top, 1.5)), (1, mul(top, 0.7))]); c.fill()
    for fy in (-4, 4): ball(c, -16, fy, 1.1, (0.08, 0.08, 0.08))
    c.restore()
    c.save(); c.translate(38, 24); c.rotate(0.3); c.rectangle(0, 0, 8, 6); lin(c, 0, 0, 8, 6, [(0, (0.24, 0.40, 0.60)), (1, (0.10, 0.18, 0.30))]); c.fill(); c.rectangle(1.4, 1.4, 5, 1.8); c.set_source_rgb(0.90, 0.88, 0.80); c.fill(); c.restore()
    bar(c, 40, 34, 46, 33, 0.6, (0.86, 0.66, 0.14)); c.set_source_rgba(0.80, 0.80, 0.76, 0.5); c.set_line_width(0.3); c.move_to(34, 12); c.line_to(37, 10); c.line_to(36, 13); c.stroke()   # a pencil; something carved into the lid's edge
    wear(c, rnd, W, H, 50, rust=5, dirt=0.0)


@piece("rack", 48, 88, 24, 84)
def rack(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 24); L, R, T = 4, 44, gy - 78
    for px in (L, R - 2): c.rectangle(px, T, 2, 78); roundx(c, px, px + 2, (0.44, 0.46, 0.48), hi=1.6)                                        # steel shelving, slotted uprights, five shelves, nearly stripped
    for px in (L + 0.6, R - 1.4):
        for k in range(24): c.rectangle(px, T + 2 + k * 3.2, 0.8, 1.4); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
    ys = [T + 2, T + 20, T + 38, T + 56, gy - 4]
    for y in ys: c.rectangle(L - 1, y, R - L + 2, 2.4); roundy(c, y, y + 2.4, (0.50, 0.52, 0.54), hi=1.5); c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(L, y + 2.4, R - L, 1.6); c.fill()
    c.rectangle(L + 8, ys[2] - 1.6, 14, 1.6); c.set_source_rgb(0.90, 0.88, 0.78); c.fill(); label(c, L + 9, ys[2] - 0.2, "2 for 1", 1.9, (0.62, 0.12, 0.10))   # a shelf-edge ticket

    def tin(x, y, col, h=6.4): c.rectangle(x, y - h, 4.4, h); roundx(c, x, x + 4.4, (0.70, 0.72, 0.74), hi=1.3); c.rectangle(x, y - h + 1.2, 4.4, h - 2.6); roundx(c, x, x + 4.4, col, hi=1.5); ell(c, x + 2.2, y - h, 2.2, 0.5); c.set_source_rgb(0.80, 0.82, 0.84); c.fill()

    def carton(x, y, w, h, col): c.rectangle(x, y - h, w, h); lin(c, x, y - h, x + w, y, [(0, mul(col, 1.3)), (1, mul(col, 0.6))]); c.fill(); c.set_source_rgba(1, 1, 1, 0.5); c.rectangle(x + 1, y - h + 1.4, w - 2, 1.2); c.fill()
    tin(L + 4, ys[1], (0.62, 0.14, 0.12)); tin(L + 9.4, ys[1], (0.62, 0.14, 0.12)); carton(L + 26, ys[1], 8, 11, (0.24, 0.40, 0.60))
    c.save(); c.translate(L + 22, ys[2] - 2.2); c.rotate(TAU / 4); tin(-2.2, 3.2, (0.24, 0.46, 0.26)); c.restore()                               # one on its side
    carton(L + 5, ys[3], 10, 8, (0.80, 0.62, 0.20)); carton(L + 16, ys[3], 6, 12, (0.86, 0.84, 0.76)); tin(L + 30, ys[3], (0.30, 0.34, 0.56))
    rrect(c, L + 6, ys[4] - 9, 9, 9, 1.4); roundx(c, L + 6, L + 15, (0.86, 0.86, 0.82), hi=1.1); c.rectangle(L + 9, ys[4] - 11, 3, 2.4); c.set_source_rgb(0.20, 0.36, 0.66); c.fill()   # a bleach bottle, a crushed box
    poly(c, [(L + 22, ys[4]), (L + 24, ys[4] - 4), (L + 35, ys[4] - 3), (L + 36, ys[4])]); c.set_source_rgb(0.50, 0.40, 0.26); c.fill()
    c.set_source_rgba(0.60, 0.60, 0.56, 0.35)                                                                                               # dust, and a clean ring where a tin stood
    for y in ys[:4]: c.rectangle(L + 2, y - 0.5, R - L - 4, 0.5); c.fill()
    ell(c, L + 20, ys[1] - 0.3, 2.2, 0.4); c.set_source_rgba(0.60, 0.62, 0.64, 0.8); c.fill()
    for (px, a) in ((8, 0.2), (30, -0.3)): c.save(); c.translate(px, gy - 0.8); c.rotate(a); c.rectangle(0, -1.6, 5, 2.2); roundy(c, -1.6, 0.6, (0.62, 0.14, 0.12)); c.restore()
    wear(c, rnd, W, H, gy, rust=10, dirt=0.2)


@piece("tile", 52, 39, 26, 4)
def tile(c, rnd, W, H, cx, top):
    c.rectangle(0, 2, 52, 1.4); roundy(c, 2, 3.4, (0.80, 0.80, 0.78)); c.rectangle(14, 2, 1.2, 5); c.rectangle(40, 2, 1.2, 3); c.set_source_rgb(0.70, 0.70, 0.68); c.fill()   # the grid the ceiling hung in; one tile swung down on a corner, stained; wires out of the hole
    c.rectangle(15, 3.4, 25, 3); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    c.save(); c.translate(15, 4); c.rotate(0.5); c.rectangle(0, 0, 27, 3); lin(c, 0, 0, 0, 3, [(0, (0.86, 0.85, 0.80)), (1, (0.50, 0.49, 0.45))]); c.fill()
    c.save(); c.rectangle(0, 0, 27, 3); c.clip(); g = cairo.RadialGradient(16, 1.5, 0.5, 16, 1.5, 8); g.add_color_stop_rgba(0, 0.44, 0.32, 0.14, 0.8); g.add_color_stop_rgba(1, 0.44, 0.32, 0.14, 0); c.set_source(g); c.paint()
    for _ in range(30): c.set_source_rgba(0.2, 0.2, 0.2, 0.3); c.arc(rnd.random() * 27, rnd.random() * 3, 0.2, 0, TAU); c.fill()
    c.restore(); poly(c, [(27, 0), (30, 1), (27, 3), (28.4, 1.6)]); c.set_source_rgb(0.74, 0.73, 0.68); c.fill(); c.restore()
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    for k, (col, ex, ey) in enumerate((((0.62, 0.14, 0.12), 31, 30), ((0.10, 0.10, 0.10), 35, 36), ((0.20, 0.30, 0.56), 27, 24))):
        c.set_source_rgb(*col); c.set_line_width(0.7); c.move_to(28 + k * 3, 5); c.curve_to(26 + k * 4, 14, 34 - k * 3, 20, ex, ey); c.stroke(); c.set_source_rgb(0.80, 0.56, 0.24); c.set_line_width(0.5); c.move_to(ex, ey); c.line_to(ex + 0.3, ey + 1.6); c.stroke()
    c.set_source_rgba(0.86, 0.85, 0.80, 0.6)
    for _ in range(8): c.arc(22 + rnd.random() * 14, 10 + rnd.random() * 26, 0.3, 0, TAU); c.fill()


@piece("vine", 74, 70, 33, 5)
def vine(c, rnd, W, H, cx, top):
    c.set_line_cap(cairo.LINE_CAP_ROUND)                                                                                                   # ivy come in through the ceiling: trailing stems of different lengths, leaves paired down them, a few gone yellow

    def leaf(x, y, a, s, col):
        c.save(); c.translate(x, y); c.rotate(a); c.scale(s, s)
        c.move_to(0, 0); c.curve_to(1.6, -1.6, 3.6, -1.8, 4.4, -0.6); c.line_to(5.6, 0); c.line_to(4.4, 0.6); c.curve_to(3.6, 1.8, 1.6, 1.6, 0, 0); c.close_path()
        lin(c, 0, -1.8, 0, 1.8, [(0, mul(col, 1.5)), (1, mul(col, 0.6))]); c.fill(); c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.2); c.move_to(0.4, 0); c.line_to(5, 0); c.stroke(); c.restore()
    for k, (x0, ln, sway) in enumerate(((6, 44, 3), (16, 62, -4), (27, 34, 2), (36, 56, 4), (47, 66, -3), (58, 40, 3), (68, 52, -2))):
        pts = []
        for j in range(int(ln / 2) + 1): t = j / (ln / 2.0); pts.append((x0 + math.sin(t * 3.4 + k) * sway * t, 1 + t * ln))
        c.set_source_rgb(0.20, 0.26, 0.12); c.set_line_width(0.7); c.move_to(*pts[0])
        for p in pts[1:]: c.line_to(*p)
        c.stroke()
        for j, (px, py) in enumerate(pts):
            if j % 2: continue
            t = py / 68.0; col = (0.20, 0.42, 0.20) if (j + k) % 7 else (0.60, 0.54, 0.20)
            s = 1.0 - t * 0.35; leaf(px, py, 0.5 + (j % 3) * 0.2, s, col); leaf(px, py, TAU / 2 - 0.5 - (j % 3) * 0.2, s, mul(col, 0.9))
        leaf(pts[-1][0], pts[-1][1], TAU / 4, 0.7, (0.30, 0.52, 0.24))
    c.set_source_rgba(0.20, 0.26, 0.12, 0.9); c.set_line_width(0.4)                                                                          # fine roots clinging along the top
    for _ in range(18): x = rnd.random() * 74; c.move_to(x, 0); c.rel_line_to((rnd.random() - 0.5) * 3, 1.5 + rnd.random() * 2.4); c.stroke()
