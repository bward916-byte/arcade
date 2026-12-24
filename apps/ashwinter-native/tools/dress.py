# Room dressing repainted with roundness, light from the upper left and wear. Each piece is drawn in points at the
# size the code already uses for it and saved three times that as dress_<name>@3x.png (the old @2x file is removed).
# Run: python3 dress.py <Art folder> [name ...]
import math, os, random, sys
import cairocffi as cairo

TAU = 6.2832
PIECES = {}


def piece(name, w, h, ax, ay):
    def reg(fn): PIECES[name] = (fn, w, h, ax, ay); return fn
    return reg


def lin(c, x0, y0, x1, y1, stops):
    g = cairo.LinearGradient(x0, y0, x1, y1)
    for t, col in stops:
        if len(col) == 3: g.add_color_stop_rgb(t, *col)
        else: g.add_color_stop_rgba(t, *col)
    c.set_source(g)


def mul(col, k): return (min(1, col[0] * k), min(1, col[1] * k), min(1, col[2] * k))


def roundx(c, x0, x1, col, hi=1.5, lo=0.36):
    # fill the current path as something round about a vertical axis
    lin(c, x0, 0, x1, 0, [(0, mul(col, 0.7)), (0.27, mul(col, hi)), (0.6, col), (1, mul(col, lo))]); c.fill()


def roundy(c, y0, y1, col, hi=1.45, lo=0.38):
    # ... or about a horizontal one, lit along its top
    lin(c, 0, y0, 0, y1, [(0, mul(col, 0.85)), (0.22, mul(col, hi)), (0.6, col), (1, mul(col, lo))]); c.fill()


def rrect(c, x, y, w, h, r):
    r = min(r, w / 2, h / 2)
    c.new_sub_path(); c.arc(x + w - r, y + r, r, -TAU / 4, 0); c.arc(x + w - r, y + h - r, r, 0, TAU / 4); c.arc(x + r, y + h - r, r, TAU / 4, TAU / 2); c.arc(x + r, y + r, r, TAU / 2, TAU * 0.75); c.close_path()


def ell(c, cx, cy, rx, ry, a0=0, a1=TAU):
    c.save(); c.translate(cx, cy); c.scale(rx, ry); c.arc(0, 0, 1, a0, a1); c.restore()


def contact(c, cx, gy, r, a=0.45):
    g = cairo.RadialGradient(cx, gy, 0.3, cx, gy, r); g.add_color_stop_rgba(0, 0, 0, 0, a); g.add_color_stop_rgba(1, 0, 0, 0, 0)
    c.save(); c.translate(0, gy); c.scale(1, 0.14); c.translate(0, -gy); c.set_source(g); c.arc(cx, gy, r, 0, TAU); c.fill(); c.restore()


def wear(c, rnd, w, h, gy, rust=8, dirt=0.4, col=(0.36, 0.17, 0.07)):
    # inside what is painted only: rust or stain spots with a run under each, floor dirt rising from the foot, a fine grain
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(rust):
        x, y, r = rnd.random() * w, rnd.random() * gy, 0.4 + rnd.random() * 1.0
        c.set_source_rgba(col[0], col[1], col[2], 0.3 + rnd.random() * 0.3); c.arc(x, y, r, 0, TAU); c.fill()
        lin(c, 0, y, 0, y + 3 + r * 4, [(0, col + (0.35,)), (1, col + (0,))]); c.rectangle(x - r * 0.5, y, r, 3 + r * 4); c.fill()
    lin(c, 0, gy, 0, gy - h * 0.35, [(0, (0.06, 0.05, 0.04, dirt)), (1, (0.06, 0.05, 0.04, 0))]); c.paint()
    for _ in range(int(w * h * 1.2)):
        v = rnd.random(); c.set_source_rgba(v, v, v, 0.04); c.rectangle(rnd.random() * w, rnd.random() * h, 0.4, 0.4); c.fill()
    c.restore()


def scuffs(c, rnd, x, y, w, h, n, col=(0.62, 0.62, 0.60), a=0.5):
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(n):
        c.set_source_rgba(col[0], col[1], col[2], a * (0.5 + rnd.random() * 0.5)); c.save(); c.translate(x + rnd.random() * w, y + rnd.random() * h); c.rotate((rnd.random() - 0.5) * 0.8); c.rectangle(0, 0, 0.8 + rnd.random() * 2.6, 0.3); c.fill(); c.restore()
    c.restore()


# ---------------------------------------------------------------- round 1: drums, cans and tins

@piece("barrel", 35, 48, 19, 44)
def barrel(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 19)
    L, R, T = cx - 14.5, cx + 14.5, 4.5
    c.rectangle(L, T, R - L, gy - T); roundx(c, L, R, (0.20, 0.32, 0.26))
    c.save(); c.rectangle(L, T, R - L, gy - T); c.clip()
    c.set_source_rgba(0.86, 0.80, 0.30, 0.9); c.move_to(cx - 6, 27); c.line_to(cx + 6, 27); c.line_to(cx, 17); c.close_path(); c.fill()   # a hazard diamond, half scraped off
    c.set_source_rgb(0.08, 0.08, 0.08); c.rectangle(cx - 0.6, 20.4, 1.2, 3.4); c.fill(); c.arc(cx, 25.3, 0.7, 0, TAU); c.fill()
    lin(c, L, 0, R, 0, [(0, (0, 0, 0, 0.25)), (0.3, (0, 0, 0, 0)), (1, (0, 0, 0, 0.45))]); c.rectangle(L, 15, R - L, 14); c.fill()
    c.set_source_rgba(0.04, 0.05, 0.04, 0.55); c.move_to(R - 9, T); c.curve_to(R - 10, 16, R - 6, 24, R - 8, gy); c.line_to(R - 4, gy); c.curve_to(R - 3, 22, R - 6, 14, R - 5, T); c.close_path(); c.fill()   # something ran down from the bung
    c.restore()
    for y in (T + 12, T + 26.5):                                                                           # the rolled hoops
        c.rectangle(L - 0.7, y, R - L + 1.4, 2); roundx(c, L, R, (0.17, 0.27, 0.22), hi=1.8); c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(L, y + 2, R - L, 0.8); c.fill()
    c.rectangle(L - 0.6, gy - 2, R - L + 1.2, 2); roundx(c, L, R, (0.14, 0.22, 0.18))
    ell(c, cx, T, 15.2, 2.6); c.set_source_rgb(0.30, 0.42, 0.35); c.fill(); ell(c, cx, T + 0.4, 13.6, 2.0); c.set_source_rgb(0.12, 0.19, 0.16); c.fill()   # the head, set down inside its rim
    ell(c, cx + 6, T + 0.3, 2.2, 0.8); c.set_source_rgb(0.36, 0.37, 0.36); c.fill()
    wear(c, rnd, W, H, gy, rust=14, dirt=0.45)
    scuffs(c, rnd, L, 8, R - L, 30, 14)


@piece("jerry", 31, 31, 15, 27)
def jerry(c, rnd, W, H, cx, gy):
    contact(c, cx + 0.5, gy, 16)
    def can(x, col, lean):
        c.save(); c.translate(x, gy); c.rotate(lean)
        rrect(c, -6.4, -20, 12.8, 20, 1.6); lin(c, -6.4, 0, 6.4, 0, [(0, mul(col, 0.8)), (0.3, mul(col, 1.5)), (1, mul(col, 0.4))]); c.fill()
        c.set_source_rgba(0, 0, 0, 0.32); c.set_line_width(0.9); c.set_line_join(cairo.LINE_JOIN_ROUND)   # the pressed cross that stiffens the side
        c.move_to(-4, -16.5); c.line_to(4, -4); c.move_to(4, -16.5); c.line_to(-4, -4); c.stroke(); rrect(c, -4.6, -17.4, 9.2, 14.4, 1); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.14); c.set_line_width(0.4); c.move_to(-4.4, -16.9); c.line_to(3.6, -4.4); c.stroke()
        for hx in (-3.2, 0, 3.2):                                                                           # three bars of handle, a spout and its cap
            c.set_source_rgb(*mul(col, 0.55)); c.rectangle(hx - 0.7, -23, 1.4, 3.4); c.fill()
        c.rectangle(-4.6, -23.6, 9.2, 1.3); roundy(c, -23.6, -22.3, col)
        c.save(); c.translate(5.2, -21.2); c.rotate(0.6); c.rectangle(-1.3, -3, 2.6, 3.6); roundx(c, -1.3, 1.3, (0.26, 0.26, 0.25)); c.restore()
        c.restore()
    can(cx - 6.8, (0.20, 0.28, 0.16), -0.02); can(cx + 7.2, (0.22, 0.30, 0.18), 0.05)
    wear(c, rnd, W, H, gy, rust=9, dirt=0.4); scuffs(c, rnd, 2, 8, 27, 17, 10)


@piece("kegs", 68, 49, 25, 45)
def kegs(c, rnd, W, H, cx, gy):
    contact(c, 30, gy, 34)
    steel = (0.56, 0.58, 0.60)
    def keg(x, y):
        L, R = x - 10.5, x + 10.5
        rrect(c, L, y - 21, 21, 21, 2.4); roundx(c, L, R, steel, hi=1.45, lo=0.34)
        for yy in (y - 15, y - 7.5):                                                                        # two rolled ribs
            c.rectangle(L - 0.5, yy, 22, 1.6); roundx(c, L, R, mul(steel, 1.1), hi=1.5); c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(L, yy + 1.6, 21, 0.6); c.fill()
        c.set_source_rgba(0.05, 0.05, 0.06, 0.75)                                                           # hand holes in the top chime
        for hx in (-5.5, 3):
            rrect(c, x + hx, y - 20.2, 3.4, 1.7, 0.8); c.fill()
        c.set_source_rgba(0.10, 0.20, 0.40, 0.5); c.rectangle(L + 5, y - 12.6, 11, 3.6); c.fill()            # what is left of a brewer's label
    keg(12.5, gy); keg(34.5, gy); keg(23.5, gy - 21.5)
    x0, y0 = 46.5, gy - 21                                                                                  # one on its side: the end toward us, the tap hole in it
    c.rectangle(x0, y0, 17, 21); roundy(c, y0, y0 + 21, steel)
    ell(c, x0 + 17, y0 + 10.5, 3.8, 10.5); lin(c, x0 + 13, y0, x0 + 21, y0 + 21, [(0, mul(steel, 1.15)), (1, mul(steel, 0.45))]); c.fill()
    ell(c, x0 + 17.3, y0 + 10.5, 2.3, 7.4); c.set_source_rgb(0.30, 0.31, 0.33); c.fill(); ell(c, x0 + 17.5, y0 + 10.5, 0.8, 2.0); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()
    for xx in (x0 + 4.5, x0 + 10.5): c.set_source_rgba(0, 0, 0, 0.28); c.rectangle(xx, y0, 0.9, 21); c.fill(); c.set_source_rgba(1, 1, 1, 0.16); c.rectangle(xx - 0.7, y0, 0.6, 21); c.fill()
    wear(c, rnd, W, H, gy, rust=10, dirt=0.4); scuffs(c, rnd, 2, 4, 62, 38, 22, col=(0.25, 0.25, 0.26), a=0.6)


@piece("bucket", 21, 25, 10.2, 21)
def bucket(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 10)
    c.set_source_rgb(0.30, 0.31, 0.32); c.set_line_width(0.7); ell(c, cx, gy - 13.5, 8.2, 9.5, TAU / 2, TAU); c.stroke()   # the bail, standing up
    c.rectangle(cx - 1.6, gy - 23.6, 3.2, 1.3); roundy(c, gy - 23.6, gy - 22.3, (0.42, 0.30, 0.18))
    c.move_to(cx - 8, gy - 14); c.line_to(cx + 8, gy - 14); c.line_to(cx + 6, gy); c.line_to(cx - 6, gy); c.close_path(); roundx(c, cx - 8, cx + 8, (0.52, 0.55, 0.57), hi=1.45)
    for yy in (gy - 10.4, gy - 4.2): c.set_source_rgba(0, 0, 0, 0.25); c.rectangle(cx - 7.6, yy, 15.2, 0.6); c.fill(); c.set_source_rgba(1, 1, 1, 0.2); c.rectangle(cx - 7.6, yy - 0.6, 15.2, 0.5); c.fill()
    ell(c, cx, gy - 14, 8.3, 1.7); c.set_source_rgb(0.66, 0.68, 0.70); c.fill(); ell(c, cx, gy - 13.8, 7.2, 1.2); c.set_source_rgb(0.08, 0.10, 0.12); c.fill()
    ell(c, cx - 1, gy - 13.6, 4.4, 0.6); c.set_source_rgba(0.5, 0.6, 0.68, 0.5); c.fill()                   # a little water left in it
    for sx in (-7.6, 7.6): c.set_source_rgb(0.25, 0.26, 0.27); c.arc(cx + sx, gy - 13.2, 0.9, 0, TAU); c.fill()
    wear(c, rnd, W, H, gy, rust=7, dirt=0.4)


@piece("paint", 38, 36, 13, 32)
def paint(c, rnd, W, H, cx, gy):
    contact(c, 19, gy, 19)
    def tin(x, y, r, h, label, drip, open_):
        L, R = x - r, x + r
        c.rectangle(L, y - h, 2 * r, h); roundx(c, L, R, (0.55, 0.57, 0.58))
        c.rectangle(L, y - h * 0.78, 2 * r, h * 0.56); roundx(c, L, R, label, hi=1.35, lo=0.45)           # the paper band
        c.set_source_rgba(1, 1, 1, 0.55); c.rectangle(x - r * 0.5, y - h * 0.6, r, 0.9); c.fill(); c.rectangle(x - r * 0.5, y - h * 0.44, r * 0.7, 0.7); c.fill()
        c.set_source_rgb(*drip)                                                                             # paint that ran over the lip and set
        for dx, dl in ((-r * 0.5, h * 0.5), (r * 0.1, h * 0.8), (r * 0.55, h * 0.35)):
            rrect(c, x + dx - 0.8, y - h - 0.4, 1.6, dl, 0.8); c.fill()
        ell(c, x, y - h, r + 0.5, 1.5); c.set_source_rgb(0.70, 0.72, 0.73); c.fill()
        if open_: ell(c, x, y - h + 0.1, r - 0.8, 1.0); c.set_source_rgb(*drip); c.fill()
        else: ell(c, x, y - h + 0.1, r - 1.0, 1.0); c.set_source_rgb(0.46, 0.48, 0.49); c.fill()
        c.set_source_rgb(0.25, 0.26, 0.27); c.set_line_width(0.5); ell(c, x, y - h * 0.62, r + 0.4, h * 0.44, 0.15, TAU / 2 - 0.15); c.stroke()   # the wire handle hanging down the front
    tin(10, gy - 9, 7.2, 13, (0.72, 0.60, 0.16), (0.80, 0.68, 0.20), False)
    tin(27, gy, 7.8, 14, (0.18, 0.30, 0.42), (0.24, 0.40, 0.56), True)
    c.rectangle(1.5, gy - 9, 17, 9); lin(c, 0, gy - 9, 0, gy, [(0, (0.42, 0.33, 0.20)), (1, (0.20, 0.15, 0.09))]); c.fill()   # the box the first one stands on
    c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(1.5, gy - 9, 17, 0.7); c.fill()
    ell(c, 31, gy + 0.3, 5, 1); c.set_source_rgba(0.24, 0.40, 0.56, 0.8); c.fill()                         # a spill on the floor
    wear(c, rnd, W, H, gy, rust=6, dirt=0.35)


def render(name, art):
    fn, w, h, ax, ay = PIECES[name]
    S = 3
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, int(round(w * S)), int(round(h * S))); c = cairo.Context(surf); c.scale(S, S)
    fn(c, random.Random(sum(ord(ch) for ch in name)), w, h, ax, ay)
    surf.write_to_png("%s/dress_%s@3x.png" % (art, name))
    old = "%s/dress_%s@2x.png" % (art, name)
    if os.path.exists(old): os.remove(old)


if __name__ == "__main__":
    import dress2, dress3, dress4, dress5, dress6, dress7, dress8, dress9, dress10, more1, more2, more3  # noqa: F401  (later rounds register their pieces here)
    art = sys.argv[1].rstrip("/")
    for name in (sys.argv[2:] or sorted(PIECES)): render(name, art)
