# Round: the fairground, the museum, the church, the diner and the boatyard. Pieces register themselves with dress.py's table.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress3 import bar  # noqa: F401
from dress5 import ball, wheel  # noqa: F401
from dress6 import label, disc  # noqa: F401
from dress7 import case, rivets  # noqa: F401

WOOD = (0.34, 0.21, 0.12)
STEEL = (0.58, 0.60, 0.62)
BRASS = (0.74, 0.60, 0.24)
RED = (0.56, 0.13, 0.11)


def poly(c, pts): c.move_to(*pts[0]); [c.line_to(*p) for p in pts[1:]]; c.close_path()


@piece("birdcage", 28, 55, 12, 4)
def birdcage(c, rnd, W, H, cx, top):
    # hangs from the point given: a chain, a domed brass cage, the perch empty, the door open
    c.set_source_rgb(0.40, 0.41, 0.42); c.set_line_width(0.6); c.set_dash([1.1, 0.7]); c.move_to(cx, 0); c.line_to(cx, 13); c.stroke(); c.set_dash([])
    ball(c, cx, 14, 1.3, BRASS); L, R, T, B = cx - 9.6, cx + 9.6, 26, 48
    c.rectangle(L, T, R - L, B - T); c.set_source_rgba(0.03, 0.03, 0.03, 0.35); c.fill(); c.arc(cx, T, 9.6, TAU / 2, TAU); c.fill()
    bar(c, L + 3, 38, R - 3, 38, 0.7, WOOD)                                   # the perch, a little swing above it
    c.set_source_rgba(0.80, 0.70, 0.40, 0.8); c.set_line_width(0.3); c.move_to(cx - 3, 20); c.line_to(cx - 3, 31); c.move_to(cx + 3, 20); c.line_to(cx + 3, 31); c.stroke(); bar(c, cx - 3.4, 31, cx + 3.4, 31, 0.6, WOOD)
    for k in range(9):                                                         # bars up and over the dome
        t = -1 + k * 0.25; x = cx + t * 9.6; rise = math.sqrt(max(0, 1 - t * t)) * 9.6
        c.rectangle(x - 0.3, T - rise, 0.6, B - T + rise); roundx(c, x - 0.3, x + 0.3, BRASS, hi=1.7)
    for y in (T, 36): c.rectangle(L - 0.3, y, R - L + 0.6, 0.8); roundy(c, y, y + 0.8, BRASS)
    c.set_source_rgb(*mul(BRASS, 0.9)); c.set_line_width(0.7); c.arc(cx, T, 9.6, TAU / 2, TAU); c.stroke()
    rrect(c, L - 1, B, R - L + 2, 4, 1); roundy(c, B, B + 4, BRASS, hi=1.5)       # the tray, seed husks and a feather on it
    c.save(); c.translate(R, 37); c.transform(cairo.Matrix(0.45, 0.12, 0, 1, 0, 0))   # the little door swung out
    for k in range(3): c.rectangle(k * 2.4, 0, 0.5, 9); c.set_source_rgb(*BRASS); c.fill()
    c.rectangle(0, 0, 5.4, 0.6); c.rectangle(0, 8.6, 5.4, 0.6); c.fill(); c.restore()
    c.set_source_rgb(0.86, 0.72, 0.20); c.set_line_width(0.5); c.move_to(cx - 2, 53.4); c.curve_to(cx, 52, cx + 2, 52.6, cx + 3, 54); c.stroke()
    rrect(c, L + 1, 42, 3.4, 3, 0.6); c.set_source_rgb(0.86, 0.86, 0.82); c.fill()
    wear(c, rnd, W, H, 55, rust=3, dirt=0.0, col=(0.20, 0.40, 0.30))


@piece("boat", 96, 63, 48, 57)
def boat(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 44)
    for tx in (22, 72):                                                        # two trestles
        bar(c, tx - 7, gy - 0.6, tx - 1, gy - 15, 1.8, WOOD); bar(c, tx + 7, gy - 0.6, tx + 1, gy - 15, 1.8, WOOD); c.rectangle(tx - 7, gy - 17, 14, 2.4); roundy(c, gy - 17, gy - 14.6, mul(WOOD, 1.2))
    blue = (0.24, 0.36, 0.48)
    def hull(): c.move_to(3, gy - 31); c.line_to(92, gy - 31); c.curve_to(90, gy - 22, 84, gy - 17, 76, gy - 17); c.line_to(20, gy - 17); c.curve_to(12, gy - 17, 6, gy - 24, 3, gy - 31); c.close_path()
    hull(); lin(c, 0, gy - 31, 0, gy - 17, [(0, mul(blue, 1.4)), (0.5, blue), (1, mul(blue, 0.45))]); c.fill()
    c.save(); hull(); c.clip()
    for k in range(1, 4):                                                      # clinker planks, each lapping the next, the paint flaked to bare wood in places
        y = gy - 31 + k * 3.5; c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(0, y, 96, 0.5); c.fill(); c.set_source_rgba(1, 1, 1, 0.12); c.rectangle(0, y + 0.5, 96, 0.3); c.fill()
    for _ in range(26): c.set_source_rgba(0.62, 0.50, 0.34, 0.55); c.rectangle(4 + rnd.random() * 86, gy - 30 + rnd.random() * 12, 1 + rnd.random() * 5, 0.5 + rnd.random()); c.fill()
    poly(c, [(54, gy - 26), (64, gy - 27), (66, gy - 21), (58, gy - 19), (53, gy - 22)]); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()   # a plank stove in
    c.set_source_rgba(0.70, 0.56, 0.36, 0.9); c.set_line_width(0.4)
    for k in range(4): c.move_to(54 + k * 3, gy - 26.4); c.rel_line_to(1.4, 2.4); c.stroke()
    c.set_source_rgba(0.80, 0.14, 0.10, 0.8); c.rectangle(0, gy - 20.4, 96, 1.2); c.fill()
    c.restore()
    c.rectangle(2, gy - 33, 91, 2.2); roundy(c, gy - 33, gy - 30.8, mul(WOOD, 1.4)); label(c, 10, gy - 25.4, "KITTIWAKE", 3.4, (0.90, 0.88, 0.78), a=0.75)   # the gunwale; her name
    for rx_ in (30, 62): c.rectangle(rx_, gy - 35.4, 3, 2.6); roundx(c, rx_, rx_ + 3, BRASS)                                               # rowlocks
    bar(c, 36, gy - 34, 22, gy - 58, 1.3, mul(WOOD, 1.5)); poly(c, [(21, gy - 57), (24, gy - 62.4), (19, gy - 62.4)]); c.set_source_rgb(*mul(WOOD, 1.4)); c.fill()   # an oar stood in her
    rrect(c, 82, gy - 44, 6, 12, 1); lin(c, 82, 0, 88, 0, [(0, (0.30, 0.31, 0.33)), (1, (0.08, 0.08, 0.09))]); c.fill(); c.rectangle(84, gy - 32, 2, 10); roundx(c, 84, 86, STEEL); bar(c, 82, gy - 42, 76, gy - 40, 0.9, (0.10, 0.10, 0.10))   # a small outboard, cowl off
    c.set_source_rgb(0.74, 0.68, 0.50); c.set_line_width(0.9)                                                                               # a painter coiled on the floor; a tin of pitch and a brush
    for k in range(3): ell(c, 48, gy - 1.6 - k * 0.3, 7 - k * 1.5, 1.2 - k * 0.2); c.stroke()
    rrect(c, 58, gy - 6, 5.4, 6, 0.6); roundx(c, 58, 63.4, (0.20, 0.20, 0.21)); ell(c, 60.7, gy - 6, 2.7, 0.7); c.set_source_rgb(0.02, 0.02, 0.02); c.fill(); bar(c, 61, gy - 6, 65, gy - 11, 0.6, WOOD)
    wear(c, rnd, W, H, gy, rust=3, dirt=0.25)


@piece("booth", 80, 52, 40, 48)
def booth(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 40)

    def bench(x, flip):
        c.save(); c.translate(x, 0); c.scale(-1 if flip else 1, 1)
        c.rectangle(0, gy - 12, 22, 12); lin(c, 0, gy - 12, 22, gy, [(0, (0.22, 0.22, 0.23)), (1, (0.08, 0.08, 0.09))]); c.fill()                # the plinth
        rrect(c, 0, gy - 44, 7, 34, 3); roundx(c, 0, 7, RED, hi=1.6, lo=0.4)                                                                     # a tall buttoned back
        for k in range(4): c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(0.6, gy - 38 + k * 7, 5.8, 0.4); c.fill(); ball(c, 3.5, gy - 38 + k * 7, 0.55, mul(RED, 0.6))
        c.rectangle(-0.6, gy - 46, 8.2, 2.4); roundy(c, gy - 46, gy - 43.6, STEEL)
        rrect(c, 5, gy - 18, 18, 6.4, 2.6); roundy(c, gy - 18, gy - 11.6, RED, hi=1.5)                                                           # the seat pad
        c.restore()
    bench(4, False); bench(76, True)
    c.set_source_rgba(0.84, 0.76, 0.56, 0.95); poly(c, [(60, gy - 18), (67, gy - 18), (64, gy - 15)]); c.fill()                                   # one seat slashed
    disc(c, cx, gy, 7, STEEL); c.rectangle(cx - 1.6, gy - 24, 3.2, 21); roundx(c, cx - 1.6, cx + 1.6, STEEL, hi=1.5)                             # the table on its post
    c.rectangle(cx - 15, gy - 27, 30, 3); lin(c, 0, gy - 27, 0, gy - 24, [(0, (0.90, 0.88, 0.80)), (1, (0.50, 0.49, 0.44))]); c.fill(); c.rectangle(cx - 15, gy - 25, 30, 1); c.set_source_rgb(*STEEL); c.fill()
    # what was left on it: a plate with a crust, a coffee cup, the ketchup and the napkin holder, a menu
    ell(c, cx - 7, gy - 27.6, 5, 1); c.set_source_rgb(0.90, 0.90, 0.86); c.fill(); ell(c, cx - 7.6, gy - 28, 2.2, 0.5); c.set_source_rgb(0.40, 0.26, 0.12); c.fill()
    rrect(c, cx + 1, gy - 31, 3.6, 3.6, 0.6); roundx(c, cx + 1, cx + 4.6, (0.90, 0.90, 0.86)); c.set_source_rgb(0.9, 0.9, 0.86); c.set_line_width(0.5); c.arc(cx + 5, gy - 29.2, 1, -TAU / 4, TAU / 4); c.stroke()
    rrect(c, cx + 8, gy - 33.6, 2.6, 6.2, 0.8); roundx(c, cx + 8, cx + 10.6, (0.66, 0.12, 0.10)); c.rectangle(cx + 8.5, gy - 35, 1.6, 1.6); c.set_source_rgb(0.9, 0.9, 0.86); c.fill()
    rrect(c, cx + 11.4, gy - 31.4, 3, 4, 0.4); roundx(c, cx + 11.4, cx + 14.4, STEEL); c.set_source_rgb(0.92, 0.92, 0.88); c.rectangle(cx + 12, gy - 32.2, 1.8, 1); c.fill()
    poly(c, [(cx - 14, gy - 27.2), (cx - 12.6, gy - 35), (cx - 9.6, gy - 34.4), (cx - 11, gy - 27.2)]); lin(c, cx - 14, 0, cx - 9, 0, [(0, (0.86, 0.80, 0.56)), (1, (0.52, 0.46, 0.30))]); c.fill(); label(c, cx - 13.2, gy - 30.6, "EAT", 1.8, (0.56, 0.13, 0.11))
    c.set_source_rgba(0.90, 0.90, 0.86, 0.85)                                                                                                    # a broken plate under the table
    for (px, py, a) in ((cx - 8, gy - 0.8, 0.2), (cx - 4, gy - 0.6, -0.3), (cx + 9, gy - 0.7, 0.1)): c.save(); c.translate(px, py); c.rotate(a); poly(c, [(-2, 0.3), (0, -0.7), (2.2, 0.3)]); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=3, dirt=0.25); scuffs(c, rnd, 4, gy - 46, 72, 40, 10, col=(0.20, 0.08, 0.07))


@piece("bumpercar", 60, 102, 30, 98)
def bumpercar(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 30); body = (0.62, 0.13, 0.11)
    c.rectangle(11, 3, 1.2, gy - 28); roundx(c, 11, 12.2, STEEL, hi=1.6)                                                                          # the pole up to the ceiling net, its sprung contact bent over
    c.set_source_rgb(*BRASS); c.set_line_width(0.9); c.move_to(11.6, 4); c.curve_to(11, 0, 17, 0, 19, 3); c.stroke(); ball(c, 11.6, gy - 26, 1.6, (0.10, 0.10, 0.10))
    rrect(c, 2, gy - 9, 56, 9, 4.4); roundy(c, gy - 9, gy, (0.07, 0.07, 0.07), hi=3.4)                                                            # the fat rubber bumper all round
    for k in range(8): c.set_source_rgba(1, 1, 1, 0.06); c.rectangle(6 + k * 6.6, gy - 9, 0.5, 9); c.fill()
    def shell(): c.move_to(5, gy - 8); c.curve_to(4, gy - 20, 10, gy - 24, 18, gy - 24); c.line_to(30, gy - 24); c.curve_to(34, gy - 30, 44, gy - 30, 48, gy - 24); c.curve_to(54, gy - 22, 56, gy - 14, 55, gy - 8); c.close_path()
    shell(); lin(c, 0, gy - 30, 0, gy - 8, [(0, mul(body, 1.9)), (0.35, body), (1, mul(body, 0.4))]); c.fill()
    c.save(); shell(); c.clip()
    c.set_source_rgba(0.94, 0.90, 0.80, 0.9); c.set_line_width(1.4); c.move_to(4, gy - 14); c.curve_to(20, gy - 18, 40, gy - 18, 56, gy - 14); c.stroke(); c.set_source_rgba(1, 1, 1, 0.28); c.set_line_width(0.8); c.move_to(10, gy - 21); c.curve_to(16, gy - 23, 24, gy - 23, 30, gy - 22.6); c.stroke()
    c.restore()
    ell(c, 27, gy - 13, 4.6, 3.6); c.set_source_rgb(0.92, 0.90, 0.80); c.fill(); label(c, 24.6, gy - 11.4, "7", 5, (0.08, 0.08, 0.08))             # her number in a roundel
    rrect(c, 14, gy - 32, 12, 9, 2.4); roundy(c, gy - 32, gy - 23, (0.12, 0.12, 0.13), hi=2.4); c.set_source_rgba(0.84, 0.76, 0.56, 0.9); poly(c, [(17, gy - 32), (22, gy - 32), (20, gy - 29.6)]); c.fill()   # the seat back, split
    bar(c, 38, gy - 27, 33, gy - 36, 1.0, STEEL); c.save(); c.translate(32.4, gy - 37); c.rotate(-0.5); ell(c, 0, 0, 4.6, 1.5); c.set_source_rgb(0.08, 0.08, 0.08); c.set_line_width(1.2); c.stroke(); c.restore()  # the wheel
    ball(c, 52, gy - 19, 1.9, (0.90, 0.86, 0.60)); c.set_source_rgba(0, 0, 0, 0.5); c.set_line_width(0.3); c.move_to(51, gy - 20); c.line_to(53, gy - 18); c.stroke()                                            # a headlamp, cracked
    for _ in range(9): c.set_source_rgba(0.90, 0.80, 0.30, 0.8); c.rectangle(34 + rnd.random() * 22, gy - 0.6 - rnd.random() * 1.2, 1.4, 0.5); c.fill()                                                            # ride tokens on the floor
    wear(c, rnd, W, H, gy, rust=6, dirt=0.25); scuffs(c, rnd, 5, gy - 28, 50, 20, 14, col=(0.90, 0.88, 0.80), a=0.4)


@piece("bust", 30, 82, 15, 77)
def bust(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 15); stone = (0.54, 0.54, 0.52); marble = (0.84, 0.83, 0.79)
    c.rectangle(4, gy - 4, 22, 4); roundx(c, 4, 26, stone); c.rectangle(6, gy - 44, 18, 40); roundx(c, 6, 24, stone, hi=1.3, lo=0.4); c.rectangle(4, gy - 47, 22, 3.4); roundx(c, 4, 26, mul(stone, 1.1), hi=1.3)   # a fluted plinth
    for k in range(5): c.set_source_rgba(0, 0, 0, 0.16); c.rectangle(8 + k * 3.2, gy - 43, 1, 38); c.fill()
    c.rectangle(9, gy - 30, 12, 6); c.set_source_rgb(*BRASS); c.fill(); label(c, 9.8, gy - 27.4, "FOUNDER", 1.9, (0.08, 0.07, 0.05)); label(c, 10.4, gy - 25, "1871", 1.9, (0.08, 0.07, 0.05))
    def torso(): c.move_to(5, gy - 47); c.curve_to(4, gy - 54, 8, gy - 57, 12, gy - 58); c.line_to(18, gy - 58); c.curve_to(22, gy - 57, 26, gy - 54, 25, gy - 47); c.close_path()
    torso(); roundx(c, 4, 26, marble, hi=1.15, lo=0.42)
    c.rectangle(12.4, gy - 62, 5.2, 5); roundx(c, 12.4, 17.6, marble, hi=1.15, lo=0.45)
    c.save(); c.translate(cx, gy - 67.6); c.scale(0.8, 1); ball(c, 0, 0, 6.6, mul(marble, 0.92)); c.restore()                                      # the head: a brow, a nose and beard in shadow
    c.set_source_rgba(0, 0, 0, 0.22); c.set_line_width(0.5); c.move_to(cx - 3, gy - 69); c.curve_to(cx - 1.6, gy - 69.8, cx - 0.6, gy - 69.6, cx, gy - 69); c.move_to(cx + 0.6, gy - 69); c.curve_to(cx + 1.6, gy - 69.8, cx + 2.6, gy - 69.6, cx + 3.4, gy - 69); c.stroke()
    poly(c, [(cx + 0.2, gy - 68.6), (cx + 1.6, gy - 65.6), (cx + 0.2, gy - 65.2)]); c.set_source_rgba(0, 0, 0, 0.2); c.fill()
    c.move_to(cx - 3.6, gy - 64.6); c.curve_to(cx - 2, gy - 59, cx + 2.6, gy - 59, cx + 4, gy - 64.6); c.curve_to(cx + 1, gy - 63.4, cx - 1, gy - 63.4, cx - 3.6, gy - 64.6); c.close_path(); c.set_source_rgba(0, 0, 0, 0.14); c.fill()
    c.save(); torso(); c.clip(); c.set_source_rgba(0, 0, 0, 0.16); c.set_line_width(0.5)
    for k in range(4): c.move_to(8 + k * 4, gy - 57); c.curve_to(9 + k * 3.4, gy - 53, 11 + k * 2.6, gy - 50, 13 + k * 1.4, gy - 47); c.stroke()   # drapery
    c.restore()
    c.set_source_rgba(0.60, 0.10, 0.08, 0.85); c.set_line_width(0.9); c.move_to(cx - 4, gy - 71); c.line_to(cx + 4.4, gy - 64); c.move_to(cx + 4, gy - 71); c.line_to(cx - 4, gy - 64.4); c.stroke()   # somebody has crossed him out in red paint, and it ran
    c.rectangle(cx + 3.6, gy - 64, 0.6, 7); lin(c, 0, gy - 64, 0, gy - 57, [(0, (0.60, 0.10, 0.08, 0.8)), (1, (0.60, 0.10, 0.08, 0))]); c.fill()
    poly(c, [(21, gy - 0.4), (23, gy - 2.6), (26, gy - 1.6), (27, gy - 0.4)]); c.set_source_rgb(*mul(marble, 0.8)); c.fill()                        # his ear on the floor
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3); scuffs(c, rnd, 5, gy - 72, 20, 68, 8, col=(0.30, 0.30, 0.28), a=0.4)


@piece("carousel", 57, 114, 28, 108)
def carousel(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 22, a=0.35)
    disc(c, 24, gy, 10, BRASS)
    c.rectangle(22.6, 2, 2.8, gy - 5); roundx(c, 22.6, 25.4, BRASS, hi=1.7)                                                                         # a twisted brass pole, floor to ceiling
    c.save(); c.rectangle(22.6, 2, 2.8, gy - 5); c.clip(); c.set_source_rgba(0.30, 0.20, 0.04, 0.5); c.set_line_width(0.6)
    for k in range(34): c.move_to(22.4, 2 + k * 3.2); c.line_to(25.6, 4 + k * 3.2); c.stroke()
    c.restore()
    cream = (0.86, 0.83, 0.74); by = gy - 46
    for (x0, y0, x1, y1, x2, y2) in ((14, by + 8, 8, by + 18, 12, by + 26), (18, by + 8, 16, by + 20, 21, by + 27), (34, by + 8, 40, by + 16, 36, by + 25), (37, by + 6, 46, by + 12, 45, by + 22)):   # galloping legs, hooves gilt
        bar(c, x0, y0, x1, y1, 2.6, mul(cream, 0.82), hi=0.2); bar(c, x1, y1, x2, y2, 2.0, mul(cream, 0.76), hi=0.2); ball(c, x2, y2 + 0.6, 1.5, BRASS)
    rrect(c, 9, by - 2, 32, 12, 6); roundy(c, by - 2, by + 10, cream, hi=1.16, lo=0.44)
    c.move_to(34, by + 2); c.curve_to(36, by - 10, 38, by - 16, 42, by - 21); c.curve_to(46, by - 23, 52, by - 18, 53, by - 13); c.curve_to(53, by - 11, 50, by - 10.6, 47, by - 12.4); c.curve_to(46, by - 6, 44, by, 41, by + 6); c.close_path(); lin(c, 34, by - 22, 53, by + 6, [(0, mul(cream, 1.12)), (0.5, cream), (1, mul(cream, 0.5))]); c.fill()
    poly(c, [(41.4, by - 21), (42.4, by - 26), (44.6, by - 21.4)]); c.set_source_rgb(*mul(cream, 0.8)); c.fill(); ball(c, 46, by - 17.4, 0.9, (0.06, 0.06, 0.06)); c.set_source_rgb(0.50, 0.10, 0.08); c.set_line_width(0.6); c.move_to(49, by - 11.6); c.line_to(52.6, by - 12.6); c.stroke()   # ear, eye, an open red mouth
    c.set_source_rgb(*BRASS); c.set_line_width(1.5)                                                                                                 # a gilt mane in carved waves, and the tail
    for k in range(5): c.move_to(37 + k * 1.1, by - 8 - k * 2.6); c.rel_curve_to(-3, 0.4, -4, 2, -3.4, 4.4); c.stroke()
    c.set_line_width(1.6); c.move_to(9.6, by + 2); c.curve_to(2, by + 2, 2, by + 10, 5, by + 16); c.stroke()
    rrect(c, 17, by - 5, 13, 5, 1.6); roundy(c, by - 5, by, RED, hi=1.6); poly(c, [(16, by), (31, by), (29, by + 6), (18, by + 6)]); lin(c, 0, by, 0, by + 6, [(0, (0.16, 0.30, 0.50)), (1, (0.07, 0.14, 0.26))]); c.fill()   # saddle and a blue cloth edged gold
    c.set_source_rgb(*BRASS); c.set_line_width(0.5); c.move_to(18, by + 6); c.line_to(29, by + 6); c.stroke(); c.set_line_width(0.6); c.set_source_rgb(*RED); c.move_to(48, by - 13); c.curve_to(42, by - 8, 36, by - 5, 30, by - 4.4); c.stroke()
    for (rx_, ry_) in ((12, by + 3), (36, by + 3)): ball(c, rx_, ry_, 1.6, (0.20, 0.50, 0.56))                                                       # glass jewels
    c.save(); rrect(c, 9, by - 2, 32, 12, 6); c.clip(); c.set_source_rgba(0.34, 0.26, 0.16, 0.6)                                                     # paint chipped off the flank to bare wood
    for _ in range(9): c.rectangle(10 + rnd.random() * 30, by - 1 + rnd.random() * 10, 1 + rnd.random() * 2.4, 0.6 + rnd.random()); c.fill()
    c.restore()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.15)


@piece("dinoskull", 99, 95, 53.2, 91)
def dinoskull(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 30); bone = (0.80, 0.75, 0.62)
    c.rectangle(34, gy - 5, 40, 5); roundy(c, gy - 5, gy, (0.14, 0.14, 0.15), hi=2.2); c.rectangle(50, gy - 32, 6, 27); roundx(c, 50, 56, (0.16, 0.16, 0.17), hi=2.2)   # the stand: a steel post, a cradle, the label
    bar(c, 53, gy - 32, 36, gy - 44, 1.6, (0.18, 0.18, 0.19)); bar(c, 53, gy - 32, 70, gy - 40, 1.6, (0.18, 0.18, 0.19))
    c.rectangle(40, gy - 28, 26, 9); c.set_source_rgb(*BRASS); c.fill(); label(c, 41.4, gy - 24.4, "TYRANNOSAUR", 2.6, (0.08, 0.07, 0.05)); label(c, 41.4, gy - 21.2, "cast, upper Cretaceous", 1.9, (0.08, 0.07, 0.05), bold=False)
    def skull(): c.move_to(8, gy - 56); c.curve_to(12, gy - 74, 34, gy - 84, 56, gy - 80); c.curve_to(72, gy - 78, 88, gy - 68, 94, gy - 56); c.curve_to(95, gy - 51, 92, gy - 48, 88, gy - 48); c.line_to(40, gy - 50); c.curve_to(30, gy - 46, 16, gy - 46, 8, gy - 56); c.close_path()
    skull(); lin(c, 8, gy - 84, 94, gy - 46, [(0, mul(bone, 1.18)), (0.5, bone), (1, mul(bone, 0.5))]); c.fill()
    for (ex, ey, rx_, ry_) in ((30, gy - 64, 7, 6), (50, gy - 67, 4, 5), (78, gy - 62, 4.4, 3)):                                                    # the eye, the cheek window, the nostril
        ell(c, ex, ey, rx_, ry_); g = cairo.RadialGradient(ex - 1, ey - 1, 0.5, ex, ey, max(rx_, ry_)); g.add_color_stop_rgb(0, 0.03, 0.03, 0.03); g.add_color_stop_rgb(1, 0.16, 0.13, 0.10); c.set_source(g); c.fill()
        c.set_source_rgba(1, 1, 1, 0.22); c.set_line_width(0.5); c.save(); c.translate(ex, ey); c.scale(rx_, ry_); c.arc(0, 0, 1.06, 0.4, 2.4); c.restore(); c.stroke()
    for k in range(13):                                                                                                                             # upper teeth, some gone
        if k in (4, 9): continue
        x = 44 + k * 3.6; ln = 5 + (k * 5) % 4; poly(c, [(x, gy - 49.6), (x + 2.6, gy - 49.4), (x + 1.2, gy - 49.4 + ln)]); lin(c, x, 0, x + 2.6, 0, [(0, (0.94, 0.90, 0.78)), (1, (0.50, 0.46, 0.36))]); c.fill()
    def jaw(): c.move_to(12, gy - 50); c.curve_to(20, gy - 44, 36, gy - 42, 44, gy - 40); c.line_to(84, gy - 34); c.curve_to(88, gy - 34, 88, gy - 38, 84, gy - 39); c.line_to(46, gy - 45); c.curve_to(36, gy - 48, 22, gy - 50, 12, gy - 50); c.close_path()
    jaw(); lin(c, 12, gy - 50, 86, gy - 34, [(0, mul(bone, 1.05)), (1, mul(bone, 0.5))]); c.fill()                                                   # the lower jaw, hanging a little open
    for k in range(10):
        if k == 6: continue
        x = 48 + k * 3.7; y = gy - 44.4 + k * 0.62; poly(c, [(x, y), (x + 2.4, y + 0.4), (x + 1.2, y - 4)]); lin(c, x, 0, x + 2.4, 0, [(0, (0.92, 0.88, 0.76)), (1, (0.48, 0.44, 0.34))]); c.fill()
    c.save(); skull(); c.clip(); c.set_source_rgba(0.20, 0.16, 0.10, 0.5); c.set_line_width(0.35)                                                    # sutures and a long crack
    c.move_to(20, gy - 74); c.curve_to(30, gy - 72, 40, gy - 76, 52, gy - 74); c.curve_to(62, gy - 72, 70, gy - 70, 86, gy - 60); c.stroke(); c.move_to(60, gy - 80); c.line_to(63, gy - 70); c.line_to(60, gy - 62); c.line_to(64, gy - 52); c.stroke()
    c.restore()
    for (tx, a) in ((30, 0.3), (78, -0.4)): c.save(); c.translate(tx, gy - 0.8); c.rotate(a); poly(c, [(-2.6, 0.5), (2.6, 0.5), (0, -1.2)]); c.set_source_rgb(0.86, 0.82, 0.70); c.fill(); c.restore()   # two teeth on the floor
    bar(c, 20, gy - 5, 20, gy - 16, 0.8, BRASS); bar(c, 86, gy - 5, 86, gy - 16, 0.8, BRASS); c.set_source_rgb(0.50, 0.10, 0.10); c.set_line_width(1.1); c.move_to(20, gy - 15); c.curve_to(26, gy - 8, 30, gy - 4, 34, gy - 1); c.stroke()   # the rope barrier, down at one end
    wear(c, rnd, W, H, gy, rust=0, dirt=0.2)


@piece("dollhouse", 45, 59, 22, 54)
def dollhouse(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 22); brick = (0.52, 0.26, 0.20)
    c.rectangle(3, gy - 3, 39, 3); roundy(c, gy - 3, gy, mul(WOOD, 0.8)); L, R, T = 5, 40, gy - 37
    c.rectangle(L, T, R - L, 34); c.set_source_rgb(0.06, 0.05, 0.05); c.fill()                                                                      # the front is open: four rooms, papered, a stair, tiny furniture thrown about
    rooms = (((0.60, 0.50, 0.36), L + 1, T + 1), ((0.36, 0.44, 0.50), L + 18.5, T + 1), ((0.50, 0.38, 0.36), L + 1, T + 18), ((0.44, 0.50, 0.36), L + 18.5, T + 18))
    for col, x, y in rooms: c.rectangle(x, y, 15.5, 15); lin(c, x, y, x + 15.5, y + 15, [(0, mul(col, 1.1)), (1, mul(col, 0.45))]); c.fill(); c.rectangle(x, y + 13, 15.5, 2); c.set_source_rgb(*mul(WOOD, 0.9)); c.fill()
    for k in range(5): c.set_source_rgba(0, 0, 0, 0.14); c.rectangle(L + 2 + k * 3, T + 1, 0.6, 12); c.fill()
    c.rectangle(L + 3, T + 8, 6, 5); c.set_source_rgb(0.80, 0.78, 0.70); c.fill(); c.rectangle(L + 3, T + 6.4, 1.2, 6.6); c.set_source_rgb(*mul(WOOD, 1.3)); c.fill()   # a bed
    c.rectangle(L + 22, T + 9, 5, 0.8); c.rectangle(L + 22.4, T + 9.8, 0.7, 3.2); c.rectangle(L + 26, T + 9.8, 0.7, 3.2); c.set_source_rgb(*mul(WOOD, 1.4)); c.fill()   # a table
    c.save(); c.translate(L + 30, T + 12.4); c.rotate(1.2); c.rectangle(-1.2, -2.4, 2.4, 2.4); c.rectangle(-1.2, -4.6, 0.6, 2.2); c.set_source_rgb(*mul(WOOD, 1.5)); c.fill(); c.restore()   # a chair on its side
    poly(c, [(L + 2, T + 31), (L + 10, T + 31), (L + 10, T + 22)]); c.set_source_rgb(*mul(WOOD, 1.2)); c.fill()
    for k in range(4): c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(L + 4 + k * 2, T + 31 - k * 2.2 - 2.2, 0.3, 2.2 + k * 2.2); c.fill()
    c.rectangle(L + 24, T + 22, 7, 9); c.set_source_rgb(0.12, 0.12, 0.13); c.fill(); c.rectangle(L + 25, T + 26, 5, 4); c.set_source_rgb(0.70, 0.30, 0.10); c.fill()   # a kitchen range with a painted fire
    ball(c, L + 14, T + 27, 1.3, (0.86, 0.72, 0.60)); c.rectangle(L + 13, T + 28, 2, 3); c.set_source_rgb(0.30, 0.36, 0.56); c.fill()                # one doll still standing in the kitchen
    c.rectangle(L - 0.6, T + 16, R - L + 1.2, 1.6); c.set_source_rgb(*mul(WOOD, 1.2)); c.fill(); c.rectangle(L + 16.5, T, 1.8, 34); c.fill()
    for fx in (L - 1.4, R - 0.6): c.rectangle(fx, T, 2, 34); roundx(c, fx, fx + 2, brick, hi=1.5)
    poly(c, [(1, T), (22.5, T - 15), (44, T)]); lin(c, 1, T - 15, 44, T, [(0, (0.36, 0.38, 0.42)), (1, (0.14, 0.15, 0.17))]); c.fill()                # a slate roof, a chimney, a round attic window
    c.save(); poly(c, [(1, T), (22.5, T - 15), (44, T)]); c.clip(); c.set_source_rgba(0, 0, 0, 0.3)
    for k in range(5): c.rectangle(0, T - 3 - k * 3, 45, 0.4); c.fill()
    c.restore()
    c.rectangle(31, T - 14, 4, 8); roundx(c, 31, 35, brick); ball(c, 22.5, T - 6, 2.2, (0.80, 0.78, 0.70)); c.arc(22.5, T - 6, 1.5, 0, TAU); c.set_source_rgb(0.05, 0.06, 0.08); c.fill()
    c.save(); c.translate(R + 1.4, T); c.transform(cairo.Matrix(0.14, 0.05, 0, 1, 0, 0)); c.rectangle(0, 0, 30, 34); lin(c, 0, 0, 30, 34, [(0, mul(brick, 1.2)), (1, mul(brick, 0.6))]); c.fill(); c.restore()   # the hinged front swung wide
    ball(c, 8, gy - 1.2, 1.2, (0.86, 0.72, 0.60)); c.save(); c.translate(8, gy - 1); c.rotate(1.4); c.rectangle(-0.9, 1, 1.8, 3.2); c.set_source_rgb(0.56, 0.20, 0.30); c.fill(); c.restore()   # another doll on the floor
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25)


@piece("organ", 92, 137, 46, 132)
def organ(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 46); wood = (0.24, 0.14, 0.08); tin = (0.70, 0.66, 0.52)
    L, R = 4, 88
    case(c, L, gy - 66, R - L, 66, wood, 1.2); c.rectangle(L - 2, gy - 69, R - L + 4, 3.4); roundy(c, gy - 69, gy - 65.6, mul(wood, 1.4))
    n = 17                                                                                                                                         # the pipe front: tallest in the middle, mouths in a rising line, a few fallen out of rank
    for k in range(n):
        x = L + 3 + k * (R - L - 6) / n; w = (R - L - 6) / n - 0.7; t = abs(k - (n - 1) / 2) / ((n - 1) / 2); top = gy - 126 + t * t * 46; lean = 0.0
        if k in (4, 13): continue
        c.save()
        if k == 11: c.translate(x + w / 2, gy - 69); c.rotate(0.09); c.translate(-(x + w / 2), -(gy - 69))
        c.rectangle(x, top, w, gy - 69 - top); roundx(c, x, x + w, tin, hi=1.45, lo=0.38)
        poly(c, [(x, top), (x + w / 2, top - 2.6), (x + w, top)]); c.set_source_rgb(*mul(tin, 0.7)); c.fill()
        my = gy - 78 - (1 - t) * 6; poly(c, [(x + 0.5, my), (x + w - 0.5, my), (x + w / 2, my + 3.6)]); c.set_source_rgb(0.05, 0.04, 0.03); c.fill(); c.set_source_rgba(1, 1, 1, 0.3); c.rectangle(x + 0.5, my - 0.5, w - 1, 0.4); c.fill()
        c.restore()
    for k in (4, 13): x = L + 3 + k * (R - L - 6) / n; c.rectangle(x, gy - 76, (R - L - 6) / n - 0.7, 7); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()   # the gaps
    c.rectangle(L + 1, gy - 73, R - L - 2, 4); roundy(c, gy - 73, gy - 69, mul(wood, 1.2))
    c.rectangle(L + 14, gy - 62, 56, 20); c.set_source_rgb(0.05, 0.04, 0.04); c.fill()                                                              # the console: two manuals, stop knobs either side, a music desk
    for m, ky in enumerate((gy - 54, gy - 47)):
        c.rectangle(L + 16, ky, 52, 3.2); c.set_source_rgb(0.90, 0.88, 0.80); c.fill()
        for k in range(30):
            x = L + 16 + k * 52 / 30.0; c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(x, ky, 0.25, 3.2); c.fill()
            if k % 7 not in (2, 6): c.set_source_rgb(0.04, 0.04, 0.05); c.rectangle(x + 1.2, ky, 1.0, 1.9); c.fill()
        c.rectangle(L + 16, ky + 3.2, 52, 1.2); c.set_source_rgb(*mul(wood, 1.5)); c.fill()
    for s_ in (0, 1):
        for j in range(5):
            for i in range(2): x = (L + 5 + i * 4.6) if s_ == 0 else (R - 9.6 + i * 4.6); y = gy - 60 + j * 4.2; out = (i + j + s_) % 3 == 0; ball(c, x, y, 1.5 if out else 1.2, (0.92, 0.90, 0.80) if out else (0.60, 0.58, 0.50))
    c.rectangle(L + 30, gy - 62, 24, 6); lin(c, 0, gy - 62, 0, gy - 56, [(0, mul(wood, 1.6)), (1, mul(wood, 1.0))]); c.fill(); c.rectangle(L + 33, gy - 66, 18, 7); c.set_source_rgb(0.90, 0.88, 0.80); c.fill()
    c.set_source_rgba(0.1, 0.1, 0.1, 0.7)
    for k in range(4): c.rectangle(L + 34, gy - 65 + k * 1.5, 16, 0.2); c.fill()
    c.rectangle(L + 14, gy - 42, 56, 2.4); roundy(c, gy - 42, gy - 39.6, mul(wood, 1.4))
    c.rectangle(L + 20, gy - 34, 44, 28); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(L + 20.6, gy - 33.4, 42.8, 26.8); lin(c, L, gy - 34, R, gy - 6, [(0, mul(wood, 1.25)), (1, mul(wood, 0.6))]); c.fill()
    for k in range(13): c.rectangle(L + 22 + k * 3.2, gy - 6, 2.2, 3.4); roundy(c, gy - 6, gy - 2.6, mul(wood, 1.6) if k % 5 not in (1, 3) else (0.06, 0.05, 0.05))   # the pedal board
    c.rectangle(L + 26, gy - 16, 32, 2.4); roundy(c, gy - 16, gy - 13.6, mul(wood, 1.3)); c.rectangle(L + 28, gy - 13.6, 2, 11); c.rectangle(L + 54, gy - 13.6, 2, 11); c.set_source_rgb(*mul(wood, 1.1)); c.fill()   # the bench
    for (px, a) in ((14, 0.2), (72, -0.25), (80, 0.1)): c.save(); c.translate(px, gy - 1); c.rotate(a); c.rectangle(0, -0.5, 9, 1); c.set_source_rgb(0.88, 0.86, 0.78); c.fill(); c.restore()   # hymn sheets on the floor
    c.save(); c.translate(70, gy - 2.4); c.rotate(-0.12); c.rectangle(0, -1.4, 20, 2.8); roundy(c, -1.4, 1.4, tin, hi=1.4); c.restore()               # one of the missing pipes, lying where it fell
    wear(c, rnd, W, H, gy, rust=3, dirt=0.25, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, gy - 66, R - L, 66, 14, col=(0.60, 0.44, 0.30), a=0.4)


@piece("orrery", 57, 67, 28, 62)
def orrery(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 18)
    case(c, 14, gy - 26, 28, 26, WOOD, 1); c.rectangle(12, gy - 28, 32, 2.6); roundy(c, gy - 28, gy - 25.4, mul(WOOD, 1.4))                           # a cabinet plinth, a crank on its side, a brass plate
    c.rectangle(19, gy - 20, 18, 12); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(19.6, gy - 19.4, 16.8, 10.8); lin(c, 19, gy - 20, 37, gy - 8, [(0, mul(WOOD, 1.3)), (1, mul(WOOD, 0.7))]); c.fill()
    c.rectangle(22, gy - 16.4, 12, 4.4); c.set_source_rgb(*BRASS); c.fill(); label(c, 22.8, gy - 13.2, "ORRERY", 2.4, (0.08, 0.07, 0.05))
    bar(c, 42, gy - 18, 47, gy - 18, 1.0, BRASS); bar(c, 47, gy - 18, 47, gy - 13, 1.0, BRASS); ball(c, 47, gy - 12.4, 1.2, (0.10, 0.10, 0.10))
    oy = gy - 40
    c.rectangle(cx - 1, gy - 46, 2, 18); roundx(c, cx - 1, cx + 1, BRASS, hi=1.7); ell(c, cx, gy - 28.6, 6, 1.2); c.set_source_rgb(*mul(BRASS, 1.1)); c.fill()
    c.set_source_rgba(0.74, 0.60, 0.24, 0.55); c.set_line_width(0.4)
    for rx_ in (9, 15, 21, 26): ell(c, cx, oy, rx_, rx_ * 0.2); c.stroke()                                                                            # the orbits, as fine brass rings seen nearly edge on
    planets = ((9, 2.2, 1.1, (0.60, 0.56, 0.50)), (15, 4.2, 1.7, (0.24, 0.44, 0.66)), (21, 0.6, 1.4, (0.70, 0.30, 0.18)), (26, 3.1, 2.6, (0.80, 0.66, 0.44)))
    for rx_, a, r, col in planets:
        px, py = cx + math.cos(a) * rx_, oy + math.sin(a) * rx_ * 0.2
        bar(c, cx, oy - 1, px, py + 0.4, 0.5, BRASS); bar(c, px, py + 0.4, px, py - 3, 0.4, BRASS); ball(c, px, py - 3 - r, r, col)
        if rx_ == 26: c.save(); c.translate(px, py - 3 - r); c.rotate(-0.3); ell(c, 0, 0, r * 1.9, r * 0.5); c.set_source_rgba(0.86, 0.76, 0.50, 0.9); c.set_line_width(0.5); c.stroke(); c.restore()
        if rx_ == 15: ball(c, px + 3, py - 6.4, 0.6, (0.80, 0.80, 0.78))
    g = cairo.RadialGradient(cx - 1.4, oy - 9.4, 0.4, cx, oy - 8, 4.4); g.add_color_stop_rgb(0, 1.0, 0.92, 0.56); g.add_color_stop_rgb(0.7, 0.86, 0.66, 0.20); g.add_color_stop_rgb(1, 0.40, 0.28, 0.06); c.arc(cx, oy - 8, 4.2, 0, TAU); c.set_source(g); c.fill()   # the gilt sun
    bar(c, 8, gy - 1, 14, gy - 2.6, 0.5, BRASS); ball(c, 8, gy - 1.4, 1.2, (0.56, 0.50, 0.60))                                                        # one planet has come off its arm
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25)


@piece("ticketbooth", 51, 113, 25, 108)
def ticketbooth(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 26); L, R, T = 6, 44, gy - 80
    c.rectangle(L, T, R - L, 80); lin(c, L, 0, R, 0, [(0, mul(RED, 0.8)), (0.25, mul(RED, 1.5)), (0.6, RED), (1, mul(RED, 0.42))]); c.fill()             # a striped kiosk in tongue-and-groove
    c.save(); c.rectangle(L, T, R - L, 80); c.clip()
    for k in range(0, 10, 2): c.rectangle(L + k * 3.8, T, 3.8, 80); c.set_source_rgba(0.90, 0.86, 0.72, 0.78); c.fill()
    for k in range(10): c.set_source_rgba(0, 0, 0, 0.25); c.rectangle(L + k * 3.8, T, 0.4, 80); c.fill()
    lin(c, L, 0, R, 0, [(0, (0, 0, 0, 0.25)), (0.3, (0, 0, 0, 0)), (1, (0, 0, 0, 0.5))]); c.paint()
    c.restore()
    rrect(c, L + 7, T + 14, 24, 26, 1); c.set_source_rgb(*BRASS); c.fill(); c.rectangle(L + 9, T + 16, 20, 22); lin(c, 0, T + 16, 0, T + 38, [(0, (0.03, 0.03, 0.04)), (1, (0.10, 0.09, 0.08))]); c.fill()   # the window: dark inside, an arched hatch, the blind half down
    c.rectangle(L + 9, T + 16, 20, 8); lin(c, 0, T + 16, 0, T + 24, [(0, (0.50, 0.46, 0.34)), (1, (0.30, 0.27, 0.20))]); c.fill(); ball(c, L + 19, T + 25, 0.8, BRASS)
    c.arc(L + 19, T + 38, 5, TAU / 2, TAU); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
    c.set_source_rgba(0.80, 0.90, 0.92, 0.12); poly(c, [(L + 9, T + 38), (L + 18, T + 24), (L + 21, T + 24), (L + 12, T + 38)]); c.fill()
    c.rectangle(L + 4, T + 40, 30, 3); roundy(c, T + 40, T + 43, mul(WOOD, 1.5))                                                                        # the shelf, a roll of tickets run off it to the floor
    ball(c, L + 9, T + 38.4, 2.2, (0.86, 0.50, 0.50)); ball(c, L + 9, T + 38.4, 0.8, (0.30, 0.20, 0.12)); c.set_source_rgb(0.86, 0.50, 0.50); c.set_line_width(1.3); c.move_to(L + 10.6, T + 39.6); c.curve_to(L + 14, T + 54, L + 2, T + 66, L - 2, gy - 1); c.stroke()
    c.set_source_rgba(0.30, 0.10, 0.10, 0.5); c.set_line_width(0.3); c.set_dash([0.3, 1.5]); c.move_to(L + 10.6, T + 39.6); c.curve_to(L + 14, T + 54, L + 2, T + 66, L - 2, gy - 1); c.stroke(); c.set_dash([])
    c.rectangle(L + 9, T + 48, 20, 13); c.set_source_rgb(0.90, 0.88, 0.78); c.fill(); label(c, L + 10.4, T + 52.4, "ADMIT ONE", 2.5); label(c, L + 10.4, T + 55.6, "adults  2/-", 2.1, bold=False); label(c, L + 10.4, T + 58.6, "CLOSED", 2.8, (0.62, 0.12, 0.10))
    poly(c, [(1, T), (49, T), (40, T - 13), (10, T - 13)]); lin(c, 0, T - 13, 0, T, [(0, (0.92, 0.76, 0.24)), (1, (0.56, 0.42, 0.10))]); c.fill()         # a yellow pitched roof, bunting along its edge, a ball finial
    poly(c, [(10, T - 13), (40, T - 13), (25, T - 25)]); lin(c, 10, T - 25, 40, T - 13, [(0, (0.96, 0.82, 0.30)), (1, (0.50, 0.38, 0.10))]); c.fill(); ball(c, 25, T - 26, 1.8, BRASS)
    for k in range(8): col = ((0.20, 0.44, 0.50), (0.90, 0.88, 0.80), RED)[k % 3]; x = 2 + k * 5.9; poly(c, [(x, T), (x + 5, T), (x + 2.5, T + 5)]); c.set_source_rgb(*col); c.fill()
    for k in range(6):                                                                                                                                 # a string of bulbs, two still good
        x = 6 + k * 7.6; ball(c, x, T + 8, 1.2, (0.96, 0.86, 0.50) if k in (1, 4) else (0.30, 0.28, 0.22))
        if k in (1, 4): g = cairo.RadialGradient(x, T + 8, 0.4, x, T + 8, 5); g.add_color_stop_rgba(0, 1, 0.86, 0.4, 0.45); g.add_color_stop_rgba(1, 1, 0.86, 0.4, 0); c.set_source(g); c.arc(x, T + 8, 5, 0, TAU); c.fill()
    c.rectangle(L - 1, gy - 4, R - L + 2, 4); roundy(c, gy - 4, gy, mul(WOOD, 0.9))
    wear(c, rnd, W, H, gy, rust=4, dirt=0.3, col=(0.14, 0.09, 0.05)); scuffs(c, rnd, L, T, R - L, 80, 14, col=(0.30, 0.22, 0.16))


@piece("seats", 71, 48, 36, 44)
def seats(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 35); plush = (0.50, 0.11, 0.13)
    c.rectangle(3, gy - 2, 65, 2); roundy(c, gy - 2, gy, (0.10, 0.10, 0.10), hi=2)                                                                      # a row of four tip-up cinema seats on a floor rail
    for k in range(5):                                                                                                                                 # the cast end standards, an armrest on each
        x = 3 + k * 15.6; c.rectangle(x, gy - 26, 2.6, 24); roundx(c, x, x + 2.6, (0.14, 0.14, 0.15), hi=2.4); rrect(c, x - 1, gy - 28, 4.6, 2.6, 1); roundy(c, gy - 28, gy - 25.4, mul(WOOD, 1.2))
    for k in range(4):
        x = 5.8 + k * 15.6
        rrect(c, x, gy - 42, 12.6, 22, 3); lin(c, x, gy - 42, x + 12.6, gy - 20, [(0, mul(plush, 1.6)), (0.4, plush), (1, mul(plush, 0.45))]); c.fill()   # the back
        c.set_source_rgba(1, 1, 1, 0.12); rrect(c, x + 1, gy - 41, 10.6, 1, 0.5); c.fill(); c.rectangle(x + 4.6, gy - 23.4, 3.4, 2.4); c.set_source_rgb(*BRASS); c.fill(); label(c, x + 5.2, gy - 21.6, str(11 + k), 1.9, (0.08, 0.07, 0.05))
        if k in (0, 2, 3):                                                                                                                             # tipped up: the underside of the seat, a hinge
            rrect(c, x + 0.6, gy - 22, 11.4, 12, 1.4); lin(c, x, gy - 22, x + 12, gy - 10, [(0, (0.24, 0.23, 0.22)), (1, (0.08, 0.08, 0.08))]); c.fill(); c.set_source_rgba(1, 1, 1, 0.10); c.rectangle(x + 1.6, gy - 21, 9.4, 0.4); c.fill()
        else:                                                                                                                                          # one left down, a coat over it
            rrect(c, x - 0.4, gy - 15, 13.4, 5, 2); roundy(c, gy - 15, gy - 10, plush, hi=1.6)
            c.move_to(x + 1, gy - 30); c.curve_to(x + 5, gy - 32, x + 10, gy - 31, x + 12, gy - 28); c.line_to(x + 13.4, gy - 10); c.line_to(x + 9, gy - 7); c.line_to(x + 2, gy - 12); c.close_path(); lin(c, x, gy - 32, x + 13, gy - 7, [(0, (0.40, 0.38, 0.30)), (1, (0.16, 0.15, 0.12))]); c.fill()
    c.save(); rrect(c, 5.8 + 2 * 15.6, gy - 42, 12.6, 22, 3); c.clip(); c.set_source_rgba(0.84, 0.76, 0.56, 0.9); poly(c, [(40, gy - 38), (46, gy - 34), (41, gy - 30)]); c.fill(); c.restore()   # a slash in one back
    for k in range(8): ball(c, 10 + rnd.random() * 50, gy - 0.6, 0.6, (0.86, 0.80, 0.58))                                                                # popcorn underfoot, a dropped carton
    poly(c, [(56, gy - 0.4), (57, gy - 5), (61, gy - 5), (62, gy - 0.4)]); lin(c, 56, 0, 62, 0, [(0, (0.90, 0.88, 0.80)), (1, (0.50, 0.48, 0.42))]); c.fill(); c.rectangle(57.6, gy - 5, 1, 4.6); c.set_source_rgb(*RED); c.fill(); c.rectangle(60, gy - 5, 1, 4.6); c.fill()
    wear(c, rnd, W, H, gy, rust=3, dirt=0.25)
