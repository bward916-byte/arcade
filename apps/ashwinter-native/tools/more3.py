# More things to search, each painted shut and open on the same canvas (<name>, <name>_open), as in more2.py.
# Listed for the game in Sources/MoreProps.swift, which has to match. Run through dress.py.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress3 import bar  # noqa: F401
from dress5 import ball, wheel  # noqa: F401
from dress6 import label  # noqa: F401
from dress7 import case, rivets  # noqa: F401
from dress8 import poly  # noqa: F401
from more2 import both, dark, leaf  # noqa: F401

WOOD = (0.36, 0.24, 0.14)
STEEL = (0.58, 0.60, 0.62)
BRASS = (0.74, 0.60, 0.24)
IRON = (0.17, 0.18, 0.19)
RED = (0.58, 0.13, 0.11)


@both("suitcase", 62, 60, 31, 56)
def suitcase(c, rnd, W, H, cx, gy, opened):
    # a leather suitcase on a folding luggage stand: straps, corner caps, labels from somewhere warm
    contact(c, cx, gy, 28); tan = (0.50, 0.32, 0.18); L, R, T = 7, 55, gy - 34
    bar(c, 12, gy - 20, 24, gy - 0.6, 1.5, mul(WOOD, 1.3)); bar(c, 24, gy - 20, 12, gy - 0.6, 1.5, mul(WOOD, 1.0)); bar(c, 38, gy - 20, 50, gy - 0.6, 1.5, mul(WOOD, 1.3)); bar(c, 50, gy - 20, 38, gy - 0.6, 1.5, mul(WOOD, 1.0))
    for k in range(3): c.rectangle(9 + k * 20, gy - 21.4, 4, 1.6); c.set_source_rgb(0.30, 0.34, 0.26); c.fill()                                           # the webbing straps of the stand
    base_h = 9 if opened else 13
    rrect(c, L, gy - 21 - base_h, R - L, base_h, 2); lin(c, 0, gy - 21 - base_h, 0, gy - 21, [(0, mul(tan, 1.4)), (0.5, tan), (1, mul(tan, 0.5))]); c.fill()
    if opened:
        Tb = gy - 21 - base_h
        dark(c, L + 1.6, Tb - 0.6, R - L - 3.2, 4.4, tint=(0.34, 0.26, 0.22))                                                                           # looking in over the edge: a striped lining
        c.rectangle(L + 1, Tb - 1.4, R - L - 2, 1.2); c.set_source_rgb(*mul(tan, 1.5)); c.fill()
        poly(c, [(L, Tb - 1), (R, Tb - 1), (R - 2, Tb - 22), (L + 2, Tb - 22)]); lin(c, 0, Tb - 22, 0, Tb, [(0, (0.40, 0.28, 0.26)), (1, (0.62, 0.46, 0.42))]); c.fill()   # the lid up: lining, an elastic pocket, a comb left in it
        c.set_source_rgba(0.86, 0.80, 0.70, 0.35)
        for k in range(12): c.rectangle(L + 4 + k * 3.8, Tb - 21, 1.2, 19.4); c.fill()
        c.move_to(L + 6, Tb - 12); c.curve_to(L + 18, Tb - 9, R - 18, Tb - 9, R - 6, Tb - 12); c.line_to(R - 5, Tb - 3); c.line_to(L + 5, Tb - 3); c.close_path(); c.set_source_rgba(0.30, 0.20, 0.18, 0.75); c.fill()
        bar(c, L + 14, Tb - 9.4, L + 22, Tb - 10.6, 0.8, (0.20, 0.16, 0.12)); c.set_source_rgb(0.46, 0.40, 0.24); c.set_line_width(0.7); c.move_to(L + 3, Tb - 1.4); c.line_to(L + 4.6, Tb - 13); c.stroke()
        rrect(c, L + 1, Tb - 24.4, R - L - 2, 3, 1.2); roundy(c, Tb - 24.4, Tb - 21.4, mul(tan, 1.2))
        for sx in (L + 12, R - 15): c.rectangle(sx, gy - 21 - base_h + 1, 3, base_h + 5); lin(c, sx, 0, sx + 3, 0, [(0, (0.34, 0.20, 0.10)), (1, (0.16, 0.09, 0.05))]); c.fill()   # the straps hanging undone
    else:
        Tb = gy - 34
        c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(L, Tb + 5, R - L, 0.5); c.fill()
        for sx in (L + 12, R - 15): c.rectangle(sx, Tb, 3, 13); lin(c, sx, 0, sx + 3, 0, [(0, (0.34, 0.20, 0.10)), (1, (0.16, 0.09, 0.05))]); c.fill(); rrect(c, sx - 0.6, Tb + 5.4, 4.2, 2.6, 0.5); roundy(c, Tb + 5.4, Tb + 8, BRASS)
        rrect(c, cx - 5, Tb - 3.4, 10, 4, 1.8); c.set_source_rgb(0.22, 0.13, 0.07); c.fill(); rrect(c, cx - 3.4, Tb - 2.2, 6.8, 2.4, 1); c.set_source_rgba(0, 0, 0, 0); c.fill()
        for lx in (cx - 9, cx + 6.4): rrect(c, lx, Tb + 4, 2.6, 3, 0.5); roundy(c, Tb + 4, Tb + 7, BRASS)
    yb = gy - 21
    for (x, y) in ((L, yb - base_h), (R - 4.4, yb - base_h), (L, yb - 4.4), (R - 4.4, yb - 4.4)): rrect(c, x, y, 4.4, 4.4, 1.2); lin(c, x, y, x + 4.4, y + 4.4, [(0, (0.30, 0.18, 0.09)), (1, (0.12, 0.07, 0.04))]); c.fill()
    c.save(); c.translate(L + 22, yb - base_h + 2); c.rotate(-0.1); c.rectangle(0, 0, 9, 5); c.set_source_rgb(0.80, 0.56, 0.20); c.fill(); label(c, 0.8, 3.6, "LISBOA", 2.0, (0.30, 0.10, 0.08)); c.restore()
    c.save(); c.translate(L + 34, yb - base_h + 1.4); c.rotate(0.14); ball(c, 3, 3, 3, (0.20, 0.40, 0.56)); c.restore()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.12, 0.07, 0.04)); scuffs(c, rnd, L, gy - 36, R - L, 16, 8, col=(0.70, 0.56, 0.40), a=0.4)


@both("cashtill", 58, 74, 29, 70)
def cashtill(c, rnd, W, H, cx, gy, opened):
    # a brass cash register on the end of a counter: a glass price window, rows of keys, a crank; under it the cash drawer
    contact(c, cx, gy, 27); wood = (0.30, 0.19, 0.11); L, R = 5, 53
    case(c, L, gy - 34, R - L, 34, wood, 1); c.rectangle(L - 2, gy - 37, R - L + 4, 3.4); roundy(c, gy - 37, gy - 33.6, mul(wood, 1.6))                    # the counter end
    c.rectangle(L + 4, gy - 30, R - L - 8, 24); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(L + 4.7, gy - 29.3, R - L - 9.4, 22.6); lin(c, L, gy - 30, R, gy - 6, [(0, mul(wood, 1.3)), (1, mul(wood, 0.6))]); c.fill()
    RL, RR, RB = 13, 45, gy - 37
    c.rectangle(RL - 1, RB - 7, RR - RL + 2, 7); lin(c, 0, RB - 7, 0, RB, [(0, mul(wood, 1.7)), (1, mul(wood, 0.8))]); c.fill()                            # the drawer case under the machine
    if opened:
        c.rectangle(RL, RB - 6, RR - RL, 5); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
        poly(c, [(RL - 2, RB - 3), (RR + 2, RB - 3), (RR + 4, RB + 5), (RL - 4, RB + 5)]); lin(c, 0, RB - 3, 0, RB + 5, [(0, (0.10, 0.07, 0.05)), (1, (0.24, 0.17, 0.10))]); c.fill()   # the drawer shot out toward us: its compartments
        for k in range(1, 5): x = RL - 2 + k * (RR - RL + 4) / 5.0; c.set_source_rgb(*mul(wood, 1.4)); c.set_line_width(0.6); c.move_to(x, RB - 3); c.line_to(x + (k - 2.5) * 0.8, RB + 5); c.stroke()
        c.rectangle(RL - 4, RB + 5, RR - RL + 8, 3); lin(c, 0, RB + 5, 0, RB + 8, [(0, mul(wood, 1.8)), (1, mul(wood, 0.9))]); c.fill(); ball(c, cx, RB + 6.5, 1, BRASS)
    else:
        c.rectangle(RL, RB - 6, RR - RL, 5); lin(c, 0, RB - 6, 0, RB - 1, [(0, mul(wood, 1.5)), (1, mul(wood, 0.9))]); c.fill(); ball(c, cx, RB - 3.4, 1, BRASS); c.set_source_rgba(0, 0, 0, 0.4); c.set_line_width(0.3); c.rectangle(RL, RB - 6, RR - RL, 5); c.stroke()
    MT = RB - 30
    c.move_to(RL, RB - 7); c.line_to(RL, MT + 10); c.curve_to(RL, MT + 3, RL + 6, MT, RL + 12, MT); c.line_to(RR - 12, MT); c.curve_to(RR - 6, MT, RR, MT + 3, RR, MT + 10); c.line_to(RR, RB - 7); c.close_path()
    lin(c, RL, 0, RR, 0, [(0, mul(BRASS, 0.7)), (0.25, mul(BRASS, 1.45)), (0.6, BRASS), (1, mul(BRASS, 0.4))]); c.fill()                                    # the brass body, embossed
    c.set_source_rgba(0.30, 0.20, 0.04, 0.5); c.set_line_width(0.4)
    for k in range(4): c.arc(RL + 6 + k * 6.6, RB - 10.6, 2, 0, TAU); c.stroke()
    rrect(c, RL + 3, MT + 2.4, RR - RL - 6, 7, 0.8); c.set_source_rgb(0.04, 0.04, 0.04); c.fill()                                                            # the window: flags showing the last sale, or NO SALE with the drawer out
    if opened: c.rectangle(RL + 8, MT + 3.2, 16, 5.4); c.set_source_rgb(0.90, 0.88, 0.78); c.fill(); label(c, RL + 9, MT + 7.4, "NO SALE", 3.0, (0.62, 0.12, 0.10))
    else:
        for k, t in enumerate(("0", "2", "6")): c.rectangle(RL + 7 + k * 6, MT + 3.2, 5, 5.4); c.set_source_rgb(0.90, 0.88, 0.78); c.fill(); label(c, RL + 8.2 + k * 6, MT + 7.6, t, 4.0)
    c.set_source_rgba(0.80, 0.90, 0.92, 0.2); poly(c, [(RL + 4, MT + 9), (RL + 9, MT + 2.6), (RL + 11, MT + 2.6), (RL + 6, MT + 9)]); c.fill()
    for j in range(3):                                                                                                                                      # three banks of round keys on stalks
        for i in range(7): x = RL + 4 + i * 4; y = MT + 13 + j * 3.4; ball(c, x, y, 1.3, ((0.90, 0.88, 0.80), (0.10, 0.10, 0.10), (0.70, 0.14, 0.12))[(i + j) % 3])
    bar(c, RR, MT + 14, RR + 5, MT + 10, 1.2, BRASS); ball(c, RR + 5.6, MT + 9.4, 1.6, (0.20, 0.12, 0.07))                                                    # the crank
    poly(c, [(RL + 9, MT), (RR - 9, MT), (RR - 11, MT - 5), (RL + 11, MT - 5)]); lin(c, 0, MT - 5, 0, MT, [(0, mul(BRASS, 1.5)), (1, mul(BRASS, 0.7))]); c.fill(); label(c, RL + 12.4, MT - 1.2, "AMOUNT", 2.4, (0.20, 0.12, 0.04))
    c.rectangle(L + 1, gy - 39.4, 8, 2.4); c.set_source_rgb(0.86, 0.84, 0.76); c.fill(); bar(c, L + 9, gy - 38.4, L + 9, gy - 44, 0.6, STEEL)                  # a receipt spike with a few bills on it
    for k in range(3): c.rectangle(L + 6.4, gy - 40.6 - k * 1.2, 5.4, 0.8); c.set_source_rgb(0.88, 0.86, 0.78); c.fill()
    for _ in range(7): ell(c, 10 + rnd.random() * 40, gy - 0.5, 0.9, 0.4); c.set_source_rgb(0.62, 0.40, 0.20); c.fill()                                       # coppers on the floor
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.20, 0.36, 0.28)); scuffs(c, rnd, L, gy - 34, R - L, 34, 8, col=(0.60, 0.44, 0.30), a=0.4)


@both("bureau", 72, 96, 36, 92)
def bureau(c, rnd, W, H, cx, gy, opened):
    # a roll-top desk: drawers in two pedestals, a slatted shutter over the writing bed and its pigeonholes, a lamp and a blotter
    contact(c, cx, gy, 35); wood = (0.38, 0.24, 0.13); L, R = 4, 68
    for px in (L, R - 22):
        case(c, px, gy - 40, 22, 40, wood, 1)
        for j in range(3):
            y = gy - 38 + j * 12; out = opened and px == L and j == 0; oy = 2.4 if out else 0
            c.rectangle(px + 2, y, 18, 10.6); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(px + 2.6 - oy * 0.4, y + 0.6 + oy, 16.8 + oy * 0.8, 9.4); lin(c, px, y, px + 22, y + 11, [(0, mul(wood, 1.45)), (1, mul(wood, 0.8))]); c.fill(); ball(c, px + 11, y + 5.4 + oy, 1.1, BRASS)
    c.rectangle(L + 22, gy - 40, R - L - 44, 6); lin(c, 0, gy - 40, 0, gy - 34, [(0, mul(wood, 1.3)), (1, mul(wood, 0.7))]); c.fill(); dark(c, L + 22, gy - 34, R - L - 44, 34, tint=(0.08, 0.06, 0.04))   # the kneehole
    c.rectangle(L - 2, gy - 43.4, R - L + 4, 3.6); roundy(c, gy - 43.4, gy - 39.8, mul(wood, 1.6))                                                           # the writing bed's edge
    HT = gy - 76
    for sx in (L, R - 4):                                                                                                                                   # the curved ends of the top
        c.move_to(sx, gy - 43.4); c.line_to(sx, HT + 8); c.curve_to(sx, HT + 2, sx + (2 if sx == L else 2), HT, sx + 4, HT); c.line_to(sx + 4, gy - 43.4); c.close_path(); roundx(c, sx, sx + 4, mul(wood, 1.2))
    c.rectangle(L - 1, HT - 3, R - L + 2, 3.4); roundy(c, HT - 3, HT + 0.4, mul(wood, 1.6))
    if opened:
        dark(c, L + 4, HT + 0.4, R - L - 8, gy - 43.4 - HT - 0.4, tint=(0.16, 0.10, 0.06))
        for j in range(2):                                                                                                                                  # two rows of pigeonholes, a few letters and a ledger still in them, two small drawers
            y = HT + 4 + j * 10
            for i in range(6):
                x = L + 6 + i * 10; c.rectangle(x, y, 9, 9); c.set_source_rgb(0.03, 0.02, 0.02); c.fill(); c.set_source_rgb(*mul(wood, 1.3)); c.set_line_width(0.6); c.rectangle(x, y, 9, 9); c.stroke()
                if (i * 2 + j * 3) % 5 == 0:
                    for k in range(3): c.rectangle(x + 1.4 + k * 2.2, y + 2.6 + k % 2, 1.6, 6.2 - k % 2); c.set_source_rgb(*((0.88, 0.86, 0.78), (0.74, 0.70, 0.56), (0.80, 0.82, 0.86))[k]); c.fill()
                if i == 5 and j == 1: c.rectangle(x + 0.6, y + 0.6, 7.8, 7.8); lin(c, x, y, x + 9, y + 9, [(0, mul(wood, 1.5)), (1, mul(wood, 0.9))]); c.fill(); ball(c, x + 4.5, y + 4.5, 0.8, BRASS)
        c.rectangle(L + 5, HT + 1, R - L - 10, 2.6); lin(c, 0, HT + 1, 0, HT + 3.6, [(0, mul(wood, 1.0)), (1, mul(wood, 0.6))]); c.fill()                         # the shutter rolled right up into the head
        rrect(c, cx - 14, gy - 46.4, 28, 3, 0.6); c.set_source_rgb(0.20, 0.36, 0.26); c.fill(); c.rectangle(cx - 10, gy - 47, 14, 0.8); c.set_source_rgb(0.90, 0.88, 0.80); c.fill()   # the blotter, a sheet half written, a pen
        bar(c, cx + 6, gy - 46.6, cx + 12, gy - 48.4, 0.6, (0.10, 0.10, 0.10)); rrect(c, cx + 16, gy - 48.6, 4, 5, 0.6); roundx(c, cx + 16, cx + 20, (0.10, 0.10, 0.20))
    else:
        top = HT + 0.4; bot = gy - 43.4
        c.move_to(L + 4, bot); c.line_to(L + 4, top + 10); c.curve_to(L + 4, top + 3, L + 8, top, L + 14, top); c.line_to(R - 14, top); c.curve_to(R - 8, top, R - 4, top + 3, R - 4, top + 10); c.line_to(R - 4, bot); c.close_path()
        lin(c, 0, top, 0, bot, [(0, mul(wood, 0.8)), (0.2, mul(wood, 1.5)), (0.6, wood), (1, mul(wood, 0.6))]); c.fill()                                           # the shutter down: its slats, a brass lock plate, two finger pulls
        c.save(); c.rectangle(L + 4, top, R - L - 8, bot - top); c.clip()
        for k in range(15): y = top + 2 + k * 2.1; c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(L + 4, y, R - L - 8, 0.5); c.fill(); c.set_source_rgba(1, 1, 1, 0.1); c.rectangle(L + 4, y + 0.5, R - L - 8, 0.3); c.fill()
        c.restore()
        rrect(c, cx - 2, bot - 6, 4, 4.6, 0.6); c.set_source_rgb(*BRASS); c.fill(); c.arc(cx, bot - 4, 0.6, 0, TAU); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
        for hx in (cx - 16, cx + 12): rrect(c, hx, bot - 4.4, 4, 2, 0.8); roundy(c, bot - 4.4, bot - 2.4, BRASS)
    c.rectangle(L + 6, HT - 4.6, 12, 1.8); c.set_source_rgb(0.20, 0.10, 0.10); c.fill(); c.rectangle(L + 7, HT - 6.2, 10, 1.6); c.set_source_rgb(0.16, 0.22, 0.34); c.fill()   # on the top: ledgers, a green-shaded lamp
    bar(c, R - 14, HT - 3, R - 14, HT - 10, 0.9, BRASS); poly(c, [(R - 21, HT - 9), (R - 7, HT - 9), (R - 10, HT - 14), (R - 18, HT - 14)]); lin(c, R - 21, HT - 14, R - 7, HT - 9, [(0, (0.24, 0.44, 0.30)), (1, (0.08, 0.16, 0.11))]); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, HT, R - L, 76, 12, col=(0.64, 0.48, 0.32), a=0.4)


@both("gunlocker", 62, 112, 24, 108)
def gunlocker(c, rnd, W, H, cx, gy, opened):
    # a steel arms locker: one tall door with a three-point lock bar and a hasp, a stencilled warning
    contact(c, 24, gy, 22); gr = (0.28, 0.32, 0.30); L, R, T = 6, 42, gy - 102
    c.rectangle(L + 1, gy - 3, R - L - 2, 3); c.set_source_rgb(0.08, 0.08, 0.09); c.fill(); case(c, L, T, R - L, 99, gr, 1.4); rivets(c, L + 3, T + 2.6, R - 3, 8, 0.45)
    if opened:
        dark(c, L + 3, T + 5, R - L - 6, 91, tint=(0.16, 0.18, 0.17))
        c.rectangle(L + 3, T + 18, R - L - 6, 1.6); c.set_source_rgb(0.40, 0.42, 0.42); c.fill(); c.rectangle(L + 3, gy - 22, R - L - 6, 1.6); c.fill()        # a top shelf, the notched butt rail and barrel rail, mostly empty: one old rifle left, a cleaning rod
        c.rectangle(L + 3, T + 44, R - L - 6, 2.4); lin(c, 0, T + 44, 0, T + 46.4, [(0, (0.50, 0.38, 0.22)), (1, (0.24, 0.17, 0.09))]); c.fill()
        for k in range(5): c.arc(L + 7.4 + k * 6.2, T + 44, 1.5, 0, TAU / 2); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
        # nothing left on the rails: the game lays what is really in it here
        bar(c, L + 31, T + 24, L + 32, gy - 24, 0.5, BRASS)   # a cleaning rod stood in the corner
        c.rectangle(L + 17, T + 12.6, 12, 5); c.set_source_rgb(0.20, 0.20, 0.21); c.fill()   # an empty holster box on the top shelf
        leaf(c, R - 1, T + 3, 16, 95, gr, 1); bar(c, R + 9, T + 14, R + 9, gy - 14, 0.9, (0.70, 0.72, 0.74))                                                    # the door swung wide, the lock bar down its inside
        c.rectangle(R + 4, T + 30, 8, 10); c.set_source_rgb(0.88, 0.86, 0.76); c.fill()
        for k in range(4): c.set_source_rgba(0.1, 0.1, 0.1, 0.6); c.rectangle(R + 5, T + 32 + k * 2, 6, 0.3); c.fill()                                           # the issue sheet pinned inside the door
    else:
        rrect(c, L + 2.6, T + 4, R - L - 5.2, 93, 1); lin(c, L, T, R, gy, [(0, mul(gr, 1.4)), (1, mul(gr, 0.75))]); c.fill(); c.set_source_rgba(0, 0, 0, 0.5); c.set_line_width(0.5); rrect(c, L + 2.6, T + 4, R - L - 5.2, 93, 1); c.stroke()
        bar(c, R - 8, T + 8, R - 8, gy - 8, 1.2, (0.70, 0.72, 0.74)); rrect(c, R - 12, T + 48, 8, 7, 1); roundy(c, T + 48, T + 55, (0.50, 0.52, 0.54)); bar(c, R - 8, T + 51.4, R - 15, T + 55, 1.4, (0.74, 0.76, 0.78))   # the lock bar and its handle
        rrect(c, R - 5, T + 60, 5, 4, 0.6); roundy(c, T + 60, T + 64, STEEL); c.set_source_rgb(0.56, 0.58, 0.60); c.set_line_width(0.9); c.arc(R - 2.4, T + 66, 1.9, TAU / 2, TAU); c.stroke(); rrect(c, R - 5.4, T + 66, 6, 5, 0.8); roundy(c, T + 66, T + 71, BRASS)
        for hy in (T + 12, T + 50, gy - 16): rrect(c, L + 0.6, hy, 3, 6, 0.8); roundx(c, L + 0.6, L + 3.6, (0.50, 0.52, 0.52))
        for k in range(6): c.rectangle(L + 8, T + 10 + k * 1.8, 14, 0.8); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()                                          # vent slots
        c.rectangle(L + 7, T + 26, 20, 13); c.set_source_rgb(0.84, 0.70, 0.16); c.fill(); label(c, L + 8.2, T + 31.4, "ARMS", 4.4, (0.06, 0.06, 0.06)); label(c, L + 8.2, T + 36.4, "KEEP LOCKED", 2.2, (0.06, 0.06, 0.06))
        c.set_source_rgba(0.80, 0.80, 0.76, 0.7); c.set_line_width(0.4)                                                                                        # pry marks at the hasp
        for k in range(4): c.move_to(R - 10 + k, T + 58 + k * 0.6); c.rel_line_to(4, -1.6); c.stroke()
    wear(c, rnd, W, H, gy, rust=10, dirt=0.25); scuffs(c, rnd, L, T, R - L, 99, 10)


@both("larder", 88, 110, 44, 106)
def larder(c, rnd, W, H, cx, gy, opened):
    # a kitchen larder cupboard: two doors with zinc mesh panels above, a bread drawer, a cupboard below, painted cream and green
    contact(c, cx, gy, 30); cr = (0.74, 0.70, 0.56); gn = (0.30, 0.42, 0.32); L, R, T = 16, 72, gy - 100
    for fx in (L + 1, R - 5): c.rectangle(fx, gy - 4, 4, 4); roundx(c, fx, fx + 4, mul(cr, 0.7))
    case(c, L, T, R - L, 96, cr, 1.2); poly(c, [(L - 2, T), (R + 2, T), (R + 1, T - 4), (L - 1, T - 4)]); roundy(c, T - 4, T, mul(gn, 1.3))
    c.rectangle(L + 2, gy - 44, R - L - 4, 9); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(L + 2.7, gy - 43.3, R - L - 5.4, 7.6); lin(c, L, gy - 44, R, gy - 35, [(0, mul(cr, 1.15)), (1, mul(cr, 0.75))]); c.fill(); rrect(c, cx - 6, gy - 40.6, 12, 2, 0.8); roundy(c, gy - 40.6, gy - 38.6, gn); label(c, cx - 5, gy - 36.6, "BREAD", 2.4, gn, a=0.8)
    for k in range(2):                                                                                                                                       # the lower cupboard doors, shut in both states
        x = L + 2 + k * ((R - L - 4) / 2.0); w = (R - L - 4) / 2.0 - 0.5; c.rectangle(x, gy - 33, w, 28); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(x + 0.7, gy - 32.3, w - 1.4, 26.6); lin(c, x, gy - 33, x + w, gy - 5, [(0, mul(cr, 1.15)), (1, mul(cr, 0.7))]); c.fill()
        c.rectangle(x + 3.4, gy - 29.6, w - 6.8, 21); c.set_source_rgb(*mul(gn, 0.9)); c.set_line_width(0.6); c.stroke(); ball(c, cx + (-2 if k == 0 else 2), gy - 19, 1.1, (0.10, 0.10, 0.10))
    DT, DB = T + 3, gy - 46
    if opened:
        dark(c, L + 2, DT, R - L - 4, DB - DT, tint=(0.30, 0.28, 0.20))
        for j in range(1, 4): y = DT + j * (DB - DT) / 4.0; c.rectangle(L + 2, y, R - L - 4, 1.2); c.set_source_rgb(*mul(cr, 0.9)); c.fill(); c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(L + 2, y + 1.2, R - L - 4, 1.2); c.fill()   # scrubbed shelves with paper edging; what nobody wanted

        for j in range(4):
            y = DT + (j + 1) * (DB - DT) / 4.0 - (0 if j < 3 else 1)
            c.set_source_rgb(0.88, 0.86, 0.78)
            if j < 3:
                for k in range(13): c.arc(L + 4 + k * 4.1, y + 1.2, 2, 0, TAU / 2); c.fill()
        y1 = DT + (DB - DT) / 4.0; rrect(c, L + 6, y1 - 6, 5, 6, 0.8); roundx(c, L + 6, L + 11, (0.50, 0.34, 0.16), hi=1.6); c.rectangle(L + 6, y1 - 7, 5, 1.2); c.set_source_rgb(0.74, 0.60, 0.24); c.fill()   # an empty jar
        ell(c, L + 20, DB - 1.6, 5, 1.2); c.set_source_rgb(0.86, 0.86, 0.82); c.fill()
        leaf(c, L + 1, DT - 1, 14, DB - DT + 2, cr, -1); leaf(c, R - 1, DT - 1, 14, DB - DT + 2, cr, 1)
        for (x0, s_) in ((L + 1, -1), (R - 1, 1)):                                                                                                             # the mesh in the open doors
            c.set_source_rgba(0.20, 0.22, 0.20, 0.5); c.set_line_width(0.25)
            for k in range(1, 6): c.move_to(x0 + s_ * k * 2.2, DT + 6 + k * 0.4); c.line_to(x0 + s_ * k * 2.2, DB - 6 + k * 0.4); c.stroke()
    else:
        for k in range(2):
            x = L + 2 + k * ((R - L - 4) / 2.0); w = (R - L - 4) / 2.0 - 0.5
            c.rectangle(x, DT, w, DB - DT); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(x + 0.7, DT + 0.7, w - 1.4, DB - DT - 1.4); lin(c, x, DT, x + w, DB, [(0, mul(cr, 1.15)), (1, mul(cr, 0.7))]); c.fill()
            c.rectangle(x + 4, DT + 5, w - 8, DB - DT - 10); lin(c, 0, DT, 0, DB, [(0, (0.14, 0.15, 0.13)), (1, (0.26, 0.27, 0.23))]); c.fill()                       # zinc mesh panels: the dim shapes of the shelves through them
            c.save(); c.rectangle(x + 4, DT + 5, w - 8, DB - DT - 10); c.clip(); c.set_source_rgba(0.70, 0.72, 0.70, 0.4); c.set_line_width(0.22)
            for m in range(26): c.move_to(x + 2 + m * 1.6, DT); c.line_to(x + 2 + m * 1.6 - 20, DB); c.move_to(x - 20 + m * 1.6 + 2, DT); c.line_to(x + m * 1.6 + 2, DB); c.stroke()
            for j in range(1, 4): c.set_source_rgba(0.60, 0.58, 0.46, 0.3); c.rectangle(x, DT + j * (DB - DT) / 4.0, w, 1.2); c.fill()
            c.restore(); c.set_source_rgb(*gn); c.set_line_width(0.7); c.rectangle(x + 4, DT + 5, w - 8, DB - DT - 10); c.stroke()
        for hx in (cx - 2.2, cx + 2.2): ball(c, hx, (DT + DB) / 2, 1.2, (0.10, 0.10, 0.10))
        c.rectangle(cx - 1.6, (DT + DB) / 2 + 4, 3.2, 1.4); c.set_source_rgb(0.30, 0.31, 0.32); c.fill()                                                         # a turn button holding them
    rrect(c, L + 6, T - 13, 12, 9, 1.2); roundx(c, L + 6, L + 18, (0.84, 0.84, 0.80), hi=1.1); label(c, L + 7, T - 7, "FLOUR", 2.4, (0.16, 0.24, 0.44)); rrect(c, L + 22, T - 10.6, 9, 6.6, 1); roundx(c, L + 22, L + 31, (0.84, 0.84, 0.80), hi=1.1)   # enamel tins on top, a colander
    c.arc(R - 14, T - 4.6, 6, TAU / 2, TAU); c.close_path(); lin(c, R - 20, 0, R - 8, 0, [(0, (0.70, 0.72, 0.74)), (1, (0.30, 0.31, 0.33))]); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.30, 0.24, 0.12)); scuffs(c, rnd, L, T, R - L, 96, 14, col=(0.40, 0.36, 0.26), a=0.4)


@both("carboot", 100, 66, 50, 62)
def carboot(c, rnd, W, H, cx, gy, opened):
    # the back half of a saloon car, cut off at the door pillar and sat on blocks: rear window, a wing with its lamp, the bumper, the boot
    contact(c, cx, gy, 46); col = (0.30, 0.36, 0.44); by = gy - 10
    for bx in (18, 22): c.rectangle(bx, gy - 6, 14, 3); lin(c, 0, gy - 6, 0, gy - 3, [(0, (0.50, 0.46, 0.40)), (1, (0.26, 0.24, 0.20))]); c.fill(); c.rectangle(bx - 2, gy - 3, 14, 3); c.fill()   # bricks under the axle, the wheel gone, a drum showing
    ball(c, 26, gy - 13, 5, (0.30, 0.20, 0.14))
    def body():
        c.move_to(4, by); c.line_to(4, by - 22); c.line_to(10, by - 40); c.line_to(40, by - 40); c.curve_to(50, by - 40, 56, by - 30, 62, by - 26); c.line_to(88, by - 24); c.curve_to(94, by - 23, 96, by - 18, 96, by - 12); c.line_to(96, by); c.close_path()
    body(); lin(c, 0, by - 40, 0, by, [(0, mul(col, 1.5)), (0.4, col), (1, mul(col, 0.4))]); c.fill()
    c.save(); body(); c.clip()
    poly(c, [(12, by - 23), (15, by - 37), (39, by - 37), (48, by - 30), (54, by - 25), (12, by - 23)]); lin(c, 12, by - 37, 54, by - 23, [(0, (0.06, 0.08, 0.10)), (1, (0.16, 0.20, 0.22))]); c.fill()   # the side and rear glass, one pane gone to a starred hole
    c.set_source_rgba(0.80, 0.90, 0.92, 0.16); poly(c, [(18, by - 24), (26, by - 37), (30, by - 37), (22, by - 24)]); c.fill(); c.set_source_rgb(*mul(col, 1.2)); c.rectangle(31, by - 38, 1.6, 15); c.fill()
    c.arc(26, by, 12, TAU / 2, TAU); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()                                                                                 # the wheel arch
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(4, by - 12, 92, 0.5); c.fill(); c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(4, by - 21.4, 60, 0.5); c.fill()
    for _ in range(30): c.set_source_rgba(0.40, 0.19, 0.08, 0.3 + rnd.random() * 0.3); c.arc(4 + rnd.random() * 92, by - rnd.random() * 26, 0.6 + rnd.random() * 1.8, 0, TAU); c.fill()
    c.rectangle(4, by - 40, 3, 40); c.set_source_rgb(0.06, 0.06, 0.07); c.fill()                                                                                   # the cut edge
    c.restore()
    rrect(c, 90, by - 20, 6, 9, 1.4); lin(c, 90, 0, 96, 0, [(0, (0.70, 0.16, 0.12)), (1, (0.30, 0.06, 0.05))]); c.fill(); c.rectangle(90, by - 13.4, 6, 2.2); c.set_source_rgb(0.80, 0.56, 0.16); c.fill()   # the tail lamp
    rrect(c, 58, by - 5, 40, 5, 2); roundy(c, by - 5, by, (0.66, 0.68, 0.70), hi=1.5); rrect(c, 70, by - 11, 16, 5.4, 0.6); c.set_source_rgb(0.86, 0.84, 0.70); c.fill(); label(c, 71, by - 6.8, "KVL 41", 3.2, (0.06, 0.06, 0.06))   # bumper and plate
    if opened:
        poly(c, [(60, by - 25), (90, by - 23.4), (90, by - 20), (60, by - 21.6)]); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()                                       # the boot open: the dark of it, the rubber seal, the lid up on its stay with the lining peeling
        c.set_source_rgb(0.08, 0.08, 0.08); c.set_line_width(0.9); poly(c, [(60, by - 25), (90, by - 23.4), (90, by - 20), (60, by - 21.6)]); c.stroke()
        poly(c, [(59, by - 26), (62, by - 26), (82, by - 54), (60, by - 50)]); lin(c, 59, by - 54, 82, by - 26, [(0, mul(col, 1.3)), (1, mul(col, 0.6))]); c.fill()
        poly(c, [(62, by - 26), (82, by - 54), (84, by - 52.6), (64.6, by - 25.6)]); c.set_source_rgb(0.16, 0.15, 0.14); c.fill(); bar(c, 86, by - 23, 78, by - 46, 0.8, STEEL)
        poly(c, [(72, by - 40), (78, by - 46), (79, by - 40), (75, by - 36)]); c.set_source_rgb(0.40, 0.38, 0.34); c.fill()
    else:
        c.set_source_rgba(0, 0, 0, 0.5); c.set_line_width(0.5); c.move_to(60, by - 25.6); c.line_to(90, by - 23.6); c.line_to(90, by - 12); c.stroke()                 # the boot lid's shut line, its handle and lock, a strip of chrome
        rrect(c, 72, by - 17, 8, 2.4, 1); roundy(c, by - 17, by - 14.6, (0.74, 0.76, 0.78)); c.arc(76, by - 12.6, 0.9, 0, TAU); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
        c.set_source_rgba(0.80, 0.80, 0.76, 0.6); c.set_line_width(0.35)
        for k in range(4): c.move_to(70 + k, by - 19 + k * 0.5); c.rel_line_to(4, -1.4); c.stroke()
    wheel(c, 78, gy - 6.4, 6.4, flat=1.2)                                                                                                                          # the spare, leant against it; a jack
    bar(c, 44, gy - 1, 56, gy - 1.4, 1.2, (0.56, 0.14, 0.12)); bar(c, 50, gy - 1.4, 50, gy - 8, 1.0, (0.56, 0.14, 0.12))
    for _ in range(12): gx = 6 + rnd.random() * 40; c.set_source_rgba(0.80, 0.90, 0.92, 0.6); poly(c, [(gx, gy - 0.2), (gx + 1, gy - 1), (gx + 1.7, gy - 0.2)]); c.fill()
    wear(c, rnd, W, H, gy, rust=8, dirt=0.3)
