# Aircraft, painted side on in points and saved at three times that as air_<name>@3x.png.
# An airliner down on its belly, the pieces of another where it broke up (tail, nose, an engine), a four-engined transport
# on its wheels and a twin-rotor helicopter. Sizes and the point under each one's middle are in AIR below; the code's
# table in Sources/Aircraft.swift has to say the same.
# Run: python3 aircraft.py <Art folder> [name ...]
import math, random, sys
import cairocffi as cairo
from dress import lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU

AIR = {}


def craft(name, w, h, ax, ay):
    def reg(fn): AIR[name] = (fn, w, h, ax, ay); return fn
    return reg


def poly(c, pts): c.move_to(*pts[0]); [c.line_to(*p) for p in pts[1:]]; c.close_path()


def ball(c, x, y, r, col):
    g = cairo.RadialGradient(x - r * 0.35, y - r * 0.4, r * 0.1, x, y, r); g.add_color_stop_rgb(0, *mul(col, 1.7)); g.add_color_stop_rgb(0.6, *col); g.add_color_stop_rgb(1, *mul(col, 0.35))
    c.arc(x, y, r, 0, TAU); c.set_source(g); c.fill()


def bar(c, x0, y0, x1, y1, wd, col, hi=0.3):
    c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_source_rgb(*mul(col, 0.4)); c.set_line_width(wd + 0.5); c.move_to(x0, y0); c.line_to(x1, y1); c.stroke()
    c.set_source_rgb(*col); c.set_line_width(wd); c.move_to(x0, y0); c.line_to(x1, y1); c.stroke()
    c.set_source_rgba(1, 1, 1, hi); c.set_line_width(max(0.25, wd * 0.28)); c.move_to(x0 - wd * 0.22, y0 - wd * 0.22); c.line_to(x1 - wd * 0.22, y1 - wd * 0.22); c.stroke()


def tyre(c, x, y, r):
    g = cairo.RadialGradient(x, y, r * 0.5, x, y, r); g.add_color_stop_rgb(0, 0.05, 0.05, 0.05); g.add_color_stop_rgb(0.8, 0.13, 0.13, 0.13); g.add_color_stop_rgb(1, 0.04, 0.04, 0.04)
    c.arc(x, y, r, 0, TAU); c.set_source(g); c.fill(); ball(c, x, y, r * 0.5, (0.46, 0.47, 0.48)); ball(c, x, y, r * 0.16, (0.16, 0.16, 0.17))


def label(c, x, y, s, size, col, a=0.9, italic=False):
    c.set_source_rgba(col[0], col[1], col[2], a); c.select_font_face("sans", cairo.FONT_SLANT_ITALIC if italic else cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(size); c.move_to(x, y); c.show_text(s); c.new_path()


def skin(c, y0, y1, col):
    # fill the current path as a painted metal barrel lit from above
    lin(c, 0, y0, 0, y1, [(0, mul(col, 0.9)), (0.2, mul(col, 1.25)), (0.5, col), (0.82, mul(col, 0.55)), (1, mul(col, 0.34))]); c.fill()


def panels(c, rnd, x0, x1, y0, y1, step=14):
    # panel seams and rows of rivets, inside whatever is clipped
    x = x0
    while x < x1:
        c.set_source_rgba(0, 0, 0, 0.22); c.rectangle(x, y0, 0.3, y1 - y0); c.fill(); c.set_source_rgba(1, 1, 1, 0.08); c.rectangle(x + 0.3, y0, 0.25, y1 - y0); c.fill(); x += step + rnd.random() * 4
    for y in (y0 + (y1 - y0) * 0.36, y0 + (y1 - y0) * 0.7): c.set_source_rgba(0, 0, 0, 0.14); c.rectangle(x0, y, x1 - x0, 0.25); c.fill()


def windows(c, x0, x1, y, step=4.2, w=1.7, h=2.4, dark=(0.04, 0.05, 0.07), skip=()):
    k = 0; x = x0
    while x < x1:
        if k not in skip: rrect(c, x, y, w, h, 0.6); c.set_source_rgb(*dark); c.fill(); c.set_source_rgba(0.6, 0.7, 0.8, 0.25); c.rectangle(x + 0.2, y + 0.2, w - 0.4, 0.5); c.fill()
        x += step; k += 1


def soot(c, x, y, r, a=0.8):
    c.save(); c.set_operator(cairo.OPERATOR_ATOP); g = cairo.RadialGradient(x, y, r * 0.1, x, y, r); g.add_color_stop_rgba(0, 0.02, 0.02, 0.02, a); g.add_color_stop_rgba(1, 0.02, 0.02, 0.02, 0); c.set_source(g); c.paint(); c.restore()


def torn(c, rnd, x, y0, y1, side=1, n=9, depth=5):
    # a ragged break across a fuselage: returns the points of the tear from top to bottom
    pts = []
    for k in range(n + 1): t = k / float(n); pts.append((x + side * (rnd.random() * depth + (2 if k % 2 else 0)), y0 + (y1 - y0) * t))
    return pts


def ribs(c, rnd, x, yc, r, side):
    # the open end of a broken barrel: the dark inside, frames, floor beams, hanging wires and insulation
    ell(c, x, yc, r * 0.34, r); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    for k in range(3): c.set_source_rgba(0.50, 0.52, 0.50, 0.5 - k * 0.12); c.set_line_width(0.6); ell(c, x - side * k * 2.2, yc, r * 0.34, r - 0.6 - k * 0.4); c.stroke()
    c.set_source_rgba(0.44, 0.46, 0.44, 0.8); c.rectangle(x - r * 0.3, yc + r * 0.22, r * 0.6, 0.9); c.fill()
    for k in range(5):
        wx_ = x - r * 0.24 + k * r * 0.12; c.set_source_rgb(*((0.56, 0.14, 0.12), (0.70, 0.62, 0.20), (0.10, 0.10, 0.10), (0.20, 0.30, 0.56), (0.80, 0.80, 0.76))[k]); c.set_line_width(0.4)
        c.move_to(wx_, yc - r * 0.86); c.curve_to(wx_ + 1.4, yc - r * 0.4, wx_ - 1.6, yc - r * 0.1, wx_ + side * (1 + k), yc + r * (0.1 + rnd.random() * 0.5)); c.stroke()
    for k in range(4): bx, by = x + side * (1 + rnd.random() * 3), yc - r * 0.9 + k * r * 0.2; poly(c, [(bx, by), (bx + side * 3, by + 1), (bx + side * 1.6, by + 4), (bx - side * 0.6, by + 2.4)]); c.set_source_rgba(0.80, 0.72, 0.40, 0.75); c.fill()


WHITE = (0.60, 0.62, 0.64)
BLUE = (0.12, 0.20, 0.36)
GOLD = (0.74, 0.56, 0.18)


def fin(c, rnd, x, y, h, back, col=BLUE, mark=True):
    # an airliner's fin rising from (x, y), swept back by `back`
    pts = [(x, y), (x + back * 0.62, y - h), (x + back * 0.62 + h * 0.34, y - h), (x + back * 0.22 + h * 0.74, y)]
    poly(c, pts); lin(c, x, y - h, x + back + h * 0.5, y, [(0, mul(col, 1.5)), (0.5, col), (1, mul(col, 0.5))]); c.fill()
    c.save(); poly(c, pts); c.clip()
    c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.4); c.move_to(x + back * 0.22 + h * 0.5, y); c.line_to(x + back * 0.62 + h * 0.22, y - h); c.stroke()   # the rudder line
    if mark: ball(c, x + back * 0.42 + h * 0.3, y - h * 0.56, h * 0.17, GOLD); poly(c, [(x + back * 0.42 + h * 0.18, y - h * 0.5), (x + back * 0.42 + h * 0.44, y - h * 0.66), (x + back * 0.42 + h * 0.36, y - h * 0.46)]); c.set_source_rgb(*mul(col, 0.7)); c.fill()
    c.set_source_rgba(1, 1, 1, 0.16); c.set_line_width(0.5); c.move_to(x + 0.6, y - 0.6); c.line_to(x + back * 0.62 + 0.4, y - h + 0.6); c.stroke()
    c.restore()


def nacelle(c, x, y, ln, r, col=(0.50, 0.52, 0.54), fanleft=True):
    # a jet engine pod side on, intake to the left
    rrect(c, x, y - r, ln, r * 2, r * 0.9); skin(c, y - r, y + r, col)
    c.rectangle(x + ln * 0.3, y - r, 0.4, r * 2); c.set_source_rgba(0, 0, 0, 0.3); c.fill()
    ex = x + (0.6 if fanleft else ln - 0.6); ell(c, ex, y, r * 0.3, r * 0.94); lin(c, 0, y - r, 0, y + r, [(0, (0.74, 0.76, 0.78)), (1, (0.26, 0.26, 0.28))]); c.fill(); ell(c, ex + (0.4 if fanleft else -0.4), y, r * 0.2, r * 0.74); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    tx = x + (ln if fanleft else 0); poly(c, [(tx, y - r * 0.6), (tx + (5 if fanleft else -5), y - r * 0.2), (tx + (5 if fanleft else -5), y + r * 0.2), (tx, y + r * 0.6)]); lin(c, 0, y - r, 0, y + r, [(0, (0.30, 0.28, 0.26)), (1, (0.08, 0.07, 0.06))]); c.fill()


@craft("airliner", 330, 104, 165, 100)
def airliner(c, rnd, W, H, cx, gy):
    # put down on its belly on the road: gear up, the near wing tip dug in, slides out, doors open, nobody aboard
    contact(c, cx, gy, 150, a=0.5); r = 13.5; yc = gy - r - 1.5
    poly(c, [(196, yc - 2), (236, yc - 6), (300, yc - 44), (286, yc - 44)]); lin(c, 196, yc - 44, 300, yc, [(0, (0.40, 0.42, 0.44)), (1, (0.20, 0.21, 0.22))]); c.fill()   # the far wing, up in the air behind her
    def body():
        c.move_to(8, yc + 2); c.curve_to(10, yc - 8, 22, yc - r, 40, yc - r); c.line_to(246, yc - r); c.curve_to(280, yc - r, 310, yc - 9, 324, yc - 6); c.curve_to(326, yc - 3, 322, yc - 1, 318, yc); c.curve_to(300, yc + 6, 270, yc + r, 244, yc + r)
        c.line_to(40, yc + r); c.curve_to(24, yc + r, 10, yc + 9, 8, yc + 2); c.close_path()
    fin(c, rnd, 262, yc - r + 2, 42, 34)
    poly(c, [(280, yc - 8), (322, yc - 12), (326, yc - 9), (296, yc - 4)]); lin(c, 280, yc - 12, 326, yc - 4, [(0, (0.56, 0.58, 0.60)), (1, (0.26, 0.27, 0.28))]); c.fill()   # the tailplane
    body(); skin(c, yc - r, yc + r, WHITE)
    c.save(); body(); c.clip()
    c.rectangle(0, yc + 1.6, 330, 2.6); c.set_source_rgb(*BLUE); c.fill(); c.rectangle(0, yc + 4.8, 330, 0.9); c.set_source_rgb(*GOLD); c.fill()                         # the cheat line
    c.rectangle(0, yc + r * 0.62, 330, r); c.set_source_rgba(0.24, 0.26, 0.28, 0.75); c.fill()                                                                            # a grey belly
    panels(c, rnd, 20, 310, yc - r, yc + r)
    windows(c, 52, 244, yc - 3.4, skip=(9, 10, 28, 29))
    poly(c, [(16, yc - 4.6), (27, yc - 7.4), (29, yc - 3.4), (17, yc - 1.4)]); c.set_source_rgb(0.04, 0.05, 0.07); c.fill(); c.set_source_rgba(0.6, 0.7, 0.8, 0.3); c.set_line_width(0.3); c.move_to(20, yc - 5.6); c.line_to(21, yc - 2.2); c.move_to(24, yc - 6.6); c.line_to(25, yc - 2.8); c.stroke()   # the flight deck glass
    for dx in (38, 132, 226):                                                                                                                                             # doors, all open on the dark
        rrect(c, dx, yc - 8.4, 6, 13.4, 1); c.set_source_rgb(0.02, 0.02, 0.03); c.fill(); c.set_source_rgba(0.5, 0.52, 0.5, 0.5); c.set_line_width(0.3); rrect(c, dx, yc - 8.4, 6, 13.4, 1); c.stroke()
    soot(c, 150, yc + 10, 34, 0.7); soot(c, 96, yc + r, 26, 0.6)
    for _ in range(40): c.set_source_rgba(0.20, 0.20, 0.20, 0.3); x = 12 + rnd.random() * 300; c.rectangle(x, yc + r * 0.5 + rnd.random() * 6, 2 + rnd.random() * 8, 0.3); c.fill()   # scraped along her belly
    c.restore()
    label(c, 62, yc - 6.4, "NORTHERN", 5.4, BLUE, a=0.85); label(c, 100, yc - 6.4, "AIR", 5.4, GOLD, a=0.9); label(c, 288, yc + 0.4, "G-HVLD", 2.8, (0.10, 0.12, 0.16), a=0.7)
    for dx, ln in ((44, 26), (138, 30)):                                                                                                                                  # two escape slides, gone soft
        poly(c, [(dx - 1, yc + 4), (dx + 7, yc + 4), (dx + 9 + ln * 0.5, gy - 0.6), (dx - 3 + ln * 0.5 - 12, gy - 0.6)]); lin(c, 0, yc + 4, 0, gy, [(0, (0.76, 0.70, 0.30)), (1, (0.40, 0.36, 0.14))]); c.fill()
        c.set_source_rgba(0, 0, 0, 0.25); c.set_line_width(0.4); c.move_to(dx + 3, yc + 5); c.line_to(dx + ln * 0.5 - 2, gy - 1); c.stroke()
    poly(c, [(118, yc + 5), (176, yc + 3), (214, gy - 1.2), (236, gy - 0.4), (150, gy - 0.4)]); lin(c, 118, yc, 236, gy, [(0, (0.58, 0.60, 0.62)), (0.6, (0.38, 0.40, 0.42)), (1, (0.18, 0.19, 0.20))]); c.fill()   # the near wing, swept back, its tip dug into the road
    c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.4); c.move_to(150, yc + 7); c.line_to(210, gy - 2); c.stroke(); c.set_source_rgba(1, 1, 1, 0.2); c.move_to(120, yc + 5.4); c.line_to(175, yc + 3.6); c.stroke()
    c.save(); c.translate(134, gy - 7.4); c.rotate(0.1); nacelle(c, 0, 0, 30, 6.6); c.restore()                                                                           # the near engine, torn round on its pylon and ground flat underneath
    soot(c, 150, gy - 6, 16, 0.6)
    for _ in range(26): gx = 20 + rnd.random() * 290; c.set_source_rgba(0.5, 0.5, 0.5, 0.6); c.rectangle(gx, gy - 0.8 + rnd.random(), 0.8 + rnd.random() * 2, 0.5); c.fill()
    for (bx, col) in ((70, (0.40, 0.14, 0.12)), (80, (0.14, 0.20, 0.30)), (182, (0.30, 0.26, 0.16))): rrect(c, bx, gy - 4.4, 6, 4.4, 0.8); lin(c, bx, gy - 4.4, bx + 6, gy, [(0, mul(col, 1.4)), (1, mul(col, 0.6))]); c.fill(); c.rectangle(bx + 2, gy - 5.4, 2, 1); c.fill()   # cases left where they were dropped
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)


@craft("tail", 210, 124, 100, 120)
def tail(c, rnd, W, H, cx, gy):
    # what came down past the flats: the back third of an airliner, on its side of the road, torn off across the cabin
    contact(c, cx, gy, 96, a=0.55); r = 17; c.save(); c.translate(100, gy - r - 2); c.rotate(-0.07)
    def body(pts=None):
        c.move_to(-78, -r)
        for p in tear: c.line_to(*p)
        c.line_to(30, r); c.curve_to(56, r, 86, 4, 100, -3); c.curve_to(102, -6, 100, -8, 96, -9); c.curve_to(80, -12, 60, -r, 34, -r); c.close_path()
    tear = torn(c, rnd, -80, -r, r, side=1, n=11, depth=7)
    fin(c, rnd, 34, -r + 2, 56, 44)
    poly(c, [(60, -9), (104, -17), (109, -13), (76, -4)]); lin(c, 60, -17, 109, -4, [(0, (0.56, 0.58, 0.60)), (1, (0.24, 0.25, 0.26))]); c.fill()
    ribs(c, rnd, -76, 0, r, -1)
    body(); skin(c, -r, r, WHITE)
    c.save(); body(); c.clip()
    c.rectangle(-90, 2, 200, 3.2); c.set_source_rgb(*BLUE); c.fill(); c.rectangle(-90, 6, 200, 1.1); c.set_source_rgb(*GOLD); c.fill(); c.rectangle(-90, r * 0.62, 200, r); c.set_source_rgba(0.24, 0.26, 0.28, 0.75); c.fill()
    panels(c, rnd, -80, 100, -r, r, step=13); windows(c, -62, 30, -4.6, step=5.2, w=2.1, h=3.0, skip=(3, 11))
    rrect(c, 38, -10, 7.4, 16.6, 1.2); c.set_source_rgb(0.02, 0.02, 0.03); c.fill()                                                                                       # the rear door, burst
    for _ in range(9): x = -76 + rnd.random() * 20; c.set_source_rgba(0.10, 0.10, 0.10, 0.7); c.set_line_width(0.4); c.move_to(x, -r + rnd.random() * r * 2); c.rel_line_to(6 + rnd.random() * 10, (rnd.random() - 0.5) * 6); c.stroke()   # skin buckled back from the break
    c.restore()
    label(c, 52, 1.2, "G-HV", 3.4, (0.10, 0.12, 0.16), a=0.7)
    soot(c, -66, -2, 40, 0.92); soot(c, -20, r, 34, 0.7); soot(c, 30, -r - 20, 30, 0.55)
    for k in range(5):                                                                                                                                                     # seat rows spilling out of the break
        sx = -98 + k * 5.4; rrect(c, sx, r - 10 + k * 1.2, 4, 7, 1); lin(c, sx, 0, sx + 4, 0, [(0, (0.20, 0.26, 0.40)), (1, (0.07, 0.09, 0.14))]); c.fill()
    c.restore()
    poly(c, [(2, gy), (18, gy - 9), (40, gy - 7), (34, gy)]); lin(c, 2, gy - 9, 40, gy, [(0, (0.52, 0.54, 0.56)), (1, (0.20, 0.21, 0.22))]); c.fill()                        # a slab of skin with three windows in it, flat on the road
    windows(c, 14, 30, gy - 6.6, step=5, w=2, h=2.6)
    for _ in range(40): gx = rnd.random() * 200; c.set_source_rgba(0.45, 0.46, 0.46, 0.7); poly(c, [(gx, gy - 0.2), (gx + 1 + rnd.random() * 2, gy - 1 - rnd.random() * 1.6), (gx + 3, gy - 0.2)]); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35)


@craft("nose", 150, 74, 74, 70)
def nose(c, rnd, W, H, cx, gy):
    # further on: the flight deck and the first rows, slewed round and stopped against the kerb
    contact(c, cx, gy, 70, a=0.5); r = 16; c.save(); c.translate(70, gy - r - 1); c.rotate(0.05)
    tear = torn(c, rnd, 58, -r, r, side=-1, n=11, depth=7)
    def body():
        c.move_to(-62, 3); c.curve_to(-60, -9, -46, -r, -26, -r); c.line_to(58, -r)
        for p in tear: c.line_to(*p)
        c.line_to(-26, r); c.curve_to(-44, r, -60, 12, -62, 3); c.close_path()
    ribs(c, rnd, 56, 0, r, 1)
    body(); skin(c, -r, r, WHITE)
    c.save(); body(); c.clip()
    c.rectangle(-70, 2, 140, 3.2); c.set_source_rgb(*BLUE); c.fill(); c.rectangle(-70, 6, 140, 1.1); c.set_source_rgb(*GOLD); c.fill(); c.rectangle(-70, r * 0.62, 140, r); c.set_source_rgba(0.24, 0.26, 0.28, 0.75); c.fill()
    panels(c, rnd, -60, 60, -r, r, step=12); windows(c, -10, 50, -4.6, step=5.2, w=2.1, h=3.0, skip=(6,))
    poly(c, [(-52, -5.6), (-38, -9.6), (-35, -4.4), (-50, -1.6)]); c.set_source_rgb(0.03, 0.04, 0.06); c.fill()                                                             # the windscreens, one starred white
    c.set_source_rgba(0.86, 0.90, 0.92, 0.7); c.set_line_width(0.25)
    for k in range(7): a = k * 0.9; c.move_to(-46, -5.4); c.line_to(-46 + math.cos(a) * 3.6, -5.4 + math.sin(a) * 2.6); c.stroke()
    rrect(c, -24, -10.4, 7.6, 16.8, 1.2); c.set_source_rgb(0.02, 0.02, 0.03); c.fill()
    poly(c, [(-62, 3), (-56, -5), (-50, 4), (-56, 10)]); c.set_source_rgba(0.14, 0.15, 0.16, 0.9); c.fill()                                                                 # the radome stove in
    c.restore()
    label(c, -8, -8.4, "NORTHERN", 5.6, BLUE, a=0.85); soot(c, 50, 0, 30, 0.9); soot(c, 0, r, 26, 0.6)
    c.restore()
    bar(c, 30, gy - 6, 34, gy - 0.8, 1.6, (0.50, 0.52, 0.54)); tyre(c, 36, gy - 3.4, 3.4)                                                                                   # the nose leg, folded under and snapped
    for _ in range(26): gx = rnd.random() * 148; c.set_source_rgba(0.45, 0.46, 0.46, 0.7); poly(c, [(gx, gy - 0.2), (gx + 1 + rnd.random() * 2, gy - 1 - rnd.random() * 1.4), (gx + 3, gy - 0.2)]); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35)


@craft("engine", 76, 44, 38, 41)
def engine(c, rnd, W, H, cx, gy):
    # one engine on its own, a hundred yards short of the rest: the fan, a stub of pylon, a furrow behind it
    contact(c, cx, gy, 36, a=0.5); r = 14; y = gy - r - 0.6
    poly(c, [(44, gy - 0.2), (76, gy - 0.2), (74, gy - 2), (50, gy - 3)]); c.set_source_rgba(0.05, 0.05, 0.05, 0.7); c.fill()
    rrect(c, 6, y - r, 56, r * 2, r * 0.8); skin(c, y - r, y + r, (0.52, 0.54, 0.56))
    c.save(); rrect(c, 6, y - r, 56, r * 2, r * 0.8); c.clip(); c.rectangle(24, y - r, 0.5, r * 2); c.rectangle(44, y - r, 0.5, r * 2); c.set_source_rgba(0, 0, 0, 0.3); c.fill()
    c.rectangle(6, y - 1.4, 60, 2.8); c.set_source_rgb(*BLUE); c.fill(); soot(c, 54, y, 22, 0.85)
    for _ in range(12): c.set_source_rgba(0.1, 0.1, 0.1, 0.5); c.set_line_width(0.4); x = 10 + rnd.random() * 40; c.move_to(x, y + rnd.random() * r); c.rel_line_to(4 + rnd.random() * 8, 1); c.stroke()
    c.restore()
    ell(c, 9, y, 5, r * 0.97); lin(c, 0, y - r, 0, y + r, [(0, (0.80, 0.82, 0.84)), (1, (0.28, 0.28, 0.30))]); c.fill(); ell(c, 10, y, 4, r * 0.82); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()   # the intake lip and the fan, blades bent
    c.save(); ell(c, 10, y, 4, r * 0.82); c.clip()
    for k in range(14): a = k * TAU / 14; c.set_source_rgba(0.50, 0.52, 0.54, 0.8 if k not in (3, 4, 9) else 0.15); c.set_line_width(0.5); c.move_to(10, y); c.line_to(10 + math.cos(a) * 4, y + math.sin(a) * r * 0.82); c.stroke()
    c.restore(); ell(c, 10, y, 1.2, 3.2); lin(c, 0, y - 3, 0, y + 3, [(0, (0.80, 0.82, 0.84)), (1, (0.30, 0.30, 0.32))]); c.fill()
    poly(c, [(28, y - r), (46, y - r), (50, y - r - 7), (40, y - r - 6), (36, y - r - 9), (30, y - r - 5)]); lin(c, 28, y - r - 9, 50, y - r, [(0, (0.56, 0.58, 0.60)), (1, (0.24, 0.25, 0.26))]); c.fill()   # the torn pylon
    poly(c, [(62, y - 8), (70, y - 3), (70, y + 3), (62, y + 8)]); lin(c, 0, y - 8, 0, y + 8, [(0, (0.30, 0.28, 0.26)), (1, (0.08, 0.07, 0.06))]); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35)


def prop4(c, x, y, r, a0):
    # a four-bladed propeller seen from the side and a little in front: blades as thin dark paddles, a spinner
    for k in range(4):
        a = a0 + k * TAU / 4; c.save(); c.translate(x, y); c.scale(0.34, 1); c.rotate(a); rrect(c, -1.5, -r, 3.0, r - 1.6, 1.4); lin(c, -1.5, 0, 1.5, 0, [(0, (0.26, 0.27, 0.28)), (1, (0.06, 0.06, 0.07))]); c.fill(); c.rectangle(-1.5, -r, 3.0, 2.2); c.set_source_rgb(0.70, 0.56, 0.12); c.fill(); c.restore()
    c.save(); c.translate(x - 1.6, y); c.scale(1.5, 1); ball(c, 0, 0, 2.2, (0.30, 0.31, 0.32)); c.restore()


@craft("transport", 310, 112, 155, 108)
def transport(c, rnd, W, H, cx, gy):
    # a four-engined military transport on its wheels: high wing, fat belly, the ramp down at the back and nothing in the hold
    contact(c, cx, gy, 140, a=0.5); od = (0.30, 0.34, 0.26); r = 17; yc = gy - r - 9
    def body():
        c.move_to(14, yc + 4); c.curve_to(15, yc - 6, 30, yc - r, 50, yc - r); c.line_to(214, yc - r); c.curve_to(250, yc - r, 280, yc - r - 4, 302, yc - r - 8); c.curve_to(304, yc - r - 5, 302, yc - r - 2, 298, yc - r)
        c.curve_to(268, yc - 2, 240, yc + r - 2, 218, yc + r); c.line_to(50, yc + r); c.curve_to(30, yc + r, 16, yc + 12, 14, yc + 4); c.close_path()
    poly(c, [(262, yc - r - 2), (286, yc - r - 46), (304, yc - r - 46), (300, yc - r - 4)]); lin(c, 262, yc - r - 46, 304, yc - r, [(0, mul(od, 1.4)), (1, mul(od, 0.6))]); c.fill()                         # the fin, a flash on it
    c.rectangle(287, yc - r - 30, 11, 7); c.set_source_rgb(0.56, 0.14, 0.12); c.fill(); c.rectangle(290.6, yc - r - 30, 3.6, 7); c.set_source_rgb(0.80, 0.80, 0.76); c.fill()
    poly(c, [(270, yc - r - 5), (308, yc - r - 9), (309, yc - r - 6), (282, yc - r - 1)]); lin(c, 270, yc - r - 9, 309, yc - r, [(0, mul(od, 1.3)), (1, mul(od, 0.5))]); c.fill()
    body(); skin(c, yc - r, yc + r, od)
    c.save(); body(); c.clip()
    c.rectangle(0, yc + r * 0.5, 310, r); c.set_source_rgba(0.50, 0.54, 0.56, 0.35); c.fill(); panels(c, rnd, 20, 300, yc - r - 10, yc + r, step=15)
    poly(c, [(22, yc - 6), (38, yc - 10.6), (41, yc - 5), (24, yc - 2)]); c.set_source_rgb(0.04, 0.05, 0.07); c.fill()
    for k in range(3): rrect(c, 44 + k * 5, yc - 10, 3.6, 4.6, 0.6); c.set_source_rgb(0.04, 0.05, 0.07); c.fill()
    for k in range(5): ball(c, 84 + k * 26, yc - 3, 1.9, (0.05, 0.06, 0.08))                                                                                                                             # round cabin ports
    rrect(c, 60, yc - 9, 9, 19, 1.2); c.set_source_rgb(0.02, 0.02, 0.03); c.fill()                                                                                                                        # the crew door, open, steps down
    ball(c, 14.6, yc + 4, 5.4, (0.10, 0.10, 0.11))                                                                                                                                                         # a black radome
    c.restore()
    ell(c, 200, yc - 2, 9, 9); c.set_source_rgb(0.20, 0.26, 0.40); c.fill(); ell(c, 200, yc - 2, 5.4, 5.4); c.set_source_rgb(0.82, 0.80, 0.74); c.fill(); ell(c, 200, yc - 2, 2.2, 2.2); c.set_source_rgb(0.56, 0.14, 0.12); c.fill()   # a roundel
    label(c, 222, yc + 1, "XV 207", 5, (0.84, 0.82, 0.74), a=0.75); label(c, 76, yc + 9.4, "RESCUE", 3.4, (0.84, 0.82, 0.74), a=0.55)
    poly(c, [(64, yc + 10), (69, yc + 10), (66, gy - 0.4), (59, gy - 0.4)]); c.set_source_rgb(0.22, 0.24, 0.20); c.fill()
    poly(c, [(222, yc + r - 1), (262, yc + 2), (276, gy - 0.6), (254, gy - 0.6)]); lin(c, 222, yc, 276, gy, [(0, mul(od, 1.2)), (1, mul(od, 0.45))]); c.fill()                                                # the cargo ramp down, the hold open above it
    poly(c, [(226, yc + r - 2), (258, yc + 3), (252, yc - 4), (228, yc + 6)]); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
    rrect(c, 96, yc + r - 6, 50, 13, 6); skin(c, yc + r - 6, yc + r + 7, mul(od, 0.9))                                                                                                                      # the gear fairing and its wheels
    for wx_ in (108, 134): tyre(c, wx_, gy - 5.6, 5.6)
    bar(c, 40, yc + r - 1, 40, gy - 5, 1.6, (0.50, 0.52, 0.54)); tyre(c, 40, gy - 4.4, 4.4)
    poly(c, [(70, yc - r + 1), (196, yc - r + 1), (206, yc - r - 5), (84, yc - r - 7)]); lin(c, 0, yc - r - 7, 0, yc - r + 1, [(0, mul(od, 1.5)), (1, mul(od, 0.6))]); c.fill()                                # the high wing, seen from just below its leading edge
    for k, ex in enumerate((92, 124, 160, 190)):                                                                                                                                                           # four turboprops slung under it
        y = yc - r + 4 + (1.4 if k in (0, 3) else 0); ln = 30
        rrect(c, ex - 12, y - 4.6, ln, 9.2, 4.4); skin(c, y - 4.6, y + 4.6, mul(od, 0.95)); ell(c, ex - 11.4, y + 1.4, 1.2, 2.2); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
        c.rectangle(ex + 6, y + 2.6, 12, 1.4); c.set_source_rgba(0.04, 0.04, 0.04, 0.8); c.fill()                                                                                                           # the exhaust stain
        if k == 2: bar(c, ex - 13, y, ex - 13, y + 14, 1.0, (0.10, 0.10, 0.10)); c.save(); c.translate(ex - 14, y); c.scale(1.5, 1); ball(c, 0, 0, 2.2, (0.30, 0.31, 0.32)); c.restore(); continue            # one propeller feathered and shed two blades
        prop4(c, ex - 14, y, 15, 0.3 + k * 0.5)
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(26): x = 30 + rnd.random() * 250; y = yc - r + rnd.random() * 10; lin(c, 0, y, 0, y + 16, [(0, (0.06, 0.06, 0.05, 0.4)), (1, (0.06, 0.06, 0.05, 0))]); c.rectangle(x, y, 0.8 + rnd.random() * 1.4, 8 + rnd.random() * 12); c.fill()   # streaks down her sides
    c.restore()
    for (bx, w_) in ((262, 12), (280, 9)): rrect(c, bx, gy - 7, w_, 7, 0.8); lin(c, bx, gy - 7, bx + w_, gy, [(0, (0.40, 0.42, 0.30)), (1, (0.16, 0.17, 0.12))]); c.fill(); c.set_source_rgba(0.86, 0.80, 0.30, 0.7); c.rectangle(bx + 1.4, gy - 4.6, w_ - 2.8, 0.8); c.fill()   # crates at the foot of the ramp
    c.rectangle(52, gy - 3, 8, 3); c.rectangle(146, gy - 3, 8, 3); c.set_source_rgb(0.62, 0.50, 0.14); c.fill()                                                                                             # chocks
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)


def rotorhead(c, x, y, mast, span, droop):
    # a still rotor: the mast, the hub, three blades drooping under their own weight
    c.rectangle(x - 1.6, y - mast, 3.2, mast); lin(c, x - 1.6, 0, x + 1.6, 0, [(0, (0.50, 0.52, 0.54)), (1, (0.16, 0.16, 0.17))]); c.fill()
    for (dx, k) in ((-span, 1.0), (span * 0.92, 1.0), (span * 0.34, 0.5)):
        ex, ey = x + dx, y - mast + droop * k; c.set_line_cap(cairo.LINE_CAP_BUTT)
        c.set_source_rgb(0.06, 0.06, 0.07); c.set_line_width(1.7); c.move_to(x, y - mast - 0.6); c.curve_to(x + dx * 0.4, y - mast - 1.4, x + dx * 0.8, y - mast + droop * k * 0.4, ex, ey); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.16); c.set_line_width(0.4); c.move_to(x, y - mast - 1.3); c.curve_to(x + dx * 0.4, y - mast - 2.1, x + dx * 0.8, y - mast + droop * k * 0.4 - 0.7, ex, ey - 0.7); c.stroke()
        c.set_source_rgb(0.74, 0.58, 0.12); c.set_line_width(1.7); c.move_to(ex - math.copysign(4, dx), ey - 0.3); c.line_to(ex, ey); c.stroke()
    ball(c, x, y - mast - 0.8, 2.6, (0.30, 0.31, 0.32))


@craft("heli", 250, 96, 125, 92)
def heli(c, rnd, W, H, cx, gy):
    # a twin-rotor transport helicopter standing on four wheels, the rear ramp down, rotors still
    contact(c, cx, gy, 110, a=0.5); od = (0.26, 0.30, 0.24); r = 15; yc = gy - r - 9
    def body():
        c.move_to(18, yc + 6); c.curve_to(18, yc - 6, 30, yc - r, 46, yc - r); c.line_to(52, yc - r); c.curve_to(54, yc - r - 9, 62, yc - r - 12, 74, yc - r - 10); c.line_to(86, yc - r); c.line_to(186, yc - r)
        c.curve_to(194, yc - r - 26, 206, yc - r - 30, 222, yc - r - 28); c.line_to(234, yc - r - 6); c.curve_to(236, yc, 232, yc + 8, 222, yc + r - 2); c.line_to(210, yc + r); c.line_to(40, yc + r); c.curve_to(26, yc + r, 18, yc + 14, 18, yc + 6); c.close_path()
    body(); skin(c, yc - r - 28, yc + r, od)
    c.save(); body(); c.clip()
    c.rectangle(0, yc + r * 0.5, 250, r); c.set_source_rgba(0.06, 0.07, 0.06, 0.35); c.fill(); panels(c, rnd, 20, 236, yc - r - 30, yc + r, step=13)
    poly(c, [(21, yc - 3), (34, yc - 11.4), (48, yc - 12.6), (48, yc - 1), (22, yc + 4)]); c.set_source_rgb(0.04, 0.05, 0.07); c.fill()                                                # the glazed nose, in panes
    c.set_source_rgba(0.5, 0.56, 0.6, 0.5); c.set_line_width(0.4); c.move_to(34, yc - 11.4); c.line_to(33, yc + 1.8); c.move_to(22, yc + 4); c.line_to(48, yc - 5); c.stroke()
    c.set_source_rgba(0.7, 0.8, 0.9, 0.16); poly(c, [(24, yc), (33, yc - 9), (36, yc - 9.6), (27, yc + 0.6)]); c.fill()
    for k in range(6): ball(c, 82 + k * 19, yc - 5, 2.2, (0.05, 0.06, 0.08))
    rrect(c, 58, yc - 8, 11, 19, 1.2); c.set_source_rgb(0.02, 0.02, 0.03); c.fill()
    for k in range(5): c.rectangle(198, yc - r - 22 + k * 3, 16, 1.2); c.set_source_rgba(0.03, 0.03, 0.03, 0.8); c.fill()                                                                # engine grilles in the rear pylon
    c.restore()
    rrect(c, 60, yc + r - 9, 132, 10, 4); skin(c, yc + r - 9, yc + r + 1, mul(od, 0.85))                                                                                                 # the long side fairings where the fuel goes
    rrect(c, 196, yc - 14, 26, 9, 4.4); skin(c, yc - 14, yc - 5, mul(od, 0.9)); ell(c, 197, yc - 9.6, 1.6, 3.6); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()                             # an engine pod on the flank
    ell(c, 150, yc - 2, 7, 7); c.set_source_rgb(0.20, 0.26, 0.40); c.fill(); ell(c, 150, yc - 2, 4.2, 4.2); c.set_source_rgb(0.82, 0.80, 0.74); c.fill(); ell(c, 150, yc - 2, 1.8, 1.8); c.set_source_rgb(0.56, 0.14, 0.12); c.fill()
    label(c, 96, yc + 6.6, "ZA 714", 4.4, (0.84, 0.82, 0.74), a=0.7); c.rectangle(170, yc - 6, 9, 9); c.set_source_rgb(0.84, 0.82, 0.76); c.fill(); c.rectangle(173.2, yc - 5, 2.6, 7); c.rectangle(171, yc - 2.8, 7, 2.6); c.set_source_rgb(0.62, 0.14, 0.12); c.fill()   # a red cross patch
    poly(c, [(212, yc + r - 1), (234, yc + 4), (248, gy - 0.6), (228, gy - 0.6)]); lin(c, 212, yc, 248, gy, [(0, mul(od, 1.2)), (1, mul(od, 0.45))]); c.fill(); poly(c, [(214, yc + r - 2), (232, yc + 5), (228, yc - 2), (214, yc + 6)]); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
    for wx_ in (64, 78, 176, 190): bar(c, wx_, yc + r - 1, wx_, gy - 4.6, 1.4, (0.46, 0.48, 0.50)); tyre(c, wx_, gy - 4.2, 4.2)
    rotorhead(c, 66, yc - r - 10, 9, 62, 13); rotorhead(c, 208, yc - r - 28, 8, 66, 14)
    bar(c, 28, yc + 12, 20, yc + 17, 0.8, (0.10, 0.10, 0.10)); ball(c, 96, yc + r + 2, 2.2, (0.90, 0.88, 0.70))                                                                           # a pitot; the searchlight under her belly, out
    c.set_source_rgb(0.62, 0.50, 0.14); c.set_line_width(0.7); c.move_to(120, yc + r); c.curve_to(118, yc + r + 6, 126, gy - 4, 122, gy - 0.8); c.stroke(); ball(c, 122, gy - 1.2, 1.2, (0.56, 0.58, 0.60))   # the winch cable run out on the ground
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(18): x = 30 + rnd.random() * 190; y = yc - r + rnd.random() * 10; lin(c, 0, y, 0, y + 14, [(0, (0.05, 0.05, 0.04, 0.4)), (1, (0.05, 0.05, 0.04, 0))]); c.rectangle(x, y, 0.8 + rnd.random() * 1.2, 8 + rnd.random() * 10); c.fill()
    c.restore()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)


def render(name, art):
    fn, w, h, ax, ay = AIR[name]; S = 3
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, int(round(w * S)), int(round(h * S))); c = cairo.Context(surf); c.scale(S, S)
    fn(c, random.Random(sum(ord(ch) for ch in name) + 7), w, h, ax, ay)
    surf.write_to_png("%s/air_%s@3x.png" % (art, name))


if __name__ == "__main__":
    art = sys.argv[1].rstrip("/")
    for name in (sys.argv[2:] or sorted(AIR)): render(name, art)
