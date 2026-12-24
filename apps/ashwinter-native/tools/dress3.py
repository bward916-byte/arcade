# More rounds of room dressing; pieces register themselves with dress.py's table. Run through dress.py.
import math
import cairocffi as cairo
from __main__ import piece, lin, mul, roundx, roundy, rrect, ell, contact, wear, scuffs, TAU  # noqa: F401
from dress2 import panel, drape  # noqa: F401


def cabinet(c, x, y, w, h, col, r=1.4):
    # an upright steel case: lit down its left third, dark on the right, a kick strip at the foot
    rrect(c, x, y, w, h, r); lin(c, x, 0, x + w, 0, [(0, mul(col, 0.85)), (0.22, mul(col, 1.35)), (0.6, col), (1, mul(col, 0.42))]); c.fill()
    c.rectangle(x, y + h - 3, w, 3); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()
    c.set_source_rgba(1, 1, 1, 0.2); c.rectangle(x + r, y, w - 2 * r, 0.5); c.fill()


def glass(c, rnd, x, y, w, h, crack=None, dark=(0.04, 0.05, 0.06)):
    # a dead window or screen: dark, a slanting sheen, dust in the lower part, optionally starred from a point
    c.rectangle(x, y, w, h); c.set_source_rgb(*dark); c.fill(); c.save(); c.rectangle(x, y, w, h); c.clip()
    c.set_source_rgba(0.6, 0.72, 0.78, 0.12); c.move_to(x + w * 0.1, y + h); c.line_to(x + w * 0.55, y); c.line_to(x + w * 0.75, y); c.line_to(x + w * 0.3, y + h); c.close_path(); c.fill()
    lin(c, 0, y + h * 0.5, 0, y + h, [(0, (0.3, 0.27, 0.2, 0)), (1, (0.3, 0.27, 0.2, 0.3))]); c.paint()
    if crack:
        sx, sy = crack; c.set_source_rgba(0.85, 0.92, 0.94, 0.7); c.set_line_width(0.25)
        for k in range(9):
            a = k * TAU / 9 + rnd.random() * 0.4; ln = (w + h) * (0.2 + rnd.random() * 0.35)
            c.move_to(sx, sy); c.line_to(sx + math.cos(a) * ln * 0.5 + rnd.random() - 0.5, sy + math.sin(a) * ln * 0.5 + rnd.random() - 0.5); c.line_to(sx + math.cos(a) * ln, sy + math.sin(a) * ln); c.stroke()
        for r_ in (1.8, 3.8): c.arc(sx, sy, r_, rnd.random() * 2, 3 + rnd.random() * 2); c.stroke()
        c.arc(sx, sy, 0.8, 0, TAU); c.set_source_rgb(0, 0, 0); c.fill()
    c.restore()
    c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(x, y, w, 0.6); c.fill(); c.rectangle(x, y, 0.6, h); c.fill()


# ---------------------------------------------------------------- round 6: machines

@piece("vending", 44, 95, 22.04, 91)
def vending(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 23)
    cabinet(c, 3, 3, 38, gy - 3, (0.16, 0.22, 0.34))
    c.rectangle(5, 5.5, 34, 8); lin(c, 0, 5.5, 0, 13.5, [(0, (0.60, 0.14, 0.11)), (1, (0.34, 0.07, 0.06))]); c.fill()   # the lit sign, dark now
    c.select_font_face("Liberation Sans Narrow", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(6); c.set_source_rgba(0.92, 0.90, 0.84, 0.85); c.move_to(9.5, 11.7); c.show_text("SNACKS"); c.new_path()
    glass(c, rnd, 5, 15.5, 24, 50, crack=(20, 52), dark=(0.05, 0.06, 0.08))                                 # the window, smashed low down; shelves and spirals behind it, nearly all empty
    for row in range(5):
        y = 23 + row * 9
        c.set_source_rgba(0.5, 0.52, 0.55, 0.55); c.rectangle(5.6, y, 22.8, 0.6); c.fill()
        for col_ in range(4):
            x = 7.2 + col_ * 5.6
            c.set_source_rgba(0.62, 0.64, 0.66, 0.6); c.set_line_width(0.25)
            for k in range(3): ell(c, x + 1.6, y - 1.2 - k * 1.5, 1.7, 0.6); c.stroke()
            if (row * 4 + col_) in (2, 9, 12):                                                              # the few packets nobody could shake loose
                c.rectangle(x, y - 5.6, 3.4, 5); c.set_source_rgb(*[(0.74, 0.58, 0.16), (0.58, 0.16, 0.14), (0.20, 0.44, 0.30)][(row + col_) % 3]); c.fill(); c.set_source_rgba(1, 1, 1, 0.5); c.rectangle(x + 0.6, y - 4.2, 2.2, 0.8); c.fill()
    px = 31.0                                                                                               # the panel: coin slot, keypad, the note reader prised out
    rrect(c, px, 16, 8, 30, 0.6); c.set_source_rgb(0.10, 0.11, 0.13); c.fill()
    c.rectangle(px + 1.2, 18, 5.6, 3.4); c.set_source_rgb(0.04, 0.07, 0.05); c.fill()
    for k in range(12): c.rectangle(px + 1.3 + (k % 3) * 1.9, 23.4 + (k // 3) * 2, 1.4, 1.4); c.set_source_rgb(0.56, 0.57, 0.58); c.fill()
    c.rectangle(px + 2.8, 33, 2.4, 0.7); c.set_source_rgb(0.75, 0.75, 0.74); c.fill()
    c.rectangle(px + 1, 36.5, 6, 6.5); c.set_source_rgb(0.02, 0.02, 0.02); c.fill(); c.set_source_rgb(0.7, 0.45, 0.2); c.set_line_width(0.3); c.move_to(px + 3, 39); c.line_to(px + 6.4, 45.4); c.stroke(); c.set_source_rgb(0.2, 0.3, 0.6); c.move_to(px + 4.4, 39); c.line_to(px + 3, 46); c.stroke()
    rrect(c, 7, 70, 22, 9, 0.8); c.set_source_rgb(0.03, 0.03, 0.04); c.fill(); c.move_to(7, 70); c.line_to(29, 70); c.line_to(28, 73.4); c.line_to(8, 73.4); c.close_path(); lin(c, 0, 70, 0, 73.4, [(0, (0.30, 0.31, 0.33)), (1, (0.12, 0.12, 0.13))]); c.fill()   # the flap of the tray, pushed in
    wear(c, rnd, W, H, gy, rust=12, dirt=0.4); scuffs(c, rnd, 4, 60, 36, 26, 16)
    for _ in range(12): c.set_source_rgba(0.78, 0.88, 0.92, 0.6); c.save(); c.translate(6 + rnd.random() * 30, gy - 0.2 + rnd.random() * 1.6); c.rotate(rnd.random() * 3); c.rectangle(0, 0, 0.6 + rnd.random() * 1.4, 0.4); c.fill(); c.restore()


@piece("atm", 34, 78, 17, 74)
def atm(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 18)
    cabinet(c, 3, 4, 28, gy - 4, (0.30, 0.33, 0.37))
    c.rectangle(3, 4, 28, 7); lin(c, 0, 4, 0, 11, [(0, (0.14, 0.30, 0.50)), (1, (0.07, 0.15, 0.27))]); c.fill()
    c.select_font_face("Liberation Sans Narrow", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(5); c.set_source_rgba(0.92, 0.92, 0.88, 0.85); c.move_to(11.5, 9.4); c.show_text("CASH"); c.new_path()
    c.move_to(5, 14); c.line_to(29, 14); c.line_to(29, 44); c.line_to(5, 44); c.close_path(); c.set_source_rgb(0.12, 0.13, 0.15); c.fill()   # the hooded face
    glass(c, rnd, 8, 16, 14, 11, crack=(17, 20), dark=(0.03, 0.06, 0.07))
    for k in range(4):
        for sx in (6, 23.4): c.rectangle(sx, 17.2 + k * 2.6, 1.4, 1.2); c.set_source_rgb(0.50, 0.51, 0.52); c.fill()
    for k in range(12): c.rectangle(8.6 + (k % 3) * 3.2, 30 + (k // 3) * 3, 2.4, 2.2); lin(c, 0, 30 + (k // 3) * 3, 0, 32.2 + (k // 3) * 3, [(0, (0.72, 0.72, 0.70)), (1, (0.42, 0.42, 0.41))]); c.fill()
    for k, col in enumerate(((0.62, 0.16, 0.12), (0.72, 0.60, 0.16), (0.20, 0.50, 0.26))): c.rectangle(19.6, 30 + k * 3, 3.6, 2.2); c.set_source_rgb(*col); c.fill()
    c.rectangle(24.4, 18, 3.4, 0.9); c.set_source_rgb(0.02, 0.02, 0.02); c.fill(); c.set_source_rgba(0.3, 0.8, 0.4, 0.25); c.rectangle(24.4, 19.4, 3.4, 0.4); c.fill()
    # the cash door below, ripped open: the dark of the safe, a cassette pulled half out, bent metal
    c.rectangle(6, 47, 22, 19); c.set_source_rgb(0.02, 0.02, 0.025); c.fill()
    c.rectangle(8, 54, 15, 6); lin(c, 0, 54, 0, 60, [(0, (0.46, 0.47, 0.49)), (1, (0.20, 0.20, 0.21))]); c.fill(); c.set_source_rgba(0, 0, 0, 0.5); c.rectangle(10, 56.4, 11, 0.8); c.fill()
    c.move_to(28, 47); c.line_to(33.4, 50); c.line_to(32.6, 67); c.line_to(28, 66); c.close_path(); lin(c, 28, 0, 34, 0, [(0, (0.40, 0.43, 0.47)), (1, (0.16, 0.17, 0.19))]); c.fill()
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(12): c.set_source_rgba(0.80, 0.81, 0.83, 0.75); c.save(); c.translate(4.6 + rnd.random() * 2, 47 + rnd.random() * 18); c.rotate((rnd.random() - 0.5) * 1.4); c.rectangle(0, 0, 1.4 + rnd.random() * 2.4, 0.3); c.fill(); c.restore()
    c.restore()
    for k, (px, py, a) in enumerate(((9, gy - 0.4, 0.3), (15, gy - 0.2, -0.2), (24, gy - 0.6, 0.8))):       # a few notes nobody bothered to pick up
        c.save(); c.translate(px, py); c.rotate(a); c.rectangle(-2.2, -0.5, 4.4, 1); c.set_source_rgb(0.50, 0.60, 0.46); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=8, dirt=0.4)


@piece("jukebox", 38, 88, 19, 84)
def jukebox(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 20)
    wood = (0.34, 0.16, 0.10)
    def body(): c.move_to(4, gy); c.line_to(4, 24); c.curve_to(4, 2, 34, 2, 34, 24); c.line_to(34, gy); c.close_path()
    body(); lin(c, 4, 0, 34, 0, [(0, mul(wood, 0.9)), (0.25, mul(wood, 1.5)), (0.6, wood), (1, mul(wood, 0.4))]); c.fill()
    for k, col in enumerate(((0.70, 0.52, 0.14), (0.62, 0.20, 0.12), (0.72, 0.60, 0.20))):                  # the arch of coloured tubes, dead; one cracked through
        d = 2.2 + k * 2.2; c.set_line_width(1.7); c.set_source_rgb(*mul(col, 0.75)); c.move_to(4 + d, 56); c.line_to(4 + d, 24); c.curve_to(4 + d, 2 + d * 1.2, 34 - d, 2 + d * 1.2, 34 - d, 24); c.line_to(34 - d, 56); c.stroke()
        c.set_line_width(0.45); c.set_source_rgba(1, 1, 1, 0.3); c.move_to(3.5 + d, 56); c.line_to(3.5 + d, 24); c.curve_to(3.5 + d, 2 + d * 1.2, 33.5 - d, 2 + d * 1.2, 33.5 - d, 24); c.stroke()
    c.set_source_rgb(0.03, 0.02, 0.02); c.rectangle(29, 30, 3, 2.4); c.fill()
    c.save(); c.move_to(11.4, 40); c.line_to(11.4, 25); c.curve_to(11.4, 13, 26.6, 13, 26.6, 25); c.line_to(26.6, 40); c.close_path(); c.clip()   # the window: the record and arm inside
    c.set_source_rgb(0.05, 0.05, 0.06); c.paint(); ell(c, 19, 31, 6.4, 2.6); c.set_source_rgb(0.02, 0.02, 0.02); c.fill(); ell(c, 19, 31, 2, 0.8); c.set_source_rgb(0.62, 0.20, 0.14); c.fill()
    c.set_source_rgb(0.6, 0.6, 0.6); c.set_line_width(0.5); c.move_to(25, 22); c.line_to(20.6, 30); c.stroke()
    c.set_source_rgba(0.7, 0.8, 0.85, 0.13); c.move_to(12, 40); c.line_to(19, 14); c.line_to(22, 14); c.line_to(15, 40); c.close_path(); c.fill(); c.restore()
    c.rectangle(8, 43, 22, 9); lin(c, 0, 43, 0, 52, [(0, (0.82, 0.78, 0.64)), (1, (0.50, 0.46, 0.34))]); c.fill()   # the title strips, the row of selector keys
    for k in range(10): c.set_source_rgba(0.3, 0.12, 0.1, 0.7); c.rectangle(9 + (k % 2) * 10.6, 44.2 + (k // 2) * 1.6, 8 + (k % 3), 0.5); c.fill()
    for k in range(9): c.rectangle(8.4 + k * 2.4, 53.6, 1.8, 2.2); lin(c, 0, 53.6, 0, 55.8, [(0, (0.90, 0.88, 0.80)), (1, (0.50, 0.48, 0.42))]); c.fill()
    rrect(c, 8, 59, 22, 19, 1.2); c.set_source_rgb(0.07, 0.05, 0.04); c.fill()                              # the speaker grille: slats of brass
    for k in range(7): c.rectangle(9.6 + k * 2.8, 60.4, 1.4, 16.2); roundx(c, 9.6 + k * 2.8, 11 + k * 2.8, (0.62, 0.50, 0.22), hi=1.6)
    c.rectangle(3, gy - 3, 32, 3); c.set_source_rgb(0.06, 0.04, 0.03); c.fill()
    wear(c, rnd, W, H, gy, rust=4, dirt=0.4); scuffs(c, rnd, 4, 56, 30, 26, 10, col=(0.75, 0.62, 0.45))


@piece("washers", 81, 52, 42, 48)
def washers(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 41)
    for i in range(3):
        x = 2.5 + i * 25.6; white = mul((0.78, 0.79, 0.78), 1 - i * 0.05)
        cabinet(c, x, 6, 24.6, gy - 6, white, r=1.0)
        c.rectangle(x, 6, 24.6, 7.4); lin(c, 0, 6, 0, 13.4, [(0, (0.60, 0.62, 0.64)), (1, (0.34, 0.35, 0.37))]); c.fill()   # the control strip: a dial, lamps, the soap drawer
        c.arc(x + 5, 9.7, 2.3, 0, TAU); c.set_source_rgb(0.86, 0.86, 0.84); c.fill(); c.set_source_rgb(0.2, 0.2, 0.2); c.set_line_width(0.4); c.move_to(x + 5, 9.7); c.line_to(x + 5 + math.cos(i * 1.7) * 1.9, 9.7 + math.sin(i * 1.7) * 1.9); c.stroke()
        for k in range(3): c.arc(x + 10.4 + k * 2, 9.7, 0.6, 0, TAU); c.set_source_rgb(0.20, 0.08, 0.07); c.fill()
        c.rectangle(x + 17, 7.6, 6, 4.2); c.set_source_rgb(0.70, 0.71, 0.72); c.fill(); c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(x + 18, 10.6, 4, 0.5); c.fill()
        px, py = x + 12.3, 30.0
        if i == 1:                                                                                          # the middle one open: the drum, a door hanging on its hinge, clothes spilling
            c.arc(px, py, 8.6, 0, TAU); c.set_source_rgb(0.30, 0.31, 0.33); c.fill(); c.arc(px, py, 7.2, 0, TAU); c.set_source_rgb(0.04, 0.04, 0.05); c.fill()
            for k in range(14): a = k * TAU / 14; c.set_source_rgba(0.5, 0.52, 0.55, 0.5); c.arc(px + math.cos(a) * 5, py + math.sin(a) * 5, 0.4, 0, TAU); c.fill()
            c.move_to(px - 5, py + 4); c.curve_to(px - 2, py + 2.4, px + 2, py + 3, px + 4.6, py + 4.6); c.line_to(px + 3.4, py + 9.4); c.curve_to(px + 1, py + 8, px - 2, py + 10.4, px - 4, py + 8.6); c.close_path(); lin(c, 0, py + 2, 0, py + 10, [(0, (0.52, 0.50, 0.44)), (1, (0.26, 0.25, 0.22))]); c.fill()   # a sheet hanging over the lip
            c.move_to(px + 1, py + 5); c.line_to(px + 3.4, py + 5.4); c.line_to(px + 2.6, py + 13); c.line_to(px + 0.4, py + 12.4); c.close_path(); c.set_source_rgb(0.26, 0.34, 0.46); c.fill()   # a sleeve
            for hx, hw, hh, col in ((px - 6, 9, 3.6, (0.44, 0.26, 0.24)), (px + 1, 8, 2.8, (0.30, 0.36, 0.30)), (px - 2, 6, 5, (0.50, 0.48, 0.42))):   # the rest in a heap on the floor
                c.move_to(hx, gy); c.curve_to(hx + hw * 0.1, gy - hh * 1.3, hx + hw * 0.9, gy - hh * 1.3, hx + hw, gy); c.close_path(); lin(c, 0, gy - hh, 0, gy, [(0, mul(col, 1.2)), (1, mul(col, 0.45))]); c.fill()
            ell(c, x + 23.6, py, 2.2, 8.6); lin(c, x + 21, 0, x + 26, 0, [(0, (0.66, 0.68, 0.70)), (1, (0.30, 0.31, 0.33))]); c.fill(); ell(c, x + 23.8, py, 1.2, 6.6); c.set_source_rgba(0.25, 0.32, 0.36, 0.8); c.fill()
        else:                                                                                               # shut: chrome ring, glass bowl with a sheen, grey water still standing in the last
            c.arc(px, py, 8.6, 0, TAU); lin(c, px - 9, py - 9, px + 9, py + 9, [(0, (0.90, 0.91, 0.92)), (1, (0.34, 0.35, 0.37))]); c.fill()
            g = cairo.RadialGradient(px - 2.4, py - 3, 0.6, px, py, 7); g.add_color_stop_rgb(0, 0.26, 0.32, 0.36); g.add_color_stop_rgb(1, 0.04, 0.05, 0.06); c.arc(px, py, 6.8, 0, TAU); c.set_source(g); c.fill()
            if i == 2: c.save(); c.arc(px, py, 6.8, 0, TAU); c.clip(); c.rectangle(px - 7, py + 1.4, 14, 7); c.set_source_rgba(0.34, 0.38, 0.32, 0.75); c.fill(); c.set_source_rgba(1, 1, 1, 0.25); c.rectangle(px - 7, py + 1.4, 14, 0.4); c.fill(); c.restore()
            c.set_source_rgba(1, 1, 1, 0.4); c.set_line_width(0.6); c.arc(px, py, 5.2, 3.5, 4.6); c.stroke()
            c.rectangle(px + 7.6, py - 1.6, 1.8, 3.2); c.set_source_rgb(0.30, 0.31, 0.32); c.fill()
    ell(c, 70, gy + 0.3, 9, 0.9); c.set_source_rgba(0.20, 0.22, 0.20, 0.45); c.fill()
    wear(c, rnd, W, H, gy, rust=14, dirt=0.35)


@piece("fusebox", 33, 77, 13, 94)
def fusebox(c, rnd, W, H, cx, gy):
    g = cairo.RadialGradient(15, 16, 3, 15, 16, 22); g.add_color_stop_rgba(0, 0, 0, 0, 0.3); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.rectangle(0, 0, W, 40); c.fill()
    c.rectangle(11.4, 0, 2, 4); roundx(c, 11.4, 13.4, (0.34, 0.35, 0.36))                                   # conduit in at the top
    rrect(c, 2, 4, 22, 27, 0.8); lin(c, 2, 4, 24, 31, [(0, (0.46, 0.48, 0.50)), (1, (0.20, 0.21, 0.22))]); c.fill()
    c.rectangle(3.4, 5.4, 19.2, 24.2); c.set_source_rgb(0.05, 0.05, 0.06); c.fill()
    for k in range(8):                                                                                      # two rows of breakers, some tripped, one burnt
        x, y = 4.8 + (k % 4) * 4.4, 7.4 + (k // 4) * 11
        c.rectangle(x, y, 3.6, 9); lin(c, 0, y, 0, y + 9, [(0, (0.74, 0.72, 0.64)), (1, (0.46, 0.44, 0.38))]); c.fill()
        up = k in (1, 6); c.rectangle(x + 0.9, y + (1.4 if up else 5), 1.8, 2.6); c.set_source_rgb(0.10, 0.10, 0.10); c.fill()
        if k == 5: g = cairo.RadialGradient(x + 1.8, y + 4, 0.3, x + 1.8, y + 4, 5); g.add_color_stop_rgba(0, 0, 0, 0, 0.85); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.arc(x + 1.8, y + 4, 5, 0, TAU); c.fill()
    c.move_to(24, 4.4); c.line_to(31.4, 6.8); c.line_to(31.4, 33); c.line_to(24, 30.6); c.close_path(); lin(c, 24, 0, 31.4, 0, [(0, (0.40, 0.42, 0.44)), (1, (0.18, 0.19, 0.20))]); c.fill()   # its door swung open
    c.set_source_rgb(0.80, 0.68, 0.14); c.move_to(26.4, 13); c.line_to(29.6, 14); c.line_to(28, 9.6); c.close_path(); c.fill()
    for k, (col, sway) in enumerate((((0.62, 0.16, 0.12), -3.0), ((0.10, 0.10, 0.10), 1.5), ((0.70, 0.58, 0.14), 4.5))):   # cables out of the bottom, hanging to nothing
        c.set_source_rgb(*col); c.set_line_width(0.9); c.set_line_cap(cairo.LINE_CAP_ROUND); x = 8 + k * 4.4
        c.move_to(x, 31); c.curve_to(x, 44, x + sway, 52, x + sway * 1.2, 62 + k * 5); c.stroke()
        c.set_source_rgb(0.72, 0.42, 0.20); c.set_line_width(0.3)
        for a in (-0.4, 0, 0.4): c.move_to(x + sway * 1.2, 62 + k * 5); c.rel_line_to(math.sin(a) * 2.4, 2.6); c.stroke()
    wear(c, rnd, W, 34, 34, rust=6, dirt=0.0)


# ---------------------------------------------------------------- round 7: small things on the floor

@piece("plant", 39, 47, 16, 43)
def plant(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 11)
    for i in range(9):                                                                                      # a house plant nobody watered: brown stems arching over, a few curled leaves still on
        a = -TAU / 4 + (i - 4) * 0.33 + (rnd.random() - 0.5) * 0.2; ln = 11 + rnd.random() * 9; droop = (0.5 + rnd.random() * 0.8) * (1 if a > -TAU / 4 else -1)
        x, y = cx + (rnd.random() - 0.5) * 4, gy - 15.0; pts = [(x, y)]
        for k in range(8):
            a += droop / 8; x += math.cos(a) * ln / 8; y += math.sin(a) * ln / 8; pts.append((x, y))
        c.set_source_rgb(0.34 + rnd.random() * 0.1, 0.27, 0.13); c.set_line_width(0.7); c.set_line_cap(cairo.LINE_CAP_ROUND); c.move_to(*pts[0])
        for p in pts[1:]: c.line_to(*p)
        c.stroke()
        for k in (4, 6, 8):
            if rnd.random() < 0.7:
                px, py = pts[k]; la = rnd.random() * TAU; col = (0.42, 0.34, 0.14) if rnd.random() < 0.7 else (0.28, 0.36, 0.18)
                c.save(); c.translate(px, py); c.rotate(la); c.move_to(0, 0); c.curve_to(1.6, -1.6, 4, -1.2, 5, 0.4); c.curve_to(3.4, 1.0, 1.4, 1.2, 0, 0); c.close_path(); lin(c, 0, -1.4, 0, 1.2, [(0, mul(col, 1.3)), (1, mul(col, 0.6))]); c.fill()
                c.set_source_rgba(0, 0, 0, 0.3); c.set_line_width(0.2); c.move_to(0, 0); c.line_to(4.6, 0.2); c.stroke(); c.restore()
    terra = (0.56, 0.30, 0.18)                                                                              # the pot: a rolled rim, a crack down it, a tide of white salts
    c.move_to(cx - 7.4, gy - 13); c.line_to(cx + 7.4, gy - 13); c.line_to(cx + 5.4, gy); c.line_to(cx - 5.4, gy); c.close_path(); roundx(c, cx - 7.4, cx + 7.4, terra, hi=1.4)
    c.rectangle(cx - 8.2, gy - 15.6, 16.4, 3); roundx(c, cx - 8.2, cx + 8.2, mul(terra, 1.08), hi=1.4)
    ell(c, cx, gy - 15.6, 8.2, 1.2); c.set_source_rgb(0.12, 0.09, 0.06); c.fill()
    c.save(); c.set_operator(cairo.OPERATOR_ATOP); c.set_source_rgba(0.86, 0.84, 0.78, 0.35); c.rectangle(cx - 8, gy - 6, 16, 1.6); c.fill()
    c.set_source_rgba(0.10, 0.05, 0.03, 0.8); c.set_line_width(0.35); c.move_to(cx + 2.6, gy - 12.4); c.line_to(cx + 1.8, gy - 7); c.line_to(cx + 3, gy - 2); c.stroke(); c.restore()
    for _ in range(9):                                                                                      # leaves it has dropped
        c.save(); c.translate(cx + 8 + rnd.random() * 11, gy - 0.3 + rnd.random()); c.rotate(rnd.random() * 0.6 - 0.3); ell(c, 0, 0, 1.6 + rnd.random(), 0.5); c.set_source_rgb(0.40, 0.31, 0.14); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)


def book(c, rnd, x, y, w, h, col, pages_right=True):
    c.rectangle(x, y - h, w, h); lin(c, 0, y - h, 0, y, [(0, mul(col, 1.35)), (0.3, col), (1, mul(col, 0.5))]); c.fill()
    px = x + w - 1.4 if pages_right else x
    c.rectangle(px, y - h + 0.5, 1.4, h - 1); c.set_source_rgb(0.84, 0.80, 0.68); c.fill()                  # the page block, a few leaves standing proud
    for k in range(3): c.set_source_rgba(0.4, 0.36, 0.26, 0.6); c.rectangle(px, y - h + 0.9 + k * (h - 1.4) / 3, 1.4, 0.2); c.fill()
    c.set_source_rgba(0.90, 0.78, 0.40, 0.7); c.rectangle(x + w * 0.2, y - h * 0.62, w * 0.34, 0.35); c.fill()   # gilt on the spine


@piece("bookpile", 57, 33, 24, 29)
def bookpile(c, rnd, W, H, cx, gy):
    contact(c, 26, gy, 28)
    cols = [(0.46, 0.16, 0.14), (0.16, 0.26, 0.40), (0.20, 0.34, 0.22), (0.52, 0.42, 0.20), (0.30, 0.20, 0.30), (0.42, 0.40, 0.36)]
    y = gy
    for i in range(7):                                                                                      # a stack, none square to the next
        w = 22 + rnd.random() * 7; h = 2.6 + rnd.random() * 1.6; x = 8 + (rnd.random() - 0.5) * 5
        c.save(); c.translate(x + w / 2, y); c.rotate((rnd.random() - 0.5) * 0.05); book(c, rnd, -w / 2, 0, w, h, cols[i % len(cols)], i % 3 != 0); c.restore()
        c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(x + 1, y - 0.3, w - 2, 0.4); c.fill(); y -= h
    c.save(); c.translate(19, y); c.rotate(-0.12)                                                           # one left open face down on top
    c.move_to(-9, 0); c.line_to(0, -3.4); c.line_to(9, 0); c.line_to(9, -0.9); c.line_to(0, -4.4); c.line_to(-9, -0.9); c.close_path(); c.set_source_rgb(0.40, 0.14, 0.12); c.fill()
    c.move_to(-8.4, 0); c.line_to(0, -3.2); c.line_to(8.4, 0); c.close_path(); c.set_source_rgb(0.80, 0.76, 0.64); c.fill(); c.restore()
    for k, (bx, a, col) in enumerate(((40, 1.25, cols[1]), (45, 1.1, cols[3]), (50.4, 0.95, cols[0]))):     # three that slid off and lean on each other
        c.save(); c.translate(bx, gy); c.rotate(-a); book(c, rnd, 0, 0, 15, 2.6, col); c.restore()
    for _ in range(5):                                                                                      # loose pages
        c.save(); c.translate(34 + rnd.random() * 18, gy - 0.2 + rnd.random()); c.rotate(rnd.random() - 0.5); c.rectangle(-2.4, -0.4, 4.8, 0.7); c.set_source_rgb(0.80, 0.77, 0.66); c.fill(); c.restore()
    wear(c, rnd, W, H, gy, rust=0, dirt=0.4)


def bottle(c, x, gy, h, col, r=1.9, fill=0.0, label=None, lying=False):
    c.save(); c.translate(x, gy)
    if lying: c.translate(0, -r); c.rotate(TAU / 4)
    def shape(): c.move_to(-r, 0); c.line_to(-r, -h * 0.6); c.curve_to(-r, -h * 0.76, -r * 0.4, -h * 0.74, -r * 0.4, -h * 0.86); c.line_to(-r * 0.4, -h); c.line_to(r * 0.4, -h); c.line_to(r * 0.4, -h * 0.86); c.curve_to(r * 0.4, -h * 0.74, r, -h * 0.76, r, -h * 0.6); c.line_to(r, 0); c.close_path()
    shape(); lin(c, -r, 0, r, 0, [(0, col + (0.75,)), (0.3, mul(col, 1.7) + (0.55,)), (0.65, col + (0.6,)), (1, mul(col, 0.4) + (0.85,))]); c.fill()
    if fill > 0: c.save(); shape(); c.clip(); c.rectangle(-r, -h * 0.6 * fill, 2 * r, h); c.set_source_rgba(col[0] * 0.5, col[1] * 0.5, col[2] * 0.4, 0.6); c.fill(); c.restore()
    if label: c.rectangle(-r, -h * 0.5, 2 * r, h * 0.26); lin(c, -r, 0, r, 0, [(0, mul(label, 0.9)), (0.3, mul(label, 1.2)), (1, mul(label, 0.5))]); c.fill()
    c.set_source_rgba(1, 1, 1, 0.5); c.rectangle(-r * 0.55, -h * 0.58, 0.3, h * 0.5); c.fill()
    c.rectangle(-r * 0.5, -h - 0.5, r, 0.7); c.set_source_rgb(0.60, 0.52, 0.24); c.fill()
    c.restore()


@piece("bottles", 37, 23, 16, 19)
def bottles(c, rnd, W, H, cx, gy):
    contact(c, 18, gy, 18)
    green, brown, clear = (0.16, 0.34, 0.20), (0.36, 0.22, 0.10), (0.56, 0.64, 0.66)
    bottle(c, 5, gy, 15, green, label=(0.80, 0.76, 0.62)); bottle(c, 10.4, gy, 13, brown, fill=0.5); bottle(c, 15.6, gy, 16, clear, r=1.7, fill=0.25, label=(0.62, 0.20, 0.16)); bottle(c, 20.6, gy, 13.4, green)
    bottle(c, 23.6, gy, 12, brown, lying=True)                                                                 # one on its side, what was in it dried on the floor
    ell(c, 30, gy + 0.2, 5, 0.7); c.set_source_rgba(0.24, 0.14, 0.07, 0.5); c.fill()
    for _ in range(7): c.set_source_rgba(0.5, 0.7, 0.55, 0.7); c.save(); c.translate(1 + rnd.random() * 20, gy - 0.3 + rnd.random()); c.rotate(rnd.random() * 3); c.move_to(0, 0); c.line_to(1.6, 0.2); c.line_to(0.6, -1.2); c.close_path(); c.fill(); c.restore()   # a broken one
    wear(c, rnd, W, H, gy, rust=0, dirt=0.3)


@piece("bottlecrates", 45, 52, 23, 48)
def bottlecrates(c, rnd, W, H, cx, gy):
    contact(c, cx, gy, 24)
    def crate(x, y, col, full):
        w, h = 20.0, 13.0
        if full:                                                                                            # necks standing above the rim
            for k in range(5): bottle(c, x + 2.6 + k * 3.7, y - h + 3, 7.5, [(0.36, 0.22, 0.10), (0.16, 0.34, 0.20)][k % 2], r=1.3)
        rrect(c, x, y - h, w, h, 0.8); lin(c, x, y - h, x + w, y, [(0, mul(col, 1.3)), (0.5, col), (1, mul(col, 0.5))]); c.fill()
        for hx in (x + 2.6, x + w - 8):                                                                     # hand holes, the dark and the bottles through them
            rrect(c, hx, y - h + 2.4, 5.4, 2.4, 1.1); c.set_source_rgb(0.03, 0.03, 0.03); c.fill()
        for k in range(1, 5): c.set_source_rgba(0, 0, 0, 0.22); c.rectangle(x + k * w / 5, y - h + 6, 0.5, h - 7); c.fill(); c.set_source_rgba(1, 1, 1, 0.12); c.rectangle(x + k * w / 5 - 0.5, y - h + 6, 0.4, h - 7); c.fill()
        c.set_source_rgba(1, 1, 1, 0.75); c.select_font_face("Liberation Sans Narrow", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(3.6); c.move_to(x + 5.4, y - 2.4); c.show_text("LAGER" if col[0] > 0.4 else "COLA"); c.new_path()
        c.set_source_rgba(1, 1, 1, 0.2); c.rectangle(x + 0.8, y - h, w - 1.6, 0.5); c.fill(); c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(x, y - 0.5, w, 0.5); c.fill()
    red, blue, yellow = (0.56, 0.13, 0.11), (0.13, 0.24, 0.44), (0.66, 0.52, 0.12)
    crate(2, gy, blue, False); crate(23, gy, red, False); crate(4, gy - 13, red, False); crate(24, gy - 13, yellow, False); crate(13, gy - 26, blue, True)
    wear(c, rnd, W, H, gy, rust=0, dirt=0.4); scuffs(c, rnd, 2, 10, 42, 36, 16, col=(0.85, 0.85, 0.82), a=0.45)


@piece("broom", 25, 73, 14, 69)
def broom(c, rnd, W, H, cx, gy):
    contact(c, 12, gy, 10, 0.35)
    c.save(); c.translate(11, gy - 1); c.rotate(0.12)                                                       # leaned on the wall: the handle, worn pale where hands went
    c.rectangle(-0.8, -68, 1.6, 56); lin(c, -0.8, 0, 0.8, 0, [(0, (0.52, 0.38, 0.22)), (0.4, (0.70, 0.54, 0.32)), (1, (0.28, 0.19, 0.10))]); c.fill()
    lin(c, 0, -50, 0, -30, [(0, (0.9, 0.8, 0.6, 0)), (0.5, (0.9, 0.8, 0.6, 0.35)), (1, (0.9, 0.8, 0.6, 0))]); c.rectangle(-0.8, -50, 1.6, 20); c.fill()
    c.rectangle(-5.6, -13.4, 11.2, 3.2); lin(c, 0, -13.4, 0, -10.2, [(0, (0.50, 0.14, 0.12)), (1, (0.24, 0.06, 0.05))]); c.fill()   # the head, stitched; bristles splayed and worn down on one side
    for k in range(3): c.set_source_rgba(0.9, 0.85, 0.7, 0.6); c.rectangle(-5.6, -12.6 + k * 1, 11.2, 0.2); c.fill()
    for i in range(46):
        t = i / 45; x0 = -5.2 + t * 10.4; spread = (t - 0.5) * 5; ln = 10.6 - (1 - t) * 2.4 + rnd.random() * 0.8
        v = rnd.random(); c.set_source_rgb(0.62 + v * 0.2, 0.50 + v * 0.16, 0.22 + v * 0.1); c.set_line_width(0.3); c.move_to(x0, -10.2); c.curve_to(x0 + spread * 0.3, -6, x0 + spread * 0.8, -3, x0 + spread + (rnd.random() - 0.5), -10.2 + ln); c.stroke()
    c.restore()
    for _ in range(14): c.set_source_rgba(0.5, 0.48, 0.42, 0.6); c.arc(3 + rnd.random() * 18, gy + rnd.random() * 1.4, 0.25 + rnd.random() * 0.4, 0, TAU); c.fill()   # what it swept up, left in a line
    wear(c, rnd, W, H, gy, rust=0, dirt=0.25)


@piece("rug", 79, 11, 39, 7)
def rug(c, rnd, W, H, cx, gy):
    # seen nearly edge on: a strip of pattern, a corner kicked over, fringe at both ends
    c.move_to(4, gy); c.line_to(75, gy); c.line_to(72.6, gy - 3); c.line_to(6.4, gy - 3); c.close_path(); lin(c, 0, gy - 3, 0, gy, [(0, (0.50, 0.16, 0.14)), (1, (0.26, 0.07, 0.07))]); c.fill_preserve(); c.save(); c.clip()
    for i in range(24):
        x = 7 + i * 2.8; c.set_source_rgba(0.86, 0.72, 0.36, 0.75); c.move_to(x, gy - 1.5); c.line_to(x + 1, gy - 2.5); c.line_to(x + 2, gy - 1.5); c.line_to(x + 1, gy - 0.5); c.close_path(); c.fill()
    c.set_source_rgba(0.14, 0.18, 0.34, 0.8); c.rectangle(0, gy - 3, W, 0.5); c.fill(); c.rectangle(0, gy - 0.6, W, 0.6); c.fill()
    lin(c, 0, 0, W, 0, [(0, (0, 0, 0, 0.3)), (0.3, (0, 0, 0, 0)), (0.75, (0, 0, 0, 0)), (1, (0, 0, 0, 0.35))]); c.paint()
    c.set_source_rgba(0.12, 0.08, 0.05, 0.4); ell(c, 44, gy - 1.5, 7, 1.4); c.fill()
    c.restore(); c.new_path()
    c.move_to(58, gy - 3); c.curve_to(62, gy - 7.4, 70, gy - 7, 72.6, gy - 3); c.close_path(); lin(c, 0, gy - 7, 0, gy - 3, [(0, (0.46, 0.40, 0.30)), (1, (0.24, 0.20, 0.14))]); c.fill()   # the turned corner shows the backing
    c.set_source_rgba(0, 0, 0, 0.35); c.move_to(58, gy - 3); c.line_to(72.6, gy - 3); c.set_line_width(0.4); c.stroke()
    for ex, d in ((4, -1), (75, 1)):
        for k in range(7): c.set_source_rgb(0.80, 0.74, 0.58); c.set_line_width(0.3); c.move_to(ex - d * 0.4, gy - k * 0.42); c.line_to(ex + d * (2 + rnd.random() * 1.2), gy - k * 0.42 + (rnd.random() - 0.3) * 0.6); c.stroke()
