# Paints the street cones (street_cones) as round, worn things: a shaded body, a curved band, a thick foot,
# road dirt up the sides, and one of the three knocked over.
# Run: python3 cones.py <Art folder>
import math, random, sys
import cairocffi as cairo

W, H = 226, 95
GROUND = 90.0


def cone(ctx, rnd, cx, h, lean=0.0):
    ctx.save(); ctx.translate(cx, GROUND); ctx.rotate(lean)
    bw, tw = 15.0, 3.6          # half widths at the foot and the tip
    # the foot: a slab seen a little from above
    ctx.set_source_rgb(0.10, 0.09, 0.085); ctx.save(); ctx.scale(1, 0.26); ctx.arc(0, -2, 24, 0, 6.2832); ctx.restore(); ctx.fill()
    ctx.set_source_rgb(0.20, 0.18, 0.165); ctx.save(); ctx.scale(1, 0.24); ctx.arc(0, -16, 23, 0, 6.2832); ctx.restore(); ctx.fill()
    # the body, round: lit on the left, dark on the right
    def body():
        ctx.move_to(-bw, -4); ctx.line_to(-tw, -h); ctx.curve_to(-tw, -h - 3, tw, -h - 3, tw, -h); ctx.line_to(bw, -4)
        ctx.curve_to(bw * 0.5, -0.5, -bw * 0.5, -0.5, -bw, -4); ctx.close_path()
    body(); g = cairo.LinearGradient(-bw, 0, bw, 0)
    g.add_color_stop_rgb(0, 0.62, 0.27, 0.09); g.add_color_stop_rgb(0.28, 0.86, 0.42, 0.14); g.add_color_stop_rgb(0.62, 0.66, 0.28, 0.09); g.add_color_stop_rgb(1, 0.30, 0.11, 0.04)
    ctx.set_source(g); ctx.fill_preserve(); ctx.save(); ctx.clip()
    # the band, curved round the body
    for y0, y1 in ((-h * 0.62, -h * 0.44),):
        ctx.move_to(-bw, y0); ctx.curve_to(-bw * 0.4, y0 + 4, bw * 0.4, y0 + 4, bw, y0); ctx.line_to(bw, y1); ctx.curve_to(bw * 0.4, y1 + 4, -bw * 0.4, y1 + 4, -bw, y1); ctx.close_path()
        g = cairo.LinearGradient(-bw, 0, bw, 0); g.add_color_stop_rgb(0, 0.62, 0.60, 0.57); g.add_color_stop_rgb(0.3, 0.90, 0.88, 0.84); g.add_color_stop_rgb(1, 0.36, 0.34, 0.33)
        ctx.set_source(g); ctx.fill()
    # road dirt thrown up the lower third, scuffs, a soft highlight down the lit side
    g = cairo.LinearGradient(0, 0, 0, -h * 0.5); g.add_color_stop_rgba(0, 0.10, 0.08, 0.06, 0.65); g.add_color_stop_rgba(1, 0.10, 0.08, 0.06, 0)
    ctx.set_source(g); ctx.paint()
    for _ in range(9):
        x = (rnd.random() - 0.5) * 2 * bw; y = -rnd.random() * h
        ctx.set_source_rgba(0.08, 0.06, 0.05, 0.10 + rnd.random() * 0.16); ctx.set_line_width(0.5 + rnd.random() * 0.5)
        ctx.move_to(x, y); ctx.line_to(x + (rnd.random() - 0.5) * 5, y + rnd.random() * 4); ctx.stroke()
    ctx.set_source_rgba(1, 0.85, 0.6, 0.22); ctx.set_line_width(1.6); ctx.move_to(-bw * 0.52, -8); ctx.line_to(-tw * 0.3, -h + 2); ctx.stroke()
    ctx.restore(); ctx.new_path()
    ctx.restore()


def paint():
    rnd = random.Random(11)
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H); ctx = cairo.Context(surf)
    for cx, wd in ((38, 30), (112, 30), (176, 46)):   # what each leaves on the road
        g = cairo.RadialGradient(cx, GROUND, 1, cx, GROUND, wd); g.add_color_stop_rgba(0, 0, 0, 0, 0.5); g.add_color_stop_rgba(1, 0, 0, 0, 0)
        ctx.save(); ctx.translate(0, GROUND); ctx.scale(1, 0.14); ctx.translate(0, -GROUND); ctx.set_source(g); ctx.arc(cx, GROUND, wd, 0, 6.2832); ctx.fill(); ctx.restore()
    cone(ctx, rnd, 38, 84)
    cone(ctx, rnd, 112, 84, 0.05)
    ctx.save(); ctx.translate(0, -15); cone(ctx, rnd, 150, 68, 1.42); ctx.restore()   # this one on its side
    return surf


if __name__ == "__main__":
    paint().write_to_png(sys.argv[1].rstrip("/") + "/street_cones@3x.png")
