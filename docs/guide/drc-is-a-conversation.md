# Reading DRC errors

> **Ninety per cent of layout is messing stuff up.**
> — the team lead, and the reason this course is shaped the way it is

A design rule check (DRC) reports each problem in your layout as one sentence, and each sentence
says something specific about what the foundry's equipment can and can't make. Every rule exists
for a physical reason and every violation names the rule it broke, so the rule name tells you
what to fix.

The skill this course teaches is a loop: **read the rule name, understand the constraint, change
one thing, and run the check again.** In Lab 02 one pass of that loop takes a few seconds, and
you'll spend a lot of your layout time going round it.

## What a violation looks like

In KLayout you run the check from the `Magic` menu: `Magic → Run Magic DRC...`, then `OK`. Magic
checks the layout in the background, a message box gives the result, and the Marker Database
Browser lists what it found. Select a marker in the browser and the view zooms to it, with the
marker drawn as a box on the layout:

![Lab 02's drc_03 after Run Magic DRC, with one licon.8a marker selected.](../assets/img/ad104k-g-drc-browser.png){fig-alt="KLayout with the Marker Database Browser dragged to the left, below the menu bar. In the browser, By Category is open with Export (1 - all waived) and Magic DRC 18 (17), under it licon.8a 8 (7) with its message selected and licon.8 10 (10). The Markers list has the first of eight markers selected, 1 / 8. The Info pane reads poly overlap of poly contact < 0.08um in one direction (licon.8a) [drc_03], then Magic: poly overlap of poly contact < 0.08um in one direction (licon.8a), In the styles: drc(fast), drc(full), drc(routing). To the right, the layout is zoomed on a poly contact: a red poly stripe, the square poly landing pad around the cut, and a small yellow marker box on the pad's right edge."}

*`drc_03` with the browser dragged to the left. The selected marker is the small box on the right
edge of the poly landing pad, and the Info pane names the rule broken there.*

The message for this cell reads:

```
Magic counts 14 DRC errors in drc_03. The report has 18 error markers, 2 rules: licon.8 10,
licon.8a 8.

Magic DRC (drc(full), flat) of drc_03 on sky130A: 18 error boxes, 2 rules, in 1 cell.
drc_03: 18 error boxes; Magic's drc list count total 14 in the top cell. The report has 1 note
about the export (category Export, information).
```

Two numbers describe the same check. The first is Magic's own count of errors, 14, and it is the
one `make` prints. The second counts **markers**, the boxes the browser shows, 18 of them. Magic
can cut one violation into several boxes, which is why the marker count is the larger number.

That's cell `drc_03` from [Lab 02](../labs/lab-02-break-it-on-purpose-overview.md). Its poly
landing pad has been shrunk to 0.25 × 0.25 µm around a 0.17 µm cut, which leaves 0.04 µm of poly
on each side, and the rule asks for 0.05. That is why it breaks two rules: the plain enclosure
rule, `poly overlap of poly contact < 0.05um (licon.8)`, and the directional version,
`poly overlap of poly contact < 0.08um in one direction (licon.8a)`.

## Reading DRC in KLayout

`Run Magic DRC...` opens a dialog with three fields:

| Field | The course's setting |
|---|---|
| `Style` | `drc(full)`, the full rule set, unless a step says `drc(fast)`; [The full DRC rule set](the-rule-set-you-are-not-running.md) explains the two |
| `Mode` | `Flat: Magic's verdict on the flattened mask`, which checks the layout with every cell's shapes merged into one |
| `Area` | `Whole cell` |

The workspace sets the dialog up with `drc(full)`, `Flat` and `Whole cell`, and it keeps your
last choice. `OK` runs the check.

In the Marker Database Browser, open `By Category`, then `Magic DRC`. Under it is one row per
rule, named as Magic names it (`licon.8a`), then the rule's message, then the markers in the
`Markers` list. The numbers beside each row count markers: `8 (7)` means 8 markers, 7 of them
not yet looked at.

Two other categories carry information rather than errors. `Export` lists shapes on layers Magic
doesn't read, such as the `npc` box every poly contact needs, which Magic draws for itself.
`Magic said` holds Magic's own warnings. The browser marks these items as waived and shows their
category in green, `1 - all waived`, so a total such as `19 (18) - 1` means 19 items, 18 not yet
looked at, and 1 waived.

The Info pane is narrow at first. Maximise the browser by double-clicking its title bar, and the
Info pane shows the whole entry:

![The Info pane of the same marker, with the browser maximised.](../assets/img/ad104k-g-drc-info.png){fig-alt="The Info pane of the maximised Marker Database Browser. Its lines read: poly overlap of poly contact < 0.08um in one direction (licon.8a) [drc_03]; Magic: poly overlap of poly contact < 0.08um in one direction (licon.8a); In the styles: drc(fast), drc(full), drc(routing); Tech file sky130A.tech:4549: surround pc/a *poly,mrp1,xhrpoly,uhrpoly 0.08 um; Magic types: pc, poly, mrp1, xhrpoly, uhrpoly; GDS layers: 66/20 (poly.drawing), 66/44 (licon1.drawing), 67/20 (li1.drawing), 95/20 (npc.drawing), 66/13 (poly.res), 86/20 (rpm.drawing), 94/20 (psdm.drawing), 79/20 (urpm); Gap table: Magic only; KLayout: sky130A.lydrc: licon.8a (0.08); then the marker's box, (1.55,2.53;1.59,2.61), and the same message again."}

*The rule's message, the rule sets that have the rule, the line of Magic's technology file that
checks it, and the GDS layers involved.*

The `Tech file` line is the rule itself as Magic checks it, `surround` with a distance, and the
`In the styles` line tells you whether the rule is in both rule sets or only in `drc(full)`.

To check again after a fix, run `Magic → Run Magic DRC...` again, or click the green arrow at the
top left of the browser, which reruns the same check and replaces the report. The browser opens
below the menu bar, so the `Magic` menu stays in reach while it is open.

## "In one direction"

You'll see this phrasing often:

```
Local interconnect overlap of poly contact < 0.08um in one direction (li.5)
Metal1 overlap of local interconnect contact < 0.06um in one direction (met1.5)
N-diffusion overlap of N-diffusion contact < 0.06um in one direction (licon.5c)
```

It's easy to misread this as "0.08 µm somewhere". What the phrase actually means is: **pick
an axis, x or y, and on that axis the surrounding layer must extend past the contact by at least
that much on _both_ sides.**

So a contact centred in a shape that's generous vertically but tight horizontally passes, because
the y axis satisfies the rule on its own. A contact tucked into a corner fails, because neither
axis has clearance on both sides.

That's why the li (local interconnect) strips in Lab 03's reference inverter are 0.37 µm wide around a 0.17 µm contact. The
extra width gives 0.10 µm of overhang on the left and on the right, so the x axis satisfies the
rule by itself.

It's also why the fix for one of these violations is rarely to make everything bigger. Usually
you only need to make the shape bigger *on one axis*, and that often costs no area at all.

## The four kinds of rule

Almost every SKY130 rule you'll meet is one of four kinds:

| Kind | Reads like | Physically |
|---|---|---|
| **width** | `Local interconnect width < 0.17um (li.1)` | the printer can't resolve a line thinner than this |
| **spacing** | `Metal1 spacing < 0.14um (met1.2)` | two features closer than this merge, or short together |
| **enclosure / overlap** | `N-well overlap of P-Diffusion < 0.18um (diff/tap.8)` | the two masks don't align perfectly, so you leave a margin |
| **area** | `Local interconnect minimum area < 0.0561um^2 (li.6)` | a shape smaller than this lifts off or doesn't fill |

Once you can sort a message into one of those four kinds, you know which kind of edit fixes it:
make the shape wider, move it away, make the shape *around* it bigger, or make it bigger overall.

## Iterating to a clean layout

The reference inverter in Lab 03 wasn't drawn correctly the first time. Its first version had 62
violations across seven distinct rules: contacts too close to the edges of their diffusion, li
exactly the size of the contacts under it, a poly gate stripe narrower than the contact meant to
land on it, and taps with no overhang. The second version had zero.

It took two iterations, and that wasn't because the first attempt was careless. Nobody can hold
thirty enclosure rules in their head, and we don't expect you to. You draw what's obviously
right, the checker names the places where you were wrong, and each rule name tells you which
number to change.

That's why Lab 02 comes before Lab 03: you meet five real violations on somebody else's layout,
where being wrong costs you nothing, before you meet them on your own.

## Fixing by rule

The worst habit in layout is nudging shapes a little at a time until the markers go away. It
does work eventually, but it takes ten times as long and teaches you nothing, and the layout it
produces is usually right only by accident, so a single edit can make it wrong again.

Instead, take the rule name and number from the Marker Database Browser, look the number up,
change the geometry so that it satisfies the rule with a comfortable margin, and run the check
again.

The [DRC error decoder](../reference/drc-error-decoder.md) lists every rule this course can make you
hit, with its number and the fix.
