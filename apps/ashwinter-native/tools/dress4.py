# Further rounds of room dressing; pieces register themselves with dress.py's table. Run through dress.py.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress2 import panel, board  # noqa: F401
from dress3 import bar, glass, cabinet, book, bottle  # noqa: F401

WOOD = (0.40, 0.27, 0.15)


def plank(c, rnd, x, y, w, h, col=WOOD, vertical=False):
    # a piece of joinery: lit on its top or left edge, grain along its length
    c.rectangle(x, y, w, h)
    if vertical: lin(c, x, 0, x + w, 0, [(0, mul(col, 1.3)), (0.3, col), (1, mul(col, 0.5))])
    else: lin(c, 0, y, 0, y + h, [(0, mul(col, 1.3)), (0.3, col), (1, mul(col, 0.5))])
    c.fill(); c.save(); c.rectangle(x, y, w, h); c.clip()
    for _ in range(int(max(w, h) / 2.5)):
        c.set_source_rgba(0.12, 0.07, 0.04, 0.3); c.set_line_width(0.22)
        if vertical: gx = x + rnd.random() * w; gy_ = y + rnd.random() * h; c.move_to(gx, gy_); c.rel_line_to((rnd.random() - 0.5) * 0.4, 3 + rnd.random() * 8)
        else: gx = x + rnd.random() * w; gy_ = y + rnd.random() * h; c.move_to(gx, gy_); c.rel_line_to(3 + rnd.random() * 8, (rnd.random() - 0.5) * 0.4)
        c.stroke()
    c.restore()


# ---------------------------------------------------------------- round 9: wood and seats

@piece("chair", 55, 34, 45, 24)
def chair(c, rnd, W, H, cx, gy):
    contact(c, 28, gy, 27)
    c.save(); c.translate(27, gy - 9); c.rotate(-0.1)                                                       # a kitchen chair on its back: the seat upright, two legs in the air, a rail snapped
    for lx, ly in ((-3, -9.4), (-3, 6.4)):                                                                  # legs pointing away from us (left)
        plank(c, rnd, lx - 17, ly, 17, 2.2)
    plank(c, rnd, -15, -9, 1.6, 16, mul(WOOD, 0.85), vertical=True)
    plank(c, rnd, -3.4, -10.6, 3, 20.4, mul(WOOD, 1.1), vertical=True)                                      # the seat, edge on
    plank(c, rnd, -0.4, 7.4, 24, 2.4); plank(c, rnd, -0.4, -10.6, 24, 2.4)                                  # the back's two posts lying along the floor
    for k in range(3): plank(c, rnd, 6 + k * 6, -8.2, 1.6, 15.6, mul(WOOD, 0.9), vertical=True)
    plank(c, rnd, 22, -10.6, 2.6, 20.4, mul(WOOD, 1.15), vertical=True)
    c.restore()
    c.save(); c.translate(44, gy - 1.4); c.rotate(0.3); plank(c, rnd, -5, -1, 10, 1.8, mul(WOOD, 1.2)); c.restore()   # the piece that broke off
    c.set_source_rgb(0.72, 0.60, 0.40); c.move_to(48.4, gy - 0.4); c.line_to(50.6, gy - 1.6); c.line_to(49.2, gy + 0.4); c.close_path(); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35)


@piece("stools", 94, 44, 57, 34)
def stools(c, rnd, W, H, cx, gy):
    contact(c, 60, gy, 36)
    chrome = (0.62, 0.64, 0.66)
    def stool(x):
        ell(c, x, gy - 0.8, 8, 1.6); c.set_source_rgb(0.16, 0.16, 0.17); c.fill(); c.move_to(x - 7.6, gy - 1); c.curve_to(x - 4, gy - 3.4, x - 1.4, gy - 3.6, x - 1.2, gy - 5); c.line_to(x + 1.2, gy - 5); c.curve_to(x + 1.4, gy - 3.6, x + 4, gy - 3.4, x + 7.6, gy - 1); c.close_path(); roundx(c, x - 7.6, x + 7.6, chrome)
        c.rectangle(x - 1.1, gy - 28, 2.2, 23.4); roundx(c, x - 1.1, x + 1.1, chrome, hi=1.6)
        c.set_source_rgb(*mul(chrome, 0.9)); c.set_line_width(0.9); ell(c, x, gy - 11, 5.4, 1.3); c.stroke()   # the foot ring
        rrect(c, x - 7.4, gy - 33, 14.8, 5.4, 2.2); lin(c, 0, gy - 33, 0, gy - 27.6, [(0, (0.66, 0.17, 0.14)), (0.4, (0.50, 0.11, 0.10)), (1, (0.22, 0.05, 0.05))]); c.fill()
        c.rectangle(x - 7.4, gy - 29, 14.8, 1.3); roundx(c, x - 7.4, x + 7.4, chrome, hi=1.7)
        c.set_source_rgba(1, 1, 1, 0.22); c.rectangle(x - 5, gy - 32.4, 7, 0.6); c.fill()
    stool(47); stool(62); stool(77)
    c.set_source_rgb(0.82, 0.72, 0.42); c.move_to(73, gy - 32.6); c.line_to(78, gy - 32.2); c.line_to(76, gy - 31.2); c.close_path(); c.fill()   # stuffing out of a split seat
    c.save(); c.translate(21, gy - 4.4); c.rotate(-TAU / 4 + 0.08)                                           # a fourth lying where it was thrown
    c.rectangle(-1.1, -14, 2.2, 19); roundy(c, -14, 5, chrome)
    c.restore()
    ell(c, 2.4, gy - 4.6, 2.2, 7.2); lin(c, 0, 0, 5, 0, [(0, (0.62, 0.15, 0.13)), (1, (0.26, 0.06, 0.06))]); c.fill()
    ell(c, 38.4, gy - 4.4, 1.6, 4.4); c.set_source_rgb(0.20, 0.20, 0.21); c.fill()
    c.rectangle(4, gy - 5.6, 34, 2.3); roundy(c, gy - 5.6, gy - 3.3, chrome)
    wear(c, rnd, W, H, gy, rust=6, dirt=0.3)


@piece("pew", 81, 55, 40, 50)
def pew(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 41)
    oak = (0.36, 0.23, 0.12)
    plank(c, rnd, 6, gy - 44, 69, 26, mul(oak, 0.85))                                                       # the back, three boards high with a rail on top
    for yy in (gy - 35.4, gy - 27): c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(6, yy, 69, 0.5); c.fill(); c.set_source_rgba(1, 1, 1, 0.08); c.rectangle(6, yy + 0.5, 69, 0.4); c.fill()
    plank(c, rnd, 4, gy - 46.6, 73, 3, mul(oak, 1.25))
    plank(c, rnd, 5, gy - 19.4, 71, 3.4, mul(oak, 1.2))                                                     # the seat, then the dark under it and the kneeler
    c.rectangle(7, gy - 16, 67, 16); c.set_source_rgb(0.05, 0.035, 0.03); c.fill()
    plank(c, rnd, 9, gy - 6, 63, 2.4, mul(oak, 0.7)); c.rectangle(10, gy - 7.2, 61, 1.4); c.set_source_rgb(0.34, 0.10, 0.10); c.fill()
    for ex in (2, 73.5):                                                                                    # shaped ends, a cross cut through each
        c.move_to(ex, gy); c.line_to(ex, gy - 40); c.curve_to(ex, gy - 49, ex + 5.5, gy - 49, ex + 5.5, gy - 40); c.line_to(ex + 5.5, gy); c.close_path(); lin(c, ex, 0, ex + 5.5, 0, [(0, mul(oak, 1.45)), (0.4, mul(oak, 1.1)), (1, mul(oak, 0.5))]); c.fill()
        c.set_source_rgb(0.05, 0.035, 0.03); c.rectangle(ex + 2.3, gy - 40, 0.9, 6); c.fill(); c.rectangle(ex + 1.2, gy - 38.4, 3.1, 0.9); c.fill()
    for k, col in enumerate(((0.40, 0.12, 0.11), (0.14, 0.20, 0.34), (0.40, 0.12, 0.11))):                  # hymn books left on the seat, one open on the floor
        c.save(); c.translate(22 + k * 13, gy - 19.4); c.rotate((k - 1) * 0.08); book(c, rnd, -4, 0, 8, 1.8, col); c.restore()
    c.move_to(46, gy - 0.4); c.line_to(52, gy - 2.6); c.line_to(58, gy - 0.4); c.close_path(); c.set_source_rgb(0.82, 0.78, 0.66); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35); scuffs(c, rnd, 6, gy - 44, 69, 26, 10, col=(0.70, 0.56, 0.38), a=0.4)


@piece("logdesk", 49, 51, 24, 46)
def logdesk(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 25)
    plank(c, rnd, 3, gy - 26, 43, 2.6, mul(WOOD, 1.25))                                                     # a plain table: top, apron with a drawer, four legs
    plank(c, rnd, 5, gy - 23.4, 39, 5, mul(WOOD, 0.85)); c.set_source_rgba(0, 0, 0, 0.45); c.set_line_width(0.3); c.rectangle(16, gy - 22.6, 17, 3.6); c.stroke(); c.arc(24.5, gy - 20.8, 0.7, 0, TAU); c.set_source_rgb(0.62, 0.52, 0.26); c.fill()
    for lx in (5, 41.4): plank(c, rnd, lx, gy - 18.4, 2.6, 18.4, WOOD, vertical=True)
    for lx in (10, 36.6): plank(c, rnd, lx, gy - 18.4, 2, 17, mul(WOOD, 0.55), vertical=True)
    # on it: the open log book with a pen across it, an oil lamp, a mug
    c.move_to(11, gy - 26); c.line_to(12.4, gy - 28.4); c.curve_to(16, gy - 29.4, 19, gy - 28.6, 21, gy - 27.6); c.curve_to(23, gy - 28.6, 26, gy - 29.4, 29.6, gy - 28.4); c.line_to(31, gy - 26); c.close_path(); lin(c, 0, gy - 29.4, 0, gy - 26, [(0, (0.90, 0.87, 0.76)), (1, (0.60, 0.57, 0.48))]); c.fill()
    for k in range(4):
        for sx in (13.4, 22.6): c.set_source_rgba(0.12, 0.12, 0.2, 0.55); c.rectangle(sx, gy - 28.2 + k * 0.5, 6.4 - k * 0.6, 0.2); c.fill()
    c.set_source_rgb(0.08, 0.08, 0.1); c.set_line_width(0.5); c.move_to(18, gy - 28.6); c.line_to(27, gy - 30.4); c.stroke()
    c.rectangle(36, gy - 29.6, 5, 3.6); roundx(c, 36, 41, (0.60, 0.50, 0.22)); c.rectangle(37.4, gy - 31, 2.2, 1.6); roundx(c, 37.4, 39.6, (0.50, 0.42, 0.18))
    c.move_to(36.6, gy - 31); c.curve_to(35, gy - 36, 36.4, gy - 40, 37.6, gy - 41); c.line_to(39.4, gy - 41); c.curve_to(40.6, gy - 40, 42, gy - 36, 40.4, gy - 31); c.close_path(); lin(c, 35, 0, 42, 0, [(0, (0.60, 0.66, 0.66, 0.5)), (0.3, (0.90, 0.94, 0.92, 0.45)), (1, (0.30, 0.34, 0.34, 0.6))]); c.fill()
    c.set_source_rgba(0.10, 0.08, 0.05, 0.6); ell(c, 38.5, gy - 38.6, 1.4, 1.6); c.fill()                   # the chimney smoked black at the top
    c.rectangle(5.4, gy - 30, 4, 4); roundx(c, 5.4, 9.4, (0.74, 0.74, 0.70)); c.set_source_rgb(0.74, 0.74, 0.70); c.set_line_width(0.6); c.arc(9.6, gy - 28, 1.3, -1.2, 1.2); c.stroke()
    ell(c, 30, gy - 0.5, 4, 0.8); c.set_source_rgb(0.80, 0.77, 0.66); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35)


@piece("typewriter", 49, 64, 24, 56)
def typewriter(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 25)
    plank(c, rnd, 3, gy - 27, 43, 2.6, mul(WOOD, 1.2))
    for lx in (5, 41.4): plank(c, rnd, lx, gy - 24.4, 2.6, 24.4, WOOD, vertical=True)
    plank(c, rnd, 7.6, gy - 10, 33.8, 1.8, mul(WOOD, 0.7))
    # the machine: a black body sloping to the keys, the carriage and roller across the top, a sheet still in it
    c.rectangle(18, gy - 50, 12, 12); lin(c, 0, gy - 50, 0, gy - 38, [(0, (0.92, 0.90, 0.82)), (1, (0.70, 0.68, 0.60))]); c.fill()
    for k in range(5): c.set_source_rgba(0.1, 0.1, 0.12, 0.6); c.rectangle(19.4, gy - 48 + k * 1.6, 9 - (k % 2) * 2.4, 0.3); c.fill()
    c.rectangle(9, gy - 40.4, 31, 2.6); roundy(c, gy - 40.4, gy - 37.8, (0.10, 0.10, 0.11), hi=2.4)
    for kx in (8, 39.4): c.arc(kx + 0.8, gy - 39.1, 1.9, 0, TAU); c.set_source_rgb(0.14, 0.14, 0.15); c.fill()
    c.set_source_rgb(0.7, 0.7, 0.7); c.set_line_width(0.5); c.move_to(9, gy - 40); c.line_to(5.6, gy - 43.4); c.stroke()
    c.move_to(12, gy - 37.8); c.line_to(37, gy - 37.8); c.line_to(40, gy - 27); c.line_to(9, gy - 27); c.close_path(); lin(c, 9, gy - 38, 40, gy - 27, [(0, (0.24, 0.25, 0.27)), (0.4, (0.11, 0.115, 0.125)), (1, (0.04, 0.04, 0.05))]); c.fill()
    ell(c, 24.5, gy - 35.4, 8, 1.6); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()                           # the type basket
    for k in range(13): a = TAU / 2 + (k + 0.5) * TAU / 2 / 13; c.set_source_rgba(0.6, 0.6, 0.62, 0.7); c.set_line_width(0.2); c.move_to(24.5, gy - 35); c.line_to(24.5 + math.cos(a) * 7.4, gy - 35.4 + math.sin(a) * 1.5); c.stroke()
    for row in range(3):                                                                                    # three rows of round keys
        for k in range(10 - row): x = 11.6 + row * 1.2 + k * 2.75; y = gy - 32.4 + row * 1.9; c.arc(x, y, 0.85, 0, TAU); c.set_source_rgb(0.84, 0.82, 0.74); c.fill(); c.arc(x, y, 0.55, 0, TAU); c.set_source_rgb(0.10, 0.10, 0.10); c.fill()
    c.rectangle(14, gy - 27.9, 21, 0.9); c.set_source_rgb(0.5, 0.5, 0.5); c.fill()
    for k, (px, py, a) in enumerate(((12, gy - 2, 0.3), (22, gy - 1.4, -0.4), (33, gy - 2.6, 0.7), (40, gy - 0.8, -0.1))):   # sheets screwed up and thrown down
        g = cairo.RadialGradient(px - 0.8, py - 1, 0.2, px, py, 3); g.add_color_stop_rgb(0, 0.92, 0.90, 0.82); g.add_color_stop_rgb(1, 0.52, 0.50, 0.44)
        c.save(); c.translate(px, py); c.rotate(a); c.move_to(-2.6, 0.6); c.line_to(-1.4, -2); c.line_to(0.8, -2.4); c.line_to(2.6, -0.8); c.line_to(2, 1.6); c.line_to(-0.8, 2); c.close_path(); c.restore(); c.set_source(g); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)
