# Experimental generators

Generators here are not loaded by Hardware Forge (it only reads the `generators/` folder).
They are kept for reference and future work.

## 03_bearings.scad — print-in-place ball and roller bearings

Retired from the main list in v1.4.0 after test prints failed on a typical FDM printer:
rollers were knocked over mid-print, balls fell out of the races after printing, and
balls printed on a breakaway support ring fused to each other.

This copy includes every fix made during testing (all rolling elements start on the bed,
clean single-shape raceway cuts, deeper race lips, maximum element count). The open problems
are the 0.3 mm gap between neighboring balls (too small; they fused) and small elements
being knocked over. Larger sizes (6004 or a custom 20 × 50 × 10 mm) have the best chance.

For a working bearing, use a metal one: the Wheels & Pulleys generator (03) has press-fit
pockets for 608, 625, 623, 688, MR105, 6000 and 6001 bearings.

To try it, copy the file into `generators/`.
