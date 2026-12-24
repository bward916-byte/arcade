# Round: plant and machinery: the brewery, the power station, the exchange, the dairy, the print works and the cannery.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress3 import bar  # noqa: F401
from dress5 import ball, wheel  # noqa: F401
from dress6 import label  # noqa: F401

STEEL = (0.56, 0.58, 0.60)
GREEN = (0.20, 0.32, 0.30)
IRON = (0.17, 0.18, 0.19)


def gauge(c, x, y, r, a=2.4, red=True):
    ball(c, x, y, r, (0.50, 0.42, 0.20)); g = cairo.RadialGradient(x - r * 0.3, y - r * 0.3, r * 0.1, x, y, r * 0.8); g.add_color_stop_rgb(0, 0.96, 0.94, 0.86); g.add_color_stop_rgb(1, 0.70, 0.67, 0.56)
    c.arc(x, y, r * 0.8, 0, TAU); c.set_source(g); c.fill()
    c.set_source_rgb(0.1, 0.1, 0.1); c.set_line_width(max(0.2, r * 0.07))
    for k in range(9): t = 2.4 + k * 0.56; c.move_to(x + math.cos(t) * r * 0.62, y + math.sin(t) * r * 0.62); c.line_to(x + math.cos(t) * r * 0.76, y + math.sin(t) * r * 0.76); c.stroke()
    if red: c.set_source_rgba(0.70, 0.12, 0.10, 0.9); c.set_line_width(r * 0.14); c.arc(x, y, r * 0.68, -0.5, 0.6); c.stroke()
    c.set_source_rgb(0.60, 0.10, 0.08); c.set_line_width(max(0.3, r * 0.1)); c.move_to(x, y); c.line_to(x + math.cos(a) * r * 0.66, y + math.sin(a) * r * 0.66); c.stroke(); ball(c, x, y, r * 0.13, (0.1, 0.1, 0.1))
    c.set_source_rgba(1, 1, 1, 0.3); c.arc(x - r * 0.3, y - r * 0.34, r * 0.22, 0, TAU); c.fill()


def rivets(c, x0, y, x1, n, r=0.45):
    for k in range(n): x = x0 + (x1 - x0) * k / max(1, n - 1); ball(c, x, y, r, (0.44, 0.45, 0.46))


def case(c, x, y, w, h, col, r=1.2):
    rrect(c, x, y, w, h, r); lin(c, x, y, x + w, y + h, [(0, mul(col, 1.5)), (0.45, col), (1, mul(col, 0.5))]); c.fill()
    c.set_source_rgba(1, 1, 1, 0.16); c.rectangle(x + r, y, w - 2 * r, 0.5); c.fill(); c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(x + r, y + h - 0.6, w - 2 * r, 0.6); c.fill()


@piece("vat", 66, 98, 30, 94)
def vat(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 28); cu = (0.62, 0.34, 0.16)
    for lx in (10, 46): c.rectangle(lx, gy - 12, 3.4, 12); roundx(c, lx, lx + 3.4, IRON, hi=1.8)
    L, R = 4, 56
    def body(): c.move_to(L, gy - 12); c.line_to(L, gy - 62); c.curve_to(L, gy - 76, 22, gy - 80, 26, gy - 82); c.line_to(34, gy - 82); c.curve_to(38, gy - 80, R, gy - 76, R, gy - 62); c.line_to(R, gy - 12); c.curve_to(R, gy - 7, L, gy - 7, L, gy - 12); c.close_path()
    body(); roundx(c, L, R, cu, hi=1.6, lo=0.32)
    c.save(); body(); c.clip()
    for y in (gy - 60, gy - 38, gy - 16): c.rectangle(L, y, R - L, 2.2); roundx(c, L, R, mul(cu, 0.8), hi=1.8); rivets(c, L + 3, y + 1.1, R - 3, 12, 0.4)
    c.set_source_rgba(0.22, 0.56, 0.44, 0.55)   # verdigris weeping from the seams
    for _ in range(16): vx = L + rnd.random() * (R - L); vy = gy - 60 + rnd.choice((0, 22, 44)) + 2; c.rectangle(vx, vy, 0.6 + rnd.random(), 3 + rnd.random() * 9); c.fill()
    c.set_source_rgba(1, 1, 1, 0.20); c.move_to(L + 12, gy - 14); c.curve_to(L + 10, gy - 40, L + 11, gy - 64, L + 16, gy - 74); c.line_to(L + 19, gy - 74); c.curve_to(L + 14, gy - 62, L + 13, gy - 40, L + 15, gy - 14); c.close_path(); c.fill()
    c.restore()
    c.rectangle(27, gy - 90, 6, 9); roundx(c, 27, 33, cu, hi=1.6); c.rectangle(25.6, gy - 91.6, 8.8, 2); roundx(c, 25.6, 34.4, mul(cu, 0.8), hi=1.8)   # the swan neck off the top
    ball(c, 30, gy - 44, 6.4, mul(cu, 0.75)); c.arc(30, gy - 44, 4.6, 0, TAU); g = cairo.RadialGradient(28.6, gy - 45.6, 0.5, 30, gy - 44, 4.6); g.add_color_stop_rgb(0, 0.34, 0.26, 0.12); g.add_color_stop_rgb(1, 0.04, 0.03, 0.02); c.set_source(g); c.fill(); rivets(c, 25, gy - 44, 35, 2, 0.5)   # a sight glass, the brew gone to tar behind it
    gauge(c, 44, gy - 66, 3.6, a=2.5)
    c.rectangle(R, gy - 22, 6, 3); roundy(c, gy - 22, gy - 19, STEEL); bar(c, R + 4, gy - 24, R + 4, gy - 28, 0.8, STEEL); bar(c, R + 1.6, gy - 28, R + 6.6, gy - 28, 1.1, (0.60, 0.14, 0.12)); c.rectangle(R + 5, gy - 19, 1.6, 3); c.set_source_rgb(*mul(STEEL, 0.7)); c.fill()   # a tap, a drip pail under it
    rrect(c, R - 1, gy - 8, 9, 8, 0.8); roundx(c, R - 1, R + 8, (0.44, 0.46, 0.48)); ell(c, R + 3.5, gy - 8, 4.5, 1); c.set_source_rgb(0.10, 0.07, 0.04); c.fill()
    label(c, 16, gy - 26, "No. 3", 4.2, (0.20, 0.10, 0.05), a=0.7)
    wear(c, rnd, W, H, gy, rust=4, dirt=0.25, col=(0.14, 0.30, 0.24))


@piece("turbine", 184, 125, 88, 118)
def turbine(c, rnd, W, H, cx, gy):
    contact(c, cx - 4, gy, 86)
    c.rectangle(6, gy - 10, 166, 6); roundy(c, gy - 10, gy - 4, (0.62, 0.52, 0.16))   # a yellow bedplate on concrete plinths
    for px in (22, 90, 140): c.rectangle(px, gy - 4, 22, 4); c.set_source_rgb(0.26, 0.26, 0.25); c.fill()
    rivets(c, 10, gy - 7, 168, 22, 0.6)
    L, R, T, B = 10, 120, gy - 86, gy - 10
    def shell(): rrect(c, L, T, R - L, B - T, 34)
    shell(); roundy(c, T, B, GREEN, hi=1.7, lo=0.3)   # the turbine casing: a great green barrel in bolted rings
    c.save(); shell(); c.clip()
    for k, x in enumerate((30, 52, 76, 98)):
        c.rectangle(x, T, 3.4, B - T); lin(c, 0, T, 0, B, [(0, mul(GREEN, 1.3)), (0.25, mul(GREEN, 2.2)), (1, mul(GREEN, 0.4))]); c.fill(); c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(x + 3.4, T, 0.8, B - T); c.fill()
        for j in range(9): ball(c, x + 1.7, T + 6 + j * 8.6, 0.8, (0.40, 0.42, 0.42))
    c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(L, T + 12, R - L, 4); c.fill()
    rrect(c, 56, T + 30, 17, 10, 1); c.set_source_rgb(0.74, 0.60, 0.24); c.fill(); label(c, 57.4, T + 34.4, "HARROW", 2.8, (0.08, 0.07, 0.05)); label(c, 57.4, T + 38, "No. 2 SET", 2.4, (0.08, 0.07, 0.05))
    c.restore()
    c.rectangle(56, T - 14, 18, 16); roundx(c, 56, 74, mul(GREEN, 0.8), hi=1.8); rrect(c, 52, T - 30, 26, 18, 2); lin(c, 52, T - 30, 78, T - 12, [(0, mul(IRON, 2)), (1, mul(IRON, 0.7))]); c.fill(); gauge(c, 65, T - 21, 7.4, a=2.3)   # the governor box and its big dial, needle on the stop
    c.rectangle(84, T - 22, 6, 24); roundx(c, 84, 90, STEEL); c.rectangle(84, T - 24, 40, 6); roundy(c, T - 24, T - 18, STEEL); ell(c, 124, T - 21, 1.4, 3); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); rivets(c, 92, T - 21, 118, 5, 0.7)   # the steam main coming in, lagged, the lagging split
    c.set_source_rgba(0.86, 0.84, 0.76, 0.9); c.rectangle(98, T - 25, 12, 8); c.fill(); c.set_source_rgba(0.40, 0.38, 0.32, 0.9); c.set_line_width(0.4)
    for k in range(4): c.move_to(99 + k * 3, T - 25); c.line_to(100 + k * 3, T - 17); c.stroke()
    c.rectangle(118, gy - 54, 10, 12); roundy(c, gy - 54, gy - 42, STEEL, hi=1.6)   # the shaft and coupling
    for k in range(6): ball(c, 123, gy - 53 + k * 2, 0.6, (0.30, 0.30, 0.31))
    GL, GR, GT, GB = 126, 172, gy - 76, gy - 16; ochre = (0.62, 0.50, 0.16)
    rrect(c, GL, GT, GR - GL, GB - GT, 12); roundy(c, GT, GB, ochre, hi=1.6, lo=0.32)   # the alternator, ochre, with cooling slots
    c.save(); rrect(c, GL, GT, GR - GL, GB - GT, 12); c.clip()
    for k in range(9): c.rectangle(GL + 8 + k * 3.6, GT + 16, 1.6, 26); c.set_source_rgba(0, 0, 0, 0.6); c.fill()
    c.restore()
    ell(c, GR, gy - 46, 5, 24); lin(c, GR - 5, 0, GR + 5, 0, [(0, mul(ochre, 1.0)), (1, mul(ochre, 0.4))]); c.fill(); ball(c, GR + 0.6, gy - 46, 4, (0.34, 0.35, 0.36))
    c.rectangle(GL + 12, GB, 4, 6); c.rectangle(GR - 16, GB, 4, 6); c.rectangle(28, B, 5, 0.1); c.set_source_rgb(*mul(ochre, 0.5)); c.fill()
    c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(1.6)   # three fat cables off the terminals
    for k in range(3): c.move_to(GL + 14 + k * 8, GT + 2); c.curve_to(GL + 14 + k * 8, GT - 16, GR + 6, GT - 12 - k * 4, 182, GT - 20 - k * 5); c.stroke()
    bar(c, 14, gy - 10, 14, gy - 34, 1.0, (0.62, 0.52, 0.16)); bar(c, 14, gy - 34, 40, gy - 34, 1.0, (0.62, 0.52, 0.16))   # a handrail; an oil can and a rag left on the bed
    rrect(c, 44, gy - 15, 5, 5, 0.6); roundx(c, 44, 49, (0.60, 0.14, 0.12)); bar(c, 48, gy - 14, 53, gy - 17, 0.5, STEEL)
    ell(c, 70, gy - 1, 22, 1.6); c.set_source_rgba(0.02, 0.02, 0.02, 0.6); c.fill()
    wear(c, rnd, W, H, gy, rust=22, dirt=0.2); scuffs(c, rnd, L, T, 160, 76, 30)


@piece("transformer", 68, 99, 34, 93)
def transformer(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 32)
    c.rectangle(8, gy - 4, 52, 4); roundy(c, gy - 4, gy, IRON, hi=1.8)   # skids
    L, R, T = 12, 56, gy - 58
    for side in (0, 1):   # cooling fins down each flank
        for k in range(4): fx = (L - 7 + k * 1.8) if side == 0 else (R + 0.6 + k * 1.8); c.rectangle(fx, T + 8, 1.2, 44); lin(c, 0, T + 8, 0, T + 52, [(0, mul(GREEN, 1.3)), (1, mul(GREEN, 0.5))]); c.fill()
    rrect(c, L, T, R - L, 54, 2); roundx(c, L, R, GREEN, hi=1.6, lo=0.35)
    c.rectangle(L - 2, T - 3, R - L + 4, 4); roundy(c, T - 3, T + 1, mul(GREEN, 0.9), hi=1.8); rivets(c, L, T - 1, R, 10, 0.5)
    for k, bx in enumerate((20, 34, 48)):   # three ribbed bushings, one snapped off short
        tall = 26 if k != 2 else 10
        c.rectangle(bx - 1, T - 3 - tall, 2, tall); roundx(c, bx - 1, bx + 1, (0.60, 0.50, 0.36))
        for j in range(int(tall / 3.4)): y = T - 6 - j * 3.4; ell(c, bx, y, 3.6 - j * 0.16, 1.2); lin(c, bx - 3.6, 0, bx + 3.6, 0, [(0, (0.60, 0.42, 0.26)), (0.3, (0.86, 0.66, 0.44)), (1, (0.30, 0.19, 0.11))]); c.fill()
        if k != 2: ball(c, bx, T - 4 - tall, 1.3, (0.74, 0.60, 0.26))
    c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(0.7); c.move_to(20, T - 31); c.curve_to(14, T - 38, 6, T - 36, 0, T - 40); c.stroke(); c.move_to(34, T - 31); c.curve_to(34, T - 40, 50, T - 40, 68, T - 36); c.stroke()
    rrect(c, 26, gy - 40, 16, 14, 0.8); c.set_source_rgb(0.86, 0.72, 0.16); c.fill(); c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(0.5); rrect(c, 26.8, gy - 39.2, 14.4, 12.4, 0.5); c.stroke()   # the danger plate
    c.move_to(35.4, gy - 38); c.line_to(31, gy - 32.4); c.line_to(33.8, gy - 32.4); c.line_to(32.4, gy - 28); c.line_to(37, gy - 34); c.line_to(34.2, gy - 34); c.close_path(); c.fill()
    label(c, 21, gy - 20, "11 000 V", 3.6, (0.86, 0.84, 0.74), a=0.8)
    gauge(c, 50, gy - 46, 2.8, a=2.6, red=False); c.rectangle(44, gy - 8, 5, 2); roundy(c, gy - 8, gy - 6, STEEL); bar(c, 46.5, gy - 9, 46.5, gy - 12, 0.7, (0.60, 0.14, 0.12))   # oil level, drain cock
    c.save(); c.set_operator(cairo.OPERATOR_ATOP); g = cairo.RadialGradient(48, T + 2, 1, 48, T + 2, 16); g.add_color_stop_rgba(0, 0, 0, 0, 0.75); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.paint()   # scorched where the broken bushing flashed over
    lin(c, 0, gy - 30, 0, gy - 4, [(0, (0.03, 0.03, 0.02, 0)), (1, (0.03, 0.03, 0.02, 0.6))]); c.rectangle(L, gy - 30, 14, 26); c.fill(); c.restore()
    ell(c, 24, gy - 0.6, 16, 1.4); c.set_source_rgba(0.02, 0.02, 0.02, 0.65); c.fill()   # oil it has wept
    wear(c, rnd, W, H, gy, rust=14, dirt=0.2)


@piece("switchboard", 64, 104, 32, 100)
def switchboard(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 32); wood = (0.22, 0.14, 0.08)
    case(c, 4, gy - 96, 56, 96, wood); c.rectangle(3, gy - 98, 58, 3); roundy(c, gy - 98, gy - 95, mul(wood, 1.4))
    c.rectangle(8, gy - 92, 48, 46); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()   # the jack field: rows of sockets, a lamp over each, most dark
    for j in range(9):
        for i in range(12):
            x, y = 11 + i * 3.8, gy - 88.6 + j * 4.8; lit = (i * 7 + j * 5) % 23 == 0
            c.arc(x, y - 1.5, 0.55, 0, TAU); c.set_source_rgb(*((0.94, 0.70, 0.20) if lit else (0.22, 0.20, 0.16))); c.fill()
            if lit: g = cairo.RadialGradient(x, y - 1.5, 0.2, x, y - 1.5, 2.4); g.add_color_stop_rgba(0, 1, 0.8, 0.3, 0.5); g.add_color_stop_rgba(1, 1, 0.8, 0.3, 0); c.set_source(g); c.arc(x, y - 1.5, 2.4, 0, TAU); c.fill()
            ball(c, x, y + 0.6, 0.8, (0.56, 0.48, 0.24)); c.arc(x, y + 0.6, 0.42, 0, TAU); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
    c.rectangle(4, gy - 46, 56, 3); roundy(c, gy - 46, gy - 43, mul(wood, 1.4))
    c.move_to(2, gy - 43); c.line_to(62, gy - 43); c.line_to(62, gy - 36); c.line_to(2, gy - 36); c.close_path(); lin(c, 0, gy - 43, 0, gy - 36, [(0, mul(wood, 1.7)), (1, mul(wood, 0.9))]); c.fill()   # the key shelf: plugs standing in a row, a few keys thrown
    plugs = []
    for i in range(10):
        x = 7 + i * 5.4; plugs.append(x)
        if i in (2, 5, 6, 8): continue
        c.rectangle(x - 0.7, gy - 47.6, 1.4, 4.8); roundx(c, x - 0.7, x + 0.7, (0.10, 0.10, 0.10), hi=2.6); c.rectangle(x - 0.35, gy - 49.6, 0.7, 2); c.set_source_rgb(0.74, 0.62, 0.28); c.fill()
    for i in range(10): bar(c, 7 + i * 5.4, gy - 38.4, 7 + i * 5.4 + (0.8 if i % 3 else -0.8), gy - 40.6, 0.7, (0.74, 0.76, 0.78), hi=0.5)
    c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_line_width(0.75)   # cords up from the shelf into the field, patched calls nobody is on
    for k, (pi, tx, ty, col) in enumerate(((2, 22.4, gy - 64, (0.56, 0.14, 0.12)), (5, 45.2, gy - 74, (0.20, 0.30, 0.50)), (6, 30, gy - 54.6, (0.62, 0.50, 0.14)), (8, 14.8, gy - 78.4, (0.20, 0.36, 0.22)))):
        x = plugs[pi]; c.set_source_rgb(*col); c.move_to(x, gy - 43); c.curve_to(x + 2, gy - 30 + k, tx - 4, gy - 40, tx, ty + 2); c.stroke(); c.rectangle(tx - 0.6, ty - 1, 1.2, 3.4); c.set_source_rgb(0.08, 0.08, 0.08); c.fill()
    c.rectangle(8, gy - 33, 48, 28); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(8.6, gy - 32.4, 46.8, 26.8); lin(c, 8, gy - 33, 56, gy - 5, [(0, mul(wood, 1.3)), (1, mul(wood, 0.6))]); c.fill()   # the knee panel; the operator's headset left hanging on its hook
    bar(c, 50, gy - 30, 50, gy - 27, 0.9, STEEL); c.set_source_rgb(0.08, 0.08, 0.08); c.set_line_width(0.9); c.arc(50, gy - 21.6, 5.4, TAU * 0.52, TAU * 0.98); c.stroke(); ball(c, 44.8, gy - 20.6, 2.2, (0.10, 0.10, 0.11)); ball(c, 55.2, gy - 20.6, 2.2, (0.10, 0.10, 0.11))
    c.set_line_width(0.5); c.move_to(45, gy - 18.6); c.curve_to(44, gy - 10, 50, gy - 8, 48, gy - 2); c.stroke()
    c.rectangle(12, gy - 30, 14, 9); c.set_source_rgba(0.90, 0.88, 0.78, 0.95); c.fill(); label(c, 13, gy - 26.4, "ALL LINES", 2.2); label(c, 13, gy - 23.4, "DEAD", 3.0, (0.62, 0.12, 0.10))
    wear(c, rnd, W, H, gy, rust=3, dirt=0.25, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, 4, gy - 96, 56, 96, 12, col=(0.60, 0.44, 0.30), a=0.4)


@piece("controlpanel", 80, 108, 40, 104)
def controlpanel(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 40); grey = (0.30, 0.33, 0.34)
    case(c, 6, gy - 98, 68, 58, grey, 1.4); rivets(c, 9, gy - 96, 71, 12, 0.45)   # the upright panel: gauges in rows, annunciator windows, one glass smashed
    k = 0
    for j in range(3):
        for i in range(5):
            if j == 0 and i in (2, 3): continue
            x, y = 15 + i * 12.6, gy - 88 + j * 15.4; k += 1
            if k == 7: ball(c, x, y, 5, (0.44, 0.38, 0.20)); c.arc(x, y, 4, 0, TAU); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); c.set_source_rgba(0.9, 0.9, 0.86, 0.7); c.set_line_width(0.3); c.move_to(x - 3, y + 2); c.line_to(x, y - 1); c.line_to(x + 2.6, y + 2.6); c.stroke(); continue
            gauge(c, x, y, 5, a=2.4 + (k * 1.7) % 3.6, red=k % 3 == 0)
    c.rectangle(34, gy - 94, 26, 12); c.set_source_rgb(0.04, 0.04, 0.04); c.fill()
    for j in range(2):
        for i in range(4):
            on = (i, j) in ((1, 0), (3, 1)); x, y = 35 + i * 6.2, gy - 93 + j * 5.4; c.rectangle(x, y, 5.4, 4.6); c.set_source_rgb(*((0.80, 0.20, 0.12) if on else (0.20, 0.16, 0.10))); c.fill(); c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(x, y, 5.4, 1); c.fill()
    label(c, 35.6, gy - 89.8, "TRIP", 1.9, (0.98, 0.90, 0.80)); label(c, 54.2, gy - 84.4, "LOW", 1.9, (0.98, 0.90, 0.80))
    c.move_to(4, gy - 40); c.line_to(76, gy - 40); c.line_to(78, gy - 30); c.line_to(2, gy - 30); c.close_path(); lin(c, 0, gy - 40, 0, gy - 30, [(0, mul(grey, 1.7)), (1, mul(grey, 0.9))]); c.fill()   # the sloped desk: rotary switches, a row of lamp-buttons, the big red stop
    for i in range(6): x = 10 + i * 8; ball(c, x, gy - 35.6, 2.2, (0.10, 0.10, 0.11)); c.set_source_rgb(0.9, 0.9, 0.86); c.set_line_width(0.5); a = 0.6 + i * 1.1; c.move_to(x, gy - 35.6); c.line_to(x + math.cos(a) * 1.8, gy - 35.6 + math.sin(a) * 1.4); c.stroke()
    for i in range(6): ell(c, 10 + i * 8, gy - 31.6, 1.1, 0.6); c.set_source_rgb(*((0.20, 0.60, 0.26), (0.70, 0.56, 0.14), (0.30, 0.10, 0.08))[i % 3]); c.fill()
    ball(c, 66, gy - 34.6, 4.0, (0.80, 0.14, 0.10)); c.set_source_rgba(0.86, 0.72, 0.16, 0.9); c.set_line_width(0.6); ell(c, 66, gy - 33.6, 5, 2.6); c.stroke()
    case(c, 4, gy - 30, 72, 30, mul(grey, 0.8), 1.0)   # the pedestal: a door hanging open on a nest of wires, a logbook left on the floor
    c.rectangle(10, gy - 26, 26, 22); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
    c.set_line_width(0.6)
    for kk, col in enumerate(((0.62, 0.14, 0.12), (0.20, 0.30, 0.56), (0.70, 0.60, 0.14), (0.20, 0.44, 0.24), (0.80, 0.80, 0.76))): c.set_source_rgb(*col); c.move_to(12 + kk * 4.6, gy - 26); c.curve_to(10 + kk * 6, gy - 16, 30 - kk * 4, gy - 12, 14 + kk * 4, gy - 4); c.stroke()
    c.save(); c.translate(36, gy - 26); c.transform(cairo.Matrix(0.4, 0.14, 0, 1, 0, 0)); c.rectangle(0, 0, 26, 22); lin(c, 0, 0, 26, 22, [(0, mul(grey, 1.5)), (1, mul(grey, 0.6))]); c.fill(); c.restore()
    for kk in range(6): c.rectangle(52, gy - 24 + kk * 2.4, 18, 1.1); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
    c.save(); c.translate(56, gy - 1.6); c.rotate(-0.1); c.rectangle(0, -1.4, 12, 1.6); c.set_source_rgb(0.20, 0.24, 0.36); c.fill(); c.rectangle(0.6, -1.9, 11, 0.6); c.set_source_rgb(0.90, 0.88, 0.80); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=10, dirt=0.25); scuffs(c, rnd, 6, gy - 98, 68, 98, 16)


@piece("pump", 86, 82, 40, 76)
def pump(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 40)
    c.rectangle(6, gy - 6, 72, 6); roundy(c, gy - 6, gy, IRON, hi=1.9); rivets(c, 10, gy - 3, 74, 9, 0.6)   # a cast bedplate
    c.rectangle(8, gy - 62, 9, 56); roundx(c, 8, 17, STEEL, hi=1.4); c.rectangle(6, gy - 66, 13, 5); roundx(c, 6, 19, mul(STEEL, 0.8), hi=1.6); c.rectangle(8, gy - 70, 34, 6); roundy(c, gy - 70, gy - 64, STEEL)   # the rising main, with an elbow over to the pump
    c.rectangle(36, gy - 66, 6, 24); roundx(c, 36, 42, STEEL, hi=1.4); c.rectangle(34, gy - 46, 10, 4); roundx(c, 34, 44, mul(STEEL, 0.8), hi=1.6); rivets(c, 35.4, gy - 44, 42.6, 4, 0.5)
    rrect(c, 24, gy - 42, 30, 36, 4); roundx(c, 24, 54, GREEN, hi=1.7, lo=0.32)   # the pump body
    for y in (gy - 36, gy - 14): c.rectangle(23, y, 32, 2.4); roundx(c, 23, 55, mul(GREEN, 0.85), hi=1.9); rivets(c, 25, y + 1.2, 53, 8, 0.45)
    rrect(c, 31, gy - 30, 16, 9, 0.8); c.set_source_rgb(0.74, 0.60, 0.24); c.fill(); label(c, 32, gy - 26.4, "VALE W.W.", 2.2, (0.08, 0.07, 0.05)); label(c, 32, gy - 23, "1931", 2.6, (0.08, 0.07, 0.05))
    gauge(c, 30, gy - 52, 5, a=2.45); c.rectangle(29.2, gy - 47, 1.6, 5); c.set_source_rgb(0.62, 0.50, 0.22); c.fill()
    # the flywheel and its belt guard, a spoke cracked through
    fx, fy, r = 68, gy - 26, 17
    c.set_source_rgb(*mul(GREEN, 0.5)); c.set_line_width(3.4); c.arc(fx, fy, r, 0, TAU); c.stroke(); c.set_source_rgb(*mul(GREEN, 1.3)); c.set_line_width(2.2); c.arc(fx, fy, r, 0, TAU); c.stroke(); c.set_source_rgba(1, 1, 1, 0.3); c.set_line_width(0.5); c.arc(fx, fy, r + 0.9, TAU * 0.55, TAU * 0.82); c.stroke()
    for k in range(6):
        a = k * TAU / 6 + 0.3
        if k == 4: bar(c, fx, fy, fx + math.cos(a) * r * 0.55, fy + math.sin(a) * r * 0.55, 1.8, mul(GREEN, 1.1)); continue
        bar(c, fx, fy, fx + math.cos(a) * r, fy + math.sin(a) * r, 1.8, mul(GREEN, 1.1))
    ball(c, fx, fy, 4.2, STEEL); ball(c, fx, fy, 1.5, IRON); c.rectangle(54, gy - 28, 12, 4); roundy(c, gy - 28, gy - 24, STEEL)
    bar(c, 50, gy - 44, 58, gy - 56, 1.2, STEEL); ball(c, 58.4, gy - 56.6, 1.8, (0.60, 0.14, 0.12))   # the starting lever
    c.rectangle(0, gy - 20, 24, 5); roundy(c, gy - 20, gy - 15, STEEL); ell(c, 0.6, gy - 17.5, 1.2, 2.5); c.set_source_rgb(0.04, 0.04, 0.04); c.fill()   # the outlet, dry; a bucket and a wrench by it
    c.move_to(1, gy - 6); c.line_to(2.4, gy - 14); c.line_to(10.6, gy - 14); c.line_to(12, gy - 6); c.close_path(); roundx(c, 1, 12, (0.46, 0.48, 0.50)); ell(c, 6.5, gy - 14, 4.1, 0.9); c.set_source_rgb(0.08, 0.08, 0.08); c.fill()
    bar(c, 14, gy - 7, 22, gy - 8.4, 1.0, (0.50, 0.52, 0.54))
    wear(c, rnd, W, H, gy, rust=16, dirt=0.2); scuffs(c, rnd, 6, gy - 70, 74, 66, 14)


@piece("mixer", 73, 79, 34, 74)
def mixer(c, rnd, W, H, cx, gy):
    # the studio's mixing desk: a sloped board of faders and knobs on a pedestal, a microphone on its boom, headphones
    contact(c, cx, gy, 34); grey = (0.22, 0.23, 0.25)
    for lx in (8, 56): c.rectangle(lx, gy - 30, 4, 30); roundx(c, lx, lx + 4, grey, hi=1.8); c.rectangle(lx - 2, gy - 2, 8, 2); c.set_source_rgb(0.06, 0.06, 0.06); c.fill()
    c.rectangle(10, gy - 12, 48, 2); roundy(c, gy - 12, gy - 10, grey)
    case(c, 4, gy - 34, 60, 6, mul(grey, 0.9), 1)
    c.move_to(4, gy - 34); c.line_to(64, gy - 34); c.line_to(60, gy - 50); c.line_to(8, gy - 50); c.close_path(); lin(c, 0, gy - 50, 0, gy - 34, [(0, mul(grey, 0.9)), (1, mul(grey, 1.9))]); c.fill()
    for i in range(12):   # channel strips: a knob, a meter lamp, a fader in its slot
        x = 11 + i * 4.3 - (i * 0.12); top = gy - 48.4
        ball(c, x, top + 1.4, 0.9, ((0.70, 0.14, 0.12), (0.20, 0.40, 0.60), (0.80, 0.78, 0.70))[i % 3])
        c.rectangle(x - 0.25, top + 4, 0.5, 9); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
        fy = top + 5 + ((i * 37) % 7); c.rectangle(x - 1.1, fy, 2.2, 1.5); lin(c, 0, fy, 0, fy + 1.5, [(0, (0.90, 0.90, 0.88)), (1, (0.44, 0.44, 0.44))]); c.fill()
    c.rectangle(46, gy - 58, 14, 8); c.set_source_rgb(0.05, 0.05, 0.05); c.fill(); c.rectangle(46.8, gy - 57.2, 5.8, 6.4); c.rectangle(53.4, gy - 57.2, 5.8, 6.4); c.set_source_rgb(0.86, 0.82, 0.64); c.fill()   # a pair of meters, needles at rest
    c.set_source_rgb(0.1, 0.1, 0.1); c.set_line_width(0.3)
    for mx in (49.7, 56.3): c.move_to(mx, gy - 51.4); c.line_to(mx - 2.2, gy - 55.6); c.stroke()
    c.rectangle(12, gy - 57, 12, 6); c.set_source_rgb(0.30, 0.04, 0.04); c.fill(); label(c, 12.8, gy - 52.6, "ON AIR", 2.6, (0.60, 0.20, 0.16))   # the ON AIR lamp, out
    bar(c, 30, gy - 50, 30, gy - 64, 0.9, STEEL); bar(c, 30, gy - 64, 42, gy - 71, 0.9, STEEL); c.save(); c.translate(44, gy - 71.6); c.rotate(-0.5); rrect(c, -1, -2, 7, 4, 2); roundy(c, -2, 2, (0.50, 0.52, 0.54)); c.set_source_rgba(0, 0, 0, 0.4)
    for k in range(4): c.rectangle(0.4 + k * 1.4, -2, 0.4, 4); c.fill()
    c.restore()
    c.set_source_rgb(0.08, 0.08, 0.08); c.set_line_width(0.9); c.arc(66, gy - 40, 4.6, TAU * 0.5, TAU); c.stroke(); ball(c, 61.4, gy - 39, 2.1, (0.10, 0.10, 0.11)); ball(c, 70.6, gy - 39, 2.1, (0.10, 0.10, 0.11)); c.set_line_width(0.45); c.move_to(70.6, gy - 37); c.curve_to(72, gy - 26, 66, gy - 20, 68, gy - 6); c.stroke()   # headphones hung on the corner
    rrect(c, 16, gy - 36.6, 5, 2.6, 0.6); roundx(c, 16, 21, (0.90, 0.90, 0.86)); c.set_source_rgb(0.9, 0.9, 0.86); c.set_line_width(0.5); c.arc(21.6, gy - 35.2, 1.1, -TAU / 4, TAU / 4); c.stroke()   # a cup left on the edge; script pages on the floor
    for k, (px, a) in enumerate(((22, 0.1), (30, -0.2), (40, 0.25))): c.save(); c.translate(px, gy - 0.8); c.rotate(a); c.rectangle(0, -0.5, 8, 1); c.set_source_rgb(0.88, 0.86, 0.78); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=4, dirt=0.25); scuffs(c, rnd, 4, gy - 50, 60, 22, 8)


@piece("milktank", 114, 88, 45.2, 82)
def milktank(c, rnd, W, H, cx, gy):
    contact(c, 46, gy, 46); ss = (0.70, 0.72, 0.74)
    for lx in (12, 74): c.rectangle(lx, gy - 14, 4, 14); roundx(c, lx, lx + 4, ss); c.rectangle(lx - 1.4, gy - 1.6, 6.8, 1.6); c.set_source_rgb(0.10, 0.10, 0.10); c.fill()
    L, R, T, B = 4, 86, gy - 62, gy - 10
    rrect(c, L, T, R - L, B - T, 20); lin(c, 0, T, 0, B, [(0, mul(ss, 0.8)), (0.16, mul(ss, 1.32)), (0.34, mul(ss, 0.9)), (0.5, mul(ss, 1.1)), (0.8, mul(ss, 0.6)), (1, mul(ss, 0.32))]); c.fill()   # a stainless bulk tank, brushed, with weld seams
    c.save(); rrect(c, L, T, R - L, B - T, 20); c.clip()
    for x in (30, 58): c.set_source_rgba(0, 0, 0, 0.2); c.rectangle(x, T, 0.5, B - T); c.fill(); c.set_source_rgba(1, 1, 1, 0.2); c.rectangle(x + 0.5, T, 0.4, B - T); c.fill()
    for _ in range(140): c.set_source_rgba(1, 1, 1, 0.05); c.rectangle(L + rnd.random() * (R - L), T + rnd.random() * (B - T), 3 + rnd.random() * 8, 0.25); c.fill()
    c.set_source_rgba(0.94, 0.94, 0.90, 0.75); c.move_to(40, T); c.curve_to(41, T + 14, 39, T + 26, 41.4, T + 40); c.line_to(44, T + 40); c.curve_to(42.6, T + 26, 45, T + 14, 46, T); c.close_path(); c.fill()   # milk boiled over at the hatch and dried down the side
    c.restore()
    c.rectangle(36, T - 6, 16, 7); roundx(c, 36, 52, ss, hi=1.3); ell(c, 44, T - 6, 8, 1.8); c.set_source_rgb(*mul(ss, 1.25)); c.fill(); c.rectangle(42.6, T - 12, 2.8, 6); roundx(c, 42.6, 45.4, ss); bar(c, 39, T - 12, 49, T - 12, 1.2, (0.10, 0.10, 0.10))   # the manhole and its agitator
    gauge(c, 20, gy - 32, 5.4, a=2.5); label(c, 52, gy - 30, "2000 L", 4, (0.16, 0.24, 0.40), a=0.8)
    c.rectangle(R - 2, gy - 22, 12, 4); roundy(c, gy - 22, gy - 18, ss); bar(c, R + 6, gy - 23, R + 6, gy - 28, 0.9, ss); bar(c, R + 2.6, gy - 28, R + 9.4, gy - 28, 1.2, (0.16, 0.30, 0.56))   # the outlet valve; a hose coiled on the floor; two churns
    c.set_source_rgb(0.16, 0.30, 0.56); c.set_line_width(1.5); c.move_to(R + 10, gy - 20); c.curve_to(R + 16, gy - 20, R + 14, gy - 4, R + 6, gy - 2.4); c.stroke()
    for k in range(3): ell(c, R + 2, gy - 1.6 - k * 0.3, 8 - k * 1.6, 1.3 - k * 0.2); c.set_source_rgb(0.16, 0.30, 0.56); c.set_line_width(1.3); c.stroke()
    for k, x in enumerate((100, 108)):
        h = 22 - k * 2; rrect(c, x - 4, gy - h, 8, h, 1.6); roundx(c, x - 4, x + 4, (0.60, 0.62, 0.64)); c.rectangle(x - 2.6, gy - h - 3, 5.2, 3.4); roundx(c, x - 2.6, x + 2.6, (0.64, 0.66, 0.68)); c.rectangle(x - 4.2, gy - h + 5, 8.4, 1); c.set_source_rgba(0, 0, 0, 0.3); c.fill()
    ell(c, 40, gy - 0.6, 20, 1.4); c.set_source_rgba(0.86, 0.86, 0.80, 0.3); c.fill()
    wear(c, rnd, W, H, gy, rust=5, dirt=0.2)


@piece("press", 130, 112, 73.7, 108)
def press(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 58)
    L, R, T = 28, 126, gy - 70
    case(c, L, T, R - L, 70, IRON, 2); c.rectangle(L - 2, gy - 4, R - L + 4, 4); roundy(c, gy - 4, gy, mul(IRON, 0.8), hi=2)   # the press frame, cast, with an inspection door and a big handwheel
    rivets(c, L + 3, T + 3, R - 3, 14, 0.6)
    rrect(c, L + 8, T + 16, 30, 18, 1); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
    for k, col in enumerate(((0.80, 0.16, 0.12), (0.20, 0.50, 0.24), (0.14, 0.12, 0.10))): ball(c, L + 14 + k * 8, T + 22, 2.2, col)
    c.rectangle(L + 10, T + 27, 26, 4); c.set_source_rgb(0.74, 0.60, 0.24); c.fill(); label(c, L + 11, T + 30.2, "VALE COURIER", 2.4, (0.08, 0.07, 0.05))
    wx, wy, r = R - 26, gy - 26, 15
    c.set_source_rgb(*mul(IRON, 2.0)); c.set_line_width(2.6); c.arc(wx, wy, r, 0, TAU); c.stroke(); c.set_source_rgba(1, 1, 1, 0.25); c.set_line_width(0.5); c.arc(wx, wy, r + 1, TAU * 0.55, TAU * 0.8); c.stroke()
    for k in range(5): a = k * TAU / 5 + 0.5; bar(c, wx, wy, wx + math.cos(a) * r, wy + math.sin(a) * r, 1.6, mul(IRON, 1.8))
    ball(c, wx, wy, 3.4, STEEL)
    # the cylinder stack on top: three inked rollers in their bearers, the web of paper threaded through and torn
    c.rectangle(L + 4, T - 34, R - L - 8, 6); roundy(c, T - 34, T - 28, mul(IRON, 1.2), hi=2); c.rectangle(L + 6, T - 28, 6, 28); roundx(c, L + 6, L + 12, mul(IRON, 1.2), hi=2); c.rectangle(R - 12, T - 28, 6, 28); roundx(c, R - 12, R - 6, mul(IRON, 1.2), hi=2)
    for k in range(3):
        rx_, ry_ = L + 24 + k * 26, T - 14; rr_ = 11
        g = cairo.RadialGradient(rx_ - 3.4, ry_ - 4, 1, rx_, ry_, rr_); g.add_color_stop_rgb(0, 0.42, 0.43, 0.45); g.add_color_stop_rgb(0.7, 0.12, 0.12, 0.13); g.add_color_stop_rgb(1, 0.03, 0.03, 0.03); c.arc(rx_, ry_, rr_, 0, TAU); c.set_source(g); c.fill()
        ball(c, rx_, ry_, 5, (0.50, 0.52, 0.54)); ball(c, rx_, ry_, 1.6, IRON); c.set_source_rgba(0.02, 0.02, 0.06, 0.6); c.set_line_width(1.2); c.arc(rx_, ry_, rr_ - 1, 0.6 + k, 2.4 + k); c.stroke()
    c.set_source_rgba(0.88, 0.86, 0.78, 0.95); c.set_line_width(1.1); c.move_to(L + 13, T - 14); c.curve_to(L + 20, T - 30, L + 30, T - 28, L + 37, T - 14); c.stroke()
    # the delivery board out the left side with a stack of the last edition, and sheets slid to the floor
    c.move_to(4, gy - 30); c.line_to(L, gy - 40); c.line_to(L, gy - 37); c.line_to(5, gy - 27.4); c.close_path(); lin(c, 4, gy - 40, L, gy - 27, [(0, (0.60, 0.62, 0.64)), (1, (0.26, 0.26, 0.27))]); c.fill(); bar(c, 12, gy - 30, 12, gy - 1, 1.2, mul(IRON, 1.6))
    c.save(); c.translate(8, gy - 31.4); c.rotate(-0.4)
    for k in range(6): c.rectangle(0, -k * 0.7, 14, 0.6); c.set_source_rgb(*((0.90, 0.88, 0.80) if k % 2 else (0.72, 0.70, 0.62))); c.fill()
    c.set_source_rgba(0.06, 0.06, 0.06, 0.8); c.rectangle(1, -3.9, 9, 0.5); c.fill()
    c.restore()
    for k, (px, a) in enumerate(((2, 0.06), (14, -0.12), (20, 0.2))):
        c.save(); c.translate(px, gy - 1.4); c.rotate(a); c.rectangle(0, -0.6, 13, 1.2); c.set_source_rgb(0.88, 0.86, 0.78); c.fill(); c.set_source_rgba(0.06, 0.06, 0.06, 0.7); c.rectangle(1, -0.4, 6, 0.4); c.fill(); c.restore()
    rrect(c, L + 44, gy - 14, 8, 10, 1); roundx(c, L + 44, L + 52, (0.10, 0.10, 0.14)); ell(c, L + 48, gy - 14, 4, 0.9); c.set_source_rgb(0.02, 0.02, 0.05); c.fill()   # a keg of ink, a slick from it
    ell(c, L + 56, gy - 0.6, 14, 1.3); c.set_source_rgba(0.01, 0.01, 0.04, 0.75); c.fill()
    wear(c, rnd, W, H, gy, rust=14, dirt=0.2); scuffs(c, rnd, L, T - 34, R - L, 104, 20)


@piece("conveyor", 109, 73, 54.4, 69)
def conveyor(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 54)
    for lx in (10, 40, 70, 98): c.rectangle(lx, gy - 22, 3, 22); roundx(c, lx, lx + 3, IRON, hi=1.9); c.rectangle(lx - 1.4, gy - 1.4, 5.8, 1.4); c.set_source_rgb(0.06, 0.06, 0.06); c.fill()
    bar(c, 11.5, gy - 8, 99.5, gy - 8, 1.0, IRON)
    rrect(c, 2, gy - 29, 105, 8, 4); roundy(c, gy - 29, gy - 21, (0.10, 0.10, 0.10), hi=2.4)   # the belt round its end drums, rollers under, side rail
    for k in range(13): ball(c, 8 + k * 7.8, gy - 25, 2.5, (0.50, 0.52, 0.54)); ball(c, 8 + k * 7.8, gy - 25, 0.8, IRON)
    c.rectangle(4, gy - 31.4, 101, 1.4); roundy(c, gy - 31.4, gy - 30, (0.62, 0.52, 0.16))
    c.set_source_rgba(0, 0, 0, 0.4); c.move_to(60, gy - 29); c.line_to(66, gy - 29); c.line_to(62, gy - 26); c.close_path(); c.fill()   # the belt torn

    def tin(x, col, lying=False, dent=False):
        c.save(); c.translate(x, gy - 30)
        if lying: c.translate(0, -2.6); c.rotate(TAU / 4)
        c.rectangle(-2.6, -8, 5.2, 8); roundx(c, -2.6, 2.6, (0.70, 0.72, 0.74), hi=1.3); c.rectangle(-2.6, -6.4, 5.2, 4.6); roundx(c, -2.6, 2.6, col, hi=1.5)
        c.set_source_rgba(1, 1, 1, 0.7); c.rectangle(-1.6, -4.8, 3.2, 0.5); c.fill(); ell(c, 0, -8, 2.6, 0.6); c.set_source_rgb(0.80, 0.82, 0.84); c.fill()
        if dent: c.set_source_rgba(0, 0, 0, 0.35); c.move_to(-2.6, -5); c.line_to(0, -3.6); c.line_to(-2.6, -2); c.close_path(); c.fill()
        c.restore()
    for k, x in enumerate((14, 22, 30)): tin(x, (0.62, 0.14, 0.12))
    tin(46, (0.62, 0.14, 0.12), dent=True); tin(56, (0.62, 0.14, 0.12), lying=True); tin(74, (0.20, 0.40, 0.24))
    # the labelling head over the line, its paper roll run out; the motor box at the end with a stop button
    case(c, 82, gy - 58, 20, 22, GREEN, 1.4); c.rectangle(86, gy - 36, 3, 6); c.rectangle(95, gy - 36, 3, 6); c.set_source_rgb(*mul(GREEN, 0.6)); c.fill()
    c.rectangle(85, gy - 54, 9, 8); c.set_source_rgb(0.03, 0.05, 0.04); c.fill(); ball(c, 97.6, gy - 50, 2.2, (0.80, 0.14, 0.10)); ball(c, 97.6, gy - 43, 1.6, (0.14, 0.30, 0.16))
    ball(c, 92, gy - 62, 4.6, (0.86, 0.84, 0.76)); ball(c, 92, gy - 62, 1.5, (0.30, 0.22, 0.12)); c.set_source_rgba(0.88, 0.86, 0.78, 0.95); c.set_line_width(0.8); c.move_to(87.6, gy - 61); c.curve_to(82, gy - 52, 80, gy - 44, 77, gy - 38); c.stroke()
    c.set_source_rgb(0.05, 0.05, 0.05); c.set_line_width(0.8); c.move_to(102, gy - 44); c.curve_to(108, gy - 40, 106, gy - 10, 109, gy - 2); c.stroke()
    c.move_to(36, gy); c.line_to(38, gy - 9); c.line_to(54, gy - 9); c.line_to(56, gy); c.close_path(); lin(c, 36, gy - 9, 56, gy, [(0, (0.56, 0.44, 0.28)), (1, (0.26, 0.20, 0.12))]); c.fill(); label(c, 39.4, gy - 2.6, "24 x 400g", 2.6, (0.10, 0.08, 0.05))   # a carton half packed; tins rolled away across the floor
    for k, x in enumerate((60, 66, 24)): c.save(); c.translate(x, gy - 2.6); ball(c, 0, 0, 2.6, (0.66, 0.68, 0.70)); c.arc(0, 0, 1.7, 0, TAU); c.set_source_rgb(0.56, 0.58, 0.60); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=12, dirt=0.2); scuffs(c, rnd, 2, gy - 58, 104, 50, 14)
