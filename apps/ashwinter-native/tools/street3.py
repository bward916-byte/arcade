# The rest of the street, painted round and worn: the phone booth, the shopping cart, the wheelbarrow, the bicycle,
# the planter trough and the toolbox. Same picture sizes and foot points as before. Run: python3 street3.py <Art folder>
import math, random, sys
import cairocffi as cairo
from street import new, shadow, round_fill, rrect, grime, TAU


def tube(c, pts, wd, col, hi=0.35):
    # a round bar along a path: the dark body, then a thin light along its upper side
    c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_line_join(cairo.LINE_JOIN_ROUND)
    c.set_source_rgb(col[0] * 0.45, col[1] * 0.45, col[2] * 0.45); c.set_line_width(wd + 1.2); c.move_to(*pts[0])
    for p in pts[1:]: c.line_to(*p)
    c.stroke()
    c.set_source_rgb(*col); c.set_line_width(wd); c.move_to(*pts[0])
    for p in pts[1:]: c.line_to(*p)
    c.stroke()
    c.set_source_rgba(1, 1, 1, hi); c.set_line_width(max(0.6, wd * 0.28)); c.move_to(pts[0][0] - wd * 0.2, pts[0][1] - wd * 0.25)
    for p in pts[1:]: c.line_to(p[0] - wd * 0.2, p[1] - wd * 0.25)
    c.stroke()


def wheel(c, cx, cy, r, tyre, spokes=0, hub=(0.35, 0.35, 0.36)):
    c.arc(cx, cy, r, 0, TAU); c.set_source_rgb(0.035, 0.035, 0.04); c.fill()
    g = cairo.RadialGradient(cx - r * 0.3, cy - r * 0.4, r * 0.5, cx, cy, r); g.add_color_stop_rgb(0, 0.20, 0.20, 0.21); g.add_color_stop_rgb(1, 0.05, 0.05, 0.055)
    c.arc(cx, cy, r, 0, TAU); c.arc_negative(cx, cy, r - tyre, TAU, 0); c.set_source(g); c.fill()
    if spokes:
        c.set_source_rgb(0.30, 0.31, 0.32); c.set_line_width(1.6); c.arc(cx, cy, r - tyre - 0.8, 0, TAU); c.stroke()      # the rim
        c.set_source_rgba(1, 1, 1, 0.3); c.set_line_width(0.6); c.arc(cx, cy, r - tyre - 0.8, 3.4, 5.2); c.stroke()
        for k in range(spokes):
            a = k * TAU / spokes; off = 0.22 if k % 2 else -0.22
            c.set_source_rgba(0.62, 0.63, 0.64, 0.75); c.set_line_width(0.5); c.move_to(cx + math.cos(a + off) * 3.5, cy + math.sin(a + off) * 3.5); c.line_to(cx + math.cos(a) * (r - tyre - 1.5), cy + math.sin(a) * (r - tyre - 1.5)); c.stroke()
    else:
        c.arc(cx, cy, r - tyre, 0, TAU); c.set_source_rgb(hub[0] * 0.6, hub[1] * 0.6, hub[2] * 0.6); c.fill()
    c.arc(cx, cy, max(2.2, r * 0.13), 0, TAU); c.set_source_rgb(*hub); c.fill(); c.set_source_rgba(1, 1, 1, 0.35); c.arc(cx - 0.6, cy - 0.6, max(0.8, r * 0.05), 0, TAU); c.fill()


def booth(rnd):
    W, H, cx, gy = 156, 320, 78.0, 312.0
    s, c = new(W, H); shadow(c, cx, gy, 76, 0.55)
    L, R, T = 26.0, 130.0, 8.0
    c.rectangle(L - 3, gy - 6, R - L + 6, 6); c.set_source_rgb(0.20, 0.20, 0.21); c.fill()               # the plinth
    c.rectangle(L, T, R - L, gy - T - 6); g = cairo.LinearGradient(L, 0, R, 0); g.add_color_stop_rgb(0, 0.10, 0.13, 0.17); g.add_color_stop_rgb(1, 0.04, 0.05, 0.07); c.set_source(g); c.fill()   # the dark inside
    # inside: the back board, the phone on it, the shelf and a directory hanging by its chain
    c.rectangle(L + 16, T + 60, R - L - 32, 150); c.set_source_rgb(0.16, 0.19, 0.23); c.fill()
    px, py = cx - 20, T + 84
    rrect(c, px, py, 40, 74, 4); g = cairo.LinearGradient(px, 0, px + 40, 0); g.add_color_stop_rgb(0, 0.34, 0.35, 0.37); g.add_color_stop_rgb(1, 0.13, 0.14, 0.15); c.set_source(g); c.fill()
    c.rectangle(px + 6, py + 8, 28, 9); c.set_source_rgb(0.06, 0.08, 0.07); c.fill()                     # the dead display
    for i in range(12):                                                                                 # keys
        c.set_source_rgb(0.55, 0.56, 0.55); c.rectangle(px + 8 + (i % 3) * 9, py + 23 + (i // 3) * 8, 6, 5); c.fill()
    c.rectangle(px + 9, py + 58, 22, 10); c.set_source_rgb(0.08, 0.08, 0.09); c.fill(); c.set_source_rgb(0.5, 0.5, 0.5); c.rectangle(px + 16, py + 61, 8, 1.4); c.fill()   # the coin return, forced
    c.set_source_rgb(0.03, 0.03, 0.03); c.set_line_width(1.8); c.set_line_cap(cairo.LINE_CAP_ROUND)     # the handset off its hook, swinging on its cord
    c.move_to(px + 3, py + 30); c.curve_to(px - 16, py + 70, px - 2, py + 110, px - 12, py + 128); c.stroke()
    c.save(); c.translate(px - 13, py + 142); c.rotate(0.25); rrect(c, -5, -16, 10, 32, 4.5); c.set_source_rgb(0.07, 0.07, 0.08); c.fill(); c.set_source_rgba(1, 1, 1, 0.18); c.rectangle(-3.4, -13, 1.4, 26); c.fill(); c.restore()
    c.rectangle(L + 14, T + 214, R - L - 28, 5); c.set_source_rgb(0.32, 0.33, 0.35); c.fill()
    c.set_source_rgba(0.6, 0.6, 0.6, 0.8); c.set_line_width(0.8); c.set_dash([2, 1.5]); c.move_to(cx + 22, T + 219); c.line_to(cx + 26, T + 244); c.stroke(); c.set_dash([])
    c.save(); c.translate(cx + 27, T + 258); c.rotate(-0.2); c.rectangle(-9, -14, 18, 28); c.set_source_rgb(0.72, 0.62, 0.20); c.fill(); c.rectangle(-9, -14, 3, 28); c.set_source_rgb(0.16, 0.16, 0.16); c.fill(); c.restore()
    # the glass in front of it all: grey with dirt, a sheen, scratched names, a break low down
    c.save(); c.rectangle(L + 6, T + 40, R - L - 12, gy - T - 56); c.clip()
    g = cairo.LinearGradient(L, T, R, gy); g.add_color_stop_rgba(0, 0.55, 0.65, 0.72, 0.26); g.add_color_stop_rgba(0.5, 0.35, 0.44, 0.52, 0.12); g.add_color_stop_rgba(1, 0.25, 0.30, 0.36, 0.30); c.set_source(g); c.paint()
    c.set_source_rgba(1, 1, 1, 0.10); c.move_to(L + 14, gy); c.line_to(L + 70, T + 40); c.line_to(L + 88, T + 40); c.line_to(L + 32, gy); c.close_path(); c.fill()
    for _ in range(9):
        x, y = L + 12 + rnd.random() * 70, T + 60 + rnd.random() * 150
        c.set_source_rgba(0.9, 0.95, 1, 0.35); c.set_line_width(0.6); c.move_to(x, y); c.rel_curve_to(4, -5, 8, 4, 12 + rnd.random() * 8, -2 + rnd.random() * 4); c.stroke()
    bx, by = R - 34, gy - 66
    c.set_source_rgb(0.03, 0.04, 0.05); c.move_to(bx, by)
    for k in range(9): a = k * TAU / 9; rr_ = 10 + rnd.random() * 12; c.line_to(bx + math.cos(a) * rr_, by + math.sin(a) * rr_)
    c.close_path(); c.fill(); c.set_source_rgba(0.9, 0.95, 1, 0.6); c.set_line_width(0.7)
    for k in range(7): a = rnd.random() * TAU; c.move_to(bx + math.cos(a) * 12, by + math.sin(a) * 12); c.line_to(bx + math.cos(a) * (28 + rnd.random() * 26), by + math.sin(a) * (28 + rnd.random() * 26)); c.stroke()
    g = cairo.LinearGradient(0, gy - 90, 0, gy - 16); g.add_color_stop_rgba(0, 0.2, 0.17, 0.13, 0); g.add_color_stop_rgba(1, 0.2, 0.17, 0.13, 0.55); c.set_source(g); c.paint()
    c.restore()
    alu = (0.34, 0.37, 0.41)                                                                            # the frame: posts, a kick panel, the head with its sign
    for x in (L, R - 7): c.rectangle(x, T, 7, gy - T - 6); round_fill(c, x, x + 7, alu, hi=1.6, lo=0.35)
    c.rectangle(L, gy - 50, R - L, 44); g = cairo.LinearGradient(0, gy - 50, 0, gy - 6); g.add_color_stop_rgb(0, 0.24, 0.30, 0.38); g.add_color_stop_rgb(1, 0.09, 0.12, 0.16); c.set_source(g); c.fill()
    for k in range(5): c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(L + 14, gy - 42 + k * 7, R - L - 28, 2); c.fill()   # louvres in the kick panel
    c.rectangle(L - 3, T, R - L + 6, 34); g = cairo.LinearGradient(0, T, 0, T + 34); g.add_color_stop_rgb(0, 0.28, 0.36, 0.46); g.add_color_stop_rgb(1, 0.10, 0.14, 0.19); c.set_source(g); c.fill()
    rrect(c, L + 10, T + 7, R - L - 20, 20, 2); c.set_source_rgb(0.56, 0.56, 0.50); c.fill()
    c.select_font_face("Liberation Sans Narrow", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(15); e = c.text_extents("PHONE"); c.set_source_rgb(0.12, 0.16, 0.22); c.move_to(cx - e[2] / 2 - e[0], T + 22.5); c.show_text("PHONE"); c.new_path()
    c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(L, T + 34, R - L, 6); c.fill()
    grime(c, rnd, W, H, gy, rust=7, dirt=0.4)
    return s


def cart(rnd):
    W, H, cx, gy = 156, 136, 78.0, 128.0
    s, c = new(W, H); shadow(c, cx + 6, gy, 70, 0.5)
    wire = (0.60, 0.62, 0.64)
    # the far side of the basket first, dimmer, so the near wires cross it
    bx0, bx1, by0, by1 = 34.0, 138.0, 46.0, 96.0
    for k in range(11):
        t = k / 10; c.set_source_rgba(0.40, 0.42, 0.44, 0.55); c.set_line_width(0.9); c.move_to(bx0 + 6 + t * (bx1 - bx0 - 8), by0 + 3); c.line_to(bx0 + 14 + t * (bx1 - bx0 - 26), by1 - 3); c.stroke()
    tube(c, [(bx0 + 4, by0 + 3), (bx1 - 2, by0 + 3)], 1.6, (0.42, 0.44, 0.46), 0.15)
    # the chassis: a tube from the handle down and forward to the nose, a low tray, four casters
    tube(c, [(20, 24), (30, 44), (44, 112), (132, 116)], 3.0, wire)
    tube(c, [(46, 108), (128, 104), (132, 116)], 2.0, wire)
    for k in range(7): c.set_source_rgba(0.5, 0.52, 0.54, 0.8); c.set_line_width(0.9); c.move_to(52 + k * 11, 108.5 - k * 0.5); c.line_to(54 + k * 11, 113.5 - k * 0.2); c.stroke()
    for wx, tilt_ in ((50, 0), (126, 0.5)):
        c.save(); c.translate(wx, 116); c.rotate(tilt_); c.rectangle(-2, 0, 4, 6); c.set_source_rgb(0.30, 0.31, 0.32); c.fill(); c.restore()
        wheel(c, wx + (3 if tilt_ else 0), gy - 5.5, 5.5, 2.2)
    # the near side of the basket: a frame and its grid of wires
    frame = [(bx0, by0), (bx1, by0 - 2), (bx1 - 12, by1), (bx0 + 10, by1 + 2)]
    for k in range(12):
        t = k / 11; x0 = bx0 + t * (bx1 - bx0); x1 = bx0 + 10 + t * (bx1 - bx0 - 22)
        c.set_source_rgb(0.20, 0.21, 0.22); c.set_line_width(1.9); c.move_to(x0, by0 - 2 * t); c.line_to(x1, by1 + 2 - 2 * t); c.stroke()
        c.set_source_rgb(*wire); c.set_line_width(1.1); c.move_to(x0, by0 - 2 * t); c.line_to(x1, by1 + 2 - 2 * t); c.stroke()
    for k in (0.3, 0.62):
        tube(c, [(bx0 + 10 * k, by0 + (by1 + 2 - by0) * k), (bx1 - 12 * k, by0 - 2 + (by1 + 2 - by0) * k)], 1.1, wire, 0.2)
    tube(c, frame + [frame[0]], 2.4, wire)
    tube(c, [(30, 44), (bx0, by0)], 2.4, wire)
    tube(c, [(12, 20), (26, 26)], 4.6, (0.56, 0.12, 0.10), 0.3)                                         # the red grip on the push bar
    c.rectangle(bx0 + 8, by0 + 8, 20, 12); c.set_source_rgb(0.62, 0.14, 0.11); c.fill(); c.set_source_rgba(1, 1, 1, 0.5); c.rectangle(bx0 + 11, by0 + 12, 14, 1.4); c.fill(); c.rectangle(bx0 + 11, by0 + 15.5, 9, 1.2); c.fill()   # the child-seat flap's notice
    # what was left in it: a blanket over one side, a tin
    c.move_to(bx1 - 40, by0 - 3); c.curve_to(bx1 - 30, by0 - 12, bx1 - 14, by0 - 10, bx1 - 4, by0 - 3); c.line_to(bx1 - 2, by0 + 20); c.curve_to(bx1 - 8, by0 + 26, bx1 - 12, by0 + 18, bx1 - 18, by0 + 24); c.line_to(bx1 - 38, by0 + 6); c.close_path()
    g = cairo.LinearGradient(bx1 - 40, by0 - 10, bx1, by0 + 24); g.add_color_stop_rgb(0, 0.40, 0.36, 0.26); g.add_color_stop_rgb(1, 0.18, 0.16, 0.12); c.set_source(g); c.fill()
    for k in range(4): c.set_source_rgba(0, 0, 0, 0.22); c.set_line_width(1); c.move_to(bx1 - 34 + k * 8, by0 - 6); c.line_to(bx1 - 28 + k * 8, by0 + 16); c.stroke()
    grime(c, rnd, W, H, gy, rust=20, dirt=0.3)
    return s


def barrow(rnd):
    W, H, gy = 199, 102, 94.0
    s, c = new(W, H); shadow(c, 86, gy, 92, 0.5)
    wood = (0.44, 0.31, 0.17)
    tube(c, [(84, 74), (192, 50)], 5.5, wood, 0.25)                                                     # the far handle, then the legs
    for lx in (112, 124): tube(c, [(lx, 62), (lx + 6, gy - 1)], 3.2, (0.22, 0.23, 0.24), 0.2)
    c.rectangle(112, gy - 3, 22, 3); c.set_source_rgb(0.14, 0.14, 0.15); c.fill()
    # the load: broken brick and dirt heaped above the rim
    c.move_to(26, 34); c.curve_to(44, 6, 96, 2, 124, 34); c.close_path(); g = cairo.LinearGradient(0, 4, 0, 36); g.add_color_stop_rgb(0, 0.46, 0.38, 0.26); g.add_color_stop_rgb(1, 0.22, 0.18, 0.12); c.set_source(g); c.fill()
    for _ in range(16):
        x = 36 + rnd.random() * 78; y = 34 - rnd.random() * (26 - abs(x - 75) * 0.45)
        col = (0.52, 0.24, 0.16) if rnd.random() < 0.5 else (0.44, 0.42, 0.38)
        c.save(); c.translate(x, y); c.rotate(rnd.random() * 3); c.rectangle(-4, -2.5, 8, 5); c.set_source_rgb(*col); c.fill(); c.set_source_rgba(1, 1, 1, 0.18); c.rectangle(-4, -2.5, 8, 1.2); c.fill(); c.restore()
    # the tray: pressed steel, deep at the wheel end, a rolled rim, paint worn to metal along the lip
    def tray(): c.move_to(14, 34); c.line_to(134, 34); c.line_to(112, 74); c.curve_to(108, 80, 60, 80, 52, 76); c.close_path()
    tray(); g = cairo.LinearGradient(0, 34, 0, 80); g.add_color_stop_rgb(0, 0.30, 0.42, 0.30); g.add_color_stop_rgb(0.5, 0.20, 0.30, 0.21); g.add_color_stop_rgb(1, 0.07, 0.11, 0.08); c.set_source(g); c.fill_preserve(); c.save(); c.clip()
    g = cairo.LinearGradient(14, 0, 134, 0); g.add_color_stop_rgba(0, 1, 1, 1, 0.10); g.add_color_stop_rgba(0.4, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0, 0, 0, 0.35); c.set_source(g); c.paint()
    c.set_source_rgba(0, 0, 0, 0.25); c.set_line_width(1.2); c.move_to(40, 40); c.line_to(66, 74); c.stroke(); c.move_to(116, 40); c.line_to(100, 74); c.stroke()   # the creases pressed into it
    for _ in range(14): c.set_source_rgba(0.55, 0.56, 0.55, 0.6); c.rectangle(16 + rnd.random() * 116, 37 + rnd.random() * 3, 3 + rnd.random() * 8, 1.2); c.fill()
    c.restore(); c.new_path()
    tube(c, [(12, 34), (136, 34)], 3.4, (0.26, 0.37, 0.27), 0.3)
    wheel(c, 30, gy - 16, 16, 6.5, hub=(0.50, 0.14, 0.10))                                             # a fat tyre on a red hub, its fork
    tube(c, [(30, gy - 16), (58, 70)], 2.6, (0.22, 0.23, 0.24), 0.2)
    tube(c, [(76, 78), (196, 56)], 5.5, wood, 0.3)                                                      # the near handle, grain along it, the grip worn pale
    for _ in range(10):
        t = rnd.random(); x = 80 + t * 110; y = 77 - t * 20.2
        c.set_source_rgba(0.16, 0.10, 0.05, 0.45); c.set_line_width(0.6); c.move_to(x, y); c.line_to(x + 9, y - 1.65); c.stroke()
    tube(c, [(176, 59.7), (196, 56)], 5.8, (0.60, 0.48, 0.32), 0.3)
    grime(c, rnd, W, H, gy, rust=18, dirt=0.45)
    return s


def bike(rnd):
    W, H = 228, 109
    s, c = new(W, H); shadow(c, 114, 104, 110, 0.45)
    r = 47.0; a, b = (50.0, 58.0), (178.0, 58.0)                                                         # rear and front axles
    c.save(); c.translate(a[0], a[1]); c.rotate(0); c.restore()
    wheel(c, a[0], a[1], r, 5.0, spokes=28); wheel(c, b[0], b[1], r, 5.0, spokes=28)
    c.set_source_rgba(0, 0, 0, 0.55); c.save(); c.translate(a[0], a[1] + r - 1); c.scale(1, 0.25); c.arc(0, 0, 16, 0, TAU); c.restore(); c.fill()   # the back tyre is flat: it spreads where it meets the road
    blue = (0.20, 0.36, 0.48)
    bb, seat, head = (98.0, 62.0), (82.0, 18.0), (156.0, 16.0)
    tube(c, [a, bb], 3.0, blue); tube(c, [a, seat], 2.4, blue); tube(c, [bb, (86.0, 28.0), seat], 3.8, blue)      # stays and the seat tube
    tube(c, [seat, head], 3.8, blue); tube(c, [bb, (154.0, 26.0)], 4.2, blue)                                    # top tube and down tube
    tube(c, [(153.0, 8.0), (158.0, 28.0), (168.0, 44.0), b], 3.4, (0.44, 0.45, 0.47))                           # the steerer and fork
    tube(c, [(80.0, 20.0), (78.0, 9.0)], 2.6, (0.50, 0.51, 0.52))                                               # seat post, and a saddle split along the top
    c.move_to(62, 8); c.curve_to(70, 3, 88, 3, 96, 7); c.curve_to(90, 11, 72, 12, 62, 8); c.close_path(); c.set_source_rgb(0.08, 0.07, 0.07); c.fill()
    c.set_source_rgba(0.78, 0.70, 0.50, 0.8); c.set_line_width(1); c.move_to(72, 6.5); c.line_to(84, 6.5); c.stroke()
    tube(c, [(153.0, 8.0), (166.0, 4.0), (174.0, 10.0)], 2.6, (0.48, 0.49, 0.50))                               # the bars, with a grip, and a brake lever bent out
    tube(c, [(168.0, 5.5), (175.0, 10.5)], 4.0, (0.07, 0.07, 0.07), 0.12)
    c.set_source_rgb(0.5, 0.5, 0.5); c.set_line_width(1); c.move_to(165, 5); c.line_to(176, 1.5); c.stroke()
    c.arc(bb[0], bb[1], 11, 0, TAU); c.set_source_rgb(0.22, 0.22, 0.23); c.fill(); c.arc(bb[0], bb[1], 8, 0, TAU); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()   # chainring, cranks, pedals
    for k in range(5): an = k * TAU / 5 + 0.3; c.set_source_rgb(0.30, 0.30, 0.31); c.set_line_width(1.6); c.move_to(bb[0], bb[1]); c.line_to(bb[0] + math.cos(an) * 9, bb[1] + math.sin(an) * 9); c.stroke()
    tube(c, [bb, (110.0, 80.0)], 2.2, (0.50, 0.51, 0.52)); c.rectangle(104, 79, 13, 4); c.set_source_rgb(0.08, 0.08, 0.08); c.fill()
    c.set_source_rgba(0.14, 0.12, 0.10, 0.95); c.set_line_width(1.4)                                            # the chain: tight along the top, hanging off underneath
    c.move_to(bb[0], bb[1] - 11); c.line_to(a[0], a[1] - 5); c.stroke(); c.move_to(bb[0] - 2, bb[1] + 11); c.curve_to(84, 84, 66, 82, a[0], a[1] + 5); c.stroke()
    c.arc(a[0], a[1], 5, 0, TAU); c.set_source_rgb(0.24, 0.24, 0.25); c.fill()
    grime(c, rnd, W, H, 106, rust=5, dirt=0.3)
    return s


def trough(rnd):
    W, H, cx, gy = 186, 62, 93.0, 54.0
    s, c = new(W, H); shadow(c, cx, gy, 92, 0.5)
    # dead stalks standing out of the soil, behind the front board
    for _ in range(26):
        x = 16 + rnd.random() * 154; h = 8 + rnd.random() * 16; lean = (rnd.random() - 0.5) * 8
        c.set_source_rgba(0.38 + rnd.random() * 0.1, 0.32, 0.20, 0.9); c.set_line_width(0.8 + rnd.random() * 0.6); c.move_to(x, 20); c.curve_to(x + lean * 0.3, 20 - h * 0.5, x + lean, 20 - h * 0.8, x + lean * 1.4, 20 - h); c.stroke()
        if rnd.random() < 0.4: c.set_source_rgba(0.30, 0.24, 0.14, 0.9); c.arc(x + lean * 1.4, 20 - h, 1.3, 0, TAU); c.fill()
    c.rectangle(10, 14, 166, 8); c.set_source_rgb(0.12, 0.10, 0.08); c.fill()                            # the soil, crusted
    for _ in range(40): c.set_source_rgba(0.30, 0.25, 0.19, 0.7); c.arc(12 + rnd.random() * 162, 15 + rnd.random() * 4, 0.7 + rnd.random(), 0, TAU); c.fill()
    def front(): c.move_to(6, 18); c.line_to(180, 18); c.line_to(170, gy); c.line_to(16, gy); c.close_path()
    front(); g = cairo.LinearGradient(0, 18, 0, gy); g.add_color_stop_rgb(0, 0.46, 0.33, 0.19); g.add_color_stop_rgb(1, 0.17, 0.12, 0.07); c.set_source(g); c.fill_preserve(); c.save(); c.clip()
    for y in (29, 41):                                                                                  # three boards, their grain, the gaps between
        c.set_source_rgba(0, 0, 0, 0.55); c.rectangle(0, y, W, 1.4); c.fill(); c.set_source_rgba(1, 1, 1, 0.10); c.rectangle(0, y + 1.4, W, 0.8); c.fill()
    for _ in range(60):
        x, y = rnd.random() * W, 19 + rnd.random() * 34
        c.set_source_rgba(0.10, 0.07, 0.04, 0.35); c.set_line_width(0.6); c.move_to(x, y); c.rel_line_to(8 + rnd.random() * 22, (rnd.random() - 0.5) * 1.2); c.stroke()
    g = cairo.LinearGradient(0, 36, 0, gy); g.add_color_stop_rgba(0, 0.10, 0.14, 0.08, 0); g.add_color_stop_rgba(1, 0.10, 0.14, 0.08, 0.5); c.set_source(g); c.paint()   # green rot rising from the wet foot
    c.restore(); c.new_path()
    for x in (30, 150):                                                                                 # two iron straps and their bolts
        c.rectangle(x, 17, 6, gy - 17); round_fill(c, x, x + 6, (0.20, 0.19, 0.18), hi=1.6, lo=0.4)
        for y in (23, 35, 47): c.set_source_rgb(0.42, 0.40, 0.38); c.arc(x + 3, y, 1.3, 0, TAU); c.fill()
    c.rectangle(4, 14, 178, 5); g = cairo.LinearGradient(0, 14, 0, 19); g.add_color_stop_rgb(0, 0.60, 0.45, 0.27); g.add_color_stop_rgb(1, 0.30, 0.21, 0.12); c.set_source(g); c.fill()   # the capping board
    grime(c, rnd, W, H, gy, rust=8, dirt=0.35)
    return s


def case(rnd):
    W, H, cx, gy = 156, 62, 78.0, 54.0
    s, c = new(W, H); shadow(c, cx, gy, 66, 0.5)
    red = (0.50, 0.13, 0.10)
    bx, bw = 30.0, 78.0
    rrect(c, bx, 24, bw, gy - 24, 3); g = cairo.LinearGradient(0, 24, 0, gy); g.add_color_stop_rgb(0, red[0] * 1.3, red[1] * 1.3, red[2] * 1.3); g.add_color_stop_rgb(1, red[0] * 0.4, red[1] * 0.4, red[2] * 0.4); c.set_source(g); c.fill()   # the box
    # the lid thrown back, its inside toward us, and the tray lifted out onto the pavement
    c.move_to(bx + 2, 24); c.line_to(bx + bw - 2, 24); c.line_to(bx + bw + 6, 8); c.line_to(bx + 10, 8); c.close_path(); g = cairo.LinearGradient(0, 8, 0, 24); g.add_color_stop_rgb(0, 0.30, 0.08, 0.06); g.add_color_stop_rgb(1, 0.16, 0.04, 0.03); c.set_source(g); c.fill()
    c.set_source_rgba(1, 1, 1, 0.2); c.move_to(bx + 10, 8); c.line_to(bx + bw + 6, 8); c.set_line_width(1.2); c.stroke()
    c.rectangle(bx + 2, 24, bw - 4, 4); c.set_source_rgb(0.05, 0.03, 0.03); c.fill()                     # the dark mouth, and what stands up out of it
    for hx, hh, col in ((bx + 14, 13, (0.70, 0.55, 0.14)), (bx + 30, 9, (0.50, 0.51, 0.52)), (bx + 44, 15, (0.14, 0.30, 0.46))):
        c.rectangle(hx, 26 - hh, 5, hh); round_fill(c, hx, hx + 5, col)
    c.set_source_rgb(0.5, 0.51, 0.52); c.move_to(bx + 28, 17); c.line_to(bx + 37, 17); c.line_to(bx + 37, 12); c.line_to(bx + 34, 12); c.line_to(bx + 34, 15); c.line_to(bx + 31, 15); c.line_to(bx + 31, 12); c.line_to(bx + 28, 12); c.close_path(); c.fill()   # a spanner's jaw
    for lx in (bx + 16, bx + bw - 24):                                                                  # two catches hanging open
        c.rectangle(lx, 28, 8, 9); round_fill(c, lx, lx + 8, (0.52, 0.53, 0.54)); c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(lx + 1.5, 34, 5, 1.2); c.fill()
    c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(bx, 39, bw, 1.4); c.fill(); c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(bx, 30, bw, 1.2); c.fill()
    tx = bx + bw + 6                                                                                    # the tray, with a few sockets and a roll of tape
    c.move_to(tx, 44); c.line_to(tx + 40, 44); c.line_to(tx + 36, gy); c.line_to(tx + 4, gy); c.close_path(); round_fill(c, tx, tx + 40, (0.26, 0.26, 0.27))
    for k in range(4): c.rectangle(tx + 5 + k * 7, 40 - (k % 2) * 2, 5, 5 + (k % 2) * 2); round_fill(c, tx + 5 + k * 7, tx + 10 + k * 7, (0.58, 0.59, 0.60))
    c.arc(bx - 14, gy - 6, 6.5, 0, TAU); c.set_source_rgb(0.10, 0.10, 0.10); c.fill(); c.arc(bx - 14, gy - 6, 3, 0, TAU); c.set_source_rgb(0.30, 0.28, 0.24); c.fill()
    grime(c, rnd, W, H, gy, rust=10, dirt=0.4)
    c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(8): c.set_source_rgba(0.6, 0.6, 0.6, 0.6); c.rectangle(bx + rnd.random() * bw, 28 + rnd.random() * 24, 2 + rnd.random() * 5, 1); c.fill()   # scraped to steel
    return s


if __name__ == "__main__":
    art = sys.argv[1].rstrip("/")
    for name, fn, seed in (("street_booth", booth, 3), ("street_cart", cart, 7), ("street_barrow", barrow, 12), ("street_bike", bike, 18), ("street_trough", trough, 25), ("street_case_", case, 31)):
        fn(random.Random(seed)).write_to_png(art + "/" + name + "@3x.png")
