# Round: the clinic and the lab, the cinema, the toy shop and the observatory. Pieces register themselves with dress.py's table.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress3 import bar  # noqa: F401
from dress5 import ball, wheel  # noqa: F401

WOOD = (0.34, 0.21, 0.12)
STEEL = (0.60, 0.62, 0.64)


def label(c, x, y, s, size, col=(0.06, 0.06, 0.06), a=0.9, bold=True, italic=False):
    c.set_source_rgba(col[0], col[1], col[2], a); c.select_font_face("sans", cairo.FONT_SLANT_ITALIC if italic else cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD if bold else cairo.FONT_WEIGHT_NORMAL)
    c.set_font_size(size); c.move_to(x, y); c.show_text(s); c.new_path()


def disc(c, cx, gy, r, col=STEEL):
    # a round floor plate seen a little from above
    ell(c, cx, gy - 1.2, r, r * 0.14); c.set_source_rgb(*mul(col, 0.3)); c.fill(); c.rectangle(cx - r, gy - 3, r * 2, 1.8); roundx(c, cx - r, cx + r, col); ell(c, cx, gy - 3, r, r * 0.14); c.set_source_rgb(*mul(col, 1.2)); c.fill()


@piece("dentalchair", 79, 84, 43, 79)
def dentalchair(c, rnd, W, H, cx, gy):
    contact(c, cx - 4, gy, 30); teal = (0.24, 0.48, 0.46)
    disc(c, 38, gy, 15); c.rectangle(34, gy - 22, 8, 19); roundx(c, 34, 42, STEEL); c.rectangle(32.6, gy - 9, 10.8, 5); roundx(c, 32.6, 43.4, mul(STEEL, 0.7))
    # the chair laid back: leg rest, seat, back and a round headrest, all in cracked teal
    def pad(x0, y0, x1, y1, th):
        a = math.atan2(y1 - y0, x1 - x0); ln = math.hypot(x1 - x0, y1 - y0); c.save(); c.translate(x0, y0); c.rotate(a); rrect(c, 0, -th, ln, th, th * 0.45); roundy(c, -th, 0, teal, hi=1.5, lo=0.4)
        for k in range(1, int(ln / 6)): c.set_source_rgba(0, 0, 0, 0.25); c.rectangle(k * 6, -th, 0.4, th); c.fill()
        c.restore()
    pad(44, gy - 22, 62, gy - 14, 4.4); pad(26, gy - 22, 46, gy - 22, 5); pad(6, gy - 38, 28, gy - 22, 5)
    c.save(); c.translate(5, gy - 41); c.rotate(0.6); rrect(c, -5, -3, 9, 6, 2.6); roundy(c, -3, 3, mul(teal, 0.9), hi=1.5); c.restore()
    c.rectangle(24, gy - 23, 24, 2); roundy(c, gy - 23, gy - 21, mul(STEEL, 0.6)); bar(c, 30, gy - 30, 44, gy - 30, 1.4, STEEL); bar(c, 44, gy - 30, 44, gy - 26, 1.0, STEEL)   # arm rest
    c.set_source_rgba(0.86, 0.80, 0.62, 0.9); c.move_to(14, gy - 33.6); c.line_to(20, gy - 29.4); c.line_to(15, gy - 30.4); c.close_path(); c.fill()   # a split in the back
    # the post with its lamp on a jointed arm, and the tray of instruments swung out over the seat
    c.rectangle(55, gy - 70, 2.4, 67); roundx(c, 55, 57.4, STEEL, hi=1.5); disc(c, 56, gy, 6)
    bar(c, 56, gy - 68, 40, gy - 76, 1.3, STEEL); bar(c, 40, gy - 76, 30, gy - 70, 1.3, STEEL); ball(c, 40, gy - 76, 1.4, mul(STEEL, 0.7))
    c.save(); c.translate(27, gy - 68); c.rotate(-0.5); ell(c, 0, 0, 7, 3.4); lin(c, -7, -3, 7, 3, [(0, (0.86, 0.86, 0.84)), (1, (0.40, 0.40, 0.40))]); c.fill(); ell(c, 0.6, 1, 5.4, 2.2); lin(c, -5, 0, 5, 2, [(0, (0.26, 0.28, 0.26)), (1, (0.60, 0.62, 0.56))]); c.fill(); c.restore()
    bar(c, 56, gy - 46, 68, gy - 44, 1.2, STEEL); rrect(c, 60, gy - 44, 17, 2, 0.6); roundy(c, gy - 44, gy - 42, (0.74, 0.76, 0.78))
    for k, (ix, ln) in enumerate(((62, 5), (64.4, 6.4), (66.8, 4.4), (69.4, 6), (72, 5))): bar(c, ix, gy - 44.6, ix + 0.8, gy - 44.6 - ln, 0.5, (0.80, 0.82, 0.84), hi=0.5)
    c.set_source_rgb(0.10, 0.10, 0.11); c.set_line_width(0.6); c.move_to(63, gy - 42); c.curve_to(60, gy - 30, 66, gy - 24, 62, gy - 16); c.stroke()   # a drill on its hose, hanging
    bar(c, 62, gy - 16, 61, gy - 11, 0.9, (0.80, 0.82, 0.84))
    rrect(c, 60, gy - 12, 10, 12, 1.2); lin(c, 60, 0, 70, 0, [(0, (0.86, 0.86, 0.84)), (1, (0.44, 0.44, 0.44))]); c.fill(); ell(c, 65, gy - 12, 5, 1.2); c.set_source_rgb(0.14, 0.16, 0.16); c.fill()   # the spittoon bowl on a stand
    c.set_source_rgba(0.40, 0.08, 0.07, 0.7); ell(c, 64, gy - 12, 2, 0.5); c.fill()
    wear(c, rnd, W, H, gy, rust=8, dirt=0.25)


@piece("labbench", 72, 71, 36, 67)
def labbench(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 36); frame = (0.22, 0.23, 0.25); T = gy - 34
    for lx in (5, 63): c.rectangle(lx, T, 3, 34); roundx(c, lx, lx + 3, frame, hi=1.7)
    c.rectangle(6, gy - 10, 60, 1.8); roundy(c, gy - 10, gy - 8.2, frame); c.rectangle(2, T - 3, 68, 3.4); roundy(c, T - 3, T + 0.4, (0.10, 0.10, 0.11), hi=2.6)   # a black resin top
    c.set_source_rgba(1, 1, 1, 0.10); c.rectangle(2, T - 3, 68, 0.5); c.fill()
    rrect(c, 10, gy - 18, 17, 8, 0.8); lin(c, 10, gy - 18, 27, gy - 10, [(0, (0.50, 0.40, 0.26)), (1, (0.24, 0.18, 0.11))]); c.fill(); label(c, 11.4, gy - 12.6, "SAMPLES", 2.6, (0.08, 0.06, 0.04))
    rrect(c, 36, gy - 21, 9, 11, 1); roundx(c, 36, 45, (0.62, 0.52, 0.16)); ell(c, 40.5, gy - 21, 4.5, 1); c.set_source_rgb(0.40, 0.33, 0.10); c.fill(); label(c, 38, gy - 13.6, "!", 5, (0.06, 0.06, 0.06))   # a drum with a hazard mark

    def glassware(kind, x, liquid, level):
        y = T - 3
        c.save()
        if kind == "flask":
            def path(): c.move_to(x - 1.3, y - 16); c.line_to(x + 1.3, y - 16); c.line_to(x + 1.3, y - 10); c.line_to(x + 5.4, y - 0.6); c.curve_to(x + 5.6, y, x - 5.6, y, x - 5.4, y - 0.6); c.line_to(x - 1.3, y - 10); c.close_path()
        elif kind == "beaker":
            def path(): rrect(c, x - 4, y - 10, 8, 10, 0.8)
        else:
            def path(): rrect(c, x - 1.3, y - 15, 2.6, 15, 1.3)
        path(); c.clip()
        c.rectangle(x - 6, y - level, 12, level); c.set_source_rgba(liquid[0], liquid[1], liquid[2], 0.85); c.fill(); c.set_source_rgba(1, 1, 1, 0.3); c.rectangle(x - 6, y - level, 12, 0.4); c.fill()
        c.restore()
        path(); c.set_source_rgba(0.80, 0.90, 0.92, 0.18); c.fill_preserve(); c.set_source_rgba(0.86, 0.94, 0.96, 0.7); c.set_line_width(0.35); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.5); c.set_line_width(0.3); c.move_to(x - (3.2 if kind != "tube" else 0.6), y - 2); c.line_to(x - (1.6 if kind != "tube" else 0.6), y - 8); c.stroke()
    glassware("flask", 12, (0.30, 0.62, 0.26), 6); glassware("beaker", 24, (0.66, 0.50, 0.14), 4)
    c.rectangle(31, T - 9, 13, 1.2); c.set_source_rgb(*WOOD); c.fill(); c.rectangle(31, T - 4.6, 13, 1.6); c.fill()   # a rack of tubes, one cracked and empty
    for k, col in enumerate(((0.62, 0.14, 0.12), (0.30, 0.34, 0.62), (0.2, 0.2, 0.2), (0.62, 0.14, 0.12))): glassware("tube", 33 + k * 3.2, col, 0 if k == 2 else 5 + k)
    glassware("flask", 52, (0.34, 0.16, 0.40), 3)
    # a retort stand with a clamp, a burner under it, long cold
    c.rectangle(58, T - 4.4, 11, 1.4); c.set_source_rgb(0.14, 0.14, 0.15); c.fill(); c.rectangle(66, T - 31, 1, 27); roundx(c, 66, 67, STEEL, hi=1.6); bar(c, 66.5, T - 24, 59, T - 24, 0.9, STEEL); c.set_source_rgb(0.50, 0.52, 0.54); c.set_line_width(0.7); c.arc(57.6, T - 24, 2, 0.6, TAU - 0.6); c.stroke()
    rrect(c, 59.6, T - 10, 2.4, 5.6, 0.5); roundx(c, 59.6, 62, (0.70, 0.56, 0.24)); c.set_source_rgb(0.56, 0.16, 0.12); c.set_line_width(0.7); c.move_to(60.8, T - 4.6); c.curve_to(54, T - 1, 50, T - 5, 48, T - 3); c.stroke()
    c.rectangle(14, T - 3.6, 14, 0.6); c.set_source_rgba(0.90, 0.90, 0.84, 0.9); c.fill(); c.set_source_rgba(0.30, 0.62, 0.26, 0.5); ell(c, 8, T - 2.8, 5, 0.6); c.fill()   # a notebook; a spill dried on the top and down the leg
    c.rectangle(5.6, T, 1.2, 14); lin(c, 0, T, 0, T + 14, [(0, (0.30, 0.62, 0.26, 0.5)), (1, (0.30, 0.62, 0.26, 0))]); c.fill()
    c.set_source_rgba(0.80, 0.90, 0.92, 0.7)
    for _ in range(9): gx = 44 + rnd.random() * 18; c.move_to(gx, gy - 0.2); c.rel_line_to(0.9 + rnd.random(), -0.6 - rnd.random() * 0.5); c.rel_line_to(0.5, 0.6); c.close_path(); c.fill()
    wear(c, rnd, W, H, gy, rust=6, dirt=0.25)


@piece("optable", 74, 116, 40, 110)
def optable(c, rnd, W, H, cx, gy):
    contact(c, cx - 6, gy, 30)
    disc(c, 34, gy, 16); c.rectangle(30, gy - 30, 8, 27); roundx(c, 30, 38, STEEL); c.rectangle(31.4, gy - 20, 5.2, 17); roundx(c, 31.4, 36.6, mul(STEEL, 0.7)); bar(c, 38, gy - 6, 47, gy - 4, 1.2, (0.20, 0.20, 0.21))
    c.rectangle(4, gy - 33.4, 60, 3.4); roundy(c, gy - 33.4, gy - 30, STEEL)   # the table top and its thin green mattress
    rrect(c, 3, gy - 38, 62, 5, 1.6); roundy(c, gy - 38, gy - 33, (0.20, 0.36, 0.36), hi=1.5)
    # someone under a sheet: the shape of a head, a chest, feet; one hand out from under; a dark stain soaked through
    c.move_to(5, gy - 38); c.curve_to(5, gy - 46, 14, gy - 46, 16, gy - 42); c.curve_to(24, gy - 47, 38, gy - 44, 50, gy - 42); c.curve_to(54, gy - 47, 60, gy - 46, 62, gy - 38); c.close_path()
    lin(c, 0, gy - 47, 0, gy - 38, [(0, (0.92, 0.92, 0.88)), (0.5, (0.74, 0.74, 0.70)), (1, (0.44, 0.44, 0.42))]); c.fill()
    c.set_source_rgba(0, 0, 0, 0.14); c.set_line_width(0.4)
    for fx in (20, 28, 36, 44): c.move_to(fx, gy - 44); c.curve_to(fx + 1, gy - 42, fx - 1, gy - 40, fx + 0.6, gy - 38); c.stroke()
    g = cairo.RadialGradient(32, gy - 42, 0.5, 32, gy - 42, 7); g.add_color_stop_rgba(0, 0.36, 0.05, 0.05, 0.85); g.add_color_stop_rgba(1, 0.36, 0.05, 0.05, 0); c.save(); c.move_to(5, gy - 38); c.curve_to(5, gy - 46, 14, gy - 46, 16, gy - 42); c.curve_to(24, gy - 47, 38, gy - 44, 50, gy - 42); c.curve_to(54, gy - 47, 60, gy - 46, 62, gy - 38); c.close_path(); c.clip(); c.set_source(g); c.paint(); c.restore()
    c.move_to(22, gy - 38); c.curve_to(21, gy - 34, 22, gy - 30, 23.4, gy - 27); c.line_to(25, gy - 27.6); c.curve_to(24.4, gy - 31, 24.6, gy - 35, 25, gy - 38); c.close_path(); roundx(c, 21, 25, (0.70, 0.60, 0.50), hi=1.2, lo=0.5)
    # the big theatre lamp on its arm from a floor post: a dish with a ring of dead bulbs
    c.rectangle(66, gy - 104, 2.4, 101); roundx(c, 66, 68.4, STEEL, hi=1.5); disc(c, 67, gy, 6.4)
    bar(c, 67, gy - 102, 44, gy - 104, 1.5, STEEL); ball(c, 44, gy - 104, 1.6, mul(STEEL, 0.7)); bar(c, 44, gy - 104, 38, gy - 97, 1.3, STEEL)
    ell(c, 34, gy - 94, 19, 4.6); lin(c, 15, gy - 99, 53, gy - 89, [(0, (0.90, 0.90, 0.88)), (0.5, (0.66, 0.67, 0.68)), (1, (0.30, 0.30, 0.31))]); c.fill()
    ell(c, 34, gy - 92.6, 16.4, 3.4); lin(c, 0, gy - 96, 0, gy - 89, [(0, (0.16, 0.17, 0.18)), (1, (0.40, 0.42, 0.42))]); c.fill()
    for k in range(7): bx = 22 + k * 4; by = gy - 92.6 + math.sin(k * 0.52) * 1.6; ell(c, bx, by, 1.5, 0.8); c.set_source_rgba(0.80, 0.82, 0.76, 0.75 if k != 4 else 0.15); c.fill()
    # an instrument trolley alongside: a steel dish, clamps, a drip of something
    c.rectangle(48, gy - 26, 14, 1.4); roundy(c, gy - 26, gy - 24.6, (0.76, 0.78, 0.80)); c.rectangle(49, gy - 12, 12, 1.2); roundy(c, gy - 12, gy - 10.8, STEEL)
    for lx in (48.6, 60.6): c.rectangle(lx, gy - 25, 0.9, 23.4); roundx(c, lx, lx + 0.9, STEEL); ball(c, lx + 0.45, gy - 1.2, 1.2, (0.10, 0.10, 0.10))
    rrect(c, 50, gy - 28.4, 7, 2.4, 1); roundy(c, gy - 28.4, gy - 26, (0.80, 0.82, 0.84)); bar(c, 58, gy - 26.6, 61, gy - 28.4, 0.5, (0.84, 0.86, 0.88), hi=0.5); bar(c, 59, gy - 26.6, 60.4, gy - 29, 0.5, (0.84, 0.86, 0.88), hi=0.5)
    ell(c, 28, gy - 0.4, 9, 1.0); c.set_source_rgba(0.26, 0.04, 0.04, 0.7); c.fill()   # what ran off the table, dry now
    wear(c, rnd, W, H, gy, rust=8, dirt=0.25)


@piece("gasmasks", 53, 45, 26, 96)
def gasmasks(c, rnd, W, H, cx, gy):
    # on the wall: a peg rail, three masks hung by their straps (one peg empty), a stencilled notice under
    c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(1.6, 3.4, 50, 3.6); c.fill(); c.rectangle(1, 2, 50, 3.6); roundy(c, 2, 5.6, WOOD, hi=1.5)
    rubber = (0.20, 0.23, 0.19)
    for k, px in enumerate((8, 20, 32, 44)):
        bar(c, px, 4, px, 7, 1.2, STEEL)
        if k == 1: continue
        mx, my = px + (0.6 if k == 2 else 0), 18 + (1.4 if k == 3 else 0)
        c.set_source_rgb(0.12, 0.12, 0.11); c.set_line_width(0.7); c.move_to(px, 6.6); c.line_to(mx - 3.6, my - 5); c.move_to(px, 6.6); c.line_to(mx + 3.6, my - 5); c.stroke()
        c.move_to(mx - 5, my - 5); c.curve_to(mx - 6.4, my + 1, mx - 4, my + 6, mx, my + 8); c.curve_to(mx + 4, my + 6, mx + 6.4, my + 1, mx + 5, my - 5); c.curve_to(mx + 2, my - 7, mx - 2, my - 7, mx - 5, my - 5); c.close_path(); roundx(c, mx - 6, mx + 6, rubber, hi=1.9, lo=0.4)
        for s_ in (-1, 1):   # round eyepieces, one starred
            ball(c, mx + s_ * 2.5, my - 1.4, 2.0, (0.44, 0.45, 0.44)); c.arc(mx + s_ * 2.5, my - 1.4, 1.4, 0, TAU); c.set_source_rgb(0.04, 0.06, 0.06); c.fill(); c.set_source_rgba(0.8, 0.9, 0.9, 0.35); c.arc(mx + s_ * 2.5 - 0.4, my - 1.8, 0.5, 0, TAU); c.fill()
        if k == 3: c.set_source_rgba(0.86, 0.92, 0.92, 0.8); c.set_line_width(0.25); c.move_to(mx + 2.5, my - 1.4); c.line_to(mx + 3.6, my - 2.4); c.move_to(mx + 2.5, my - 1.4); c.line_to(mx + 1.6, my - 0.4); c.move_to(mx + 2.5, my - 1.4); c.line_to(mx + 3.2, my - 0.2); c.stroke()
        rrect(c, mx - 2.4, my + 5, 4.8, 5.6, 1); roundx(c, mx - 2.4, mx + 2.4, (0.34, 0.36, 0.30), hi=1.7)   # the filter can
        for j in range(3): c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(mx - 2.4, my + 6.4 + j * 1.3, 4.8, 0.35); c.fill()
    rrect(c, 9, 33, 35, 10, 0.6); lin(c, 9, 33, 44, 43, [(0, (0.84, 0.70, 0.22)), (1, (0.52, 0.40, 0.10))]); c.fill(); c.set_source_rgba(0.05, 0.05, 0.05, 0.9); c.set_line_width(0.4); c.rectangle(9.8, 33.8, 33.4, 8.4); c.stroke()
    label(c, 12, 38, "MASKS: ONE EACH", 3.0); label(c, 12, 41.4, "return after the all-clear", 2.2, bold=False)
    for sx in (10.6, 42.4): ball(c, sx, 34.6, 0.45, (0.30, 0.30, 0.30))
    wear(c, rnd, W, H, 45, rust=4, dirt=0.0)


@piece("longclock", 29, 117, 14, 112)
def longclock(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 14); wood = (0.26, 0.15, 0.08)
    c.rectangle(4, gy - 22, 21, 22); lin(c, 4, 0, 25, 0, [(0, mul(wood, 1.5)), (0.4, wood), (1, mul(wood, 0.5))]); c.fill(); c.rectangle(3, gy - 3, 23, 3); roundy(c, gy - 3, gy, mul(wood, 0.9)); c.rectangle(3, gy - 24, 23, 2.4); roundy(c, gy - 24, gy - 21.6, mul(wood, 1.3))   # plinth
    c.rectangle(6.4, gy - 18, 16.2, 12); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(7, gy - 17.4, 15, 10.8); lin(c, 7, gy - 18, 22, gy - 6, [(0, mul(wood, 1.3)), (1, mul(wood, 0.7))]); c.fill()
    c.rectangle(6, gy - 78, 17, 54); lin(c, 6, 0, 23, 0, [(0, mul(wood, 1.5)), (0.4, wood), (1, mul(wood, 0.5))]); c.fill()   # the trunk: a long glazed door, the pendulum stopped off-centre, two weights run right down
    c.rectangle(8.4, gy - 75, 12.2, 48); lin(c, 0, gy - 75, 0, gy - 27, [(0, (0.04, 0.03, 0.03)), (1, (0.10, 0.07, 0.05))]); c.fill()
    for wx_, wb in ((10.6, gy - 30), (18.4, gy - 34)):
        c.set_source_rgba(0.70, 0.60, 0.30, 0.8); c.set_line_width(0.25); c.move_to(wx_, gy - 75); c.line_to(wx_, wb - 9); c.stroke(); rrect(c, wx_ - 1.3, wb - 9, 2.6, 9, 0.8); roundx(c, wx_ - 1.3, wx_ + 1.3, (0.74, 0.60, 0.24), hi=1.6)
    c.save(); c.translate(14.5, gy - 75); c.rotate(0.07); c.rectangle(-0.3, 0, 0.6, 36); c.set_source_rgb(0.62, 0.50, 0.20); c.fill(); ball(c, 0, 38, 3.2, (0.80, 0.64, 0.24)); c.restore()
    c.set_source_rgba(0.80, 0.90, 0.92, 0.12); c.move_to(8.4, gy - 40); c.line_to(16, gy - 75); c.line_to(19, gy - 75); c.line_to(8.4, gy - 30); c.close_path(); c.fill()
    c.set_source_rgba(0.90, 0.94, 0.95, 0.6); c.set_line_width(0.3); c.move_to(20.6, gy - 60); c.line_to(15, gy - 52); c.line_to(17, gy - 46); c.line_to(12, gy - 40); c.stroke()   # the door glass cracked
    c.rectangle(3, gy - 80, 23, 2.4); roundy(c, gy - 80, gy - 77.6, mul(wood, 1.3))
    c.rectangle(3.4, gy - 104, 22.2, 24); lin(c, 3.4, 0, 25.6, 0, [(0, mul(wood, 1.5)), (0.4, wood), (1, mul(wood, 0.5))]); c.fill()   # the hood: a brass-cornered dial under a swan-neck top
    c.move_to(2.4, gy - 104); c.curve_to(6, gy - 110, 11, gy - 110, 13, gy - 106); c.line_to(16, gy - 106); c.curve_to(18, gy - 110, 23, gy - 110, 26.6, gy - 104); c.close_path(); roundy(c, gy - 110, gy - 104, mul(wood, 1.2)); ball(c, 14.5, gy - 108.6, 1.5, (0.74, 0.60, 0.24))
    c.rectangle(5.6, gy - 102, 17.8, 19.6); c.set_source_rgb(0.62, 0.50, 0.20); c.fill()
    g = cairo.RadialGradient(13, gy - 94, 1, 14.5, gy - 92.2, 8.2); g.add_color_stop_rgb(0, 0.94, 0.92, 0.82); g.add_color_stop_rgb(1, 0.66, 0.62, 0.48); c.arc(14.5, gy - 92.2, 8, 0, TAU); c.set_source(g); c.fill()
    c.set_source_rgb(0.08, 0.07, 0.06); c.set_line_width(0.4)
    for k in range(12): a = k * TAU / 12; c.move_to(14.5 + math.cos(a) * 6.4, gy - 92.2 + math.sin(a) * 6.4); c.line_to(14.5 + math.cos(a) * 7.4, gy - 92.2 + math.sin(a) * 7.4); c.stroke()
    c.set_line_width(0.7); c.move_to(14.5, gy - 92.2); c.line_to(11.4, gy - 95.4); c.stroke(); c.set_line_width(0.45); c.move_to(14.5, gy - 92.2); c.line_to(18, gy - 86.6); c.stroke(); ball(c, 14.5, gy - 92.2, 0.7, (0.10, 0.09, 0.08))   # stopped at twenty-five to eleven
    c.set_source_rgba(0.86, 0.92, 0.94, 0.16); c.move_to(8, gy - 86); c.line_to(13, gy - 100); c.line_to(15.4, gy - 100); c.line_to(9, gy - 84.6); c.close_path(); c.fill()
    wear(c, rnd, W, H, gy, rust=2, dirt=0.3, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, 4, gy - 104, 21, 104, 10, col=(0.60, 0.44, 0.30), a=0.4)


@piece("sewing", 49, 63, 24, 57)
def sewing(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 24); iron = (0.12, 0.12, 0.13)
    # a treadle machine: cast iron legs with scrollwork, the big wheel and belt, the pedal
    for lx, s_ in ((7, 1), (41, -1)):
        c.set_source_rgb(*iron); c.set_line_width(1.6); c.move_to(lx, gy - 26); c.curve_to(lx + s_ * 3, gy - 18, lx - s_ * 3, gy - 10, lx - s_ * 2, gy); c.stroke(); c.set_line_width(0.8); c.arc(lx + s_ * 1.6, gy - 14, 3, 0, TAU); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.16); c.set_line_width(0.35); c.move_to(lx - 0.5, gy - 26); c.curve_to(lx + s_ * 3 - 0.5, gy - 18, lx - s_ * 3 - 0.5, gy - 10, lx - s_ * 2 - 0.5, gy); c.stroke()
    bar(c, 6, gy - 5, 42, gy - 5, 1.0, iron); wheel(c, 33, gy - 12, 7.4, spokes=8)
    c.move_to(13, gy - 3); c.line_to(27, gy - 5.4); c.line_to(27, gy - 4); c.line_to(13, gy - 1.6); c.close_path(); lin(c, 0, gy - 5.4, 0, gy - 1.6, [(0, (0.30, 0.30, 0.31)), (1, (0.08, 0.08, 0.08))]); c.fill()
    c.set_source_rgba(0.50, 0.36, 0.20, 0.9); c.set_line_width(0.4); c.move_to(27.4, gy - 15); c.line_to(36.8, gy - 36); c.move_to(38.6, gy - 12); c.line_to(39.6, gy - 36); c.stroke()   # the leather belt up to the hand wheel
    c.rectangle(3, gy - 29, 43, 3); roundy(c, gy - 29, gy - 26, WOOD, hi=1.5); c.rectangle(5, gy - 26, 9, 6); lin(c, 0, gy - 26, 0, gy - 20, [(0, mul(WOOD, 1.1)), (1, mul(WOOD, 0.5))]); c.fill(); ball(c, 9.5, gy - 23, 0.8, (0.74, 0.60, 0.26))
    # the machine head, black with gold lining
    rrect(c, 14, gy - 32, 26, 3, 0.8); roundy(c, gy - 32, gy - 29, iron, hi=2.6)
    c.move_to(33, gy - 32); c.line_to(33, gy - 45); c.curve_to(33, gy - 49, 30, gy - 50, 27, gy - 50); c.line_to(19, gy - 50); c.curve_to(16, gy - 50, 15, gy - 48, 15, gy - 46); c.line_to(15, gy - 40); c.line_to(19, gy - 40); c.line_to(19, gy - 45.4); c.line_to(28, gy - 45.4); c.line_to(28, gy - 32); c.close_path()
    lin(c, 15, gy - 50, 33, gy - 32, [(0, mul(iron, 3.4)), (0.3, mul(iron, 1.2)), (1, mul(iron, 0.6))]); c.fill()
    c.set_source_rgba(0.82, 0.66, 0.24, 0.9); c.set_line_width(0.3); c.move_to(20, gy - 48.6); c.line_to(29, gy - 48.6); c.curve_to(31, gy - 48.4, 31.6, gy - 46.6, 31.6, gy - 45); c.line_to(31.6, gy - 34); c.stroke(); label(c, 21, gy - 46.4, "ALBION", 2.2, (0.82, 0.66, 0.24), italic=True)
    c.rectangle(16.6, gy - 40, 0.5, 7); c.set_source_rgb(0.80, 0.82, 0.84); c.fill(); c.rectangle(15.4, gy - 34, 3, 1); c.fill()   # needle bar and foot
    wheel(c, 38.4, gy - 40, 4.4, spokes=6); bar(c, 22, gy - 50, 22, gy - 54, 0.5, STEEL); rrect(c, 20.6, gy - 56.6, 2.8, 3.4, 0.5); roundx(c, 20.6, 23.4, (0.60, 0.14, 0.12))   # a reel of red thread on its pin
    c.set_source_rgba(0.66, 0.16, 0.14, 0.9); c.set_line_width(0.25); c.move_to(21, gy - 54); c.curve_to(17, gy - 50, 16, gy - 44, 16.8, gy - 39); c.stroke()
    c.move_to(4, gy - 29); c.line_to(18, gy - 32.6); c.line_to(20, gy - 32); c.curve_to(14, gy - 28, 8, gy - 24, 5, gy - 14); c.curve_to(3.6, gy - 20, 2.4, gy - 25, 4, gy - 29); c.close_path(); lin(c, 2, gy - 33, 20, gy - 14, [(0, (0.52, 0.58, 0.66)), (1, (0.20, 0.24, 0.30))]); c.fill()   # half-sewn cloth still under the foot, hanging off the table
    c.set_source_rgba(0.90, 0.90, 0.86, 0.6); c.set_line_width(0.25); c.set_dash([0.7, 0.5]); c.move_to(5, gy - 27); c.curve_to(10, gy - 29, 14, gy - 30.4, 18, gy - 31.6); c.stroke(); c.set_dash([])
    wear(c, rnd, W, H, gy, rust=6, dirt=0.25)


def tripod(c, ax, ay, gy, spread, col=(0.20, 0.16, 0.12)):
    for dx in (-spread, spread * 0.25, spread): bar(c, ax, ay, ax + dx, gy - 0.6, 1.5, col); ball(c, ax + dx, gy - 0.8, 0.9, (0.70, 0.56, 0.24))
    c.set_source_rgba(0.70, 0.56, 0.24, 0.9); c.set_line_width(0.4); my = ay + (gy - ay) * 0.55; c.move_to(ax - spread * 0.55, my); c.line_to(ax + spread * 0.55, my); c.stroke()


@piece("projector", 52, 80, 25, 74)
def projector(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 22); body = (0.16, 0.17, 0.18)
    tripod(c, 24, gy - 34, gy, 15); rrect(c, 19, gy - 38, 10, 4.4, 1); roundy(c, gy - 38, gy - 33.6, STEEL)
    for rx_, ry_, r in ((17, gy - 64, 9), (33, gy - 61, 7)):   # two reels, film spilling off the front one
        ball(c, rx_, ry_, r, (0.40, 0.41, 0.43)); c.arc(rx_, ry_, r * 0.8, 0, TAU); c.set_source_rgb(0.06, 0.05, 0.05); c.fill()
        for k in range(3): a = k * TAU / 3 + 0.4; c.arc(rx_ + math.cos(a) * r * 0.45, ry_ + math.sin(a) * r * 0.45, r * 0.22, 0, TAU); c.set_source_rgb(0.30, 0.31, 0.32); c.fill()
        ball(c, rx_, ry_, r * 0.16, STEEL)
    rrect(c, 11, gy - 56, 26, 18, 1.4); lin(c, 11, gy - 56, 37, gy - 38, [(0, mul(body, 2.2)), (0.4, body), (1, mul(body, 0.5))]); c.fill()   # the lamp house and gate
    for k in range(5): c.rectangle(13 + k * 2.2, gy - 54, 1.1, 8); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    rrect(c, 26, gy - 52, 9, 10, 0.8); c.set_source_rgb(0.26, 0.27, 0.28); c.fill(); ball(c, 30.5, gy - 47, 2.4, (0.50, 0.52, 0.54)); label(c, 13, gy - 40.6, "KINO 16", 2.4, (0.80, 0.80, 0.76))
    c.rectangle(37, gy - 50.4, 8, 6); roundy(c, gy - 50.4, gy - 44.4, (0.30, 0.31, 0.32)); ell(c, 45, gy - 47.4, 1.6, 3.4); g = cairo.RadialGradient(44.6, gy - 48.4, 0.3, 45, gy - 47.4, 3.4); g.add_color_stop_rgb(0, 0.60, 0.74, 0.80); g.add_color_stop_rgb(1, 0.05, 0.08, 0.12); c.set_source(g); c.fill()   # the lens
    c.set_source_rgba(0.10, 0.07, 0.05, 0.95); c.set_line_width(1.3); c.move_to(9, gy - 60); c.curve_to(2, gy - 40, 12, gy - 20, 5, gy - 6); c.curve_to(2, gy - 1, 10, gy + 1, 14, gy - 2); c.curve_to(18, gy - 5, 10, gy - 6, 8, gy - 3); c.stroke()
    c.set_source_rgba(0.80, 0.70, 0.50, 0.5); c.set_line_width(0.25); c.set_dash([0.5, 0.7]); c.move_to(9.4, gy - 60); c.curve_to(2.4, gy - 40, 12.4, gy - 20, 5.4, gy - 6); c.stroke(); c.set_dash([])
    c.save(); c.translate(42, gy - 3.4); c.scale(1, 0.4); ball(c, 0, 0, 6, (0.42, 0.43, 0.44)); c.arc(0, 0, 4.4, 0, TAU); c.set_source_rgb(0.10, 0.08, 0.06); c.fill(); c.restore()   # a spare can of film on the floor
    wear(c, rnd, W, H, gy, rust=4, dirt=0.25); scuffs(c, rnd, 11, gy - 56, 26, 18, 8)


@piece("telescope", 72, 93, 24, 87)
def telescope(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 22); brass = (0.74, 0.60, 0.24)
    tripod(c, 24, gy - 46, gy, 16, col=(0.30, 0.19, 0.10)); rrect(c, 20, gy - 50, 8, 5, 1); roundx(c, 20, 28, brass); ball(c, 24, gy - 52, 2.4, brass)
    c.save(); c.translate(24, gy - 53); c.rotate(-0.62)
    c.rectangle(-16, -5, 56, 10); roundy(c, -5, 5, (0.84, 0.82, 0.74), hi=1.18, lo=0.42)   # the white tube, brass bands, a dew cap; the eyepiece end with its focuser
    for bx in (-16, 6, 34): c.rectangle(bx, -5.4, 3, 10.8); roundy(c, -5.4, 5.4, brass, hi=1.6)
    c.rectangle(37, -6, 8, 12); roundy(c, -6, 6, (0.14, 0.14, 0.15), hi=2.4); ell(c, 45, 0, 1.6, 6); g = cairo.LinearGradient(45, -6, 45, 6); g.add_color_stop_rgb(0, 0.50, 0.66, 0.76); g.add_color_stop_rgb(1, 0.05, 0.08, 0.14); c.set_source(g); c.fill()
    c.rectangle(-22, -2.6, 6, 5.2); roundy(c, -2.6, 2.6, brass, hi=1.6); c.rectangle(-26, -1.6, 4, 3.2); roundy(c, -1.6, 1.6, (0.12, 0.12, 0.13), hi=2.4); ball(c, -19, 3.6, 1.3, brass)
    c.rectangle(0, -9.6, 20, 2.6); roundy(c, -9.6, -7, (0.14, 0.14, 0.15), hi=2.4); c.rectangle(4, -7, 1, 2); c.rectangle(15, -7, 1, 2); c.set_source_rgb(*brass); c.fill()   # the finder scope
    c.set_source_rgba(0.06, 0.05, 0.04, 0.6); c.set_line_width(0.3); c.move_to(12, -4); c.line_to(16, 0); c.line_to(14, 4); c.stroke(); label(c, 14, 2.4, "STELLA 4in", 2.4, (0.20, 0.18, 0.14), a=0.8)
    c.restore()
    rrect(c, 40, gy - 9, 13, 9, 0.8); lin(c, 40, gy - 9, 53, gy, [(0, mul(WOOD, 1.4)), (1, mul(WOOD, 0.6))]); c.fill(); c.rectangle(40, gy - 9, 13, 1.2); c.set_source_rgba(1, 1, 1, 0.14); c.fill()   # the eyepiece box, open; a star chart half unrolled on it
    c.move_to(38, gy - 10); c.line_to(55, gy - 11.4); c.line_to(57, gy - 9); c.line_to(40, gy - 8); c.close_path(); c.set_source_rgb(0.86, 0.84, 0.74); c.fill(); rrect(c, 54.6, gy - 12.4, 3, 4, 1.4); roundy(c, gy - 12.4, gy - 8.4, (0.90, 0.88, 0.78))
    c.set_source_rgba(0.10, 0.14, 0.30, 0.8)
    for _ in range(7): c.arc(41 + rnd.random() * 13, gy - 10.6 + rnd.random() * 1.8, 0.25, 0, TAU); c.fill()
    wear(c, rnd, W, H, gy, rust=3, dirt=0.25)


@piece("rockinghorse", 46, 54, 22, 46)
def rockinghorse(c, rnd, W, H, cx, gy):
    contact(c, cx, gy + 4, 22, a=0.35); grey = (0.78, 0.76, 0.70)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    for dy, col in ((1.4, mul((0.50, 0.14, 0.12), 0.6)), (0, (0.56, 0.16, 0.13))):   # the bow rockers, red
        c.set_source_rgb(*col); c.set_line_width(2.4); c.move_to(2, gy - 4 + dy); c.curve_to(12, gy + 8 + dy, 34, gy + 8 + dy, 44, gy - 4 + dy); c.stroke()
    c.set_source_rgba(1, 1, 1, 0.25); c.set_line_width(0.4); c.move_to(2.4, gy - 5); c.curve_to(12, gy + 7, 34, gy + 7, 43.6, gy - 5); c.stroke()
    for (x0, y0, x1, y1) in ((14, gy - 20, 9, gy + 1.6), (17, gy - 20, 15, gy + 3.6), (30, gy - 20, 31, gy + 3.6), (33, gy - 20, 38, gy + 1.4)): bar(c, x0, y0, x1, y1, 2.4, mul(grey, 0.8), hi=0.2)   # legs, with black hooves
    for hx, hy in ((9, gy + 1.6), (15, gy + 3.6), (31, gy + 3.6), (38, gy + 1.4)): ball(c, hx, hy - 0.6, 1.5, (0.08, 0.08, 0.08))
    rrect(c, 10, gy - 27, 26, 10, 5); roundy(c, gy - 27, gy - 17, grey, hi=1.2, lo=0.45)   # the barrel of the body, dappled
    c.move_to(30, gy - 24); c.curve_to(32, gy - 34, 34, gy - 38, 37, gy - 41); c.curve_to(40, gy - 42, 44, gy - 38, 44.6, gy - 34.6); c.curve_to(44.6, gy - 33, 42, gy - 33, 40, gy - 34.4); c.curve_to(39, gy - 30, 38, gy - 24, 36, gy - 20); c.close_path(); lin(c, 30, gy - 42, 44, gy - 20, [(0, mul(grey, 1.2)), (0.5, grey), (1, mul(grey, 0.5))]); c.fill()   # neck and head
    c.move_to(36.6, gy - 41); c.line_to(37.4, gy - 45); c.line_to(39, gy - 41.4); c.close_path(); c.set_source_rgb(*mul(grey, 0.8)); c.fill(); ball(c, 40.2, gy - 38.4, 0.7, (0.06, 0.06, 0.06)); c.arc(43.6, gy - 35, 0.4, 0, TAU); c.set_source_rgb(0.3, 0.12, 0.1); c.fill()
    c.save(); c.rectangle(8, gy - 45, 38, 30); c.clip()
    for _ in range(14): c.set_source_rgba(0.36, 0.36, 0.36, 0.22); dx_, dy_ = 12 + rnd.random() * 22, gy - 26 + rnd.random() * 7; c.arc(dx_, dy_, 0.8 + rnd.random() * 0.9, 0, TAU); c.fill()
    c.restore()
    c.set_source_rgb(0.16, 0.12, 0.10); c.set_line_width(1.6)   # a horsehair mane and tail, mostly pulled out
    for k in range(5): c.move_to(33 + k * 0.9, gy - 34 - k * 1.6); c.rel_line_to(-3.4, 1.6 + k * 0.3); c.stroke()
    c.set_line_width(1.0); c.move_to(10.4, gy - 24); c.curve_to(5, gy - 24, 4, gy - 18, 5.4, gy - 13); c.stroke(); c.set_line_width(0.5); c.move_to(10.4, gy - 23); c.curve_to(7, gy - 22, 7, gy - 17, 8, gy - 14); c.stroke()
    rrect(c, 17, gy - 29.4, 11, 4, 1.4); roundy(c, gy - 29.4, gy - 25.4, (0.52, 0.14, 0.12), hi=1.5); c.set_source_rgb(0.40, 0.28, 0.14); c.set_line_width(0.6); c.move_to(22, gy - 25.4); c.line_to(22, gy - 17.6); c.stroke(); c.move_to(40, gy - 35); c.curve_to(34, gy - 30, 30, gy - 28, 27, gy - 28.6); c.stroke()   # saddle, girth, a rein
    bar(c, 33, gy - 36, 37.6, gy - 36.6, 0.9, (0.50, 0.34, 0.16))   # the hand peg through the neck
    wear(c, rnd, W, H, gy + 5, rust=0, dirt=0.2); scuffs(c, rnd, 10, gy - 40, 34, 24, 10, col=(0.40, 0.32, 0.24), a=0.5)


@piece("popcorn", 53, 74, 22, 70)
def popcorn(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 23); red = (0.62, 0.13, 0.11)
    wheel(c, 9, gy - 7, 7, spokes=10); wheel(c, 31, gy - 7, 7, spokes=10)   # a cart on spoked wheels, a push handle
    bar(c, 38, gy - 24, 50, gy - 32, 1.2, STEEL); bar(c, 48, gy - 33.4, 51.6, gy - 30.4, 1.6, (0.10, 0.10, 0.10))
    rrect(c, 4, gy - 28, 34, 18, 1); lin(c, 4, gy - 28, 38, gy - 10, [(0, mul(red, 1.6)), (0.45, red), (1, mul(red, 0.5))]); c.fill()
    c.set_source_rgba(0.90, 0.76, 0.26, 0.9); c.set_line_width(0.5); rrect(c, 6, gy - 26, 30, 14, 0.8); c.stroke(); label(c, 8.4, gy - 16.4, "POPCORN", 5.2, (0.92, 0.80, 0.30), italic=True)
    c.rectangle(3, gy - 30, 36, 2.4); roundy(c, gy - 30, gy - 27.6, (0.80, 0.66, 0.24))
    T = gy - 56
    c.rectangle(5, T, 32, 26); lin(c, 0, T, 0, gy - 30, [(0, (0.10, 0.10, 0.11)), (1, (0.18, 0.16, 0.12))]); c.fill()   # the glass box: a kettle hung in it, a drift of old popcorn across the floor of it
    bar(c, 21, T, 21, T + 6, 0.7, STEEL); rrect(c, 15, T + 6, 12, 7, 1.6); roundx(c, 15, 27, (0.60, 0.62, 0.64)); c.rectangle(14, T + 12, 14, 1); c.set_source_rgb(0.30, 0.31, 0.32); c.fill()
    for _ in range(46):
        px = 6.4 + rnd.random() * 29; lim = 3 + 5 * math.sin((px - 5) / 32.0 * 3.1); py = gy - 30.6 - rnd.random() * lim; ball(c, px, py, 0.8 + rnd.random() * 0.5, (0.86, 0.80, 0.58) if rnd.random() > 0.2 else (0.50, 0.44, 0.30))
    c.set_source_rgba(0.80, 0.90, 0.92, 0.13); c.move_to(7, gy - 30); c.line_to(18, T); c.line_to(23, T); c.line_to(12, gy - 30); c.close_path(); c.fill()
    c.set_source_rgba(0.90, 0.94, 0.95, 0.6); c.set_line_width(0.3); c.move_to(37, T + 8); c.line_to(31, T + 13); c.line_to(33, T + 18); c.line_to(28, T + 22); c.stroke()
    for fx in (4.4, 36.4): c.rectangle(fx, T, 1.2, 26); roundx(c, fx, fx + 1.2, (0.80, 0.66, 0.24))
    c.move_to(1, T); c.line_to(41, T); c.line_to(36, T - 9); c.line_to(6, T - 9); c.close_path(); lin(c, 0, T - 9, 0, T, [(0, mul(red, 1.5)), (1, mul(red, 0.7))]); c.fill()   # a striped canopy with a scalloped edge
    c.save(); c.move_to(1, T); c.line_to(41, T); c.line_to(36, T - 9); c.line_to(6, T - 9); c.close_path(); c.clip()
    for k in range(5): c.move_to(5 + k * 8, T); c.line_to(9 + k * 8, T); c.line_to(11.5 + k * 6, T - 9); c.line_to(8.5 + k * 6, T - 9); c.close_path(); c.set_source_rgba(0.92, 0.90, 0.82, 0.9); c.fill()
    c.restore()
    for k in range(8): c.arc(3.5 + k * 5, T, 2.5, 0, TAU / 2); c.set_source_rgb(*(mul(red, 1.1) if k % 2 == 0 else (0.86, 0.84, 0.76))); c.fill()
    for k in range(3):   # a few striped bags on the floor, one spilled
        bx = 40 + k * 3.4; c.rectangle(bx, gy - 5 - k % 2, 3, 5 + k % 2); c.set_source_rgb(0.90, 0.88, 0.80); c.fill(); c.set_source_rgb(*red); c.rectangle(bx + 0.5, gy - 5 - k % 2, 0.6, 5 + k % 2); c.fill(); c.rectangle(bx + 1.9, gy - 5 - k % 2, 0.6, 5 + k % 2); c.fill()
    for _ in range(7): ball(c, 38 + rnd.random() * 13, gy - 0.6, 0.7, (0.84, 0.78, 0.56))
    wear(c, rnd, W, H, gy, rust=6, dirt=0.25)
