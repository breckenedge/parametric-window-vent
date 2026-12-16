# Parametric window vent

A two-piece OpenSCAD vent for a window with a screen. The outdoor plate has
integrated, downward-facing louvers. The indoor plate transitions from the
full louver opening to a round hose connection. Six M4 bolts clamp the plates
around an optional sheet of closed-cell foam.

## Check the fit

Both plates measure **150 × 170 mm** by default. Measure your hose's inside
diameter before choosing `spigot_od`. The 3″ and 4″ labels are nominal.

| Hose connection OD | Louver opening (W × H) | Slots | Indoor projection from plate face |
| --- | --- | --- | --- |
| 75 mm | 79 × 78 mm | 6 | 52 mm |
| 100 mm | 104 × 104 mm | 8 | 58 mm |

The louvers project **22 mm from the outdoor face**. A 25.4 mm gap leaves
3.4 mm of clearance if measured from that face. If you measure from the back
of the outdoor plate, include its 2.4 mm thickness too, leaving only 1 mm.
Allow for screen flex.

## Configure and print

1. Open [window-vent.scad](window-vent.scad) in OpenSCAD and show the Customizer.
2. Select `spigot_od` and adjust the dimensions below. All lengths are in mm.
   Use `part = assembly` to check fit or `section` to inspect the air passage.
3. Select `indoor_plate` and `outdoor_plate` separately, or use `print_layout`
   for both on a bed with at least 308 × 170 mm of usable space before margins.
4. Render with **F6** and export the selected geometry for your slicer.
   Keep both flat insulation faces on the bed, with the tube and louvers
   pointing up. The default geometry is designed to print without supports.

| Setting | Default | What it controls |
| --- | ---: | --- |
| `width`, `height` | 150, 170 | Overall plate dimensions |
| `insulation_thickness` | 6 | Compressed foam thickness in the assembly. Use 0 to omit it. |
| `max_louver_depth` | 22 | Projection toward the screen |
| `pitch`, `drop` | 13, 19 | Blade spacing and vertical fall toward the screen |
| `blade_count` | 5 | Minimum slot count. The model adds slots to fit the hose. |
| `spigot_length` | 32 | Round section, including 5 mm for the bead and lead-in |
| `bead` | 0.6 | Radial rise at the hose tip. Use 0 for a straight fit. |

Keep `pitch < drop <= max_louver_depth` for rain overlap and a blade overhang
of at most 45° from vertical. Use the same settings for both plates and the foam.

## Hardware and assembly

For the default 6 mm compressed foam layer, use six of each item.

- M4 × 16 mm stainless steel bolts, standard 0.7 mm thread pitch
- M4 hex nuts, 7 mm across flats
- M4 sealing washers for the outdoor face

You'll also need a hose clamp sized for the fitted hose and, optionally,
closed-cell foam sheet. Check bolt engagement if you change foam or washer thickness.

1. Select `insulation_template` for the 2D foam cutting pattern. Cut the
   rounded rectangular opening and six bolt holes at actual size.
2. Seat the nuts in the shallow hex pockets on the hose side of the indoor plate.
3. Sandwich the foam between the flat faces. Orient the louvers so their
   outer edges point **down toward the screen**.
4. Fit the sealing washers under the bolt heads outdoors. Tighten evenly
   into the captive nuts. Seal around the opening and bolts, leaving the
   sloped bottom sill clear to drain.
5. Slide the hose over the bead and tighten the clamp on the straight section
   behind it. The default tube provides 27 mm of straight clamping space.

The louvers shed rain, but wind-driven spray can still enter. The design
hasn't been physically rain-tested. Check for leaks after installation.
