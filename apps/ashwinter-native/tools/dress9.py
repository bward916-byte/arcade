# Round: the big pieces: docks, scrapyard, building site, lighthouse, hospital, bank and post office.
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
GREEN = (0.20, 0.32, 0.30)


@piece("armour", 38, 95, 19, 90)
def armour(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 16); st = (0.60, 0.62, 0.64)
    c.rectangle(6, gy - 5, 26, 5); roundy(c, gy - 5, gy, WOOD, hi=1.5); c.rectangle(18.2, gy - 46, 1.6, 41); roundx(c, 18.2, 19.8, IRON, hi=2)   # a plinth and the stand it hangs on
    for s_ in (-1, 1):                                                                                                                          # greaves and sabatons
        x = cx + s_ * 4.4; rrect(c, x - 2.6, gy - 34, 5.2, 27, 2); roundx(c, x - 2.6, x + 2.6, st, hi=1.5, lo=0.34); ball(c, x, gy - 21, 2.6, mul(st, 0.95))
        poly(c, [(x - 2.6, gy - 7), (x + 2.6, gy - 7), (x + (4.6 if s_ > 0 else 2.6), gy - 5), (x - (4.6 if s_ < 0 else 2.6), gy - 5)]); roundy(c, gy - 7, gy - 5, st)
    def cuirass(): c.move_to(cx - 9, gy - 66); c.curve_to(cx - 10, gy - 56, cx - 7, gy - 48, cx - 6.4, gy - 44); c.line_to(cx + 6.4, gy - 44); c.curve_to(cx + 7, gy - 48, cx + 10, gy - 56, cx + 9, gy - 66); c.curve_to(cx + 4, gy - 69, cx - 4, gy - 69, cx - 9, gy - 66); c.close_path()
    cuirass(); roundx(c, cx - 10, cx + 10, st, hi=1.55, lo=0.32); c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(cx - 0.2, gy - 67, 0.5, 23); c.fill()
    for k in range(3): y = gy - 44 + k * 3.2; poly(c, [(cx - 6.6 - k * 0.6, y), (cx + 6.6 + k * 0.6, y), (cx + 7.2 + k * 0.6, y + 3.4), (cx - 7.2 - k * 0.6, y + 3.4)]); roundx(c, cx - 8.6, cx + 8.6, mul(st, 0.92), hi=1.5)   # the skirt of lames
    for s_ in (-1, 1):                                                                                                                          # pauldrons, arms, gauntlets; the left gauntlet is gone
        ball(c, cx + s_ * 11, gy - 65, 4.6, st); rrect(c, cx + s_ * 12.4 - 2.2, gy - 62, 4.4, 14, 2); roundx(c, cx + s_ * 12.4 - 2.2, cx + s_ * 12.4 + 2.2, mul(st, 0.95), hi=1.5); ball(c, cx + s_ * 12.4, gy - 48, 2.3, st); rrect(c, cx + s_ * 12.4 - 2, gy - 47, 4, 11, 1.8); roundx(c, cx + s_ * 12.4 - 2, cx + s_ * 12.4 + 2, mul(st, 0.9), hi=1.5)
        if s_ > 0: rrect(c, cx + 10, gy - 37, 5, 5, 1.6); roundx(c, cx + 10, cx + 15, st)
    c.rectangle(cx - 2.4, gy - 72, 4.8, 4); roundx(c, cx - 2.4, cx + 2.4, mul(st, 0.8))
    c.save(); c.translate(cx, gy - 78.4); c.scale(0.86, 1); ball(c, 0, 0, 6.6, st); c.restore()                                                   # the helm: a visor with breaths, a red plume gone ragged
    poly(c, [(cx - 5.4, gy - 80), (cx + 5.6, gy - 80), (cx + 7.4, gy - 76), (cx + 4, gy - 73.4), (cx - 5, gy - 74.4)]); lin(c, cx - 6, 0, cx + 7, 0, [(0, mul(st, 0.9)), (0.3, mul(st, 1.4)), (1, mul(st, 0.35))]); c.fill()
    c.rectangle(cx - 4.4, gy - 79, 9.6, 0.9); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    for k in range(4): c.arc(cx + 1 + k * 1.3, gy - 76.4, 0.3, 0, TAU); c.fill()
    c.set_source_rgb(0.60, 0.12, 0.10); c.set_line_width(1.3)
    for k in range(4): c.move_to(cx - 1, gy - 84.6); c.curve_to(cx - 3 - k, gy - 90, cx - 6 - k, gy - 88 + k, cx - 7 - k * 0.6, gy - 84 + k * 1.4); c.stroke()
    bar(c, cx - 12.4, gy - 36, cx - 12.4, gy - 6, 1.2, mul(WOOD, 1.3)); poly(c, [(cx - 16.6, gy - 40), (cx - 10, gy - 44), (cx - 9, gy - 36), (cx - 13.6, gy - 33)]); lin(c, cx - 17, gy - 44, cx - 9, gy - 33, [(0, (0.80, 0.82, 0.84)), (1, (0.30, 0.31, 0.32))]); c.fill()   # a pollaxe propped in the crook of the arm
    c.rectangle(10, gy - 4, 18, 3); c.set_source_rgb(*BRASS); c.fill(); label(c, 11, gy - 1.8, "c. 1480", 2.2, (0.08, 0.07, 0.05))
    wear(c, rnd, W, H, gy, rust=14, dirt=0.2); scuffs(c, rnd, 5, gy - 86, 28, 80, 10)


def wreck(c, rnd, x, y, w, col, crush=0.0):
    # a car body with no wheels, side on, squashed by what sits on it
    h = 21 * (1 - crush * 0.4)
    def body(): c.move_to(x, y); c.line_to(x, y - h * 0.5); c.curve_to(x + w * 0.04, y - h * 0.62, x + w * 0.16, y - h * 0.62, x + w * 0.22, y - h * 0.64); c.line_to(x + w * 0.34, y - h); c.line_to(x + w * 0.66, y - h); c.line_to(x + w * 0.8, y - h * 0.62); c.curve_to(x + w * 0.9, y - h * 0.6, x + w, y - h * 0.56, x + w, y - h * 0.4); c.line_to(x + w, y); c.close_path()
    body(); lin(c, 0, y - h, 0, y, [(0, mul(col, 1.5)), (0.4, col), (1, mul(col, 0.4))]); c.fill()
    c.save(); body(); c.clip()
    poly(c, [(x + w * 0.37, y - h * 0.94), (x + w * 0.49, y - h * 0.94), (x + w * 0.49, y - h * 0.62), (x + w * 0.27, y - h * 0.62)]); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    poly(c, [(x + w * 0.51, y - h * 0.94), (x + w * 0.64, y - h * 0.94), (x + w * 0.75, y - h * 0.62), (x + w * 0.51, y - h * 0.62)]); c.fill()
    for ax_ in (0.18, 0.8): c.arc(x + w * ax_, y, h * 0.3, TAU / 2, TAU); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(x + w * 0.5, y - h * 0.62, 0.4, h * 0.5); c.fill(); c.rectangle(x, y - h * 0.3, w, 0.4); c.fill()
    for _ in range(26): c.set_source_rgba(0.40, 0.19, 0.08, 0.35 + rnd.random() * 0.3); c.arc(x + rnd.random() * w, y - rnd.random() * h, 0.6 + rnd.random() * 1.8, 0, TAU); c.fill()
    c.restore()
    ball(c, x + w - 1.6, y - h * 0.44, 1.3, (0.30, 0.30, 0.28)); c.rectangle(x - 1, y - h * 0.3, 2, 1.6); roundy(c, y - h * 0.3, y - h * 0.3 + 1.6, STEEL)


@piece("carstack", 94, 83, 47, 80)
def carstack(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 46)
    wreck(c, rnd, 6, gy - 1, 84, (0.34, 0.40, 0.46), crush=0.5); wreck(c, rnd, 10, gy - 19, 78, (0.52, 0.22, 0.16), crush=0.4); wreck(c, rnd, 4, gy - 38, 80, (0.50, 0.48, 0.36), crush=0.1)
    c.save(); c.translate(70, gy - 60); c.rotate(-0.3); rrect(c, 0, 0, 20, 2.4, 1); roundy(c, 0, 2.4, (0.40, 0.42, 0.44)); c.restore()                 # a bonnet torn off and thrown on top
    wheel(c, 88, gy - 6, 6, flat=1.0); bar(c, 2, gy - 1.4, 16, gy - 2, 1.0, (0.44, 0.45, 0.46))                                                         # a wheel leant on the pile, an exhaust on the ground
    label(c, 30, gy - 27, "NO SPARES", 3.4, (0.90, 0.86, 0.60), a=0.75)
    c.set_source_rgba(0.80, 0.90, 0.92, 0.6)
    for _ in range(14): gx = 8 + rnd.random() * 76; poly(c, [(gx, gy - 0.2), (gx + 1, gy - 1), (gx + 1.6, gy - 0.2)]); c.fill()
    wear(c, rnd, W, H, gy, rust=10, dirt=0.25)


@piece("container", 119, 122, 59.2, 118)
def container(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 58); ox = (0.54, 0.20, 0.13); L, R, T = 5, 113, gy - 110
    c.rectangle(L, T, R - L, 110); lin(c, L, T, R, gy, [(0, mul(ox, 1.25)), (0.5, ox), (1, mul(ox, 0.55))]); c.fill()
    c.save(); c.rectangle(L, T, R - L, 110); c.clip()
    for k in range(27):                                                                                                                              # the corrugations
        x = L + k * 4; lin(c, x, 0, x + 4, 0, [(0, (1, 1, 1, 0.10)), (0.45, (1, 1, 1, 0)), (0.55, (0, 0, 0, 0)), (1, (0, 0, 0, 0.30))]); c.rectangle(x, T, 4, 110); c.fill()
    c.restore()
    for y in (T, gy - 5): c.rectangle(L - 1, y, R - L + 2, 5); roundy(c, y, y + 5, mul(ox, 0.75), hi=1.7)                                             # top and bottom rails, corner castings
    for fx in (L - 1, R - 5):
        c.rectangle(fx, T, 6, 110); roundx(c, fx, fx + 6, mul(ox, 0.8), hi=1.6)
        for fy in (T, gy - 7): rrect(c, fx - 0.6, fy, 7.2, 7, 0.6); lin(c, fx, fy, fx + 7, fy + 7, [(0, (0.36, 0.37, 0.38)), (1, (0.12, 0.12, 0.13))]); c.fill(); ell(c, fx + 3, fy + 3.5, 1.6, 2.2); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    c.rectangle(58.6, T + 5, 1.2, 100); c.set_source_rgb(0.04, 0.03, 0.03); c.fill()                                                                   # the doors: four lock rods with their cams and handles, one seal cut
    for rx_ in (26, 44, 74, 92):
        c.rectangle(rx_, T + 4, 2, 102); roundx(c, rx_, rx_ + 2, STEEL, hi=1.5)
        for cy_ in (T + 6, gy - 9): rrect(c, rx_ - 1.6, cy_, 5.2, 3.4, 0.6); roundy(c, cy_, cy_ + 3.4, mul(STEEL, 0.8))
        bar(c, rx_ + 1, gy - 52, rx_ + 12, gy - 50, 1.4, STEEL); rrect(c, rx_ + 9, gy - 53, 5, 6, 0.8); roundy(c, gy - 53, gy - 47, mul(STEEL, 0.7))
    c.rectangle(12, T + 14, 30, 16); c.set_source_rgba(0.90, 0.88, 0.80, 0.75); c.fill(); label(c, 14, T + 21, "HVLU", 5.4, (0.10, 0.08, 0.06)); label(c, 14, T + 27.4, "481 207 3", 3.6, (0.10, 0.08, 0.06))
    label(c, 66, T + 20, "MAX GR. 30 480 KG", 2.8, (0.90, 0.88, 0.80), a=0.7); label(c, 66, T + 25, "TARE   2 250 KG", 2.8, (0.90, 0.88, 0.80), a=0.7)
    c.set_source_rgba(0.92, 0.90, 0.84, 0.85); c.set_line_width(1.6); c.set_line_cap(cairo.LINE_CAP_ROUND)                                             # painted across the doors by hand
    label(c, 20, gy - 70, "FOOD", 13, (0.92, 0.90, 0.84), a=0.85); label(c, 62, gy - 70, "GONE", 13, (0.92, 0.90, 0.84), a=0.85)
    c.save(); c.rectangle(L, T, R - L, 110); c.clip()
    for _ in range(30): x = L + rnd.random() * (R - L); y = T + rnd.random() * 30; lin(c, 0, y, 0, y + 30, [(0, (0.28, 0.12, 0.05, 0.5)), (1, (0.28, 0.12, 0.05, 0))]); c.rectangle(x, y, 0.8 + rnd.random() * 1.6, 12 + rnd.random() * 24); c.fill()   # rust runs from the roof
    c.restore()
    bar(c, 100, gy - 1, 116, gy - 2, 1.1, (0.80, 0.82, 0.84)); bar(c, 108, gy - 0.6, 117, gy - 6, 1.0, (0.60, 0.14, 0.12))                              # the bolt croppers that did it, left on the ground
    wear(c, rnd, W, H, gy, rust=30, dirt=0.25); scuffs(c, rnd, L, T, R - L, 110, 26, col=(0.80, 0.80, 0.78), a=0.35)


@piece("enginehoist", 75, 94, 27, 88)
def enginehoist(c, rnd, W, H, cx, gy):
    contact(c, 36, gy, 36); yel = (0.80, 0.62, 0.12)
    c.rectangle(6, gy - 5, 62, 3.4); roundy(c, gy - 5, gy - 1.6, yel, hi=1.5)                                                                        # the legs on castors
    for wx_ in (9, 40, 66): ball(c, wx_, gy - 2, 2, (0.10, 0.10, 0.10)); ball(c, wx_, gy - 2, 0.7, STEEL)
    c.rectangle(10, gy - 66, 5, 61); roundx(c, 10, 15, yel, hi=1.5, lo=0.4)                                                                          # the mast, the jib, the ram
    c.save(); c.translate(12.5, gy - 66); c.rotate(-0.22); c.rectangle(-3, -2.4, 52, 4.8); roundy(c, -2.4, 2.4, yel, hi=1.5, lo=0.4)
    for k in range(4): ball(c, 20 + k * 8, 0, 0.9, (0.10, 0.10, 0.10))
    c.restore()
    bar(c, 14, gy - 24, 32, gy - 68, 3.2, (0.20, 0.20, 0.21)); bar(c, 22, gy - 44, 32, gy - 68, 1.8, (0.80, 0.82, 0.84), hi=0.5); bar(c, 16, gy - 26, 24, gy - 20, 1.0, STEEL); ball(c, 24.4, gy - 19.6, 1.2, (0.60, 0.14, 0.12))
    hx, hy = 59, gy - 76
    c.set_source_rgb(0.40, 0.41, 0.42); c.set_line_width(0.9); c.set_dash([1.6, 0.9]); c.move_to(hx, hy); c.line_to(hx, hy + 14); c.stroke(); c.set_dash([])   # chain down to the hook, a sling on it
    c.set_source_rgb(0.74, 0.76, 0.78); c.set_line_width(1.1); c.arc(hx, hy + 16.4, 2.2, -0.4, TAU * 0.6); c.stroke()
    c.set_source_rgb(0.80, 0.50, 0.14); c.set_line_width(0.8); c.move_to(hx, hy + 18); c.line_to(hx - 9, hy + 26); c.move_to(hx, hy + 18); c.line_to(hx + 9, hy + 26); c.stroke()
    ex, ey = hx - 13, hy + 26                                                                                                                         # the engine hanging: block, rocker cover, fan pulley, sump dripping
    case(c, ex, ey, 26, 17, (0.30, 0.31, 0.33), 1.6); rrect(c, ex + 2, ey - 4, 22, 5, 1.6); roundy(c, ey - 4, ey + 1, (0.56, 0.14, 0.12), hi=1.6)
    for k in range(4): ball(c, ex + 5 + k * 5.4, ey + 5, 1.5, (0.10, 0.10, 0.10)); c.rectangle(ex + 4.6 + k * 5.4, ey + 1, 0.8, 3); c.set_source_rgb(0.86, 0.84, 0.74); c.fill()
    wheel(c, ex + 26, ey + 10, 5.4, spokes=5); rrect(c, ex + 3, ey + 17, 20, 4, 1.4); roundy(c, ey + 17, ey + 21, (0.20, 0.20, 0.21), hi=2)
    c.set_source_rgba(0.02, 0.02, 0.02, 0.85); c.rectangle(ex + 12, ey + 21, 0.6, 9); c.fill(); ell(c, ex + 12, gy - 0.6, 9, 1.1); c.fill()
    rrect(c, ex + 2, gy - 6, 20, 5, 0.8); lin(c, ex, gy - 6, ex + 22, gy - 1, [(0, (0.30, 0.31, 0.32)), (1, (0.10, 0.10, 0.10))]); c.fill()             # a drip tray, too late
    wear(c, rnd, W, H, gy, rust=10, dirt=0.2); scuffs(c, rnd, 6, gy - 80, 62, 78, 12, col=(0.20, 0.18, 0.12))


@piece("fresnel", 44, 81, 22, 77)
def fresnel(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 21)
    c.rectangle(6, gy - 14, 32, 14); roundx(c, 6, 38, (0.20, 0.30, 0.26), hi=1.6); c.rectangle(4, gy - 16, 36, 3); roundx(c, 4, 40, BRASS, hi=1.6); rivets(c, 9, gy - 7, 35, 7, 0.6)   # the cast pedestal and its clockwork door
    rrect(c, 16, gy - 11, 12, 8, 0.8); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); ball(c, 22, gy - 7, 2.4, BRASS)
    oy = gy - 42; rx_, ry_ = 15, 25
    ell(c, cx, oy, rx_, ry_); g = cairo.RadialGradient(cx - 4, oy - 8, 1, cx, oy, ry_); g.add_color_stop_rgba(0, 0.90, 0.96, 0.90, 0.75); g.add_color_stop_rgba(0.6, 0.40, 0.62, 0.56, 0.6); g.add_color_stop_rgba(1, 0.06, 0.16, 0.14, 0.85); c.set_source(g); c.fill()   # the lens: a barrel of glass prisms round a bullseye, all in a brass cage
    c.save(); ell(c, cx, oy, rx_, ry_); c.clip()
    for k in range(-9, 10):
        if abs(k) < 2: continue
        y = oy + k * 2.6; c.set_source_rgba(1, 1, 1, 0.34); c.rectangle(cx - rx_, y, rx_ * 2, 0.5); c.fill(); c.set_source_rgba(0, 0.1, 0.08, 0.4); c.rectangle(cx - rx_, y + 0.7, rx_ * 2, 0.6); c.fill()
    for r in (7, 5, 3): c.set_source_rgba(1, 1, 1, 0.4); c.set_line_width(0.5); ell(c, cx, oy, r, r); c.stroke()
    g = cairo.RadialGradient(cx - 1, oy - 1, 0.3, cx, oy, 3); g.add_color_stop_rgba(0, 1, 1, 0.9, 0.9); g.add_color_stop_rgba(1, 0.6, 0.8, 0.7, 0.2); c.arc(cx, oy, 2.6, 0, TAU); c.set_source(g); c.fill()
    c.set_source_rgba(1, 1, 1, 0.22); poly(c, [(cx - 12, oy + 18), (cx - 5, oy - 24), (cx - 1, oy - 24), (cx - 8, oy + 20)]); c.fill()
    poly(c, [(cx + 4, oy + 6), (cx + 14, oy + 2), (cx + 15, oy + 14), (cx + 7, oy + 16)]); c.set_source_rgb(0.03, 0.05, 0.05); c.fill()                # a panel of prisms smashed out
    c.restore()
    c.set_source_rgb(*BRASS); c.set_line_width(1.2); ell(c, cx, oy, rx_, ry_); c.stroke()
    for k in (-0.6, 0, 0.6): c.save(); c.translate(cx, oy); c.scale(max(0.02, abs(k)), 1); c.arc(0, 0, rx_ if k else 0.6, 0, TAU); c.restore(); c.set_line_width(0.8); c.stroke()
    c.rectangle(cx - rx_ - 1, oy - 0.8, rx_ * 2 + 2, 1.6); roundy(c, oy - 0.8, oy + 0.8, BRASS)
    c.rectangle(10, gy - 18.6, 24, 2.6); roundx(c, 10, 34, BRASS); c.rectangle(12, oy - ry_ - 3, 20, 3); roundx(c, 12, 32, BRASS); ball(c, cx, oy - ry_ - 4.6, 2, BRASS)
    c.set_source_rgba(0.70, 0.90, 0.84, 0.75)                                                                                                         # green glass on the floor
    for _ in range(10): gx = 26 + rnd.random() * 16; poly(c, [(gx, gy - 0.2), (gx + 1.2, gy - 1.3), (gx + 1.9, gy - 0.2)]); c.fill()
    wear(c, rnd, W, H, gy, rust=4, dirt=0.2, col=(0.16, 0.34, 0.28))


@piece("scaffold", 76, 129, 38, 123)
def scaffold(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 36); tube = (0.56, 0.58, 0.60)
    for sx in (8, 66): c.rectangle(sx - 3, gy - 1.4, 8, 1.4); c.set_source_rgb(0.30, 0.30, 0.31); c.fill(); c.rectangle(sx, 3, 2, gy - 4); roundx(c, sx, sx + 2, tube, hi=1.5)   # two standards on base plates
    for y in (gy - 38, gy - 78, gy - 114): bar(c, 4, y, 72, y, 1.6, tube)                                                                             # ledgers, and a diagonal brace each lift
    bar(c, 9, gy - 2, 67, gy - 38, 1.4, mul(tube, 0.9)); bar(c, 67, gy - 40, 9, gy - 78, 1.4, mul(tube, 0.9))
    for y in (gy - 38, gy - 78):                                                                                                                      # boards on each lift, a toe board, couplers
        for k in range(1):
            c.rectangle(3, y - 4, 70, 3); lin(c, 0, y - 4, 0, y - 1, [(0, (0.66, 0.54, 0.34)), (1, (0.34, 0.26, 0.14))]); c.fill(); c.set_source_rgba(0, 0, 0, 0.35)
            for bx in (26, 50): c.rectangle(bx, y - 4, 0.4, 3); c.fill()
            for ex_ in (3, 71): c.rectangle(ex_, y - 4, 2, 3); c.set_source_rgb(0.74, 0.76, 0.78); c.fill()
        c.rectangle(3, y - 9, 70, 1.6); c.set_source_rgb(0.56, 0.44, 0.26); c.fill()
    for (qx, qy) in ((9, gy - 38), (67, gy - 38), (9, gy - 78), (67, gy - 78), (9, gy - 114), (67, gy - 114)): rrect(c, qx - 2.2, qy - 2.2, 4.4, 4.4, 0.8); lin(c, qx - 2, qy - 2, qx + 2, qy + 2, [(0, (0.60, 0.36, 0.20)), (1, (0.26, 0.14, 0.07))]); c.fill()
    bar(c, 20, gy - 2, 26, gy - 38, 1.6, (0.62, 0.50, 0.28)); bar(c, 30, gy - 2, 36, gy - 38, 1.6, (0.62, 0.50, 0.28))                                  # a ladder to the first lift
    for k in range(7): t = (k + 0.5) / 7.0; bar(c, 20 + 6 * t, gy - 2 - 36 * t, 30 + 6 * t, gy - 2 - 36 * t, 0.9, (0.70, 0.58, 0.34))
    rrect(c, 44, gy - 50, 8, 8, 1); roundx(c, 44, 52, (0.20, 0.20, 0.21)); c.set_source_rgb(0.4, 0.4, 0.4); c.set_line_width(0.5); c.arc(48, gy - 50, 4, TAU / 2, TAU); c.stroke()   # a bucket, a hard hat, a hod of bricks left up there
    c.arc(60, gy - 42, 3.6, TAU / 2, TAU); c.set_source_rgb(0.86, 0.72, 0.14); c.fill(); c.rectangle(55.6, gy - 42.6, 9, 1); c.fill()
    for k in range(4): c.rectangle(14 + k * 5.6, gy - 84.4, 5, 2.4); lin(c, 0, gy - 84.4, 0, gy - 82, [(0, (0.66, 0.32, 0.22)), (1, (0.36, 0.16, 0.10))]); c.fill()
    for k in range(3): c.rectangle(16.8 + k * 5.6, gy - 87, 5, 2.4); lin(c, 0, gy - 87, 0, gy - 84.6, [(0, (0.62, 0.30, 0.20)), (1, (0.34, 0.15, 0.09))]); c.fill()
    c.set_source_rgb(0.74, 0.66, 0.46); c.set_line_width(0.7); c.move_to(54, gy - 114); c.curve_to(53, gy - 100, 57, gy - 96, 55, gy - 88); c.stroke(); ball(c, 55, gy - 86.6, 1.6, (0.20, 0.20, 0.21))   # a rope and pulley hook from the top
    poly(c, [(30, gy - 80), (56, gy - 80), (58, gy - 60), (52, gy - 56), (46, gy - 62), (38, gy - 54), (31, gy - 60)]); c.set_source_rgba(0.16, 0.40, 0.30, 0.55); c.fill()   # a torn length of debris netting
    c.set_source_rgba(0, 0, 0, 0.14); c.set_line_width(0.3)
    for k in range(9): c.move_to(31 + k * 3, gy - 80); c.line_to(32 + k * 3, gy - 56); c.stroke()
    wear(c, rnd, W, H, gy, rust=12, dirt=0.15)


@piece("scanner", 95, 97, 45.2, 93)
def scanner(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 46); wh = (0.84, 0.85, 0.84)
    rrect(c, 4, gy - 84, 54, 84, 5); lin(c, 4, 0, 58, 0, [(0, mul(wh, 0.8)), (0.22, mul(wh, 1.12)), (0.6, wh), (1, mul(wh, 0.45))]); c.fill()             # the gantry: a deep white ring with its dark bore
    ell(c, 30, gy - 46, 20, 26); lin(c, 10, gy - 72, 50, gy - 20, [(0, mul(wh, 0.6)), (1, mul(wh, 1.1))]); c.fill()
    ell(c, 31, gy - 46, 16, 22); g = cairo.RadialGradient(26, gy - 52, 2, 31, gy - 46, 22); g.add_color_stop_rgb(0, 0.20, 0.22, 0.24); g.add_color_stop_rgb(1, 0.02, 0.02, 0.03); c.set_source(g); c.fill()
    c.set_source_rgba(0.80, 0.14, 0.10, 0.7); c.rectangle(30.6, gy - 68, 0.5, 44); c.fill()                                                             # the laser line, a control strip, the maker's badge
    rrect(c, 8, gy - 80, 14, 5, 1); c.set_source_rgb(0.06, 0.07, 0.08); c.fill()
    for k in range(4): ball(c, 10.6 + k * 3, gy - 77.5, 0.8, ((0.2, 0.2, 0.2), (0.80, 0.50, 0.12), (0.2, 0.2, 0.2), (0.2, 0.2, 0.2))[k])
    c.rectangle(8, gy - 14, 16, 6); c.set_source_rgb(0.16, 0.26, 0.48); c.fill(); label(c, 9, gy - 9.6, "TOMO 4", 3, (0.90, 0.92, 0.94))
    c.rectangle(34, gy - 30, 58, 5); roundy(c, gy - 30, gy - 25, wh, hi=1.1)                                                                           # the couch run out of the bore, on its pedestal, a thin blue pad and a pillow
    rrect(c, 34, gy - 33.6, 56, 4, 1.6); roundy(c, gy - 33.6, gy - 29.6, (0.24, 0.44, 0.48), hi=1.5); rrect(c, 78, gy - 36.4, 11, 4, 1.8); roundy(c, gy - 36.4, gy - 32.4, (0.90, 0.90, 0.86))
    case(c, 62, gy - 25, 22, 25, mul(wh, 0.9), 1.4); c.rectangle(60, gy - 2, 26, 2); c.set_source_rgb(0.10, 0.10, 0.10); c.fill()
    c.set_source_rgba(0.80, 0.80, 0.76, 0.9); c.set_line_width(1.2); c.move_to(48, gy - 33.6); c.curve_to(47, gy - 24, 52, gy - 22, 50, gy - 14); c.stroke()   # a strap trailing off the couch; a gown and a drip stand knocked over
    c.move_to(36, gy - 1); c.curve_to(40, gy - 7, 50, gy - 6, 58, gy - 1); c.close_path(); lin(c, 36, 0, 58, 0, [(0, (0.60, 0.72, 0.74)), (1, (0.30, 0.38, 0.40))]); c.fill()
    bar(c, 62, gy - 1.4, 94, gy - 4, 0.9, STEEL); bar(c, 90, gy - 1, 93, gy - 8, 0.8, STEEL)
    c.save(); c.set_operator(cairo.OPERATOR_ATOP); c.set_source_rgba(0.40, 0.36, 0.26, 0.4); c.rectangle(4, gy - 84, 54, 2); c.fill()
    lin(c, 0, gy - 82, 0, gy - 60, [(0, (0.40, 0.36, 0.26, 0.3)), (1, (0.40, 0.36, 0.26, 0))]); c.rectangle(40, gy - 82, 8, 22); c.fill(); c.restore()   # a water stain from the ceiling
    wear(c, rnd, W, H, gy, rust=5, dirt=0.25); scuffs(c, rnd, 4, gy - 84, 54, 84, 12, col=(0.30, 0.30, 0.30))


@piece("shipengine", 160, 146, 81, 139)
def shipengine(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 76)
    c.rectangle(18, gy - 10, 126, 10); roundy(c, gy - 10, gy, IRON, hi=2); rivets(c, 22, gy - 5, 140, 18, 0.8)                                         # the bedplate
    L, R, T = 22, 140, gy - 62
    case(c, L, T, R - L, 52, GREEN, 2)                                                                                                                 # the crankcase with its inspection doors
    for k in range(6):
        x = L + 6 + k * 19; rrect(c, x, T + 20, 13, 22, 2); lin(c, x, T + 20, x + 13, T + 42, [(0, mul(GREEN, 1.4)), (1, mul(GREEN, 0.6))]); c.fill(); rivets(c, x + 1.6, T + 22, x + 11.4, 4, 0.5); rivets(c, x + 1.6, T + 40, x + 11.4, 4, 0.5)
        if k == 3: c.set_source_rgb(0.03, 0.03, 0.03); rrect(c, x + 0.6, T + 20.6, 11.8, 20.8, 1.6); c.fill(); bar(c, x + 2, T + 26, x + 11, T + 38, 2.4, STEEL)   # one door off: a connecting rod in the dark
    rrect(c, L + 6, T + 4, 26, 12, 1); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); gauge(c, L + 13, T + 10, 4.6, a=2.5); gauge(c, L + 25, T + 10, 4.6, a=2.6, red=False)
    c.rectangle(L + 40, T + 5, 30, 9); c.set_source_rgb(*BRASS); c.fill(); label(c, L + 41.4, T + 9, "HARLAND DIESEL", 2.8, (0.08, 0.07, 0.05)); label(c, L + 41.4, T + 12.4, "6 CYL  900 BHP", 2.4, (0.08, 0.07, 0.05))
    for k in range(6):                                                                                                                                 # six cylinders: jacket, head, rocker gear, an exhaust branch each up to the manifold
        x = L + 5 + k * 19
        c.rectangle(x, T - 46, 14, 46); roundx(c, x, x + 14, GREEN, hi=1.7, lo=0.32); c.rectangle(x - 1, T - 50, 16, 5); roundx(c, x - 1, x + 15, mul(GREEN, 0.8), hi=1.9); rivets(c, x + 1, T - 47.4, x + 13, 5, 0.5)
        for y in (T - 30, T - 12): c.rectangle(x - 0.6, y, 15.2, 1.8); roundx(c, x - 0.6, x + 14.6, mul(GREEN, 0.85), hi=1.9)
        c.rectangle(x + 5, T - 64, 4, 14); roundx(c, x + 5, x + 9, STEEL); bar(c, x + 2, T - 54, x + 12, T - 56, 1.0, (0.30, 0.31, 0.32)); ball(c, x + 7, T - 55, 1.2, BRASS)
    c.rectangle(L + 2, T - 72, R - L - 4, 8); roundy(c, T - 72, T - 64, (0.46, 0.36, 0.24), hi=1.5)                                                     # the exhaust manifold, lagged, running off through the deckhead
    c.save(); c.rectangle(L + 2, T - 72, R - L - 4, 8); c.clip(); c.set_source_rgba(0, 0, 0, 0.22); c.set_line_width(0.5)
    for k in range(30): c.move_to(L + k * 4, T - 72); c.line_to(L + 3 + k * 4, T - 64); c.stroke()
    c.restore()
    c.rectangle(R - 16, 4, 10, T - 76); roundx(c, R - 16, R - 6, (0.46, 0.36, 0.24), hi=1.5)
    c.rectangle(L - 14, T + 20, 14, 8); roundy(c, T + 20, T + 28, STEEL); c.rectangle(L - 18, T + 12, 6, 46); roundx(c, L - 18, L - 12, (0.50, 0.40, 0.22), hi=1.6)   # a cooling main and its elbow
    fx, fy, r = R + 6, gy - 34, 16                                                                                                                      # the flywheel with barring holes; the turning bar left in one
    ball(c, fx, fy, r, (0.24, 0.25, 0.26)); c.arc(fx, fy, r * 0.72, 0, TAU); c.set_source_rgb(0.10, 0.10, 0.11); c.fill(); ball(c, fx, fy, r * 0.3, STEEL)
    for k in range(10): a = k * TAU / 10; c.arc(fx + math.cos(a) * r * 0.86, fy + math.sin(a) * r * 0.86, 1.1, 0, TAU); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
    bar(c, fx + r * 0.6, fy - r * 0.62, fx + r * 0.9, fy - r * 1.5, 1.4, (0.74, 0.76, 0.78))
    bar(c, 30, gy - 10, 30, gy - 24, 0.9, (0.62, 0.52, 0.16)); bar(c, 30, gy - 24, 70, gy - 24, 0.9, (0.62, 0.52, 0.16)); bar(c, 70, gy - 24, 70, gy - 10, 0.9, (0.62, 0.52, 0.16))   # a guard rail; a spanner and a rag on the plates
    bar(c, 84, gy - 11.4, 98, gy - 12.4, 1.4, (0.74, 0.76, 0.78)); ell(c, 108, gy - 11, 5, 1.2); c.set_source_rgb(0.50, 0.16, 0.12); c.fill()
    ell(c, 70, gy - 0.6, 40, 1.8); c.set_source_rgba(0.02, 0.02, 0.02, 0.6); c.fill()
    wear(c, rnd, W, H, gy, rust=26, dirt=0.2); scuffs(c, rnd, L, T - 72, R - L, 124, 30)


@piece("sitehut", 100, 102, 50, 98)
def sitehut(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 50); gr = (0.20, 0.40, 0.32); L, R, T = 4, 96, gy - 84
    for sx in (12, 84): c.rectangle(sx, gy - 6, 6, 6); c.set_source_rgb(0.30, 0.30, 0.29); c.fill()                                                    # on concrete blocks
    c.rectangle(L, T, R - L, 78); lin(c, L, T, R, gy - 6, [(0, mul(gr, 1.3)), (0.5, gr), (1, mul(gr, 0.55))]); c.fill()
    c.save(); c.rectangle(L, T, R - L, 78); c.clip()
    for k in range(31): x = L + k * 3; lin(c, x, 0, x + 3, 0, [(0, (1, 1, 1, 0.09)), (0.5, (1, 1, 1, 0)), (1, (0, 0, 0, 0.26))]); c.rectangle(x, T, 3, 78); c.fill()   # ribbed steel sides
    c.restore()
    c.rectangle(L - 1.4, T - 3, R - L + 2.8, 4); roundy(c, T - 3, T + 1, mul(gr, 0.7), hi=1.8); c.rectangle(L - 1, gy - 9, R - L + 2, 3); roundy(c, gy - 9, gy - 6, mul(gr, 0.7), hi=1.8)
    c.rectangle(12, T + 16, 30, 24); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); c.rectangle(13.4, T + 17.4, 27.2, 21.2); lin(c, 0, T + 17, 0, T + 39, [(0, (0.07, 0.09, 0.10)), (1, (0.16, 0.18, 0.17))]); c.fill()   # a window behind a steel mesh shutter, half lifted
    c.set_source_rgba(0.50, 0.52, 0.54, 0.9); c.set_line_width(0.35)
    for k in range(10): c.move_to(13.4 + k * 3, T + 17.4); c.line_to(13.4 + k * 3, T + 30); c.stroke()
    for k in range(5): c.move_to(13.4, T + 18 + k * 3); c.line_to(40.6, T + 18 + k * 3); c.stroke()
    c.rectangle(12, T + 29.4, 30, 1.4); c.set_source_rgb(*STEEL); c.fill()
    c.set_source_rgba(0.90, 0.80, 0.50, 0.35); c.rectangle(16, T + 33, 8, 5); c.fill()                                                                 # a mug and a lamp's glow on the sill inside
    c.rectangle(58, T + 12, 26, 66); c.set_source_rgb(0.04, 0.04, 0.04); c.fill(); c.rectangle(59, T + 13, 24, 64); lin(c, 58, T + 12, 84, T + 78, [(0, mul(gr, 1.5)), (1, mul(gr, 0.7))]); c.fill()   # the door, a hasp hanging open, boot prints
    ball(c, 80, T + 46, 1.4, BRASS); rrect(c, 60, T + 42, 6, 3, 0.6); roundy(c, T + 42, T + 45, STEEL); bar(c, 63, T + 45, 62, T + 51, 1.0, STEEL)
    c.rectangle(63, T + 18, 16, 12); c.set_source_rgb(0.86, 0.72, 0.16); c.fill(); label(c, 64, T + 23, "SITE", 4, (0.06, 0.06, 0.06)); label(c, 64, T + 28, "OFFICE", 3.2, (0.06, 0.06, 0.06))
    c.rectangle(12, T + 46, 30, 18); c.set_source_rgb(0.90, 0.88, 0.80); c.fill(); label(c, 13.4, T + 51, "HARD HATS", 3, (0.16, 0.30, 0.56)); label(c, 13.4, T + 55.4, "MUST BE WORN", 2.6, (0.16, 0.30, 0.56)); label(c, 13.4, T + 61, "gone home. sorry.  - D", 2.2, (0.50, 0.10, 0.08), bold=False, italic=True)
    c.rectangle(56, gy - 6, 30, 2); c.rectangle(60, gy - 3, 22, 3); c.set_source_rgb(0.34, 0.28, 0.20); c.fill()                                       # a pallet step
    c.rectangle(88, T - 14, 3, 12); roundx(c, 88, 91, (0.30, 0.30, 0.31)); poly(c, [(86, T - 14), (93, T - 14), (89.5, T - 18)]); c.set_source_rgb(0.20, 0.20, 0.21); c.fill()   # a stove pipe with a cowl; a drum and cones beside the hut
    for k in range(2): x = 1 + k * 7; poly(c, [(x, gy), (x + 6, gy), (x + 3.8, gy - 10), (x + 2.2, gy - 10)]); lin(c, x, 0, x + 6, 0, [(0, (0.96, 0.50, 0.14)), (1, (0.50, 0.20, 0.05))]); c.fill(); c.rectangle(x + 1.2, gy - 6, 3.6, 1.6); c.set_source_rgb(0.92, 0.92, 0.88); c.fill()
    wear(c, rnd, W, H, gy, rust=18, dirt=0.25); scuffs(c, rnd, L, T, R - L, 78, 18, col=(0.70, 0.72, 0.70), a=0.35)


@piece("vault", 73, 108, 37, 104)
def vault(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 36); st = (0.42, 0.44, 0.46); L, R, T = 3, 70, gy - 100
    c.rectangle(L, T, R - L, 100); lin(c, L, T, R, gy, [(0, mul(st, 1.4)), (0.5, st), (1, mul(st, 0.5))]); c.fill(); rivets(c, L + 3, T + 3, R - 3, 12, 0.7); rivets(c, L + 3, gy - 3, R - 3, 12, 0.7)   # the armoured wall plate
    ox, oy, r = 40, gy - 50, 29
    c.arc(ox, oy, r + 3, 0, TAU); lin(c, ox - r, oy - r, ox + r, oy + r, [(0, (0.70, 0.72, 0.74)), (1, (0.20, 0.20, 0.21))]); c.fill()                   # the round doorway, stepped, and the dark strongroom through it: shelves of deposit boxes, some pulled
    for k, rr_ in enumerate((r, r - 3)): c.arc(ox, oy, rr_, 0, TAU); c.set_source_rgb(*mul(st, 0.9 - k * 0.3)); c.fill()
    c.arc(ox, oy, r - 5, 0, TAU); g = cairo.RadialGradient(ox, oy, 2, ox, oy, r - 5); g.add_color_stop_rgb(0, 0.12, 0.12, 0.13); g.add_color_stop_rgb(1, 0.02, 0.02, 0.02); c.set_source(g); c.fill()
    c.save(); c.arc(ox, oy, r - 5, 0, TAU); c.clip()
    for j in range(6):
        for i in range(5):
            x, y = ox - 6 + i * 6.6, oy - 18 + j * 6; gone = (i * 3 + j * 5) % 7 == 0
            c.rectangle(x, y, 6, 5.4); c.set_source_rgb(*((0.02, 0.02, 0.02) if gone else (0.30, 0.31, 0.33))); c.fill()
            if not gone: c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(x, y, 6, 0.5); c.fill(); ball(c, x + 3, y + 2.8, 0.6, BRASS)
    lin(c, ox - r, 0, ox + r, 0, [(0, (0, 0, 0, 0.9)), (0.5, (0, 0, 0, 0.3)), (1, (0, 0, 0, 0.75))]); c.paint()
    poly(c, [(ox - 20, oy + 22), (ox + 22, oy + 22), (ox + 26, oy + 26), (ox - 24, oy + 26)]); c.set_source_rgb(0.14, 0.14, 0.15); c.fill()
    for k in range(3): c.rectangle(ox - 8 + k * 7, oy + 19.4, 6, 3); c.set_source_rgb(0.36, 0.37, 0.39); c.fill()                                        # boxes dumped on the vault floor
    c.restore()
    c.save(); c.translate(ox - r - 1, oy); c.scale(0.42, 1)                                                                                             # the great door swung back on its hinge, seen nearly edge on: bolts, the spoked wheel, the dial
    c.arc(0, 0, r + 1, 0, TAU); lin(c, -r, -r, r, r, [(0, (0.76, 0.78, 0.80)), (0.5, (0.50, 0.52, 0.54)), (1, (0.16, 0.16, 0.17))]); c.fill()
    c.arc(0, 0, r - 5, 0, TAU); lin(c, -r, -r, r, r, [(0, (0.56, 0.58, 0.60)), (1, (0.22, 0.22, 0.24))]); c.fill()
    for k in range(12): a = k * TAU / 12; ball(c, math.cos(a) * (r - 2.4), math.sin(a) * (r - 2.4), 1.9, (0.70, 0.72, 0.74))
    for k in range(5): a = k * TAU / 5 + 0.3; bar(c, 0, 0, math.cos(a) * 15, math.sin(a) * 15, 2.2, (0.74, 0.76, 0.78)); ball(c, math.cos(a) * 15, math.sin(a) * 15, 2.4, (0.74, 0.76, 0.78))
    ball(c, 0, 0, 5, BRASS)
    c.restore()
    for hy in (oy - 16, oy + 16): rrect(c, L + 1, hy - 4, 5, 8, 1); roundx(c, L + 1, L + 6, (0.30, 0.30, 0.31), hi=2)
    c.set_source_rgba(0.03, 0.03, 0.03, 0.8); c.set_line_width(0.5)                                                                                     # scorch and a cut line where someone tried a torch on the frame first
    c.move_to(ox + 8, oy - r - 2); c.curve_to(ox + 16, oy - r + 2, ox + 24, oy - r + 10, ox + r + 1, oy - 10); c.stroke()
    c.save(); c.set_operator(cairo.OPERATOR_ATOP); g = cairo.RadialGradient(ox + 22, oy - 22, 1, ox + 22, oy - 22, 14); g.add_color_stop_rgba(0, 0, 0, 0, 0.7); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.paint(); c.restore()
    for k in range(7): x = 30 + rnd.random() * 36; c.rectangle(x, gy - 0.8, 2.6, 0.7); c.set_source_rgb(0.56, 0.62, 0.50); c.fill()                       # banknotes on the floor, worth nothing
    rrect(c, 54, gy - 9, 10, 9, 1); roundx(c, 54, 64, (0.60, 0.14, 0.12)); c.rectangle(57.6, gy - 13, 2.8, 4); roundx(c, 57.6, 60.4, BRASS)             # the gas bottle from the torch
    wear(c, rnd, W, H, gy, rust=8, dirt=0.2); scuffs(c, rnd, L, T, R - L, 100, 16)


@piece("pigeonholes", 65, 106, 32, 102)
def pigeonholes(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 32); wood = (0.30, 0.19, 0.11); L, R, T = 3, 62, gy - 98
    case(c, L, T, R - L, 98, wood, 1); c.rectangle(L - 1.4, T - 2, R - L + 2.8, 3); roundy(c, T - 2, T + 1, mul(wood, 1.4))
    cols, rows = 7, 9; cw = (R - L - 6) / cols; ch = 7.4
    for j in range(rows):
        for i in range(cols):
            x, y = L + 3 + i * cw, T + 4 + j * ch
            c.rectangle(x + 0.5, y + 0.5, cw - 1, ch - 1); lin(c, 0, y, 0, y + ch, [(0, (0.03, 0.02, 0.02)), (1, (0.12, 0.08, 0.05))]); c.fill()
            n = (i * 5 + j * 3 + i * j) % 5                                                                                                            # letters stood in the holes: none, a few, or stuffed full
            for k in range(n):
                lx = x + 1.2 + k * 1.3; lh = 3.4 + ((i + k + j) % 3) * 0.9; col = ((0.90, 0.88, 0.80), (0.80, 0.74, 0.58), (0.86, 0.86, 0.90), (0.70, 0.62, 0.46))[(i + k) % 4]
                c.rectangle(lx, y + ch - 0.6 - lh, 1.0, lh); c.set_source_rgb(*col); c.fill()
                if (i + j + k) % 6 == 0: c.rectangle(lx, y + ch - 0.6 - lh, 1.0, 0.8); c.set_source_rgb(0.62, 0.14, 0.12); c.fill()
            c.rectangle(x + cw * 0.25, y + ch - 0.7, cw * 0.5, 1.1); c.set_source_rgb(0.86, 0.84, 0.74); c.fill()                                         # a name card under each
    c.rectangle(L - 2, gy - 28, R - L + 4, 2.6); roundy(c, gy - 28, gy - 25.4, mul(wood, 1.5))                                                          # the sorting shelf: a hand stamp and pad, string, a stack tied up and never sent
    rrect(c, 10, gy - 31.4, 6, 3.4, 0.5); c.set_source_rgb(0.10, 0.10, 0.20); c.fill(); c.rectangle(20, gy - 34, 2, 4); roundx(c, 20, 22, mul(wood, 1.6)); c.rectangle(18.6, gy - 30.4, 4.8, 2.4); c.set_source_rgb(0.16, 0.16, 0.17); c.fill()
    ball(c, 30, gy - 30.4, 2.4, (0.74, 0.66, 0.46)); c.rectangle(40, gy - 33, 14, 5); c.set_source_rgb(0.86, 0.84, 0.76); c.fill(); c.set_source_rgb(0.50, 0.38, 0.20); c.rectangle(46.6, gy - 33, 0.6, 5); c.rectangle(40, gy - 30.8, 14, 0.5); c.fill()
    c.rectangle(L + 4, gy - 23, R - L - 8, 20); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(L + 4.6, gy - 22.4, R - L - 9.2, 18.8); lin(c, L, gy - 23, R, gy - 3, [(0, mul(wood, 1.3)), (1, mul(wood, 0.6))]); c.fill()
    poly(c, [(40, gy), (43, gy - 16), (60, gy - 15), (63, gy)]); lin(c, 40, gy - 16, 63, gy, [(0, (0.62, 0.56, 0.44)), (1, (0.30, 0.27, 0.20))]); c.fill(); label(c, 45, gy - 6, "MAIL", 4.4, (0.14, 0.12, 0.10), a=0.8)   # a mail sack slumped against it, letters spilled
    for (px, a) in ((8, 0.2), (18, -0.15), (28, 0.3), (33, -0.3)): c.save(); c.translate(px, gy - 0.9); c.rotate(a); c.rectangle(0, -0.6, 7, 1.2); c.set_source_rgb(0.88, 0.86, 0.78); c.fill(); c.rectangle(5.4, -0.5, 1.2, 0.9); c.set_source_rgb(0.62, 0.14, 0.12); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=2, dirt=0.25, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, T, R - L, 98, 12, col=(0.60, 0.44, 0.30), a=0.4)


@piece("lightbox", 38, 32, 19, 96)
def lightbox(c, rnd, W, H, cx, gy):
    # on the wall: a viewing box, dark, two films still clipped to it, one hanging by a corner
    c.set_source_rgba(0, 0, 0, 0.3); rrect(c, 2.6, 3.4, 34, 23, 1.2); c.fill()
    rrect(c, 2, 2, 34, 23, 1.2); lin(c, 2, 2, 36, 25, [(0, (0.80, 0.82, 0.82)), (1, (0.40, 0.41, 0.42))]); c.fill()
    c.rectangle(4, 4, 30, 18); lin(c, 4, 4, 34, 22, [(0, (0.52, 0.56, 0.56)), (1, (0.26, 0.29, 0.30))]); c.fill()
    c.rectangle(4, 3.4, 30, 1.2); roundy(c, 3.4, 4.6, (0.30, 0.31, 0.32), hi=2); c.arc(31.6, 23.6, 0.8, 0, TAU); c.set_source_rgb(0.30, 0.10, 0.08); c.fill()

    def film(x, y, a, kind):
        c.save(); c.translate(x, y); c.rotate(a); c.rectangle(0, 0, 12.6, 15.6); lin(c, 0, 0, 12.6, 15.6, [(0, (0.05, 0.07, 0.09, 0.96)), (1, (0.02, 0.03, 0.04, 0.96))]); c.fill()
        c.set_source_rgba(0.80, 0.86, 0.90, 0.6); c.set_line_cap(cairo.LINE_CAP_ROUND)
        if kind == 0:                                                                                                                                  # a chest: spine, ribs, the pale of the heart, a shadow on one lung
            c.set_line_width(0.9); c.move_to(6.3, 1.6); c.line_to(6.3, 14); c.stroke(); c.set_line_width(0.45)
            for k in range(6): y_ = 3 + k * 1.7; c.move_to(6.3, y_); c.curve_to(4, y_ - 0.8, 2.4, y_ + 0.4, 1.8, y_ + 2); c.move_to(6.3, y_); c.curve_to(8.6, y_ - 0.8, 10.2, y_ + 0.4, 10.8, y_ + 2); c.stroke()
            ell(c, 7.6, 9.4, 2.2, 2.8); c.set_source_rgba(0.80, 0.86, 0.90, 0.3); c.fill(); ell(c, 3.6, 6.4, 1.3, 1.6); c.set_source_rgba(0.90, 0.94, 0.96, 0.5); c.fill()
        else:                                                                                                                                          # a forearm, both bones broken through
            c.set_line_width(1.4); c.move_to(4, 1.4); c.line_to(4.6, 7); c.move_to(5.4, 8); c.line_to(5, 14.4); c.stroke(); c.set_line_width(1.0); c.move_to(8, 1.4); c.line_to(8.2, 6.6); c.move_to(9, 7.6); c.line_to(8.6, 14.4); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.10); poly(c, [(0, 15.6), (5, 0), (7, 0), (2, 15.6)]); c.fill()
        c.restore()
    film(5.4, 4.6, 0.0, 0); film(20.4, 4.8, 0.34, 1)
    for x in (9, 14): rrect(c, x, 3, 2.2, 2.6, 0.4); roundy(c, 3, 5.6, (0.80, 0.82, 0.84))
    rrect(c, 21, 3.2, 2.2, 2.6, 0.4); roundy(c, 3.2, 5.8, (0.80, 0.82, 0.84))
    wear(c, rnd, W, 27, 27, rust=3, dirt=0.0)
