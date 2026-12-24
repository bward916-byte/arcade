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


# ---------------------------------------------------------------- round 3: steel and enamel

def panel(c, x, y, w, h, col, inset=0.5):
    # a pressed steel door: its face, a lit top and left edge, a dark right and foot, the gap round it
    c.rectangle(x, y, w, h); c.set_source_rgb(0.04, 0.04, 0.05); c.fill()
    c.rectangle(x + inset, y + inset, w - 2 * inset, h - 2 * inset); lin(c, x, y, x + w, y + h, [(0, mul(col, 1.3)), (0.5, col), (1, mul(col, 0.6))]); c.fill()
    c.set_source_rgba(1, 1, 1, 0.22); c.rectangle(x + inset, y + inset, w - 2 * inset, 0.4); c.fill(); c.rectangle(x + inset, y + inset, 0.4, h - 2 * inset); c.fill()
    c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(x + inset, y + h - inset - 0.5, w - 2 * inset, 0.5); c.fill(); c.rectangle(x + w - inset - 0.5, y + inset, 0.5, h - 2 * inset); c.fill()


@piece("lockers", 61, 88, 31, 84)
def lockers(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 32)
    c.rectangle(1.5, 2, 58, gy - 2); c.set_source_rgb(0.10, 0.10, 0.11); c.fill()
    cols = [(0.30, 0.33, 0.36), (0.42, 0.30, 0.20), (0.22, 0.34, 0.46)]
    for i, col in enumerate(cols):
        x = 2.5 + i * 19; ajar = i == 1
        if ajar:                                                                                            # this one hangs open: the dark inside, a shelf, a coat hook, something left on the floor of it
            c.rectangle(x, 3.5, 18, gy - 6.5); c.set_source_rgb(0.035, 0.035, 0.04); c.fill()
            c.rectangle(x, 16, 18, 0.9); c.set_source_rgb(0.20, 0.20, 0.21); c.fill(); c.set_source_rgb(0.3, 0.3, 0.3); c.arc(x + 9, 19.5, 0.7, 0, TAU); c.fill()
            rrect(c, x + 3, gy - 12, 9, 8.6, 1.5); lin(c, 0, gy - 12, 0, gy - 3, [(0, (0.30, 0.26, 0.18)), (1, (0.12, 0.10, 0.07))]); c.fill()
            c.move_to(x + 18, 3.5); c.line_to(x + 23.5, 5); c.line_to(x + 23.5, gy - 1.5); c.line_to(x + 18, gy - 3); c.close_path(); lin(c, x + 18, 0, x + 24, 0, [(0, mul(col, 0.95)), (1, mul(col, 0.5))]); c.fill()   # its door, edge toward us
            continue
        panel(c, x, 3.5, 18, gy - 6.5, col)
        for k in range(5):                                                                                  # louvres top and bottom
            for yy in (8 + k * 1.9, gy - 16 + k * 1.9):
                c.set_source_rgba(0, 0, 0, 0.45); c.rectangle(x + 4, yy, 10, 0.7); c.fill(); c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(x + 4, yy + 0.7, 10, 0.3); c.fill()
        c.rectangle(x + 5.5, 21, 7, 4); c.set_source_rgb(0.78, 0.76, 0.68); c.fill(); c.set_source_rgba(0.1, 0.1, 0.1, 0.6); c.rectangle(x + 6.5, 22.4, 4 + i, 0.4); c.fill()   # a name card
        c.rectangle(x + 14, 38, 1.8, 7); roundx(c, x + 14, x + 15.8, (0.62, 0.63, 0.64))                    # the handle; a padlock on the last
        if i == 2:
            c.set_source_rgb(0.5, 0.5, 0.5); c.set_line_width(0.6); ell(c, x + 14.9, 47.4, 1.5, 1.8, TAU / 2, TAU); c.stroke(); rrect(c, x + 12.6, 47.2, 4.6, 4, 0.6); lin(c, x + 12.6, 0, x + 17.2, 0, [(0, (0.74, 0.60, 0.22)), (1, (0.36, 0.28, 0.09))]); c.fill()
        if i == 0:                                                                                          # kicked in low down
            g = cairo.RadialGradient(x + 8, gy - 26, 0.5, x + 8, gy - 26, 7); g.add_color_stop_rgba(0, 0, 0, 0, 0.45); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.arc(x + 8, gy - 26, 7, 0, TAU); c.fill()
            c.set_source_rgba(1, 1, 1, 0.14); c.set_line_width(0.5); c.arc(x + 8, gy - 26, 5, 0.4, 2.3); c.stroke()
    c.rectangle(1, 1, 59, 2.4); lin(c, 0, 1, 0, 3.4, [(0, (0.40, 0.41, 0.42)), (1, (0.14, 0.14, 0.15))]); c.fill()
    c.rectangle(1.5, gy - 2.4, 58, 2.4); c.set_source_rgb(0.07, 0.07, 0.08); c.fill()
    wear(c, rnd, W, H, gy, rust=12, dirt=0.4); scuffs(c, rnd, 3, 30, 17, 50, 9); scuffs(c, rnd, 41, 30, 17, 50, 9)


@piece("filing", 39, 68, 16, 64)
def filing(c, rnd, W, H, cx, gy):
    contact(c, 17, gy, 19)
    grey = (0.38, 0.42, 0.40)
    L, w = 2.0, 29.0
    c.rectangle(L, 4, w, gy - 4); roundx(c, L, L + w, mul(grey, 0.8), hi=1.2, lo=0.6)
    for i in range(4):
        y = 5.2 + i * 14.6; out = 7.0 if i == 1 else 0.0
        if out:                                                                                             # the second drawer pulled out: its side running back, the files standing in it
            c.rectangle(L + 1, y, w - 2, 13.6); c.set_source_rgb(0.03, 0.03, 0.04); c.fill()
            c.move_to(L + w - 1, y + 1); c.line_to(L + w - 1 + out, y + 2.4); c.line_to(L + w - 1 + out, y + 14.6); c.line_to(L + w - 1, y + 13.2); c.close_path(); c.set_source_rgb(*mul(grey, 0.5)); c.fill()
            for k in range(8):
                fx = L + 3 + k * 3.1; c.rectangle(fx, y - 2.4 + (k % 3) * 0.6, 2.6, 4); c.set_source_rgb(*[(0.78, 0.70, 0.46), (0.74, 0.72, 0.62), (0.62, 0.66, 0.50)][k % 3]); c.fill()
                c.set_source_rgba(0, 0, 0, 0.25); c.rectangle(fx + 2.3, y - 2.4, 0.3, 4); c.fill()
            panel(c, L + 1 + out * 0.2, y + 1.4, w - 2, 13.6, mul(grey, 1.1))
            hx, hy = L + 1 + out * 0.2, y + 1.4
        else:
            panel(c, L + 1, y, w - 2, 13.6, grey); hx, hy = L + 1, y
        rrect(c, hx + 9.5, hy + 6.8, 8, 2.2, 1); c.set_source_rgb(0.08, 0.08, 0.09); c.fill(); c.rectangle(hx + 9.5, hy + 6.6, 8, 0.9); roundy(c, hy + 6.6, hy + 7.5, (0.66, 0.67, 0.68))   # the pull
        c.rectangle(hx + 9, hy + 2.2, 9, 3); c.set_source_rgb(0.80, 0.78, 0.70); c.fill(); c.set_source_rgba(0.1, 0.1, 0.1, 0.55); c.rectangle(hx + 10, hy + 3.3, 4 + i, 0.4); c.fill()   # the label in its holder
    c.set_source_rgb(0.5, 0.5, 0.5); c.arc(L + w - 3.4, 7.2, 0.8, 0, TAU); c.fill()                         # the lock, top right
    for k, (px, py, a) in enumerate(((25, gy - 0.6, 0.2), (31, gy - 0.4, -0.3), (35, gy - 0.8, 0.9))):      # papers gone to the floor
        c.save(); c.translate(px, py); c.rotate(a); c.rectangle(-3, -0.6, 6, 1.2); c.set_source_rgb(0.78, 0.76, 0.68); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=10, dirt=0.4); scuffs(c, rnd, 3, 10, 27, 50, 12)


@piece("safe", 45, 61, 22.2, 57)
def safe(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 24)
    iron = (0.13, 0.15, 0.18)
    rrect(c, 2, 4, 41, gy - 5.5, 1.6); lin(c, 2, 4, 43, gy, [(0, mul(iron, 1.7)), (0.5, iron), (1, mul(iron, 0.5))]); c.fill()
    for fx in (4, 36): c.rectangle(fx, gy - 2, 5, 2); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()
    panel(c, 5, 7, 35, gy - 12, mul(iron, 1.25), inset=0.7)
    for hy in (13, gy - 15):                                                                                # two hinges down the left
        c.rectangle(3.2, hy, 3, 6); roundx(c, 3.2, 6.2, (0.34, 0.35, 0.37))
    dx, dy = 20.0, 24.0                                                                                     # the dial: a knurled ring, its numbers as ticks, the mark above it
    c.arc(dx, dy, 6.6, 0, TAU); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()
    g = cairo.RadialGradient(dx - 2, dy - 2.5, 0.5, dx, dy, 6); g.add_color_stop_rgb(0, 0.86, 0.87, 0.88); g.add_color_stop_rgb(1, 0.36, 0.37, 0.39); c.arc(dx, dy, 6, 0, TAU); c.set_source(g); c.fill()
    for k in range(40):
        a = k * TAU / 40; r0 = 4.4 if k % 5 == 0 else 5.0; c.set_source_rgba(0.06, 0.06, 0.07, 0.85); c.set_line_width(0.28); c.move_to(dx + math.cos(a) * r0, dy + math.sin(a) * r0); c.line_to(dx + math.cos(a) * 5.7, dy + math.sin(a) * 5.7); c.stroke()
    g = cairo.RadialGradient(dx - 0.8, dy - 1, 0.3, dx, dy, 2.6); g.add_color_stop_rgb(0, 0.60, 0.61, 0.62); g.add_color_stop_rgb(1, 0.16, 0.16, 0.17); c.arc(dx, dy, 2.6, 0, TAU); c.set_source(g); c.fill()
    c.set_source_rgb(0.85, 0.2, 0.15); c.move_to(dx - 0.8, dy - 8.6); c.line_to(dx + 0.8, dy - 8.6); c.line_to(dx, dy - 7.2); c.close_path(); c.fill()
    hx, hy = 31.0, 30.0                                                                                     # the lever handle
    c.arc(hx, hy, 2.2, 0, TAU); c.set_source_rgb(0.50, 0.51, 0.52); c.fill(); c.save(); c.translate(hx, hy); c.rotate(0.5); c.rectangle(-0.9, 0, 1.8, 9); roundx(c, -0.9, 0.9, (0.72, 0.62, 0.26)); c.restore()
    rrect(c, 11, 40, 22, 6, 0.6); lin(c, 0, 40, 0, 46, [(0, (0.66, 0.54, 0.22)), (1, (0.34, 0.26, 0.08))]); c.fill()   # the maker's plate
    for j in range(2): c.set_source_rgba(0.08, 0.06, 0.02, 0.7); c.rectangle(13, 41.6 + j * 1.8, 18 - j * 6, 0.5); c.fill()
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)                                                           # somebody has been at the door edge with a bar: bright gouges
    for _ in range(9):
        c.set_source_rgba(0.75, 0.76, 0.78, 0.7); c.save(); c.translate(37.5 + rnd.random() * 2, 16 + rnd.random() * 22); c.rotate((rnd.random() - 0.5) * 1.2); c.rectangle(-2, 0, 4 + rnd.random() * 2, 0.35); c.fill(); c.restore()
    c.restore()
    wear(c, rnd, W, H, gy, rust=6, dirt=0.4)


@piece("cooler", 28, 95, 13.75, 91)
def cooler(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 14)
    L, R = cx - 10.0, cx + 10.0
    # the bottle, upside down on top: empty but for a finger of green water, light through it
    rrect(c, cx - 8.6, 3, 17.2, 28, 4.2); lin(c, cx - 8.6, 0, cx + 8.6, 0, [(0, (0.42, 0.58, 0.70, 0.55)), (0.3, (0.74, 0.86, 0.94, 0.42)), (0.7, (0.42, 0.58, 0.70, 0.40)), (1, (0.20, 0.32, 0.42, 0.7))]); c.fill()
    for yy in (10, 16, 22): c.set_source_rgba(1, 1, 1, 0.16); c.rectangle(cx - 8.6, yy, 17.2, 0.5); c.fill(); c.set_source_rgba(0, 0, 0, 0.12); c.rectangle(cx - 8.6, yy + 0.5, 17.2, 0.4); c.fill()
    c.rectangle(cx - 8, 26.5, 16, 4); c.set_source_rgba(0.30, 0.44, 0.30, 0.55); c.fill()
    c.set_source_rgba(1, 1, 1, 0.5); c.rectangle(cx - 6.4, 6, 1.1, 18); c.fill()
    c.rectangle(cx - 4, 30.5, 8, 4); roundx(c, cx - 4, cx + 4, (0.44, 0.58, 0.68))
    white = (0.80, 0.80, 0.77)
    rrect(c, L, 33.5, 20, gy - 33.5, 1.6); roundx(c, L, R, white, hi=1.15, lo=0.5)
    c.rectangle(L, 33.5, 20, 2.2); roundx(c, L, R, (0.50, 0.51, 0.52))
    rrect(c, L + 3, 46, 14, 13, 1); c.set_source_rgb(0.16, 0.17, 0.18); c.fill()                            # the recess, two taps, the drip tray
    for tx, col in ((cx - 3.2, (0.22, 0.36, 0.62)), (cx + 3.2, (0.66, 0.18, 0.14))):
        c.rectangle(tx - 1.4, 47.5, 2.8, 3); roundx(c, tx - 1.4, tx + 1.4, col); c.rectangle(tx - 0.6, 50.5, 1.2, 2.4); c.set_source_rgb(0.75, 0.75, 0.74); c.fill()
    c.rectangle(L + 2.4, 58.6, 15.2, 1.6); roundy(c, 58.6, 60.2, (0.50, 0.51, 0.52))
    for k in range(6): c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(L + 4, gy - 14 + k * 1.7, 12, 0.6); c.fill()   # the vent at the foot
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)                                                           # yellowed with age, a tide mark where it leaked
    lin(c, 0, 60, 0, gy, [(0, (0.6, 0.5, 0.2, 0)), (1, (0.6, 0.5, 0.2, 0.22))]); c.paint()
    c.set_source_rgba(0.45, 0.38, 0.22, 0.35); c.move_to(cx - 2, 60.5); c.curve_to(cx - 4, 70, cx + 1, 78, cx - 1, gy); c.line_to(cx + 2, gy); c.curve_to(cx + 3, 76, cx, 70, cx + 1.4, 60.5); c.close_path(); c.fill()
    c.restore()
    wear(c, rnd, W, H, gy, rust=7, dirt=0.4)


@piece("radiator", 56, 40, 27, 35)
def radiator(c, rnd, W, H, cx, gy):
    contact(c, 24, gy, 26)
    iron = (0.70, 0.69, 0.64)
    c.rectangle(44, 9, 2, gy - 9); roundx(c, 44, 46, (0.46, 0.34, 0.22))                                    # the feed pipe up the wall, and the valve
    c.rectangle(41, 12.4, 6, 1.6); roundy(c, 12.4, 14, (0.46, 0.34, 0.22))
    c.rectangle(39.6, 8.4, 3.2, 4.4); roundx(c, 39.6, 42.8, (0.16, 0.16, 0.17)); ell(c, 41.2, 8.2, 2.6, 0.9); c.set_source_rgb(0.26, 0.26, 0.27); c.fill()
    for i in range(8):                                                                                      # eight columns, each a round loop with a waist
        x = 3 + i * 4.7
        rrect(c, x, 6, 4.3, gy - 9, 2.1); roundx(c, x, x + 4.3, iron, hi=1.28, lo=0.42)
        c.set_source_rgba(0, 0, 0, 0.16); rrect(c, x + 1.5, 10, 1.3, gy - 17, 0.6); c.fill()
        c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(x + 4.1, 7, 0.5, gy - 11); c.fill()
    for fx in (3.6, 36.4): c.rectangle(fx, gy - 3.4, 3, 3.4); roundx(c, fx, fx + 3, mul(iron, 0.7))
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)                                                           # paint flaked to black iron and rust along the foot
    for _ in range(10):
        x, y = 3 + rnd.random() * 37, 8 + rnd.random() * (gy - 12)
        c.set_source_rgba(0.14, 0.12, 0.11, 0.7); ell(c, x, y, 0.25 + rnd.random() * 0.45, 0.4 + rnd.random() * 0.9); c.fill()
    lin(c, 0, gy - 12, 0, gy, [(0, (0.4, 0.2, 0.08, 0)), (1, (0.4, 0.2, 0.08, 0.45))]); c.paint()
    c.restore()
    ell(c, 22, gy + 0.3, 9, 0.9); c.set_source_rgba(0.25, 0.16, 0.08, 0.5); c.fill()                        # a brown stain under where it wept
    wear(c, rnd, W, H, gy, rust=6, dirt=0.3)


@piece("extinguisher", 21, 33, 10, 74)
def extinguisher(c, rnd, W, H, cx, gy):
    cx = 10.5
    c.rectangle(cx - 6.5, 9, 13, 1.6); c.set_source_rgb(0.20, 0.20, 0.21); c.fill()                         # the wall bracket and its strap
    g = cairo.RadialGradient(cx + 2, 21, 1, cx + 2, 21, 12); g.add_color_stop_rgba(0, 0, 0, 0, 0.3); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.rectangle(0, 6, W, 27); c.fill()
    rrect(c, cx - 4.6, 9, 9.2, 22, 2.6); roundx(c, cx - 4.6, cx + 4.6, (0.60, 0.11, 0.09), hi=1.5, lo=0.35)
    c.rectangle(cx - 4.6, 15, 9.2, 7.5); roundx(c, cx - 4.6, cx + 4.6, (0.82, 0.80, 0.74), hi=1.1, lo=0.5)   # the instruction band
    for j in range(3): c.set_source_rgba(0.1, 0.1, 0.1, 0.6); c.rectangle(cx - 3, 16.4 + j * 1.8, 6 - j * 1.4, 0.4); c.fill()
    c.rectangle(cx - 5, 24.6, 10, 1.1); roundx(c, cx - 5, cx + 5, (0.22, 0.22, 0.23), hi=1.8)
    c.rectangle(cx - 1.8, 5.6, 3.6, 3.6); roundx(c, cx - 1.8, cx + 1.8, (0.50, 0.51, 0.52))                 # the head: lever, grip, gauge, pin
    c.set_source_rgb(0.12, 0.12, 0.13); c.set_line_width(1.1); c.set_line_cap(cairo.LINE_CAP_ROUND); c.move_to(cx - 1, 5); c.line_to(cx + 5.6, 2.6); c.stroke(); c.move_to(cx - 1, 6.6); c.line_to(cx + 5, 6.2); c.stroke()
    c.arc(cx - 2.6, 7.4, 1.5, 0, TAU); c.set_source_rgb(0.86, 0.86, 0.82); c.fill(); c.set_source_rgb(0.2, 0.6, 0.25); c.arc(cx - 2.6, 7.4, 1.5, 3.6, 4.6); c.line_to(cx - 2.6, 7.4); c.fill()
    c.set_source_rgb(0.80, 0.68, 0.16); c.arc(cx + 1.4, 4.4, 0.9, 0, TAU); c.set_line_width(0.35); c.stroke()
    c.set_source_rgb(0.06, 0.06, 0.06); c.set_line_width(1.2); c.move_to(cx + 1.6, 8.4); c.curve_to(cx + 8.6, 9, cx + 8.6, 20, cx + 6.2, 26); c.stroke()   # the hose down the side, clipped, its horn
    c.save(); c.translate(cx + 6.0, 27.5); c.rotate(0.2); c.rectangle(-1.1, -1.6, 2.2, 4.4); roundx(c, -1.1, 1.1, (0.10, 0.10, 0.11), hi=2.2); c.restore()
    wear(c, rnd, W, H, 33, rust=5, dirt=0.0)


# ---------------------------------------------------------------- round 4: cloth

def drape(c, rnd, x, y, w, h, col, folds, hem=None, sway=1.0):
    # hanging cloth: vertical folds as light ridges and dark valleys, wider toward the foot; hem is a list of y offsets along the bottom
    n = 24
    c.move_to(x, y); c.line_to(x + w, y)
    pts = [(x + w - w * i / n, y + h + (hem(i / n) if hem else 0)) for i in range(n + 1)]
    for p in pts: c.line_to(*p)
    c.close_path(); c.set_source_rgb(*col); c.fill_preserve(); c.save(); c.clip()
    fx = x
    for i in range(folds):
        fw = w / folds * (0.7 + rnd.random() * 0.6); bend = (rnd.random() - 0.5) * 3 * sway
        for dx, col2, a in ((0.0, (1, 1, 1), 0.13), (0.45, (0, 0, 0), 0.30)):
            g = cairo.LinearGradient(fx + fw * dx, 0, fx + fw * (dx + 0.5), 0); g.add_color_stop_rgba(0, col2[0], col2[1], col2[2], 0); g.add_color_stop_rgba(0.5, col2[0], col2[1], col2[2], a); g.add_color_stop_rgba(1, col2[0], col2[1], col2[2], 0)
            c.set_source(g); c.move_to(fx + fw * dx, y); c.line_to(fx + fw * (dx + 0.5), y); c.line_to(fx + fw * (dx + 0.5) + bend + 0.6, y + h + 8); c.line_to(fx + fw * dx + bend - 0.6, y + h + 8); c.close_path(); c.fill()
        fx += fw
    lin(c, 0, y, 0, y + h, [(0, (0, 0, 0, 0.28)), (0.12, (0, 0, 0, 0)), (0.7, (0, 0, 0, 0)), (1, (0, 0, 0, 0.3))]); c.paint()
    for _ in range(int(w * h * 0.5)):                                                                       # the weave
        v = rnd.random(); c.set_source_rgba(v, v, v, 0.035); c.rectangle(x + rnd.random() * w, y + rnd.random() * (h + 6), 0.3, 0.9); c.fill()
    return pts                                                                                              # still clipped: caller adds stains, then restores


@piece("curtain", 72, 109, 36, 1)
def curtain(c, rnd, W, H, cx, gy):
    c.rectangle(1, 1.2, 70, 1.6); roundy(c, 1.2, 2.8, (0.50, 0.51, 0.52))                                   # the rail, the hooks it runs on
    for i in range(12): c.set_source_rgb(0.74, 0.74, 0.72); c.arc(6 + i * 5.2, 3.4, 0.8, 0, TAU); c.set_line_width(0.3); c.stroke()
    def hem(t): return (-11 * math.sin((t - 0.3) / 0.22 * 3.1416) if 0.3 < t < 0.52 else 0) + math.sin(t * 19) * 1.2                                 # torn away along part of the foot
    drape(c, rnd, 4, 4, 52, 96, (0.34, 0.44, 0.46), 9, hem)
    c.set_source_rgba(0.42, 0.14, 0.12, 0.42); ell(c, 28, 68, 5.5, 8); c.fill(); c.set_source_rgba(0.36, 0.11, 0.10, 0.3); ell(c, 29, 80, 2, 9); c.fill()   # an old stain, and where it ran
    lin(c, 0, 80, 0, 104, [(0, (0.2, 0.2, 0.12, 0)), (1, (0.2, 0.2, 0.12, 0.4))]); c.paint()                 # mildew along the bottom
    for k in range(5): c.set_source_rgba(1, 1, 1, 0.10); c.rectangle(4, 18 + k * 17, 52, 0.4); c.fill()     # the stripe woven in
    c.restore(); c.new_path()


@piece("tarp", 64, 87, 32, 4)
def tarp(c, rnd, W, H, cx, gy):
    blue = (0.14, 0.26, 0.42)
    c.set_source_rgb(0.62, 0.56, 0.40); c.set_line_width(0.5)                                               # roped to whatever is above at three eyelets
    for ex in (5, 32, 59): c.move_to(ex, 0); c.line_to(ex + (0.6 if ex != 32 else 0), 5.4); c.stroke()
    def hem(t): return -4 + abs(math.sin(t * 9.4)) * 9                                                       # the foot hangs in points between its tie-downs
    drape(c, rnd, 2, 4.5, 60, 68, blue, 7, hem, sway=1.6)
    for yy in (24, 46):                                                                                     # creases from being folded, paler where the coating has cracked
        c.set_source_rgba(1, 1, 1, 0.16); c.rectangle(2, yy, 60, 0.5); c.fill(); c.set_source_rgba(0, 0, 0, 0.18); c.rectangle(2, yy + 0.5, 60, 0.5); c.fill()
    for _ in range(26): c.set_source_rgba(0.80, 0.84, 0.88, 0.35); c.rectangle(2 + rnd.random() * 60, 6 + rnd.random() * 64, 0.4 + rnd.random() * 1.6, 0.3); c.fill()
    c.set_source_rgba(0.05, 0.05, 0.06, 0.8); c.move_to(40, 52); c.line_to(44, 54); c.line_to(42.4, 62); c.line_to(39.4, 58); c.close_path(); c.fill()   # a rip, the dark behind it
    c.set_source_rgba(0.32, 0.26, 0.16, 0.28); ell(c, 18, 60, 9, 6); c.fill()
    c.restore(); c.new_path()
    for ex in (5, 32, 59):                                                                                  # brass eyelets along the top hem
        c.arc(ex, 6.4, 1.2, 0, TAU); c.set_source_rgb(0.72, 0.60, 0.26); c.fill(); c.arc(ex, 6.4, 0.5, 0, TAU); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()


@piece("coats", 42, 52, 21, 100)
def coats(c, rnd, W, H, cx, gy):
    c.rectangle(1.5, 2, 39, 2.6); lin(c, 0, 2, 0, 4.6, [(0, (0.46, 0.33, 0.19)), (1, (0.22, 0.15, 0.08))]); c.fill()   # a board on the wall with pegs
    c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(2.5, 4.6, 38, 1); c.fill()
    def coat(x, col, w, ln, hood):
        c.set_source_rgb(0.30, 0.30, 0.31); c.rectangle(x - 0.5, 3, 1, 2.6); c.fill()                       # the peg
        c.move_to(x, 5.6); c.curve_to(x - w * 0.5, 6.6, x - w * 0.62, 9.6, x - w * 0.56, 14); c.line_to(x - w * 0.5, 5 + ln); c.line_to(x + w * 0.5, 5 + ln); c.line_to(x + w * 0.56, 14); c.curve_to(x + w * 0.62, 9.6, x + w * 0.5, 6.6, x, 5.6); c.close_path()
        lin(c, x - w * 0.6, 0, x + w * 0.6, 0, [(0, mul(col, 0.8)), (0.3, mul(col, 1.3)), (0.62, col), (1, mul(col, 0.45))]); c.fill_preserve(); c.save(); c.clip()
        c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(x - 0.25, 9, 0.5, ln); c.fill()                        # the front opening, buttons down it
        for k in range(4): c.set_source_rgba(0.75, 0.72, 0.62, 0.8); c.arc(x + 1.3, 13 + k * (ln - 12) / 4, 0.55, 0, TAU); c.fill()
        for sx in (-1, 1):                                                                                  # folds falling from the shoulders, a pocket flap
            c.set_source_rgba(0, 0, 0, 0.22); c.set_line_width(0.5); c.move_to(x + sx * w * 0.34, 9); c.curve_to(x + sx * w * 0.3, 20, x + sx * w * 0.36, 30, x + sx * w * 0.32, 5 + ln); c.stroke()
            c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(x + sx * w * 0.3 - 2.2, 5 + ln * 0.62, 4.4, 0.6); c.fill()
        lin(c, 0, 5 + ln - 7, 0, 5 + ln, [(0, (0.1, 0.08, 0.05, 0)), (1, (0.1, 0.08, 0.05, 0.4))]); c.paint()
        c.restore(); c.new_path()
        if hood:                                                                                            # a hood lying back over the collar
            c.move_to(x - w * 0.34, 8); c.curve_to(x - w * 0.3, 3.4, x + w * 0.3, 3.4, x + w * 0.34, 8); c.curve_to(x + w * 0.2, 11, x - w * 0.2, 11, x - w * 0.34, 8); c.close_path(); lin(c, 0, 4, 0, 11, [(0, mul(col, 1.2)), (1, mul(col, 0.55))]); c.fill()
        else:
            c.move_to(x - 3.6, 6.4); c.line_to(x, 10.4); c.line_to(x + 3.6, 6.4); c.line_to(x + 2.4, 5.6); c.line_to(x, 8); c.line_to(x - 2.4, 5.6); c.close_path(); c.set_source_rgb(*mul(col, 0.6)); c.fill()
    coat(10, (0.24, 0.32, 0.24), 15, 40, True); coat(25, (0.44, 0.24, 0.22), 13.5, 33, False)
    c.set_source_rgb(0.30, 0.30, 0.31); c.rectangle(36, 3, 1, 2.6); c.fill()                                # a scarf on the last peg
    c.move_to(35, 5.4); c.curve_to(34, 16, 35.4, 26, 34.4, 36); c.line_to(37.4, 36); c.curve_to(38.4, 26, 37, 16, 38.2, 5.4); c.close_path(); lin(c, 34, 0, 38.4, 0, [(0, (0.62, 0.52, 0.26)), (1, (0.30, 0.24, 0.10))]); c.fill()
    for k in range(6): c.set_source_rgba(0.36, 0.12, 0.10, 0.6); c.rectangle(34.2, 9 + k * 4.6, 3.8, 1); c.fill()
    for k in range(4): c.set_source_rgb(0.62, 0.52, 0.26); c.rectangle(34.5 + k * 0.8, 36, 0.3, 2.2); c.fill()
    wear(c, rnd, W, H, 52, rust=0, dirt=0.0)


@piece("mattress", 96, 23, 47.5, 19)
def mattress(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 48)
    rrect(c, 2, gy - 9, 92, 9, 2.6); lin(c, 0, gy - 9, 0, gy, [(0, (0.74, 0.71, 0.63)), (0.5, (0.58, 0.55, 0.48)), (1, (0.26, 0.24, 0.20))]); c.fill_preserve(); c.save(); c.clip()
    x = 2.0
    while x < 94:                                                                                           # ticking: blue stripes, and buttons pulling the top into hollows
        c.set_source_rgba(0.30, 0.38, 0.52, 0.45); c.rectangle(x, gy - 9, 0.7, 9); c.fill(); x += 3.4
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(2, gy - 4.6, 92, 0.5); c.fill(); c.set_source_rgba(1, 1, 1, 0.2); c.rectangle(2, gy - 5.1, 92, 0.4); c.fill()   # the piped seam round the side
    for sx, sw, col in ((26, 15, (0.40, 0.30, 0.16)), (58, 10, (0.34, 0.26, 0.14)), (74, 7, (0.42, 0.16, 0.12))):
        ell(c, sx, gy - 6.6, sw, 3.4); c.set_source_rgba(col[0], col[1], col[2], 0.35); c.fill()            # stains, ringed darker at their edges
        ell(c, sx, gy - 6.6, sw, 3.4); c.set_source_rgba(col[0] * 0.7, col[1] * 0.7, col[2] * 0.7, 0.35); c.set_line_width(0.4); c.stroke()
    c.restore(); c.new_path()
    c.set_source_rgba(0.5, 0.5, 0.5, 0.9); c.set_line_width(0.4)                                            # a spring through the end
    for k in range(4): ell(c, 91.5, gy - 8.6 - k * 1.2, 1.5, 0.6); c.stroke()
    # a rolled blanket for a pillow and a blanket thrown back
    rrect(c, 4, gy - 15, 15, 7, 3.4); lin(c, 0, gy - 15, 0, gy - 8, [(0, (0.62, 0.58, 0.48)), (1, (0.26, 0.24, 0.19))]); c.fill()
    c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.4); ell(c, 17.4, gy - 11.5, 1.6, 3); c.stroke(); ell(c, 17.4, gy - 11.5, 0.7, 1.4); c.stroke()
    c.move_to(34, gy - 9); c.curve_to(40, gy - 13.5, 52, gy - 10, 62, gy - 12.6); c.curve_to(72, gy - 14, 84, gy - 11, 92, gy - 9.4); c.line_to(93, gy - 3); c.curve_to(80, gy - 4.4, 60, gy - 2.6, 36, gy - 4); c.close_path()
    lin(c, 0, gy - 14, 0, gy - 2, [(0, (0.32, 0.40, 0.30)), (0.5, (0.22, 0.29, 0.21)), (1, (0.09, 0.13, 0.09))]); c.fill_preserve(); c.save(); c.clip()
    for k in range(6):
        fx = 40 + k * 9; c.set_source_rgba(0, 0, 0, 0.25); c.set_line_width(0.5); c.move_to(fx, gy - 14); c.curve_to(fx + 2, gy - 9, fx - 1, gy - 6, fx + 1.4, gy - 2); c.stroke()
        c.set_source_rgba(1, 1, 1, 0.10); c.move_to(fx - 1.2, gy - 14); c.curve_to(fx + 0.8, gy - 9, fx - 2.2, gy - 6, fx + 0.2, gy - 2); c.stroke()
    c.set_source_rgba(0.75, 0.70, 0.52, 0.5); c.rectangle(34, gy - 6.4, 60, 0.6); c.fill()
    c.restore(); c.new_path()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.4)
