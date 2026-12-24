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


# ---------------------------------------------------------------- round 10: shops and the bar

def counter(c, rnd, x, y0, w, gy, col, top=(0.30, 0.30, 0.31), panels=3):
    # a shop counter: a worktop with a lit edge, a front in panels, a kick board
    plank(c, rnd, x, y0 + 2.6, w, gy - y0 - 2.6, col, vertical=False)
    pw = (w - 4) / panels
    for i in range(panels):
        px = x + 2 + i * pw
        c.set_source_rgba(0, 0, 0, 0.4); c.set_line_width(0.4); c.rectangle(px + 1, y0 + 6, pw - 2, gy - y0 - 12); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.08); c.rectangle(px + 1.4, y0 + 6.4, pw - 2.8, 0.4); c.fill()
    c.rectangle(x, gy - 3, w, 3); c.set_source_rgb(0.05, 0.04, 0.03); c.fill()
    c.rectangle(x - 1.4, y0, w + 2.8, 2.8); lin(c, 0, y0, 0, y0 + 2.8, [(0, mul(top, 1.7)), (0.3, top), (1, mul(top, 0.5))]); c.fill()
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(x, y0 + 2.8, w, 1.4); c.fill()


@piece("till", 64, 61, 32, 57)
def till(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 33)
    counter(c, rnd, 3, gy - 34, 58, gy, (0.26, 0.22, 0.18), top=(0.42, 0.40, 0.36))
    # the register: a keyboard sloping up to a pop-up display, the drawer out and empty
    rx = 18.0
    c.move_to(rx, gy - 34); c.line_to(rx + 22, gy - 34); c.line_to(rx + 22, gy - 46); c.line_to(rx + 12, gy - 46); c.line_to(rx, gy - 39); c.close_path(); lin(c, rx, gy - 46, rx + 22, gy - 34, [(0, (0.36, 0.37, 0.39)), (1, (0.13, 0.13, 0.14))]); c.fill()
    for k in range(12): kx = rx + 2.4 + (k % 4) * 2.6 + (k // 4) * 1.2; ky = gy - 37.2 - (k // 4) * 2.1; c.rectangle(kx, ky, 2, 1.3); c.set_source_rgb(*[(0.84, 0.82, 0.74), (0.84, 0.82, 0.74), (0.84, 0.82, 0.74), (0.62, 0.18, 0.14)][k % 4]); c.fill()
    c.rectangle(rx + 11, gy - 53, 12, 7); lin(c, 0, gy - 53, 0, gy - 46, [(0, (0.24, 0.25, 0.26)), (1, (0.10, 0.10, 0.11))]); c.fill(); c.rectangle(rx + 12.2, gy - 51.8, 9.6, 4.4); c.set_source_rgb(0.05, 0.09, 0.07); c.fill()
    c.set_source_rgba(0.6, 0.72, 0.78, 0.15); c.move_to(rx + 13, gy - 47.4); c.line_to(rx + 16, gy - 51.8); c.line_to(rx + 18, gy - 51.8); c.line_to(rx + 15, gy - 47.4); c.close_path(); c.fill()
    c.rectangle(rx - 9, gy - 33.6, 20, 4); lin(c, 0, gy - 33.6, 0, gy - 29.6, [(0, (0.30, 0.31, 0.33)), (1, (0.12, 0.12, 0.13))]); c.fill()
    c.rectangle(rx - 8, gy - 34.4, 18, 1.2); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    for k in range(4): c.set_source_rgb(0.20, 0.20, 0.21); c.rectangle(rx - 4 + k * 4, gy - 34.4, 0.4, 1.2); c.fill()
    c.set_source_rgb(0.80, 0.78, 0.70); c.move_to(rx + 14, gy - 46); c.curve_to(rx + 14.6, gy - 50, rx + 10.4, gy - 53, rx + 8, gy - 56); c.line_to(rx + 9.4, gy - 56.4); c.curve_to(rx + 12, gy - 53, rx + 16, gy - 50, rx + 15.6, gy - 46); c.close_path(); c.fill()   # a curl of till roll
    c.rectangle(46, gy - 38.4, 9, 4.4); roundx(c, 46, 55, (0.62, 0.16, 0.13))                               # a charity tin, and coins nobody wants on the floor
    for _ in range(7): ell(c, 8 + rnd.random() * 48, gy - 0.2 + rnd.random(), 0.9, 0.4); c.set_source_rgb(0.68, 0.58, 0.30); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35); scuffs(c, rnd, 4, gy - 28, 56, 24, 10, col=(0.6, 0.55, 0.48), a=0.35)


@piece("showcase", 66, 88, 32.4, 83)
def showcase(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 33)
    plank(c, rnd, 4, gy - 36, 58, 36, (0.22, 0.14, 0.09)); c.set_source_rgba(0, 0, 0, 0.4); c.set_line_width(0.4)
    for k in range(2): c.rectangle(6 + k * 28, gy - 32, 26, 27); c.stroke()
    c.rectangle(4, gy - 3, 58, 3); c.set_source_rgb(0.04, 0.03, 0.02); c.fill()
    # the glass case on top: a velvet floor, stands with almost nothing left on them, a pane starred by a hammer, another gone
    c.rectangle(6, gy - 78, 54, 42); c.set_source_rgb(0.05, 0.05, 0.07); c.fill()
    c.rectangle(6, gy - 40, 54, 4); lin(c, 0, gy - 40, 0, gy - 36, [(0, (0.36, 0.10, 0.12)), (1, (0.16, 0.04, 0.05))]); c.fill()
    c.rectangle(6, gy - 58, 54, 0.8); c.set_source_rgba(0.7, 0.8, 0.84, 0.5); c.fill()
    for sx, sy, hh in ((14, gy - 40, 9), (30, gy - 40, 12), (46, gy - 40, 7), (20, gy - 58, 8), (42, gy - 58, 10)):   # busts and stands
        c.rectangle(sx - 0.5, sy - hh, 1, hh); c.set_source_rgb(0.30, 0.30, 0.31); c.fill(); ell(c, sx, sy - hh, 2.6, 3.2); c.set_source_rgb(0.12, 0.10, 0.11); c.fill(); ell(c, sx, sy, 3, 0.8); c.set_source_rgb(0.24, 0.24, 0.25); c.fill()
    c.set_source_rgb(0.86, 0.74, 0.34); c.set_line_width(0.4); ell(c, 30, gy - 50.4, 2.2, 2.6, 0.3, 2.8); c.stroke(); c.arc(30, gy - 47.6, 0.7, 0, TAU); c.fill()   # one chain and a pendant they missed
    c.save(); c.rectangle(6, gy - 78, 27, 42); c.clip()                                                     # left pane: whole but starred
    c.set_source_rgba(0.55, 0.68, 0.74, 0.14); c.paint(); c.set_source_rgba(1, 1, 1, 0.12); c.move_to(8, gy - 36); c.line_to(22, gy - 78); c.line_to(27, gy - 78); c.line_to(13, gy - 36); c.close_path(); c.fill()
    sx, sy = 20.0, gy - 60.0; c.set_source_rgba(0.88, 0.94, 0.96, 0.75); c.set_line_width(0.25)
    for k in range(10): a = k * TAU / 10 + rnd.random() * 0.3; ln = 6 + rnd.random() * 16; c.move_to(sx, sy); c.line_to(sx + math.cos(a) * ln, sy + math.sin(a) * ln); c.stroke()
    for r_ in (2.4, 5): c.arc(sx, sy, r_, rnd.random() * 2, 3 + rnd.random() * 2); c.stroke()
    c.restore()
    c.set_source_rgba(0.70, 0.82, 0.88, 0.55)                                                               # right pane: teeth in the frame, the rest on the floor
    for k in range(6): bx = 33.6 + k * 4.4; c.move_to(bx, gy - 36.2); c.line_to(bx + 4.4, gy - 36.2); c.line_to(bx + 2 + rnd.random() * 2, gy - 39 - rnd.random() * 6); c.close_path(); c.fill()
    c.move_to(60, gy - 78); c.line_to(52, gy - 78); c.line_to(60, gy - 66); c.close_path(); c.fill()
    for x in (4.6, 32.2, 59.4): c.rectangle(x, gy - 79, 1.8, 43.4); roundx(c, x, x + 1.8, (0.62, 0.52, 0.26), hi=1.6)   # brass corner posts and rails
    for y in (gy - 80, gy - 37.4): c.rectangle(4, y, 58, 1.8); roundy(c, y, y + 1.8, (0.62, 0.52, 0.26), hi=1.6)
    for _ in range(18): c.set_source_rgba(0.75, 0.86, 0.92, 0.7); c.save(); c.translate(30 + rnd.random() * 34, gy - 0.3 + rnd.random() * 1.4); c.rotate(rnd.random() * 3); c.rectangle(0, 0, 0.6 + rnd.random() * 1.6, 0.4); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)


@piece("trolley", 45, 47, 23, 43)
def trolley(c, rnd, W, H, cx, gy):
    contact(c, cx + 2, gy, 22)
    wire = (0.60, 0.62, 0.64)
    bx0, bx1, by0, by1 = 9.0, 41.0, 14.0, 30.0
    for k in range(9): t = k / 8; c.set_source_rgba(0.38, 0.40, 0.42, 0.55); c.set_line_width(0.3); c.move_to(bx0 + 2 + t * (bx1 - bx0 - 3), by0 + 1); c.line_to(bx0 + 5 + t * (bx1 - bx0 - 9), by1 - 1); c.stroke()
    def tube(pts, wd, col=wire):
        for i in range(len(pts) - 1): bar(c, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], wd, col)
    tube([(4.6, 7), (8, 14), (13, gy - 5), (39, gy - 4)], 1.0); tube([(13.6, gy - 6.4), (38, gy - 7.4), (39, gy - 4)], 0.7)
    for wx in (15, 37): ell(c, wx, gy - 1.8, 1.8, 1.8); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); c.arc(wx, gy - 1.8, 0.6, 0, TAU); c.set_source_rgb(0.5, 0.5, 0.5); c.fill()
    for k in range(11):
        t = k / 10; x0 = bx0 + t * (bx1 - bx0); x1 = bx0 + 3.4 + t * (bx1 - bx0 - 7)
        c.set_source_rgb(0.20, 0.21, 0.22); c.set_line_width(0.65); c.move_to(x0, by0 - 0.6 * t); c.line_to(x1, by1 + 0.6 - 0.6 * t); c.stroke(); c.set_source_rgb(*wire); c.set_line_width(0.38); c.move_to(x0, by0 - 0.6 * t); c.line_to(x1, by1 + 0.6 - 0.6 * t); c.stroke()
    for kk in (0.34, 0.66): bar(c, bx0 + 3.4 * kk, by0 + (by1 - by0) * kk, bx1 - 3.6 * kk, by0 - 0.6 + (by1 - by0) * kk, 0.4, wire, 0.2)
    tube([(bx0, by0), (bx1, by0 - 0.6), (bx1 - 3.6, by1), (bx0 + 3.4, by1 + 0.6), (bx0, by0)], 0.8); tube([(8, 14), (bx0, by0)], 0.8)
    bar(c, 2.4, 6, 6.6, 8, 1.5, (0.58, 0.13, 0.11), 0.3)
    # what is in it now: tins, a gallon jug, a coat thrown over the end
    for k, col in enumerate(((0.62, 0.16, 0.13), (0.70, 0.58, 0.16), (0.24, 0.42, 0.28))):
        x = 15 + k * 4.4; c.rectangle(x, by1 - 6.4 - (k % 2), 3.6, 5.4); roundx(c, x, x + 3.6, col); c.set_source_rgba(1, 1, 1, 0.6); c.rectangle(x + 0.6, by1 - 4.6 - (k % 2), 2.4, 1.2); c.fill()
    rrect(c, 29, by0 - 2.6, 6.4, 12, 1.4); lin(c, 29, 0, 35.4, 0, [(0, (0.60, 0.72, 0.80, 0.7)), (0.3, (0.86, 0.92, 0.96, 0.6)), (1, (0.30, 0.40, 0.48, 0.8))]); c.fill(); c.rectangle(30.8, by0 - 4.2, 2.8, 1.8); c.set_source_rgb(0.20, 0.36, 0.62); c.fill()
    c.move_to(34, by0 - 1.6); c.curve_to(37, by0 - 5, 41, by0 - 4.4, 42.4, by0 - 1); c.line_to(43, by0 + 9); c.curve_to(41, by0 + 11, 40, by0 + 8, 38.4, by0 + 10); c.line_to(34.4, by0 + 3); c.close_path(); lin(c, 34, by0 - 5, 43, by0 + 10, [(0, (0.36, 0.32, 0.22)), (1, (0.14, 0.12, 0.08))]); c.fill()
    wear(c, rnd, W, H, gy, rust=10, dirt=0.3)


@piece("shelfjars", 50, 31, 25, 104)
def shelfjars(c, rnd, W, H, cx, gy):
    sy = 24.0
    g = cairo.LinearGradient(0, sy + 2.4, 0, sy + 7); g.add_color_stop_rgba(0, 0, 0, 0, 0.35); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.rectangle(3, sy + 2.4, 44, 4.6); c.fill()   # the shelf's shade on the wall
    for bx in (8, 40):                                                                                      # two iron brackets with a scroll
        c.set_source_rgb(0.14, 0.14, 0.15); c.set_line_width(0.9); c.move_to(bx, sy + 2); c.line_to(bx, sy + 6.6); c.stroke(); c.move_to(bx, sy + 6.4); c.curve_to(bx + 3, sy + 6, bx + 4.6, sy + 4, bx + 5, sy + 2.2); c.stroke()
    plank(c, rnd, 2, sy, 46, 2.4, mul(WOOD, 1.15))
    def jar(x, w, h, stuff, level, lid=(0.62, 0.52, 0.26)):
        rrect(c, x, sy - h, w, h, 1.2); lin(c, x, 0, x + w, 0, [(0, (0.62, 0.72, 0.74, 0.45)), (0.3, (0.90, 0.95, 0.95, 0.38)), (1, (0.32, 0.42, 0.44, 0.6))]); c.fill()
        if level > 0: c.save(); rrect(c, x + 0.4, sy - h + 0.4, w - 0.8, h - 0.8, 1); c.clip(); c.rectangle(x, sy - h * level, w, h); lin(c, x, 0, x + w, 0, [(0, mul(stuff, 0.9)), (0.3, mul(stuff, 1.3)), (1, mul(stuff, 0.45))]); c.fill(); c.restore()
        c.set_source_rgba(1, 1, 1, 0.5); c.rectangle(x + w * 0.22, sy - h + 1.6, 0.4, h - 3.4); c.fill()
        c.rectangle(x - 0.3, sy - h - 1.4, w + 0.6, 1.8); roundx(c, x, x + w, lid, hi=1.6)
    jar(4, 7, 12, (0.62, 0.44, 0.20), 0.7); jar(12.4, 6, 9.4, (0.30, 0.42, 0.20), 0.45); jar(19.6, 7.4, 13.4, (0.56, 0.18, 0.14), 0.85, lid=(0.30, 0.31, 0.33))
    jar(35.4, 6.4, 10.4, (0.74, 0.70, 0.60), 0.25); jar(42.4, 5, 8, (0.40, 0.26, 0.14), 0.0, lid=(0.30, 0.31, 0.33))
    c.rectangle(21, sy - 8.4, 4.6, 3.4); c.set_source_rgb(0.86, 0.83, 0.74); c.fill(); c.set_source_rgba(0.1, 0.1, 0.1, 0.6); c.rectangle(21.6, sy - 7.4, 3.2, 0.3); c.fill(); c.rectangle(21.6, sy - 6.4, 2.2, 0.3); c.fill()
    c.save(); c.translate(31.6, sy - 3); c.rotate(TAU / 4); rrect(c, -3, -4.6, 6, 9.2, 1.2); c.restore(); lin(c, 0, sy - 6, 0, sy, [(0, (0.86, 0.92, 0.92, 0.45)), (1, (0.34, 0.44, 0.46, 0.6))]); c.fill()   # one on its side, empty
    wear(c, rnd, W, 28, 28, rust=0, dirt=0.0)


@piece("bar", 97, 74, 48, 69)
def barcounter(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 49)
    counter(c, rnd, 3, gy - 38, 91, gy, (0.30, 0.17, 0.10), top=(0.40, 0.25, 0.13), panels=5)
    c.rectangle(5, gy - 9, 87, 1.6); roundy(c, gy - 9, gy - 7.4, (0.66, 0.54, 0.24), hi=1.6)               # the brass foot rail on its stanchions
    for sx in (12, 48, 84): c.rectangle(sx, gy - 9, 1.2, 6); c.set_source_rgb(0.40, 0.32, 0.14); c.fill()
    for k, px in enumerate((16, 24, 32)):                                                                   # three beer pumps: brass pillars, china handles pulled to different angles
        c.rectangle(px - 1.3, gy - 46, 2.6, 8); roundx(c, px - 1.3, px + 1.3, (0.66, 0.54, 0.24), hi=1.6)
        c.save(); c.translate(px, gy - 46); c.rotate((-0.5, 0.05, 0.35)[k]); rrect(c, -1.5, -14, 3, 14, 1.4); lin(c, -1.5, 0, 1.5, 0, [(0, (0.86, 0.84, 0.78)), (0.3, (1, 1, 0.96)), (1, (0.46, 0.44, 0.40))]); c.fill()
        c.rectangle(-1.5, -10, 3, 3.4); c.set_source_rgb(*[(0.56, 0.14, 0.12), (0.14, 0.24, 0.42), (0.18, 0.36, 0.22)][k]); c.fill(); c.restore()
        c.set_source_rgb(0.66, 0.54, 0.24); c.set_line_width(0.7); c.move_to(px + 1.2, gy - 42); c.line_to(px + 3.6, gy - 42); c.line_to(px + 3.6, gy - 40.6); c.stroke()
    bottle(c, 46, gy - 38, 14, (0.16, 0.34, 0.20), label=(0.82, 0.78, 0.62)); bottle(c, 51, gy - 38, 12.4, (0.36, 0.22, 0.10), fill=0.3); bottle(c, 78, gy - 38, 15, (0.56, 0.64, 0.66), r=1.7, label=(0.62, 0.20, 0.16))
    for gx, tip in ((58, 0), (63, 0), (70, 1)):                                                             # glasses: two standing, one knocked over in what it held
        c.save(); c.translate(gx, gy - 38)
        if tip: c.translate(2, -1.6); c.rotate(TAU / 4)
        c.move_to(-1.8, -6.4); c.line_to(1.8, -6.4); c.line_to(1.4, 0); c.line_to(-1.4, 0); c.close_path(); lin(c, -1.8, 0, 1.8, 0, [(0, (0.70, 0.80, 0.84, 0.5)), (0.3, (0.95, 0.98, 0.98, 0.45)), (1, (0.36, 0.46, 0.50, 0.6))]); c.fill(); c.restore()
    ell(c, 74, gy - 37.6, 5, 0.7); c.set_source_rgba(0.50, 0.34, 0.10, 0.55); c.fill()
    c.rectangle(84, gy - 40.4, 7, 2.4); c.set_source_rgb(0.80, 0.78, 0.70); c.fill()                        # a bar towel
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35); scuffs(c, rnd, 4, gy - 32, 89, 22, 14, col=(0.66, 0.50, 0.34), a=0.35)


# ---------------------------------------------------------------- round 11: the workshop and the building site

@piece("generator", 107, 110, 46.5, 104)
def generator(c, rnd, W, H, cx, gy):
    contact(c, 48, gy, 50)
    green = (0.16, 0.30, 0.20)
    bar(c, 8, gy - 6, 8, gy - 70, 2.4, (0.20, 0.20, 0.21)); bar(c, 8, gy - 70, 20, gy - 82, 2.4, (0.20, 0.20, 0.21)); bar(c, 20, gy - 82, 30, gy - 82, 3.2, (0.08, 0.08, 0.08), 0.15)   # the pull handle, a rubber grip
    c.rectangle(6, gy - 8, 82, 5); lin(c, 0, gy - 8, 0, gy - 3, [(0, (0.24, 0.24, 0.25)), (1, (0.08, 0.08, 0.09))]); c.fill()                   # the skid, on rubber feet
    for fx in (10, 78): rrect(c, fx, gy - 3.4, 8, 3.4, 1); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
    rrect(c, 12, gy - 52, 44, 44, 2); lin(c, 12, gy - 52, 56, gy - 8, [(0, mul(green, 1.5)), (0.5, green), (1, mul(green, 0.45))]); c.fill()     # the engine cover, louvred
    for k in range(8): c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(16, gy - 46 + k * 4, 24, 1.3); c.fill(); c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(16, gy - 44.7 + k * 4, 24, 0.4); c.fill()
    c.rectangle(44, gy - 48, 9, 14); c.set_source_rgb(0.08, 0.09, 0.09); c.fill()                                                              # the panel: two sockets, a breaker, a lamp that is out
    for k in range(2): c.arc(48.5, gy - 44.4 + k * 5, 1.7, 0, TAU); c.set_source_rgb(0.74, 0.72, 0.64); c.fill(); c.arc(48.5, gy - 44.4 + k * 5, 0.5, 0, TAU); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
    c.arc(48.5, gy - 36, 0.9, 0, TAU); c.set_source_rgb(0.16, 0.26, 0.16); c.fill()
    c.set_source_rgba(0.86, 0.80, 0.30, 0.9); c.move_to(18, gy - 12); c.line_to(26, gy - 12); c.line_to(22, gy - 18.4); c.close_path(); c.fill(); c.set_source_rgb(0.06, 0.06, 0.06); c.rectangle(21.6, gy - 16.4, 0.8, 2.6); c.fill()
    rrect(c, 22, gy - 66, 26, 14, 3); lin(c, 0, gy - 66, 0, gy - 52, [(0, (0.72, 0.20, 0.16)), (0.5, (0.52, 0.12, 0.10)), (1, (0.24, 0.05, 0.05))]); c.fill()   # the red tank on top, its cap off beside it
    c.rectangle(32, gy - 68.4, 5, 2.6); roundx(c, 32, 37, (0.20, 0.20, 0.21)); ell(c, 34.5, gy - 68.4, 2.5, 0.7); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    c.set_source_rgba(1, 1, 1, 0.22); c.rectangle(25, gy - 64.4, 15, 0.7); c.fill()
    rrect(c, 58, gy - 44, 28, 36, 3); lin(c, 58, gy - 44, 86, gy - 8, [(0, (0.46, 0.48, 0.52)), (0.5, (0.28, 0.30, 0.33)), (1, (0.11, 0.12, 0.13))]); c.fill()   # the alternator end: a cast housing, a fan guard
    c.arc(72, gy - 24, 10.4, 0, TAU); c.set_source_rgb(0.07, 0.07, 0.08); c.fill()
    for k in range(5): c.set_source_rgb(0.42, 0.44, 0.47); c.set_line_width(0.6); c.arc(72, gy - 24, 2 + k * 2, 0, TAU); c.stroke()
    for k in range(6): a = k * TAU / 6; c.move_to(72, gy - 24); c.line_to(72 + math.cos(a) * 10.4, gy - 24 + math.sin(a) * 10.4); c.stroke()
    c.rectangle(60, gy - 70, 3.6, 26); roundx(c, 60, 63.6, (0.26, 0.24, 0.22)); c.rectangle(58.6, gy - 74, 6.4, 5); roundx(c, 58.6, 65, (0.20, 0.18, 0.17))   # the exhaust stack, sooted
    c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(1.2); c.set_line_cap(cairo.LINE_CAP_ROUND); c.move_to(86, gy - 16); c.curve_to(94, gy - 14, 92, gy - 2, 104, gy - 1.4); c.stroke()   # the lead out across the floor
    c.rectangle(92, gy - 12, 9, 12); roundx(c, 92, 101, (0.56, 0.14, 0.11)); c.rectangle(95, gy - 14.6, 3, 2.8); c.set_source_rgb(0.16, 0.16, 0.16); c.fill()   # an empty fuel can beside it
    ell(c, 40, gy + 0.4, 14, 1.0); c.set_source_rgba(0.04, 0.04, 0.05, 0.6); c.fill()                                                         # oil under it
    wear(c, rnd, W, H, gy, rust=18, dirt=0.4); scuffs(c, rnd, 12, gy - 52, 44, 44, 12)


@piece("cementmixer", 80, 82, 38.2, 78)
def cementmixer(c, rnd, W, H, cx, gy):
    contact(c, 38, gy, 38)
    yel = (0.72, 0.52, 0.10)
    bar(c, 12, gy - 3, 30, gy - 26, 2.0, yel); bar(c, 60, gy - 9, 44, gy - 26, 2.0, yel); bar(c, 10, gy - 3, 26, gy - 3, 2.0, yel)   # an A frame on a foot and two wheels
    for wx in (58, 66): ell(c, wx, gy - 8, 8, 8); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); c.arc(wx, gy - 8, 3.4, 0, TAU); c.set_source_rgb(*mul(yel, 0.8)); c.fill()
    bar(c, 28, gy - 26, 60, gy - 26, 2.4, yel)
    rrect(c, 52, gy - 44, 20, 18, 2); lin(c, 52, gy - 44, 72, gy - 26, [(0, (0.34, 0.35, 0.37)), (1, (0.11, 0.11, 0.12))]); c.fill()   # the motor box, louvred, its lead trailing
    for k in range(4): c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(55, gy - 40 + k * 3, 12, 1); c.fill()
    c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(0.9); c.move_to(72, gy - 30); c.curve_to(80, gy - 28, 74, gy - 4, 79, gy - 1); c.stroke()
    c.save(); c.translate(34, gy - 48); c.rotate(-0.5)                                                     # the drum, tipped: belly, ring gear, a mouth crusted with set cement
    c.move_to(-17, 14); c.curve_to(-24, 0, -20, -20, -9, -27); c.line_to(9, -27); c.curve_to(20, -20, 24, 0, 17, 14); c.curve_to(8, 20, -8, 20, -17, 14); c.close_path()
    lin(c, -22, 0, 22, 0, [(0, mul(yel, 0.8)), (0.28, mul(yel, 1.35)), (0.6, yel), (1, mul(yel, 0.4))]); c.fill_preserve(); c.save(); c.clip()
    for _ in range(24): c.set_source_rgba(0.66, 0.64, 0.58, 0.55); ell(c, (rnd.random() - 0.5) * 36, -20 + rnd.random() * 34, 1 + rnd.random() * 3, 0.8 + rnd.random() * 2); c.fill()   # splashes of cement dried on it
    lin(c, 0, 4, 0, 20, [(0, (0, 0, 0, 0)), (1, (0, 0, 0, 0.35))]); c.paint(); c.restore()
    c.rectangle(-21, -3, 42, 3.4); roundx(c, -21, 21, (0.24, 0.24, 0.25), hi=1.8)
    for k in range(14): c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(-20 + k * 3, -3, 0.9, 3.4); c.fill()
    ell(c, 0, -27, 9.4, 3); c.set_source_rgb(0.62, 0.60, 0.55); c.fill(); ell(c, 0, -27, 7.2, 2.1); c.set_source_rgb(0.06, 0.06, 0.06); c.fill()
    c.restore()
    bar(c, 34, gy - 34, 34, gy - 26, 2.2, (0.30, 0.30, 0.31))
    bar(c, 22, gy - 54, 6, gy - 62, 1.4, (0.30, 0.30, 0.31)); c.arc(5, gy - 62.4, 2, 0, TAU); c.set_source_rgb(0.08, 0.08, 0.08); c.fill()   # the tipping lever
    c.move_to(2, gy); c.curve_to(6, gy - 7, 16, gy - 8, 22, gy); c.close_path(); lin(c, 0, gy - 8, 0, gy, [(0, (0.62, 0.60, 0.55)), (1, (0.30, 0.29, 0.26))]); c.fill()   # what was in it, tipped and set hard
    wear(c, rnd, W, H, gy, rust=14, dirt=0.35)


@piece("girder", 85, 53, 41, 5)
def girder(c, rnd, W, H, cx, gy):
    for hx in (12, 73):                                                                                     # slung from above on two chains with hooks
        c.set_source_rgb(0.16, 0.16, 0.17); c.set_line_width(1.8); c.move_to(hx, 0); c.line_to(hx, 34); c.stroke(); c.set_source_rgb(0.56, 0.57, 0.58); c.set_line_width(1.2); c.set_dash([1.8, 1.0]); c.move_to(hx, 0); c.line_to(hx, 34); c.stroke(); c.set_dash([])
        c.set_source_rgb(0.5, 0.51, 0.52); c.set_line_width(1.3); c.arc(hx, 35.6, 2.4, -0.4, TAU / 2 + 0.6); c.stroke()
    red = (0.42, 0.13, 0.10)                                                                                 # an I beam in red oxide: flanges lit on top, the web in shade between them
    c.rectangle(2, 37, 81, 3); lin(c, 0, 37, 0, 40, [(0, mul(red, 1.7)), (1, mul(red, 0.8))]); c.fill()
    c.rectangle(3, 40, 79, 8); lin(c, 0, 40, 0, 48, [(0, mul(red, 0.45)), (0.5, mul(red, 0.9)), (1, mul(red, 0.7))]); c.fill()
    c.rectangle(2, 48, 81, 3); lin(c, 0, 48, 0, 51, [(0, mul(red, 1.25)), (1, mul(red, 0.4))]); c.fill()
    for k in range(9): c.set_source_rgb(*mul(red, 1.5)); c.arc(8 + k * 8.6, 44, 0.8, 0, TAU); c.fill(); c.set_source_rgba(0, 0, 0, 0.4); c.arc(8.3 + k * 8.6, 44.3, 0.8, 0, TAU); c.fill()
    for sx in (30, 56): c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(sx, 40, 0.8, 8); c.fill()
    c.set_source_rgba(0.90, 0.88, 0.80, 0.7); c.select_font_face("Liberation Sans Narrow", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(4.6); c.move_to(34, 46.2); c.show_text("B 14"); c.new_path()   # chalked by the erector
    wear(c, rnd, W, H, 52, rust=22, dirt=0.0)


@piece("rebar", 80, 78, 40, 55)
def rebar(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 40)
    for k in range(7):                                                                                      # a bundle lying on two timbers, wired; ends ragged, some bent
        y = gy - 5 - (k % 3) * 2.2 - (k // 3) * 1.4; x0 = 3 + rnd.random() * 5; x1 = 72 + rnd.random() * 6
        bar(c, x0, y, x1, y + (rnd.random() - 0.5) * 1.2, 1.5, (0.36, 0.20, 0.13), 0.25)
        for r_ in range(int((x1 - x0) / 2.2)): c.set_source_rgba(0.12, 0.06, 0.04, 0.5); c.rectangle(x0 + r_ * 2.2, y - 0.75, 0.5, 1.5); c.fill()   # the ribs rolled into each bar
    for tx in (16, 60): c.rectangle(tx, gy - 3, 5, 3); c.set_source_rgb(0.26, 0.19, 0.11); c.fill(); c.set_source_rgb(0.5, 0.5, 0.5); c.set_line_width(0.5); ell(c, tx + 2.5, gy - 6.4, 4.6, 4.4); c.stroke()
    for k, (x, hh) in enumerate(((10, 44), (24, 52), (38, 36), (52, 48), (66, 40))):                        # starter bars standing out of the slab, capped so nobody is spiked
        lean = (rnd.random() - 0.5) * 3
        bar(c, x, gy - 8, x + lean, gy - 8 - hh, 1.5, (0.34, 0.19, 0.12), 0.25)
        for r_ in range(int(hh / 2.2)): c.set_source_rgba(0.12, 0.06, 0.04, 0.5); c.rectangle(x + lean * r_ * 2.2 / hh - 0.75, gy - 8 - r_ * 2.2, 1.5, 0.5); c.fill()
        if k != 2: rrect(c, x + lean - 2.4, gy - 8 - hh - 3, 4.8, 4.4, 1.4); lin(c, 0, gy - 11 - hh, 0, gy - 6.6 - hh, [(0, (0.92, 0.60, 0.14)), (1, (0.50, 0.28, 0.05))]); c.fill()
    wear(c, rnd, W, H, gy, rust=10, dirt=0.3)


@piece("hosereel", 57, 93, 36, 93)
def hosereel(c, rnd, W, H, cx, gy):
    rx, ry, R = 34.0, 22.0, 18.0
    g = cairo.RadialGradient(rx + 3, ry + 4, 8, rx + 3, ry + 4, 26); g.add_color_stop_rgba(0, 0, 0, 0, 0.4); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.arc(rx + 3, ry + 4, 26, 0, TAU); c.fill()
    c.arc(rx, ry, R, 0, TAU); lin(c, rx - R, ry - R, rx + R, ry + R, [(0, (0.70, 0.16, 0.13)), (1, (0.28, 0.06, 0.05))]); c.fill()   # the red drum on the wall, the flat hose wound on it
    for k in range(6):
        r_ = R - 2.4 - k * 2.2; c.set_source_rgb(*mul((0.78, 0.72, 0.56), 1 - k * 0.07)); c.set_line_width(1.7); c.arc(rx, ry, r_, 0, TAU); c.stroke(); c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.3); c.arc(rx, ry, r_ - 0.9, 0, TAU); c.stroke()
    c.arc(rx, ry, 3.6, 0, TAU); lin(c, rx - 4, ry - 4, rx + 4, ry + 4, [(0, (0.80, 0.80, 0.78)), (1, (0.34, 0.34, 0.33))]); c.fill()
    c.set_source_rgba(1, 1, 1, 0.3); c.set_line_width(0.6); c.arc(rx, ry, R - 0.8, 3.5, 4.7); c.stroke()
    c.rectangle(4, 12, 13, 9); c.set_source_rgb(0.72, 0.14, 0.12); c.fill(); c.set_source_rgb(0.95, 0.93, 0.88); c.select_font_face("Liberation Sans Narrow", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(3.6); c.move_to(5.2, 18); c.show_text("FIRE"); c.new_path()
    pts = [(rx - R + 1.5, ry + 4)]                                                                          # a length pulled off and left hanging to the floor, the brass nozzle on the end
    for k in range(1, 13): t = k / 12; pts.append((rx - R + 1.5 - math.sin(t * 5) * 4 - t * 3, ry + 4 + t * 62))
    c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_line_join(cairo.LINE_JOIN_ROUND)
    for col, wd in (((0.30, 0.27, 0.20), 2.6), ((0.76, 0.70, 0.54), 1.9)):
        c.set_source_rgb(*col); c.set_line_width(wd); c.move_to(*pts[0])
        for p in pts[1:]: c.line_to(*p)
        c.stroke()
    ex, ey = pts[-1]; c.save(); c.translate(ex, ey); c.rotate(0.5); c.rectangle(-1.3, 0, 2.6, 6); roundx(c, -1.3, 1.3, (0.70, 0.56, 0.24), hi=1.6); c.rectangle(-0.8, 6, 1.6, 2.4); c.set_source_rgb(0.5, 0.4, 0.16); c.fill(); c.restore()
    wear(c, rnd, W, H, 93, rust=8, dirt=0.0)


# ---------------------------------------------------------------- round 12: the ward and the kitchen

@piece("ivstand", 27, 95, 13, 91)
def ivstand(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 12, 0.35)
    steel = (0.66, 0.68, 0.70)
    for a in range(5):                                                                                      # five castor legs, seen from the side so they overlap
        dx = math.cos(a * TAU / 5 + 0.4) * 10.5; bar(c, cx, gy - 5, cx + dx, gy - 2.2, 1.1, steel); c.arc(cx + dx, gy - 1.3, 1.3, 0, TAU); c.set_source_rgb(0.06, 0.06, 0.06); c.fill()
    bar(c, cx, gy - 5, cx, gy - 52, 1.8, steel); bar(c, cx, gy - 52, cx, gy - 84, 1.1, steel)              # the pole in two sections, the clamp between
    c.rectangle(cx - 1.6, gy - 54, 3.2, 3.4); roundx(c, cx - 1.6, cx + 1.6, (0.20, 0.20, 0.21)); c.arc(cx + 2.4, gy - 52.4, 1.1, 0, TAU); c.set_source_rgb(0.12, 0.12, 0.12); c.fill()
    c.set_source_rgb(*steel); c.set_line_width(0.7); c.set_line_cap(cairo.LINE_CAP_ROUND)
    for s_ in (-1, 1): c.move_to(cx, gy - 84); c.curve_to(cx + s_ * 3, gy - 88, cx + s_ * 7, gy - 88, cx + s_ * 7, gy - 84.4); c.stroke()
    bx = cx - 7.0                                                                                           # a bag on one hook, nearly empty, its line coiled down to nothing
    c.set_source_rgba(0.8, 0.8, 0.8, 0.9); c.set_line_width(0.3); c.move_to(bx, gy - 84.4); c.line_to(bx, gy - 81.4); c.stroke()
    rrect(c, bx - 3.4, gy - 81.6, 6.8, 13, 1.6); lin(c, bx - 3.4, 0, bx + 3.4, 0, [(0, (0.72, 0.82, 0.86, 0.55)), (0.3, (0.94, 0.98, 0.98, 0.5)), (1, (0.40, 0.50, 0.54, 0.65))]); c.fill()
    c.rectangle(bx - 3, gy - 72, 6, 3); c.set_source_rgba(0.80, 0.74, 0.44, 0.55); c.fill()
    c.rectangle(bx - 2.2, gy - 79.6, 4.4, 3.4); c.set_source_rgba(1, 1, 1, 0.75); c.fill(); c.set_source_rgba(0.1, 0.2, 0.5, 0.7); c.rectangle(bx - 1.6, gy - 78.8, 3.2, 0.3); c.fill(); c.rectangle(bx - 1.6, gy - 77.8, 2.2, 0.3); c.fill()
    c.rectangle(bx - 0.6, gy - 68.6, 1.2, 2.6); c.set_source_rgba(0.85, 0.9, 0.9, 0.7); c.fill()
    c.set_source_rgba(0.84, 0.90, 0.90, 0.85); c.set_line_width(0.3); c.move_to(bx, gy - 66); c.curve_to(bx - 3, gy - 50, bx + 6, gy - 40, bx + 2, gy - 28); c.curve_to(bx - 2, gy - 18, bx + 9, gy - 16, bx + 6, gy - 22); c.stroke()
    c.rectangle(bx + 0.8, gy - 44, 2, 3); c.set_source_rgb(0.24, 0.40, 0.62); c.fill()
    wear(c, rnd, W, H, gy, rust=4, dirt=0.25)


@piece("wheelchair", 43, 56, 21, 51)
def wheelchair(c, rnd, W, H, cx, gy):
    contact(c, 20, gy, 21)
    steel = (0.60, 0.62, 0.64)
    wx, wy, R = 16.0, gy - 15.0, 15.0                                                                       # the big wheel: tyre, push rim, spokes
    c.set_source_rgb(0.06, 0.06, 0.07); c.set_line_width(2.0); c.arc(wx, wy, R - 1, 0, TAU); c.stroke()
    c.set_source_rgb(*steel); c.set_line_width(0.6); c.arc(wx, wy, R - 3.4, 0, TAU); c.stroke(); c.set_line_width(0.5); c.arc(wx, wy, R - 5.2, 0, TAU); c.stroke()
    for k in range(18): a = k * TAU / 18; c.set_source_rgba(0.66, 0.67, 0.68, 0.7); c.set_line_width(0.22); c.move_to(wx + math.cos(a + 0.3) * 1.6, wy + math.sin(a + 0.3) * 1.6); c.line_to(wx + math.cos(a) * (R - 3.6), wy + math.sin(a) * (R - 3.6)); c.stroke()
    c.arc(wx, wy, 1.8, 0, TAU); c.set_source_rgb(0.30, 0.30, 0.31); c.fill()
    bar(c, 9, gy - 46, 9, gy - 14, 1.5, steel); bar(c, 9, gy - 46, 4.6, gy - 47.6, 1.8, (0.07, 0.07, 0.07), 0.15)   # the back post and its push handle
    bar(c, 9, gy - 21, 32, gy - 21, 1.5, steel); bar(c, 32, gy - 21, 35.4, gy - 6, 1.4, steel); bar(c, 9, gy - 29.4, 27, gy - 29.4, 1.2, steel); bar(c, 27, gy - 29.4, 27, gy - 21, 1.2, steel)
    rrect(c, 9.6, gy - 44, 2.6, 21, 1); lin(c, 9.6, 0, 12.2, 0, [(0, (0.14, 0.22, 0.36)), (1, (0.06, 0.10, 0.18))]); c.fill()                # sling back and seat in blue vinyl, the seat split
    rrect(c, 10, gy - 23.4, 21, 2.6, 1); lin(c, 0, gy - 23.4, 0, gy - 20.8, [(0, (0.20, 0.30, 0.48)), (1, (0.07, 0.11, 0.20))]); c.fill()
    c.set_source_rgb(0.80, 0.74, 0.50); c.move_to(20, gy - 23.4); c.line_to(24, gy - 23.4); c.line_to(22, gy - 22); c.close_path(); c.fill()
    rrect(c, 12, gy - 31, 13, 1.8, 0.9); c.set_source_rgb(0.08, 0.08, 0.09); c.fill()                                                         # the arm pad
    cw = 36.0; c.set_source_rgb(0.06, 0.06, 0.07); c.arc(cw, gy - 3.6, 3.6, 0, TAU); c.fill(); c.arc(cw, gy - 3.6, 1.4, 0, TAU); c.set_source_rgb(*steel); c.fill()   # the front castor, and a footplate hanging down
    bar(c, 33.6, gy - 13, 38.4, gy - 8.4, 1.1, steel); c.save(); c.translate(38.6, gy - 8); c.rotate(0.5); c.rectangle(-0.6, 0, 6, 1.4); c.set_source_rgb(0.16, 0.16, 0.17); c.fill(); c.restore()
    c.move_to(12, gy - 30); c.curve_to(14, gy - 34, 22, gy - 33, 25, gy - 30); c.line_to(26, gy - 22); c.curve_to(22, gy - 20, 14, gy - 22, 11.4, gy - 21.4); c.close_path()   # a hospital blanket left in it
    lin(c, 0, gy - 34, 0, gy - 20, [(0, (0.62, 0.74, 0.74)), (1, (0.26, 0.34, 0.34))]); c.fill()
    for k in range(3): c.set_source_rgba(0, 0, 0, 0.22); c.set_line_width(0.4); c.move_to(14.6 + k * 3.6, gy - 32.4); c.curve_to(15.6 + k * 3.6, gy - 28, 14 + k * 3.6, gy - 25, 15 + k * 3.6, gy - 21.6); c.stroke()
    wear(c, rnd, W, H, gy, rust=7, dirt=0.3)


@piece("examtable", 64, 52, 35, 48)
def examtable(c, rnd, W, H, cx, gy):
    contact(c, 33, gy, 32)
    steel = (0.66, 0.68, 0.70)
    ell(c, 30, gy - 1.2, 14, 1.6); c.set_source_rgb(0.22, 0.22, 0.23); c.fill(); c.rectangle(16, gy - 3, 28, 1.8); roundy(c, gy - 3, gy - 1.2, steel)   # a heavy round foot and a hydraulic column with its pedal
    c.rectangle(26, gy - 22, 8, 19); roundx(c, 26, 34, steel); c.rectangle(27.4, gy - 14, 5.2, 11); roundx(c, 27.4, 32.6, mul(steel, 0.7))
    bar(c, 34, gy - 5, 44, gy - 3.4, 1.2, (0.20, 0.20, 0.21)); rrect(c, 43, gy - 4.6, 6, 2, 0.8); c.set_source_rgb(0.08, 0.08, 0.08); c.fill()
    c.rectangle(6, gy - 24.6, 52, 2.6); roundy(c, gy - 24.6, gy - 22, steel)
    c.move_to(4, gy - 24.6); c.line_to(44, gy - 24.6); c.line_to(44, gy - 29.4); c.line_to(4, gy - 29.4); c.close_path(); lin(c, 0, gy - 29.4, 0, gy - 24.6, [(0, (0.20, 0.34, 0.36)), (1, (0.08, 0.14, 0.16))]); c.fill()   # green padded top, the head section raised
    c.move_to(44, gy - 24.6); c.line_to(60, gy - 35); c.line_to(61, gy - 39.4); c.line_to(44, gy - 29.4); c.close_path(); lin(c, 44, gy - 39, 61, gy - 25, [(0, (0.22, 0.38, 0.40)), (1, (0.08, 0.15, 0.17))]); c.fill()
    c.set_source_rgba(1, 1, 1, 0.16); c.rectangle(5, gy - 29.4, 38, 0.5); c.fill()
    c.move_to(8, gy - 29.4); c.line_to(40, gy - 29.4); c.line_to(40, gy - 30.2); c.line_to(8, gy - 30.2); c.close_path(); c.set_source_rgba(0.90, 0.90, 0.86, 0.85); c.fill()   # the paper sheet off its roll, torn and trailing to the floor
    c.move_to(8, gy - 30.2); c.curve_to(4, gy - 26, 5, gy - 14, 2.4, gy - 4); c.line_to(6, gy - 3); c.curve_to(8, gy - 14, 8, gy - 24, 10, gy - 29.6); c.close_path(); lin(c, 2, 0, 10, 0, [(0, (0.92, 0.92, 0.88)), (1, (0.60, 0.60, 0.56))]); c.fill()
    c.rectangle(46, gy - 26.4, 10, 4.6); roundy(c, gy - 26.4, gy - 21.8, (0.88, 0.88, 0.84))
    ell(c, 22, gy - 30.4, 5, 0.6); c.set_source_rgba(0.34, 0.07, 0.06, 0.6); c.fill()
    rrect(c, 50, gy - 9, 9, 9, 1); lin(c, 50, 0, 59, 0, [(0, mul(steel, 1.2)), (1, mul(steel, 0.4))]); c.fill(); ell(c, 54.5, gy - 9, 4.5, 1); c.set_source_rgb(0.10, 0.10, 0.10); c.fill()   # a pedal bin, knocked askew
    wear(c, rnd, W, H, gy, rust=5, dirt=0.3)


@piece("oven", 64, 118, 32, 114)
def oven(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 33)
    iron = (0.20, 0.21, 0.22)
    c.rectangle(26, 2, 9, gy - 78); roundx(c, 26, 35, (0.26, 0.26, 0.27)); c.rectangle(25, gy - 84, 11, 3); roundx(c, 25, 36, (0.18, 0.18, 0.19))   # the flue up through the ceiling
    rrect(c, 4, gy - 76, 56, 76, 1.6); lin(c, 4, 0, 60, 0, [(0, mul(iron, 0.9)), (0.2, mul(iron, 1.6)), (0.6, iron), (1, mul(iron, 0.45))]); c.fill()   # a baker's deck oven: two decks, each with a drop door and a window
    c.rectangle(3, gy - 78, 58, 3); roundy(c, gy - 78, gy - 75, (0.34, 0.35, 0.36))
    for i, y in enumerate((gy - 70, gy - 42)):
        open_ = i == 1
        c.rectangle(8, y, 48, 22); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
        if open_:                                                                                           # the lower door down: the dark deck, a tray of burnt loaves left in it
            for k in range(4): ell(c, 16 + k * 10.6, y + 16.4, 4.4, 2.4); lin(c, 0, y + 14, 0, y + 19, [(0, (0.24, 0.15, 0.08)), (1, (0.06, 0.04, 0.03))]); c.fill()
            c.rectangle(10, y + 18.6, 44, 1); c.set_source_rgb(0.30, 0.30, 0.31); c.fill()
            c.move_to(8, y + 22); c.line_to(56, y + 22); c.line_to(59, y + 27); c.line_to(5, y + 27); c.close_path(); lin(c, 0, y + 22, 0, y + 27, [(0, (0.40, 0.41, 0.42)), (1, (0.16, 0.16, 0.17))]); c.fill()
        else:
            c.rectangle(8, y, 48, 22); lin(c, 0, y, 0, y + 22, [(0, mul(iron, 1.5)), (1, mul(iron, 0.7))]); c.fill()
            rrect(c, 14, y + 5, 36, 10, 1); c.set_source_rgb(0.03, 0.03, 0.04); c.fill(); c.set_source_rgba(0.6, 0.7, 0.75, 0.12); c.move_to(16, y + 15); c.line_to(24, y + 5); c.line_to(29, y + 5); c.line_to(21, y + 15); c.close_path(); c.fill()
            c.rectangle(12, y + 1.6, 40, 1.6); roundy(c, y + 1.6, y + 3.2, (0.70, 0.71, 0.72))
            c.save(); c.set_operator(cairo.OPERATOR_ATOP); g = cairo.LinearGradient(0, y - 8, 0, y + 2); g.add_color_stop_rgba(0, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0, 0, 0, 0.55); c.set_source(g); c.rectangle(8, y - 8, 48, 10); c.fill(); c.restore()   # soot licked up above the door
    for k in range(4):                                                                                      # a row of dials and a thermometer along the foot
        x = 12 + k * 9; g = cairo.RadialGradient(x - 0.6, gy - 9.6, 0.3, x, gy - 9, 2.6); g.add_color_stop_rgb(0, 0.70, 0.70, 0.68); g.add_color_stop_rgb(1, 0.16, 0.16, 0.16); c.arc(x, gy - 9, 2.5, 0, TAU); c.set_source(g); c.fill()
        c.set_source_rgb(0.9, 0.9, 0.86); c.set_line_width(0.4); c.move_to(x, gy - 9); c.line_to(x + math.cos(k * 1.3 + 2) * 2, gy - 9 + math.sin(k * 1.3 + 2) * 2); c.stroke()
    c.arc(52, gy - 9, 3.2, 0, TAU); c.set_source_rgb(0.86, 0.85, 0.80); c.fill(); c.set_source_rgb(0.6, 0.12, 0.1); c.set_line_width(0.4); c.move_to(52, gy - 9); c.line_to(49.8, gy - 7.6); c.stroke()
    for fx in (6, 52): c.rectangle(fx, gy - 3, 6, 3); c.set_source_rgb(0.06, 0.06, 0.06); c.fill()
    wear(c, rnd, W, H, gy, rust=12, dirt=0.35); scuffs(c, rnd, 5, gy - 74, 54, 60, 14)
    for _ in range(18): c.set_source_rgba(0.86, 0.84, 0.78, 0.5); c.arc(6 + rnd.random() * 52, gy - 0.2 + rnd.random() * 1.2, 0.3 + rnd.random() * 0.5, 0, TAU); c.fill()   # flour on the floor


@piece("churn", 25, 45, 12, 41)
def churn(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 12)
    alu = (0.62, 0.64, 0.65)
    def body(): c.move_to(cx - 8.4, gy); c.line_to(cx - 8.4, gy - 24); c.curve_to(cx - 8.4, gy - 30, cx - 4.6, gy - 30, cx - 4.6, gy - 34); c.line_to(cx + 4.6, gy - 34); c.curve_to(cx + 4.6, gy - 30, cx + 8.4, gy - 30, cx + 8.4, gy - 24); c.line_to(cx + 8.4, gy); c.close_path()
    body(); roundx(c, cx - 8.4, cx + 8.4, alu, hi=1.45, lo=0.36)
    for y in (gy - 22, gy - 2.4): c.rectangle(cx - 8.8, y, 17.6, 1.6); roundx(c, cx - 8.8, cx + 8.8, mul(alu, 1.05), hi=1.6); c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(cx - 8.4, y + 1.6, 16.8, 0.5); c.fill()
    c.rectangle(cx - 6, gy - 38, 12, 4.4); roundx(c, cx - 6, cx + 6, mul(alu, 1.1), hi=1.5); ell(c, cx, gy - 38, 6, 1.1); c.set_source_rgb(0.74, 0.76, 0.77); c.fill()   # the mushroom lid, a handle either side
    for s_ in (-1, 1): c.set_source_rgb(0.30, 0.31, 0.32); c.set_line_width(0.8); c.arc(cx + s_ * 8.6, gy - 26.6, 2.4, -TAU / 4 if s_ > 0 else TAU / 4, TAU / 4 if s_ > 0 else TAU * 0.75); c.stroke()
    c.save(); body(); c.clip()
    g = cairo.RadialGradient(cx - 3, gy - 12, 0.5, cx - 3, gy - 12, 6); g.add_color_stop_rgba(0, 0, 0, 0, 0.4); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.paint()   # a dent
    c.set_source_rgba(1, 1, 1, 0.16); c.set_line_width(0.5); c.arc(cx - 3, gy - 12, 4.4, 0.5, 2.2); c.stroke()
    c.set_source_rgba(0.90, 0.90, 0.86, 0.6); c.move_to(cx + 2, gy - 34); c.curve_to(cx + 3, gy - 26, cx + 1.4, gy - 18, cx + 3, gy - 10); c.line_to(cx + 4.4, gy - 10); c.curve_to(cx + 3.4, gy - 18, cx + 5, gy - 26, cx + 4, gy - 34); c.close_path(); c.fill()   # milk ran down it and dried
    c.restore()
    wear(c, rnd, W, H, gy, rust=4, dirt=0.35)
