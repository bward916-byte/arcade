# Later rounds of room dressing; pieces register themselves with dress.py's table. Run through dress.py.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401


# ---------------------------------------------------------------- round 2: things stacked and heaped

def bag(c, rnd, x, y, w, h, col, tie=None):
    # a filled sack lying flat: slumped, lit along the top, a seam, creases pulled toward the corners
    c.move_to(x, y - h * 0.35); c.curve_to(x + w * 0.05, y - h * 1.05, x + w * 0.95, y - h * 1.05, x + w, y - h * 0.35)
    c.curve_to(x + w * 1.02, y + 0.4, x - w * 0.02, y + 0.4, x, y - h * 0.35); c.close_path()
    lin(c, 0, y - h, 0, y, [(0, mul(col, 1.35)), (0.4, col), (1, mul(col, 0.4))]); c.fill_preserve(); c.save(); c.clip()
    lin(c, x, 0, x + w, 0, [(0, (1, 1, 1, 0.08)), (0.5, (0, 0, 0, 0)), (1, (0, 0, 0, 0.3))]); c.paint()
    for _ in range(int(w * h / 5)):                                                                         # the weave
        v = rnd.random(); c.set_source_rgba(v * 0.5, v * 0.45, v * 0.3, 0.10); c.rectangle(x + rnd.random() * w, y - rnd.random() * h, 0.9, 0.3); c.fill()
    c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.4)
    for sx, ex in ((0.08, 0.3), (0.92, 0.7)):
        c.move_to(x + w * sx, y - h * 0.45); c.curve_to(x + w * (sx + ex) / 2, y - h * 0.55, x + w * ex, y - h * 0.7, x + w * ex, y - h * 0.8); c.stroke()
    c.set_dash([0.9, 0.7]); c.move_to(x + w * 0.12, y - h * 0.32); c.line_to(x + w * 0.88, y - h * 0.32); c.stroke(); c.set_dash([])
    c.restore(); c.new_path()
    if tie is not None:                                                                                     # a tied neck, twine round it
        tx = x + (w + 1.5 if tie > 0 else -1.5)
        c.move_to(tx, y - h * 0.55); c.line_to(tx + tie * 3.5, y - h * 0.8); c.line_to(tx + tie * 3.8, y - h * 0.2); c.line_to(tx, y - h * 0.4); c.close_path(); c.set_source_rgb(*mul(col, 0.8)); c.fill()
        c.set_source_rgb(0.20, 0.15, 0.08); c.rectangle(tx - 0.4, y - h * 0.6, 0.8, h * 0.28); c.fill()


@piece("sacks", 50, 32, 25, 28)
def sacks(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 26)
    hess = (0.52, 0.44, 0.28)
    bag(c, rnd, 2, gy, 23, 11, hess); bag(c, rnd, 24, gy, 24, 12, mul(hess, 0.92))
    bag(c, rnd, 11, gy - 9.5, 26, 12.5, mul(hess, 1.06))
    c.set_source_rgba(0.12, 0.10, 0.08, 0.75); c.select_font_face("Liberation Sans Narrow", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(4.2)
    c.move_to(17, gy - 13.5); c.show_text("FLOUR"); c.new_path(); c.set_source_rgba(0.12, 0.10, 0.08, 0.6); c.rectangle(17, gy - 12.6, 11, 0.5); c.fill()
    for _ in range(14):                                                                                     # what leaked from the split one
        c.set_source_rgba(0.86, 0.84, 0.78, 0.55); c.arc(40 + rnd.random() * 9, gy - 0.4 + rnd.random() * 1.2, 0.3 + rnd.random() * 0.5, 0, TAU); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.4)


@piece("sandbags", 70, 34, 34, 29)
def sandbags(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 36)
    tan = (0.46, 0.42, 0.30)
    for row, (n, off, bw) in enumerate(((4, 1.0, 17.0), (3, 9.5, 17.0), (2, 18.0, 17.0))):                 # laid like bricks, each bag settled into the two under it
        for i in range(n):
            k = 0.88 + rnd.random() * 0.22
            bag(c, rnd, off + i * bw + (rnd.random() - 0.5), gy - row * 7.6, bw - 0.4, 9.2, mul(tan, k))
    c.set_source_rgba(0, 0, 0, 0.35)
    for row in (1, 2): c.rectangle(4 + row * 8, gy - row * 7.6 - 0.2, 62 - row * 17, 0.7); c.fill()
    for _ in range(18): c.set_source_rgba(0.62, 0.56, 0.40, 0.6); c.arc(2 + rnd.random() * 66, gy + rnd.random() * 1.2, 0.3 + rnd.random() * 0.4, 0, TAU); c.fill()   # sand on the floor
    wear(c, rnd, W, H, gy, rust=0, dirt=0.45)


@piece("hay", 68, 39, 33, 34)
def hay(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 35)
    L, T, w, h = 3.0, 5.0, 61.0, gy - 5.0
    rrect(c, L, T, w, h, 2.5); lin(c, 0, T, 0, gy, [(0, (0.78, 0.66, 0.30)), (0.5, (0.62, 0.50, 0.20)), (1, (0.30, 0.23, 0.08))]); c.fill_preserve(); c.save(); c.clip()
    for _ in range(900):                                                                                    # the straws, mostly lying one way, ends showing
        x, y = L + rnd.random() * w, T + rnd.random() * h; ln = 2 + rnd.random() * 6; a = (rnd.random() - 0.5) * 0.5
        v = rnd.random(); c.set_source_rgba(0.50 + v * 0.42, 0.40 + v * 0.36, 0.12 + v * 0.22, 0.55); c.set_line_width(0.25 + rnd.random() * 0.25)
        c.move_to(x, y); c.line_to(x + math.cos(a) * ln, y + math.sin(a) * ln); c.stroke()
    lin(c, L, 0, L + w, 0, [(0, (1, 1, 1, 0.08)), (0.4, (0, 0, 0, 0)), (1, (0, 0, 0, 0.35))]); c.paint()
    for tx in (L + 17, L + 44):                                                                             # two strings pulled tight, the bale swelling either side of each
        lin(c, tx - 4, 0, tx + 4, 0, [(0, (0, 0, 0, 0)), (0.5, (0, 0, 0, 0.32)), (1, (0, 0, 0, 0))]); c.rectangle(tx - 4, T, 8, h); c.fill()
        c.set_source_rgb(0.20, 0.36, 0.56); c.rectangle(tx - 0.4, T, 0.8, h); c.fill(); c.set_source_rgba(1, 1, 1, 0.3); c.rectangle(tx - 0.4, T, 0.3, h); c.fill()
    c.restore(); c.new_path()
    for _ in range(40):                                                                                     # loose straw sticking out and fallen round it
        x = L + rnd.random() * w; top = rnd.random() < 0.5
        c.set_source_rgba(0.74, 0.62, 0.28, 0.9); c.set_line_width(0.3)
        if top: c.move_to(x, T + 0.5); c.line_to(x + (rnd.random() - 0.5) * 4, T - 1 - rnd.random() * 3)
        else: c.move_to(x - 3, gy + rnd.random()); c.line_to(x + 3 + rnd.random() * 3, gy - rnd.random() * 1.5)
        c.stroke()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.35)


def board(c, rnd, x, y, w, h, col, end=True):
    c.rectangle(x, y, w, h); lin(c, 0, y, 0, y + h, [(0, mul(col, 1.3)), (0.2, col), (1, mul(col, 0.5))]); c.fill()
    c.save(); c.rectangle(x, y, w, h); c.clip()
    for _ in range(int(w / 3)):
        gx = x + rnd.random() * w; c.set_source_rgba(0.14, 0.09, 0.05, 0.3); c.set_line_width(0.22); c.move_to(gx, y + rnd.random() * h); c.rel_line_to(4 + rnd.random() * 10, (rnd.random() - 0.5) * 0.5); c.stroke()
    if rnd.random() < 0.5: kx = x + 4 + rnd.random() * (w - 8); ell(c, kx, y + h / 2, 1.0, 0.5); c.set_source_rgba(0.14, 0.09, 0.05, 0.6); c.fill()
    c.restore()
    if end:                                                                                                 # the sawn end, paler, its rings a few arcs
        c.rectangle(x + w - 1.6, y, 1.6, h); c.set_source_rgb(*mul(col, 1.55)); c.fill()


@piece("lumber", 74, 32, 36, 28)
def lumber(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 38)
    pine = (0.56, 0.42, 0.24)
    for bx in (10, 58): c.rectangle(bx, gy - 3, 4, 3); c.set_source_rgb(0.22, 0.16, 0.09); c.fill()         # two bearers keep it off the floor
    y = gy - 3.0
    for row in range(5):                                                                                    # five courses, no two boards the same length or quite square to the stack
        n = 1 if row % 2 else 2; x = 2 + rnd.random() * 3
        hgt = 4.2
        if n == 1: board(c, rnd, x, y - hgt, 66 + rnd.random() * 4, hgt - 0.4, mul(pine, 0.9 + rnd.random() * 0.25))
        else:
            w1 = 30 + rnd.random() * 8; board(c, rnd, x, y - hgt, w1, hgt - 0.4, mul(pine, 0.9 + rnd.random() * 0.25)); board(c, rnd, x + w1 + 0.8, y - hgt, 68 - w1 - rnd.random() * 5, hgt - 0.4, mul(pine, 0.9 + rnd.random() * 0.25))
        c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(2, y - 0.4, 70, 0.4); c.fill()
        y -= hgt
    c.save(); c.translate(40, y - 0.5); c.rotate(-0.07); board(c, rnd, -30, -3.6, 56, 3.4, mul(pine, 1.12)); c.restore()   # one thrown on top askew
    wear(c, rnd, W, H, gy, rust=0, dirt=0.4)


def carton(c, rnd, x, y, w, h, col, tape=True, label=False, open_=False):
    c.rectangle(x, y - h, w, h); lin(c, x, y - h, x + w, y, [(0, mul(col, 1.25)), (0.5, col), (1, mul(col, 0.55))]); c.fill()
    c.save(); c.rectangle(x, y - h, w, h); c.clip()
    for i in range(int(w / 1.1)):                                                                           # the flutes showing through the paper
        c.set_source_rgba(0, 0, 0, 0.035); c.rectangle(x + i * 1.1, y - h, 0.4, h); c.fill()
    if tape:
        c.set_source_rgba(0.80, 0.74, 0.56, 0.75); c.rectangle(x + w * 0.42, y - h, w * 0.16, h); c.fill(); c.set_source_rgba(1, 1, 1, 0.2); c.rectangle(x + w * 0.42, y - h, 0.5, h); c.fill()
    if label:
        c.set_source_rgb(0.86, 0.84, 0.78); c.rectangle(x + w * 0.62, y - h * 0.5, w * 0.28, h * 0.3); c.fill()
        for j in range(3): c.set_source_rgba(0.1, 0.1, 0.1, 0.6); c.rectangle(x + w * 0.65, y - h * 0.44 + j * h * 0.08, w * (0.2 - j * 0.04), 0.35); c.fill()
    c.set_source_rgba(0.10, 0.08, 0.05, 0.7); c.set_line_width(0.35)                                        # this way up
    ax_ = x + w * 0.2; c.move_to(ax_, y - h * 0.2); c.line_to(ax_, y - h * 0.5); c.move_to(ax_ - 1, y - h * 0.4); c.line_to(ax_, y - h * 0.52); c.line_to(ax_ + 1, y - h * 0.4); c.stroke()
    lin(c, 0, y - h * 0.3, 0, y, [(0, (0.2, 0.15, 0.1, 0)), (1, (0.2, 0.15, 0.1, 0.35))]); c.paint()        # damp wicked up from the floor
    c.set_source_rgba(1, 1, 1, 0.16); c.rectangle(x, y - h, w, 0.5); c.fill()
    c.restore()
    if open_:                                                                                               # flaps standing open
        for sx, dx in ((x, -3.2), (x + w, 3.2)):
            c.move_to(sx, y - h); c.line_to(sx + dx, y - h - 4.5); c.line_to(sx + dx + (w * 0.42 if dx < 0 else -w * 0.42), y - h - 5.2); c.line_to(sx + (w * 0.46 if dx < 0 else -w * 0.46), y - h); c.close_path()
            c.set_source_rgb(*mul(col, 0.75 if dx < 0 else 1.1)); c.fill()
        c.rectangle(x + 1, y - h - 0.2, w - 2, 1); c.set_source_rgb(0.06, 0.05, 0.04); c.fill()


@piece("boxes", 51, 47, 25, 43)
def boxes(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 27)
    card = (0.56, 0.44, 0.28)
    carton(c, rnd, 2, gy, 27, 21, card, label=True); carton(c, rnd, 30, gy, 19, 15, mul(card, 0.9))
    carton(c, rnd, 5, gy - 21, 22, 17, mul(card, 1.08), open_=True)
    c.save(); c.translate(31, gy - 15); c.rotate(0.06); carton(c, rnd, 0, 0, 15, 10, mul(card, 0.96), tape=False); c.restore()
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(5, gy - 21.3, 22, 0.7); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.4)


@piece("brickpallet", 76, 51, 28, 44)
def brickpallet(c, rnd, W, H, cx, gy):
    contact(c, 32, gy, 36)
    wood = (0.40, 0.29, 0.17)
    for bx in (2, 26, 50): c.rectangle(bx, gy - 4.4, 6, 3.2); lin(c, 0, gy - 4.4, 0, gy - 1.2, [(0, mul(wood, 0.9)), (1, mul(wood, 0.4))]); c.fill()   # the pallet: blocks between two decks
    board(c, rnd, 1, gy - 1.4, 56, 1.4, mul(wood, 0.8), end=False); board(c, rnd, 0.5, gy - 6.2, 57, 1.8, wood)
    bw, bh = 7.6, 3.5
    top = [9, 9, 9, 8, 7, 7, 5, 4]                                                                          # courses of brick, the top ones taken from
    for row, n in enumerate(top):
        y = gy - 6.2 - (row + 1) * bh; off = (bw / 2 if row % 2 else 0)
        for i in range(n):
            x = 2 + i * bw * 0.78 + off * 0.78
            if x + bw * 0.78 > 57: continue
            k = 0.8 + rnd.random() * 0.4; col = (0.52 * k, 0.24 * k, 0.17 * k)
            c.rectangle(x, y, bw * 0.78 - 0.35, bh - 0.35); lin(c, 0, y, 0, y + bh, [(0, mul(col, 1.25)), (0.3, col), (1, mul(col, 0.6))]); c.fill()
            if rnd.random() < 0.25: c.set_source_rgba(0.85, 0.82, 0.76, 0.35); c.rectangle(x + rnd.random() * 3, y + 0.5, 1.6, 0.8); c.fill()   # old mortar still on some
            if rnd.random() < 0.12: c.set_source_rgba(0.05, 0.04, 0.04, 0.6); c.move_to(x + 4.4, y); c.line_to(x + 5.6, y); c.line_to(x + 5.6, y + 1.2); c.close_path(); c.fill()   # a chipped corner
    lin(c, 0, 0, 58, 0, [(0, (1, 1, 1, 0.05)), (0.5, (0, 0, 0, 0)), (1, (0, 0, 0, 0.28))]); c.set_operator(cairo.OPERATOR_ATOP); c.paint(); c.set_operator(cairo.OPERATOR_OVER)
    for x, y, a in ((62, gy - 1.8, 0.2), (68, gy - 1.6, -0.5), (64.5, gy - 4.6, 0.9)):                      # a few on the floor beside it, one broken
        c.save(); c.translate(x, y); c.rotate(a); c.rectangle(-3, -1.5, 6, 3); lin(c, 0, -1.5, 0, 1.5, [(0, (0.62, 0.30, 0.21)), (1, (0.28, 0.12, 0.08))]); c.fill(); c.restore()
    for _ in range(16): c.set_source_rgba(0.55, 0.28, 0.20, 0.7); c.arc(58 + rnd.random() * 16, gy - 0.3 + rnd.random() * 1.2, 0.3 + rnd.random() * 0.5, 0, TAU); c.fill()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.4)
