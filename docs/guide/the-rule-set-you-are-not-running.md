# The full DRC rule set

Magic's SKY130 technology file defines its design rules in several **variants**, and it lists
them on this line:

```
style drc variants (fast),(full),(routing)
```

In KLayout you pick one in the `Style` list of `Magic → Run Magic DRC...`, which offers the same
three as `drc(fast)`, `drc(full)` and `drc(routing)`:

![The Style list of Run Magic DRC, open.](../assets/img/ad104k-l02-05-style-list.png){fig-alt="The Run Magic DRC (sky130A) window with its Style list dropped down, showing drc(fast), drc(full) highlighted, and drc(routing). Under the list, Mode with Flat: Magic's verdict on the flattened mask selected, Area Whole cell, the note on modes, and OK and Cancel."}

*The Style list, from Lab 02. The course uses `drc(fast)` and `drc(full)`; `drc(routing)` is
not used.*

`drc(fast)` is the first variant in the file, so it is Magic's default, and it leaves out a whole
category of rules. `drc(full)` is the full rule set, and the dialog starts on it. `make` checks
with both and prints them as the default and the full rule set.

## What `full` adds

The `full` variant adds four rules that matter to you, and none of them is in the default set:

```
variants (full)
 cifmaxwidth nwell_missing_tap 0 bend_illegal
        "All nwells must contain metal-connected N+ taps (nwell.4)"
 cifmaxwidth tap_missing_licon 0 bend_illegal
        "All taps must be contacted (licon.16)"
 cifmaxwidth ptap_missing 0 bend_illegal
        "N-diff distance to P-tap must be < 15.0um (LU.2)"
 cifmaxwidth ntap_missing 0 bend_illegal
        "P-diff distance to N-tap must be < 15.0um (LU.3)"
```

All four are about **well taps**, the connections that hold the body of your transistors
at a known voltage. They're left out of the default set because they are expensive to compute,
and because on a single cell they usually flag a problem that isn't really there: standard cells
leave their taps out on purpose. The foundry's own inverter fails three of them. Under
`drc(fast)` its message is `No DRC errors in sky130_fd_sc_hd__inv_1.`; under `drc(full)`
Magic counts 3 errors (`Magic's drc list count total 3`), and the browser lists `LU.2`, `LU.3`
and `nwell.4` (see [Anatomy of a standard cell](../guide/anatomy-of-a-standard-cell.md)).

The fourth, `licon.16`, never fires on the pinned image, not even on a tap with no contact. The
layer it checks, `tap_missing_licon`, is every tap minus a layer called `tap_with_licon`, and the
tech file builds `tap_with_licon` by growing outwards from every tap, contacted or not, so the
subtraction always leaves nothing. A tap with no contact still gets caught, but by the rules it
leaves unsatisfied: Lab 02's `drc_05` has an n-tap with no contact. Under `drc(fast)` it reads
`No DRC errors in drc_05.`, and under `drc(full)` the browser lists `nwell.4` and `LU.3` for it.

## Why a missing tap is dangerous

A missing tap is hard to catch because nothing you normally look at shows it:

- The layout looks complete.
- DRC with the default rule set reports **0**.
- The cell extracts.
- It might even simulate, depending on what the floating body does.

Here is the block you build in the capstone, a row of four standard cells called `datapath`,
checked both ways before its tap cells go in:

```
      DRC, default rule set  0
      DRC, full rule set     32
```

`Run Magic DRC...` shows the same thing: `drc(fast)` finds no errors, and `drc(full)` gives a
count total of 32 and lists `LU.2`, `LU.3` and `nwell.4`, all under `datapath`. The default
check reported none of the thirty-two violations in this block. That matters because on real
silicon, missing taps cause **latch-up**. Every CMOS process contains parasitic bipolar
transistors between the well, the substrate and your diffusions, and the taps are what hold the
well and substrate firmly at their supplies. If nothing holds them there, a transient can turn
those transistors on, and once they're on they form a self-sustaining short from supply to
ground. The chip stops working until you cut the power, and sometimes it still doesn't work after
that.

## The rule of thumb

> **Before you believe a DRC count of zero, check again with the full rule set.**

Wherever a lab's `make` runs DRC, it runs both rule sets and prints both counts side by side, so
inside `make` you never have to remember this. In KLayout you choose: `Run Magic DRC...` starts
on `drc(full)` and keeps your last choice, so after a step that asks for `drc(fast)`, set
`Style` back to `drc(full)` before you trust the next clean result.

## What Magic's DRC doesn't check

Neither rule set checks how far your implants (`nsdm`, `psdm`), `npc` or `hvtp` reach past what
they cover. Magic works the implants and `npc` out for itself when it reads your file, and uses
`hvtp` only to decide which kind of PMOS a gate is, so a short one gives no DRC error under
either style. In KLayout, where you draw those layers yourself,
`Magic → Check generated layers` checks them, and LVS catches a PMOS without `hvtp`
([Drawing in KLayout](drawing-in-klayout.md#the-layers-of-a-hand-drawn-cell)).

KLayout has design rule decks of its own, in the `Efabless sky130` menu after `Help`
(`Run DRC (Full)` and the others). They are a different implementation of the foundry's rules,
with KLayout's own rule names, and they don't report the same errors as Magic's; Lab 02 shows
what `Run DRC (Full)` finds on its five cells. The course uses the `Magic` menu, because it runs
the checks `make` grades with.

## The same fault in the netlist

A missing tap also shows up outside DRC. Two independent tools notice it, and neither of them
uses the word "tap". If you extract the routed and labelled block without its taps and look at
the netlist, you see this:

```spice
.subckt datapath CLK D A B Y VGND VPWR
Xbuf0 VGND VPWR Y buf0/A dff0/VPB VSUBS sky130_fd_sc_hd__buf_1
```

The bulk terminals came out as **`dff0/VPB`** and **`VSUBS`**. Those are invented node names,
which appear because nothing connects those wells to a supply. Netgen then reports a mismatch,
because the schematic you compare against has the same terminals on VPWR and VGND.

With the taps in place, the same line becomes:

```spice
Xbuf0 VGND VPWR Y buf0/A VPWR VGND sky130_fd_sc_hd__buf_1
```

The invented names and the Netgen mismatch are two symptoms of the same missing taps, and neither
of them is a DRC error in the rule set you were running. Lab 02's fifth cell has this fault at
the scale of a single inverter, so you meet it first in a design small enough to see all of it.

## Checkers in general

What this page shows about taps holds for any checker:

> **When a checker passes, it has told you that none of the rules it ran fired, which is not the
> same as telling you the design is right.**

The digital track meets the same problem from a different direction. In
[DD103](https://uoftasic.com/dd103/) an entire chip hardens successfully in the *wrong PDK*,
behind three green ticks and a real `.gds`, because nothing in the flow checks that you meant
that PDK. In both tracks the habit that protects you is the same: know which checks you're
running, and ask what they aren't looking at.
