# More of what dresses a room, painted with depth: sprayed words on the wall, stacks of tyres, animal cages,
# and the dead light fittings hanging on their wires. Same picture sizes as before. Run: python3 walls2.py <Art folder>
import math, random, sys
import cairocffi as cairo
from PIL import Image
from street import new, shadow, round_fill, rrect, grime, TAU
from street2 import tyre_side


def graffiti(rnd, k, size):
    W, H = size; s, c = new(W, H)
    lines = [("THEY ARE NOT", "COMING"), ("STAY OUT", "sick inside"), ("GOD HELP US", "")][k]
    col = [(0.36, 0.50, 0.62), (0.62, 0.16, 0.12), (0.80, 0.79, 0.74)][k]
    c.select_font_face("Comic Relief", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)
    def spray(txt, y, size_):
        c.set_font_size(size_); e = c.text_extents(txt); sc = min(1.0, (W - 20) / e[2]); c.set_font_size(size_ * sc); e = c.text_extents(txt)
        x = (W - e[2]) / 2 - e[0]
        c.save(); c.translate(x, y); c.rotate((rnd.random() - 0.5) * 0.06)
        c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND)
        for wd, a in ((8, 0.05), (5.5, 0.09), (3.4, 0.20), (1.8, 0.6)):                                # the mist round the line, then the line
            c.move_to(0, 0); c.text_path(txt); c.set_source_rgba(col[0], col[1], col[2], a); c.set_line_width(wd); c.stroke()
        c.move_to(0, 0); c.text_path(txt); c.set_source_rgba(col[0], col[1], col[2], 0.8); c.fill()
        c.restore()
        for _ in range(int(len(txt) * 0.6)):                                                            # runs where the can stopped too long
            dx = x + rnd.random() * e[2]; ln = 6 + rnd.random() * 22
            g = cairo.LinearGradient(0, y, 0, y + ln); g.add_color_stop_rgba(0, col[0], col[1], col[2], 0.7); g.add_color_stop_rgba(1, col[0], col[1], col[2], 0.25)
            c.set_source(g); c.set_line_width(1.3); c.set_line_cap(cairo.LINE_CAP_ROUND); c.move_to(dx, y - 2); c.line_to(dx, y + ln); c.stroke(); c.set_source_rgba(col[0], col[1], col[2], 0.6); c.arc(dx, y + ln, 1.1, 0, TAU); c.fill()
    if lines[1]:
        spray(lines[0], H * 0.42, 34); spray(lines[1], H * 0.82, 30 if k == 0 else 22)
    else:
        spray(lines[0], H * 0.55, 34)
        c.set_source_rgba(col[0], col[1], col[2], 0.7); c.set_line_width(2.6); c.set_line_cap(cairo.LINE_CAP_ROUND); c.move_to(W / 2, H * 0.66); c.line_to(W / 2, H - 6); c.move_to(W / 2 - 14, H * 0.76); c.line_to(W / 2 + 14, H * 0.76); c.stroke()   # a cross under it
    for _ in range(int(W * H / 14)):                                                                    # the wall's own grain shows through the paint
        c.set_operator(cairo.OPERATOR_DEST_OUT); c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(rnd.random() * W, rnd.random() * H, 1.3, 1.3); c.fill()
    return s


def tires(rnd, k):
    W, H = 132, 165; s, c = new(W, H); gy = 163.0
    shadow(c, 66, gy, 66, 0.55)
    n = [5, 4, 3][k]
    for i in range(n):
        dx = (rnd.random() - 0.5) * 8 + (i * 2.5 if k == 1 else 0)
        tyre_side(c, 8 + dx, gy - 30 - i * 29.5, 112, 30)
        c.set_source_rgba(0, 0, 0, 0.55); c.rectangle(18 + dx, gy - 2 - i * 29.5, 92, 2); c.fill()
    if k == 2:                                                                                          # one more stood on edge on top, leaning
        c.save(); c.translate(64, gy - 3 * 29.5 - 36); c.rotate(0.08); c.scale(0.9, 1)
        g = cairo.RadialGradient(-8, -10, 4, 0, 0, 36); g.add_color_stop_rgb(0, 0.20, 0.20, 0.205); g.add_color_stop_rgb(0.7, 0.085, 0.085, 0.09); g.add_color_stop_rgb(1, 0.03, 0.03, 0.035)
        c.arc(0, 0, 36, 0, TAU); c.set_source(g); c.fill()
        for j in range(42): a = j * TAU / 42; c.set_source_rgba(0, 0, 0, 0.6); c.set_line_width(1.5); c.move_to(math.cos(a) * 32, math.sin(a) * 32); c.line_to(math.cos(a + 0.05) * 36.5, math.sin(a + 0.05) * 36.5); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.08); c.set_line_width(1.2); c.arc(0, 0, 28, 0, TAU); c.stroke()
        c.arc(0, 0, 18, 0, TAU); c.set_source_rgb(0.035, 0.035, 0.04); c.fill(); c.set_source_rgba(1, 1, 1, 0.16); c.set_line_width(1.4); c.arc(0, 0, 18, 0.6, 2.4); c.stroke()
        c.restore()
    grime(c, rnd, W, H, gy, rust=0, dirt=0.45)
    return s


def cage(rnd, k, size):
    W, H = size; s, c = new(W, H); gy = H - 3.0
    shadow(c, W / 2, gy, W / 2, 0.5)
    L, R, T = 8.0, W - 8.0, 10.0
    steel = (0.34, 0.35, 0.36)
    c.rectangle(L, T, R - L, gy - T); c.set_source_rgba(0.03, 0.03, 0.04, 0.78); c.fill()               # the dark inside, and the far bars in it
    x = L + 10
    while x < R - 6: c.set_source_rgba(0.24, 0.25, 0.26, 0.7); c.rectangle(x, T + 6, 1.6, gy - T - 22); c.fill(); x += 13
    # the tray: straw, a bowl on its side, and (low cage) a blanket somebody folded
    c.rectangle(L + 3, gy - 18, R - L - 6, 12); g = cairo.LinearGradient(0, gy - 18, 0, gy - 6); g.add_color_stop_rgb(0, 0.20, 0.20, 0.21); g.add_color_stop_rgb(1, 0.08, 0.08, 0.09); c.set_source(g); c.fill()
    for _ in range(70):
        sx = L + 8 + rnd.random() * (R - L - 16); a = rnd.random() * TAU
        c.set_source_rgba(0.62 + rnd.random() * 0.15, 0.52, 0.26, 0.85); c.set_line_width(0.9); c.move_to(sx, gy - 18 - rnd.random() * 5); c.rel_line_to(math.cos(a) * 9, -abs(math.sin(a)) * 5); c.stroke()
    bx = L + (R - L) * (0.7 if k != 2 else 0.25)
    c.save(); c.translate(bx, gy - 23); c.rotate(0.5 if k == 0 else 0); c.scale(1, 0.5); c.arc(0, 0, 11, 0, TAU); c.restore(); round_fill(c, bx - 11, bx + 11, (0.50, 0.51, 0.52))
    c.save(); c.translate(bx, gy - 24); c.rotate(0.5 if k == 0 else 0); c.scale(1, 0.4); c.arc(0, 0, 8, 0, TAU); c.restore(); c.set_source_rgb(0.10, 0.10, 0.11); c.fill()
    if k == 2:
        rrect(c, R - 86, gy - 34, 64, 16, 5); g = cairo.LinearGradient(0, gy - 34, 0, gy - 18); g.add_color_stop_rgb(0, 0.44, 0.24, 0.22); g.add_color_stop_rgb(1, 0.18, 0.10, 0.10); c.set_source(g); c.fill()
        for j in range(5): c.set_source_rgba(0.8, 0.75, 0.6, 0.35); c.rectangle(R - 82 + j * 13, gy - 34, 3, 16); c.fill()
    # the front: frame, bars as round rods, and the door
    door_l, door_r = L + (R - L) * 0.3, L + (R - L) * 0.72
    def bars(x0, x1, y0, y1, step=13.0):
        x = x0
        while x <= x1: c.rectangle(x, y0, 3, y1 - y0); round_fill(c, x, x + 3, steel, hi=1.7, lo=0.35); x += step
    is_open = k == 0
    bars(L + 6, door_l - 6, T + 4, gy - 18); bars(door_r + 8, R - 8, T + 4, gy - 18)
    if not is_open: bars(door_l + 6, door_r - 6, T + 10, gy - 24)
    for y in (T, gy - 20):
        c.rectangle(L, y, R - L, 6); g = cairo.LinearGradient(0, y, 0, y + 6); g.add_color_stop_rgb(0, 0.50, 0.51, 0.52); g.add_color_stop_rgb(1, 0.16, 0.16, 0.17); c.set_source(g); c.fill()
    for x in (L, R - 6): c.rectangle(x, T, 6, gy - T - 2); round_fill(c, x, x + 6, steel, hi=1.6, lo=0.4)
    if is_open:                                                                                         # the door swung out toward us on its hinges
        pts = [(door_r, T + 8), (door_r + (R - L) * 0.24, T - 4), (door_r + (R - L) * 0.24, gy - 8), (door_r, gy - 22)]
        pts = [(min(W - 2, px), py) for px, py in pts]
        for j in range(1, 5):
            t = j / 5; x0 = pts[0][0] + (pts[1][0] - pts[0][0]) * t
            c.set_source_rgb(0.20, 0.20, 0.21); c.set_line_width(3.2); c.move_to(x0, pts[0][1] + (pts[1][1] - pts[0][1]) * t); c.line_to(x0, pts[3][1] + (pts[2][1] - pts[3][1]) * t); c.stroke()
            c.set_source_rgb(0.56, 0.57, 0.58); c.set_line_width(1.2); c.move_to(x0 - 0.6, pts[0][1] + (pts[1][1] - pts[0][1]) * t); c.line_to(x0 - 0.6, pts[3][1] + (pts[2][1] - pts[3][1]) * t); c.stroke()
        c.set_source_rgb(0.40, 0.41, 0.42); c.set_line_width(4); c.set_line_join(cairo.LINE_JOIN_ROUND); c.move_to(*pts[0])
        for p in pts[1:]: c.line_to(*p)
        c.close_path(); c.stroke()
        c.rectangle(door_l, T + 6, 4, gy - T - 26); round_fill(c, door_l, door_l + 4, steel)
    else:                                                                                               # shut: its own frame, hinges, a hasp and a padlock
        c.set_source_rgb(0.42, 0.43, 0.44); c.set_line_width(4); c.rectangle(door_l, T + 8, door_r - door_l, gy - T - 30); c.stroke()
        for hy in (T + 24, gy - 44): c.rectangle(door_l - 5, hy, 8, 9); round_fill(c, door_l - 5, door_l + 3, (0.26, 0.26, 0.27))
        my = (T + gy) / 2 - 6
        c.rectangle(door_r - 6, my, 16, 7); round_fill(c, door_r - 6, door_r + 10, (0.30, 0.30, 0.31))
        c.set_source_rgb(0.55, 0.56, 0.57); c.set_line_width(2.2); c.arc(door_r + 4, my + 10, 5, TAU / 2, TAU); c.stroke()
        rrect(c, door_r - 4, my + 10, 16, 13, 2); g = cairo.LinearGradient(door_r - 4, 0, door_r + 12, 0); g.add_color_stop_rgb(0, 0.74, 0.60, 0.22); g.add_color_stop_rgb(1, 0.34, 0.26, 0.08); c.set_source(g); c.fill()
        c.set_source_rgb(0.08, 0.07, 0.05); c.arc(door_r + 4, my + 15.5, 1.6, 0, TAU); c.fill(); c.rectangle(door_r + 3.3, my + 15.5, 1.4, 4); c.fill()
    c.rectangle(L + 14, T + 14, 30, 16); c.set_source_rgb(0.70, 0.68, 0.60); c.fill()                   # the card that said who was in it
    for j in range(3): c.set_source_rgba(0.15, 0.14, 0.13, 0.7); c.rectangle(L + 17, T + 18 + j * 3.6, 24 - j * 6, 1.2); c.fill()
    grime(c, rnd, W, H, gy, rust=16, dirt=0.3)
    return s


def wires(rnd, k, size):
    W, H = size; s, c = new(W, H)
    end_y = H - 26.0
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    for col, wd, off in (((0.03, 0.03, 0.03), 2.6, 0.0), ((0.30, 0.30, 0.31), 0.7, -0.6)):               # the flex, sagging a little off true, a light along one side
        c.set_source_rgb(*col); c.set_line_width(wd); c.move_to(4 + off, 0); c.curve_to(3 + off, H * 0.3, 15 + off, H * 0.55, 12 + off, end_y); c.stroke()
    if k == 2:                                                                                          # just the cut end: sheath stripped back, copper splayed
        for a in (-0.7, -0.2, 0.3, 0.8):
            c.set_source_rgb(0.72, 0.42, 0.20); c.set_line_width(0.9); c.move_to(12, end_y); c.line_to(12 + math.sin(a) * 9, end_y + math.cos(a) * 11); c.stroke()
        c.set_source_rgb(0.75, 0.74, 0.70); c.set_line_width(2.2); c.move_to(12, end_y - 6); c.line_to(12, end_y); c.stroke()
        return s
    c.rectangle(7.5, end_y - 2, 9, 10); round_fill(c, 7.5, 16.5, (0.16, 0.15, 0.14), hi=1.8)             # the lampholder and its skirt
    c.rectangle(6.5, end_y + 6, 11, 3); round_fill(c, 6.5, 17.5, (0.42, 0.36, 0.20))
    by = end_y + 17
    if k == 0:                                                                                          # a dead bulb: grey glass, a sheen, the filament and its posts inside
        g = cairo.RadialGradient(9.5, by - 3, 1, 12, by, 9); g.add_color_stop_rgba(0, 0.86, 0.88, 0.86, 0.75); g.add_color_stop_rgba(0.7, 0.50, 0.53, 0.52, 0.5); g.add_color_stop_rgba(1, 0.28, 0.30, 0.30, 0.7)
        c.arc(12, by, 8.2, 0, TAU); c.set_source(g); c.fill(); c.rectangle(9, end_y + 8, 6, 5); c.set_source_rgba(0.5, 0.53, 0.52, 0.6); c.fill()
        c.set_source_rgba(0.15, 0.14, 0.13, 0.9); c.set_line_width(0.6); c.move_to(10.5, end_y + 9); c.line_to(9.5, by); c.move_to(13.5, end_y + 9); c.line_to(14.5, by); c.stroke(); c.move_to(9.5, by); c.curve_to(11, by + 2, 13, by - 2, 14.5, by); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.55); c.set_line_width(1.1); c.arc(12, by, 6, 3.5, 4.5); c.stroke()
        c.set_source_rgba(0.2, 0.18, 0.14, 0.35); c.arc(12, by + 3, 6.5, 0.2, 2.9); c.fill()             # dust lying in the bottom of it
    else:                                                                                               # smashed: a ring of teeth round the stem
        c.set_source_rgba(0.80, 0.84, 0.84, 0.75)
        for j in range(7):
            x0 = 6.5 + j * 1.6; c.move_to(x0, end_y + 9); c.line_to(x0 + 1.6, end_y + 9); c.line_to(x0 + 0.8 + (rnd.random() - 0.5) * 2, end_y + 12 + rnd.random() * 6); c.close_path(); c.fill()
        c.set_source_rgba(0.15, 0.14, 0.13, 0.9); c.set_line_width(0.7); c.move_to(11, end_y + 9); c.line_to(10.5, end_y + 17); c.move_to(13, end_y + 9); c.line_to(14, end_y + 15); c.stroke()
    return s


if __name__ == "__main__":
    art = sys.argv[1].rstrip("/")
    for k in range(3):
        for name, fn in (("graffiti", graffiti), ("cage", cage), ("wires", wires)):
            size = Image.open("%s/deco_%s%d@3x.png" % (art, name, k)).size
            fn(random.Random(200 + k * 11 + len(name)), k, size).write_to_png("%s/deco_%s%d@3x.png" % (art, name, k))
        tires(random.Random(300 + k), k).write_to_png("%s/deco_tires%d@3x.png" % (art, k))
