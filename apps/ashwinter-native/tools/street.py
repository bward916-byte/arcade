# Paints the street furniture as round, worn things lit from the upper left: the hydrant, the mailbox, the warning sign,
# the bins and the bench. Same picture sizes and foot points as before, so nothing in the code moves.
# Run: python3 street.py <Art folder>
import math, random, sys
import cairocffi as cairo

TAU = 6.2832


def new(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    return s, cairo.Context(s)


def shadow(ctx, cx, gy, r, a=0.5):
    g = cairo.RadialGradient(cx, gy, 1, cx, gy, r)
    g.add_color_stop_rgba(0, 0, 0, 0, a); g.add_color_stop_rgba(1, 0, 0, 0, 0)
    ctx.save(); ctx.translate(0, gy); ctx.scale(1, 0.13); ctx.translate(0, -gy); ctx.set_source(g); ctx.arc(cx, gy, r, 0, TAU); ctx.fill(); ctx.restore()


def round_fill(ctx, x0, x1, col, hi=1.45, lo=0.38):
    # a horizontal gradient that makes whatever path is current read as a cylinder
    g = cairo.LinearGradient(x0, 0, x1, 0)
    r, gg, b = col
    g.add_color_stop_rgb(0, r * 0.72, gg * 0.72, b * 0.72); g.add_color_stop_rgb(0.26, min(1, r * hi), min(1, gg * hi), min(1, b * hi))
    g.add_color_stop_rgb(0.6, r, gg, b); g.add_color_stop_rgb(1, r * lo, gg * lo, b * lo)
    ctx.set_source(g); ctx.fill()


def rrect(ctx, x, y, w, h, r):
    ctx.new_sub_path(); ctx.arc(x + w - r, y + r, r, -TAU / 4, 0); ctx.arc(x + w - r, y + h - r, r, 0, TAU / 4)
    ctx.arc(x + r, y + h - r, r, TAU / 4, TAU / 2); ctx.arc(x + r, y + r, r, TAU / 2, TAU * 0.75); ctx.close_path()


def grime(ctx, rnd, w, h, gy, rust=18, dirt=0.5):
    # kept inside what is already painted: rust spots with a run under each, road dirt rising from the foot, a fine grain
    ctx.save(); ctx.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(rust):
        x, y, r = rnd.random() * w, rnd.random() * gy, 1.2 + rnd.random() * 3.2
        ctx.set_source_rgba(0.36, 0.17, 0.07, 0.35 + rnd.random() * 0.3); ctx.arc(x, y, r, 0, TAU); ctx.fill()
        g = cairo.LinearGradient(0, y, 0, y + 9 + r * 4); g.add_color_stop_rgba(0, 0.30, 0.14, 0.06, 0.4); g.add_color_stop_rgba(1, 0.30, 0.14, 0.06, 0)
        ctx.set_source(g); ctx.rectangle(x - r * 0.5, y, r, 9 + r * 4); ctx.fill()
    g = cairo.LinearGradient(0, gy, 0, gy - h * 0.35); g.add_color_stop_rgba(0, 0.07, 0.06, 0.05, dirt); g.add_color_stop_rgba(1, 0.07, 0.06, 0.05, 0)
    ctx.set_source(g); ctx.paint()
    for _ in range(int(w * h / 22)):
        v = rnd.random(); ctx.set_source_rgba(v, v, v, 0.045); ctx.rectangle(rnd.random() * w, rnd.random() * h, 1.2, 1.2); ctx.fill()
    ctx.restore()


def hydrant(rnd):
    W, H, cx, gy = 156, 106, 78.0, 98.0
    s, c = new(W, H); shadow(c, cx, gy, 44)
    red = (0.47, 0.11, 0.09)
    c.rectangle(cx - 21, gy - 7, 42, 7); round_fill(c, cx - 21, cx + 21, (0.42, 0.09, 0.08))          # the foot flange
    for bx in (-16, -6, 6, 16):
        c.set_source_rgb(0.20, 0.19, 0.18); c.rectangle(cx + bx - 2, gy - 10, 4, 3.5); c.fill()
    for side in (-1, 1):                                                                                # the side outlets and their caps
        c.rectangle(cx + side * 13 - (0 if side > 0 else 14), gy - 52, 14, 15); round_fill(c, cx - 30, cx + 30, red)
        c.save(); c.translate(cx + side * 29, gy - 44.5); c.scale(0.45, 1); c.arc(0, 0, 9.5, 0, TAU); c.restore(); c.set_source_rgb(0.30, 0.06, 0.05 if side > 0 else 0.07); c.fill()
        c.save(); c.translate(cx + side * 30, gy - 44.5); c.scale(0.45, 1); c.arc(0, 0, 4, 0, TAU); c.restore(); c.set_source_rgb(0.16, 0.15, 0.14); c.fill()
    c.move_to(cx - 15, gy - 7); c.line_to(cx - 13.5, gy - 66); c.line_to(cx + 13.5, gy - 66); c.line_to(cx + 15, gy - 7); c.close_path(); round_fill(c, cx - 15, cx + 15, red)   # the barrel
    c.rectangle(cx - 17, gy - 70, 34, 5); round_fill(c, cx - 17, cx + 17, (0.44, 0.09, 0.08))           # the rim under the bonnet
    c.move_to(cx - 15, gy - 70); c.curve_to(cx - 15, gy - 88, cx + 15, gy - 88, cx + 15, gy - 70); c.close_path(); round_fill(c, cx - 15, cx + 15, red)   # the bonnet
    c.rectangle(cx - 4.5, gy - 92, 9, 8); round_fill(c, cx - 4.5, cx + 4.5, (0.30, 0.28, 0.26))        # the working nut
    c.arc(cx, gy - 40, 9.5, 0, TAU); c.set_source_rgb(0.40, 0.085, 0.07); c.fill()                      # the front outlet, its cap and five-sided nut
    c.arc(cx - 0.8, gy - 40.8, 8, 0, TAU); c.set_source_rgb(0.62, 0.14, 0.11); c.fill()
    c.move_to(cx + 4.2, gy - 40)
    for k in range(1, 5): c.line_to(cx + 4.2 * math.cos(k * TAU / 5), gy - 40 + 4.2 * math.sin(k * TAU / 5))
    c.close_path(); c.set_source_rgb(0.22, 0.21, 0.20); c.fill()
    c.set_source_rgba(0.15, 0.14, 0.13, 0.9); c.set_line_width(1.1); c.set_dash([2.2, 1.6])            # the chain from the cap
    c.move_to(cx + 8, gy - 36); c.curve_to(cx + 12, gy - 22, cx + 17, gy - 26, cx + 15, gy - 46); c.stroke(); c.set_dash([])
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(cx - 14, gy - 65.5, 28, 1.6); c.fill()               # shade under the rim
    grime(c, rnd, W, H, gy, rust=14, dirt=0.6)
    c.set_operator(cairo.OPERATOR_ATOP)                                                                 # paint flaked to bare iron
    for _ in range(9):
        x, y = cx - 12 + rnd.random() * 24, gy - 60 + rnd.random() * 50
        c.set_source_rgba(0.24, 0.22, 0.20, 0.8); c.save(); c.translate(x, y); c.scale(1, 0.6 + rnd.random()); c.arc(0, 0, 1 + rnd.random() * 2.2, 0, TAU); c.restore(); c.fill()
    return s


def mailbox(rnd):
    W, H, cx, gy = 156, 163, 78.0, 155.0
    s, c = new(W, H); shadow(c, cx, gy, 40)
    c.save(); c.translate(cx, gy); c.rotate(-0.035)                                                     # the post has settled a little
    c.rectangle(-6, -100, 12, 100); g = cairo.LinearGradient(-6, 0, 6, 0); g.add_color_stop_rgb(0, 0.33, 0.25, 0.17); g.add_color_stop_rgb(0.35, 0.40, 0.31, 0.21); g.add_color_stop_rgb(1, 0.16, 0.12, 0.08); c.set_source(g); c.fill()
    for _ in range(24):                                                                                 # grain and checks in the wood
        x = -5 + rnd.random() * 10; y = -98 + rnd.random() * 90
        c.set_source_rgba(0.10, 0.07, 0.05, 0.5); c.set_line_width(0.7); c.move_to(x, y); c.line_to(x + (rnd.random() - 0.5), y + 6 + rnd.random() * 16); c.stroke()
    c.move_to(-6, -72); c.line_to(-30, -98); c.line_to(-30, -92); c.line_to(-6, -62); c.close_path(); c.set_source_rgb(0.22, 0.17, 0.11); c.fill()   # the brace under the arm
    c.rectangle(-40, -106, 74, 7); g = cairo.LinearGradient(0, -106, 0, -99); g.add_color_stop_rgb(0, 0.40, 0.31, 0.21); g.add_color_stop_rgb(1, 0.17, 0.13, 0.09); c.set_source(g); c.fill()   # the arm
    # the box, seen from the side: a long body, light along the top of its arch and dark under it
    def body(): rrect(c, -44, -138, 84, 32, 7)
    body(); g = cairo.LinearGradient(0, -138, 0, -106)
    g.add_color_stop_rgb(0, 0.50, 0.51, 0.50); g.add_color_stop_rgb(0.2, 0.42, 0.43, 0.42); g.add_color_stop_rgb(0.7, 0.26, 0.27, 0.27); g.add_color_stop_rgb(1, 0.13, 0.135, 0.14)
    c.set_source(g); c.fill()
    c.set_source_rgba(0, 0, 0, 0.5); c.set_line_width(1.2); c.move_to(32, -137); c.line_to(32, -107); c.stroke()             # the door seam and its catch
    c.set_source_rgb(0.55, 0.55, 0.53); c.rectangle(34, -141, 5, 6); c.fill()
    c.set_source_rgba(1, 1, 1, 0.16); c.set_line_width(1.4); c.move_to(-38, -135.5); c.line_to(30, -135.5); c.stroke()
    for rx in (-36, -12, 12, 26):                                                                       # rivets along the foot
        c.set_source_rgb(0.42, 0.42, 0.41); c.arc(rx, -110, 1.3, 0, TAU); c.fill()
    c.set_source_rgba(0.08, 0.08, 0.09, 0.55); c.save(); c.translate(-14, -122); c.scale(1.6, 1); c.arc(0, 0, 5, 0, TAU); c.restore(); c.fill()   # a dent
    c.set_source_rgba(1, 1, 1, 0.10); c.save(); c.translate(-15, -124.5); c.scale(1.6, 0.5); c.arc(0, 0, 4, 0, TAU); c.restore(); c.fill()
    c.set_source_rgb(0.30, 0.30, 0.29); c.arc(8, -116, 2.4, 0, TAU); c.fill()                                           # the flag on its pivot, left up
    c.set_source_rgb(0.55, 0.11, 0.09); c.rectangle(6.8, -150, 2.6, 34); c.fill(); c.rectangle(9, -150, 13, 9); c.fill()
    c.set_source_rgba(1, 0.7, 0.6, 0.25); c.rectangle(9, -150, 13, 2); c.fill()
    c.restore()
    grime(c, rnd, W, H, gy, rust=20, dirt=0.45)
    return s


def sign(rnd):
    W, H, cx, gy = 156, 344, 78.0, 336.0
    s, c = new(W, H); shadow(c, cx, gy, 34)
    c.save(); c.translate(cx, gy); c.rotate(0.05)                                                       # knocked a few degrees off true
    c.rectangle(-9, -6, 18, 6); c.set_source_rgb(0.30, 0.30, 0.30); c.fill()                            # the concrete it stands in
    c.rectangle(-3.5, -300, 7, 296); round_fill(c, -3.5, 3.5, (0.42, 0.44, 0.45), hi=1.5, lo=0.4)      # the post, and the row of holes down it
    hy = -14.0
    while hy > -230: c.set_source_rgba(0.05, 0.05, 0.06, 0.85); c.arc(0, hy, 1.25, 0, TAU); c.fill(); hy -= 9
    def tri(k):
        c.new_sub_path(); pts = [(0, -328 + k * 1.2), (50 - k, -238 - k * 0.55), (-50 + k, -238 - k * 0.55)]
        for i, (x, y) in enumerate(pts):
            nx, ny = pts[(i + 1) % 3]; px, py = pts[(i - 1) % 3]
            ax, ay = x + (px - x) * 0.09, y + (py - y) * 0.09; bx, by = x + (nx - x) * 0.09, y + (ny - y) * 0.09
            (c.move_to if i == 0 else c.line_to)(ax, ay); c.curve_to(x, y, x, y, bx, by)
        c.close_path()
    tri(-2); c.set_source_rgb(0.20, 0.20, 0.20); c.fill()                                               # the plate's back edge
    tri(0); g = cairo.LinearGradient(-50, -328, 50, -238); g.add_color_stop_rgb(0, 0.86, 0.70, 0.16); g.add_color_stop_rgb(0.5, 0.74, 0.58, 0.11); g.add_color_stop_rgb(1, 0.50, 0.38, 0.07); c.set_source(g); c.fill()
    tri(6); c.set_source_rgb(0.07, 0.07, 0.07); c.set_line_width(4.5); c.stroke()
    c.set_source_rgb(0.07, 0.07, 0.07); c.move_to(-4, -298); c.line_to(4, -298); c.line_to(2.2, -266); c.line_to(-2.2, -266); c.close_path(); c.fill(); c.arc(0, -256, 3.6, 0, TAU); c.fill()
    for bx, by in ((0, -300.5), (0, -246)):                                                             # the two bolts, rust running from each
        g = cairo.LinearGradient(0, by, 0, by + 26); g.add_color_stop_rgba(0, 0.36, 0.17, 0.06, 0.55); g.add_color_stop_rgba(1, 0.36, 0.17, 0.06, 0); c.set_source(g); c.rectangle(bx - 2, by, 4, 26); c.fill()
        c.set_source_rgb(0.50, 0.50, 0.48); c.arc(bx, by, 2.2, 0, TAU); c.fill()
    for hx, hy2 in ((-17, -262), (21, -251), (8, -284)):                                                # somebody has been shooting at it
        c.set_source_rgba(0.78, 0.78, 0.74, 0.9); c.arc(hx, hy2, 3.6, 0, TAU); c.fill(); c.set_source_rgb(0.03, 0.03, 0.04); c.arc(hx, hy2, 2.1, 0, TAU); c.fill()
    c.set_source_rgba(1, 1, 1, 0.13); c.move_to(-30, -250); c.line_to(-4, -312); c.line_to(4, -312); c.line_to(-18, -250); c.close_path(); c.fill()   # a sheen across the plate
    c.restore()
    grime(c, rnd, W, H, gy, rust=10, dirt=0.25)
    return s


def bins(rnd):
    W, H, gy = 179, 124, 116.0
    s, c = new(W, H); shadow(c, 62, gy, 62); shadow(c, 150, gy, 30, 0.4)
    def can(cx, col, lid_off, lean):
        c.save(); c.translate(cx, gy); c.rotate(lean)
        c.move_to(-25, -74); c.line_to(25, -74); c.line_to(21, 0); c.line_to(-21, 0); c.close_path(); round_fill(c, -25, 25, col, hi=1.5, lo=0.36)
        for k in range(-4, 5):                                                                          # the pressed ribs
            x = k * 5.0; t = 0.14 + 0.1 * (1 - abs(k) / 5)
            c.set_source_rgba(0, 0, 0, t + 0.12); c.set_line_width(1.5); c.move_to(x * 1.02, -60); c.line_to(x * 0.86, -8); c.stroke()
            c.set_source_rgba(1, 1, 1, t * 0.7); c.set_line_width(0.8); c.move_to(x * 1.02 - 1.5, -60); c.line_to(x * 0.86 - 1.5, -8); c.stroke()
        for y in (-66, -5):                                                                             # the rolled hoops
            c.rectangle(-25.5 if y < -30 else -22, y, 51 if y < -30 else 44, 3.4); round_fill(c, -25, 25, (col[0] * 1.15, col[1] * 1.15, col[2] * 1.15))
        for sx in (-1, 1):                                                                              # drop handles
            c.set_source_rgba(0.08, 0.08, 0.08, 0.9); c.set_line_width(1.6); c.arc(sx * 24.5, -54, 4.5, 0, TAU / 2); c.stroke()
        if lid_off:                                                                                     # open: the dark inside and what is in it
            c.save(); c.translate(0, -74); c.scale(1, 0.24); c.arc(0, 0, 25, 0, TAU); c.restore(); c.set_source_rgb(0.035, 0.035, 0.04); c.fill()
            c.save(); c.translate(-4, -76); c.scale(1, 0.5); c.arc(0, 0, 13, TAU / 2, TAU); c.restore(); c.set_source_rgb(0.11, 0.11, 0.12); c.fill()
            c.save(); c.translate(0, -74); c.scale(1, 0.24); c.arc(0, 0, 25, 0, TAU); c.restore(); c.set_source_rgba(0.6, 0.6, 0.6, 0.6); c.set_line_width(4); c.stroke()
        else:                                                                                           # the lid: a shallow dome, a rim and a handle
            c.move_to(-28, -74); c.curve_to(-24, -88, 24, -88, 28, -74); c.close_path(); round_fill(c, -28, 28, (col[0] * 1.1, col[1] * 1.1, col[2] * 1.1), hi=1.55)
            c.rectangle(-28.5, -76, 57, 4.5); round_fill(c, -28, 28, col)
            c.set_source_rgb(0.12, 0.12, 0.12); c.set_line_width(2); c.arc(0, -83.5, 5, TAU / 2, TAU); c.stroke()
        c.restore()
    can(36, (0.24, 0.34, 0.24), False, -0.02)
    can(94, (0.44, 0.46, 0.47), True, 0.035)
    c.save(); c.translate(150, gy - 3); c.rotate(-0.12)                                                 # the other lid, lying where it fell
    c.scale(1, 0.3); c.arc(0, 0, 27, 0, TAU); c.restore(); c.set_source_rgb(0.20, 0.21, 0.22); c.fill()
    c.save(); c.translate(149, gy - 5.5); c.rotate(-0.12); c.scale(1, 0.26); c.arc(0, 0, 25, 0, TAU); c.restore()
    g = cairo.LinearGradient(124, 0, 176, 0); g.add_color_stop_rgb(0, 0.52, 0.54, 0.55); g.add_color_stop_rgb(1, 0.24, 0.25, 0.26); c.set_source(g); c.fill()
    c.set_source_rgb(0.10, 0.10, 0.10); c.set_line_width(1.8); c.arc(149, gy - 6, 4.5, TAU / 2, TAU); c.stroke()
    grime(c, rnd, W, H, gy, rust=26, dirt=0.5)
    return s


def bench(rnd):
    W, H, cx, gy = 212, 133, 106.0, 125.0
    s, c = new(W, H); shadow(c, cx, gy, 96, 0.45)
    def slat(x, y, w, h, tone, sag=0.0):
        c.save(); c.translate(x, y); c.rotate(sag)
        g = cairo.LinearGradient(0, 0, 0, h); g.add_color_stop_rgb(0, tone[0] * 1.3, tone[1] * 1.3, tone[2] * 1.3); g.add_color_stop_rgb(0.25, *tone); g.add_color_stop_rgb(1, tone[0] * 0.5, tone[1] * 0.5, tone[2] * 0.5)
        c.rectangle(0, 0, w, h); c.set_source(g); c.fill(); c.rectangle(0, 0, w, h); c.clip()
        for _ in range(int(w / 9)):                                                                     # grain, and knots here and there
            gx = rnd.random() * w; gl = 12 + rnd.random() * 30
            c.set_source_rgba(0.10, 0.07, 0.04, 0.35); c.set_line_width(0.6); c.move_to(gx, 1 + rnd.random() * (h - 2)); c.rel_line_to(gl, (rnd.random() - 0.5) * 1.2); c.stroke()
        if rnd.random() < 0.6:
            kx = 10 + rnd.random() * (w - 20); c.set_source_rgba(0.10, 0.07, 0.04, 0.6); c.save(); c.translate(kx, h / 2); c.scale(1.6, 1); c.arc(0, 0, 1.6, 0, TAU); c.restore(); c.fill()
        for bx in (10, w - 10):
            c.set_source_rgb(0.16, 0.16, 0.16); c.arc(bx, h / 2, 1.5, 0, TAU); c.fill(); c.set_source_rgba(1, 1, 1, 0.25); c.arc(bx - 0.4, h / 2 - 0.4, 0.6, 0, TAU); c.fill()
        c.restore()
    for sx in (-1, 1):                                                                                  # cast ends: a back that leans, a leg that splays, an arm that curls
        x = cx + sx * 82
        c.set_source_rgb(0.12, 0.12, 0.13); c.set_line_width(6); c.set_line_cap(cairo.LINE_CAP_ROUND)
        c.move_to(x - 3, gy - 96); c.curve_to(x - 1, gy - 70, x + 1, gy - 52, x + 3, gy - 44); c.line_to(x + 9, gy - 2); c.stroke()
        c.move_to(x + 3, gy - 44); c.curve_to(x - 4, gy - 36, x - 12, gy - 20, x - 13, gy - 2); c.stroke()
        c.set_line_width(4); c.move_to(x - 2, gy - 66); c.curve_to(x + 12, gy - 72, x + 22, gy - 62, x + 14, gy - 54); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.12); c.set_line_width(1.2); c.move_to(x - 4.5, gy - 94); c.curve_to(x - 2.5, gy - 70, x - 0.5, gy - 52, x + 1.5, gy - 44); c.stroke()
        c.set_source_rgb(0.10, 0.10, 0.10); c.rectangle(x + 3, gy - 3, 12, 3); c.fill(); c.rectangle(x - 19, gy - 3, 12, 3); c.fill()
    wood = (0.42, 0.29, 0.16)
    slat(cx - 86, gy - 96, 172, 9, wood); slat(cx - 86, gy - 82, 172, 9, (0.38, 0.27, 0.15))
    slat(cx - 86, gy - 68, 96, 9, (0.40, 0.28, 0.16), 0.0); slat(cx + 30, gy - 68, 56, 9, (0.36, 0.25, 0.14), 0.16)   # one back slat snapped, the short end hanging
    c.set_source_rgb(0.62, 0.50, 0.34)                                                                  # the pale wood of the break
    c.move_to(cx + 10, gy - 68); c.line_to(cx + 15, gy - 65); c.line_to(cx + 11, gy - 62); c.line_to(cx + 16, gy - 59); c.line_to(cx + 10, gy - 59); c.close_path(); c.fill()
    slat(cx - 88, gy - 50, 176, 7, (0.44, 0.31, 0.17)); slat(cx - 88, gy - 43, 176, 5, (0.30, 0.21, 0.12))        # the seat, edge on, and the shade under it
    c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(cx - 88, gy - 38, 176, 3); c.fill()
    grime(c, rnd, W, H, gy, rust=6, dirt=0.35)
    return s


def dumpster(rnd):
    W, H, cx, gy = 297, 203, 148.0, 195.0
    s, c = new(W, H); shadow(c, cx, gy, 140, 0.55)
    for wx in (cx - 100, cx + 100):                                                                    # casters under it
        c.set_source_rgb(0.16, 0.16, 0.17); c.rectangle(wx - 3, gy - 22, 6, 12); c.fill()
        c.set_source_rgb(0.05, 0.05, 0.05); c.arc(wx, gy - 8, 8, 0, TAU); c.fill(); c.set_source_rgb(0.26, 0.26, 0.27); c.arc(wx, gy - 8, 3, 0, TAU); c.fill()
    # bags heaped over the rim, behind the front wall
    for bx, by, br, tone in ((cx - 52, gy - 150, 26, 0.085), (cx - 6, gy - 158, 30, 0.11), (cx + 44, gy - 148, 24, 0.07)):
        g = cairo.RadialGradient(bx - br * 0.35, by - br * 0.4, 2, bx, by, br * 1.2); g.add_color_stop_rgb(0, tone * 2.6, tone * 2.6, tone * 2.8); g.add_color_stop_rgb(1, tone * 0.6, tone * 0.6, tone * 0.7)
        c.save(); c.translate(bx, by); c.scale(1.25, 1); c.arc(0, 0, br, 0, TAU); c.restore(); c.set_source(g); c.fill()
        c.set_source_rgba(1, 1, 1, 0.10); c.set_line_width(1)
        for _ in range(5): a0 = rnd.random() * TAU; c.move_to(bx, by - br * 0.7); c.line_to(bx + math.cos(a0) * br * 0.9, by + math.sin(a0) * br * 0.5); c.stroke()
        c.set_source_rgb(tone * 1.8, tone * 1.8, tone * 1.9); c.move_to(bx - 4, by - br + 2); c.line_to(bx + 5, by - br + 2); c.line_to(bx + 8, by - br - 9); c.line_to(bx - 6, by - br - 7); c.close_path(); c.fill()   # the knot
    # the lid thrown back, seen edge on
    c.move_to(cx + 96, gy - 132); c.line_to(cx + 136, gy - 186); c.line_to(cx + 141, gy - 182); c.line_to(cx + 104, gy - 130); c.close_path(); c.set_source_rgb(0.10, 0.10, 0.11); c.fill()
    blue = (0.20, 0.27, 0.36)
    def wall():
        c.move_to(cx - 128, gy - 132); c.line_to(cx + 128, gy - 132); c.line_to(cx + 114, gy - 20); c.line_to(cx - 114, gy - 20); c.close_path()
    wall(); g = cairo.LinearGradient(0, gy - 132, 0, gy - 20); g.add_color_stop_rgb(0, blue[0] * 1.35, blue[1] * 1.35, blue[2] * 1.35); g.add_color_stop_rgb(0.5, *blue); g.add_color_stop_rgb(1, blue[0] * 0.45, blue[1] * 0.45, blue[2] * 0.45)
    c.set_source(g); c.fill_preserve(); c.save(); c.clip()
    for k in range(-3, 4):                                                                              # pressed channels down the wall
        x = cx + k * 34
        c.set_source_rgba(0, 0, 0, 0.30); c.rectangle(x - 5, gy - 122, 10, 96); c.fill()
        c.set_source_rgba(1, 1, 1, 0.10); c.rectangle(x - 7, gy - 122, 2, 96); c.fill(); c.set_source_rgba(0, 0, 0, 0.22); c.rectangle(x + 5, gy - 122, 2, 96); c.fill()
    g = cairo.LinearGradient(cx - 128, 0, cx + 128, 0); g.add_color_stop_rgba(0, 1, 1, 1, 0.07); g.add_color_stop_rgba(0.5, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0, 0, 0, 0.3); c.set_source(g); c.paint()
    c.set_source_rgba(0.80, 0.78, 0.70, 0.5); c.set_line_width(2.6); c.set_line_cap(cairo.LINE_CAP_ROUND)   # paint somebody left: a cross in a ring
    c.arc(cx + 60, gy - 74, 17, 0.3, TAU - 0.2); c.stroke(); c.move_to(cx + 49, gy - 85); c.line_to(cx + 71, gy - 63); c.stroke(); c.move_to(cx + 71, gy - 85); c.line_to(cx + 49, gy - 63); c.stroke()
    for dx, dy, dr in ((cx - 70, gy - 60, 13), (cx + 8, gy - 96, 9)):                                   # dents: a dark hollow with a lit lower lip
        g = cairo.RadialGradient(dx, dy, 1, dx, dy, dr); g.add_color_stop_rgba(0, 0, 0, 0, 0.4); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.arc(dx, dy, dr, 0, TAU); c.fill()
        c.set_source_rgba(1, 1, 1, 0.10); c.set_line_width(1.2); c.arc(dx, dy, dr * 0.8, 0.5, 2.2); c.stroke()
    c.restore(); c.new_path()
    c.rectangle(cx - 132, gy - 139, 264, 8); g = cairo.LinearGradient(0, gy - 139, 0, gy - 131); g.add_color_stop_rgb(0, 0.36, 0.44, 0.54); g.add_color_stop_rgb(1, 0.10, 0.13, 0.18); c.set_source(g); c.fill()   # the rolled rim
    c.rectangle(cx - 116, gy - 24, 232, 5); c.set_source_rgb(0.07, 0.09, 0.12); c.fill()
    for sx in (-1, 1):                                                                                  # the pockets the truck's forks take
        x = cx + sx * 124
        c.rectangle(x - 9, gy - 100, 18, 30); c.set_source_rgb(0.13, 0.17, 0.23); c.fill(); c.rectangle(x - 5, gy - 95, 10, 20); c.set_source_rgb(0.03, 0.03, 0.04); c.fill()
        c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(x - 9, gy - 100, 18, 1.5); c.fill()
    grime(c, rnd, W, H, gy, rust=20, dirt=0.55)
    c.set_operator(cairo.OPERATOR_ATOP)                                                                 # long runs of rust and wet from the rim
    for _ in range(12):
        x = cx - 120 + rnd.random() * 240; ln = 20 + rnd.random() * 60
        g = cairo.LinearGradient(0, gy - 131, 0, gy - 131 + ln); g.add_color_stop_rgba(0, 0.30, 0.15, 0.06, 0.5); g.add_color_stop_rgba(1, 0.30, 0.15, 0.06, 0); c.set_source(g); c.rectangle(x, gy - 131, 1.5 + rnd.random() * 3, ln); c.fill()
    return s


def barrier(rnd):
    W, H, cx, gy = 268, 130, 138.0, 122.0
    s, c = new(W, H); shadow(c, cx, gy, 120, 0.45)
    for sx in (-1, 1):                                                                                  # two trestles, the far leg darker than the near
        x = cx + sx * 96
        for dx, tone in ((-13, 0.12), (13, 0.24)):
            c.move_to(x - 3, gy - 84); c.line_to(x + 3, gy - 84); c.line_to(x + dx + 3.5, gy); c.line_to(x + dx - 3.5, gy); c.close_path()
            g = cairo.LinearGradient(x + dx - 4, 0, x + dx + 4, 0); g.add_color_stop_rgb(0, tone * 1.5, tone * 1.5, tone * 1.55); g.add_color_stop_rgb(1, tone * 0.6, tone * 0.6, tone * 0.65); c.set_source(g); c.fill()
        c.set_source_rgb(0.15, 0.15, 0.16); c.rectangle(x - 9, gy - 40, 18, 3); c.fill()               # the tie between the legs
    # the board: a plank with a face, a lit top edge and thickness, striped
    bx, by, bw, bh = 6.0, gy - 104, 256.0, 30.0
    c.rectangle(bx, by + bh, bw, 4); c.set_source_rgb(0.20, 0.19, 0.17); c.fill()
    c.rectangle(bx, by, bw, bh); c.set_source_rgb(0.80, 0.78, 0.72); c.fill_preserve(); c.save(); c.clip()
    x = bx - 40
    while x < bx + bw + 10:
        c.move_to(x, by + bh); c.line_to(x + 18, by + bh); c.line_to(x + 18 + bh * 0.9, by); c.line_to(x + bh * 0.9, by); c.close_path(); c.set_source_rgb(0.60, 0.13, 0.10); c.fill(); x += 38
    g = cairo.LinearGradient(0, by, 0, by + bh); g.add_color_stop_rgba(0, 1, 1, 1, 0.20); g.add_color_stop_rgba(0.25, 1, 1, 1, 0); g.add_color_stop_rgba(1, 0, 0, 0, 0.35); c.set_source(g); c.paint()
    for _ in range(16):                                                                                 # paint chipped back to wood, and a split along the grain
        px, py = bx + rnd.random() * bw, by + rnd.random() * bh
        c.set_source_rgba(0.36, 0.28, 0.19, 0.85); c.save(); c.translate(px, py); c.scale(1 + rnd.random() * 2.5, 1); c.arc(0, 0, 1 + rnd.random() * 2, 0, TAU); c.restore(); c.fill()
    c.set_source_rgba(0.10, 0.08, 0.06, 0.7); c.set_line_width(1); c.move_to(bx + 150, by + 12); c.curve_to(bx + 180, by + 10, bx + 215, by + 15, bx + bw, by + 13); c.stroke()
    c.restore(); c.new_path()
    for px in (cx - 96, cx + 96):
        c.set_source_rgb(0.30, 0.30, 0.30); c.arc(px, by + bh / 2, 2.4, 0, TAU); c.fill()
    c.rectangle(cx - 106, by - 6, 12, 6); c.set_source_rgb(0.14, 0.14, 0.15); c.fill()                  # a dead warning lamp on one end
    g = cairo.RadialGradient(cx - 102, by - 15, 1, cx - 100, by - 13, 9); g.add_color_stop_rgb(0, 0.62, 0.42, 0.12); g.add_color_stop_rgb(1, 0.26, 0.15, 0.04); c.set_source(g); c.arc(cx - 100, by - 13, 8, 0, TAU); c.fill()
    grime(c, rnd, W, H, gy, rust=8, dirt=0.4)
    return s


if __name__ == "__main__":
    art = sys.argv[1].rstrip("/")
    for name, fn, seed in (("street_hydrant", hydrant, 3), ("street_mailbox", mailbox, 5), ("street_sign", sign, 8), ("street_bins", bins, 13), ("street_bench", bench, 21), ("street_dumpster", dumpster, 34), ("street_barrier", barrier, 55)):
        fn(random.Random(seed)).write_to_png(art + "/" + name + "@3x.png")
