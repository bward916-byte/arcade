import cairocffi as cairo, math, random, sys, os
S = 150  # pixels (drawn at 3x for a 50 pt tile)
OUT = sys.argv[1] if len(sys.argv) > 1 else '/home/claude/tools/icons/out'
os.makedirs(OUT, exist_ok=True)

def hx(h, a=1.0):
    h = h.lstrip('#'); return (int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255, a)

def lg(x0, y0, x1, y1, stops):
    g = cairo.LinearGradient(x0, y0, x1, y1)
    for o, c in stops: g.add_color_stop_rgba(o, *hx(c) if isinstance(c, str) else c)
    return g

def rg(cx, cy, r0, r1, stops):
    g = cairo.RadialGradient(cx, cy, r0, cx, cy, r1)
    for o, c in stops: g.add_color_stop_rgba(o, *hx(c) if isinstance(c, str) else c)
    return g

def rrect(c, x, y, w, h, r):
    c.new_sub_path(); c.arc(x + w - r, y + r, r, -math.pi / 2, 0); c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    c.arc(x + r, y + h - r, r, math.pi / 2, math.pi); c.arc(x + r, y + r, r, math.pi, 1.5 * math.pi); c.close_path()

def ell(c, cx, cy, rx, ry):
    c.save(); c.translate(cx, cy); c.scale(rx, ry); c.arc(0, 0, 1, 0, 2 * math.pi); c.restore()

def poly(c, pts):
    c.move_to(*pts[0]); [c.line_to(*p) for p in pts[1:]]; c.close_path()

def fill(c, src, keep=False):
    c.set_source(src) if not isinstance(src, (str, tuple)) else c.set_source_rgba(*(hx(src) if isinstance(src, str) else src))
    c.fill_preserve() if keep else c.fill()

def stroke(c, col, w):
    c.set_source_rgba(*(hx(col) if isinstance(col, str) else col)); c.set_line_width(w); c.stroke()

def shadow(c, cx, cy, rx, ry):
    c.set_source(rg(cx, cy, 0, rx, [(0, (0, 0, 0, 0.45)), (1, (0, 0, 0, 0))])); c.save(); c.translate(cx, cy); c.scale(1, ry / rx); c.arc(0, 0, rx, 0, 2 * math.pi); c.restore(); c.fill()

def outline(c, path_fn, col='14110e', w=3.2):
    path_fn(); stroke(c, col, w)

def sparkle(c, x, y, r, a=1.0):
    c.set_source(rg(x, y, 0, r * 1.6, [(0, (1, 1, 0.92, 0.55 * a)), (1, (1, 1, 0.9, 0))])); c.arc(x, y, r * 1.6, 0, 2 * math.pi); c.fill()
    c.set_source_rgba(1, 1, 0.95, a); poly(c, [(x, y - r), (x + r * 0.18, y - r * 0.18), (x + r, y), (x + r * 0.18, y + r * 0.18), (x, y + r), (x - r * 0.18, y + r * 0.18), (x - r, y), (x - r * 0.18, y - r * 0.18)]); c.fill()

def new():
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, S, S); c = cairo.Context(surf); c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND); return surf, c

R = random.Random(7)
ICONS = {}
def icon(f): ICONS[f.__name__] = f; return f

@icon
def canned(c):
    shadow(c, 75, 128, 44, 9)
    x, w, top, bot = 40, 70, 34, 124
    body = lambda: (c.move_to(x, top), c.line_to(x, bot), c.curve_to(x, bot + 9, x + w, bot + 9, x + w, bot), c.line_to(x + w, top), c.close_path())
    body(); fill(c, lg(x, 0, x + w, 0, [(0, '6c7074'), (0.18, 'd8dcde'), (0.32, 'a8acb0'), (0.7, '74787c'), (1, '3e4246')]))
    for yy in (44, 114):   # ribs at the ends
        c.move_to(x, yy); c.curve_to(x, yy + 7, x + w, yy + 7, x + w, yy); stroke(c, (0, 0, 0, 0.35), 1.6)
    # the paper label: a picture of beans in sauce
    c.move_to(x, 52); c.line_to(x, 106); c.curve_to(x, 114, x + w, 114, x + w, 106); c.line_to(x + w, 52); c.curve_to(x + w, 60, x, 60, x, 52); c.close_path()
    fill(c, lg(x, 0, x + w, 0, [(0, '7a2018'), (0.25, 'd8503a'), (0.5, 'b83a28'), (1, '5a1610')]))
    c.move_to(x, 66); c.line_to(x + w, 66); c.line_to(x + w, 84); c.curve_to(x + w, 90, x, 90, x, 84); c.close_path(); fill(c, lg(x, 0, x + w, 0, [(0, 'b8ae90'), (0.3, 'f4ecd4'), (1, '8a8268')]))
    for i in range(9): ell(c, x + 18 + (i % 3) * 9 + R.uniform(-2, 2), 73 + (i // 3) * 4.5, 4, 2.6); fill(c, ['8a4a22', 'a85a2a', '6a3416'][i % 3])
    c.move_to(x + w * 0.62, 52); c.line_to(x + w * 0.62, 108); stroke(c, (1, 1, 1, 0.12), 6)   # the light down the side
    # torn corner of the label and rust
    poly(c, [(x + w - 14, 104), (x + w, 98), (x + w, 110)]); fill(c, lg(0, 98, 0, 112, [(0, '8a8e90'), (1, '5a5e62')]))
    for _ in range(14): ell(c, x + R.uniform(4, w - 4), R.uniform(top + 4, 50), R.uniform(1, 2.6), R.uniform(0.8, 1.8)); fill(c, (0.45, 0.24, 0.1, R.uniform(0.3, 0.7)))
    # the lid: rim, recessed disc, ring pull
    ell(c, x + w / 2, top, w / 2, 9); fill(c, lg(0, top - 9, 0, top + 9, [(0, 'eef0f0'), (1, '7a7e82')]))
    ell(c, x + w / 2, top + 0.5, w / 2 - 5, 6); fill(c, lg(0, top - 6, 0, top + 6, [(0, '8a8e92'), (1, 'c8ccd0')]))
    for k in range(3): ell(c, x + w / 2, top + 0.5, w / 2 - 9 - k * 6, 5 - k * 1.2); stroke(c, (0, 0, 0, 0.18), 1)
    ell(c, x + w / 2 + 10, top - 1, 8, 3.5); stroke(c, 'd0d4d6', 2.4)
    body(); stroke(c, '1a1c1e', 3)

@icon
def water(c):
    shadow(c, 75, 132, 30, 7)
    def bottle():
        c.move_to(64, 24); c.line_to(86, 24); c.line_to(86, 34); c.curve_to(86, 44, 104, 48, 104, 62); c.line_to(104, 120)
        c.curve_to(104, 130, 46, 130, 46, 120); c.line_to(46, 62); c.curve_to(46, 48, 64, 44, 64, 34); c.close_path()
    bottle(); fill(c, lg(46, 0, 104, 0, [(0, (0.55, 0.75, 0.9, 0.55)), (0.4, (0.85, 0.95, 1, 0.45)), (1, (0.35, 0.55, 0.75, 0.6))]))
    c.save(); bottle(); c.clip(); c.rectangle(40, 58, 70, 80); fill(c, lg(46, 0, 104, 0, [(0, '1f5a8a'), (0.45, '4aa0d8'), (1, '163e66')]))
    ell(c, 75, 58, 30, 4); fill(c, (0.7, 0.9, 1, 0.8))
    for yy in (76, 96, 112): c.move_to(46, yy); c.curve_to(60, yy + 4, 90, yy + 4, 104, yy); stroke(c, (1, 1, 1, 0.16), 2)
    c.rectangle(46, 80, 58, 18); fill(c, lg(46, 0, 104, 0, [(0, 'c8c8c0'), (0.4, 'fafaf4'), (1, 'a8a8a0')]))
    c.rectangle(50, 85, 50, 3); fill(c, '2a6aa8'); c.rectangle(56, 90, 38, 2.4); fill(c, '6a8aa8')
    c.restore()
    c.move_to(56, 50); c.curve_to(52, 70, 52, 100, 54, 118); stroke(c, (1, 1, 1, 0.55), 4)
    rrect(c, 62, 12, 26, 14, 3); fill(c, lg(62, 0, 88, 0, [(0, '1a4a7a'), (0.4, '4a8ac8'), (1, '123a62')]))
    for k in range(6): c.move_to(64 + k * 4, 13); c.line_to(64 + k * 4, 25); stroke(c, (0, 0, 0, 0.25), 1)
    bottle(); stroke(c, '0e2236', 3)

@icon
def wood(c):
    shadow(c, 75, 124, 56, 10)
    def log(x0, y0, x1, y1, r, bark):
        ang = math.atan2(y1 - y0, x1 - x0); nx, ny = -math.sin(ang) * r, math.cos(ang) * r
        poly(c, [(x0 + nx, y0 + ny), (x1 + nx, y1 + ny), (x1 - nx, y1 - ny), (x0 - nx, y0 - ny)])
        fill(c, lg(x0 + nx, y0 + ny, x0 - nx, y0 - ny, [(0, bark[0]), (0.35, bark[1]), (1, bark[2])]), keep=True); stroke(c, '1e140c', 2.6)
        for k in range(5):   # bark grooves
            t = R.uniform(0.1, 0.9); px, py = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t; o = R.uniform(-0.6, 0.6)
            c.move_to(px + nx * o - 9 * math.cos(ang), py + ny * o - 9 * math.sin(ang)); c.line_to(px + nx * o + 9 * math.cos(ang), py + ny * o + 9 * math.sin(ang)); stroke(c, (0.1, 0.06, 0.03, 0.5), 1.6)
        ell(c, x1, y1, r * 0.62, r); fill(c, rg(x1, y1, 0, r, [(0, 'e8c890'), (0.7, 'c89a5a'), (1, '8a6438')]), keep=True); stroke(c, '3a2614', 2.4)
        for k in (0.25, 0.5, 0.75): ell(c, x1, y1, r * 0.62 * k, r * k); stroke(c, (0.45, 0.3, 0.15, 0.6), 1.1)
    log(22, 106, 108, 96, 15, ('3a2818', '7a5634', '2a1c10'))
    log(30, 80, 116, 74, 14, ('4a3220', '8a6440', '2e2012'))
    log(26, 56, 104, 50, 13, ('3e2a1a', '82603c', '2a1c10'))

@icon
def scrap(c):
    shadow(c, 75, 126, 54, 9)
    def shard(pts, base, hi, rust=0):
        poly(c, pts); xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
        fill(c, lg(min(xs), min(ys), max(xs), max(ys), [(0, hi), (0.45, base), (0.55, hi), (1, '3a3e42')]), keep=True); stroke(c, '15171a', 2.6)
        for _ in range(rust):
            px = R.uniform(min(xs) + 4, max(xs) - 4); py = R.uniform(min(ys) + 4, max(ys) - 4)
            c.save(); poly(c, pts); c.clip(); ell(c, px, py, R.uniform(3, 7), R.uniform(2, 5)); fill(c, (0.5, 0.25, 0.08, R.uniform(0.35, 0.7))); c.restore()
        c.move_to(*pts[0]); c.line_to(*pts[1]); stroke(c, (1, 1, 1, 0.55), 1.6)   # the bright cut edge
    shard([(20, 112), (58, 70), (70, 104), (40, 122)], '7a8086', 'c8ced2', 3)
    shard([(52, 116), (88, 46), (104, 70), (84, 120)], '6a7076', 'd8dde0', 4)
    shard([(90, 118), (114, 80), (132, 108), (118, 124)], '8a6a4a', 'c89a70', 2)
    shard([(34, 76), (60, 40), (66, 62), (46, 84)], '5e646a', 'b8bec2', 2)
    # a bent bolt and a washer among them
    rrect(c, 96, 52, 26, 7, 3); fill(c, lg(0, 52, 0, 59, [(0, 'd0d0c8'), (1, '6a6a64')]), keep=True); stroke(c, '15171a', 2)
    ell(c, 66, 120, 9, 4); fill(c, 'a8aca8', keep=True); stroke(c, '15171a', 2); ell(c, 66, 120, 3.5, 1.6); fill(c, '15171a')
    sparkle(c, 86, 50, 10); sparkle(c, 58, 72, 6, 0.85); sparkle(c, 114, 82, 5, 0.75)

@icon
def parts(c):
    shadow(c, 75, 126, 52, 9)
    def gear(cx, cy, r, teeth, col):
        c.new_path()
        for k in range(teeth * 2):
            a = k * math.pi / teeth; rr_ = r if k % 2 == 0 else r * 0.78
            a0 = a - math.pi / teeth / 2; a1 = a + math.pi / teeth / 2
            c.line_to(cx + rr_ * math.cos(a0), cy + rr_ * math.sin(a0)); c.line_to(cx + rr_ * math.cos(a1), cy + rr_ * math.sin(a1))
        c.close_path(); fill(c, rg(cx - r * 0.3, cy - r * 0.3, 0, r * 1.3, [(0, col[0]), (1, col[1])]), keep=True); stroke(c, '15171a', 2.6)
        ell(c, cx, cy, r * 0.32, r * 0.32); fill(c, '1a1c1e'); ell(c, cx, cy, r * 0.55, r * 0.55); stroke(c, (1, 1, 1, 0.25), 1.4)
    gear(60, 76, 34, 10, ('e0d6b0', '8a7a48'))
    gear(102, 100, 22, 8, ('d0d4d6', '5a5e62'))
    # a spring
    c.move_to(26, 120)
    for k in range(7): c.curve_to(30 + k * 7, 106, 34 + k * 7, 106, 36 + k * 7, 120)
    stroke(c, '15171a', 5); c.move_to(26, 120)
    for k in range(7): c.curve_to(30 + k * 7, 106, 34 + k * 7, 106, 36 + k * 7, 120)
    stroke(c, 'b8bcc0', 2.4)
    for (bx, by) in ((112, 54), (124, 66)):   # nuts
        c.new_path(); [c.line_to(bx + 8 * math.cos(a), by + 8 * math.sin(a)) for a in [k * math.pi / 3 for k in range(6)]]; c.close_path()
        fill(c, lg(bx - 8, by - 8, bx + 8, by + 8, [(0, 'd8d8d0'), (1, '5a5a54')]), keep=True); stroke(c, '15171a', 2); ell(c, bx, by, 3, 3); fill(c, '15171a')

@icon
def cloth(c):
    shadow(c, 75, 124, 50, 9)
    for k, (col, y) in enumerate((('5a4a6a', 92), ('7a5a3a', 70), ('3a5a6a', 50))):
        def fold(y=y): rrect(c, 28 + k * 3, y, 94 - k * 6, 26, 8)
        fold(); fill(c, lg(0, y, 0, y + 26, [(0, col), (0.15, col), (1, '1a1a1e')]), keep=True); stroke(c, '15120e', 2.6)
        c.set_dash([4, 3]); c.move_to(34 + k * 3, y + 6); c.line_to(116 - k * 3, y + 6); stroke(c, (1, 1, 1, 0.35), 1.2); c.set_dash([])
        for i in range(12): c.move_to(32 + k * 3 + i * 7.5, y + 2); c.line_to(32 + k * 3 + i * 7.5, y + 24); stroke(c, (0, 0, 0, 0.12), 1)
    poly(c, [(108, 50), (124, 40), (120, 56)]); fill(c, '3a5a6a', keep=True); stroke(c, '15120e', 2)

@icon
def raw(c):
    shadow(c, 75, 124, 50, 9)
    def meat(): c.move_to(30, 84); c.curve_to(24, 50, 70, 34, 98, 46); c.curve_to(124, 56, 124, 100, 96, 112); c.curve_to(70, 124, 36, 116, 30, 84); c.close_path()
    meat(); fill(c, rg(68, 70, 6, 60, [(0, 'e06a6a'), (0.6, 'b83a3a'), (1, '6a1414')]), keep=True); stroke(c, '2a0a0a', 3)
    c.save(); meat(); c.clip()
    for k in range(7): c.move_to(R.uniform(36, 70), R.uniform(50, 110)); c.curve_to(R.uniform(50, 90), R.uniform(50, 110), R.uniform(60, 100), R.uniform(50, 110), R.uniform(80, 116), R.uniform(50, 110)); stroke(c, (1, 0.9, 0.85, 0.5), R.uniform(1.4, 3))
    c.move_to(34, 92); c.curve_to(50, 118, 90, 120, 112, 96); stroke(c, (1, 0.95, 0.88, 0.85), 7)
    c.restore()
    ell(c, 92, 64, 11, 9); fill(c, rg(90, 62, 0, 12, [(0, 'f6f0e0'), (1, 'c8bea0')]), keep=True); stroke(c, '3a2e22', 2); ell(c, 92, 64, 4, 3.4); fill(c, 'a86a5a')
    c.move_to(58, 54); c.curve_to(66, 50, 76, 50, 82, 52); stroke(c, (1, 1, 1, 0.45), 3)

@icon
def meal(c):
    shadow(c, 75, 128, 50, 8)
    ell(c, 75, 78, 46, 14); fill(c, rg(75, 78, 0, 46, [(0, 'c8742a'), (0.7, '8a4a1a'), (1, '5a2e10')]))
    for _ in range(9): ell(c, 75 + R.uniform(-32, 32), 78 + R.uniform(-8, 7), R.uniform(3, 6), R.uniform(2, 4)); fill(c, R.choice(['d8a060', '6a8a3a', 'e8c890', 'a85030']))
    c.move_to(29, 78); c.curve_to(30, 120, 120, 120, 121, 78); c.curve_to(120, 94, 30, 94, 29, 78); c.close_path()
    fill(c, lg(29, 0, 121, 0, [(0, '5a3a22'), (0.3, 'a8784a'), (0.6, '8a5a32'), (1, '3a2414')]), keep=True); stroke(c, '1a100a', 3)
    ell(c, 75, 78, 46, 14); stroke(c, '1a100a', 3)
    c.move_to(36, 96); c.curve_to(50, 108, 70, 110, 84, 108); stroke(c, (1, 1, 1, 0.22), 3)
    for k, x in enumerate((56, 76, 96)):   # steam
        c.move_to(x, 62); c.curve_to(x - 9, 50, x + 9, 40, x, 24 + k * 3); stroke(c, (1, 1, 1, 0.5), 3.2)
    c.move_to(98, 70); c.line_to(126, 36); stroke(c, '2a2a2a', 6); c.move_to(98, 70); c.line_to(126, 36); stroke(c, 'b8bcc0', 3)

@icon
def bandage(c):
    shadow(c, 75, 124, 50, 9)
    # a roll seen at an angle, with a tail of gauze unwinding
    c.move_to(76, 96); c.curve_to(100, 104, 120, 110, 132, 122); c.line_to(118, 130); c.curve_to(104, 118, 84, 112, 66, 108); c.close_path()
    fill(c, lg(66, 96, 132, 130, [(0, 'f4f0e6'), (1, 'c8c0b0')]), keep=True); stroke(c, '3a3428', 2.2)
    c.move_to(40, 50); c.line_to(40, 98); c.curve_to(40, 114, 100, 114, 100, 98); c.line_to(100, 50); c.close_path()
    fill(c, lg(40, 0, 100, 0, [(0, 'b8b0a0'), (0.35, 'faf6ec'), (1, 'a8a090')]), keep=True); stroke(c, '3a3428', 2.6)
    for yy in range(56, 100, 6): c.move_to(41, yy); c.curve_to(41, yy + 14, 99, yy + 14, 99, yy); stroke(c, (0, 0, 0, 0.07), 1)
    ell(c, 70, 50, 30, 15); fill(c, lg(0, 35, 0, 65, [(0, 'fffdf6'), (1, 'd8d0c0')]), keep=True); stroke(c, '3a3428', 2.6)
    for k in (0.3, 0.5, 0.7, 0.85): ell(c, 70, 50, 30 * k, 15 * k); stroke(c, (0.5, 0.45, 0.35, 0.35), 1)
    ell(c, 70, 50, 8, 4); fill(c, '6a6050')
    rrect(c, 104, 40, 30, 22, 4); fill(c, 'f4ece0', keep=True); stroke(c, '3a3428', 2); c.rectangle(117, 43, 5, 16); fill(c, 'c8281e'); c.rectangle(111, 48, 17, 5); fill(c, 'c8281e')

@icon
def meds(c):
    shadow(c, 70, 128, 38, 8)
    def bot(): rrect(c, 40, 46, 56, 78, 8)
    bot(); fill(c, lg(40, 0, 96, 0, [(0, (0.6, 0.3, 0.05, 0.9)), (0.35, (0.95, 0.6, 0.2, 0.75)), (1, (0.5, 0.25, 0.05, 0.9))]))
    c.save(); bot(); c.clip()
    for _ in range(10): ell(c, R.uniform(48, 88), R.uniform(80, 118), 7, 4); fill(c, (1, 1, 0.95, 0.75))
    c.restore()
    c.rectangle(40, 64, 56, 30); fill(c, lg(40, 0, 96, 0, [(0, 'c8c4b8'), (0.4, 'fffcf2'), (1, 'b0aca0')]))
    c.rectangle(46, 70, 30, 3.5); fill(c, '3a3a3a'); c.rectangle(46, 77, 40, 2.4); fill(c, '8a8a8a'); c.rectangle(46, 82, 36, 2.4); fill(c, '8a8a8a')
    c.rectangle(82, 69, 10, 10); fill(c, 'c8281e');
    bot(); stroke(c, '2a1808', 3)
    rrect(c, 36, 28, 64, 20, 4); fill(c, lg(36, 0, 100, 0, [(0, 'c8c8c4'), (0.4, 'ffffff'), (1, 'a0a09c')]), keep=True); stroke(c, '2a2a28', 2.6)
    for k in range(10): c.move_to(40 + k * 6, 30); c.line_to(40 + k * 6, 46); stroke(c, (0, 0, 0, 0.14), 1)
    c.move_to(50, 54); c.line_to(50, 118); stroke(c, (1, 1, 1, 0.4), 4)
    for (x, y, a) in ((110, 108, 0.4), (122, 120, -0.3)):   # two pills spilled
        c.save(); c.translate(x, y); c.rotate(a); rrect(c, -10, -5, 20, 10, 5); fill(c, 'f4f0e6', keep=True); stroke(c, '3a3428', 1.8); c.rectangle(0, -5, 10, 10); fill(c, (0.85, 0.3, 0.25, 0.9)); c.restore()

@icon
def antibiotics(c):
    shadow(c, 75, 126, 50, 9)
    c.save(); c.translate(75, 76); c.rotate(-0.18)
    rrect(c, -48, -36, 96, 72, 7); fill(c, lg(-48, -36, 48, 36, [(0, 'e8eaec'), (0.5, 'b8bcc0'), (1, '8a8e92')]), keep=True); stroke(c, '2a2c2e', 2.6)
    for i in range(4):
        for j in range(2):
            x, y = -33 + i * 22, -16 + j * 32; ell(c, x, y, 9, 11); fill(c, rg(x - 3, y - 4, 0, 12, [(0, (1, 1, 1, 0.9)), (1, (0.6, 0.65, 0.7, 0.7))]), keep=True); stroke(c, (0.3, 0.3, 0.32, 0.8), 1.2)
            if not (i == 3 and j == 0): ell(c, x, y, 6, 8); fill(c, lg(x - 6, 0, x + 6, 0, [(0, '2a6ab0'), (0.5, '6aaae8'), (1, '1a4a80')]))
            else: ell(c, x, y, 6, 8); fill(c, (0.25, 0.25, 0.28, 0.5))
    c.restore()

@icon
def ammo(c):
    shadow(c, 75, 126, 52, 9)
    rrect(c, 26, 70, 82, 50, 4); fill(c, lg(26, 0, 108, 0, [(0, '3a4022'), (0.4, '6a7040'), (1, '2a2e18')]), keep=True); stroke(c, '15160c', 2.8)
    c.rectangle(34, 86, 50, 14); fill(c, 'd8c890'); c.rectangle(38, 90, 32, 3); fill(c, '3a3a2a'); c.rectangle(38, 95, 22, 2); fill(c, '6a6a4a')
    for k in range(5):
        x = 36 + k * 13
        rrect(c, x, 40, 10, 34, 2); fill(c, lg(x, 0, x + 10, 0, [(0, '8a6a2a'), (0.4, 'f0d070'), (1, '7a5a1e')]), keep=True); stroke(c, '2a200a', 1.8)
        c.move_to(x, 42); c.curve_to(x, 26, x + 10, 26, x + 10, 42); c.close_path(); fill(c, lg(x, 0, x + 10, 0, [(0, '7a4a2a'), (0.4, 'e8a070'), (1, '5a3418')]), keep=True); stroke(c, '2a160a', 1.8)
    for (x, y, a) in ((118, 110, 1.1), (104, 122, 1.4)):
        c.save(); c.translate(x, y); c.rotate(a); rrect(c, -5, -14, 10, 22, 2); fill(c, lg(-5, 0, 5, 0, [(0, '8a6a2a'), (0.4, 'f0d070'), (1, '7a5a1e')]), keep=True); stroke(c, '2a200a', 1.6)
        c.move_to(-5, -13); c.curve_to(-5, -24, 5, -24, 5, -13); c.close_path(); fill(c, 'c8804a', keep=True); stroke(c, '2a160a', 1.6); c.restore()

@icon
def books(c):
    shadow(c, 75, 126, 54, 9)
    for k, (col, y, w, x) in enumerate((('6a2a22', 98, 92, 26), ('2a4a6a', 76, 86, 32), ('4a5a2a', 56, 80, 30))):
        rrect(c, x, y, w, 22, 3); fill(c, lg(0, y, 0, y + 22, [(0, col), (1, '15120e')]), keep=True); stroke(c, '120e0a', 2.4)
        c.rectangle(x + w - 10, y + 3, 8, 16); fill(c, lg(0, y, 0, y + 22, [(0, 'f0e8d0'), (1, 'b8ae90')]))
        for i in range(4): c.move_to(x + w - 9, y + 6 + i * 3.4); c.line_to(x + w - 3, y + 6 + i * 3.4); stroke(c, (0.4, 0.35, 0.25, 0.5), 0.8)
        c.rectangle(x + 12, y + 8, 30, 3); fill(c, (0.85, 0.75, 0.45, 0.8))
    c.save(); c.translate(80, 40); c.rotate(-0.12); rrect(c, -36, -14, 72, 24, 3); fill(c, lg(0, -14, 0, 10, [(0, '8a6a3a'), (1, '3a2a14')]), keep=True); stroke(c, '120e0a', 2.4)
    c.rectangle(-28, -6, 28, 3); fill(c, (0.9, 0.8, 0.5, 0.85)); c.restore()

@icon
def batteries(c):
    shadow(c, 75, 126, 46, 8)
    for k, x in enumerate((44, 78)):
        c.save(); c.translate(x, 0)
        rrect(c, 0, 40, 28, 82, 5); fill(c, lg(0, 0, 28, 0, [(0, '1a1a1a'), (0.35, '5a5a5a'), (1, '0e0e0e')]), keep=True); stroke(c, '050505', 2.4)
        c.rectangle(0, 40, 28, 22); fill(c, lg(0, 0, 28, 0, [(0, '8a6a10'), (0.35, 'f0c840'), (1, '6a5008')]))
        rrect(c, 9, 32, 10, 9, 2); fill(c, lg(9, 0, 19, 0, [(0, '8a8e92'), (0.5, 'e8ecee'), (1, '6a6e72')]), keep=True); stroke(c, '050505', 1.6)
        c.move_to(14, 80); c.line_to(14, 92); stroke(c, 'e8e8e8', 2.4); c.move_to(8, 86); c.line_to(20, 86); stroke(c, 'e8e8e8', 2.4)
        c.move_to(7, 66); c.line_to(7, 116); stroke(c, (1, 1, 1, 0.3), 2.4)
        c.restore()

@icon
def fuel(c):
    shadow(c, 75, 128, 48, 8)
    def can(): c.move_to(32, 48); c.line_to(92, 40); c.line_to(112, 52); c.line_to(112, 122); c.line_to(32, 122); c.close_path()
    can(); fill(c, lg(32, 0, 112, 0, [(0, '6a1410'), (0.3, 'd8402a'), (0.55, 'b02a1a'), (1, '4a0c08')]), keep=True); stroke(c, '1a0604', 3)
    poly(c, [(44, 70), (100, 64), (100, 110), (44, 112)]); stroke(c, (0, 0, 0, 0.35), 3)
    c.move_to(44, 70); c.line_to(100, 110); stroke(c, (0, 0, 0, 0.3), 3); c.move_to(100, 64); c.line_to(44, 112); stroke(c, (0, 0, 0, 0.3), 3)
    rrect(c, 46, 30, 36, 12, 5); fill(c, 'a8281a', keep=True); stroke(c, '1a0604', 2.6)   # the handle
    c.move_to(98, 44); c.line_to(118, 22); stroke(c, '1a0604', 9); c.move_to(98, 44); c.line_to(118, 22); stroke(c, 'c8c8c0', 5)   # the spout
    for _ in range(10): ell(c, R.uniform(38, 108), R.uniform(54, 118), R.uniform(1.5, 4), R.uniform(1, 3)); fill(c, (0.3, 0.15, 0.06, 0.6))
    c.move_to(46, 56); c.line_to(46, 116); stroke(c, (1, 1, 1, 0.25), 4)

@icon
def seeds(c):
    shadow(c, 75, 128, 44, 8)
    c.save(); c.translate(70, 76); c.rotate(-0.08)
    rrect(c, -36, -48, 72, 96, 4); fill(c, lg(-36, 0, 36, 0, [(0, 'c8b890'), (0.4, 'f4ead0'), (1, 'a89a78')]), keep=True); stroke(c, '2a2418', 2.6)
    c.rectangle(-30, -40, 60, 52); fill(c, lg(0, -40, 0, 12, [(0, '8ac0e0'), (1, 'd8e8c0')]))
    c.rectangle(-30, -6, 60, 18); fill(c, '5a3a22')
    for k in range(3):   # three carrots in the soil
        x = -18 + k * 18; poly(c, [(x - 6, -6), (x + 6, -6), (x, 14)]); fill(c, 'e87a2a', keep=True); stroke(c, '6a3010', 1.4)
        for a in (-0.4, 0, 0.4): c.move_to(x, -6); c.line_to(x + 10 * math.sin(a), -22); stroke(c, '4a8a2a', 2.4)
    c.rectangle(-26, 20, 40, 4); fill(c, '3a3020'); c.rectangle(-26, 28, 30, 3); fill(c, '7a6a50')
    c.restore()
    for (x, y) in ((112, 116), (120, 108), (106, 104), (124, 120)): ell(c, x, y, 3.6, 2.4); fill(c, '8a6a3a', keep=True); stroke(c, '3a2a14', 1)

@icon
def knife(c):
    shadow(c, 75, 124, 50, 7)
    c.save(); c.translate(75, 75); c.rotate(-0.7)
    c.move_to(-6, -10); c.line_to(8, -10); c.line_to(8, 52); c.curve_to(8, 60, -2, 64, -6, 56); c.close_path()   # blade along +y
    c.move_to(-6, -10); c.line_to(6, -10); c.line_to(6, 44); c.curve_to(4, 56, -4, 60, -6, 50); c.close_path()
    c.new_path(); c.move_to(-6, 0); c.line_to(7, 0); c.line_to(7, 50); c.curve_to(6, 60, -6, 62, -6, 52); c.close_path()
    fill(c, lg(-6, 0, 7, 0, [(0, '8a9096'), (0.45, 'f0f4f6'), (0.55, 'b8bec2'), (1, '6a7076')]), keep=True); stroke(c, '15171a', 2.4)
    c.move_to(2, 4); c.line_to(2, 48); stroke(c, (0, 0, 0, 0.25), 1.2)
    rrect(c, -10, -6, 20, 7, 2); fill(c, 'a8a8a0', keep=True); stroke(c, '15171a', 2)   # guard
    rrect(c, -7, -46, 14, 40, 5); fill(c, lg(-7, 0, 7, 0, [(0, '2a1a0e'), (0.4, '6a4628'), (1, '1e1208')]), keep=True); stroke(c, '0e0804', 2.4)
    for y in (-38, -26, -14): ell(c, 0, y, 2.2, 2.2); fill(c, 'd8d0b8')
    c.restore(); sparkle(c, 96, 102, 6, 0.8)

@icon
def bat(c):
    shadow(c, 75, 124, 54, 8)
    c.save(); c.translate(75, 75); c.rotate(-0.75)
    c.move_to(-4, -58); c.line_to(4, -58); c.curve_to(6, -10, 13, 20, 13, 52); c.curve_to(13, 64, -13, 64, -13, 52); c.curve_to(-13, 20, -6, -10, -4, -58); c.close_path()
    fill(c, lg(-13, 0, 13, 0, [(0, '7a5430'), (0.35, 'e0b87a'), (1, '6a4626')]), keep=True); stroke(c, '1e140a', 2.6)
    for y in range(-50, -28, 4): c.move_to(-5, y); c.line_to(5, y + 3); stroke(c, (0.15, 0.1, 0.06, 0.8), 2)   # tape on the grip
    ell(c, 0, -60, 7, 3.5); fill(c, '6a4626', keep=True); stroke(c, '1e140a', 2)
    for _ in range(6): ell(c, R.uniform(-9, 9), R.uniform(10, 56), R.uniform(1, 2.6), R.uniform(1, 2)); fill(c, (0.4, 0.06, 0.04, 0.55))
    c.restore()

@icon
def pistol(c):
    shadow(c, 75, 124, 54, 8)
    c.save(); c.translate(70, 72); c.rotate(-0.12)
    rrect(c, -48, -22, 92, 22, 3); fill(c, lg(0, -22, 0, 0, [(0, '6a6e72'), (0.3, 'b8bcc0'), (1, '2a2c30')]), keep=True); stroke(c, '0a0b0c', 2.6)   # slide
    for k in range(6): c.move_to(14 + k * 4, -20); c.line_to(14 + k * 4, -4); stroke(c, (0, 0, 0, 0.4), 1.2)
    c.move_to(-20, 0); c.line_to(18, 0); c.line_to(14, 10); c.line_to(-4, 10); c.close_path(); fill(c, '2a2c30', keep=True); stroke(c, '0a0b0c', 2.2)
    c.move_to(-6, 2); c.curve_to(-8, 14, 4, 16, 6, 4); stroke(c, '0a0b0c', 2.4)   # trigger guard
    poly(c, [(12, 0), (44, 0), (40, 50), (16, 50)]); fill(c, lg(12, 0, 44, 0, [(0, '1a1a1c'), (0.4, '3a3a3e'), (1, '121214')]), keep=True); stroke(c, '0a0b0c', 2.6)   # grip
    for i in range(5):
        for j in range(3): ell(c, 20 + j * 7 + i * 0.6, 10 + i * 8, 1.4, 1.4); fill(c, (1, 1, 1, 0.12))
    c.move_to(-44, -19); c.line_to(40, -19); stroke(c, (1, 1, 1, 0.45), 1.6)
    c.restore()

@icon
def rifle(c):
    shadow(c, 75, 126, 62, 7)
    c.save(); c.translate(75, 75); c.rotate(-0.42)
    poly(c, [(-70, -4), (-30, -8), (-26, 10), (-70, 18)]); fill(c, lg(0, -8, 0, 18, [(0, 'a87a4a'), (1, '4a2e16')]), keep=True); stroke(c, '1a0e06', 2.4)   # stock
    rrect(c, -30, -8, 60, 14, 3); fill(c, lg(0, -8, 0, 6, [(0, '8a5a32'), (1, '3a2412')]), keep=True); stroke(c, '1a0e06', 2.4)
    rrect(c, -20, -16, 40, 9, 2); fill(c, lg(0, -16, 0, -7, [(0, '7a7e82'), (1, '2a2c30')]), keep=True); stroke(c, '0a0b0c', 2)   # receiver
    rrect(c, 20, -12, 56, 5, 2); fill(c, lg(0, -12, 0, -7, [(0, '9a9ea2'), (1, '2a2c30')]), keep=True); stroke(c, '0a0b0c', 1.8)   # barrel
    rrect(c, -10, -26, 26, 8, 3); fill(c, '1a1c1e', keep=True); stroke(c, '0a0b0c', 1.6); ell(c, 16, -22, 3, 4); fill(c, '4a7aa8')
    c.move_to(-6, 6); c.curve_to(-8, 18, 6, 18, 6, 6); stroke(c, '0a0b0c', 2.2)
    c.restore()

@icon
def crowbar(c):
    shadow(c, 75, 124, 54, 7)
    c.save(); c.translate(75, 75); c.rotate(-0.78)
    c.move_to(0, -58); c.line_to(0, 46); c.curve_to(0, 60, -16, 64, -22, 54); stroke(c, '1a0606', 13)
    c.move_to(0, -58); c.line_to(0, 46); c.curve_to(0, 60, -16, 64, -22, 54); stroke(c, 'b02a20', 8)
    c.move_to(-2, -50); c.line_to(-2, 40); stroke(c, (1, 1, 1, 0.35), 2)
    poly(c, [(-5, -58), (5, -58), (9, -70), (-1, -66)]); fill(c, '8a8e92', keep=True); stroke(c, '1a0606', 2)
    c.restore()

@icon
def shovel(c):
    shadow(c, 75, 126, 54, 8)
    c.save(); c.translate(75, 75); c.rotate(-0.7)
    c.move_to(0, -60); c.line_to(0, 22); stroke(c, '1e140a', 9); c.move_to(0, -60); c.line_to(0, 22); stroke(c, 'b8884a', 5)
    rrect(c, -12, -68, 24, 8, 3); fill(c, '3a2a1a', keep=True); stroke(c, '1e140a', 2)
    c.move_to(-16, 20); c.line_to(16, 20); c.line_to(18, 48); c.curve_to(14, 66, -14, 66, -18, 48); c.close_path()
    fill(c, lg(-18, 0, 18, 0, [(0, '5a5e62'), (0.4, 'c8ccd0'), (1, '4a4e52')]), keep=True); stroke(c, '0e1012', 2.6)
    for _ in range(5): ell(c, R.uniform(-10, 10), R.uniform(36, 58), R.uniform(2, 4), R.uniform(1.4, 3)); fill(c, (0.35, 0.22, 0.12, 0.6))
    c.restore()

@icon
def lockpick(c):
    shadow(c, 75, 124, 46, 7)
    rrect(c, 28, 84, 90, 34, 6); fill(c, lg(0, 84, 0, 118, [(0, '5a4630'), (1, '2a1e12')]), keep=True); stroke(c, '120c06', 2.4)   # leather roll
    for k, (a, col) in enumerate(((-0.5, 'd8dcde'), (-0.25, 'b8bcc0'), (-0.05, 'c8ccce'))):
        c.save(); c.translate(48 + k * 18, 96); c.rotate(a)
        c.move_to(0, 0); c.line_to(0, -62); c.line_to(6, -68); stroke(c, '15171a', 5); c.move_to(0, 0); c.line_to(0, -62); c.line_to(6, -68); stroke(c, col, 2.6)
        rrect(c, -4, -4, 8, 18, 2); fill(c, '1a1a1a'); c.restore()

@icon
def cutters(c):
    shadow(c, 75, 126, 54, 8)
    for s in (-1, 1):
        c.save(); c.translate(75, 72); c.rotate(s * 0.22)
        c.move_to(0, -4); c.line_to(s * 6, 58); stroke(c, '1a0806', 12); c.move_to(0, -4); c.line_to(s * 6, 58); stroke(c, 'c8402a', 8)
        poly(c, [(-s * 1, -6), (s * 8, -6), (s * 4, -40), (-s * 2, -36)]); fill(c, lg(-6, 0, 8, 0, [(0, '6a6e72'), (0.5, 'd0d4d6'), (1, '5a5e62')]), keep=True); stroke(c, '0e1012', 2.2)
        c.restore()
    ell(c, 75, 68, 5, 5); fill(c, 'e8e8e0', keep=True); stroke(c, '0e1012', 2)

@icon
def backpack(c):
    shadow(c, 75, 128, 48, 8)
    rrect(c, 36, 36, 78, 88, 18); fill(c, lg(36, 0, 114, 0, [(0, '2e3a22'), (0.35, '6a7a4a'), (1, '22281a')]), keep=True); stroke(c, '0e120a', 3)
    rrect(c, 46, 80, 58, 36, 8); fill(c, lg(0, 80, 0, 116, [(0, '5a6a3c'), (1, '2e3820')]), keep=True); stroke(c, '0e120a', 2.4)
    c.move_to(36, 56); c.curve_to(56, 66, 94, 66, 114, 56); c.line_to(114, 70); c.curve_to(94, 78, 56, 78, 36, 70); c.close_path(); fill(c, '4a5a32', keep=True); stroke(c, '0e120a', 2.4)
    for x in (58, 92): rrect(c, x - 4, 62, 8, 22, 2); fill(c, '2a2a1e'); rrect(c, x - 5, 82, 10, 6, 1.5); fill(c, 'a8a080', keep=True); stroke(c, '0e120a', 1.4)
    c.move_to(56, 36); c.curve_to(56, 18, 94, 18, 94, 36); stroke(c, '0e120a', 7); c.move_to(56, 36); c.curve_to(56, 18, 94, 18, 94, 36); stroke(c, '3a4428', 3.6)
    c.set_dash([3, 3]); rrect(c, 50, 84, 50, 28, 6); stroke(c, (0.85, 0.8, 0.6, 0.4), 1.2); c.set_dash([])


def coat(c, base, dark, collar=None, patches=False, fur=False, long=False):
    shadow(c, 75, 130, 50, 8)
    b = 128 if long else 118
    def body():
        c.move_to(56, 24); c.curve_to(64, 30, 86, 30, 94, 24); c.line_to(118, 36); c.line_to(132, 92); c.line_to(116, 98); c.line_to(108, 70)
        c.line_to(108, b); c.line_to(42, b); c.line_to(42, 70); c.line_to(34, 98); c.line_to(18, 92); c.line_to(32, 36); c.close_path()
    body(); fill(c, lg(18, 0, 132, 0, [(0, dark), (0.3, base), (0.55, base), (1, dark)]), keep=True); stroke(c, '120e0a', 3)
    c.move_to(75, 30); c.line_to(75, b); stroke(c, (0, 0, 0, 0.45), 2.4)
    for y in range(44, b - 6, 16): ell(c, 80, y, 2.6, 2.6); fill(c, 'c8b890', keep=True); stroke(c, '2a2214', 1)
    for x in (52, 90): rrect(c, x, 82, 18, 14, 2); stroke(c, (0, 0, 0, 0.4), 1.8)   # pockets
    c.move_to(46, 40); c.curve_to(46, 70, 48, 100, 50, b - 4); stroke(c, (1, 1, 1, 0.16), 4)
    if collar:
        poly(c, [(56, 24), (75, 44), (94, 24), (100, 30), (75, 54), (50, 30)]); fill(c, collar, keep=True); stroke(c, '120e0a', 2.2)
    if fur:
        for k in range(14): a = k / 13; x = 52 + a * 46; ell(c, x, 27 + 4 * math.sin(a * math.pi), 5, 4); fill(c, R.choice(['d8ceb8', 'c8bca0', 'e8e0cc']))
    if patches:
        for (x, y, w, h, col) in ((50, 56, 16, 14, '8a6a4a'), (88, 98, 14, 12, '4a5a6a'), (112, 72, 10, 12, '6a4a3a')):
            rrect(c, x, y, w, h, 2); fill(c, col, keep=True); stroke(c, '120e0a', 1.6); c.set_dash([2.4, 2]); rrect(c, x + 2, y + 2, w - 4, h - 4, 1); stroke(c, (0.9, 0.85, 0.7, 0.7), 1); c.set_dash([])
    for _ in range(18): ell(c, R.uniform(40, 110), R.uniform(34, b - 4), R.uniform(1, 3), R.uniform(1, 2)); fill(c, (0, 0, 0, R.uniform(0.08, 0.2)))

def boot(c, base, dark, sole='1a1612', tall=False, fur=False, laces=True):
    shadow(c, 75, 128, 54, 8)
    for k, dx in enumerate((-14, 14)):
        c.save(); c.translate(dx, 0)
        top = 30 if tall else 46
        def b(): c.move_to(48, top); c.line_to(80, top); c.line_to(82, 92); c.curve_to(100, 96, 116, 100, 116, 112); c.line_to(116, 118); c.line_to(44, 118); c.close_path()
        b(); fill(c, lg(44, 0, 116, 0, [(0, dark), (0.35, base), (1, dark)]), keep=True); stroke(c, '0e0a06', 2.8)
        rrect(c, 42, 116, 76, 8, 3); fill(c, sole, keep=True); stroke(c, '0e0a06', 2)
        if laces:
            for y in range(top + 8, 92, 8): c.move_to(58, y); c.line_to(74, y + 4); stroke(c, 'd8ccb0', 1.6); ell(c, 58, y, 1.6, 1.6); fill(c, 'c8c0a8'); ell(c, 76, y, 1.6, 1.6); fill(c, 'c8c0a8')
        if fur: rrect(c, 44, top - 6, 40, 12, 5); fill(c, 'e0d6c0', keep=True); stroke(c, '6a5a40', 1.4)
        c.move_to(52, top + 6); c.line_to(52, 112); stroke(c, (1, 1, 1, 0.18), 3)
        c.restore()

def hat_dome(c, base, dark, brim=None, ear=False, pom=False, ridge=False):
    shadow(c, 75, 118, 50, 8)
    c.move_to(30, 96); c.curve_to(30, 22, 120, 22, 120, 96); c.close_path(); fill(c, rg(60, 50, 4, 80, [(0, base), (1, dark)]), keep=True); stroke(c, '120e0a', 3)
    if ridge: c.move_to(75, 44); c.line_to(75, 96); stroke(c, (1, 1, 1, 0.2), 6); c.move_to(75, 44); c.line_to(75, 96); stroke(c, (0, 0, 0, 0.3), 1.6)
    if brim: rrect(c, 16, 92, 118, 12, 6); fill(c, lg(0, 92, 0, 104, [(0, brim), (1, dark)]), keep=True); stroke(c, '120e0a', 2.6)
    else: rrect(c, 26, 88, 98, 14, 4); fill(c, dark, keep=True); stroke(c, '120e0a', 2.4)
    if ear:
        for x in (26, 104): rrect(c, x, 84, 20, 34, 8); fill(c, lg(x, 0, x + 20, 0, [(0, dark), (1, base)]), keep=True); stroke(c, '120e0a', 2.2)
        for k in range(16): ell(c, 34 + k * 5.4, 92, 4, 5); fill(c, R.choice(['8a7058', '7a6048', '9a8068']))
    if pom: ell(c, 75, 38, 11, 10); fill(c, rg(72, 34, 1, 12, [(0, base), (1, dark)]), keep=True); stroke(c, '120e0a', 2)
    if not brim and not ear:
        for x in range(32, 120, 6): c.move_to(x, 90); c.line_to(x, 100); stroke(c, (0, 0, 0, 0.25), 1.2)
    c.move_to(44, 70); c.curve_to(50, 56, 62, 50, 72, 48); stroke(c, (1, 1, 1, 0.3), 3)

def vestpic(c, base, dark, plates=0, quilt=False):
    shadow(c, 75, 128, 46, 8)
    def v(): c.move_to(44, 26); c.line_to(60, 26); c.curve_to(62, 44, 88, 44, 90, 26); c.line_to(106, 26); c.line_to(112, 60); c.line_to(110, 122); c.line_to(40, 122); c.line_to(38, 60); c.close_path()
    v(); fill(c, lg(38, 0, 112, 0, [(0, dark), (0.35, base), (1, dark)]), keep=True); stroke(c, '0e0c0a', 3)
    if quilt:
        c.save(); v(); c.clip()
        for y in range(40, 122, 12): c.move_to(36, y); c.line_to(114, y); stroke(c, (0, 0, 0, 0.35), 1.6)
        c.restore()
    for k in range(plates):
        x = 48 + (k % 2) * 28; y = 56 + (k // 2) * 26; rrect(c, x, y, 24, 22, 3); fill(c, lg(x, y, x + 24, y + 22, [(0, '6a7068'), (1, '2a2e2a')]), keep=True); stroke(c, '0e0c0a', 1.8)
    for y in (66, 96): rrect(c, 34, y, 82, 7, 2); fill(c, '1a1a18', keep=True); stroke(c, '0e0c0a', 1.4)
    c.move_to(46, 40); c.line_to(44, 116); stroke(c, (1, 1, 1, 0.15), 3)

@icon
def parka(c): coat(c, '5e7244', '2a3420', fur=True, long=True)
@icon
def patched(c): coat(c, '6e5c44', '2e2418', patches=True)
@icon
def wool(c): coat(c, '444a58', '1c2028', collar='2e3240', long=True)
@icon
def fancycoat(c): coat(c, '742e3a', '2e1016', collar='4a1a22', long=True)
@icon
def padded(c): vestpic(c, '6a4a2a', '2a1c0e', quilt=True)
@icon
def stab(c): vestpic(c, '3a3e44', '14161a', plates=2)
@icon
def plate(c): vestpic(c, '4a5040', '1c2018', plates=4)
@icon
def vest(c): vestpic(c, '2a2e34', '0e1014', plates=2, quilt=True)
@icon
def work(c): boot(c, '7a5432', '3a2412')
@icon
def winter(c): boot(c, '4a4038', '1e1a16', tall=True, fur=True)
@icon
def combat(c): boot(c, '3a3a30', '141410', tall=True)
@icon
def boots(c): boot(c, '8a6a4a', '3e2c1a', laces=False)
@icon
def hardhat(c): hat_dome(c, 'f0c848', '9a7a1a', brim='e0b838', ridge=True)
@icon
def helmet(c): hat_dome(c, '5a6448', '262c1e', brim='4a5440')
@icon
def ushanka(c): hat_dome(c, '6a4c34', '2e1e12', ear=True)
@icon
def woolhat(c): hat_dome(c, '8a3a2a', '3a1610', pom=True)

@icon
def ragmask(c):
    shadow(c, 75, 118, 48, 7)
    c.move_to(24, 60); c.curve_to(50, 50, 100, 50, 126, 60); c.curve_to(124, 92, 104, 108, 75, 110); c.curve_to(46, 108, 26, 92, 24, 60); c.close_path()
    fill(c, lg(24, 0, 126, 0, [(0, '8a8270'), (0.4, 'd8d0bc'), (1, '7a7260')]), keep=True); stroke(c, '2a2418', 2.8)
    for y in range(64, 104, 7): c.move_to(30, y); c.curve_to(60, y + 4, 90, y + 4, 120, y); stroke(c, (0.3, 0.26, 0.18, 0.35), 1.2)
    for x in (22, 128): c.move_to(x, 60); c.curve_to(x + (8 if x < 50 else -8), 40, x + (14 if x < 50 else -14), 30, x + (20 if x < 50 else -20), 28); stroke(c, '6a6050', 3)
    ell(c, 60, 86, 9, 6); fill(c, (0.45, 0.3, 0.2, 0.35))

@icon
def gasmask(c):
    shadow(c, 75, 128, 46, 8)
    c.move_to(30, 50); c.curve_to(40, 22, 110, 22, 120, 50); c.curve_to(126, 86, 100, 112, 75, 112); c.curve_to(50, 112, 24, 86, 30, 50); c.close_path()
    fill(c, rg(64, 50, 6, 70, [(0, '4a4e48'), (1, '1a1c18')]), keep=True); stroke(c, '0a0b0a', 3)
    for x in (54, 96):
        ell(c, x, 58, 15, 14); fill(c, '0e100e'); ell(c, x, 58, 12, 11); fill(c, rg(x - 4, 54, 1, 13, [(0, (0.7, 0.85, 0.9, 0.9)), (1, (0.2, 0.35, 0.4, 0.95))]))
        c.move_to(x - 6, 52); c.line_to(x + 2, 50); stroke(c, (1, 1, 1, 0.7), 2)
    ell(c, 75, 100, 19, 16); fill(c, lg(56, 0, 94, 0, [(0, '2a2c28'), (0.4, '6a6e66'), (1, '1e201c')]), keep=True); stroke(c, '0a0b0a', 2.6)
    for k in range(5): ell(c, 75, 100, 15 - k * 3, 12 - k * 2.4); stroke(c, (0, 0, 0, 0.35), 1)
    for k in range(6): a = k * math.pi / 3; ell(c, 75 + 8 * math.cos(a), 100 + 6 * math.sin(a), 1.4, 1.4); fill(c, '0a0b0a')

@icon
def scope(c):
    shadow(c, 75, 118, 56, 7)
    c.save(); c.translate(75, 72); c.rotate(-0.25)
    rrect(c, -50, -10, 100, 20, 9); fill(c, lg(0, -10, 0, 10, [(0, '5a5e62'), (0.3, 'a0a4a8'), (1, '141618')]), keep=True); stroke(c, '060708', 2.6)
    rrect(c, 34, -14, 22, 28, 8); fill(c, lg(0, -14, 0, 14, [(0, '4a4e52'), (0.3, '8a8e92'), (1, '121416')]), keep=True); stroke(c, '060708', 2.4)
    rrect(c, -58, -12, 16, 24, 6); fill(c, '2a2c2e', keep=True); stroke(c, '060708', 2.2)
    ell(c, 56, 0, 4, 11); fill(c, rg(56, -3, 1, 11, [(0, '9ad0f0'), (1, '1a4a6a')]))
    rrect(c, -8, -20, 16, 10, 2); fill(c, '2a2c2e', keep=True); stroke(c, '060708', 1.8)
    for x in (-22, 18): rrect(c, x - 5, 10, 10, 12, 2); fill(c, '1a1c1e', keep=True); stroke(c, '060708', 1.6)
    c.move_to(-40, -6); c.line_to(30, -6); stroke(c, (1, 1, 1, 0.4), 2)
    c.restore()

@icon
def silencer(c):
    shadow(c, 75, 118, 56, 7)
    c.save(); c.translate(75, 74); c.rotate(-0.3)
    rrect(c, -56, -13, 112, 26, 11); fill(c, lg(0, -13, 0, 13, [(0, '3a3e42'), (0.3, '8a8e92'), (0.6, '2a2e32'), (1, '0e1012')]), keep=True); stroke(c, '050606', 2.6)
    for x in range(-40, 50, 14): c.move_to(x, -12); c.line_to(x, 12); stroke(c, (0, 0, 0, 0.35), 1.4)
    ell(c, 56, 0, 4, 9); fill(c, '050606'); ell(c, 56, 0, 1.6, 3.4); fill(c, '2a2e32')
    rrect(c, -64, -7, 12, 14, 3); fill(c, 'a8a8a0', keep=True); stroke(c, '050606', 1.8)
    c.move_to(-46, -7); c.line_to(46, -7); stroke(c, (1, 1, 1, 0.35), 2.2)
    c.restore()

@icon
def rucksack(c):
    shadow(c, 75, 130, 50, 8)
    c.move_to(36, 30); c.line_to(36, 122); stroke(c, '2a2a26', 6); c.move_to(114, 30); c.line_to(114, 122); stroke(c, '2a2a26', 6)
    rrect(c, 40, 26, 70, 98, 16); fill(c, lg(40, 0, 110, 0, [(0, '2a3420'), (0.35, '5e6e40'), (1, '1e2616')]), keep=True); stroke(c, '0c0e08', 3)
    rrect(c, 44, 22, 62, 30, 12); fill(c, lg(0, 22, 0, 52, [(0, '6a7a4a'), (1, '3a4626')]), keep=True); stroke(c, '0c0e08', 2.4)
    rrect(c, 48, 70, 54, 42, 8); fill(c, '4a5832', keep=True); stroke(c, '0c0e08', 2.2)
    rrect(c, 46, 112, 58, 16, 7); fill(c, lg(0, 112, 0, 128, [(0, '8a3a2a'), (1, '4a1a10')]), keep=True); stroke(c, '0c0e08', 2)   # bedroll
    for x in (62, 88): rrect(c, x - 3, 46, 6, 30, 2); fill(c, '1e1e18'); rrect(c, x - 5, 74, 10, 6, 1.5); fill(c, 'a8a080', keep=True); stroke(c, '0c0e08', 1.2)

@icon
def medbag(c):
    shadow(c, 75, 128, 52, 8)
    rrect(c, 26, 46, 98, 76, 12); fill(c, lg(26, 0, 124, 0, [(0, '6a1410'), (0.35, 'c8302a'), (1, '4a0c08')]), keep=True); stroke(c, '1a0604', 3)
    c.move_to(56, 46); c.curve_to(56, 26, 94, 26, 94, 46); stroke(c, '1a0604', 8); c.move_to(56, 46); c.curve_to(56, 26, 94, 26, 94, 46); stroke(c, '5a5a54', 4)
    rrect(c, 58, 64, 34, 40, 4); fill(c, 'f4ece0', keep=True); stroke(c, '1a0604', 2)
    c.rectangle(70, 70, 10, 28); fill(c, 'c8281e'); c.rectangle(62, 79, 26, 10); fill(c, 'c8281e')
    c.move_to(26, 60); c.line_to(124, 60); stroke(c, (0, 0, 0, 0.3), 2)
    c.move_to(34, 64); c.line_to(34, 114); stroke(c, (1, 1, 1, 0.2), 4)

def finish(surf):
    import numpy as np
    surf.flush(); w, h = surf.get_width(), surf.get_height(); a = np.ndarray((h, w, 4), np.uint8, surf.get_data()).astype(np.float32)
    al = a[:, :, 3] / 255.0; yy, xx = np.mgrid[0:h, 0:w] / float(w)
    light = 1.12 - 0.3 * (0.6 * xx + 0.4 * yy)   # key light from the top left
    rng = np.random.default_rng(3); grain = 1 + (rng.random((h, w)) - 0.5) * 0.10
    sh = lambda dx, dy: np.roll(np.roll(al, dy, 0), dx, 1)
    lit = np.clip(al - sh(2, 2), 0, 1) * (al > 0.6); dark = np.clip(al - sh(-2, -2), 0, 1) * (al > 0.6)
    for ch in range(3):
        v = a[:, :, ch] * light * grain + lit * 70 * al - dark * 40 * al
        a[:, :, ch] = np.clip(np.minimum(v, a[:, :, 3]), 0, 255)   # stays premultiplied
    np.ndarray((h, w, 4), np.uint8, surf.get_data())[:] = a.astype(np.uint8); surf.mark_dirty()

if __name__ == '__main__':
    names = sys.argv[2:] or list(ICONS)
    for n in names:
        R.seed(sum(map(ord, n))); surf, c = new(); ICONS[n](c); finish(surf); surf.write_to_png(os.path.join(OUT, 'ic2_%s@3x.png' % n))
    print(len(names), 'icons')
