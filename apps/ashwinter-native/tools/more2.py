# New things to search, each painted in two states on the same canvas: shut, and standing open and bare (the game lays what is
# really in it inside the open one, and leaves it open once it has been emptied). Names: <name> and <name>_open. Sizes and the
# place the contents go are listed for the game in Sources/MoreProps.swift, which has to match. Run through dress.py.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress3 import bar  # noqa: F401
from dress5 import ball, wheel  # noqa: F401
from dress6 import label  # noqa: F401
from dress7 import case, rivets  # noqa: F401
from dress8 import poly  # noqa: F401

WOOD = (0.36, 0.24, 0.14)
STEEL = (0.58, 0.60, 0.62)
BRASS = (0.74, 0.60, 0.24)
IRON = (0.17, 0.18, 0.19)
RED = (0.58, 0.13, 0.11)


def both(name, w, h, ax, ay):
    # register one painter twice: shut, and open
    def reg(fn):
        piece(name, w, h, ax, ay)(lambda c, rnd, W, H, cx, gy: fn(c, rnd, W, H, cx, gy, False))
        piece(name + "_open", w, h, ax, ay)(lambda c, rnd, W, H, cx, gy: fn(c, rnd, W, H, cx, gy, True))
        return fn
    return reg


def dark(c, x, y, w, h, tint=(0.10, 0.08, 0.06)):
    # the inside of something: darkest at the top and back, a little light on its floor
    c.rectangle(x, y, w, h); lin(c, 0, y, 0, y + h, [(0, mul(tint, 0.3)), (0.7, mul(tint, 0.8)), (1, mul(tint, 1.5))]); c.fill()
    lin(c, x, 0, x + w, 0, [(0, (0, 0, 0, 0.5)), (0.25, (0, 0, 0, 0)), (0.8, (0, 0, 0, 0)), (1, (0, 0, 0, 0.4))]); c.rectangle(x, y, w, h); c.fill()


def leaf(c, x, y, w, h, col, side, inner=None):
    # a door swung right open, seen nearly edge on: a narrow slanted panel hinged at x, its inside face showing
    d = w * side; col2 = inner or mul(col, 0.8)
    poly(c, [(x, y), (x + d, y + h * 0.05), (x + d, y + h * 1.03), (x, y + h)]); lin(c, x, 0, x + d, 0, [(0, mul(col2, 0.7)), (1, mul(col2, 1.25))]); c.fill()
    c.set_source_rgba(0, 0, 0, 0.35); c.set_line_width(0.4); poly(c, [(x, y), (x + d, y + h * 0.05), (x + d, y + h * 1.03), (x, y + h)]); c.stroke()
    poly(c, [(x + d, y + h * 0.05), (x + d + side * 1.4, y + h * 0.06), (x + d + side * 1.4, y + h * 1.02), (x + d, y + h * 1.03)]); c.set_source_rgb(*mul(col, 1.3)); c.fill()


@both("medcab", 54, 100, 27, 96)
def medcab(c, rnd, W, H, cx, gy, opened):
    # a white steel medicine cabinet on legs: two glazed doors above with a lock, two drawers below
    contact(c, cx, gy, 22); wh = (0.80, 0.82, 0.80); L, R, T = 9, 45, gy - 90
    for lx in (L + 1, R - 4): c.rectangle(lx, gy - 12, 3, 12); roundx(c, lx, lx + 3, wh, hi=1.1, lo=0.5); c.rectangle(lx - 0.6, gy - 1.4, 4.2, 1.4); c.set_source_rgb(0.10, 0.10, 0.10); c.fill()
    case(c, L, T, R - L, 80, wh, 1.6)
    for j, dy in enumerate((gy - 30, gy - 21)):                                                                                                       # the drawers; the upper one pulled out when it is open
        out = opened and j == 0; oy = 2.4 if out else 0
        c.rectangle(L + 2, dy, R - L - 4, 8); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(L + 2.6 - oy * 0.4, dy + 0.6 + oy, R - L - 5.2 + oy * 0.8, 6.8); lin(c, L, dy, R, dy + 8, [(0, mul(wh, 1.1)), (1, mul(wh, 0.7))]); c.fill()
        rrect(c, cx - 5, dy + 2.6 + oy, 10, 1.6, 0.7); roundy(c, dy + 2.6 + oy, dy + 4.2 + oy, STEEL)
    DT, DB = T + 4, gy - 34
    if opened:
        dark(c, L + 2, DT, R - L - 4, DB - DT, tint=(0.30, 0.32, 0.30))
        for k in range(1, 3): y = DT + k * (DB - DT) / 3.0; c.rectangle(L + 2, y, R - L - 4, 1.0); c.set_source_rgba(0.80, 0.90, 0.92, 0.55); c.fill(); c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(L + 2, y + 1, R - L - 4, 1.2); c.fill()   # glass shelves
        leaf(c, L + 1, DT - 1, 9, DB - DT + 1, wh, -1); leaf(c, R - 1, DT - 1, 9, DB - DT + 1, wh, 1)
        c.set_source_rgba(0.80, 0.90, 0.92, 0.2); poly(c, [(R + 1, DT + 6), (R + 7, DT + 8), (R + 7, DB - 4), (R + 1, DB - 6)]); c.fill()
    else:
        for k in range(2):
            x = L + 2 + k * ((R - L - 4) / 2.0); w = (R - L - 4) / 2.0 - 0.6
            c.rectangle(x, DT, w, DB - DT); c.set_source_rgba(0, 0, 0, 0.45); c.fill(); c.rectangle(x + 1.6, DT + 1.6, w - 3.2, DB - DT - 3.2); lin(c, 0, DT, 0, DB, [(0, (0.10, 0.13, 0.14)), (1, (0.20, 0.24, 0.24))]); c.fill()
            for j in range(1, 3): yy = DT + j * (DB - DT) / 3.0; c.rectangle(x + 1.6, yy, w - 3.2, 0.8); c.set_source_rgba(0.80, 0.90, 0.92, 0.35); c.fill()
            for j in range(3):                                                                                                                         # shapes of bottles behind the glass
                for i in range(3): bx = x + 3 + i * (w - 6) / 3.0; yy = DT + (j + 1) * (DB - DT) / 3.0 - (0 if j < 2 else 1.6); h = 4 + ((i + j + k) % 3) * 1.6; rrect(c, bx, yy - h, 2.6, h, 0.6); c.set_source_rgba(*(((0.50, 0.34, 0.16), (0.70, 0.72, 0.70), (0.24, 0.36, 0.50))[(i + j) % 3] + (0.55,))); c.fill()
            c.set_source_rgba(0.80, 0.90, 0.92, 0.16); poly(c, [(x + 2, DB - 2), (x + w * 0.5, DT + 2), (x + w * 0.74, DT + 2), (x + w * 0.26, DB - 2)]); c.fill()
            c.set_source_rgba(1, 1, 1, 0.35); c.set_line_width(0.4); c.rectangle(x + 1.6, DT + 1.6, w - 3.2, DB - DT - 3.2); c.stroke()
        ball(c, cx, (DT + DB) / 2, 1.4, STEEL); c.rectangle(cx - 0.3, (DT + DB) / 2 - 0.9, 0.6, 1.8); c.set_source_rgb(0.05, 0.05, 0.05); c.fill()
    rrect(c, cx - 5, T - 7, 10, 7, 1); c.set_source_rgb(0.84, 0.84, 0.80); c.fill(); c.rectangle(cx - 1, T - 6, 2, 5); c.rectangle(cx - 2.6, T - 4.4, 5.2, 1.8); c.set_source_rgb(0.20, 0.50, 0.30); c.fill()   # a green cross plate on top
    wear(c, rnd, W, H, gy, rust=7, dirt=0.25); scuffs(c, rnd, L, T, R - L, 80, 8, col=(0.34, 0.34, 0.34))


@both("toolchest", 60, 84, 30, 80)
def toolchest(c, rnd, W, H, cx, gy, opened):
    # a mechanic's roll cabinet: a red top chest with a lifting lid on a cabinet of drawers, castors, a vice-grip left on top
    contact(c, cx, gy, 26); L, R = 8, 52
    for wx_ in (L + 5, R - 5): ball(c, wx_, gy - 2.6, 2.6, (0.08, 0.08, 0.08)); ball(c, wx_, gy - 2.6, 1.0, STEEL)
    case(c, L, gy - 46, R - L, 41, RED, 1.4); bar(c, R + 1.6, gy - 40, R + 1.6, gy - 22, 1.4, STEEL)                                                     # the bottom cabinet and its push handle
    pulls = (0, 2) if opened else ()
    for j in range(4):
        y = gy - 44 + j * 9.6; out = j in pulls; oy = (3.2 if j == 0 else 2.2) if out else 0
        c.rectangle(L + 2, y, R - L - 4, 8.4); c.set_source_rgba(0, 0, 0, 0.6); c.fill()
        if out: dark(c, L + 2.6, y + 0.6, R - L - 5.2, 3.6)
        c.rectangle(L + 2.6 - oy * 0.5, y + 0.6 + oy, R - L - 5.2 + oy, 7.2); lin(c, L, y + oy, R, y + 8 + oy, [(0, mul(RED, 1.5)), (1, mul(RED, 0.75))]); c.fill()
        c.rectangle(L + 5 - oy * 0.5, y + 1.6 + oy, R - L - 10 + oy, 1.4); roundy(c, y + 1.6 + oy, y + 3 + oy, (0.80, 0.82, 0.84))
    TL, TR, TT, TB = L + 2, R - 2, gy - 66, gy - 46
    case(c, TL, TT + 6, TR - TL, TB - TT - 6, RED, 1.2)                                                                                               # the top chest
    for j in range(2): y = TT + 8 + j * 6; c.rectangle(TL + 2, y, TR - TL - 4, 5); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(TL + 2.5, y + 0.5, TR - TL - 5, 4); lin(c, TL, y, TR, y + 5, [(0, mul(RED, 1.45)), (1, mul(RED, 0.8))]); c.fill(); c.rectangle(TL + 5, y + 1.2, TR - TL - 10, 1); c.set_source_rgb(0.80, 0.82, 0.84); c.fill()
    if opened:
        dark(c, TL + 1, TT + 1, TR - TL - 2, 6, tint=(0.20, 0.10, 0.09))                                                                              # the tray under the lid
        poly(c, [(TL, TT + 1), (TR, TT + 1), (TR - 1, TT - 13), (TL + 1, TT - 13)]); lin(c, 0, TT - 13, 0, TT + 1, [(0, mul(RED, 0.55)), (1, mul(RED, 1.0))]); c.fill()   # the lid stood up, its inside showing, a stay each end
        c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.4); c.rectangle(TL + 3, TT - 11, TR - TL - 6, 9); c.stroke(); bar(c, TL + 1.6, TT + 5, TL + 3, TT - 6, 0.6, STEEL); bar(c, TR - 1.6, TT + 5, TR - 3, TT - 6, 0.6, STEEL)
        c.rectangle(TL - 0.6, TT - 14.4, TR - TL + 1.2, 1.8); roundy(c, TT - 14.4, TT - 12.6, mul(RED, 1.4))
    else:
        rrect(c, TL - 0.6, TT, TR - TL + 1.2, 7, 1.4); roundy(c, TT, TT + 7, RED, hi=1.6); rrect(c, cx - 3, TT + 4, 6, 3.4, 0.6); roundy(c, TT + 4, TT + 7.4, STEEL)   # lid down, its catch
        bar(c, cx - 9, TT - 0.8, cx + 6, TT - 1.6, 1.2, (0.74, 0.76, 0.78)); ball(c, cx + 7, TT - 1.8, 1.5, (0.50, 0.52, 0.54))                         # a wrench left on it
    label(c, L + 5, gy - 6.6, "SNAPRITE", 3.2, (0.92, 0.90, 0.84), a=0.75, italic=True)
    ell(c, cx + 6, gy - 0.5, 9, 0.9); c.set_source_rgba(0.02, 0.02, 0.02, 0.5); c.fill()
    wear(c, rnd, W, H, gy, rust=6, dirt=0.25); scuffs(c, rnd, L, gy - 66, R - L, 62, 12, col=(0.90, 0.88, 0.84), a=0.35)


@both("footlocker", 64, 54, 32, 50)
def footlocker(c, rnd, W, H, cx, gy, opened):
    # an army trunk: olive, steel corners, leather handles, two hasps and a padlock; a stencilled name
    contact(c, cx, gy, 30); od = (0.30, 0.34, 0.22); L, R, T = 5, 59, gy - 24
    case(c, L, T, R - L, 24, od, 1.2)
    for bx in (L + 16, R - 18): c.rectangle(bx, T, 2, 24); lin(c, bx, 0, bx + 2, 0, [(0, mul(od, 1.5)), (1, mul(od, 0.7))]); c.fill()                     # wooden battens
    for (x, y) in ((L, T), (R - 5, T), (L, gy - 5), (R - 5, gy - 5)): rrect(c, x, y, 5, 5, 0.8); lin(c, x, y, x + 5, y + 5, [(0, (0.60, 0.62, 0.64)), (1, (0.24, 0.24, 0.26))]); c.fill(); ball(c, x + 2.5, y + 2.5, 0.6, (0.30, 0.30, 0.31))
    c.set_source_rgb(0.30, 0.20, 0.12); c.set_line_width(1.4); c.arc(L + 0.6, gy - 12, 3.4, TAU / 4, TAU * 0.75); c.stroke()                                # a strap handle on the end
    label(c, L + 21, gy - 8, "CPL. HALE", 3.2, (0.86, 0.84, 0.70), a=0.7); label(c, L + 21, gy - 4, "2 PLT", 2.6, (0.86, 0.84, 0.70), a=0.6)
    if opened:
        dark(c, L + 1.6, T - 0.6, R - L - 3.2, 5, tint=(0.20, 0.18, 0.12))                                                                              # looking down into it past the rim
        c.rectangle(L + 1, T - 1.4, R - L - 2, 1.2); c.set_source_rgb(*mul(od, 1.5)); c.fill()
        poly(c, [(L, T - 1), (R, T - 1), (R - 2, T - 24), (L + 2, T - 24)]); lin(c, 0, T - 24, 0, T, [(0, (0.34, 0.30, 0.20)), (1, (0.56, 0.50, 0.34))]); c.fill()   # the lid stood back: a paper lining, a pinned photograph, a webbing stay
        c.set_source_rgba(0.30, 0.26, 0.16, 0.5); c.set_line_width(0.3)
        for k in range(7): c.move_to(L + 6 + k * 7.4, T - 23); c.line_to(L + 5 + k * 7.6, T - 2); c.stroke()
        c.save(); c.translate(R - 20, T - 17); c.rotate(0.08); c.rectangle(0, 0, 9, 7); c.set_source_rgb(0.86, 0.84, 0.76); c.fill(); c.rectangle(0.8, 0.8, 7.4, 5.4); lin(c, 0, 0, 0, 7, [(0, (0.50, 0.50, 0.46)), (1, (0.24, 0.24, 0.22))]); c.fill(); ball(c, 3.4, 3, 1, (0.16, 0.15, 0.14)); ball(c, 5.8, 3.4, 0.9, (0.16, 0.15, 0.14)); c.restore()
        c.set_source_rgb(0.46, 0.40, 0.24); c.set_line_width(0.8); c.move_to(L + 3, T - 2); c.line_to(L + 5, T - 15); c.stroke()
        c.rectangle(L + 1, T - 26, R - L - 2, 2.4); roundy(c, T - 26, T - 23.6, mul(od, 1.3))
        for hx in (L + 12, R - 14): rrect(c, hx, T - 26.6, 4, 3.4, 0.6); roundy(c, T - 26.6, T - 23.2, STEEL)
    else:
        rrect(c, L - 0.8, T - 5, R - L + 1.6, 6.4, 1.2); roundy(c, T - 5, T + 1.4, mul(od, 1.1), hi=1.5); c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(L, T + 1.4, R - L, 0.6); c.fill()
        for hx in (L + 12, R - 14): rrect(c, hx, T - 1, 4, 6, 0.6); roundy(c, T - 1, T + 5, STEEL)
        c.set_source_rgb(0.56, 0.58, 0.60); c.set_line_width(0.9); c.arc(cx, T + 5, 1.8, TAU / 2, TAU); c.stroke(); rrect(c, cx - 2.6, T + 5, 5.2, 4.4, 0.8); roundy(c, T + 5, T + 9.4, BRASS)   # the padlock
        c.set_source_rgba(0.60, 0.58, 0.50, 0.45); c.rectangle(L + 4, T - 5.2, R - L - 8, 0.6); c.fill()                                                   # dust along the lid
    wear(c, rnd, W, H, gy, rust=6, dirt=0.3); scuffs(c, rnd, L, T, R - L, 24, 8)


@both("freezer", 80, 66, 40, 62)
def freezer(c, rnd, W, H, cx, gy, opened):
    # a shop's chest freezer: white, a sliding glass top under a lift-up lid, an ice-cream price card, the compressor grille at one end
    contact(c, cx, gy, 38); wh = (0.80, 0.82, 0.82); L, R, T = 4, 76, gy - 36
    c.rectangle(L + 2, gy - 3, R - L - 4, 3); c.set_source_rgb(0.08, 0.08, 0.09); c.fill()
    case(c, L, T, R - L, 34, wh, 2.4)
    c.rectangle(L, gy - 22, R - L, 6); lin(c, 0, gy - 22, 0, gy - 16, [(0, (0.24, 0.44, 0.66)), (1, (0.12, 0.24, 0.42))]); c.fill(); label(c, L + 6, gy - 17.4, "FROSTY", 4.4, (0.94, 0.96, 0.98), italic=True)
    for k in range(6): c.rectangle(R - 16, gy - 13 + k * 1.6, 12, 0.7); c.set_source_rgb(0.10, 0.10, 0.11); c.fill()
    rrect(c, L + 6, gy - 13, 16, 9, 0.6); c.set_source_rgb(0.92, 0.90, 0.80); c.fill(); label(c, L + 7, gy - 9.4, "ICES 3d", 2.6, (0.62, 0.12, 0.10)); label(c, L + 7, gy - 6, "LOLLIES 1d", 2.2)
    if opened:
        dark(c, L + 2.4, T - 1, R - L - 4.8, 6, tint=(0.34, 0.40, 0.44))                                                                                 # down into the well: wire baskets, frost long gone to a tide line
        c.set_source_rgba(0.70, 0.72, 0.74, 0.7); c.set_line_width(0.35)
        for k in range(12): c.move_to(L + 5 + k * 6, T - 0.4); c.line_to(L + 5 + k * 6, T + 4.4); c.stroke()
        c.rectangle(L + 1.6, T - 2, R - L - 3.2, 1.6); roundy(c, T - 2, T - 0.4, (0.20, 0.20, 0.21), hi=2)
        poly(c, [(L + 1, T - 2), (R - 1, T - 2), (R - 4, T - 24), (L + 4, T - 24)]); lin(c, 0, T - 24, 0, T - 2, [(0, mul(wh, 0.5)), (1, mul(wh, 0.95))]); c.fill()   # the lid up on its stay, the seal round its inside
        c.set_source_rgba(0.10, 0.10, 0.10, 0.6); c.set_line_width(0.9); poly(c, [(L + 4.6, T - 4), (R - 4.6, T - 4), (R - 6.6, T - 22), (L + 6.6, T - 22)]); c.stroke()
        c.rectangle(L + 3, T - 26, R - L - 6, 2.6); roundy(c, T - 26, T - 23.4, wh, hi=1.15); bar(c, R - 6, T - 1, R - 9, T - 16, 0.7, STEEL)
        c.save(); c.set_operator(cairo.OPERATOR_ATOP); c.set_source_rgba(0.30, 0.36, 0.20, 0.35)                                                          # mould where the seal sat
        for _ in range(14): c.arc(L + 6 + rnd.random() * 60, T - 22 + rnd.random() * 18, 0.6 + rnd.random() * 1.2, 0, TAU); c.fill()
        c.restore()
    else:
        rrect(c, L - 1, T - 5, R - L + 2, 6, 1.6); roundy(c, T - 5, T + 1, wh, hi=1.15, lo=0.55); c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(L, T + 1, R - L, 0.6); c.fill()
        rrect(c, cx - 9, T - 2.4, 18, 2.2, 1); roundy(c, T - 2.4, T - 0.2, STEEL)                                                                           # the lid's handle; things left on top
        rrect(c, L + 8, T - 9.4, 9, 4.6, 0.6); c.set_source_rgb(0.56, 0.44, 0.28); c.fill(); c.rectangle(R - 26, T - 6.2, 12, 1.2); c.set_source_rgb(0.86, 0.84, 0.76); c.fill()
    ell(c, cx - 8, gy - 0.5, 20, 1.2); c.set_source_rgba(0.40, 0.42, 0.36, 0.45); c.fill()                                                                  # the stain where it thawed onto the floor
    wear(c, rnd, W, H, gy, rust=8, dirt=0.3); scuffs(c, rnd, L, T, R - L, 34, 8, col=(0.30, 0.30, 0.30))


@both("wardrobe", 90, 116, 45, 112)
def wardrobe(c, rnd, W, H, cx, gy, opened):
    # a double wardrobe with a mirror in one door and a drawer at its foot, a hat box and a suitcase on top
    contact(c, cx, gy, 32); wood = (0.34, 0.20, 0.12); L, R, T = 17, 73, gy - 96
    for fx in (L + 1, R - 6): c.rectangle(fx, gy - 4, 5, 4); roundx(c, fx, fx + 5, mul(wood, 0.8))
    case(c, L, T, R - L, 92, wood, 1.2); poly(c, [(L - 2.4, T), (R + 2.4, T), (R + 1, T - 4.4), (L - 1, T - 4.4)]); roundy(c, T - 4.4, T, mul(wood, 1.5))
    c.rectangle(L + 2, gy - 18, R - L - 4, 12); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(L + 2.7, gy - 17.3, R - L - 5.4, 10.6); lin(c, L, gy - 18, R, gy - 6, [(0, mul(wood, 1.4)), (1, mul(wood, 0.75))]); c.fill()
    for hx in (L + 14, R - 14): ball(c, hx, gy - 12, 1.3, BRASS)
    DT, DB = T + 3, gy - 21
    if opened:
        dark(c, L + 2, DT, R - L - 4, DB - DT, tint=(0.16, 0.10, 0.07))
        bar(c, L + 3, DT + 8, R - 3, DT + 8, 1.1, BRASS)                                                                                                  # the rail and what hangs on it still: bare hangers, one coat
        for k, hx in enumerate((L + 10, L + 18, L + 31, L + 40, L + 47)):
            c.set_source_rgb(0.60, 0.62, 0.64); c.set_line_width(0.4); c.arc(hx, DT + 7, 1.2, TAU * 0.3, TAU * 1.05); c.stroke(); c.move_to(hx, DT + 8.2); c.line_to(hx - 5, DT + 12.4); c.line_to(hx + 5, DT + 12.4); c.close_path(); c.stroke()
        c.move_to(L + 26, DT + 12); c.line_to(L + 37, DT + 12); c.line_to(L + 40, DT + 52); c.line_to(L + 23, DT + 52); c.close_path(); lin(c, L + 23, 0, L + 40, 0, [(0, (0.22, 0.24, 0.30)), (0.4, (0.34, 0.37, 0.44)), (1, (0.10, 0.11, 0.14))]); c.fill()
        c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(L + 31.4, DT + 12, 0.4, 40); c.fill()
        c.rectangle(L + 2, DB - 9, R - L - 4, 1.2); c.set_source_rgb(*mul(wood, 1.3)); c.fill()                                                             # a shelf low down, shoes under it
        for sx in (L + 8, L + 16): rrect(c, sx, DB - 3.4, 6.4, 3.4, 1.2); roundy(c, DB - 3.4, DB, (0.20, 0.13, 0.08), hi=1.8)
        leaf(c, L + 1, DT - 1, 15, DB - DT + 2, wood, -1); leaf(c, R - 1, DT - 1, 15, DB - DT + 2, wood, 1, inner=(0.50, 0.56, 0.58))                         # the doors wide; the mirror is on the inside face of one now turned to us
        c.set_source_rgba(0.86, 0.92, 0.94, 0.28); poly(c, [(R + 3, DT + 6), (R + 12, DT + 9), (R + 12, DB - 4), (R + 3, DB - 7)]); c.fill()
    else:
        for k in range(2):
            x = L + 2 + k * ((R - L - 4) / 2.0); w = (R - L - 4) / 2.0 - 0.5
            c.rectangle(x, DT, w, DB - DT); c.set_source_rgba(0, 0, 0, 0.5); c.fill(); c.rectangle(x + 0.7, DT + 0.7, w - 1.4, DB - DT - 1.4); lin(c, x, DT, x + w, DB, [(0, mul(wood, 1.45)), (1, mul(wood, 0.7))]); c.fill()
            if k == 0:                                                                                                                                    # the mirror: tarnished at the edges, the room's dim shape in it, a crack from one corner
                rrect(c, x + 4, DT + 6, w - 8, DB - DT - 14, 1); lin(c, x, DT, x + w, DB, [(0, (0.50, 0.56, 0.58)), (0.5, (0.30, 0.35, 0.38)), (1, (0.16, 0.19, 0.21))]); c.fill()
                c.set_source_rgba(0.86, 0.92, 0.94, 0.3); poly(c, [(x + 5, DB - 12), (x + w - 9, DT + 7), (x + w - 5.6, DT + 7), (x + 8.4, DB - 9)]); c.fill()
                c.set_source_rgba(0.90, 0.94, 0.95, 0.6); c.set_line_width(0.3); c.move_to(x + 4, DB - 8); c.line_to(x + 9, DB - 18); c.line_to(x + 8, DB - 26); c.line_to(x + 13, DB - 34); c.stroke()
            else: c.rectangle(x + 4, DT + 5, w - 8, DB - DT - 12); c.set_source_rgba(0, 0, 0, 0.3); c.fill(); c.rectangle(x + 4.7, DT + 5.7, w - 9.4, DB - DT - 13.4); lin(c, x, DT, x + w, DB, [(0, mul(wood, 1.3)), (1, mul(wood, 0.62))]); c.fill()
        for hx in (cx - 2.2, cx + 2.2): c.rectangle(hx - 0.6, (DT + DB) / 2 - 4, 1.2, 8); roundx(c, hx - 0.6, hx + 0.6, BRASS, hi=1.7)
    rrect(c, L + 4, T - 15, 26, 10.6, 1.2); lin(c, L + 4, T - 15, L + 30, T - 4.4, [(0, (0.46, 0.34, 0.20)), (1, (0.20, 0.14, 0.08))]); c.fill(); c.rectangle(L + 9, T - 15, 1.6, 10.6); c.rectangle(L + 23, T - 15, 1.6, 10.6); c.set_source_rgb(0.26, 0.18, 0.10); c.fill(); rrect(c, L + 14, T - 17, 6, 2.4, 1); roundy(c, T - 17, T - 14.6, (0.20, 0.14, 0.08))   # the suitcase on top; the hat box
    c.rectangle(R - 20, T - 13, 15, 8.6); roundx(c, R - 20, R - 5, (0.50, 0.30, 0.36), hi=1.5); ell(c, R - 12.5, T - 13, 7.5, 1.6); c.set_source_rgb(0.60, 0.38, 0.44); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25, col=(0.10, 0.06, 0.03)); scuffs(c, rnd, L, T, R - L, 92, 12, col=(0.62, 0.46, 0.32), a=0.4)


@both("strongbox", 64, 74, 32, 70)
def strongbox(c, rnd, W, H, cx, gy, opened):
    # an office safe on a stand: a thick door with a dial and a lever handle, the maker's plate, gold lining
    contact(c, cx, gy, 26); gr = (0.22, 0.28, 0.26); L, R, T = 8, 46, gy - 60
    c.rectangle(L + 1, gy - 14, R - L - 2, 14); lin(c, L, gy - 14, R, gy, [(0, mul(WOOD, 1.3)), (1, mul(WOOD, 0.55))]); c.fill(); c.rectangle(L - 1, gy - 16, R - L + 2, 2.4); roundy(c, gy - 16, gy - 13.6, mul(WOOD, 1.5))
    case(c, L, T, R - L, 44, gr, 1.8); c.set_source_rgb(*BRASS); c.set_line_width(0.5); rrect(c, L + 2.2, T + 2.2, R - L - 4.4, 39.6, 1.2); c.stroke()
    if opened:
        dark(c, L + 5, T + 5, R - L - 10, 34, tint=(0.18, 0.18, 0.16))                                                                                    # the inside: a shelf, a small locked drawer hanging open, a pigeonhole of papers gone
        c.rectangle(L + 5, T + 19, R - L - 10, 1.2); c.set_source_rgb(0.44, 0.46, 0.46); c.fill(); c.rectangle(L + 7, T + 9, 12, 8); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
        c.rectangle(L + 8.4, T + 12.4, 12, 7); lin(c, 0, T + 12, 0, T + 19, [(0, (0.44, 0.46, 0.46)), (1, (0.20, 0.21, 0.21))]); c.fill(); ball(c, L + 14.4, T + 16, 0.8, BRASS)
        c.set_source_rgba(0.30, 0.31, 0.31, 0.9); c.set_line_width(2.6); c.rectangle(L + 4.6, T + 4.6, R - L - 9.2, 34.8); c.stroke()                          # the thickness of the walls, bolt holes down the jamb
        for k in range(3): c.arc(R - 4.4, T + 10 + k * 12, 0.9, 0, TAU); c.set_source_rgb(0.02, 0.02, 0.02); c.fill()
        dx = R - 1                                                                                                                                        # the door swung out to the right: its edge with three bolts, then its inside plate
        poly(c, [(dx, T + 1), (dx + 4.4, T + 2), (dx + 4.4, T + 44.6), (dx, T + 43)]); lin(c, dx, 0, dx + 4.4, 0, [(0, (0.60, 0.62, 0.62)), (1, (0.30, 0.31, 0.31))]); c.fill()
        for k in range(3): c.rectangle(dx + 0.4, T + 8 + k * 12, 3.6, 3); roundy(c, T + 8 + k * 12, T + 11 + k * 12, (0.80, 0.82, 0.84))
        poly(c, [(dx + 4.4, T + 2), (dx + 15, T + 5), (dx + 15, T + 46.6), (dx + 4.4, T + 44.6)]); lin(c, dx + 4, 0, dx + 15, 0, [(0, mul(gr, 0.9)), (1, mul(gr, 1.4))]); c.fill()
        c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.4); poly(c, [(dx + 6, T + 8), (dx + 13.4, T + 10), (dx + 13.4, T + 40), (dx + 6, T + 38.6)]); c.stroke(); bar(c, dx + 9.6, T + 14, dx + 9.6, T + 34, 0.9, (0.74, 0.76, 0.78))
    else:
        rrect(c, L + 3.4, T + 3.4, R - L - 6.8, 37.2, 1); lin(c, L, T, R, T + 44, [(0, mul(gr, 1.5)), (1, mul(gr, 0.75))]); c.fill(); c.set_source_rgba(0, 0, 0, 0.5); c.set_line_width(0.5); rrect(c, L + 3.4, T + 3.4, R - L - 6.8, 37.2, 1); c.stroke()
        ball(c, cx - 5, T + 20, 5, (0.70, 0.72, 0.74)); c.arc(cx - 5, T + 20, 3.6, 0, TAU); c.set_source_rgb(0.08, 0.08, 0.09); c.fill(); c.set_source_rgba(0.9, 0.9, 0.86, 0.8); c.set_line_width(0.25)   # the dial
        for k in range(12): a = k * TAU / 12; c.move_to(cx - 5 + math.cos(a) * 2.6, T + 20 + math.sin(a) * 2.6); c.line_to(cx - 5 + math.cos(a) * 3.4, T + 20 + math.sin(a) * 3.4); c.stroke()
        ball(c, cx - 5, T + 20, 1.3, (0.70, 0.72, 0.74)); ball(c, cx + 6, T + 20, 2, BRASS); bar(c, cx + 6, T + 20, cx + 7, T + 28, 1.4, BRASS)                 # the handle
        for hy in (T + 8, T + 34): rrect(c, L + 1, hy, 3.4, 5, 0.8); roundx(c, L + 1, L + 4.4, (0.50, 0.52, 0.52))
        rrect(c, cx - 9, T + 31, 18, 6, 0.6); c.set_source_rgb(*BRASS); c.fill(); label(c, cx - 8, T + 35, "CHUBLOCK", 2.5, (0.08, 0.07, 0.05))
        c.set_source_rgba(0.80, 0.80, 0.76, 0.7); c.set_line_width(0.35)                                                                                    # scratches round the dial where someone tried a bar
        for k in range(5): c.move_to(cx - 12 + k * 1.4, T + 13 + k); c.rel_line_to(5, -2); c.stroke()
    label(c, L + 6, gy - 5.4, "FIREPROOF", 2.6, BRASS, a=0.7)
    wear(c, rnd, W, H, gy, rust=5, dirt=0.25); scuffs(c, rnd, L, T, R - L, 44, 8)
