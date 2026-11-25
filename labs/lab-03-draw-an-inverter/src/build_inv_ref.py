# Lab 03 — the reference inverter, drawn shape by shape in KLayout.
#
# `make ref` runs this and writes solutions/inv_ref.gds. Read it after you have
# drawn yours, not before. Each box below is one shape you draw with KLayout's
# Box tool, on the layer the Layers panel names (diff.drawing - 65/20 is layer
# 65, datatype 20), in the order the lab draws them, with the rule that sets
# its numbers.
#
#   klayout -b -r src/build_inv_ref.py [-rd out=FILE.gds] [-rd cell=NAME]
#
# out defaults to solutions/inv_ref.gds and cell (the top cell) to inv_ref.
#
# Sizes: Wn = 0.65 um, Wp = 1.00 um, L = 0.15 um. Those are the foundry's own
# sky130_fd_sc_hd__inv_1 numbers, on purpose: in Lab 05 you compare your cell
# against theirs, and holding the transistors identical means the only thing
# left to compare is the drawing.
#
# In Magic, the contact layers, the implants and the npc come with the shapes
# you paint. In KLayout nothing makes them for you, so this file draws every
# mask layer. The coordinates are those of AD104-M's reference cell, and the
# implant, npc and hvtp boxes are the ones Magic writes for that cell.
import pya

out = globals().get("out", "solutions/inv_ref.gds")
cell = globals().get("cell", "inv_ref")

ly = pya.Layout()
ly.dbu = 0.001
top = ly.create_cell(cell)

# Layer name in KLayout's Layers panel -> (GDS layer, datatype).
L = {
    "nwell.drawing": (64, 20), "diff.drawing": (65, 20), "tap.drawing": (65, 44),
    "nsdm.drawing": (93, 44), "psdm.drawing": (94, 20), "hvtp.drawing": (78, 44),
    "poly.drawing": (66, 20), "licon1.drawing": (66, 44), "npc.drawing": (95, 20),
    "li1.drawing": (67, 20), "mcon.drawing": (67, 44), "met1.drawing": (68, 20),
    "li1.label": (67, 5), "li1.pin": (67, 16), "met1.label": (68, 5), "met1.pin": (68, 16),
}


def box(layer, x1, y1, x2, y2):
    top.shapes(ly.layer(*L[layer])).insert(pya.DBox(x1, y1, x2, y2))


def text(layer, s, x, y):
    top.shapes(ly.layer(*L[layer])).insert(pya.DText(s, x, y))


def cut(x1, y1, layer="licon1.drawing"):
    # Every cut is exactly 0.17 x 0.17 um (licon.1, mcon.1).
    box(layer, x1, y1, x1 + 0.17, y1 + 0.17)


# ---------------------------------------------------------------- the frame
# What `make scaffold` gives you (tcl/frame.tcl), as Magic writes it.
box("nwell.drawing", 0.00, 3.00, 3.00, 6.00)   # the PMOS lives in the n-well
box("met1.drawing", 0.00, 0.00, 3.00, 0.40)    # VGND rail
box("met1.drawing", 0.00, 5.60, 3.00, 6.00)    # VPWR rail
box("tap.drawing", 0.40, 0.35, 2.60, 0.85)     # p-tap: ties the substrate to VGND
box("psdm.drawing", 0.275, 0.225, 2.725, 0.975)  # p+ implant, 0.125 past the tap (n/psdm.5b)
box("tap.drawing", 0.40, 5.05, 2.60, 5.55)     # n-tap: ties the n-well to VPWR
box("nsdm.drawing", 0.275, 4.925, 2.725, 5.675)  # n+ implant, 0.125 past the tap (n/psdm.5b)
cut(0.55, 0.52)                                # tap contacts: the tap past the cut by 0.12
cut(0.55, 5.22)                                #   along one axis (licon.7)
box("li1.drawing", 0.45, 0.05, 0.82, 0.95)     # li stubs from the taps; Part 6 extends them
box("li1.drawing", 0.45, 5.05, 0.82, 5.95)
cut(0.55, 0.13, "mcon.drawing")                # mcon: li up to the metal1 rails
cut(0.55, 5.70, "mcon.drawing")

# ---------------------------------------------------- Part 3: the diffusions
# NMOS: 2.20 um of diffusion, 0.65 um tall. The height IS W. It sits 0.45 um
# above the p-tap (diff/tap.3 asks for 0.27) and 1.05 um below the n-well
# (diff/tap.9 asks for 0.34).
box("diff.drawing", 0.40, 1.30, 2.60, 1.95)
# n+ implant over it, 0.125 um past the diffusion on every side (n/psdm.5a).
# Without it Magic reads the gate as a pfet.
box("nsdm.drawing", 0.275, 1.175, 2.725, 2.075)
# PMOS: 1.00 um tall, inside the n-well with 0.50 um to spare (diff/tap.8 asks
# for 0.18), 0.55 um below the n-tap (diff/tap.3).
box("diff.drawing", 0.40, 3.50, 2.60, 4.50)
# p+ implant over it, 0.125 um past the diffusion on every side (n/psdm.5a).
box("psdm.drawing", 0.275, 3.375, 2.725, 4.625)

# -------------------------------------------------------- Part 4: the gate
# One stripe, 0.15 um wide (the width IS L, and poly.1a's minimum), crossing
# both diffusions and past each by 0.25 um (poly.8 asks for 0.13), so the
# channel cannot leak round the end.
box("poly.drawing", 1.35, 1.05, 1.50, 4.75)

# ---------------------------------------------------- Part 5: the contacts
# Four diffusion contacts, each 0.17 x 0.17 (licon.1), inset so the diffusion
# surrounds each one by at least 0.06 um along one axis (licon.5c) and 0.04 um
# all round (licon.5a), and at least 0.055 um from the gate (licon.11).
cut(0.55, 1.55)                                # NMOS source
cut(2.28, 1.55)                                # NMOS drain
cut(0.55, 3.90)                                # PMOS source
cut(2.28, 3.90)                                # PMOS drain
# A landing pad, because a poly contact needs 0.05 um of poly all round the
# 0.17 um cut (licon.8) and 0.08 um along one axis (licon.8a), and the stripe is
# only 0.15 um wide. It sits in the gap between the diffusions, so the cut is
# well over 0.19 um from both (licon.14).
box("poly.drawing", 1.20, 2.30, 1.65, 2.75)
cut(1.34, 2.44)                                # the gate contact
# npc, the nitride cut a poly contact needs, 0.10 um past the cut on every
# side (licon.15).
box("npc.drawing", 1.24, 2.34, 1.61, 2.71)

# ------------------------------------------------------------ Part 6: li
# Each run covers its contacts with 0.10 um to spare on both sides along one
# axis (li.5 asks for 0.08), is 0.37 um wide (li.1 asks for 0.17), and stays
# at least 0.17 um from the other runs (li.3).
box("li1.drawing", 0.45, 0.05, 0.82, 1.82)     # VGND: tap -> NMOS source
box("li1.drawing", 2.18, 1.45, 2.55, 4.17)     # Y: NMOS drain -> PMOS drain
box("li1.drawing", 0.45, 3.80, 0.82, 5.95)     # VPWR: PMOS source -> tap
box("li1.drawing", 1.24, 2.34, 1.61, 2.71)     # A: the gate (li.6, at least 0.0561 um2)

# ------------------------------------------------ Part 7: texts and pin boxes
# A text on li1.label names a net; a box on li1.pin under it makes the net a
# port. The rails' texts and pin boxes came with the frame.
text("li1.label", "A", 1.425, 2.525)
box("li1.pin", 1.30, 2.40, 1.55, 2.65)
text("li1.label", "Y", 2.375, 2.725)
box("li1.pin", 2.25, 2.60, 2.50, 2.85)
text("met1.label", "VPWR", 1.325, 5.825)
box("met1.pin", 1.20, 5.70, 1.45, 5.95)
text("met1.label", "VGND", 1.325, 0.175)
box("met1.pin", 1.20, 0.05, 1.45, 0.30)

# ---------------------------------------------------- Part 8: the high-Vt PMOS
# The foundry's PMOS is the high-Vt flavour. hvtp over the PMOS gate, 0.18 um
# past it on every side (hvtp.3), turns sky130_fd_pr__pfet_01v8 into
# sky130_fd_pr__pfet_01v8_hvt.
box("hvtp.drawing", 1.17, 3.32, 1.68, 4.68)

ly.write(out)
print(f"wrote {out} (top cell {cell})")
