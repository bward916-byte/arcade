# New room objects (not repaints): first ten. They register with dress.py's table and are listed for the game in Sources/MoreProps.swift,
# which has to give the same sizes. Run through dress.py.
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


def panelled(c, x, y, w, h, col, n=1):
    # a wooden front with n sunk panels side by side
    case(c, x, y, w, h, col, 1); pw = (w - 3 - (n - 1) * 2) / float(n)
    for k in range(n):
        px = x + 1.5 + k * (pw + 2); c.rectangle(px, y + 2, pw, h - 4); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(px + 0.7, y + 2.7, pw - 1.4, h - 5.4); lin(c, px, y, px + pw, y + h, [(0, mul(col, 1.3)), (1, mul(col, 0.6))]); c.fill()


@piece("produce", 76, 58, 38, 54)
def produce(c, rnd, W, H, cx, gy):
    # a greengrocer's stepped stand: three sloped trays of crates, mostly rot and empty paper, a set of scales
    contact(c, cx, gy, 38)
    for lx in (6, 67): c.rectangle(lx, gy - 40, 3, 40); roundx(c, lx, lx + 3, WOOD, hi=1.5)
    bar(c, 8, gy - 6, 68, gy - 6, 1.2, WOOD)
    goods = (((0.66, 0.20, 0.14), 3), ((0.74, 0.56, 0.14), 1), ((0.30, 0.42, 0.18), 2), ((0.50, 0.30, 0.42), 0), ((0.70, 0.40, 0.12), 2), ((0.36, 0.30, 0.20), 4))
    for row in range(3):
        y = gy - 14 - row * 13
        poly(c, [(4, y), (72, y), (70, y - 4), (6, y - 4)]); lin(c, 0, y - 4, 0, y, [(0, mul(WOOD, 1.6)), (1, mul(WOOD, 0.8))]); c.fill()
        for k in range(3):
            x = 7 + k * 21.6; col, n = goods[(row * 3 + k) % 6]
            c.rectangle(x, y - 10, 19, 7); lin(c, x, y - 10, x + 19, y - 3, [(0, (0.60, 0.48, 0.30)), (1, (0.30, 0.23, 0.13))]); c.fill(); c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(x, y - 6.6, 19, 0.4); c.fill()
            c.rectangle(x + 1, y - 10.6, 17, 1.4); c.set_source_rgb(0.30, 0.44, 0.62) if (row + k) % 2 else c.set_source_rgb(0.86, 0.84, 0.76); c.fill()   # tissue lining the crate
            for j in range(n + 2):
                bx = x + 2.6 + j * (14.0 / (n + 2)); bad = (j + k + row) % 3 == 0
                if j < n: ball(c, bx + 1, y - 11.6, 1.9, mul(col, 0.45) if bad else col)
            rrect(c, x + 5, y - 6, 9, 3.6, 0.4); c.set_source_rgb(0.90, 0.88, 0.78); c.fill(); label(c, x + 6, y - 3.2, ("4d lb", "6d", "2 for 3d")[(row + k) % 3], 2.0)
    c.rectangle(30, gy - 52, 1, 8); c.set_source_rgb(*BRASS); c.fill(); bar(c, 22, gy - 52, 40, gy - 52, 0.8, BRASS)                                        # the scales hung over it, one pan down
    for (px, dy) in ((22, 7), (40, 4)): c.set_source_rgba(0.6, 0.6, 0.6, 0.7); c.set_line_width(0.25); c.move_to(px, gy - 52); c.line_to(px - 3, gy - 52 + dy); c.move_to(px, gy - 52); c.line_to(px + 3, gy - 52 + dy); c.stroke(); c.arc(px, gy - 52 + dy, 3.4, 0, TAU / 2); c.set_source_rgb(*BRASS); c.fill()
    for _ in range(6): ball(c, 10 + rnd.random() * 56, gy - 1.2, 1.2, (0.24, 0.18, 0.10))                                                                   # what rolled off and rotted
    c.set_source_rgba(0.12, 0.10, 0.06, 0.6)
    for _ in range(8): c.arc(12 + rnd.random() * 52, gy - 18 - rnd.random() * 26, 0.3, 0, TAU); c.fill()                                                    # flies
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25)


@piece("dispensary", 84, 104, 42, 100)
def dispensary(c, rnd, W, H, cx, gy):
    # the chemist's back wall: a counter of small labelled drawers, shelves of bottles and jars above, a pair of carboys, most of it rifled
    contact(c, cx, gy, 42); wood = (0.26, 0.15, 0.09); L, R, T = 3, 81, gy - 96
    case(c, L, T, R - L, 96, wood, 1); c.rectangle(L - 1.4, T - 2.4, R - L + 2.8, 3.2); roundy(c, T - 2.4, T + 0.8, mul(wood, 1.5))
    for j in range(3):                                                                                                                                         # shelves and what is left on them
        y = T + 16 + j * 15; c.rectangle(L + 3, y - 13, R - L - 6, 13); lin(c, 0, y - 13, 0, y, [(0, (0.05, 0.04, 0.03)), (1, (0.14, 0.10, 0.07))]); c.fill()
        c.rectangle(L + 2, y, R - L - 4, 1.6); roundy(c, y, y + 1.6, mul(wood, 1.5))
        x = L + 5
        while x < R - 8:
            kind = rnd.random(); w = 3.4 + rnd.random() * 2.4; h = 6 + rnd.random() * 5
            if kind < 0.3: x += w + 1.6; continue                                                                                                              # a gap where something went
            col = ((0.30, 0.20, 0.08), (0.12, 0.26, 0.40), (0.16, 0.34, 0.20), (0.70, 0.70, 0.66))[int(rnd.random() * 4)]
            if kind > 0.92: c.save(); c.translate(x + h / 2, y - w / 2); c.rotate(TAU / 4); rrect(c, -w / 2, -h / 2, w, h, 1); roundx(c, -w / 2, w / 2, col, hi=1.8); c.restore(); x += h + 1.4; continue   # knocked over
            rrect(c, x, y - h, w, h, 0.9); roundx(c, x, x + w, col, hi=1.9, lo=0.4); c.rectangle(x + w * 0.3, y - h - 1.4, w * 0.4, 1.6); c.set_source_rgb(0.10, 0.09, 0.08); c.fill()
            c.rectangle(x + 0.4, y - h * 0.62, w - 0.8, h * 0.34); c.set_source_rgba(0.92, 0.90, 0.80, 0.9); c.fill(); x += w + 1.2
    for k, (bx, col) in enumerate(((L + 12, (0.14, 0.40, 0.30)), (R - 12, (0.50, 0.14, 0.16)))):                                                                 # the show carboys on top, coloured water
        ball(c, bx, T - 9, 6.4, col); c.rectangle(bx - 1.6, T - 19, 3.2, 5); roundx(c, bx - 1.6, bx + 1.6, mul(col, 1.3)); ball(c, bx, T - 20, 1.9, (0.80, 0.80, 0.76)); ell(c, bx - 2.2, T - 11, 1.4, 2.2); c.set_source_rgba(1, 1, 1, 0.4); c.fill()
    cy = gy - 44                                                                                                                                                 # the drawer bank: four rows of little drawers with brass pulls and cards; some pulled out and emptied
    c.rectangle(L - 2, cy - 3, R - L + 4, 3.4); roundy(c, cy - 3, cy + 0.4, mul(wood, 1.7))
    for j in range(4):
        for i in range(8):
            x, y = L + 3 + i * 9.1, cy + 3 + j * 9.4; out = (i * 3 + j * 5) % 11 == 0
            c.rectangle(x, y, 8.3, 8.2); c.set_source_rgba(0, 0, 0, 0.5); c.fill()
            if out: c.rectangle(x + 0.6, y + 0.6, 7.1, 7); c.set_source_rgb(0.03, 0.02, 0.02); c.fill(); continue
            c.rectangle(x + 0.6, y + 0.6, 7.1, 7); lin(c, x, y, x + 8, y + 8, [(0, mul(wood, 1.45)), (1, mul(wood, 0.8))]); c.fill()
            c.rectangle(x + 1.8, y + 1.6, 4.8, 2.4); c.set_source_rgb(0.88, 0.86, 0.76); c.fill(); ball(c, x + 4.2, y + 5.8, 0.8, BRASS)
    rrect(c, 34, cy - 12, 9, 9, 0.6); lin(c, 34, cy - 12, 43, cy - 3, [(0, (0.80, 0.80, 0.78)), (1, (0.40, 0.40, 0.40))]); c.fill(); c.arc(38.5, cy - 12, 3.4, TAU / 2, TAU); c.set_source_rgb(*BRASS); c.fill()   # a pill counter and a mortar on the counter, the poisons book
    c.arc(54, cy - 3.4, 3.6, 0, TAU / 2); c.close_path(); c.set_source_rgb(0.84, 0.83, 0.78); c.fill(); bar(c, 54, cy - 5, 58, cy - 9.6, 1.1, (0.84, 0.83, 0.78))
    c.rectangle(64, cy - 5, 11, 2); c.set_source_rgb(0.20, 0.10, 0.10); c.fill(); label(c, 12, T + 6.6, "DISPENSING", 3.6, BRASS)
    for (px, col) in ((14, (0.30, 0.20, 0.08)), (30, (0.12, 0.26, 0.40)), (66, (0.70, 0.70, 0.66))): c.save(); c.translate(px, gy - 1.4); c.rotate(TAU / 4 + 0.1); rrect(c, -1.4, -3.6, 2.8, 7.2, 0.9); roundx(c, -1.4, 1.4, col, hi=1.8); c.restore()
    for _ in range(26): c.set_source_rgba(0.90, 0.90, 0.86, 0.8); c.arc(8 + rnd.random() * 68, gy - 0.3 + rnd.random() * 1.2, 0.35, 0, TAU); c.fill()               # pills underfoot
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, T, R - L, 96, 12, col=(0.60, 0.44, 0.30), a=0.4)


@piece("scales", 28, 96, 14, 92)
def scales(c, rnd, W, H, cx, gy):
    # a penny weighing machine: a platform, a column, a big round dial under glass, a coin slot
    contact(c, cx, gy, 14); en = (0.56, 0.12, 0.11)
    rrect(c, 2, gy - 6, 24, 6, 1); roundy(c, gy - 6, gy, IRON, hi=2); c.rectangle(3, gy - 7.6, 22, 1.8); lin(c, 0, gy - 7.6, 0, gy - 5.8, [(0, (0.70, 0.72, 0.74)), (1, (0.30, 0.30, 0.32))]); c.fill()
    for k in range(6): c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(4.6 + k * 3.4, gy - 7.6, 0.5, 1.8); c.fill()
    c.rectangle(9, gy - 62, 10, 55); roundx(c, 9, 19, en, hi=1.6, lo=0.4); c.rectangle(8, gy - 10, 12, 3); roundx(c, 8, 20, mul(en, 0.8), hi=1.7)
    label(c, 0, 0, "", 1); c.save(); c.translate(15.6, gy - 16); c.rotate(-TAU / 4); label(c, 0, 0, "YOUR WEIGHT 1d", 3.2, (0.94, 0.86, 0.60), a=0.85); c.restore()
    ball(c, cx, gy - 74, 13, mul(en, 0.9)); c.arc(cx, gy - 74, 10.6, 0, TAU); g = cairo.RadialGradient(cx - 3, gy - 78, 1, cx, gy - 74, 10.6); g.add_color_stop_rgb(0, 0.96, 0.94, 0.84); g.add_color_stop_rgb(1, 0.70, 0.66, 0.52); c.set_source(g); c.fill()
    c.set_source_rgb(0.08, 0.07, 0.06); c.set_line_width(0.3)
    for k in range(24): a = k * TAU / 24; r0 = 8.4 if k % 2 else 7.6; c.move_to(cx + math.cos(a) * r0, gy - 74 + math.sin(a) * r0); c.line_to(cx + math.cos(a) * 9.6, gy - 74 + math.sin(a) * 9.6); c.stroke()
    c.set_source_rgb(0.60, 0.10, 0.08); c.set_line_width(0.6); c.move_to(cx, gy - 74); c.line_to(cx - 1, gy - 82); c.stroke(); ball(c, cx, gy - 74, 1.1, (0.10, 0.10, 0.10))
    c.set_source_rgba(0.86, 0.92, 0.94, 0.2); poly(c, [(cx - 8, gy - 70), (cx - 2, gy - 84), (cx + 1, gy - 84), (cx - 5, gy - 68)]); c.fill()
    c.set_source_rgba(0.90, 0.94, 0.95, 0.7); c.set_line_width(0.3); c.move_to(cx + 9, gy - 80); c.line_to(cx + 3, gy - 74); c.line_to(cx + 5, gy - 68); c.stroke()   # the glass cracked
    rrect(c, 11, gy - 58, 6, 4, 0.6); c.set_source_rgb(*BRASS); c.fill(); c.rectangle(13.4, gy - 57.2, 1.2, 2.4); c.set_source_rgb(0.03, 0.03, 0.03); c.fill(); rrect(c, 11, gy - 36, 6, 5, 0.8); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    ell(c, 21, gy - 8, 1.2, 0.5); c.set_source_rgb(0.62, 0.40, 0.20); c.fill()
    wear(c, rnd, W, H, gy, rust=8, dirt=0.25); scuffs(c, rnd, 8, gy - 88, 14, 80, 8)


@piece("woodstove", 62, 88, 31, 84)
def woodstove(c, rnd, W, H, cx, gy):
    # a cast-iron kitchen range: oven and firebox doors, a hot plate with rings, a kettle, the flue up the wall, a box of kindling
    contact(c, cx, gy, 31); iron = (0.15, 0.15, 0.16)
    for fx in (7, 49): poly(c, [(fx, gy), (fx + 6, gy), (fx + 4.6, gy - 7), (fx + 1.4, gy - 7)]); roundx(c, fx, fx + 6, iron, hi=2.4)
    case(c, 4, gy - 44, 54, 38, iron, 1.4); c.rectangle(2, gy - 47, 58, 3.4); roundy(c, gy - 47, gy - 43.6, mul(iron, 1.6), hi=2.4)
    for (dx, w) in ((7, 22), (32, 22)):
        rrect(c, dx, gy - 40, w, 24, 1.2); lin(c, dx, gy - 40, dx + w, gy - 16, [(0, mul(iron, 2.0)), (1, mul(iron, 0.8))]); c.fill(); c.set_source_rgba(1, 1, 1, 0.14); c.set_line_width(0.4); rrect(c, dx + 2, gy - 38, w - 4, 20, 1); c.stroke()
        bar(c, dx + w - 3, gy - 32, dx + w - 3, gy - 24, 1.2, STEEL)
    for k in range(5): c.rectangle(35 + k * 3.4, gy - 37, 1.6, 6); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()                                                # the firebox grate: a last red in the ash
    g = cairo.RadialGradient(43, gy - 34, 0.5, 43, gy - 34, 9); g.add_color_stop_rgba(0, 1.0, 0.44, 0.12, 0.55); g.add_color_stop_rgba(1, 1.0, 0.44, 0.12, 0); c.set_source(g); c.rectangle(34, gy - 40, 20, 12); c.fill()
    label(c, 9.6, gy - 9.6, "VALE No. 7", 3.0, (0.50, 0.50, 0.50), a=0.8); c.rectangle(8, gy - 14, 46, 6); c.set_source_rgba(1, 1, 1, 0.05); c.fill()
    for rx_ in (17, 44): ell(c, rx_, gy - 47, 8, 1.3); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); ell(c, rx_, gy - 47, 5, 0.8); c.set_source_rgb(0.20, 0.20, 0.21); c.fill()
    c.rectangle(4, gy - 50, 54, 1.2); roundy(c, gy - 50, gy - 48.8, STEEL)                                                                                      # the towel rail
    c.rectangle(26, 0, 9, gy - 47); roundx(c, 26, 35, (0.22, 0.22, 0.23), hi=1.8); c.rectangle(25, gy - 62, 11, 2.4); roundx(c, 25, 36, (0.30, 0.30, 0.31)); bar(c, 35, gy - 70, 39, gy - 70, 0.8, STEEL)   # the flue and its damper
    ball(c, 17, gy - 53, 5.6, (0.22, 0.23, 0.25)); c.rectangle(14, gy - 60, 6, 2); roundx(c, 14, 20, (0.26, 0.27, 0.29)); c.set_source_rgb(0.20, 0.21, 0.22); c.set_line_width(1.0); c.arc(17, gy - 57, 5.6, TAU * 0.56, TAU * 0.94); c.stroke(); poly(c, [(22, gy - 54), (27, gy - 58), (27, gy - 56), (22.6, gy - 51.6)]); c.set_source_rgb(0.20, 0.21, 0.23); c.fill()   # a black kettle
    rrect(c, 40, gy - 54, 12, 6, 0.8); roundx(c, 40, 52, (0.34, 0.36, 0.44), hi=1.5); bar(c, 52, gy - 51, 58, gy - 52, 0.9, (0.10, 0.10, 0.10))                    # a blue enamel pan
    c.rectangle(46, gy - 10, 14, 10); lin(c, 46, gy - 10, 60, gy, [(0, mul(WOOD, 1.4)), (1, mul(WOOD, 0.6))]); c.fill()                                           # kindling and a hatchet
    for k in range(5): bar(c, 48 + k * 2.4, gy - 9, 47 + k * 2.8, gy - 15 - (k % 2) * 2, 1.2, (0.66, 0.52, 0.30))
    bar(c, 2, gy - 1, 12, gy - 3, 1.0, mul(WOOD, 1.5)); poly(c, [(10, gy - 5.4), (14.4, gy - 5), (14, gy - 1), (11, gy - 1.6)]); c.set_source_rgb(0.56, 0.58, 0.60); c.fill()
    wear(c, rnd, W, H, gy, rust=8, dirt=0.25)
    for _ in range(26): c.set_source_rgba(0.70, 0.70, 0.68, 0.5); c.arc(30 + rnd.random() * 26, gy - 0.3 + rnd.random() * 1.2, 0.35, 0, TAU); c.fill()


@piece("dresser", 72, 114, 36, 110)
def dresser(c, rnd, W, H, cx, gy):
    # a kitchen dresser: cupboards and drawers below, a rack of plates above, cups on hooks, some smashed on the floor
    contact(c, cx, gy, 36); wood = (0.40, 0.27, 0.15); L, R = 3, 69
    panelled(c, L, gy - 40, R - L, 40, wood, 2); c.rectangle(L - 2, gy - 43, R - L + 4, 3.4); roundy(c, gy - 43, gy - 39.6, mul(wood, 1.5))
    for dx in (L + 3, L + 36): c.rectangle(dx, gy - 39, 27, 8); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(dx + 0.6, gy - 38.4, 25.8, 6.8); lin(c, dx, gy - 39, dx + 27, gy - 31, [(0, mul(wood, 1.45)), (1, mul(wood, 0.85))]); c.fill(); ball(c, dx + 13.5, gy - 35, 1.1, BRASS)
    for bx in (L + 26, L + 40): ball(c, bx, gy - 18, 1.1, BRASS)
    T = gy - 104
    c.rectangle(L + 1, T, R - L - 2, 61); lin(c, L, T, R, T + 61, [(0, mul(wood, 0.9)), (1, mul(wood, 0.45))]); c.fill()
    for k in range(9): c.set_source_rgba(0, 0, 0, 0.2); c.rectangle(L + 1 + k * 7.2, T, 0.4, 61); c.fill()
    for fx in (L, R - 3): c.rectangle(fx, T, 3, 61); roundx(c, fx, fx + 3, mul(wood, 1.2))
    poly(c, [(L - 2, T), (R + 2, T), (R, T - 5), (L, T - 5)]); roundy(c, T - 5, T, mul(wood, 1.4))
    for j in range(3):
        y = T + 19 + j * 19; c.rectangle(L + 1, y, R - L - 2, 2); roundy(c, y, y + 2, mul(wood, 1.5)); c.rectangle(L + 3, y - 2.6, R - L - 6, 0.7); c.set_source_rgb(*mul(wood, 1.3)); c.fill()
        if j < 2:
            for i in range(5):                                                                                                                                 # plates stood on edge in the rack, blue and white; gaps
                if (i + j * 2) % 4 == 3: continue
                px = L + 9 + i * 12.2; r = 6.6
                c.save(); c.translate(px, y - r); c.scale(0.86, 1); g = cairo.RadialGradient(-2, -2, 0.5, 0, 0, r); g.add_color_stop_rgb(0, 0.96, 0.96, 0.92); g.add_color_stop_rgb(1, 0.60, 0.62, 0.64); c.arc(0, 0, r, 0, TAU); c.set_source(g); c.fill()
                c.set_source_rgba(0.16, 0.26, 0.52, 0.85); c.set_line_width(0.7); c.arc(0, 0, r - 1.2, 0, TAU); c.stroke(); c.set_line_width(0.35); c.arc(0, 0, r - 3.4, 0, TAU); c.stroke(); c.arc(0, 0, 1.2, 0, TAU); c.fill(); c.restore()
        else:
            for i in range(6):                                                                                                                                 # cups on hooks under the top shelf, a jug and a tea caddy on the bottom one
                if i == 3: continue
                hx = L + 9 + i * 10.4; c.set_source_rgb(*BRASS); c.set_line_width(0.4); c.arc(hx, y - 14.6, 1, 0, TAU / 2); c.stroke(); rrect(c, hx - 2.4, y - 13.6, 4.8, 4.4, 1); roundx(c, hx - 2.4, hx + 2.4, (0.88, 0.88, 0.84)); c.set_source_rgba(0.16, 0.26, 0.52, 0.8); c.rectangle(hx - 2.4, y - 12.6, 4.8, 0.6); c.fill()
            rrect(c, L + 8, y - 8, 6, 8, 1.6); roundx(c, L + 8, L + 14, (0.86, 0.84, 0.74)); rrect(c, L + 44, y - 7, 8, 7, 0.6); roundx(c, L + 44, L + 52, (0.20, 0.36, 0.30)); label(c, L + 45, y - 2.4, "TEA", 2.4, BRASS)
    c.rectangle(L + 30, gy - 46, 12, 3); c.set_source_rgb(0.86, 0.84, 0.76); c.fill(); c.set_source_rgba(0.62, 0.14, 0.12, 0.7)                                    # a folded cloth on the top, checked
    for k in range(4): c.rectangle(L + 31 + k * 3, gy - 46, 1, 3); c.fill()
    for (px, a) in ((10, 0.3), (18, -0.4), (26, 0.1), (56, -0.2), (62, 0.5)): c.save(); c.translate(px, gy - 0.8); c.rotate(a); poly(c, [(-2.6, 0.4), (0, -1.2), (2.8, 0.5)]); c.set_source_rgb(0.90, 0.90, 0.88); c.fill(); c.set_source_rgba(0.16, 0.26, 0.52, 0.8); c.set_line_width(0.3); c.move_to(-1.8, 0.2); c.line_to(1.8, 0.2); c.stroke(); c.restore()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, T, R - L, 104, 12, col=(0.66, 0.50, 0.34), a=0.4)


@piece("radioset", 66, 66, 33, 62)
def radioset(c, rnd, W, H, cx, gy):
    # a field radio on a folding table: the set in its green case, dials and a tuning scale, a morse key, headphones, a battery box, the aerial lead going up
    contact(c, cx, gy, 33); od = (0.28, 0.33, 0.24)
    bar(c, 8, gy - 26, 20, gy - 0.6, 1.6, (0.30, 0.31, 0.32)); bar(c, 20, gy - 26, 8, gy - 0.6, 1.6, (0.26, 0.27, 0.28)); bar(c, 46, gy - 26, 58, gy - 0.6, 1.6, (0.30, 0.31, 0.32)); bar(c, 58, gy - 26, 46, gy - 0.6, 1.6, (0.26, 0.27, 0.28))
    c.rectangle(3, gy - 29, 60, 3); roundy(c, gy - 29, gy - 26, mul(WOOD, 1.4))
    case(c, 8, gy - 54, 38, 25, od, 1.2); rivets(c, 10, gy - 52.4, 44, 6, 0.4); rivets(c, 10, gy - 30.6, 44, 6, 0.4)
    c.rectangle(12, gy - 50, 20, 6); c.set_source_rgb(0.86, 0.82, 0.60); c.fill(); c.set_source_rgb(0.08, 0.08, 0.08); c.set_line_width(0.2)
    for k in range(16): c.move_to(13 + k * 1.2, gy - 50); c.line_to(13 + k * 1.2, gy - (47.4 if k % 4 else 46)); c.stroke()
    c.set_source_rgb(0.70, 0.10, 0.08); c.rectangle(24, gy - 50, 0.5, 6); c.fill(); g = cairo.RadialGradient(22, gy - 47, 0.5, 22, gy - 47, 12); g.add_color_stop_rgba(0, 1, 0.86, 0.5, 0.3); g.add_color_stop_rgba(1, 1, 0.86, 0.5, 0); c.set_source(g); c.rectangle(8, gy - 56, 30, 18); c.fill()   # the scale lamp, just alight
    for k, x in enumerate((15, 23, 31)): ball(c, x, gy - 38, 2.6, (0.08, 0.08, 0.09)); c.set_source_rgb(0.9, 0.9, 0.86); c.set_line_width(0.4); a = 1 + k * 1.3; c.move_to(x, gy - 38); c.line_to(x + math.cos(a) * 2.2, gy - 38 + math.sin(a) * 2.2); c.stroke()
    gauge(c, 40, gy - 46, 3.6, a=3.4, red=False); ball(c, 40, gy - 36.6, 1.2, (0.80, 0.16, 0.10)); label(c, 11, gy - 31.6, "WS 19", 2.6, (0.84, 0.82, 0.70), a=0.7)
    c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(0.7); c.move_to(44, gy - 54); c.curve_to(48, gy - 60, 54, gy - 62, 60, gy - 66); c.stroke()            # the aerial lead off up the wall
    rrect(c, 49, gy - 40, 12, 11, 0.8); lin(c, 49, gy - 40, 61, gy - 29, [(0, (0.24, 0.24, 0.25)), (1, (0.08, 0.08, 0.09))]); c.fill(); ball(c, 52, gy - 41, 1, (0.70, 0.14, 0.10)); ball(c, 58, gy - 41, 1, (0.10, 0.10, 0.10))   # the battery
    c.set_line_width(0.5); c.set_source_rgb(0.56, 0.12, 0.10); c.move_to(52, gy - 41.6); c.curve_to(50, gy - 46, 47, gy - 44, 46, gy - 40); c.stroke()
    rrect(c, 4, gy - 31.4, 9, 2.4, 0.5); c.set_source_rgb(0.10, 0.10, 0.10); c.fill(); bar(c, 6, gy - 32, 12, gy - 33.4, 0.7, BRASS); ball(c, 12.4, gy - 34.2, 1.1, (0.10, 0.10, 0.10))   # the key
    c.set_source_rgb(0.08, 0.08, 0.08); c.set_line_width(0.9); c.arc(30, gy - 31, 4.4, TAU * 0.5, TAU); c.stroke(); ball(c, 25.6, gy - 30.6, 2, (0.10, 0.10, 0.11)); ball(c, 34.4, gy - 30.6, 2, (0.10, 0.10, 0.11))
    c.rectangle(38, gy - 30, 9, 1); c.set_source_rgb(0.88, 0.86, 0.76); c.fill(); bar(c, 40, gy - 30.4, 45, gy - 31.4, 0.5, (0.86, 0.66, 0.14))                    # a message pad and a pencil
    rrect(c, 24, gy - 12, 16, 12, 1); lin(c, 24, gy - 12, 40, gy, [(0, mul(od, 1.3)), (1, mul(od, 0.5))]); c.fill(); bar(c, 28, gy - 13, 36, gy - 13, 0.9, (0.10, 0.10, 0.10)); label(c, 25.4, gy - 4, "SPARES", 2.4, (0.84, 0.82, 0.70), a=0.7)
    wear(c, rnd, W, H, gy, rust=6, dirt=0.25)


@piece("maptable", 88, 60, 44, 56)
def maptable(c, rnd, W, H, cx, gy):
    # a plotting table seen a little from above: the district map pinned out, marked up in grease pencil, counters and a lamp, a chair pushed back
    contact(c, cx, gy, 44)
    for lx in (8, 76): c.rectangle(lx, gy - 28, 4, 28); roundx(c, lx, lx + 4, mul(WOOD, 0.9), hi=1.5)
    c.rectangle(6, gy - 31, 76, 4); lin(c, 0, gy - 31, 0, gy - 27, [(0, mul(WOOD, 1.3)), (1, mul(WOOD, 0.5))]); c.fill()
    top = [(3, gy - 31), (85, gy - 31), (78, gy - 45), (10, gy - 45)]
    poly(c, top); lin(c, 0, gy - 45, 0, gy - 31, [(0, mul(WOOD, 1.0)), (1, mul(WOOD, 1.7))]); c.fill()
    mp = [(8, gy - 32.4), (80, gy - 32.4), (74.6, gy - 43.6), (13.4, gy - 43.6)]
    poly(c, mp); lin(c, 0, gy - 44, 0, gy - 32, [(0, (0.70, 0.68, 0.56)), (1, (0.88, 0.86, 0.72))]); c.fill()
    c.save(); poly(c, mp); c.clip()
    c.set_source_rgba(0.30, 0.46, 0.60, 0.7); c.set_line_width(1.6); c.move_to(6, gy - 40); c.curve_to(26, gy - 34, 44, gy - 42, 82, gy - 36); c.stroke()           # the river
    c.set_source_rgba(0.30, 0.26, 0.20, 0.6); c.set_line_width(0.3)
    for k in range(9): c.move_to(12 + k * 8, gy - 44); c.line_to(8 + k * 9, gy - 32); c.stroke()
    for k in range(3): c.move_to(8, gy - 35 - k * 3); c.line_to(80, gy - 35 - k * 3); c.stroke()
    for (bx, by) in ((24, gy - 37), (30, gy - 39.6), (50, gy - 36), (58, gy - 40), (40, gy - 41)): c.rectangle(bx, by, 3.4, 1.4); c.set_source_rgba(0.34, 0.30, 0.24, 0.7); c.fill()
    c.set_source_rgba(0.70, 0.10, 0.08, 0.9); c.set_line_width(0.7); c.save(); c.translate(52, gy - 37); c.scale(1, 0.4); c.arc(0, 0, 7, 0, TAU); c.restore(); c.stroke()   # a red ring and two crosses in grease pencil, an arrow out of town
    for (xx, yy) in ((28, gy - 36), (64, gy - 41)): c.move_to(xx - 1.6, yy - 0.8); c.line_to(xx + 1.6, yy + 0.8); c.move_to(xx + 1.6, yy - 0.8); c.line_to(xx - 1.6, yy + 0.8); c.stroke()
    c.set_source_rgba(0.12, 0.20, 0.50, 0.9); c.move_to(36, gy - 34); c.curve_to(30, gy - 35, 22, gy - 34, 14, gy - 37); c.stroke(); poly(c, [(14, gy - 37), (17, gy - 37.4), (16, gy - 35.6)]); c.fill()
    c.restore()
    for (px, py) in ((9.4, gy - 33), (78.6, gy - 33), (74, gy - 43), (14, gy - 43)): ball(c, px, py, 0.7, BRASS)
    for (px, py, col) in ((44, gy - 38.6, (0.62, 0.14, 0.12)), (47, gy - 37.6, (0.62, 0.14, 0.12)), (22, gy - 40.6, (0.16, 0.26, 0.52)), (66, gy - 35.6, (0.16, 0.26, 0.52))): c.rectangle(px, py - 1.6, 2, 1.6); roundx(c, px, px + 2, col, hi=1.6)   # wooden counters
    bar(c, 60, gy - 33.4, 70, gy - 34.2, 0.6, (0.80, 0.82, 0.84)); rrect(c, 18, gy - 34.4, 7, 2, 0.4); c.set_source_rgb(0.20, 0.24, 0.20); c.fill()                   # dividers; a tin mug
    bar(c, 76, gy - 44, 76, gy - 56, 0.9, IRON); poly(c, [(70, gy - 52), (80, gy - 56), (82, gy - 52), (72, gy - 48.6)]); lin(c, 70, gy - 56, 82, gy - 48, [(0, (0.24, 0.40, 0.28)), (1, (0.08, 0.14, 0.10))]); c.fill()   # a green-shaded lamp on a stalk, dead
    rrect(c, 26, gy - 20, 15, 3, 1); roundy(c, gy - 20, gy - 17, mul(WOOD, 1.4)); c.rectangle(27, gy - 17, 2, 17); c.rectangle(38, gy - 17, 2, 17); c.set_source_rgb(*mul(WOOD, 1.0)); c.fill(); c.rectangle(26, gy - 34, 2, 14); c.fill()   # a stool-chair pushed back
    c.save(); c.translate(54, gy - 1.2); c.rotate(-0.06); c.rectangle(0, -1.4, 16, 1.6); c.set_source_rgb(0.80, 0.78, 0.66); c.fill(); c.rectangle(0, -2.2, 16, 0.8); c.set_source_rgb(0.70, 0.68, 0.56); c.fill(); c.restore()   # more maps, rolled, on the floor
    c.save(); c.translate(48, gy - 3); c.rotate(0.1); rrect(c, 0, -1.3, 22, 2.6, 1.3); roundy(c, -1.3, 1.3, (0.84, 0.82, 0.70)); c.restore()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.10, 0.06, 0.03))


@piece("blackboard", 66, 96, 33, 92)
def blackboard(c, rnd, W, H, cx, gy):
    # a blackboard on its easel: the last lesson half rubbed out, a child's drawing low down, chalk and a duster on the ledge
    contact(c, cx, gy, 30)
    bar(c, 12, gy - 86, 4, gy - 0.6, 2.0, mul(WOOD, 1.2)); bar(c, 54, gy - 86, 62, gy - 0.6, 2.0, mul(WOOD, 1.2)); bar(c, 33, gy - 88, 40, gy - 2, 1.8, mul(WOOD, 0.9)); bar(c, 8, gy - 30, 58, gy - 30, 1.4, mul(WOOD, 1.1))
    c.save(); c.translate(33, gy - 60); c.rotate(-0.015)
    c.rectangle(-28, -27, 56, 46); lin(c, -28, -27, 28, 19, [(0, mul(WOOD, 1.6)), (1, mul(WOOD, 0.7))]); c.fill()
    c.rectangle(-25.4, -24.4, 50.8, 40.8); lin(c, -25, -24, 25, 16, [(0, (0.12, 0.15, 0.13)), (1, (0.05, 0.07, 0.06))]); c.fill()
    c.save(); c.rectangle(-25.4, -24.4, 50.8, 40.8); c.clip()
    for _ in range(26): x = -24 + rnd.random() * 46; y = -22 + rnd.random() * 36; c.set_source_rgba(0.80, 0.82, 0.80, 0.05 + rnd.random() * 0.06); c.save(); c.translate(x, y); c.rotate(-0.4 + rnd.random() * 0.3); c.rectangle(0, 0, 8 + rnd.random() * 14, 2 + rnd.random() * 3); c.fill(); c.restore()   # smears of old chalk
    label(c, -22, -15, "Tuesday 14th", 4.0, (0.90, 0.92, 0.88), a=0.8, bold=False, italic=True)
    label(c, -22, -7.4, "7 x 8 = 56", 4.4, (0.90, 0.92, 0.88), a=0.75, bold=False); label(c, -22, -0.6, "9 x 6 =", 4.4, (0.90, 0.92, 0.88), a=0.75, bold=False)
    c.set_source_rgba(0.90, 0.92, 0.88, 0.7); c.set_line_width(0.5); c.move_to(4, -10); c.line_to(22, -10); c.stroke(); label(c, 5, -12.4, "home", 3.4, (0.90, 0.92, 0.88), a=0.6, bold=False, italic=True)
    c.set_source_rgba(0.92, 0.86, 0.50, 0.75); c.set_line_width(0.6)                                                                                            # low down, in yellow chalk: a house, a sun, four stick people
    c.move_to(2, 13); c.line_to(2, 6); c.line_to(7, 2); c.line_to(12, 6); c.line_to(12, 13); c.close_path(); c.stroke(); c.arc(20, 3, 2, 0, TAU); c.stroke()
    for k in range(4): x = -20 + k * 5; h = 6 if k < 2 else 4; c.arc(x, 13 - h - 1.2, 1.1, 0, TAU); c.stroke(); c.move_to(x, 13 - h); c.line_to(x, 11); c.move_to(x - 1.6, 13); c.line_to(x, 11); c.line_to(x + 1.6, 13); c.move_to(x - 1.6, 13 - h + 1.6); c.line_to(x + 1.6, 13 - h + 1.6); c.stroke()
    c.restore()
    c.rectangle(-28, 19, 56, 2.4); lin(c, 0, 19, 0, 21.4, [(0, mul(WOOD, 1.8)), (1, mul(WOOD, 0.9))]); c.fill()
    for k, col in enumerate(((0.94, 0.94, 0.90), (0.92, 0.86, 0.50), (0.94, 0.94, 0.90), (0.80, 0.50, 0.50))): c.rectangle(-22 + k * 5, 17.8, 3.4, 1.2); c.set_source_rgb(*col); c.fill()
    rrect(c, 8, 16.4, 9, 2.6, 0.5); c.set_source_rgb(0.50, 0.36, 0.20); c.fill(); c.rectangle(8, 18.2, 9, 0.8); c.set_source_rgb(0.80, 0.80, 0.78); c.fill()
    c.restore()
    for _ in range(30): c.set_source_rgba(0.90, 0.90, 0.86, 0.4); c.arc(10 + rnd.random() * 46, gy - 0.3 + rnd.random() * 1.2, 0.35, 0, TAU); c.fill()
    bar(c, 44, gy - 1, 58, gy - 2.4, 0.8, (0.86, 0.72, 0.40)); ball(c, 58.6, gy - 2.6, 0.9, (0.50, 0.30, 0.16))                                                    # the pointer, dropped
    wear(c, rnd, W, H, gy, rust=0, dirt=0.2)


@piece("skeleton", 32, 102, 16, 98)
def skeleton(c, rnd, W, H, cx, gy):
    # the teaching skeleton on its wheeled stand, a paper hat on it, one arm gone
    contact(c, cx, gy, 15); bone = (0.84, 0.80, 0.68)
    for dx in (-10, 10): bar(c, cx, gy - 4, cx + dx, gy - 2, 1.4, IRON); ball(c, cx + dx, gy - 1.4, 1.4, (0.08, 0.08, 0.08))
    c.rectangle(cx + 5.4, gy - 96, 1.4, 92); roundx(c, cx + 5.4, cx + 6.8, STEEL, hi=1.5); bar(c, cx + 6, gy - 96, cx, gy - 96, 1.0, STEEL); c.set_source_rgb(0.5, 0.5, 0.5); c.set_line_width(0.4); c.move_to(cx, gy - 96); c.line_to(cx, gy - 92); c.stroke()
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    def limb(x0, y0, x1, y1, w=1.5): bar(c, x0, y0, x1, y1, w, bone, hi=0.25); ball(c, x0, y0, w * 0.7, bone); ball(c, x1, y1, w * 0.7, bone)
    for s_ in (-1, 1):                                                                                                                                          # legs and feet
        limb(cx + s_ * 3.4, gy - 46, cx + s_ * 3, gy - 26, 1.8); limb(cx + s_ * 3, gy - 26, cx + s_ * 2.8, gy - 8, 1.5); bar(c, cx + s_ * 2.8, gy - 7, cx + s_ * 2.8 - 3.6, gy - 5.4, 1.2, bone, hi=0.2)
    c.move_to(cx - 6.6, gy - 52); c.curve_to(cx - 7, gy - 46, cx - 3, gy - 44, cx, gy - 45); c.curve_to(cx + 3, gy - 44, cx + 7, gy - 46, cx + 6.6, gy - 52); c.curve_to(cx + 3, gy - 50, cx - 3, gy - 50, cx - 6.6, gy - 52); c.close_path(); roundx(c, cx - 7, cx + 7, bone, hi=1.15, lo=0.5)   # pelvis
    for k in range(9): c.rectangle(cx - 1.1, gy - 76 + k * 2.8, 2.2, 2); roundx(c, cx - 1.1, cx + 1.1, bone, hi=1.15)                                               # spine
    for k in range(7):                                                                                                                                          # ribs, sprung
        y = gy - 76 + k * 2.6; w = 6.4 - abs(k - 2.5) * 0.7
        for s_ in (-1, 1): c.set_source_rgb(*mul(bone, 0.5)); c.set_line_width(1.1); c.move_to(cx, y); c.curve_to(cx + s_ * w, y - 1, cx + s_ * (w + 0.6), y + 2.2, cx + s_ * 1.6, y + 3); c.stroke(); c.set_source_rgb(*bone); c.set_line_width(0.7); c.move_to(cx, y); c.curve_to(cx + s_ * w, y - 1, cx + s_ * (w + 0.6), y + 2.2, cx + s_ * 1.6, y + 3); c.stroke()
    bar(c, cx - 7, gy - 78, cx + 7, gy - 78, 1.1, bone, hi=0.25)                                                                                                 # collar bones; one arm, and a wire where the other was
    limb(cx - 7.4, gy - 77.4, cx - 9, gy - 62, 1.4); limb(cx - 9, gy - 62, cx - 8.4, gy - 48, 1.2)
    for k in range(4): bar(c, cx - 8.4, gy - 47.4, cx - 9.6 + k * 0.8, gy - 43.4, 0.5, bone, hi=0.2)
    c.set_source_rgb(0.5, 0.5, 0.5); c.set_line_width(0.35); c.move_to(cx + 7.4, gy - 77.4); c.curve_to(cx + 9, gy - 74, cx + 8, gy - 72, cx + 9.6, gy - 70); c.stroke()
    c.save(); c.translate(cx, gy - 85); c.scale(0.84, 1); ball(c, 0, 0, 5.4, bone); c.restore(); rrect(c, cx - 2.8, gy - 82.6, 5.6, 4.4, 1.4); roundx(c, cx - 2.8, cx + 2.8, mul(bone, 0.95), hi=1.1, lo=0.5)   # the skull, the jaw wired on
    for s_ in (-1, 1): ell(c, cx + s_ * 1.8, gy - 85.4, 1.25, 1.5); c.set_source_rgb(0.05, 0.04, 0.03); c.fill()
    poly(c, [(cx, gy - 84), (cx - 0.7, gy - 82.6), (cx + 0.7, gy - 82.6)]); c.fill(); c.set_source_rgba(0.1, 0.08, 0.06, 0.8); c.set_line_width(0.25)
    for k in range(5): c.move_to(cx - 2 + k, gy - 81.2); c.line_to(cx - 2 + k, gy - 79.6); c.stroke()
    c.move_to(cx - 2.4, gy - 80.4); c.line_to(cx + 2.4, gy - 80.4); c.stroke()
    poly(c, [(cx - 5.4, gy - 88.6), (cx + 5.4, gy - 88.6), (cx + 0.6, gy - 97)]); lin(c, cx - 5, gy - 97, cx + 5, gy - 88, [(0, (0.90, 0.88, 0.80)), (1, (0.56, 0.54, 0.48))]); c.fill()   # a folded newspaper hat
    c.set_source_rgba(0.1, 0.1, 0.1, 0.5)
    for k in range(3): c.rectangle(cx - 3 + k * 0.6, gy - 90.4 - k * 1.6, 5.6 - k * 1.6, 0.3); c.fill()
    rrect(c, cx - 5, gy - 60, 7, 4, 0.4); c.set_source_rgb(0.90, 0.88, 0.78); c.fill(); label(c, cx - 4.4, gy - 57.2, "MR B", 2.0)                                   # a label tied to the ribs
    wear(c, rnd, W, H, gy, rust=0, dirt=0.15)


@piece("crashcart", 46, 74, 23, 70)
def crashcart(c, rnd, W, H, cx, gy):
    # a resuscitation trolley: red drawers, a monitor with paddles on top, an oxygen cylinder on the side, a drip pole, drawers ransacked
    contact(c, cx, gy, 23)
    for wx_ in (8, 36): ball(c, wx_, gy - 2.4, 2.4, (0.08, 0.08, 0.08)); ball(c, wx_, gy - 2.4, 0.9, STEEL)
    case(c, 5, gy - 46, 34, 42, RED, 1.4); c.rectangle(3, gy - 48.6, 38, 3); roundy(c, gy - 48.6, gy - 45.6, (0.84, 0.84, 0.82))
    for j in range(5):
        y = gy - 44 + j * 8; out = j in (1, 3); ox = 5 if out else 0
        c.rectangle(7 + ox * 0.2, y, 30, 7); c.set_source_rgba(0, 0, 0, 0.55); c.fill(); c.rectangle(7.6 - ox * 0.2, y + 0.6 + ox * 0.2, 28.8 + ox * 0.6, 5.8); lin(c, 7, y, 37, y + 7, [(0, mul(RED, 1.5)), (1, mul(RED, 0.75))]); c.fill()
        rrect(c, 16, y + 2.6 + ox * 0.2, 12, 1.4, 0.6); roundy(c, y + 2.6, y + 4, STEEL); c.rectangle(9, y + 1.6 + ox * 0.2, 5, 2.4); c.set_source_rgb(0.92, 0.90, 0.82); c.fill()
        if out: c.set_source_rgba(0.86, 0.88, 0.90, 0.9); c.set_line_width(0.6); c.move_to(30, y + 1); c.curve_to(34, y - 2, 40, y + 4, 42, y + 9); c.stroke()         # tubing trailing out of the open drawers
    rrect(c, 8, gy - 64, 22, 15, 1.4); lin(c, 8, gy - 64, 30, gy - 49, [(0, (0.80, 0.80, 0.78)), (1, (0.36, 0.36, 0.36))]); c.fill()                                  # the monitor: a dark screen with one flat green line; the paddles on their coiled leads
    c.rectangle(10, gy - 62, 13, 9); c.set_source_rgb(0.03, 0.06, 0.05); c.fill(); c.set_source_rgba(0.30, 0.90, 0.40, 0.8); c.set_line_width(0.4); c.move_to(10.6, gy - 57.4); c.line_to(22.4, gy - 57.4); c.stroke()
    for k in range(3): ball(c, 26.4, gy - 61 + k * 3.2, 1.0, ((0.80, 0.16, 0.10), (0.84, 0.70, 0.14), (0.20, 0.20, 0.20))[k])
    for (px, py) in ((32, gy - 52), (36.4, gy - 51)): rrect(c, px, py, 3.6, 3, 0.8); c.set_source_rgb(0.10, 0.10, 0.11); c.fill(); c.rectangle(px + 0.6, py - 2.4, 2.4, 2.6); c.set_source_rgb(0.20, 0.20, 0.21); c.fill()
    c.set_source_rgb(0.08, 0.08, 0.08); c.set_line_width(0.5); c.set_dash([0.7, 0.5]); c.move_to(30, gy - 56); c.curve_to(34, gy - 60, 36, gy - 56, 34, gy - 53); c.stroke(); c.set_dash([])
    rrect(c, 40, gy - 40, 5, 34, 2.4); roundx(c, 40, 45, (0.84, 0.84, 0.80), hi=1.2, lo=0.5); c.rectangle(40, gy - 40, 5, 6); roundx(c, 40, 45, (0.20, 0.20, 0.21)); c.rectangle(41.6, gy - 44, 1.8, 4); roundx(c, 41.6, 43.4, BRASS); gauge(c, 42.5, gy - 46.6, 2.2, a=2.5)   # oxygen
    c.rectangle(3.4, gy - 70, 1.0, 26); roundx(c, 3.4, 4.4, STEEL); bar(c, 1, gy - 70, 7, gy - 70, 0.7, STEEL); rrect(c, 0.6, gy - 68.6, 4.4, 7, 1.2); c.set_source_rgba(0.80, 0.86, 0.90, 0.55); c.fill()   # a drip pole, an empty bag
    for (px, a) in ((12, 0.3), (22, -0.2), (30, 0.2)): c.save(); c.translate(px, gy - 0.9); c.rotate(a); c.rectangle(0, -0.9, 5, 1.6); c.set_source_rgb(0.88, 0.88, 0.84); c.fill(); c.rectangle(0, -0.9, 1.4, 1.6); c.set_source_rgb(0.20, 0.36, 0.60); c.fill(); c.restore()   # torn packets on the floor
    wear(c, rnd, W, H, gy, rust=3, dirt=0.25); scuffs(c, rnd, 5, gy - 46, 34, 42, 10, col=(0.90, 0.88, 0.84), a=0.35)


@piece("font", 42, 70, 21, 66)
def font(c, rnd, W, H, cx, gy):
    # a stone font on its step: an eight-sided bowl carved round, a wooden cover pushed half off, rainwater in it, candle stubs on the rim
    contact(c, cx, gy, 21); st = (0.56, 0.55, 0.50)
    c.rectangle(3, gy - 5, 36, 5); roundx(c, 3, 39, st, hi=1.25, lo=0.45); c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(3, gy - 5, 36, 0.6); c.fill()
    poly(c, [(13, gy - 5), (29, gy - 5), (27, gy - 10), (15, gy - 10)]); roundx(c, 13, 29, st, hi=1.25, lo=0.45)
    c.rectangle(15.6, gy - 34, 10.8, 24); roundx(c, 15.6, 26.4, st, hi=1.25, lo=0.42)
    for k in range(3): c.set_source_rgba(0, 0, 0, 0.2); c.rectangle(17.6 + k * 3.2, gy - 33, 0.8, 22); c.fill()
    poly(c, [(15.6, gy - 34), (26.4, gy - 34), (36, gy - 42), (6, gy - 42)]); roundx(c, 6, 36, mul(st, 0.9), hi=1.25, lo=0.42)
    c.rectangle(4, gy - 58, 34, 16); roundx(c, 4, 38, st, hi=1.25, lo=0.42)                                                                                         # the bowl, in panels with a carved quatrefoil in each
    for k in range(3):
        px = 6 + k * 10.6; c.rectangle(px, gy - 56, 9.4, 12); c.set_source_rgba(0, 0, 0, 0.22); c.fill(); c.rectangle(px + 0.7, gy - 55.3, 8, 10.6); lin(c, px, 0, px + 9.4, 0, [(0, mul(st, 1.2 - k * 0.2)), (1, mul(st, 0.8 - k * 0.2))]); c.fill()
        for (dx, dy) in ((0, -2), (0, 2), (-2, 0), (2, 0)): c.arc(px + 4.7 + dx, gy - 50 + dy, 1.5, 0, TAU); c.set_source_rgba(0, 0, 0, 0.26); c.fill()
    c.rectangle(3, gy - 60, 36, 2.4); roundx(c, 3, 39, mul(st, 1.1), hi=1.25, lo=0.45); ell(c, cx, gy - 60, 16.4, 2); c.set_source_rgb(0.10, 0.12, 0.12); c.fill(); ell(c, cx + 1, gy - 59.8, 12, 1.3); c.set_source_rgba(0.50, 0.62, 0.66, 0.5); c.fill()
    c.save(); c.translate(cx - 5, gy - 62); c.rotate(-0.22); ell(c, 0, 0, 14, 2.2); lin(c, -14, 0, 14, 0, [(0, mul(WOOD, 1.6)), (1, mul(WOOD, 0.7))]); c.fill(); c.rectangle(-0.7, -5, 1.4, 4); c.set_source_rgb(*BRASS); c.fill(); ball(c, 0, -5.6, 1.3, BRASS); c.restore()   # the oak cover, slid aside
    for (sx, h) in ((32, 3.4), (35, 2)): c.rectangle(sx, gy - 60 - h, 1.4, h); roundx(c, sx, sx + 1.4, (0.90, 0.88, 0.78)); c.set_source_rgba(0.90, 0.88, 0.78, 0.8); c.rectangle(sx - 0.6, gy - 60.4, 2.6, 0.6); c.fill()
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(14): c.set_source_rgba(0.26, 0.36, 0.20, 0.35); c.arc(4 + rnd.random() * 34, gy - 58 + rnd.random() * 54, 0.8 + rnd.random() * 1.6, 0, TAU); c.fill()   # lichen
    c.restore()
    c.rectangle(6, gy - 5.8, 9, 0.9); c.set_source_rgb(0.20, 0.10, 0.10); c.fill(); c.rectangle(6.4, gy - 6.6, 8.2, 0.8); c.set_source_rgb(0.90, 0.88, 0.80); c.fill()   # a service book left on the step
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25)
