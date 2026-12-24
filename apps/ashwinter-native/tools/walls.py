# Paints what hangs on the walls so the three of each kind are three different things with depth:
# clocks stopped at different times, framed pictures, first-aid signs, pin boards and chalkboards.
# Same picture sizes as before. Run: python3 walls.py <Art folder>
import math, random, sys
import cairocffi as cairo
from street import new, rrect, TAU


def speck(c, rnd, w, h, n, a=0.05):
    c.save(); c.set_operator(cairo.OPERATOR_ATOP)
    for _ in range(n):
        v = rnd.random(); c.set_source_rgba(v, v, v, a); c.rectangle(rnd.random() * w, rnd.random() * h, 1.2, 1.2); c.fill()
    c.restore()


def clock(rnd, k):
    W = H = 78; s, c = new(W, H); cx = cy = 39.0
    rim = [(0.26, 0.17, 0.10), (0.20, 0.21, 0.23), (0.36, 0.30, 0.16)][k]            # wood, black steel, brass
    g = cairo.RadialGradient(cx + 3, cy + 5, 20, cx + 3, cy + 5, 40); g.add_color_stop_rgba(0, 0, 0, 0, 0.55); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.paint()   # its shadow on the wall
    g = cairo.LinearGradient(8, 6, 66, 70); g.add_color_stop_rgb(0, min(1, rim[0] * 1.9), min(1, rim[1] * 1.9), min(1, rim[2] * 1.9)); g.add_color_stop_rgb(0.5, *rim); g.add_color_stop_rgb(1, rim[0] * 0.4, rim[1] * 0.4, rim[2] * 0.4)
    c.arc(cx, cy, 34, 0, TAU); c.set_source(g); c.fill()
    g = cairo.LinearGradient(8, 6, 66, 70); g.add_color_stop_rgb(0, rim[0] * 0.4, rim[1] * 0.4, rim[2] * 0.4); g.add_color_stop_rgb(1, min(1, rim[0] * 1.6), min(1, rim[1] * 1.6), min(1, rim[2] * 1.6))
    c.arc(cx, cy, 29.5, 0, TAU); c.set_source(g); c.fill()                             # the inner bevel, lit the other way
    face = [(0.80, 0.75, 0.62), (0.78, 0.79, 0.77), (0.72, 0.66, 0.50)][k]
    g = cairo.RadialGradient(cx - 6, cy - 8, 3, cx, cy, 28); g.add_color_stop_rgb(0, min(1, face[0] * 1.12), min(1, face[1] * 1.12), min(1, face[2] * 1.12)); g.add_color_stop_rgb(1, face[0] * 0.72, face[1] * 0.72, face[2] * 0.72)
    c.arc(cx, cy, 27.5, 0, TAU); c.set_source(g); c.fill()
    for i in range(60):                                                                 # minutes and hours
        a = i * TAU / 60; hr = i % 5 == 0
        if k == 2 and not hr: continue
        r0 = 22.5 if hr else 24.5
        c.set_source_rgba(0.10, 0.09, 0.08, 0.9); c.set_line_width(1.7 if hr else 0.6); c.move_to(cx + math.sin(a) * r0, cy - math.cos(a) * r0); c.line_to(cx + math.sin(a) * 26, cy - math.cos(a) * 26); c.stroke()
    hh, mm = [(4, 17), (10, 42), (7, 3)][k]                                            # each stopped when its battery gave out
    for ang, ln, wd in (((hh + mm / 60) * TAU / 12, 13, 2.4), (mm * TAU / 60, 20, 1.5)):
        c.set_source_rgba(0, 0, 0, 0.25); c.set_line_width(wd); c.set_line_cap(cairo.LINE_CAP_ROUND); c.move_to(cx + 1, cy + 1.5); c.line_to(cx + 1 + math.sin(ang) * ln, cy + 1.5 - math.cos(ang) * ln); c.stroke()
        c.set_source_rgb(0.07, 0.07, 0.07); c.move_to(cx - math.sin(ang) * 3, cy + math.cos(ang) * 3); c.line_to(cx + math.sin(ang) * ln, cy - math.cos(ang) * ln); c.stroke()
    if k != 1:
        a = [2.1, 0, 5.0][k]; c.set_source_rgb(0.55, 0.12, 0.10); c.set_line_width(0.7); c.move_to(cx - math.sin(a) * 5, cy + math.cos(a) * 5); c.line_to(cx + math.sin(a) * 23, cy - math.cos(a) * 23); c.stroke()
    c.set_source_rgb(0.12, 0.12, 0.12); c.arc(cx, cy, 2, 0, TAU); c.fill()
    c.save(); c.arc(cx, cy, 27.5, 0, TAU); c.clip()                                    # the glass: a sheen, and on one a crack
    c.set_source_rgba(1, 1, 1, 0.16); c.move_to(14, 44); c.curve_to(14, 22, 30, 12, 46, 12); c.curve_to(30, 18, 20, 28, 14, 44); c.fill()
    if k == 1:
        c.set_source_rgba(1, 1, 1, 0.55); c.set_line_width(0.7); c.move_to(52, 14); c.line_to(44, 30); c.line_to(49, 37); c.line_to(38, 60); c.stroke(); c.move_to(44, 30); c.line_to(30, 26); c.stroke()
    if k == 0:
        g = cairo.LinearGradient(0, 40, 0, 68); g.add_color_stop_rgba(0, 0.3, 0.22, 0.1, 0); g.add_color_stop_rgba(1, 0.3, 0.22, 0.1, 0.35); c.set_source(g); c.paint()   # damp got behind the glass
    c.restore(); speck(c, rnd, W, H, 180)
    return s


def frame(rnd, k):
    W, H = 110, 113; s, c = new(W, H)
    c.set_source_rgba(0.75, 0.75, 0.72, 0.7); c.set_line_width(0.8)                    # the wire up to its nail
    nx = 55 + [0, -3, 2][k]; c.move_to(22, 30); c.line_to(nx, 5); c.line_to(88, 30); c.stroke(); c.set_source_rgb(0.3, 0.3, 0.3); c.arc(nx, 5, 1.6, 0, TAU); c.fill()
    c.translate(55, 66); c.rotate([-0.06, 0.035, 0.11][k]); c.translate(-55, -66)     # none hangs straight any more
    x, y, w, h = 10.0, 26.0, 90.0, 78.0
    c.set_source_rgba(0, 0, 0, 0.45); rrect(c, x + 3, y + 5, w, h, 2); c.fill()
    wood = [(0.30, 0.19, 0.10), (0.12, 0.11, 0.10), (0.44, 0.36, 0.18)][k]
    for i, (dx, sh) in enumerate(((0, 1.35), (2.5, 0.8), (5, 1.15), (7.5, 0.55))):    # the moulding in four steps
        c.rectangle(x + dx, y + dx, w - 2 * dx, h - 2 * dx); c.set_source_rgb(min(1, wood[0] * sh), min(1, wood[1] * sh), min(1, wood[2] * sh)); c.fill()
    px, py, pw, ph = x + 10, y + 10, w - 20, h - 20
    c.save(); c.rectangle(px, py, pw, ph); c.clip()
    if k == 0:                                                                          # hills and a lake at evening
        g = cairo.LinearGradient(0, py, 0, py + ph); g.add_color_stop_rgb(0, 0.30, 0.36, 0.48); g.add_color_stop_rgb(0.5, 0.74, 0.58, 0.44); g.add_color_stop_rgb(1, 0.36, 0.40, 0.44); c.set_source(g); c.paint()
        for hy, col in ((0.52, (0.24, 0.28, 0.36)), (0.62, (0.15, 0.20, 0.22))):
            c.move_to(px, py + ph)
            for i in range(9): c.line_to(px + i * pw / 8, py + ph * hy + math.sin(i * 1.7 + hy * 9) * 6)
            c.line_to(px + pw, py + ph); c.close_path(); c.set_source_rgb(*col); c.fill()
        c.rectangle(px, py + ph * 0.74, pw, ph); c.set_source_rgb(0.28, 0.34, 0.40); c.fill()
        c.set_source_rgba(0.95, 0.78, 0.55, 0.5); c.rectangle(px + 30, py + ph * 0.76, 14, 1.2); c.fill(); c.rectangle(px + 33, py + ph * 0.82, 9, 1); c.fill()
    elif k == 1:                                                                        # a photograph: four people on a step, faded
        c.set_source_rgb(0.62, 0.58, 0.50); c.paint(); c.rectangle(px, py + ph * 0.68, pw, ph); c.set_source_rgb(0.42, 0.39, 0.34); c.fill()
        c.rectangle(px + 8, py + 4, 34, ph * 0.7); c.set_source_rgb(0.50, 0.47, 0.41); c.fill()
        for fx, fh, tone in ((20, 30, 0.22), (33, 34, 0.30), (46, 28, 0.26), (57, 19, 0.34)):
            c.set_source_rgb(tone, tone * 0.95, tone * 0.9); c.rectangle(px + fx - 5, py + ph - 8 - fh + 9, 10, fh - 9); c.fill()
            c.set_source_rgb(0.66, 0.58, 0.50); c.arc(px + fx, py + ph - 8 - fh + 5, 4.2, 0, TAU); c.fill()
        g = cairo.RadialGradient(px + pw / 2, py + ph / 2, 10, px + pw / 2, py + ph / 2, 52); g.add_color_stop_rgba(0, 1, 0.95, 0.8, 0.12); g.add_color_stop_rgba(1, 0.2, 0.15, 0.1, 0.4); c.set_source(g); c.paint()
    else:                                                                               # a ship under sail, a print
        c.set_source_rgb(0.70, 0.68, 0.58); c.paint(); c.rectangle(px, py + ph * 0.7, pw, ph); c.set_source_rgb(0.30, 0.40, 0.44); c.fill()
        for i in range(6): c.set_source_rgba(0.85, 0.88, 0.86, 0.4); c.rectangle(px + rnd.random() * pw, py + ph * (0.74 + rnd.random() * 0.2), 8, 0.9); c.fill()
        c.set_source_rgb(0.16, 0.12, 0.09); c.move_to(px + 14, py + ph * 0.66); c.line_to(px + 56, py + ph * 0.66); c.line_to(px + 50, py + ph * 0.76); c.line_to(px + 20, py + ph * 0.76); c.close_path(); c.fill()
        for mx in (26, 40): c.rectangle(px + mx, py + 8, 1.2, ph * 0.58); c.fill()
        c.set_source_rgb(0.90, 0.87, 0.78)
        for mx, sy in ((26, 10), (26, 24), (40, 12), (40, 27)): c.move_to(px + mx - 9, py + sy + 12); c.curve_to(px + mx - 4, py + sy + 8, px + mx + 6, py + sy + 8, px + mx + 11, py + sy + 12); c.line_to(px + mx + 9, py + sy); c.line_to(px + mx - 7, py + sy); c.close_path(); c.fill()
    c.set_source_rgba(1, 1, 1, 0.13); c.move_to(px + 6, py + ph); c.line_to(px + 30, py); c.line_to(px + 44, py); c.line_to(px + 20, py + ph); c.close_path(); c.fill()   # the glass
    if k == 2:
        c.set_source_rgba(1, 1, 1, 0.6); c.set_line_width(0.7); c.move_to(px + pw, py + 6); c.line_to(px + 40, py + 30); c.line_to(px + 46, py + ph); c.stroke(); c.move_to(px + 40, py + 30); c.line_to(px, py + 22); c.stroke()
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(px, py, pw, 3); c.fill(); c.rectangle(px, py, 2.5, ph); c.fill()   # the rebate's shade on the picture
    c.restore(); speck(c, rnd, W, H, 260)
    return s


def cross(rnd, k):
    W = H = 108; s, c = new(W, H)
    c.translate(54, 54); c.rotate([0, -0.05, 0.03][k]); c.translate(-54, -54)
    c.set_source_rgba(0, 0, 0, 0.4); rrect(c, 11, 13, 90, 90, 7); c.fill()
    g = cairo.LinearGradient(8, 8, 100, 100); g.add_color_stop_rgb(0, 0.90, 0.89, 0.85); g.add_color_stop_rgb(1, 0.60, 0.59, 0.56)
    rrect(c, 8, 8, 90, 90, 7); c.set_source(g); c.fill()                               # a pressed enamel plate
    rrect(c, 12, 12, 82, 82, 4.5); c.set_source_rgba(0, 0, 0, 0.14); c.set_line_width(1.2); c.stroke(); rrect(c, 13, 13, 82, 82, 4.5); c.set_source_rgba(1, 1, 1, 0.35); c.set_line_width(0.8); c.stroke()
    red = [(0.64, 0.10, 0.09), (0.56, 0.12, 0.10), (0.60, 0.09, 0.08)][k]
    c.rectangle(42, 24, 22, 58); c.rectangle(24, 42, 58, 22); c.set_source_rgb(*red); c.fill()
    c.set_source_rgba(1, 1, 1, 0.18); c.rectangle(42, 24, 22, 2); c.fill(); c.rectangle(24, 42, 18, 2); c.fill(); c.rectangle(64, 42, 18, 2); c.fill()
    for sx, sy in ((16, 16), (90, 16), (16, 90), (90, 90)):                            # four screws, rust weeping from each
        g = cairo.LinearGradient(0, sy, 0, sy + 16 + k * 5); g.add_color_stop_rgba(0, 0.40, 0.20, 0.08, 0.6); g.add_color_stop_rgba(1, 0.40, 0.20, 0.08, 0); c.set_source(g); c.rectangle(sx - 1.5, sy, 3, 16 + k * 5); c.fill()
        c.set_source_rgb(0.36, 0.35, 0.33); c.arc(sx, sy, 2.2, 0, TAU); c.fill(); c.set_source_rgb(0.12, 0.12, 0.12); c.set_line_width(0.7); c.move_to(sx - 1.4, sy - 1); c.line_to(sx + 1.4, sy + 1); c.stroke()
    c.save(); rrect(c, 8, 8, 90, 90, 7); c.clip()
    for _ in range([2, 5, 9][k]):                                                     # enamel chipped to black iron, worse on each
        x, y = 8 + rnd.random() * 90, 8 + rnd.random() * 90
        c.set_source_rgb(0.10, 0.09, 0.09); c.save(); c.translate(x, y); c.rotate(rnd.random() * 3); c.scale(1 + rnd.random() * 0.8, 1); c.arc(0, 0, 0.8 + rnd.random() * 1.5, 0, TAU); c.restore(); c.fill()
        c.set_source_rgba(0.42, 0.22, 0.09, 0.35); c.arc(x + 0.5, y + 1.5, 1.5 + rnd.random() * 1.5, 0, TAU); c.fill()
    c.set_source_rgba(1, 1, 1, 0.12); c.move_to(8, 70); c.line_to(52, 8); c.line_to(70, 8); c.line_to(8, 96); c.close_path(); c.fill()
    c.restore(); speck(c, rnd, W, H, 260)
    return s


def board(rnd, k):
    W, H = 216, 138; s, c = new(W, H)
    c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(7, 9, 206, 126); c.fill()
    c.rectangle(3, 3, 208, 130); g = cairo.LinearGradient(0, 3, 0, 133); g.add_color_stop_rgb(0, 0.42, 0.28, 0.15); g.add_color_stop_rgb(1, 0.20, 0.13, 0.07); c.set_source(g); c.fill()
    c.rectangle(11, 11, 192, 114); c.set_source_rgb(0.52, 0.38, 0.22); c.fill()        # cork: a field of flecks
    c.save(); c.rectangle(11, 11, 192, 114); c.clip()
    for _ in range(900):
        v = rnd.random(); c.set_source_rgba(0.30 + v * 0.4, 0.20 + v * 0.3, 0.10 + v * 0.2, 0.5); c.arc(11 + rnd.random() * 192, 11 + rnd.random() * 114, 0.5 + rnd.random() * 1.1, 0, TAU); c.fill()
    c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(11, 11, 192, 4); c.fill(); c.rectangle(11, 11, 4, 114); c.fill()
    papers = [(0.86, 0.83, 0.74), (0.80, 0.80, 0.70), (0.84, 0.76, 0.56), (0.70, 0.78, 0.80), (0.84, 0.70, 0.70)]
    n = [7, 5, 9][k]
    for i in range(n):
        w, h = 26 + rnd.random() * 22, 24 + rnd.random() * 26
        x, y = 18 + rnd.random() * (176 - w), 16 + rnd.random() * (100 - h); a = (rnd.random() - 0.5) * 0.35
        col = papers[rnd.randrange(len(papers))]
        c.save(); c.translate(x + w / 2, y); c.rotate(a)
        c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(-w / 2 + 2, 2.5, w, h); c.fill()
        c.rectangle(-w / 2, 0, w, h); c.set_source_rgb(*col); c.fill()
        kind = rnd.randrange(4)
        if kind == 0:                                                                   # a photograph of someone missing
            c.rectangle(-w / 2 + 3, 3, w - 6, h * 0.6); c.set_source_rgb(0.34, 0.32, 0.30); c.fill(); c.set_source_rgb(0.62, 0.54, 0.46); c.arc(0, 3 + h * 0.26, h * 0.13, 0, TAU); c.fill(); c.set_source_rgb(0.2, 0.2, 0.22); c.rectangle(-h * 0.16, 3 + h * 0.4, h * 0.32, h * 0.2); c.fill()
            for j in range(2): c.set_source_rgba(0.15, 0.13, 0.12, 0.7); c.rectangle(-w / 2 + 4, 6 + h * 0.62 + j * 4, w - 8 - j * 8, 1.3); c.fill()
        elif kind == 1:                                                                 # tear-off strips along the foot, some taken
            for j in range(int((h - 16) / 4)): c.set_source_rgba(0.15, 0.13, 0.12, 0.6); c.rectangle(-w / 2 + 3, 4 + j * 4, (w - 6) * (0.6 + rnd.random() * 0.4), 1.2); c.fill()
            for j in range(int(w / 5)):
                if rnd.random() < 0.4: c.set_source_rgb(0.52, 0.38, 0.22); c.rectangle(-w / 2 + j * 5, h - 9, 4.4, 9); c.fill()
                else: c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(-w / 2 + j * 5 + 4.4, h - 9, 0.6, 9); c.fill()
        elif kind == 2:                                                                 # a hand-drawn map with a cross on it
            c.set_source_rgba(0.2, 0.25, 0.4, 0.7); c.set_line_width(0.9); c.move_to(-w / 2 + 3, h * 0.3); c.curve_to(-w / 6, h * 0.1, w / 6, h * 0.6, w / 2 - 3, h * 0.4); c.stroke(); c.move_to(-w / 4, 3); c.line_to(-w / 8, h - 3); c.stroke()
            c.set_source_rgb(0.7, 0.1, 0.1); c.set_line_width(1.3); c.move_to(w / 6 - 3, h * 0.6 - 3); c.line_to(w / 6 + 3, h * 0.6 + 3); c.move_to(w / 6 + 3, h * 0.6 - 3); c.line_to(w / 6 - 3, h * 0.6 + 3); c.stroke()
        else:
            for j in range(int((h - 8) / 4.5)): c.set_source_rgba(0.15, 0.13, 0.12, 0.6); c.rectangle(-w / 2 + 3, 5 + j * 4.5, (w - 6) * (0.4 + rnd.random() * 0.6), 1.2); c.fill()
        if rnd.random() < 0.5:                                                          # a corner curled up
            c.set_source_rgb(col[0] * 0.7, col[1] * 0.7, col[2] * 0.7); c.move_to(w / 2, h); c.line_to(w / 2 - 7, h); c.line_to(w / 2, h - 7); c.close_path(); c.fill()
        pc = [(0.75, 0.12, 0.10), (0.15, 0.35, 0.65), (0.85, 0.70, 0.15), (0.2, 0.55, 0.25)][rnd.randrange(4)]
        c.set_source_rgba(0, 0, 0, 0.4); c.arc(1.2, 4.5, 2.4, 0, TAU); c.fill(); c.set_source_rgb(*pc); c.arc(0, 3.2, 2.4, 0, TAU); c.fill(); c.set_source_rgba(1, 1, 1, 0.5); c.arc(-0.8, 2.4, 0.8, 0, TAU); c.fill()
        c.restore()
    c.restore(); speck(c, rnd, W, H, 500, 0.04)
    return s


def chalk(rnd, k):
    W, H = 384, 183; s, c = new(W, H)
    c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(8, 10, 372, 170); c.fill()
    c.rectangle(3, 3, 376, 172); g = cairo.LinearGradient(0, 3, 0, 175); g.add_color_stop_rgb(0, 0.44, 0.29, 0.15); g.add_color_stop_rgb(1, 0.22, 0.14, 0.07); c.set_source(g); c.fill()
    slate = [(0.09, 0.15, 0.12), (0.10, 0.11, 0.12), (0.08, 0.14, 0.13)][k]
    c.rectangle(13, 13, 356, 146); c.set_source_rgb(*slate); c.fill()
    c.save(); c.rectangle(13, 13, 356, 146); c.clip()
    for _ in range(46):                                                                 # the grey of old wiping, in sweeps
        x, y = 13 + rnd.random() * 356, 13 + rnd.random() * 146
        c.set_source_rgba(0.8, 0.84, 0.8, 0.028); c.set_line_width(12 + rnd.random() * 18); c.set_line_cap(cairo.LINE_CAP_ROUND); c.move_to(x, y); c.rel_curve_to(30, -8, 60, 10, 90 + rnd.random() * 60, (rnd.random() - 0.5) * 30); c.stroke()
    def write(txt, x, y, size, a=0.82, font="Comic Relief"):
        c.select_font_face(font, cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL); c.set_font_size(size)
        c.save(); c.translate(x, y); c.rotate((rnd.random() - 0.5) * 0.05); c.set_source_rgba(0.90, 0.92, 0.88, a); c.move_to(0, 0); c.show_text(txt); c.restore()
    def tally(x, y, n):
        for i in range(n):
            gx = x + (i // 5) * 30
            c.set_source_rgba(0.90, 0.92, 0.88, 0.8); c.set_line_width(1.8); c.set_line_cap(cairo.LINE_CAP_ROUND)
            if i % 5 == 4: c.move_to(gx - 3, y + 16); c.line_to(gx + 21, y + 2)
            else: c.move_to(gx + (i % 5) * 5.5, y + rnd.random() * 2); c.line_to(gx + (i % 5) * 5.5 + rnd.random() - 0.5, y + 18)
            c.stroke()
    if k == 0:                                                                          # a class left half way through a lesson; days counted under it since
        write("Tuesday", 26, 42, 20); write("7 x 8 = 56", 30, 76, 22); write("9 x 6 = 54", 30, 104, 22); write("homework p. 41", 200, 44, 16, 0.6)
        tally(204, 96, 23); write("days", 204, 142, 15, 0.7)
    elif k == 1:                                                                        # a board used for messages
        write("WATER AT THE SCHOOL", 26, 46, 21); write("boil it first", 30, 72, 18, 0.7)
        write("Anna - we went north.", 26, 108, 19); write("Dad", 250, 134, 19)
        c.set_source_rgba(0.90, 0.92, 0.88, 0.8); c.set_line_width(2); c.move_to(300, 40); c.line_to(350, 40); c.move_to(340, 32); c.line_to(350, 40); c.line_to(340, 48); c.stroke()
    else:                                                                               # a rota, mostly rubbed out
        write("WATCH", 26, 42, 20); write("mon", 30, 70, 16, 0.7); write("tue", 30, 94, 16, 0.7); write("wed", 30, 118, 16, 0.7); write("thu", 30, 142, 16, 0.7)
        for i, (nm, a) in enumerate((("Reyes", 0.8), ("Okafor", 0.8), ("Reyes", 0.35), ("", 0))):
            if nm: write(nm, 90, 70 + i * 24, 18, a)
        c.set_source_rgba(0.90, 0.92, 0.88, 0.7); c.set_line_width(1.6); c.move_to(86, 112); c.line_to(170, 112); c.stroke()
        write("NO LIGHTS", 214, 84, 19); write("AFTER DARK", 208, 112, 19)
    # chalk is powder: knock the writing back with fine speckle of the slate
    for _ in range(5200):
        c.set_source_rgba(slate[0], slate[1], slate[2], 0.55); c.rectangle(13 + rnd.random() * 356, 13 + rnd.random() * 146, 1.3, 1.3); c.fill()
    g = cairo.LinearGradient(0, 13, 0, 30); g.add_color_stop_rgba(0, 0, 0, 0, 0.4); g.add_color_stop_rgba(1, 0, 0, 0, 0); c.set_source(g); c.rectangle(13, 13, 356, 17); c.fill()
    c.restore()
    c.rectangle(8, 159, 366, 7); g = cairo.LinearGradient(0, 159, 0, 166); g.add_color_stop_rgb(0, 0.52, 0.36, 0.20); g.add_color_stop_rgb(1, 0.24, 0.16, 0.08); c.set_source(g); c.fill()   # the ledge, chalk ends and dust on it
    c.set_source_rgba(0.9, 0.9, 0.86, 0.35); c.rectangle(20, 158.5, 330, 1.2); c.fill()
    for x, col in ((60, (0.92, 0.92, 0.88)), (78, (0.90, 0.80, 0.50)), (300, (0.92, 0.92, 0.88))):
        c.set_source_rgb(*col); c.rectangle(x, 155.5, 11, 3.5); c.fill()
    c.rectangle(210, 151, 26, 8); c.set_source_rgb(0.28, 0.22, 0.16); c.fill(); c.rectangle(210, 156, 26, 3); c.set_source_rgb(0.62, 0.62, 0.58); c.fill()   # the duster
    speck(c, rnd, W, H, 500, 0.04)
    return s


def poster(rnd, k, size):
    W, H = size; s, c = new(W, H)
    c.translate(W / 2, H / 2); c.rotate([-0.04, 0.03, -0.015][k]); c.translate(-W / 2, -H / 2)
    x, y, w, h = 7.0, 6.0, W - 14.0, H - 13.0
    c.set_source_rgba(0, 0, 0, 0.35); c.rectangle(x + 2, y + 3, w, h); c.fill()
    paper = [(0.80, 0.76, 0.64), (0.78, 0.74, 0.60), (0.84, 0.82, 0.74)][k]
    c.move_to(x, y); c.line_to(x + w, y); c.line_to(x + w, y + h - (12 if k != 1 else 0)); c.line_to(x + w - (10 if k != 1 else 0), y + h); c.line_to(x + (14 if k == 1 else 0), y + h); c.line_to(x, y + h - (9 if k == 1 else 0)); c.close_path()
    c.set_source_rgb(*paper); c.fill_preserve(); c.save(); c.clip()
    band = [(0.60, 0.12, 0.10), (0.12, 0.14, 0.18), (0.78, 0.62, 0.12)][k]
    c.rectangle(x, y + 6, w, 22); c.set_source_rgb(*band); c.fill()
    c.select_font_face("Liberation Sans Narrow", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    head = ["CURFEW", "EVACUATE", "WATER"][k]; c.set_font_size(15 if k != 1 else 13.5)
    ext = c.text_extents(head); c.set_source_rgb(*([(0.93, 0.90, 0.82), (0.93, 0.90, 0.82), (0.10, 0.10, 0.10)][k])); c.move_to(x + (w - ext[2]) / 2 - ext[0], y + 23); c.show_text(head); c.new_path()
    ink = (0.13, 0.12, 0.11)
    if k == 0:                                                                          # a clock face with the dark hours blocked in
        c.set_source_rgb(*ink); c.set_line_width(1.6); c.arc(x + w / 2, y + 52, 15, 0, TAU); c.stroke(); c.move_to(x + w / 2, y + 52); c.arc(x + w / 2, y + 52, 15, -TAU / 4, TAU / 6); c.close_path(); c.fill()
        c.set_font_size(8.5); e2 = c.text_extents("DUSK TO DAWN"); c.move_to(x + (w - e2[2]) / 2 - e2[0], y + 83); c.show_text("DUSK TO DAWN"); c.new_path()
    elif k == 1:                                                                        # an arrow, and the road to take
        c.set_source_rgb(*ink); c.move_to(x + 10, y + 46); c.line_to(x + w - 28, y + 46); c.line_to(x + w - 28, y + 38); c.line_to(x + w - 8, y + 52); c.line_to(x + w - 28, y + 66); c.line_to(x + w - 28, y + 58); c.line_to(x + 10, y + 58); c.close_path(); c.fill()
        c.set_font_size(8.5); e2 = c.text_extents("ROUTE 9 NORTH"); c.move_to(x + (w - e2[2]) / 2 - e2[0], y + 83); c.show_text("ROUTE 9 NORTH"); c.new_path()
    else:                                                                               # a tap and a drop, and the ration
        c.set_source_rgb(0.18, 0.34, 0.50); c.move_to(x + w / 2, y + 36); c.curve_to(x + w / 2 + 16, y + 56, x + w / 2 + 12, y + 70, x + w / 2, y + 70); c.curve_to(x + w / 2 - 12, y + 70, x + w / 2 - 16, y + 56, x + w / 2, y + 36); c.fill()
        c.set_source_rgb(*ink); c.set_font_size(8.5); e2 = c.text_extents("2 LITRES A HEAD"); c.move_to(x + (w - e2[2]) / 2 - e2[0], y + 83); c.show_text("2 LITRES A HEAD"); c.new_path()
    for j in range(3): c.set_source_rgba(ink[0], ink[1], ink[2], 0.55); c.rectangle(x + 8, y + 89 + j * 4.2, (w - 16) * (0.95 - j * 0.2), 1.3); c.fill()
    g = cairo.LinearGradient(0, y + h * 0.45, 0, y + h); g.add_color_stop_rgba(0, 0.4, 0.3, 0.15, 0); g.add_color_stop_rgba(1, 0.4, 0.3, 0.15, 0.30); c.set_source(g); c.paint()   # damp from below
    c.set_source_rgba(0, 0, 0, 0.10); c.rectangle(x, y + h * 0.5, w, 0.8); c.fill(); c.set_source_rgba(1, 1, 1, 0.14); c.rectangle(x, y + h * 0.5 + 0.8, w, 0.8); c.fill()   # where it was folded
    if k == 1:                                                                          # somebody's answer, in paint
        c.set_source_rgba(0.62, 0.10, 0.08, 0.85); c.set_line_width(2.4); c.set_line_cap(cairo.LINE_CAP_ROUND); c.move_to(x + 8, y + 34); c.line_to(x + w - 8, y + 74); c.move_to(x + w - 8, y + 34); c.line_to(x + 8, y + 74); c.stroke()
    c.restore()
    for tx, ty in ((x + 2, y - 2), (x + w - 14, y - 2)):                                # tape at the top corners
        c.save(); c.translate(tx + 6, ty + 4); c.rotate(-0.5 if tx < W / 2 else 0.5); c.rectangle(-8, -3, 16, 6); c.set_source_rgba(0.86, 0.82, 0.62, 0.75); c.fill(); c.restore()
    speck(c, rnd, W, H, 260)
    return s


def townmap(rnd, k):
    W, H = 204, 144; s, c = new(W, H)
    c.set_source_rgba(0, 0, 0, 0.4); c.rectangle(6, 8, 196, 134); c.fill()
    c.rectangle(2, 2, 198, 138); g = cairo.LinearGradient(0, 2, 0, 140); g.add_color_stop_rgb(0, 0.34, 0.23, 0.13); g.add_color_stop_rgb(1, 0.17, 0.11, 0.06); c.set_source(g); c.fill()
    px, py, pw, ph = 10.0, 10.0, 182.0, 122.0
    c.rectangle(px, py, pw, ph); c.set_source_rgb(0.78, 0.74, 0.62); c.fill(); c.save(); c.rectangle(px, py, pw, ph); c.clip()
    c.translate(px + pw / 2, py + ph / 2); c.rotate([0.12, -0.3, 0.45][k]); c.translate(-px - pw / 2, -py - ph / 2)
    for bx in range(-4, 14):                                                            # blocks between the streets, a park here and there
        for by in range(-4, 12):
            x, y = px + bx * 19 + (by % 2) * 3, py + by * 15
            r = rnd.random()
            col = (0.62, 0.68, 0.50) if r < 0.08 else ((0.70, 0.65, 0.54) if r < 0.7 else (0.66, 0.61, 0.52))
            c.rectangle(x + 1.5, y + 1.5, 16, 12); c.set_source_rgb(*col); c.fill()
            if r > 0.3:
                for _ in range(3): c.set_source_rgba(0.45, 0.40, 0.34, 0.8); c.rectangle(x + 3 + rnd.random() * 10, y + 3 + rnd.random() * 7, 3 + rnd.random() * 3, 2 + rnd.random() * 2); c.fill()
    c.set_source_rgb(0.88, 0.84, 0.70); c.set_line_width(5); c.move_to(px - 60, py + 46); c.line_to(px + pw + 60, py + 52); c.stroke(); c.move_to(px + 74, py - 60); c.line_to(px + 80, py + ph + 60); c.stroke()   # the two main roads
    c.set_source_rgb(0.46, 0.58, 0.66); c.set_line_width(8); c.move_to(px - 60, py + 100); c.curve_to(px + 40, py + 70, px + 110, py + 130, px + pw + 60, py + 84); c.stroke()   # the river, and the bridges over it
    c.set_source_rgb(0.88, 0.84, 0.70); c.set_line_width(3)
    for bx2, by2 in ((px + 77, py + 96), (px + 140, py + 104)): c.move_to(bx2, by2 - 8); c.line_to(bx2 + 1, by2 + 8); c.stroke()
    c.restore()
    c.save(); c.rectangle(px, py, pw, ph); c.clip()
    red = (0.66, 0.10, 0.08)                                                            # marked up by whoever was here: places ringed, crossed off, a way through
    marks = [((60, 40), (130, 70), (96, 104)), ((40, 80), (150, 36), (110, 60)), ((70, 30), (50, 96), (150, 90))][k]
    c.set_source_rgba(red[0], red[1], red[2], 0.85); c.set_line_width(1.8); c.set_line_cap(cairo.LINE_CAP_ROUND)
    (ax, ay), (bx3, by3), (cx3, cy3) = marks
    c.arc(px + ax, py + ay, 8, 0.3, TAU + 0.1); c.stroke()
    c.move_to(px + bx3 - 6, py + by3 - 6); c.line_to(px + bx3 + 6, py + by3 + 6); c.move_to(px + bx3 + 6, py + by3 - 6); c.line_to(px + bx3 - 6, py + by3 + 6); c.stroke()
    c.set_dash([4, 3]); c.move_to(px + ax, py + ay + 8); c.curve_to(px + ax + 10, py + ay + 40, px + cx3 - 30, py + cy3 - 10, px + cx3, py + cy3); c.stroke(); c.set_dash([])
    c.arc(px + cx3, py + cy3, 3, 0, TAU); c.fill()
    c.select_font_face("Comic Relief"); c.set_font_size(9); c.move_to(px + bx3 + 9, py + by3 + 3); c.show_text(["no", "gone", "dogs"][k]); c.move_to(px + ax + 10, py + ay - 4); c.show_text(["water", "food?", "safe"][k])
    for fx in (px + pw / 3, px + 2 * pw / 3):                                           # the folds it was carried in
        c.set_source_rgba(0, 0, 0, 0.14); c.rectangle(fx, py, 1, ph); c.fill(); c.set_source_rgba(1, 1, 1, 0.18); c.rectangle(fx + 1, py, 1, ph); c.fill()
    c.set_source_rgba(0, 0, 0, 0.14); c.rectangle(px, py + ph / 2, pw, 1); c.fill(); c.set_source_rgba(1, 1, 1, 0.18); c.rectangle(px, py + ph / 2 + 1, pw, 1); c.fill()
    g = cairo.RadialGradient(px + pw / 2, py + ph / 2, 30, px + pw / 2, py + ph / 2, 120); g.add_color_stop_rgba(0, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0.3, 0.2, 0.1, 0.35); c.set_source(g); c.paint()
    c.set_source_rgba(0, 0, 0, 0.3); c.rectangle(px, py, pw, 3); c.fill(); c.rectangle(px, py, 3, ph); c.fill()
    c.restore(); speck(c, rnd, W, H, 500, 0.04)
    return s


if __name__ == "__main__":
    art = sys.argv[1].rstrip("/")
    for name, fn in (("clock", clock), ("frame", frame), ("cross", cross), ("board", board), ("chalk", chalk)):
        for k in range(3):
            fn(random.Random(100 + k * 7 + len(name)), k).write_to_png("%s/deco_%s%d@3x.png" % (art, name, k))
    from PIL import Image
    for k in range(3):
        size = Image.open("%s/deco_poster%d@3x.png" % (art, k)).size
        poster(random.Random(40 + k), k, size).write_to_png("%s/deco_poster%d@3x.png" % (art, k))
        townmap(random.Random(60 + k), k).write_to_png("%s/deco_map%d@3x.png" % (art, k))
