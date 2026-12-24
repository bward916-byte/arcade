# More of the street, painted round and worn: the fire drum, the stack of tyres, the woodpile and the bus shelter.
# Same picture sizes and foot points as before. Run: python3 street2.py <Art folder>
import math, random, sys
import cairocffi as cairo
from street import new, shadow, round_fill, rrect, grime, TAU


def drum(rnd):
    W, H, cx, gy = 120, 140, 60.0, 130.0
    s, c = new(W, H); shadow(c, cx, gy, 58, 0.6)
    L, R, T = 16.0, 104.0, 12.0
    c.rectangle(L, T, R - L, gy - T); round_fill(c, L, R, (0.25, 0.235, 0.22), hi=1.5, lo=0.34)
    c.save(); c.rectangle(L, T, R - L, gy - T); c.clip()
    g = cairo.LinearGradient(0, T, 0, gy)                                                               # scorched dark at the top, rust-brown below
    g.add_color_stop_rgba(0, 0.02, 0.02, 0.025, 0.75); g.add_color_stop_rgba(0.35, 0.05, 0.04, 0.04, 0.35); g.add_color_stop_rgba(0.7, 0.30, 0.15, 0.07, 0.22); g.add_color_stop_rgba(1, 0.05, 0.04, 0.03, 0.5)
    c.set_source(g); c.paint()
    for _ in range(40):                                                                                 # rust blooming through the paint
        x, y, r = L + rnd.random() * (R - L), T + 30 + rnd.random() * (gy - T - 30), 1.5 + rnd.random() * 4.5
        c.set_source_rgba(0.38, 0.18, 0.07, 0.12 + rnd.random() * 0.2); c.save(); c.translate(x, y); c.scale(1, 0.6 + rnd.random() * 0.9); c.arc(0, 0, r, 0, TAU); c.restore(); c.fill()
    holes = [(34, 40, 4.2), (74, 46, 4.8), (52, 62, 3.6), (88, 70, 3.8), (30, 82, 4.4), (66, 88, 5.0), (46, 104, 3.8), (82, 104, 4.0)]
    for hx, hy, hr in holes:                                                                            # the fire seen through the holes, and its light on the steel round each
        g = cairo.RadialGradient(hx, hy, hr * 0.5, hx, hy, hr * 3.4); g.add_color_stop_rgba(0, 1.0, 0.45, 0.10, 0.42); g.add_color_stop_rgba(1, 1.0, 0.35, 0.05, 0); c.set_source(g); c.arc(hx, hy, hr * 3.4, 0, TAU); c.fill()
    for hx, hy, hr in holes:
        k = 1 - abs(hx - cx) / (R - L) * 1.1                                                           # holes narrow toward the sides, the drum being round
        c.save(); c.translate(hx, hy); c.scale(0.55 + 0.45 * k, 1)
        c.set_source_rgb(0.05, 0.03, 0.02); c.arc(0, 0, hr + 1.1, 0, TAU); c.fill()
        g = cairo.RadialGradient(0, hr * 0.3, 0.3, 0, 0, hr); g.add_color_stop_rgb(0, 1.0, 0.86, 0.45); g.add_color_stop_rgb(0.55, 1.0, 0.50, 0.12); g.add_color_stop_rgb(1, 0.70, 0.16, 0.03)
        c.set_source(g); c.arc(0, 0, hr, 0, TAU); c.fill(); c.restore()
    c.restore()
    for y in (T + 34, T + 78):                                                                          # the two rolled hoops
        c.rectangle(L - 1.5, y, R - L + 3, 5); round_fill(c, L, R, (0.20, 0.19, 0.18), hi=1.7, lo=0.3)
        c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(L, y + 5, R - L, 2); c.fill()
    c.rectangle(L - 2, gy - 5, R - L + 4, 5); round_fill(c, L, R, (0.16, 0.15, 0.14), hi=1.5, lo=0.3)
    # the open top: the rim, the dark inside, the glow coming up out of it
    c.save(); c.translate(cx, T); c.scale(1, 0.2); c.arc(0, 0, (R - L) / 2 + 2, 0, TAU); c.restore(); c.set_source_rgb(0.30, 0.28, 0.26); c.fill()
    c.save(); c.translate(cx, T); c.scale(1, 0.17); c.arc(0, 0, (R - L) / 2 - 1.5, 0, TAU); c.restore()
    g = cairo.RadialGradient(cx, T + 3, 2, cx, T, 40); g.add_color_stop_rgb(0, 0.95, 0.42, 0.08); g.add_color_stop_rgb(0.5, 0.36, 0.10, 0.02); g.add_color_stop_rgb(1, 0.04, 0.02, 0.02); c.set_source(g); c.fill()
    for _ in range(14):                                                                                 # ash and cinders spilled at the foot
        x = L - 8 + rnd.random() * (R - L + 16); c.set_source_rgba(0.5, 0.48, 0.45, 0.3 + rnd.random() * 0.3); c.arc(x, gy + rnd.random() * 3, 0.8 + rnd.random(), 0, TAU); c.fill()
    return s


def tyre_side(c, x, y, w, h):
    # a tyre lying flat, seen from the side: a fat rounded band with tread cut across it
    rrect(c, x, y, w, h, h * 0.46)
    g = cairo.LinearGradient(0, y, 0, y + h); g.add_color_stop_rgb(0, 0.17, 0.17, 0.175); g.add_color_stop_rgb(0.3, 0.10, 0.10, 0.105); g.add_color_stop_rgb(1, 0.025, 0.025, 0.03); c.set_source(g); c.fill_preserve(); c.save(); c.clip()
    tx = x + 3
    while tx < x + w:
        k = (tx - x) / w
        c.set_source_rgba(0, 0, 0, 0.55); c.set_line_width(1.6); c.move_to(tx, y); c.line_to(tx + 2.5 - 5 * k, y + h); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.07); c.set_line_width(0.7); c.move_to(tx + 1.5, y); c.line_to(tx + 4 - 5 * k, y + h * 0.4); c.stroke()
        tx += 5.5
    g = cairo.LinearGradient(x, 0, x + w, 0); g.add_color_stop_rgba(0, 0, 0, 0, 0.45); g.add_color_stop_rgba(0.3, 1, 1, 1, 0.07); g.add_color_stop_rgba(1, 0, 0, 0, 0.55); c.set_source(g); c.paint()
    c.restore(); c.new_path()


def tyres(rnd):
    W, H, gy = 204, 98, 90.0
    s, c = new(W, H); shadow(c, 62, gy, 64, 0.55); shadow(c, 162, gy, 40, 0.5)
    for i, dx in enumerate((0, 3, -2, 2)):                                                               # four stacked, none quite over the one below
        tyre_side(c, 14 + dx, gy - 21 - i * 20.5, 96, 21)
        c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(22 + dx, gy - 1.5 - i * 20.5, 80, 1.5); c.fill()
    # one leaning against the stack, seen face on: wall, rim hole, the drum of the wheel gone
    c.save(); c.translate(160, gy - 37); c.rotate(0.1); c.scale(0.86, 1)
    g = cairo.RadialGradient(-8, -10, 4, 0, 0, 37); g.add_color_stop_rgb(0, 0.20, 0.20, 0.205); g.add_color_stop_rgb(0.7, 0.085, 0.085, 0.09); g.add_color_stop_rgb(1, 0.03, 0.03, 0.035)
    c.arc(0, 0, 37, 0, TAU); c.set_source(g); c.fill()
    for k in range(44):                                                                                 # tread blocks round the edge
        a = k * TAU / 44; c.set_source_rgba(0, 0, 0, 0.6); c.set_line_width(1.5); c.move_to(math.cos(a) * 33, math.sin(a) * 33); c.line_to(math.cos(a + 0.05) * 37.5, math.sin(a + 0.05) * 37.5); c.stroke()
    c.set_source_rgba(1, 1, 1, 0.08); c.set_line_width(1.2); c.arc(0, 0, 29, 0, TAU); c.stroke(); c.arc(0, 0, 24.5, 0, TAU); c.stroke()
    c.arc(0, 0, 19, 0, TAU); c.set_source_rgb(0.035, 0.035, 0.04); c.fill()
    c.set_source_rgba(1, 1, 1, 0.16); c.set_line_width(1.4); c.arc(0, 0, 19, 0.6, 2.4); c.stroke()
    c.restore()
    grime(c, rnd, W, H, gy, rust=0, dirt=0.5)
    c.set_operator(cairo.OPERATOR_ATOP)                                                                 # dried mud in the tread
    for _ in range(26):
        c.set_source_rgba(0.34, 0.29, 0.22, 0.25 + rnd.random() * 0.25); c.arc(rnd.random() * W, gy - rnd.random() * 80, 0.8 + rnd.random() * 1.6, 0, TAU); c.fill()
    return s


def woodpile(rnd):
    W, H, cx, gy = 186, 92, 93.0, 84.0
    s, c = new(W, H); shadow(c, cx, gy, 90, 0.5)
    r = 11.5
    rows = [(7, 0.0), (6, 0.5), (5, 1.0), (3, 2.1)]
    logs = []
    for ri, (n, off) in enumerate(rows):
        for i in range(n):
            logs.append((cx - (7 * 2 * r) / 2 + r + (i + off) * 2 * r + (rnd.random() - 0.5) * 2, gy - r - ri * r * 1.72 + (rnd.random() - 0.5) * 1.5, r * (0.86 + rnd.random() * 0.2)))
    for x, y, rr_ in logs:                                                                              # each log end on: bark, sapwood, heart, rings, a split
        c.arc(x, y, rr_, 0, TAU); c.set_source_rgb(0.13, 0.095, 0.07); c.fill()
        g = cairo.RadialGradient(x - rr_ * 0.3, y - rr_ * 0.35, 1, x, y, rr_); g.add_color_stop_rgb(0, 0.74, 0.58, 0.38); g.add_color_stop_rgb(0.6, 0.58, 0.43, 0.26); g.add_color_stop_rgb(1, 0.36, 0.25, 0.15)
        c.arc(x, y, rr_ - 1.6, 0, TAU); c.set_source(g); c.fill()
        ox, oy = (rnd.random() - 0.5) * 2.5, (rnd.random() - 0.5) * 2.5
        c.arc(x + ox, y + oy, rr_ * 0.42, 0, TAU); c.set_source_rgba(0.40, 0.25, 0.14, 0.55); c.fill()
        for k in (0.3, 0.55, 0.78):
            c.set_source_rgba(0.26, 0.17, 0.09, 0.45); c.set_line_width(0.6); c.arc(x + ox * (1 - k), y + oy * (1 - k), (rr_ - 1.6) * k, 0, TAU); c.stroke()
        a = rnd.random() * TAU; c.set_source_rgba(0.12, 0.08, 0.05, 0.8); c.set_line_width(0.9)
        c.move_to(x + ox, y + oy); c.line_to(x + math.cos(a) * (rr_ - 2), y + math.sin(a) * (rr_ - 2)); c.stroke()
        c.set_source_rgba(0, 0, 0, 0.35); c.set_line_width(1.5); c.arc(x, y, rr_ - 0.8, 0.4, 2.6); c.stroke()   # shade where the next one sits on it
    c.set_operator(cairo.OPERATOR_ATOP)
    g = cairo.LinearGradient(0, gy - 80, 0, gy); g.add_color_stop_rgba(0, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0, 0, 0, 0.38); c.set_source(g); c.paint()
    c.set_operator(cairo.OPERATOR_OVER)
    for _ in range(18):                                                                                 # bark and chips on the ground
        c.set_source_rgba(0.42, 0.31, 0.19, 0.7); c.save(); c.translate(8 + rnd.random() * (W - 16), gy + rnd.random() * 3); c.rotate(rnd.random() * 3); c.rectangle(0, 0, 2 + rnd.random() * 3, 1); c.fill(); c.restore()
    return s


def busstop(rnd):
    W, H, cx, gy = 348, 339, 174.0, 331.0
    s, c = new(W, H); shadow(c, cx, gy, 170, 0.5)
    L, R, top = 22.0, 326.0, 20.0
    # the back wall: glass in three panes, one whole and dirty, one starred, one gone
    panes = [(L + 8, 96.0, "dirty"), (L + 106, 96.0, "star"), (L + 204, 92.0, "gone")]
    for px, pw, kind in panes:
        py, ph = top + 24, 210.0
        if kind != "gone":
            g = cairo.LinearGradient(px, py, px + pw, py + ph); g.add_color_stop_rgba(0, 0.50, 0.60, 0.66, 0.30); g.add_color_stop_rgba(0.5, 0.30, 0.38, 0.44, 0.16); g.add_color_stop_rgba(1, 0.20, 0.26, 0.30, 0.26)
            c.rectangle(px, py, pw, ph); c.set_source(g); c.fill()
            c.set_source_rgba(1, 1, 1, 0.10); c.move_to(px + 14, py + ph); c.line_to(px + 54, py); c.line_to(px + 70, py); c.line_to(px + 30, py + ph); c.close_path(); c.fill()   # the sky in it
            g = cairo.LinearGradient(0, py + ph - 70, 0, py + ph); g.add_color_stop_rgba(0, 0.2, 0.18, 0.14, 0); g.add_color_stop_rgba(1, 0.2, 0.18, 0.14, 0.5); c.rectangle(px, py + ph - 70, pw, 70); c.set_source(g); c.fill()   # splash dirt along the foot
        if kind == "star":
            sx, sy = px + 44, py + 92
            c.set_source_rgba(0.85, 0.92, 0.96, 0.7)
            for k in range(11):
                a = k * TAU / 11 + rnd.random() * 0.3; ln = 26 + rnd.random() * 60
                c.set_line_width(0.9); c.move_to(sx, sy); mx, my = sx + math.cos(a) * ln * 0.5 + (rnd.random() - 0.5) * 6, sy + math.sin(a) * ln * 0.5 + (rnd.random() - 0.5) * 6
                c.line_to(mx, my); c.line_to(sx + math.cos(a) * ln, sy + math.sin(a) * ln); c.stroke()
            for rr_ in (9, 19, 31):
                c.set_line_width(0.7); c.arc(sx, sy, rr_, rnd.random() * 2, 3 + rnd.random() * 2.5); c.stroke()
            c.set_source_rgb(0.03, 0.03, 0.04); c.arc(sx, sy, 3.2, 0, TAU); c.fill()
        if kind == "gone":                                                                              # teeth of glass left in the frame
            c.set_source_rgba(0.62, 0.74, 0.80, 0.5)
            for k in range(7):
                bx = px + k * pw / 7; c.move_to(bx, py + ph); c.line_to(bx + pw / 7, py + ph); c.line_to(bx + pw / 14 + (rnd.random() - 0.5) * 8, py + ph - 8 - rnd.random() * 26); c.close_path(); c.fill()
            c.move_to(px, py); c.line_to(px + 30, py); c.line_to(px, py + 44); c.close_path(); c.fill()
    # a timetable case on the first pane, the paper gone brown and hanging by a corner
    c.rectangle(L + 22, top + 60, 62, 84); c.set_source_rgb(0.15, 0.16, 0.18); c.fill(); c.rectangle(L + 26, top + 64, 54, 76); c.set_source_rgb(0.07, 0.08, 0.09); c.fill()
    c.save(); c.translate(L + 28, top + 66); c.rotate(0.12); c.rectangle(0, 0, 44, 62); c.set_source_rgb(0.60, 0.55, 0.44); c.fill()
    for k in range(9): c.set_source_rgba(0.2, 0.18, 0.15, 0.55); c.rectangle(4, 6 + k * 6, 26 + rnd.random() * 10, 1.4); c.fill()
    c.restore()
    # the frame: posts, rails, and a roof with thickness that overhangs toward us
    steel = (0.26, 0.28, 0.31)
    for px in (L, L + 100, L + 198, R - 8):
        c.rectangle(px, top + 14, 8, gy - top - 14); round_fill(c, px, px + 8, steel, hi=1.6, lo=0.35)
    for ry in (top + 20, top + 236):
        c.rectangle(L, ry, R - L, 6); g = cairo.LinearGradient(0, ry, 0, ry + 6); g.add_color_stop_rgb(0, 0.38, 0.40, 0.44); g.add_color_stop_rgb(1, 0.12, 0.13, 0.15); c.set_source(g); c.fill()
    c.move_to(L - 16, top + 16); c.line_to(R + 16, top + 16); c.line_to(R + 8, top); c.line_to(L - 8, top); c.close_path()
    g = cairo.LinearGradient(0, top, 0, top + 16); g.add_color_stop_rgb(0, 0.40, 0.42, 0.46); g.add_color_stop_rgb(1, 0.16, 0.17, 0.20); c.set_source(g); c.fill()
    c.rectangle(L - 16, top + 16, R - L + 32, 6); c.set_source_rgb(0.08, 0.085, 0.10); c.fill()
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(L, top + 22, R - L, 10); c.fill()                     # the roof's shade on the wall under it
    # the bench inside: slats on two brackets
    for bx in (L + 52, L + 246): c.rectangle(bx, gy - 78, 6, 78); round_fill(c, bx, bx + 6, steel)
    for k, tone in enumerate(((0.36, 0.25, 0.14), (0.30, 0.21, 0.12))):
        y = gy - 86 + k * 9; c.rectangle(L + 30, y, 246, 7); g = cairo.LinearGradient(0, y, 0, y + 7); g.add_color_stop_rgb(0, tone[0] * 1.3, tone[1] * 1.3, tone[2] * 1.3); g.add_color_stop_rgb(1, tone[0] * 0.5, tone[1] * 0.5, tone[2] * 0.5); c.set_source(g); c.fill()
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(L + 30, gy - 68, 246, 4); c.fill()
    for _ in range(40):                                                                                 # broken glass swept against the foot
        c.set_source_rgba(0.70, 0.82, 0.88, 0.35 + rnd.random() * 0.4); c.save(); c.translate(L + 200 + rnd.random() * 110, gy - 1 + rnd.random() * 4); c.rotate(rnd.random() * 3); c.rectangle(0, 0, 1.5 + rnd.random() * 3.5, 1.2); c.fill(); c.restore()
    grime(c, rnd, W, H, gy, rust=30, dirt=0.3)
    return s


if __name__ == "__main__":
    art = sys.argv[1].rstrip("/")
    for name, fn, seed in (("drum", drum, 2), ("street_tyres", tyres, 4), ("street_woodpile", woodpile, 6), ("street_busstop", busstop, 9)):
        fn(random.Random(seed)).write_to_png(art + "/" + name + "@3x.png")
