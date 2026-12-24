# Paints the street pines (lib_pine, lib_pine_snow) as real conifers: a tapered trunk, drooping boughs built
# from needle sprays, dark inside and lit from above, a few dead limbs, and (winter) snow lying on the boughs.
# Run: python3 pine.py <Art folder>
import math, random, sys
import cairocffi as cairo

W, H = 270, 410
CX, BASE = 135.0, 404.0


def bough(ctx, rnd, x0, y0, ang, length, droop, snow, dead):
    # the limb itself, sagging toward its tip
    pts = []
    x, y, a = x0, y0, ang
    steps = max(4, int(length / 7))
    for i in range(steps + 1):
        pts.append((x, y))
        a += droop / steps
        x += math.cos(a) * length / steps
        y += math.sin(a) * length / steps
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    for i in range(len(pts) - 1):
        ctx.set_source_rgba(0.13, 0.10, 0.08, 1)
        ctx.set_line_width(max(0.8, 3.4 * (1 - i / len(pts))))
        ctx.move_to(*pts[i]); ctx.line_to(*pts[i + 1]); ctx.stroke()
    if dead:
        for i in range(2, len(pts), 2):   # bare twigs
            px, py = pts[i]
            for s in (-1, 1):
                ta = ang + s * (0.7 + rnd.random() * 0.5)
                tl = 5 + rnd.random() * 9
                ctx.set_source_rgba(0.15, 0.12, 0.10, 0.9); ctx.set_line_width(0.8)
                ctx.move_to(px, py); ctx.line_to(px + math.cos(ta) * tl, py + math.sin(ta) * tl); ctx.stroke()
        return None
    side = 1 if math.cos(ang) >= 0 else -1
    # needle sprays hung along the limb: three passes, dark underneath to light on top
    for layer, (col, up, alpha) in enumerate([((0.055, 0.10, 0.075), 5.5, 0.95), ((0.11, 0.19, 0.14), 1.5, 0.9), ((0.19, 0.30, 0.21), -2.5, 0.75)]):
        for i in range(1, len(pts)):
            t = i / (len(pts) - 1)
            px, py = pts[i]
            n = 16 if layer < 2 else 8
            for _ in range(n):
                ox = px + (rnd.random() - 0.5) * 9
                oy = py + up + (rnd.random() - 0.3) * (9 - 4 * t)
                na = ang + side * (0.25 + rnd.random() * 0.9) * (1 if rnd.random() > 0.35 else -0.6) + 0.5 * side
                nl = (6.5 + rnd.random() * 6.5) * (1 - 0.35 * t)
                j = (rnd.random() - 0.5) * 0.04
                ctx.set_source_rgba(col[0] + j, col[1] + j, col[2] + j, alpha)
                ctx.set_line_width(0.9 + rnd.random() * 0.5)
                ctx.move_to(ox, oy); ctx.line_to(ox + math.cos(na) * nl, oy + abs(math.sin(na)) * nl * 0.8 + 1.5); ctx.stroke()
    return pts


def snow_on(ctx, rnd, pts):
    # snow lying along the top of the outer part of a bough, thicker toward the tip, a blue shade under it
    n = len(pts); i = max(1, int(n * 0.3)) + rnd.randrange(2)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    while i < n - 1:
        run = 3 + rnd.randrange(4); seg = pts[i:i + run + 1]
        if len(seg) >= 2:
            t = i / (n - 1); wd = 3.6 + 3.4 * t + rnd.random() * 1.6
            for col, dy, al, k in (((0.48, 0.56, 0.68), 0.4, 0.9, 1.0), ((0.91, 0.94, 0.97), -1.6, 0.98, 0.78)):
                ctx.set_source_rgba(col[0], col[1], col[2], al); ctx.set_line_width(wd * k)
                ctx.move_to(seg[0][0], seg[0][1] + dy - wd * 0.35)
                for q in seg[1:]: ctx.line_to(q[0], q[1] + dy - wd * 0.35 + (rnd.random() - 0.5) * 1.2)
                ctx.stroke()
        i += run + 1 + (1 if rnd.random() < 0.4 else 0)


def paint(snow, seed):
    rnd = random.Random(seed)
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    ctx = cairo.Context(surf)
    top = 14.0
    # ground shadow
    g = cairo.RadialGradient(CX, BASE, 2, CX, BASE, 60)
    g.add_color_stop_rgba(0, 0, 0, 0, 0.45); g.add_color_stop_rgba(1, 0, 0, 0, 0)
    ctx.save(); ctx.translate(0, BASE); ctx.scale(1, 0.12); ctx.translate(0, -BASE); ctx.set_source(g); ctx.arc(CX, BASE, 60, 0, 6.2832); ctx.fill(); ctx.restore()
    # trunk: tapered, bark lines, lit on the left
    def tw(y): return 2.0 + 7.5 * (y - top) / (BASE - top)
    ctx.move_to(CX - tw(BASE) - 3, BASE); ctx.line_to(CX - tw(top), top); ctx.line_to(CX + tw(top), top); ctx.line_to(CX + tw(BASE) + 3, BASE); ctx.close_path()
    lg = cairo.LinearGradient(CX - 10, 0, CX + 10, 0)
    lg.add_color_stop_rgb(0, 0.27, 0.21, 0.16); lg.add_color_stop_rgb(0.45, 0.19, 0.145, 0.11); lg.add_color_stop_rgb(1, 0.09, 0.07, 0.055)
    ctx.set_source(lg); ctx.fill()
    for _ in range(46):
        y = top + 60 + rnd.random() * (BASE - top - 62); x = CX + (rnd.random() - 0.5) * 2 * tw(y) * 0.8
        ctx.set_source_rgba(0.05, 0.04, 0.03, 0.55); ctx.set_line_width(0.8)
        ctx.move_to(x, y); ctx.line_to(x + (rnd.random() - 0.5) * 1.5, y + 5 + rnd.random() * 9); ctx.stroke()
    # boughs, lowest first so the upper ones lie over them
    tiers = 15
    limbs = []
    for i in range(tiers):
        t = i / (tiers - 1)                       # 0 at the bottom, 1 at the top
        y = BASE - 112 - t * (BASE - 112 - top - 16)
        reach = (118 - 96 * t ** 0.85) * (0.9 + rnd.random() * 0.2)
        for side in (-1, 1):
            for b in range(2 if t < 0.75 else 1):
                ln = reach * (1.0 if b == 0 else 0.62) * (0.85 + rnd.random() * 0.25)
                ang = (0.30 - 0.5 * t) + (rnd.random() - 0.5) * 0.25 + (0.18 if b else 0)
                a = ang if side == 1 else math.pi - ang
                limbs.append((y + (rnd.random() - 0.5) * 10 + (6 if b else 0), a, ln, side, t))
        if t > 0.08:   # boughs that come toward us, hanging over the trunk
            for b in range(2):
                fa = math.pi / 2 + (rnd.random() - 0.5) * 1.3
                limbs.append((y + 4 + rnd.random() * 12, fa, reach * (0.22 + rnd.random() * 0.14), 1 if math.cos(fa) >= 0 else -1, t))
    limbs.sort(key=lambda l: -l[0])
    missing = set(rnd.sample(range(len(limbs)), 3))
    for k, (y, a, ln, side, t) in enumerate(limbs):
        dead = k in missing and t < 0.6
        droop = (0.34 + rnd.random() * 0.18) * (1 - 0.5 * t) * side
        pts = bough(ctx, rnd, CX + side * tw(y) * 0.5, y, a, ln * (0.6 if dead else 1), droop, snow, dead)
        if snow and pts and abs(math.cos(a)) > 0.6: snow_on(ctx, rnd, pts)
    # the leader at the very top
    for side in (-1, 1):
        for j in range(14):
            y = top + 2 + j * 2.2
            ctx.set_source_rgba(0.12, 0.21, 0.15, 0.95); ctx.set_line_width(1.0)
            ctx.move_to(CX, y); ctx.line_to(CX + side * (2 + j * 0.9 + rnd.random() * 2), y + 4 + rnd.random() * 3); ctx.stroke()
    if snow:
        ctx.set_source_rgba(0.90, 0.93, 0.96, 0.95); ctx.save(); ctx.translate(CX, top + 3); ctx.scale(1, 1.6); ctx.arc(0, 0, 2.6, 0, 6.2832); ctx.restore(); ctx.fill()
        sg = cairo.RadialGradient(CX, BASE, 2, CX, BASE, 44)   # a drift round the foot
        ctx.set_source_rgba(0.80, 0.84, 0.89, 0.95); ctx.save(); ctx.translate(CX, BASE + 1); ctx.scale(1, 0.16); ctx.arc(0, 0, 40, math.pi, 2 * math.pi); ctx.restore(); ctx.fill()
    # light from above and the left: lift the upper left, sink the lower right, kept inside the tree's own shape
    ctx.set_operator(cairo.OPERATOR_ATOP)
    lg = cairo.LinearGradient(40, 0, 230, H)
    lg.add_color_stop_rgba(0, 0.75, 0.85, 0.80, 0.13); lg.add_color_stop_rgba(0.5, 0, 0, 0, 0); lg.add_color_stop_rgba(1, 0, 0, 0, 0.36)
    ctx.set_source(lg); ctx.paint()
    return surf


if __name__ == "__main__":
    art = sys.argv[1].rstrip("/")
    paint(False, 7).write_to_png(art + "/lib_pine@3x.png")
    paint(True, 7).write_to_png(art + "/lib_pine_snow@3x.png")
