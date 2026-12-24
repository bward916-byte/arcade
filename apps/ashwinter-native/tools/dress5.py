# Round: the gym, the garage, the bar room and the gun shop. Pieces register themselves with dress.py's table. Run through dress.py.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress3 import bar  # noqa: F401

WOOD = (0.40, 0.27, 0.15)
STEEL = (0.56, 0.58, 0.60)


def ball(c, x, y, r, col):
    g = cairo.RadialGradient(x - r * 0.35, y - r * 0.4, r * 0.1, x, y, r); g.add_color_stop_rgb(0, *mul(col, 1.7)); g.add_color_stop_rgb(0.6, *col); g.add_color_stop_rgb(1, *mul(col, 0.35))
    c.arc(x, y, r, 0, TAU); c.set_source(g); c.fill()


def wheel(c, x, y, r, spokes=0, flat=0.0):
    # a tyre seen side on: the rubber, the tread catching light on top, a rim and hub
    c.save(); c.translate(x, y + flat * 0.5); c.scale(1, 1 - flat / (2 * r))
    g = cairo.RadialGradient(0, 0, r * 0.55, 0, 0, r); g.add_color_stop_rgb(0, 0.05, 0.05, 0.05); g.add_color_stop_rgb(0.75, 0.13, 0.13, 0.13); g.add_color_stop_rgb(1, 0.05, 0.05, 0.05)
    c.arc(0, 0, r, 0, TAU); c.set_source(g); c.fill()
    c.set_source_rgba(1, 1, 1, 0.16); c.set_line_width(r * 0.1); c.arc(0, 0, r * 0.93, TAU * 0.55, TAU * 0.8); c.stroke()
    ri = r * 0.6
    g = cairo.RadialGradient(-ri * 0.3, -ri * 0.3, ri * 0.1, 0, 0, ri); g.add_color_stop_rgb(0, 0.60, 0.61, 0.62); g.add_color_stop_rgb(1, 0.16, 0.16, 0.17)
    c.arc(0, 0, ri, 0, TAU); c.set_source(g); c.fill()
    if spokes:
        c.arc(0, 0, ri * 0.86, 0, TAU); c.set_source_rgb(0.04, 0.04, 0.04); c.fill()
        c.set_source_rgba(0.72, 0.73, 0.74, 0.8); c.set_line_width(0.3)
        for k in range(spokes): a = k * TAU / spokes; c.move_to(0, 0); c.line_to(math.cos(a) * ri * 0.86, math.sin(a) * ri * 0.86); c.stroke()
    ball(c, 0, 0, r * 0.16, (0.40, 0.40, 0.41))
    c.restore()


def box(c, rnd, x, y, w, h, col, slats=True):
    # a wooden packing box: boards with gaps, a batten down each end, nail heads
    c.rectangle(x, y, w, h); lin(c, x, y, x + w, y + h, [(0, mul(col, 1.3)), (0.5, col), (1, mul(col, 0.55))]); c.fill()
    if slats:
        n = max(2, int(h / 4.4))
        for k in range(1, n): c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(x, y + k * h / n - 0.2, w, 0.4); c.fill(); c.set_source_rgba(1, 1, 1, 0.12); c.rectangle(x, y + k * h / n + 0.2, w, 0.3); c.fill()
    for bx in (x, x + w - 2.2):
        c.rectangle(bx, y, 2.2, h); lin(c, bx, 0, bx + 2.2, 0, [(0, mul(col, 1.5)), (1, mul(col, 0.8))]); c.fill()
        for ny in (y + 1.4, y + h - 1.4): c.set_source_rgba(0.08, 0.07, 0.06, 0.9); c.arc(bx + 1.1, ny, 0.35, 0, TAU); c.fill()
    c.set_source_rgba(1, 1, 1, 0.2); c.rectangle(x, y, w, 0.4); c.fill(); c.set_source_rgba(0, 0, 0, 0.45); c.rectangle(x, y + h - 0.5, w, 0.5); c.fill()
    for _ in range(int(w)):   # grain
        gx = x + rnd.random() * w; gy0 = y + rnd.random() * h; c.set_source_rgba(0.1, 0.06, 0.03, 0.18); c.rectangle(gx, gy0, 1.5 + rnd.random() * 4, 0.25); c.fill()


@piece("pallet", 69, 52, 32, 48)
def pallet(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 34)
    pw = (0.46, 0.36, 0.22)
    for bx in (3, 30, 57): c.rectangle(bx, gy - 4.4, 7, 3.2); c.set_source_rgb(*mul(pw, 0.55)); c.fill()   # the pallet: three bearers, a deck board over and under
    c.rectangle(2, gy - 1.3, 63, 1.3); roundy(c, gy - 1.3, gy, pw); c.rectangle(2, gy - 6, 63, 1.7); roundy(c, gy - 6, gy - 4.3, mul(pw, 1.1))
    y0 = gy - 6
    box(c, rnd, 4, y0 - 13, 19, 13, (0.50, 0.36, 0.20)); box(c, rnd, 24, y0 - 13, 19, 13, (0.44, 0.31, 0.17)); box(c, rnd, 44, y0 - 13, 19, 13, (0.52, 0.38, 0.22))
    box(c, rnd, 9, y0 - 26, 19, 13, (0.46, 0.33, 0.19)); box(c, rnd, 29, y0 - 26, 19, 13, (0.52, 0.37, 0.20))
    c.save(); c.translate(52, y0 - 13); c.rotate(-0.16); box(c, rnd, 0, -13, 17, 13, (0.42, 0.30, 0.17)); c.restore()   # one sat on askew, its lid prised
    box(c, rnd, 20, y0 - 38, 18, 12, (0.48, 0.35, 0.20))
    c.set_source_rgba(0.06, 0.06, 0.06, 0.75); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(3.2)
    c.move_to(27.5, y0 - 5); c.show_text("FRAGILE"); c.new_path()
    c.set_font_size(2.6); c.move_to(12.5, y0 - 18.6); c.show_text("No. 14"); c.new_path()
    c.set_source_rgba(0.62, 0.12, 0.10, 0.8); c.move_to(34, y0 - 22); c.line_to(37, y0 - 17); c.line_to(31, y0 - 17); c.close_path(); c.fill()   # a red this-way-up arrow
    c.set_source_rgba(0.10, 0.10, 0.11, 0.9); c.set_line_width(0.7)   # a strap round the lot, snapped and hanging
    c.move_to(14, y0 - 26); c.line_to(14, y0); c.stroke(); c.move_to(50, y0 - 12); c.curve_to(53, y0 - 6, 56, y0 - 2, 62, gy - 0.4); c.stroke()
    for _ in range(10): c.set_source_rgba(0.78, 0.68, 0.42, 0.8); sx = 44 + rnd.random() * 22; c.move_to(sx, gy - 0.3 - rnd.random() * 1.4); c.rel_line_to(2 + rnd.random() * 2, (rnd.random() - 0.5) * 1.2); c.set_line_width(0.3); c.stroke()   # packing straw spilled
    wear(c, rnd, W, H, gy, rust=3, dirt=0.3, col=(0.16, 0.10, 0.05))


@piece("ammo", 48, 38, 24, 34)
def ammo(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 24)
    od = (0.30, 0.36, 0.22)

    def can(x, y, w, h, col, mark):
        rrect(c, x, y, w, h, 0.8); lin(c, x, y, x + w, y + h, [(0, mul(col, 1.35)), (0.5, col), (1, mul(col, 0.5))]); c.fill()
        c.rectangle(x - 0.4, y, w + 0.8, 2.2); roundy(c, y, y + 2.2, mul(col, 1.1))   # the lid's lip
        c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(x, y + 2.2, w, 0.4); c.fill()
        rrect(c, x + w - 3.4, y + 1.2, 2.2, 5.4, 0.5); roundx(c, x + w - 3.4, x + w - 1.2, STEEL)   # the latch
        bar(c, x + w * 0.3, y - 0.8, x + w * 0.7, y - 0.8, 0.9, (0.20, 0.21, 0.20))   # the folded handle
        c.set_source_rgba(0.90, 0.82, 0.30, 0.85); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(2.5)
        c.move_to(x + 2.2, y + h * 0.5 + 1); c.show_text(mark); c.new_path(); c.set_font_size(1.9); c.move_to(x + 2.2, y + h * 0.5 + 3.6); c.show_text("LOT 7-41"); c.new_path()

    can(4, gy - 12, 25, 12, od, "200 CTG"); can(22, gy - 13, 23, 13, mul(od, 0.85), "7.62 MM")
    can(9, gy - 25, 24, 13, mul(od, 1.1), "9 MM BALL")
    # the top can open: its lid up, belts of brass showing
    c.move_to(8.6, gy - 25); c.line_to(33.4, gy - 25); c.line_to(31, gy - 31); c.line_to(6, gy - 31); c.close_path(); lin(c, 0, gy - 31, 0, gy - 25, [(0, mul(od, 1.5)), (1, mul(od, 0.7))]); c.fill()
    c.rectangle(10.4, gy - 25.6, 21, 1.6); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    for k in range(13): x = 11 + k * 1.55; c.rectangle(x, gy - 27.6, 1.0, 2.6); roundx(c, x, x + 1.0, (0.78, 0.60, 0.22), hi=1.5)
    for k, (bx, by, a) in enumerate(((38, gy - 0.8, 0.1), (41.5, gy - 0.7, -0.5), (3, gy - 0.7, 1.2))):   # loose rounds on the floor
        c.save(); c.translate(bx, by); c.rotate(a); c.rectangle(-2, -0.55, 3.2, 1.1); roundy(c, -0.55, 0.55, (0.78, 0.60, 0.22)); c.move_to(1.2, -0.55); c.line_to(2.6, 0); c.line_to(1.2, 0.55); c.close_path(); c.set_source_rgb(0.50, 0.32, 0.20); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=7, dirt=0.3); scuffs(c, rnd, 4, gy - 25, 40, 24, 10, col=(0.70, 0.72, 0.66))


@piece("tyres", 43, 38, 21, 34)
def tyres(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 22)
    for k in range(4):   # a stack lying flat, each a little off the one below
        y = gy - 3.6 - k * 6.4; x = cx - 3 + (1.6, -1.2, 2.2, -0.4)[k]; rx = 14.5
        c.rectangle(x - rx, y - 3.4, rx * 2, 6.8); roundx(c, x - rx, x + rx, (0.13, 0.13, 0.135), hi=1.9, lo=0.3)
        ell(c, x - rx, y, 1.6, 3.4); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); ell(c, x + rx, y, 1.6, 3.4); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
        c.save(); c.rectangle(x - rx, y - 3.4, rx * 2, 6.8); c.clip()
        for t in range(24):   # tread blocks, closing up toward the sides
            a = -1.45 + t * 2.9 / 23; tx = x + math.sin(a) * rx; c.set_source_rgba(0, 0, 0, 0.55); c.set_line_width(0.45); c.move_to(tx, y - 3.4); c.line_to(tx + math.cos(a) * 0.9, y + 3.4); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.10); c.rectangle(x - rx, y - 3.4, rx * 2, 0.6); c.fill(); c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(x - rx, y + 2.6, rx * 2, 0.8); c.fill()
        c.restore()
    ty = gy - 3.6 - 3 * 6.4 - 3.4
    ell(c, cx - 3.4, ty, 14.5, 2.6); c.set_source_rgb(0.10, 0.10, 0.10); c.fill(); ell(c, cx - 3.4, ty, 8.4, 1.5); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()   # down the well of the top one
    c.save(); c.translate(cx + 15, gy - 7.2); wheel(c, 0, 0, 7.2, flat=0.8); c.restore()   # one more leant against the stack, on its rim
    wear(c, rnd, W, H, gy, rust=0, dirt=0.45)


@piece("weights", 71, 54, 28, 50)
def weights(c, rnd, W, H, cx, gy):
    contact(c, 30, gy, 30); iron = (0.17, 0.17, 0.18)
    for px in (5, 50): c.rectangle(px, gy - 40, 2.6, 40); roundx(c, px, px + 2.6, (0.24, 0.25, 0.27))   # the rack: two uprights, three sloped shelves
    for k, y in enumerate((gy - 36, gy - 22, gy - 8)):
        c.rectangle(3.6, y, 50.4, 2); roundy(c, y, y + 2, (0.30, 0.31, 0.33)); c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(5, y + 2, 48, 1.2); c.fill()
        n = (4, 3, 3)[k]; r = (2.6, 3.4, 4.2)[k]
        for j in range(n):   # dumbbells end on, the heavier ones lower down; one gone from the middle shelf
            if k == 1 and j == 1: continue
            x = 9 + j * (44.0 / n) + (0 if k else 1); gap = r * 1.5
            bar(c, x, y - r, x + gap * 2, y - r, 1.0, STEEL)
            for hx in (x, x + gap * 2):
                rrect(c, hx - r * 0.55, y - r * 2, r * 1.1, r * 2, 0.6); roundy(c, y - r * 2, y, iron, hi=2.2, lo=0.4)
                c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(hx - r * 0.55, y - r * 2 + 0.5, r * 1.1, 0.3); c.fill()
    # on the floor beside it: a kettlebell, a plate leant on the upright, the missing dumbbell
    ball(c, 61, gy - 4.2, 4.2, (0.16, 0.16, 0.17)); c.set_source_rgb(0.13, 0.13, 0.14); c.set_line_width(1.3); c.arc(61, gy - 8.6, 2.6, TAU * 0.5, TAU); c.stroke()
    c.set_source_rgba(0.86, 0.84, 0.30, 0.8); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(2.6); c.move_to(59.2, gy - 3.2); c.show_text("16"); c.new_path()
    c.save(); c.translate(49.6, gy - 6.6); c.scale(0.42, 1); ball(c, 0, 0, 6.6, (0.15, 0.15, 0.16)); c.arc(0, 0, 1.4, 0, TAU); c.set_source_rgb(0.02, 0.02, 0.02); c.fill(); c.restore()
    bar(c, 64, gy - 1.5, 69, gy - 1.5, 0.9, STEEL)
    for hx in (63.4, 69): rrect(c, hx - 1, gy - 3, 2, 3, 0.5); roundy(c, gy - 3, gy, iron, hi=2.2)
    c.set_source_rgba(0.86, 0.86, 0.84, 0.35)   # chalk dust
    for _ in range(26): c.arc(8 + rnd.random() * 44, gy - 0.4 + rnd.random() * 1.2, 0.3 + rnd.random() * 0.5, 0, TAU); c.fill()
    wear(c, rnd, W, H, gy, rust=6, dirt=0.3); scuffs(c, rnd, 4, gy - 40, 50, 40, 10)


@piece("punchbag", 29, 93, 17, 5)
def punchbag(c, rnd, W, H, cx, top):
    # hangs from the point given: a swivel, four chains to a ring, the bag, taped and split
    bx = cx - 2; c.set_source_rgb(0.30, 0.31, 0.32); c.set_line_width(1.1); c.move_to(bx, 0); c.line_to(bx, top + 3); c.stroke(); ball(c, bx, top + 3.6, 1.4, STEEL)
    for dx in (-8, -3, 3, 8):
        c.set_source_rgba(0.40, 0.41, 0.42, 1); c.set_line_width(0.55); c.set_dash([1.2, 0.7]); c.move_to(bx, top + 4.6); c.line_to(bx + dx, top + 20); c.stroke(); c.set_dash([])
    L, R, T, B = bx - 9.5, bx + 9.5, top + 19, 84
    leather = (0.42, 0.13, 0.10)
    c.move_to(L, T + 2); c.curve_to(L, T - 1, R, T - 1, R, T + 2); c.line_to(R, B - 5); c.curve_to(R, B + 1.6, L, B + 1.6, L, B - 5); c.close_path(); roundx(c, L, R, leather, hi=1.6, lo=0.3)
    c.save(); c.move_to(L, T + 2); c.curve_to(L, T - 1, R, T - 1, R, T + 2); c.line_to(R, B - 5); c.curve_to(R, B + 1.6, L, B + 1.6, L, B - 5); c.close_path(); c.clip()
    for y in (T + 3.4, B - 9):   # stitched bands top and bottom
        c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(L, y, 19, 0.5); c.fill(); c.set_source_rgba(0.86, 0.80, 0.66, 0.6); c.set_line_width(0.3); c.set_dash([0.9, 0.7]); c.move_to(L, y - 0.9); c.line_to(R, y - 0.9); c.stroke(); c.set_dash([])
    c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(bx + 3.6, T, 0.4, B - T); c.fill()   # the side seam
    for y in (48, 51.4, 55):   # silver tape wound round a split, grey stuffing still coming out below it
        c.save(); c.translate(bx, y); c.rotate(0.06 * (y - 51)); c.rectangle(-11, -1.5, 22, 3); lin(c, -9.5, 0, 9.5, 0, [(0, (0.36, 0.37, 0.38)), (0.3, (0.82, 0.83, 0.84)), (1, (0.22, 0.22, 0.23))]); c.fill(); c.restore()
    c.set_source_rgb(0.05, 0.02, 0.02); c.move_to(bx - 4, 57); c.line_to(bx - 2.4, 66); c.line_to(bx - 5, 62); c.close_path(); c.fill()
    for _ in range(8): ball(c, bx - 4.4 + rnd.random() * 2.2, 58 + rnd.random() * 7, 0.8 + rnd.random() * 0.5, (0.62, 0.62, 0.58))
    g = cairo.RadialGradient(bx - 2, 36, 1, bx - 2, 36, 9); g.add_color_stop_rgba(0, 0.16, 0.05, 0.04, 0.55); g.add_color_stop_rgba(1, 0.16, 0.05, 0.04, 0); c.set_source(g); c.paint()   # where it has been hit ten thousand times
    c.set_source_rgba(0.90, 0.86, 0.74, 0.7); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(3.4); c.move_to(bx - 7.4, 74); c.show_text("TITLE"); c.new_path()
    c.restore()
    ell(c, bx, T + 0.6, 9.5, 1.5); c.set_source_rgb(0.16, 0.06, 0.05); c.fill(); ball(c, bx - 1.6, 87.6, 1.2, (0.60, 0.60, 0.56)); ball(c, bx + 0.6, 89.6, 0.9, (0.56, 0.56, 0.52))   # two tufts fallen
    wear(c, rnd, W, H, 92, rust=0, dirt=0.0)


@piece("pooltable", 75, 49, 37, 44)
def pooltable(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 37); wood = (0.34, 0.19, 0.10)
    for lx in (8, 60):   # turned legs
        c.move_to(lx, gy - 17); c.line_to(lx + 7, gy - 17); c.curve_to(lx + 7, gy - 10, lx + 4.6, gy - 8, lx + 5, gy); c.line_to(lx + 2, gy); c.curve_to(lx + 2.4, gy - 8, lx, gy - 10, lx, gy - 17); c.close_path(); roundx(c, lx, lx + 7, wood, hi=1.7)
    c.rectangle(4, gy - 24, 67, 8); lin(c, 0, gy - 24, 0, gy - 16, [(0, mul(wood, 1.35)), (1, mul(wood, 0.55))]); c.fill()   # the apron, a coin slot plate in it
    rrect(c, 31, gy - 22.4, 13, 5, 0.6); lin(c, 31, 0, 44, 0, [(0, (0.72, 0.60, 0.26)), (1, (0.34, 0.26, 0.10))]); c.fill(); c.rectangle(35, gy - 20.4, 5, 0.6); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    for k in range(6): c.arc(8 + k * 4, gy - 19.6, 0.5, 0, TAU); c.set_source_rgba(0.80, 0.70, 0.36, 0.8); c.fill()
    # the top seen a little from above: rails round green baize, pockets at the near corners and middle
    c.move_to(2, gy - 24); c.line_to(73, gy - 24); c.line_to(68, gy - 33); c.line_to(7, gy - 33); c.close_path(); lin(c, 0, gy - 33, 0, gy - 24, [(0, mul(wood, 0.9)), (1, mul(wood, 1.6))]); c.fill()
    c.move_to(6.4, gy - 25.6); c.line_to(68.6, gy - 25.6); c.line_to(65, gy - 31.6); c.line_to(10, gy - 31.6); c.close_path(); lin(c, 10, gy - 32, 66, gy - 25, [(0, (0.10, 0.34, 0.20)), (0.5, (0.14, 0.44, 0.26)), (1, (0.07, 0.24, 0.14))]); c.fill()
    for px, py in ((6.6, gy - 25.4), (37.5, gy - 25.2), (68.4, gy - 25.4), (10.2, gy - 31.8), (37.5, gy - 31.9), (64.8, gy - 31.8)): ell(c, px, py, 1.9, 0.9); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
    c.set_source_rgba(0.03, 0.10, 0.06, 0.55); c.move_to(40, gy - 31); c.line_to(52, gy - 26.4); c.line_to(47, gy - 26.2); c.close_path(); c.fill()   # a tear in the cloth, slate showing
    c.set_source_rgba(0.40, 0.42, 0.44, 0.9); c.move_to(42.6, gy - 30); c.line_to(49.6, gy - 27); c.line_to(47.4, gy - 26.8); c.close_path(); c.fill()
    for bx, by, col in ((18, gy - 28.4, (0.90, 0.88, 0.80)), (24, gy - 29.6, (0.74, 0.14, 0.10)), (27.4, gy - 27.6, (0.86, 0.66, 0.12)), (56, gy - 29, (0.05, 0.05, 0.06)), (31, gy - 30.4, (0.12, 0.22, 0.56))):
        ell(c, bx + 0.5, by + 1.1, 1.5, 0.5); c.set_source_rgba(0, 0, 0, 0.4); c.fill(); ball(c, bx, by, 1.35, col)
    bar(c, 12, gy - 27, 58, gy - 34.4, 0.7, (0.70, 0.56, 0.32)); bar(c, 52, gy - 33.4, 58, gy - 34.4, 0.9, (0.12, 0.10, 0.10))   # a cue across the table, another snapped on the floor
    bar(c, 3, gy - 0.8, 22, gy - 1.6, 0.7, (0.66, 0.52, 0.30)); c.set_source_rgb(0.86, 0.78, 0.56); c.move_to(22, gy - 2); c.line_to(24, gy - 2.6); c.line_to(22.4, gy - 1.2); c.close_path(); c.fill()
    rrect(c, 44, gy - 1.6, 2.2, 1.6, 0.2); c.set_source_rgb(0.20, 0.36, 0.62); c.fill()   # a cube of chalk
    wear(c, rnd, W, H, gy, rust=4, dirt=0.3, col=(0.12, 0.07, 0.04)); scuffs(c, rnd, 4, gy - 24, 67, 8, 8, col=(0.70, 0.56, 0.40))


@piece("piano", 69, 70, 34, 65)
def piano(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 35); wood = (0.26, 0.14, 0.08)
    L, R, T = 5, 64, gy - 56
    c.rectangle(L, T, R - L, 56); lin(c, L, T, R, gy, [(0, mul(wood, 1.5)), (0.45, wood), (1, mul(wood, 0.5))]); c.fill()   # an upright: the case, a moulded top, panels above and below the keys
    c.rectangle(L - 1.6, T - 2.4, R - L + 3.2, 2.6); roundy(c, T - 2.4, T + 0.2, mul(wood, 1.3))
    for px, pw in ((L + 3, 16), (L + 21.5, 16), (L + 40, 16)):   # three upper panels, the middle one a fretwork with cloth behind
        c.rectangle(px, T + 4, pw, 17); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(px + 0.6, T + 4.6, pw - 1.2, 15.8); lin(c, px, T + 4, px + pw, T + 21, [(0, mul(wood, 1.25)), (1, mul(wood, 0.7))]); c.fill()
    c.rectangle(L + 22.6, T + 5.6, 13.8, 13.8); c.set_source_rgb(0.36, 0.12, 0.10); c.fill()
    c.set_source_rgb(*mul(wood, 1.2)); c.set_line_width(0.7)
    for k in range(5): c.move_to(L + 22.6 + k * 3.45, T + 5.6); c.line_to(L + 36.4 - k * 3.45, T + 19.4); c.stroke()
    c.rectangle(L + 22, T + 14, 15, 5.6); c.set_source_rgba(0.90, 0.88, 0.80, 0.95); c.fill()   # sheet music still on the stand
    c.set_source_rgba(0.1, 0.1, 0.1, 0.7)
    for k in range(4): c.rectangle(L + 23, T + 15 + k * 1.1, 13, 0.2); c.fill()
    for nx in (25.4, 28, 31.6, 34): c.arc(L + nx, T + 16 + (nx % 3) * 0.8, 0.4, 0, TAU); c.fill()
    for sx in (L + 9, R - 9): ball(c, sx, T + 12.4, 1.2, (0.72, 0.58, 0.24)); c.rectangle(sx - 0.4, T + 8, 0.8, 4.4); c.set_source_rgb(0.86, 0.84, 0.74); c.fill()   # brass candle sconces, a stub in each
    ky = gy - 30
    c.rectangle(L - 2.4, ky - 1.6, R - L + 4.8, 2); roundy(c, ky - 1.6, ky + 0.4, mul(wood, 1.35))   # the key shelf, lid folded back
    c.rectangle(L + 2, ky + 0.4, R - L - 4, 3.4); c.set_source_rgb(0.90, 0.88, 0.80); c.fill()
    gone = (7, 19, 20)
    for k in range(27):
        x = L + 2 + k * (R - L - 4) / 27.0; c.set_source_rgba(0, 0, 0, 0.55); c.rectangle(x, ky + 0.4, 0.25, 3.4); c.fill()
        if k in gone: c.set_source_rgb(0.05, 0.04, 0.03); c.rectangle(x + 0.25, ky + 0.4, 1.8, 3.4); c.fill()   # keys missing
        if k % 7 not in (2, 6) and k < 26: c.set_source_rgb(0.04, 0.04, 0.05); c.rectangle(x + 1.45, ky + 0.4, 1.2, 2.1); c.fill()
    c.rectangle(L - 2.4, ky + 3.8, R - L + 4.8, 2.6); roundy(c, ky + 3.8, ky + 6.4, mul(wood, 1.1))
    for ex in (L - 1.6, R - 2.4): c.rectangle(ex, ky + 6.4, 4, 23.6); roundx(c, ex, ex + 4, mul(wood, 1.1))   # the cheeks down to the floor
    c.rectangle(L + 6, ky + 9, R - L - 12, 16); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(L + 6.6, ky + 9.6, R - L - 13.2, 14.8); lin(c, L, ky + 9, R, ky + 25, [(0, mul(wood, 1.2)), (1, mul(wood, 0.6))]); c.fill()
    for k, px in enumerate((cx - 4, cx + 2)): rrect(c, px, gy - 2.6, 3.4, 1.6, 0.6); roundy(c, gy - 2.6, gy - 1, (0.74, 0.60, 0.26))   # the pedals
    c.rectangle(L + 2, T - 7, 9, 4.8); lin(c, 0, T - 7, 0, T - 2.2, [(0, (0.52, 0.14, 0.12)), (1, (0.24, 0.06, 0.05))]); c.fill(); c.rectangle(L + 2, T - 7, 1.2, 4.8); c.set_source_rgb(0.90, 0.86, 0.72); c.fill()   # a hymn book and a framed photograph on top
    c.rectangle(R - 16, T - 10.4, 7.6, 8.2); c.set_source_rgb(0.66, 0.54, 0.24); c.fill(); c.rectangle(R - 15, T - 9.4, 5.6, 6.2); lin(c, 0, T - 9.4, 0, T - 3.2, [(0, (0.60, 0.58, 0.52)), (1, (0.30, 0.29, 0.26))]); c.fill()
    ball(c, R - 12.2, T - 7.2, 1.1, (0.20, 0.18, 0.16)); c.rectangle(R - 13.6, T - 6.2, 2.8, 3); c.set_source_rgb(0.14, 0.13, 0.12); c.fill()
    c.save(); c.set_operator(cairo.OPERATOR_ATOP); c.set_source_rgba(0.86, 0.80, 0.66, 0.35); c.set_line_width(0.3)   # rings where glasses stood
    for rx_ in (L + 18, L + 30): ell(c, rx_, T - 1.2, 2, 0.5); c.stroke()
    c.restore()
    wear(c, rnd, W, H, gy, rust=3, dirt=0.3, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, T, R - L, 56, 14, col=(0.60, 0.44, 0.30), a=0.4)


@piece("motorbike", 88, 59, 43.8, 53)
def motorbike(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 42); r = 11.4; fx, rx_, ay = 70, 17, gy - 11.4
    red = (0.50, 0.12, 0.10)
    wheel(c, rx_, ay, r, spokes=18, flat=1.6); wheel(c, fx, ay, r, spokes=18)   # the back tyre is flat
    bar(c, rx_, ay, 38, ay - 1, 1.6, (0.16, 0.16, 0.17)); bar(c, rx_ + 2, ay - 1, 32, gy - 27, 1.0, STEEL)   # swing arm and shock
    bar(c, fx, ay, 59, gy - 36, 1.7, STEEL, hi=0.5); bar(c, fx - 2.6, ay - 1, 57, gy - 34, 1.2, mul(STEEL, 0.8))   # forks
    bar(c, 58, gy - 33, 44, gy - 15, 1.5, (0.14, 0.14, 0.15)); bar(c, 30, gy - 28, 58, gy - 33, 1.5, (0.14, 0.14, 0.15)); bar(c, 30, gy - 28, 36, gy - 12, 1.5, (0.14, 0.14, 0.15))   # the frame
    # the engine: finned cylinder, crankcase, a pipe running back
    rrect(c, 37, gy - 16.6, 15, 9.6, 2.4); lin(c, 37, gy - 17, 52, gy - 7, [(0, (0.62, 0.63, 0.64)), (1, (0.20, 0.20, 0.21))]); c.fill(); ball(c, 44.6, gy - 11.8, 3.1, (0.46, 0.47, 0.48))
    c.save(); c.translate(43, gy - 16.6); c.rotate(-0.2)
    for k in range(6): c.rectangle(-4.6, -1.6 - k * 1.5, 9.2, 0.9); lin(c, -4.6, 0, 4.6, 0, [(0, (0.70, 0.71, 0.72)), (1, (0.24, 0.24, 0.25))]); c.fill()
    c.restore()
    c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_line_width(2.4); c.set_source_rgb(0.20, 0.17, 0.14); c.move_to(49, gy - 20); c.curve_to(56, gy - 14, 50, gy - 7, 38, gy - 7.4); c.line_to(12, gy - 9); c.stroke()
    c.set_line_width(1.0); c.set_source_rgba(0.80, 0.62, 0.40, 0.6); c.move_to(48.6, gy - 20.6); c.curve_to(55.4, gy - 14.4, 49.6, gy - 8, 38, gy - 8.2); c.line_to(12, gy - 9.8); c.stroke()
    rrect(c, 6, gy - 11.6, 16, 3.6, 1.7); roundy(c, gy - 11.6, gy - 8, (0.44, 0.45, 0.46))   # the silencer
    # tank, seat, mudguards
    c.move_to(36, gy - 29); c.curve_to(38, gy - 38, 54, gy - 39, 58, gy - 32); c.curve_to(56, gy - 28, 40, gy - 27, 36, gy - 29); c.close_path(); lin(c, 0, gy - 39, 0, gy - 27, [(0, mul(red, 1.9)), (0.4, red), (1, mul(red, 0.4))]); c.fill()
    c.set_source_rgba(1, 1, 1, 0.3); c.set_line_width(0.7); c.move_to(40, gy - 34.4); c.curve_to(44, gy - 37, 50, gy - 37, 54, gy - 34.6); c.stroke(); ball(c, 47, gy - 37.4, 1.2, STEEL)
    c.move_to(15, gy - 28); c.curve_to(20, gy - 32, 32, gy - 31, 37, gy - 29); c.line_to(36, gy - 26.4); c.line_to(16, gy - 25.4); c.close_path(); lin(c, 0, gy - 32, 0, gy - 25, [(0, (0.26, 0.24, 0.22)), (1, (0.06, 0.06, 0.06))]); c.fill()
    c.set_source_rgba(0.80, 0.72, 0.50, 0.8); c.move_to(24, gy - 30.6); c.line_to(29, gy - 30.4); c.line_to(27, gy - 28.4); c.close_path(); c.fill()   # the seat split, foam showing
    for mx, a0, a1 in ((rx_, TAU * 0.52, TAU * 0.86), (fx, TAU * 0.56, TAU * 0.84)): c.set_source_rgb(*mul(red, 0.9)); c.set_line_width(1.6); c.arc(mx, ay, r + 1.8, a0, a1); c.stroke(); c.set_source_rgba(1, 1, 1, 0.22); c.set_line_width(0.4); c.arc(mx, ay, r + 2.4, a0, a1); c.stroke()
    # bars, a round lamp with a broken glass, a mirror
    bar(c, 59, gy - 36, 56, gy - 42, 1.1, STEEL); bar(c, 52, gy - 43, 60, gy - 41.6, 1.2, (0.10, 0.10, 0.10)); bar(c, 53, gy - 43, 51, gy - 48, 0.6, STEEL); ell(c, 50.6, gy - 49, 2.2, 1.5); c.set_source_rgb(0.50, 0.56, 0.60); c.fill()
    ball(c, 63.4, gy - 34.6, 3.3, (0.42, 0.43, 0.44)); ell(c, 65.2, gy - 34.6, 1.5, 2.7); c.set_source_rgb(0.06, 0.06, 0.06); c.fill(); c.set_source_rgba(0.90, 0.90, 0.80, 0.8); c.move_to(64.6, gy - 36.6); c.line_to(66, gy - 35); c.line_to(64.8, gy - 34); c.close_path(); c.fill()
    bar(c, 40, gy - 9, 34, gy - 0.6, 0.9, (0.10, 0.10, 0.10))   # on its side stand
    c.rectangle(11, gy - 22, 9, 6); lin(c, 0, gy - 22, 0, gy - 16, [(0, (0.86, 0.84, 0.74)), (1, (0.50, 0.49, 0.42))]); c.fill(); c.set_source_rgba(0.05, 0.05, 0.05, 0.8); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(3); c.move_to(11.6, gy - 17.6); c.show_text("KV 41"); c.new_path()
    ell(c, 44, gy - 0.4, 7, 0.9); c.set_source_rgba(0.02, 0.02, 0.02, 0.7); c.fill()   # oil under the engine
    wear(c, rnd, W, H, gy, rust=10, dirt=0.25)


@piece("fuelpump", 43, 93, 17, 88)
def fuelpump(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 19); cream = (0.80, 0.76, 0.64); red = (0.62, 0.14, 0.11)
    c.rectangle(cx - 13, gy - 3, 26, 3); roundy(c, gy - 3, gy, (0.34, 0.34, 0.33))   # a concrete island
    L, R, T = cx - 10.5, cx + 10.5, gy - 62
    rrect(c, L, T, 21, 59, 1.6); roundx(c, L, R, cream, hi=1.25, lo=0.42)
    c.save(); rrect(c, L, T, 21, 59, 1.6); c.clip()
    c.rectangle(L, gy - 30, 21, 5); roundx(c, L, R, red, hi=1.5); c.rectangle(L, gy - 10, 21, 7); roundx(c, L, R, mul(red, 0.9), hi=1.5)
    c.restore()
    rrect(c, L + 3, T + 4, 15, 20, 0.8); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); c.rectangle(L + 3.8, T + 4.8, 13.4, 18.4); c.set_source_rgb(0.84, 0.82, 0.72); c.fill()   # the dial: a clock face, the hand stopped, price rollers under it
    c.set_source_rgb(0.08, 0.08, 0.08); c.set_line_width(0.3)
    for k in range(12): a = k * TAU / 12; c.move_to(cx + math.cos(a) * 4.6, T + 11 + math.sin(a) * 4.6); c.line_to(cx + math.cos(a) * 5.6, T + 11 + math.sin(a) * 5.6); c.stroke()
    c.set_source_rgb(0.62, 0.10, 0.08); c.set_line_width(0.6); c.move_to(cx, T + 11); c.line_to(cx + 3.4, T + 7.6); c.stroke(); ball(c, cx, T + 11, 0.7, (0.10, 0.10, 0.10))
    for k in range(4): c.rectangle(L + 5 + k * 2.9, T + 18.4, 2.4, 3.4); c.set_source_rgb(0.06, 0.06, 0.06); c.fill(); c.set_source_rgb(0.90, 0.88, 0.78); c.select_font_face("sans"); c.set_font_size(2.8); c.move_to(L + 5.4 + k * 2.9, T + 21.2); c.show_text("0047"[k]); c.new_path()
    c.set_source_rgba(1, 1, 1, 0.22); c.move_to(L + 4, T + 23); c.line_to(L + 9, T + 5); c.line_to(L + 11.4, T + 5); c.line_to(L + 6.4, T + 23); c.close_path(); c.fill()
    c.rectangle(cx - 1.2, T - 8, 2.4, 8); roundx(c, cx - 1.2, cx + 1.2, STEEL)   # a lit globe on a stalk, long dark, a crack through it
    g = cairo.RadialGradient(cx - 2.6, T - 17, 1, cx, T - 14.6, 8.4); g.add_color_stop_rgb(0, 0.96, 0.94, 0.86); g.add_color_stop_rgb(0.7, 0.74, 0.72, 0.62); g.add_color_stop_rgb(1, 0.34, 0.33, 0.28); c.arc(cx, T - 14.6, 8.2, 0, TAU); c.set_source(g); c.fill()
    c.set_source_rgba(0.62, 0.14, 0.11, 0.85); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(4.4); c.move_to(cx - 5.9, T - 13); c.show_text("FUEL"); c.new_path()
    c.set_source_rgba(0.05, 0.05, 0.05, 0.7); c.set_line_width(0.3); c.move_to(cx + 2, T - 22.4); c.line_to(cx + 3.6, T - 17); c.line_to(cx + 2.4, T - 13); c.line_to(cx + 5, T - 8.6); c.stroke()
    # the hose out of the side, looping down and back up to the nozzle in its holster
    c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(2.0); c.move_to(R, gy - 16); c.curve_to(R + 14, gy - 10, R + 13, gy + 2, R + 9, gy - 26); c.line_to(R + 6.6, gy - 46); c.stroke()
    c.set_source_rgba(1, 1, 1, 0.14); c.set_line_width(0.5); c.move_to(R + 0.4, gy - 16.8); c.curve_to(R + 13.4, gy - 11, R + 12.4, gy + 1, R + 8.4, gy - 26); c.stroke()
    rrect(c, R - 0.6, gy - 50, 4.6, 9, 0.8); roundx(c, R - 0.6, R + 4, (0.30, 0.31, 0.32)); bar(c, R + 6.6, gy - 45, R + 5.4, gy - 51, 2.2, STEEL); bar(c, R + 5.4, gy - 51, R + 1.6, gy - 54, 1.5, STEEL); bar(c, R + 5.8, gy - 47.6, R + 8.6, gy - 50.6, 0.6, (0.12, 0.12, 0.12))
    c.rectangle(L + 3, gy - 22, 15, 9); c.set_source_rgba(0.92, 0.90, 0.80, 0.95); c.fill(); c.set_source_rgba(0.08, 0.08, 0.08, 0.9); c.set_font_size(3.6); c.move_to(L + 5, gy - 17.8); c.show_text("NONE"); c.new_path(); c.set_font_size(2.5); c.move_to(L + 5.4, gy - 14.6); c.show_text("dont ask"); c.new_path()   # a hand-lettered card taped on
    ell(c, cx + 16, gy - 0.5, 6, 0.8); c.set_source_rgba(0.02, 0.02, 0.03, 0.6); c.fill()
    wear(c, rnd, W, H, gy, rust=14, dirt=0.3); scuffs(c, rnd, L, T, 21, 59, 10, col=(0.30, 0.26, 0.20))


@piece("payphone", 34, 92, 13, 90)
def payphone(c, rnd, W, H, cx, gy):
    # fixed to the wall: a steel hood, the set inside it, the handset off and hanging on its armoured cord
    blue = (0.16, 0.26, 0.42)
    c.set_source_rgba(0, 0, 0, 0.3); rrect(c, 1.6, 6, 25, 44, 2); c.fill()
    rrect(c, 0.6, 4, 25, 44, 2.2); lin(c, 0.6, 4, 25.6, 48, [(0, (0.70, 0.71, 0.72)), (0.5, (0.50, 0.51, 0.52)), (1, (0.24, 0.24, 0.25))]); c.fill()
    rrect(c, 2.6, 6, 21, 40, 1.4); lin(c, 0, 6, 0, 46, [(0, (0.06, 0.06, 0.07)), (1, (0.16, 0.16, 0.17))]); c.fill()
    rrect(c, 4.6, 9, 17, 34, 1); lin(c, 4.6, 9, 21.6, 43, [(0, mul(blue, 1.5)), (0.5, blue), (1, mul(blue, 0.55))]); c.fill()
    c.rectangle(6.6, 11, 13, 5); c.set_source_rgb(0.03, 0.05, 0.04); c.fill(); c.set_source_rgba(0.5, 0.7, 0.6, 0.14); c.rectangle(6.6, 11, 13, 1.2); c.fill()   # a dead display, the coin slot, a card of numbers
    rrect(c, 17, 18, 3, 1, 0.3); c.set_source_rgb(0.02, 0.02, 0.02); c.fill(); c.rectangle(15.6, 20, 5, 0.5); c.set_source_rgb(0.74, 0.60, 0.24); c.fill()
    for j in range(4):
        for i in range(3):
            x, y = 7 + i * 2.9, 18.4 + j * 3.0; rrect(c, x, y, 2.3, 2.3, 0.4); lin(c, x, y, x + 2.3, y + 2.3, [(0, (0.86, 0.86, 0.84)), (1, (0.42, 0.42, 0.42))]); c.fill()
    rrect(c, 7.3, 21.4 + 3.0, 1.7, 1.7, 0.3); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()   # one button gone
    rrect(c, 7, 32, 12, 9, 0.6); c.set_source_rgb(0.86, 0.72, 0.20); c.fill(); c.set_source_rgba(0.06, 0.06, 0.06, 0.85); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(2.6); c.move_to(8, 35.4); c.show_text("NO LINE"); c.new_path()
    for k in range(3): c.rectangle(8, 37 + k * 1.2, 10 - k * 2, 0.3); c.fill()
    rrect(c, 9, 43.6, 8, 2.6, 0.5); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()   # the coin return, forced
    c.set_source_rgba(0.80, 0.80, 0.80, 0.6); c.set_line_width(0.3); c.move_to(9, 43.6); c.line_to(7.6, 42); c.stroke(); c.move_to(17, 43.6); c.line_to(18.6, 42.4); c.stroke()
    bar(c, 4.2, 14, 4.2, 22, 1.6, (0.10, 0.10, 0.10)); rrect(c, 2.8, 12, 3, 3, 0.8); c.set_source_rgb(0.08, 0.08, 0.08); c.fill()   # the empty cradle
    # the cord, in armour coils, down to the handset swinging near the floor
    pts = []
    for k in range(60): t = k / 59.0; pts.append((6 + t * 20 + math.sin(t * 9) * 1.2 - t * t * 4, 46 + t * 30))
    c.set_source_rgb(0.32, 0.33, 0.34); c.set_line_width(1.3); c.move_to(*pts[0])
    for p in pts[1:]: c.line_to(*p)
    c.stroke(); c.set_source_rgba(1, 1, 1, 0.35); c.set_line_width(0.3)
    for p in pts[::2]: c.move_to(p[0] - 0.6, p[1] - 0.3); c.line_to(p[0] + 0.6, p[1] + 0.3); c.stroke()
    hx, hy = pts[-1]
    c.save(); c.translate(hx, hy + 6); c.rotate(0.25)
    rrect(c, -1.6, -6, 3.2, 12, 1.4); roundx(c, -1.6, 1.6, (0.10, 0.10, 0.11), hi=2.4); rrect(c, -2.6, -7, 5.2, 3.6, 1.4); roundx(c, -2.6, 2.6, (0.10, 0.10, 0.11), hi=2.4); rrect(c, -2.6, 3.6, 5.2, 3.6, 1.4); roundx(c, -2.6, 2.6, (0.10, 0.10, 0.11), hi=2.4)
    c.restore()
    c.save(); c.set_operator(cairo.OPERATOR_ATOP); c.set_source_rgba(0.80, 0.80, 0.76, 0.5); c.set_line_width(0.35)   # a name scratched in the hood
    c.move_to(2, 49); c.rel_line_to(1.2, -2.4); c.rel_line_to(1.2, 2.4); c.stroke()
    c.restore()
    wear(c, rnd, W, 50, 50, rust=8, dirt=0.0); scuffs(c, rnd, 1, 5, 24, 42, 12)


@piece("mannequin", 34, 97, 17, 92)
def mannequin(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 13); skin = (0.80, 0.74, 0.64)
    ell(c, cx, gy - 1, 9.6, 1.5); c.set_source_rgb(0.12, 0.12, 0.13); c.fill(); c.rectangle(cx - 9.6, gy - 2.4, 19.2, 1.4); roundx(c, cx - 9.6, cx + 9.6, (0.34, 0.35, 0.36)); ell(c, cx, gy - 2.4, 9.6, 1.5); c.set_source_rgb(0.42, 0.43, 0.44); c.fill()   # a round steel foot and pole
    c.rectangle(cx - 0.9, gy - 44, 1.8, 42); roundx(c, cx - 0.9, cx + 0.9, STEEL, hi=1.6)

    def torso():
        c.move_to(cx - 4, gy - 80); c.curve_to(cx - 12, gy - 79, cx - 13, gy - 74, cx - 11.4, gy - 68); c.curve_to(cx - 9, gy - 60, cx - 8, gy - 56, cx - 9.6, gy - 46)
        c.curve_to(cx - 6, gy - 42.6, cx + 6, gy - 42.6, cx + 9.6, gy - 46); c.curve_to(cx + 8, gy - 56, cx + 9, gy - 60, cx + 11.4, gy - 68); c.curve_to(cx + 13, gy - 74, cx + 12, gy - 79, cx + 4, gy - 80); c.close_path()
    torso(); roundx(c, cx - 13, cx + 13, skin, hi=1.25, lo=0.42)
    c.rectangle(cx - 2.4, gy - 84.4, 4.8, 5.4); roundx(c, cx - 2.4, cx + 2.4, skin, hi=1.25, lo=0.45)   # neck and a blank egg of a head
    c.save(); c.translate(cx, gy - 87.4); c.scale(0.8, 1); ball(c, 0, 0, 4.4, mul(skin, 0.95)); c.restore()
    for s_ in (-1, 1): ell(c, cx + s_ * 11.8, gy - 74.6, 1.9, 2.6); c.set_source_rgb(*mul(skin, 0.55)); c.fill(); ell(c, cx + s_ * 11.8, gy - 74.6, 1.1, 1.7); c.set_source_rgb(0.20, 0.20, 0.20); c.fill()   # arm sockets: the arms are gone
    c.save(); torso(); c.clip()
    c.set_source_rgba(0, 0, 0, 0.5); c.set_line_width(0.3); c.move_to(cx - 9, gy - 55.4); c.curve_to(cx - 3, gy - 53.6, cx + 3, gy - 53.6, cx + 9, gy - 55.4); c.stroke()   # the waist joint
    c.set_source_rgba(0.06, 0.05, 0.04, 0.75); c.set_line_width(0.35); c.move_to(cx - 6, gy - 78); c.line_to(cx - 3.4, gy - 70); c.line_to(cx - 5, gy - 66); c.line_to(cx - 2, gy - 61); c.stroke()   # a crack down the chest
    # a dress still pinned to it, one strap, the hem torn
    c.move_to(cx - 4.4, gy - 80); c.line_to(cx - 1.6, gy - 80); c.line_to(cx + 2, gy - 70); c.line_to(cx + 12, gy - 69); c.line_to(cx + 10, gy - 44); c.line_to(cx - 10, gy - 44); c.line_to(cx - 12, gy - 69); c.close_path()
    lin(c, cx - 12, 0, cx + 12, 0, [(0, (0.20, 0.26, 0.16)), (0.3, (0.38, 0.46, 0.28)), (1, (0.12, 0.16, 0.10))]); c.fill()
    c.restore()
    c.move_to(cx - 10.4, gy - 46); c.line_to(cx + 10.4, gy - 46); c.line_to(cx + 13, gy - 34); c.line_to(cx + 9, gy - 36); c.line_to(cx + 7, gy - 30); c.line_to(cx + 3, gy - 35); c.line_to(cx, gy - 31.6); c.line_to(cx - 4, gy - 36); c.line_to(cx - 8, gy - 32); c.line_to(cx - 13, gy - 35); c.close_path()
    lin(c, cx - 13, 0, cx + 13, 0, [(0, (0.18, 0.24, 0.14)), (0.3, (0.36, 0.44, 0.26)), (1, (0.11, 0.15, 0.09))]); c.fill()
    for fx in (-7, -2.4, 3, 8): c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.5); c.move_to(cx + fx, gy - 46); c.line_to(cx + fx * 1.2, gy - 34); c.stroke()   # folds
    c.rectangle(cx + 0.6, gy - 60, 7.6, 4); c.set_source_rgb(0.92, 0.90, 0.80); c.fill(); c.set_source_rgb(0.62, 0.12, 0.10); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(2.6); c.move_to(cx + 1.2, gy - 57); c.show_text("SALE"); c.new_path()   # the price ticket
    c.save(); c.translate(cx + 8, gy - 2.4); c.rotate(-0.25); rrect(c, -7, -1.4, 14, 2.8, 1.3); roundy(c, -1.5, 1.5, skin, hi=1.2, lo=0.45); c.restore(); ball(c, cx + 1.4, gy - 1.0, 1.5, mul(skin, 0.9))   # an arm on the floor
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3); scuffs(c, rnd, cx - 12, gy - 94, 24, 50, 8, col=(0.30, 0.26, 0.22), a=0.45)


@piece("guncase", 54, 101, 27, 96)
def guncase(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 28); wood = (0.30, 0.18, 0.10)
    L, R, T = 3, 51, gy - 93
    c.rectangle(L, T, 48, 93); lin(c, L, T, R, gy, [(0, mul(wood, 1.5)), (0.5, wood), (1, mul(wood, 0.5))]); c.fill()
    c.rectangle(L - 1.4, T - 2, 50.8, 3); roundy(c, T - 2, T + 1, mul(wood, 1.4)); c.rectangle(L - 1, gy - 3, 50, 3); roundy(c, gy - 3, gy, mul(wood, 0.9))
    c.rectangle(L + 4, T + 5, 40, 62); lin(c, 0, T + 5, 0, T + 67, [(0, (0.10, 0.16, 0.12)), (1, (0.04, 0.07, 0.05))]); c.fill()   # green baize back, a notched rack across it
    c.rectangle(L + 4, T + 26, 40, 2.4); roundy(c, T + 26, T + 28.4, mul(wood, 1.2)); c.rectangle(L + 4, T + 63, 40, 4); roundy(c, T + 63, T + 67, mul(wood, 1.1))
    for k, gx in enumerate((L + 10, L + 18, L + 26, L + 34)):
        if k == 2:   # one place empty: only the notch and the dark shape where it hung
            c.rectangle(gx - 1, T + 10, 2, 52); c.set_source_rgba(0, 0, 0, 0.3); c.fill(); continue
        c.rectangle(gx - 0.55, T + 8, 1.1, 30); roundx(c, gx - 0.55, gx + 0.55, (0.36, 0.38, 0.41), hi=2.2)   # barrel
        if k == 0: c.rectangle(gx + 0.5, T + 8, 1.1, 30); roundx(c, gx + 0.5, gx + 1.6, (0.36, 0.38, 0.41), hi=2.2)   # a double
        c.rectangle(gx - 1.2, T + 38, 2.6, 7); roundx(c, gx - 1.2, gx + 1.4, (0.30, 0.31, 0.34), hi=2.0)   # action, trigger guard
        c.set_source_rgb(0.12, 0.12, 0.13); c.set_line_width(0.4); c.arc(gx + 1.8, T + 44.4, 1.3, -TAU / 4, TAU / 4); c.stroke()
        st = ((0.42, 0.24, 0.12), (0.34, 0.18, 0.09), wood, (0.46, 0.30, 0.16))[k]
        c.move_to(gx - 1.2, T + 45); c.line_to(gx + 1.4, T + 45); c.line_to(gx + 3.2, T + 63); c.line_to(gx - 2.2, T + 63); c.close_path(); roundx(c, gx - 2.2, gx + 3.2, st, hi=1.6)   # the stock
    # the doors: glass in thin frames, the left pane starred where it was smashed, the right door standing open a little
    c.set_source_rgba(0.60, 0.72, 0.76, 0.10); c.rectangle(L + 4, T + 5, 40, 62); c.fill()
    c.set_source_rgba(0.86, 0.92, 0.94, 0.16); c.move_to(L + 26, T + 67); c.line_to(L + 38, T + 5); c.line_to(L + 43, T + 5); c.line_to(L + 31, T + 67); c.close_path(); c.fill()
    c.set_source_rgba(0.90, 0.94, 0.95, 0.75); c.set_line_width(0.3); sx, sy = L + 13, T + 40
    for k in range(9): a = k * 0.7 + 0.2; ln = 7 + (k * 5 % 9); c.move_to(sx, sy); c.line_to(sx + math.cos(a) * ln, sy + math.sin(a) * ln * 1.4); c.stroke()
    c.arc(sx, sy, 2.2, 0, TAU); c.set_source_rgb(0.02, 0.03, 0.02); c.fill()
    for fx in (L + 2.4, L + 22.6, L + 44): c.rectangle(fx, T + 3.4, 1.8, 65); roundx(c, fx, fx + 1.8, mul(wood, 1.3))
    for fy in (T + 3.4, T + 67): c.rectangle(L + 2.4, fy, 43.4, 1.8); roundy(c, fy, fy + 1.8, mul(wood, 1.3))
    ball(c, L + 21.6, T + 38, 0.9, (0.74, 0.60, 0.26)); c.rectangle(L + 24.6, T + 36, 1.4, 3); c.set_source_rgb(0.74, 0.60, 0.26); c.fill()
    for k, dy in enumerate((T + 71, T + 82)):   # two drawers under, the lower pulled out with a box of shells in it
        pull = 3.0 if k else 0
        c.rectangle(L + 4, dy + pull * 0.3, 40, 9); c.set_source_rgba(0, 0, 0, 0.55); c.fill(); c.rectangle(L + 4.6 - pull * 0.3, dy + 0.6 + pull, 38.8 + pull * 0.6, 7.8); lin(c, L, dy, R, dy + 9, [(0, mul(wood, 1.4)), (1, mul(wood, 0.7))]); c.fill()
        for hx in (L + 13, L + 35): ball(c, hx, dy + 4.6 + pull, 1.0, (0.74, 0.60, 0.26))
    c.rectangle(L + 19, T + 80.4, 9, 4.4); lin(c, 0, T + 80, 0, T + 85, [(0, (0.70, 0.20, 0.14)), (1, (0.36, 0.09, 0.07))]); c.fill()
    for k in range(4): ball(c, L + 20.4 + k * 2.1, T + 80.6, 0.8, (0.78, 0.60, 0.22))
    c.set_source_rgba(0.80, 0.90, 0.92, 0.7)   # glass on the floor
    for _ in range(12): gx = L + rnd.random() * 26; c.move_to(gx, gy - 0.2); c.rel_line_to(0.8 + rnd.random(), -0.5 - rnd.random() * 0.6); c.rel_line_to(0.6, 0.6); c.close_path(); c.fill()
    wear(c, rnd, W, H, gy, rust=3, dirt=0.3, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, T, 48, 93, 12, col=(0.62, 0.46, 0.30), a=0.4)


# ---------------------------------------------------------------- the arcade, the pet shop and the barber's

@piece("crate", 54, 42, 27, 37)
def crate(c, rnd, W, H, cx, gy):
    # a wire dog crate, its door hanging open, a blanket and a bowl inside
    contact(c, cx, gy, 27); L, R, T = 4, 50, gy - 31
    c.rectangle(L, T, R - L, 31); c.set_source_rgba(0.03, 0.03, 0.04, 0.45); c.fill()
    c.rectangle(L + 1, gy - 2.2, R - L - 2, 2.2); roundy(c, gy - 2.2, gy, (0.16, 0.17, 0.18))   # the plastic tray
    c.move_to(L + 5, gy - 2); c.curve_to(L + 8, gy - 8, L + 20, gy - 9, L + 27, gy - 5); c.curve_to(L + 30, gy - 3.4, L + 31, gy - 2.4, L + 32, gy - 2); c.close_path(); lin(c, 0, gy - 9, 0, gy - 2, [(0, (0.48, 0.30, 0.22)), (1, (0.20, 0.12, 0.09))]); c.fill()
    c.set_source_rgba(0.86, 0.78, 0.60, 0.5); c.set_line_width(0.4)
    for k in range(4): c.move_to(L + 8 + k * 5, gy - 7.6 + k * 0.4); c.line_to(L + 10 + k * 5, gy - 2.4); c.stroke()
    c.rectangle(R - 13, gy - 4.4, 8, 2.4); roundx(c, R - 13, R - 5, STEEL); ell(c, R - 9, gy - 4.4, 4, 0.8); c.set_source_rgb(0.10, 0.10, 0.10); c.fill()
    for k in range(13):   # the bars, each catching light on its left
        x = L + k * (R - L) / 12.0; c.rectangle(x - 0.45, T, 0.9, 31); roundx(c, x - 0.45, x + 0.45, (0.50, 0.52, 0.54), hi=1.7)
    for y in (T, T + 15, gy - 2.6): c.rectangle(L - 0.5, y, R - L + 1, 1.1); roundy(c, y, y + 1.1, (0.56, 0.58, 0.60))
    c.rectangle(L - 0.6, T - 1, R - L + 1.2, 1.4); roundy(c, T - 1, T + 0.4, (0.60, 0.62, 0.64))
    c.save(); c.translate(R, T + 2); c.transform(cairo.Matrix(0.42, 0.10, 0, 1, 0, 0))   # the door swung out toward us
    for k in range(6): c.rectangle(k * 3.4 - 0.4, 0, 0.8, 27); roundx(c, k * 3.4 - 0.4, k * 3.4 + 0.4, (0.60, 0.62, 0.64), hi=1.6)
    for y in (0, 13, 26): c.rectangle(-0.4, y, 17.6, 1); c.set_source_rgb(0.58, 0.60, 0.62); c.fill()
    c.restore()
    bar(c, 12, T - 1.4, 24, T - 1.4, 1.2, (0.12, 0.12, 0.13))   # a carry handle; a lead trailing out across the floor
    c.set_source_rgb(0.56, 0.14, 0.12); c.set_line_width(0.8); c.move_to(L + 20, gy - 3); c.curve_to(L + 10, gy + 1, L + 2, gy - 3, L - 3, gy - 0.6); c.stroke()
    wear(c, rnd, W, H, gy, rust=5, dirt=0.25)


@piece("pram", 52, 60, 22, 56)
def pram(c, rnd, W, H, cx, gy):
    contact(c, cx + 2, gy, 22); navy = (0.14, 0.20, 0.32)
    bar(c, 10, gy - 7, 34, gy - 7, 1.0, STEEL); bar(c, 12, gy - 7, 15, gy - 22, 0.9, STEEL); bar(c, 32, gy - 7, 29, gy - 22, 0.9, STEEL)   # the sprung chassis
    c.set_source_rgb(0.50, 0.52, 0.54); c.set_line_width(0.7); c.arc(22, gy - 14, 9, 0.3, TAU / 2 - 0.3); c.stroke()
    wheel(c, 10, gy - 7, 7, spokes=14); wheel(c, 34, gy - 7, 7, spokes=14)
    def tub(): c.move_to(5, gy - 34); c.line_to(39, gy - 34); c.curve_to(39, gy - 22, 34, gy - 18, 28, gy - 18); c.line_to(15, gy - 18); c.curve_to(9, gy - 18, 5, gy - 24, 5, gy - 34); c.close_path()
    tub(); lin(c, 5, gy - 36, 39, gy - 16, [(0, mul(navy, 1.7)), (0.4, navy), (1, mul(navy, 0.4))]); c.fill()
    c.set_source_rgba(0.80, 0.82, 0.84, 0.6); c.set_line_width(0.4); c.move_to(7, gy - 30); c.curve_to(10, gy - 21, 14, gy - 20, 28, gy - 20); c.stroke()   # a chrome line along the body
    # the hood, raised, in ribs
    c.move_to(5, gy - 34); c.curve_to(3, gy - 50, 14, gy - 54, 24, gy - 50); c.line_to(22, gy - 34); c.close_path(); lin(c, 3, gy - 54, 24, gy - 34, [(0, mul(navy, 1.9)), (0.5, mul(navy, 1.1)), (1, mul(navy, 0.5))]); c.fill()
    c.set_source_rgba(0, 0, 0, 0.4); c.set_line_width(0.4)
    for tx in (9, 14, 19): c.move_to(21, gy - 34); c.curve_to(tx + 6, gy - 42, tx + 2, gy - 48, tx, gy - 51 + (tx - 9) * 0.1); c.stroke()
    c.move_to(22, gy - 34); c.line_to(39, gy - 34); c.line_to(37, gy - 37.4); c.curve_to(32, gy - 39, 26, gy - 38.4, 23, gy - 36.4); c.close_path(); lin(c, 0, gy - 39, 0, gy - 34, [(0, (0.92, 0.90, 0.84)), (1, (0.56, 0.54, 0.48))]); c.fill()   # a blanket, tucked; a toy rabbit's ear over the side
    c.set_source_rgba(0.62, 0.20, 0.18, 0.7); c.set_line_width(0.4)
    for k in range(4): c.move_to(25 + k * 3.4, gy - 37.6); c.line_to(25.6 + k * 3.4, gy - 34.2); c.stroke()
    c.save(); c.translate(34.6, gy - 37); c.rotate(0.5); rrect(c, -1, -5.4, 2, 6, 1); roundx(c, -1, 1, (0.74, 0.66, 0.54)); c.restore()
    bar(c, 38, gy - 33, 47, gy - 46, 1.0, STEEL); bar(c, 45, gy - 47.4, 49.4, gy - 44.4, 1.6, (0.90, 0.88, 0.80))   # the push handle
    wear(c, rnd, W, H, gy, rust=7, dirt=0.3); scuffs(c, rnd, 5, gy - 52, 34, 34, 6)


def screen(c, x, y, w, h, cracked=True):
    # a dead tube: dark glass bulging a little, room light in one corner, a crack
    rrect(c, x, y, w, h, 1.2); g = cairo.RadialGradient(x + w * 0.4, y + h * 0.4, 1, x + w * 0.5, y + h * 0.5, max(w, h) * 0.7); g.add_color_stop_rgb(0, 0.10, 0.13, 0.13); g.add_color_stop_rgb(1, 0.02, 0.03, 0.03); c.set_source(g); c.fill()
    c.set_source_rgba(0.80, 0.90, 0.90, 0.14); c.move_to(x + 1, y + h * 0.5); c.line_to(x + w * 0.5, y + 1); c.line_to(x + w * 0.7, y + 1); c.line_to(x + 1, y + h * 0.8); c.close_path(); c.fill()
    if cracked:
        c.set_source_rgba(0.86, 0.92, 0.92, 0.6); c.set_line_width(0.3); sx, sy = x + w * 0.66, y + h * 0.6
        for k in range(7): a = k * 0.9 + 0.3; c.move_to(sx, sy); c.line_to(sx + math.cos(a) * w * 0.3, sy + math.sin(a) * h * 0.3); c.stroke()


@piece("arcadecab", 31, 90, 15, 86)
def arcadecab(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 16); side = (0.24, 0.13, 0.32)
    L, R, T = 3, 27, gy - 80
    c.move_to(L, gy); c.line_to(L, T); c.line_to(R - 1, T); c.line_to(R, T + 14); c.line_to(R - 3, T + 16); c.line_to(R - 3, gy - 42); c.line_to(R, gy - 40); c.line_to(R, gy); c.close_path(); lin(c, L, T, R, gy, [(0, mul(side, 1.6)), (0.5, side), (1, mul(side, 0.45))]); c.fill()
    c.save(); c.move_to(L, gy); c.line_to(L, T); c.line_to(R - 1, T); c.line_to(R, T + 14); c.line_to(R - 3, T + 16); c.line_to(R - 3, gy - 42); c.line_to(R, gy - 40); c.line_to(R, gy); c.close_path(); c.clip()
    c.set_source_rgba(0.92, 0.56, 0.14, 0.75); c.set_line_width(2.2); c.move_to(L - 2, gy - 6); c.line_to(R + 2, gy - 30); c.stroke(); c.set_source_rgba(0.20, 0.66, 0.70, 0.7); c.set_line_width(1.2); c.move_to(L - 2, gy - 2); c.line_to(R + 2, gy - 26); c.stroke()   # side art: two racing stripes
    c.restore()
    rrect(c, L + 1.6, T + 1.6, 20.6, 9.4, 0.8); lin(c, 0, T + 1.6, 0, T + 11, [(0, (0.92, 0.80, 0.30)), (1, (0.60, 0.40, 0.12))]); c.fill()   # the marquee, unlit
    c.set_source_rgba(0.40, 0.08, 0.10, 0.9); c.select_font_face("sans", cairo.FONT_SLANT_ITALIC, cairo.FONT_WEIGHT_BOLD); c.set_font_size(5); c.move_to(L + 3, T + 8.4); c.show_text("NOVA"); c.new_path()
    c.rectangle(L + 1.6, T + 13, 20.6, 22); c.set_source_rgb(0.04, 0.04, 0.05); c.fill(); screen(c, L + 3.4, T + 14.6, 17, 18.6)
    c.move_to(L + 0.6, gy - 42); c.line_to(R - 3, gy - 42); c.line_to(R - 0.4, gy - 37); c.line_to(L + 0.6, gy - 37); c.close_path(); lin(c, 0, gy - 42, 0, gy - 37, [(0, (0.40, 0.41, 0.43)), (1, (0.14, 0.14, 0.15))]); c.fill()   # the control deck: a stick and three buttons
    bar(c, L + 6, gy - 40, L + 5, gy - 45, 0.8, STEEL); ball(c, L + 5, gy - 45.6, 1.7, (0.70, 0.12, 0.10))
    for k, col in enumerate(((0.86, 0.72, 0.16), (0.16, 0.50, 0.74), (0.80, 0.80, 0.78))): ell(c, L + 12 + k * 3.6, gy - 39.8, 1.3, 0.8); c.set_source_rgb(*col); c.fill()
    rrect(c, L + 7, gy - 30, 10, 13, 0.8); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()   # the coin door, jemmied and hanging; the cash box gone
    c.save(); c.translate(L + 17, gy - 30); c.transform(cairo.Matrix(0.5, 0.16, 0, 1, 0, 0)); c.rectangle(0, 0, 10, 13); lin(c, 0, 0, 10, 13, [(0, (0.46, 0.47, 0.49)), (1, (0.16, 0.16, 0.17))]); c.fill()
    for k in range(2): c.rectangle(2 + k * 4, 3, 2, 4); c.set_source_rgb(0.74, 0.20, 0.12); c.fill()
    c.restore()
    for k in range(3): ell(c, L + 20 + k * 2.2, gy - 0.5, 0.9, 0.4); c.set_source_rgb(0.72, 0.62, 0.30); c.fill()   # a few tokens on the floor
    c.rectangle(L, gy - 2, R - L, 2); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
    wear(c, rnd, W, H, gy, rust=4, dirt=0.3); scuffs(c, rnd, L, T, 24, 80, 12)


@piece("pinball", 43, 109, 21.2, 105)
def pinball(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 21); body = (0.34, 0.10, 0.18)
    for lx in (6, 34): c.rectangle(lx, gy - 40, 2.2, 40); roundx(c, lx, lx + 2.2, STEEL, hi=1.6); c.rectangle(lx - 0.6, gy - 1.2, 3.4, 1.2); c.set_source_rgb(0.06, 0.06, 0.06); c.fill()   # chrome legs, levellers
    # the backbox: its lit glass dark, a painted rocket, score reels
    rrect(c, 8, 4, 27, 44, 1.4); lin(c, 8, 4, 35, 48, [(0, mul(body, 1.5)), (1, mul(body, 0.5))]); c.fill()
    c.rectangle(10.4, 6.4, 22.2, 33); lin(c, 0, 6, 0, 40, [(0, (0.10, 0.08, 0.22)), (1, (0.03, 0.03, 0.08))]); c.fill()
    for _ in range(16): c.set_source_rgba(0.9, 0.9, 0.8, 0.6); c.arc(11 + rnd.random() * 21, 7 + rnd.random() * 20, 0.25, 0, TAU); c.fill()
    c.save(); c.translate(21.5, 25); c.rotate(-0.5); rrect(c, -2.2, -8, 4.4, 13, 2.2); roundx(c, -2.2, 2.2, (0.80, 0.78, 0.70)); c.move_to(-2.2, 3); c.line_to(-5, 7); c.line_to(-2.2, 6); c.close_path(); c.move_to(2.2, 3); c.line_to(5, 7); c.line_to(2.2, 6); c.close_path(); c.set_source_rgb(0.74, 0.16, 0.12); c.fill(); ball(c, 0, -3, 1.2, (0.16, 0.40, 0.60))
    c.move_to(-1.6, 5); c.line_to(0, 11); c.line_to(1.6, 5); c.close_path(); c.set_source_rgba(0.94, 0.62, 0.14, 0.9); c.fill(); c.restore()
    c.set_source_rgba(0.94, 0.80, 0.24, 0.95); c.select_font_face("sans", cairo.FONT_SLANT_ITALIC, cairo.FONT_WEIGHT_BOLD); c.set_font_size(3.5); c.move_to(11.2, 11.4); c.show_text("MOONSHOT"); c.new_path()
    for k in range(5): c.rectangle(12 + k * 4, 33.4, 3.2, 4.6); c.set_source_rgb(0.90, 0.88, 0.78); c.fill(); c.set_source_rgb(0.05, 0.05, 0.05); c.select_font_face("sans"); c.set_font_size(3.8); c.move_to(12.5 + k * 4, 37.2); c.show_text("08450"[k]); c.new_path()
    c.set_source_rgba(0.80, 0.90, 0.92, 0.12); c.move_to(10.4, 30); c.line_to(22, 6.4); c.line_to(27, 6.4); c.line_to(10.4, 39.4); c.close_path(); c.fill()
    c.rectangle(17, 48, 9, 5); roundx(c, 17, 26, mul(body, 0.8))   # the neck
    # the cabinet, tilted toward the player, seen from its side with the glass top lit along its edge
    c.move_to(3, 52); c.line_to(40, 61); c.line_to(40, gy - 25); c.line_to(3, gy - 33); c.close_path(); lin(c, 3, 52, 40, gy - 25, [(0, mul(body, 1.7)), (0.5, body), (1, mul(body, 0.45))]); c.fill()
    c.move_to(2.4, 50.4); c.line_to(40.6, 59.4); c.line_to(40.6, 61.6); c.line_to(2.4, 52.6); c.close_path(); lin(c, 0, 50, 0, 62, [(0, (0.86, 0.88, 0.90)), (1, (0.36, 0.38, 0.40))]); c.fill()
    c.save(); c.move_to(3, 52); c.line_to(40, 61); c.line_to(40, gy - 25); c.line_to(3, gy - 33); c.close_path(); c.clip()
    for k, col in enumerate(((0.92, 0.74, 0.18), (0.18, 0.56, 0.70), (0.92, 0.74, 0.18))): c.set_source_rgba(col[0], col[1], col[2], 0.8); c.set_line_width(1.6 - k * 0.3); c.move_to(2, 58 + k * 3.4); c.line_to(41, 67 + k * 3.4); c.stroke()
    ball(c, 13, 66, 0, (0, 0, 0))
    c.restore()
    for sx_, sy_ in ((40.6, 63), (2.4, 55)): ball(c, sx_ + (0.6 if sx_ > 20 else -0.4), sy_ + 2, 1.4, (0.74, 0.12, 0.10))   # flipper buttons
    rrect(c, 36, gy - 31, 3, 6, 0.6); roundx(c, 36, 39, STEEL); ball(c, 37.5, gy - 24, 1.5, (0.10, 0.10, 0.10))   # the plunger
    c.rectangle(14.6, gy - 45, 12, 7); c.set_source_rgba(0.92, 0.90, 0.80, 0.95); c.fill(); c.set_source_rgba(0.08, 0.08, 0.08, 0.9); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(2.6); c.move_to(15.4, gy - 42); c.show_text("OUT OF"); c.new_path(); c.move_to(15.4, gy - 39.4); c.show_text("ORDER"); c.new_path()
    ball(c, 30, gy - 1.2, 1.2, (0.80, 0.82, 0.84))   # a steel ball got out
    wear(c, rnd, W, H, gy, rust=6, dirt=0.25); scuffs(c, rnd, 3, 4, 37, 70, 12)


@piece("icemachine", 32, 79, 15, 74)
def icemachine(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 16); white = (0.78, 0.80, 0.80)
    L, R, T = 3, 28, gy - 68
    rrect(c, L, T, 25, 68, 1.6); lin(c, L, 0, R, 0, [(0, mul(white, 0.8)), (0.25, mul(white, 1.2)), (0.6, white), (1, mul(white, 0.42))]); c.fill()
    rrect(c, L + 2.4, T + 3, 20.2, 17, 1); lin(c, 0, T + 3, 0, T + 20, [(0, (0.20, 0.42, 0.66)), (1, (0.08, 0.18, 0.34))]); c.fill()   # the blue header: ICE, a snowflake
    c.set_source_rgba(0.94, 0.96, 0.98, 0.95); c.select_font_face("sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(9); c.move_to(L + 5.6, T + 15); c.show_text("ICE"); c.new_path()
    c.set_line_width(0.4)
    for k in range(3): a = k * TAU / 6; c.move_to(L + 19 - math.cos(a) * 2, T + 6.6 - math.sin(a) * 2); c.line_to(L + 19 + math.cos(a) * 2, T + 6.6 + math.sin(a) * 2); c.stroke()
    rrect(c, L + 2.4, T + 23, 20.2, 34, 1); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()   # the bin door stands open: a dark hold, a scoop on its chain, meltwater long dried to a tide mark
    c.rectangle(L + 3.4, T + 24, 18.2, 32); lin(c, 0, T + 24, 0, T + 56, [(0, (0.04, 0.05, 0.06)), (1, (0.14, 0.16, 0.18))]); c.fill()
    c.set_source_rgba(0.60, 0.56, 0.44, 0.5); c.rectangle(L + 3.4, T + 49, 18.2, 0.5); c.fill(); c.rectangle(L + 3.4, T + 52, 18.2, 0.4); c.fill()
    c.set_source_rgba(0.62, 0.64, 0.66, 1); c.set_line_width(0.4); c.set_dash([0.8, 0.6]); c.move_to(L + 6, T + 24); c.line_to(L + 9, T + 44); c.stroke(); c.set_dash([])
    c.save(); c.translate(L + 9, T + 44); c.rotate(0.3); rrect(c, -2.4, 0, 4.8, 6.6, 1); roundx(c, -2.4, 2.4, STEEL); c.rectangle(-0.6, -3, 1.2, 3); c.set_source_rgb(0.50, 0.52, 0.54); c.fill(); c.restore()
    c.save(); c.translate(L + 22.6, T + 23); c.transform(cairo.Matrix(0.34, 0.12, 0, 1, 0, 0)); rrect(c, 0, 0, 20, 34, 1); lin(c, 0, 0, 20, 34, [(0, mul(white, 1.2)), (1, mul(white, 0.5))]); c.fill(); c.rectangle(15, 14, 2, 8); c.set_source_rgb(0.20, 0.20, 0.21); c.fill(); c.restore()
    for k in range(7): c.rectangle(L + 4, gy - 9 + k * 1.1, 17, 0.5); c.set_source_rgb(0.10, 0.10, 0.11); c.fill()   # the grille at the foot
    c.set_source_rgba(0.90, 0.30, 0.20, 0.9); c.set_font_size(2.8); c.move_to(L + 4, T + 22.2); c.show_text("1.50 A BAG"); c.new_path()
    ell(c, cx + 2, gy - 0.4, 12, 1.0); c.set_source_rgba(0.50, 0.46, 0.36, 0.35); c.fill()   # the stain it left on the floor
    wear(c, rnd, W, H, gy, rust=12, dirt=0.3); scuffs(c, rnd, L, T, 25, 68, 10, col=(0.30, 0.30, 0.30))


@piece("fishtank", 50, 72, 25, 67)
def fishtank(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 26); wood = (0.26, 0.17, 0.10)
    c.rectangle(4, gy - 30, 42, 30); lin(c, 4, gy - 30, 46, gy, [(0, mul(wood, 1.5)), (0.5, wood), (1, mul(wood, 0.5))]); c.fill()   # the cabinet stand, two doors
    c.rectangle(2.6, gy - 32, 44.8, 2.4); roundy(c, gy - 32, gy - 29.6, mul(wood, 1.3))
    for dx in (6, 26): c.rectangle(dx, gy - 27, 18, 24); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(dx + 0.6, gy - 26.4, 16.8, 22.8); lin(c, dx, gy - 27, dx + 18, gy - 3, [(0, mul(wood, 1.3)), (1, mul(wood, 0.7))]); c.fill()
    for hx in (22, 28): ball(c, hx, gy - 15, 0.9, (0.74, 0.60, 0.26))
    T, B = gy - 60, gy - 32
    c.rectangle(6, T, 38, B - T); lin(c, 0, T, 0, B, [(0, (0.10, 0.14, 0.12)), (1, (0.05, 0.08, 0.06))]); c.fill()   # the tank: a third full of green water, the rest dried down in lines
    wy = B - 10
    c.rectangle(6, wy, 38, 10); lin(c, 0, wy, 0, B, [(0, (0.22, 0.34, 0.16, 0.9)), (1, (0.08, 0.14, 0.07, 0.95))]); c.fill(); c.set_source_rgba(0.60, 0.74, 0.44, 0.5); c.rectangle(6, wy, 38, 0.5); c.fill()
    for k in range(4): c.set_source_rgba(0.70, 0.72, 0.60, 0.22 - k * 0.04); c.rectangle(6, T + 6 + k * 3.4, 38, 0.4); c.fill()
    c.rectangle(6, B - 2.6, 38, 2.6); c.set_source_rgb(0.34, 0.30, 0.22); c.fill()   # gravel, a sunk castle, weed gone brown
    for _ in range(40): c.set_source_rgba(0.6, 0.56, 0.44, 0.5); c.arc(6.5 + rnd.random() * 37, B - 0.4 - rnd.random() * 2.2, 0.35, 0, TAU); c.fill()
    c.rectangle(30, B - 9, 7, 6.4); c.set_source_rgb(0.34, 0.34, 0.32); c.fill(); c.rectangle(29.4, B - 10.4, 2, 1.6); c.fill(); c.rectangle(32.4, B - 10.4, 2, 1.6); c.fill(); c.rectangle(35.4, B - 10.4, 2, 1.6); c.fill(); c.arc(33.5, B - 4.4, 1.3, TAU / 2, TAU); c.rectangle(32.2, B - 4.4, 2.6, 1.8); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    c.set_source_rgba(0.34, 0.26, 0.10, 0.9); c.set_line_width(0.5)
    for wx in (12, 15, 22): c.move_to(wx, B - 2); c.curve_to(wx - 2, B - 8, wx + 2, B - 12, wx - 1, B - 17 - (wx % 4)); c.stroke()
    c.save(); c.translate(19, wy + 0.6); ell(c, 0, 0, 2.2, 0.8); c.set_source_rgb(0.86, 0.56, 0.20); c.fill(); c.move_to(2, 0); c.line_to(3.8, -1); c.line_to(3.8, 1); c.close_path(); c.fill(); c.restore()   # the last goldfish, on its side at the top
    c.set_source_rgba(0.80, 0.90, 0.92, 0.14); c.move_to(8, B); c.line_to(20, T); c.line_to(26, T); c.line_to(14, B); c.close_path(); c.fill()
    for fx in (5, 43.6): c.rectangle(fx, T - 1, 1.4, B - T + 1); c.set_source_rgb(0.08, 0.08, 0.09); c.fill()
    c.rectangle(4.6, T - 3, 40.8, 2.6); roundy(c, T - 3, T - 0.4, (0.14, 0.14, 0.15)); c.rectangle(4.6, B - 0.6, 40.8, 1.4); c.set_source_rgb(0.08, 0.08, 0.09); c.fill()   # the hood with its dead strip light, the filter box on the side
    rrect(c, 38, T - 1, 5, 9, 0.8); roundx(c, 38, 43, (0.18, 0.18, 0.19)); c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(0.6); c.move_to(42, T - 2); c.curve_to(48, T - 6, 48, gy - 20, 46.4, gy - 2); c.stroke()
    c.rectangle(8, T - 6.4, 6, 3.4); lin(c, 0, T - 6.4, 0, T - 3, [(0, (0.86, 0.70, 0.20)), (1, (0.50, 0.38, 0.10))]); c.fill()   # a tub of fish food on top
    wear(c, rnd, W, H, gy, rust=3, dirt=0.3, col=(0.10, 0.07, 0.04))


@piece("barberchair", 42, 71, 18, 66)
def barberchair(c, rnd, W, H, cx, gy):
    contact(c, cx + 1, gy, 19); red = (0.52, 0.12, 0.11); chrome = (0.66, 0.68, 0.70)
    ell(c, cx + 1, gy - 1.4, 13, 1.8); c.set_source_rgb(0.20, 0.20, 0.21); c.fill(); c.rectangle(cx - 12, gy - 3.6, 26, 2.2); roundx(c, cx - 12, cx + 14, chrome); ell(c, cx + 1, gy - 3.6, 13, 1.8); c.set_source_rgb(0.74, 0.76, 0.78); c.fill()   # the round chrome foot
    c.rectangle(cx - 2.4, gy - 22, 6.8, 18.6); roundx(c, cx - 2.4, cx + 4.4, chrome, hi=1.4); c.rectangle(cx - 3.6, gy - 12, 9.2, 2); roundx(c, cx - 3.6, cx + 5.6, mul(chrome, 0.8))   # the hydraulic column, the pump lever
    bar(c, cx + 5, gy - 14, cx + 15, gy - 20, 1.2, chrome); ball(c, cx + 15.4, gy - 20.4, 1.5, (0.08, 0.08, 0.08))
    rrect(c, cx - 11, gy - 29, 27, 7, 2.4); roundy(c, gy - 29, gy - 22, red, hi=1.5)   # the seat, the back, the headrest on its stalk
    c.save(); c.translate(cx - 9, gy - 27); c.rotate(-0.14); rrect(c, -3.4, -27, 7, 27, 2.6); roundx(c, -3.4, 3.6, red, hi=1.6, lo=0.4)
    for k in range(3): c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(-3.4, -21 + k * 7, 7, 0.4); c.fill(); ball(c, 0, -21 + k * 7 + 0.2, 0.5, (0.30, 0.07, 0.06))
    c.rectangle(-0.5, -33, 1, 6); c.set_source_rgb(*chrome); c.fill(); rrect(c, -3, -38.4, 6.4, 6, 2); roundx(c, -3, 3.4, mul(red, 0.9), hi=1.6)
    c.restore()
    bar(c, cx - 8, gy - 37, cx + 12, gy - 36, 1.6, chrome, hi=0.5); bar(c, cx + 12, gy - 36, cx + 12, gy - 29, 1.2, chrome); rrect(c, cx - 4, gy - 39.4, 14, 2.4, 1); roundy(c, gy - 39.4, gy - 37, (0.10, 0.10, 0.10), hi=2)   # the arm rest
    bar(c, cx + 14, gy - 24, cx + 20, gy - 10, 1.3, chrome); rrect(c, cx + 15, gy - 10.4, 9.4, 2, 0.6); roundy(c, gy - 10.4, gy - 8.4, chrome)   # the footrest
    for k in range(4): c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(cx + 16.4 + k * 2, gy - 10.4, 0.4, 2); c.fill()
    c.set_source_rgba(0.84, 0.76, 0.56, 0.9); c.move_to(cx + 2, gy - 29); c.line_to(cx + 8, gy - 29); c.line_to(cx + 6, gy - 27); c.close_path(); c.fill()   # the seat split, horsehair out
    c.move_to(cx - 12, gy - 50); c.curve_to(cx - 8, gy - 52, cx - 4, gy - 46, cx - 3, gy - 38); c.line_to(cx - 6, gy - 30); c.curve_to(cx - 9, gy - 36, cx - 13, gy - 40, cx - 14, gy - 46); c.close_path(); lin(c, cx - 14, 0, cx - 3, 0, [(0, (0.86, 0.86, 0.82)), (1, (0.50, 0.50, 0.47))]); c.fill()   # a barber's cape thrown over the back
    c.set_source_rgba(0.20, 0.16, 0.12, 0.7)   # hair on the floor, never swept
    for _ in range(26): hx_ = cx - 14 + rnd.random() * 34; c.set_line_width(0.3); c.move_to(hx_, gy - 0.2 + rnd.random() * 1.2); c.rel_curve_to(0.6, -0.8, 1.4, 0.4, 2, -0.3); c.stroke()
    wear(c, rnd, W, H, gy, rust=5, dirt=0.25)


@piece("globe", 29, 51, 13, 47)
def globe(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 11); wood = (0.30, 0.18, 0.10); R0 = 10.4; oy = gy - 30
    ell(c, cx, gy - 1, 8, 1.3); c.set_source_rgb(*mul(wood, 0.5)); c.fill(); c.rectangle(cx - 8, gy - 2.6, 16, 1.6); roundx(c, cx - 8, cx + 8, wood); ell(c, cx, gy - 2.6, 8, 1.3); c.set_source_rgb(*mul(wood, 1.4)); c.fill()   # a turned wooden foot and stem
    c.move_to(cx - 1.4, gy - 3); c.curve_to(cx - 3, gy - 8, cx - 0.6, gy - 10, cx - 1, gy - 17); c.line_to(cx + 1, gy - 17); c.curve_to(cx + 0.6, gy - 10, cx + 3, gy - 8, cx + 1.4, gy - 3); c.close_path(); roundx(c, cx - 3, cx + 3, wood, hi=1.7)
    c.set_source_rgb(0.62, 0.50, 0.22); c.set_line_width(1.1); c.arc(cx, oy, R0 + 1.7, -1.2, 1.94); c.stroke(); c.set_source_rgba(1, 1, 0.8, 0.4); c.set_line_width(0.3); c.arc(cx, oy, R0 + 2.1, -1.1, 0.4); c.stroke()   # the brass meridian
    g = cairo.RadialGradient(cx - 3.6, oy - 4, 0.8, cx, oy, R0); g.add_color_stop_rgb(0, 0.52, 0.70, 0.74); g.add_color_stop_rgb(0.6, 0.20, 0.38, 0.46); g.add_color_stop_rgb(1, 0.05, 0.11, 0.16); c.arc(cx, oy, R0, 0, TAU); c.set_source(g); c.fill()
    c.save(); c.arc(cx, oy, R0, 0, TAU); c.clip(); c.translate(cx, oy); c.rotate(-0.4)
    land = (0.62, 0.56, 0.32)
    for pts in (((-7, -6), (-3, -8), (0, -5), (-1, -1), (-4, 1), (-6, -2)), ((1, 0), (5, -2), (7, 2), (5, 6), (2, 7), (0, 4)), ((-6, 4), (-3, 3), (-2, 7), (-5, 8)), ((4, -7), (7, -6), (6, -4))):   # continents, old-map colours
        c.move_to(*pts[0]); [c.line_to(*p) for p in pts[1:]]; c.close_path(); c.set_source_rgba(land[0], land[1], land[2], 0.85); c.fill()
    c.set_source_rgba(0.9, 0.9, 0.8, 0.22); c.set_line_width(0.25)
    for k in (-6, -3, 0, 3, 6): c.move_to(-R0, k); c.curve_to(-4, k + 1.2, 4, k + 1.2, R0, k); c.stroke()
    for k in (-0.8, -0.4, 0, 0.4, 0.8): c.save(); c.scale(max(0.05, abs(k)), 1); c.arc(0, 0, R0, 0, TAU); c.restore(); c.stroke()
    c.restore()
    g = cairo.RadialGradient(cx, oy, R0 * 0.5, cx, oy, R0); g.add_color_stop_rgba(0, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0, 0, 0, 0.5); c.arc(cx, oy, R0, 0, TAU); c.set_source(g); c.fill()
    ell(c, cx - 4, oy - 5, 2.4, 1.5); c.set_source_rgba(1, 1, 1, 0.22); c.fill()
    c.save(); c.arc(cx, oy, R0, 0, TAU); c.clip(); c.set_source_rgba(0.50, 0.10, 0.08, 0.9); c.set_line_width(0.5); c.move_to(cx + 1, oy - 2); c.line_to(cx + 4, oy + 1); c.move_to(cx + 4, oy - 2); c.line_to(cx + 1, oy + 1); c.stroke(); c.arc(cx + 2.5, oy - 0.5, 3, 0, TAU); c.stroke(); c.restore()   # somebody has ringed one place in red
    ball(c, cx + 4.2, oy - R0 - 1.2, 0.9, (0.74, 0.60, 0.26))
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)
