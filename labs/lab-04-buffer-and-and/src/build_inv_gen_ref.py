# Lab 04 - the reference generated inverter, for `make ref`.
#
# Writes solutions/inv_gen_ref.gds: the inverter of Parts 7 to 9 (Wn 0.65,
# Wp 1.00 high-Vt, L 0.15) with its two transistors placed as PCells of the
# klayout-magic-pcells library sky130_magic, which draws each one with Magic's
# own device generator. make runs it in KLayout's batch mode with the plugin
# loaded:
#
#   klayout -b -rm <plugin>/pymacros/klayout_magic_pcells.lym \
#       -r src/build_inv_gen_ref.py -rd out=solutions/inv_gen_ref.gds
#
# The PCell options are the ones the lab ends with: the nfet without its bottom
# gate contact and the pfet without its top one, because the inverter uses only
# the two gate pads that face each other. An unused pad is a lone 0.29 x 0.23 um
# piece of metal1, below metal1's minimum area (met1.6).
#
# The wiring is the one in the AD104-K spike's build_inv_pcell.py (with
# onecontact=1 pins=1), which AD104-M's reference generated inverter also uses:
#   A     metal1 from the nfet's gate pad up to the pfet's gate pad
#   Y     the two drains (the left strips) joined in metal1 round the left side
#   S     each source (the right strip) tied to its guard ring in li
#   rails an mcon on each guard ring's outer li strip, under a metal1 rail
# Each of A, Y, VGND and VPWR is a text on met1.label (68/5) over a box on
# met1.pin (68/16), which is the form that makes a port. The pin boxes are on
# the 5 nm grid; the plugin's layers check reports shapes off it.
#
# A device moves when one of its options changes, so the wiring reads the pads,
# strips and guard rings from each generated cell rather than assuming where
# they are.
import pya

out = globals().get("out", "solutions/inv_gen_ref.gds")
top_name = globals().get("cell", "inv_gen_ref")

ly = pya.Layout()
ly.dbu = 0.001
top = ly.create_cell(top_name)
L = {"li": (67, 20), "mcon": (67, 44), "met1": (68, 20), "met1.label": (68, 5), "met1.pin": (68, 16)}


def grid(v):
    """v on the 5 nm grid."""
    return round(v / 0.005) * 0.005


def box(layer, x1, y1, x2, y2):
    top.shapes(ly.layer(*L[layer])).insert(pya.DBox(x1, y1, x2, y2))


def text(layer, s, x, y):
    top.shapes(ly.layer(*L[layer])).insert(pya.DText(s, x, y))


def features(cell, dx, dy):
    """Gate pad, drain and source strips and guard-ring edges of a device cell,
    in the top cell's microns."""
    def boxes(ld):
        li = ly.find_layer(*ld)
        return [s.dbbox().moved(dx, dy) for s in cell.shapes(li).each()] if li is not None else []
    texts = {s.text.string: s.dtext.position() + pya.DVector(dx, dy)
             for s in cell.shapes(ly.find_layer(67, 5)).each()}
    m1 = boxes((68, 20))
    li = boxes((67, 20))
    at = lambda p: next(b for b in m1 if b.contains(p))
    wide = sorted((b for b in li if b.width() > 1.5), key=lambda b: b.bottom)
    return {"G": at(texts["G"]), "D": at(texts["D"]), "S": at(texts["S"]),
            "ring_bot": wide[0], "ring_top": wide[-1], "ring_right": max(li, key=lambda b: b.right)}


NX, NY = 1.4, 1.4      # nfet centre
PX, PY = 1.4, 4.6      # pfet centre
nfet = ly.create_cell("sky130_fd_pr__nfet_01v8", "sky130_magic",
                      {"w": 0.65, "l": 0.15, "nf": 1, "botc": False})
pfet = ly.create_cell("sky130_fd_pr__pfet_01v8_hvt", "sky130_magic",
                      {"w": 1.0, "l": 0.15, "nf": 1, "topc": False})
top.insert(pya.DCellInstArray(nfet.cell_index(), pya.DTrans(NX, NY)))
top.insert(pya.DCellInstArray(pfet.cell_index(), pya.DTrans(PX, PY)))
n = features(nfet, NX, NY)
p = features(pfet, PX, PY)
ng, pg = n["G"], p["G"]

# A: metal1 from the nfet's gate pad up to the pfet's gate pad
box("met1", ng.left, ng.top - 0.05, ng.right, pg.bottom + 0.05)
ya = grid((ng.top + pg.bottom) / 2)
# Y: the drains (left strips) joined round the outside in metal1
yn = n["D"].center().y
yp = p["D"].center().y
box("met1", 0.00, yn - 0.10, n["D"].right, yn + 0.10)
box("met1", 0.00, yn - 0.10, 0.23, yp + 0.10)
box("met1", 0.00, yp - 0.10, p["D"].right, yp + 0.10)
# sources (right strips) to the guard rings, in li
for f in (n, p):
    yc = f["S"].center().y
    box("li", f["S"].left + 0.03, yc - 0.10, f["ring_right"].right, yc + 0.10)
# rails: an mcon on each guard ring's outer li strip, under a metal1 rail
rb = n["ring_bot"]
box("mcon", 2.00, rb.bottom, 2.17, rb.top)
box("met1", 0.00, rb.top + 0.075 - 0.45, 2.80, rb.top + 0.075)
rt = p["ring_top"]
box("mcon", 2.00, rt.bottom, 2.17, rt.top)
box("met1", 0.00, rt.bottom - 0.05, 2.80, rt.bottom + 0.40)

# a text and a pin box for each port, on metal1 drawn in this cell
labels = (("A", NX, ya), ("Y", 0.115, grid((yn + yp) / 2)),
          ("VGND", 0.3, grid(rb.top + 0.075 - 0.225)), ("VPWR", 0.3, grid(rt.bottom + 0.15)))
for s, x, y in labels:
    text("met1.label", s, x, y)
    box("met1.pin", grid(x - 0.1), grid(y - 0.1), grid(x + 0.1), grid(y + 0.1))

ly.write(out)
print("wrote", out, [c.name for c in ly.each_cell()])
