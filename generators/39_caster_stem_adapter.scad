// @title Caster Stem Tube Adapters
// @group Knobs, Handles & Repair Parts
// A plug that presses into the end of a cart or chair leg tube and holds a caster's stem (or its bushing
// sleeve). Fits round, oval (squished) and square tubes; crush ribs lock it in the tube, and a collar under
// the leg can add height for a stem that's too long. Prints collar-down with no supports. PETG recommended.
include <BOSL2/std.scad>

/* [1. Tube (Inside of the Leg)] */
// Tube Shape [oval:Oval / Squished Round, round:Round, square:Square / Rectangular]
tube_shape = "oval";

// Inside Size — Wide Way (mm) [12:12 mm, 13:13 mm, 14:14 mm, 15:15 mm (Default), 16:16 mm, 17.5:17.5 mm (11/16"), 19:19 mm (3/4"), 22:22 mm (7/8"), 25.4:25.4 mm (1")]
tube_major = 15.0;

// Inside Size — Narrow Way (mm) @show_if(tube_shape=oval|square) [11:11 mm, 12:12 mm, 13.1:13.1 mm (Default), 14:14 mm, 15:15 mm, 17.5:17.5 mm (11/16"), 19:19 mm (3/4"), 22:22 mm (7/8"), 25.4:25.4 mm (1")]
tube_minor = 13.1;

// Square Tube Inside Corner Radius (mm) @show_if(tube_shape=square) [0.5:0.5 mm, 1:1 mm (Default), 2:2 mm, 3:3 mm]
tube_corner = 1.0;

// How Deep It Goes Into the Tube (mm) [16:16 mm (5/8"), 20:20 mm (13/16"), 24:24 mm (15/16" — Default), 30:30 mm (1-3/16"), 38:38 mm (1-1/2")]
insert_depth = 24;

/* [2. Caster Stem] */
// What the Hole Holds [9.4:9.4 mm Bushing Sleeve (Default), 7.9:5/16" Stem (7.9 mm), 9.5:3/8" Stem (9.5 mm), 10:10 mm Stem, 11.1:7/16" Grip-Ring Stem (11.1 mm), 12:12 mm Stem, 12.7:1/2" Stem (12.7 mm)]
bore_d = 9.4;

// Hole Fit [press:Press Fit (Tight, −0.05 mm), snug:Snug (Slides In Firmly, +0.10 mm), free:Free (Turns Easily, +0.30 mm)]
bore_fit = "press";

/* [3. Grip in the Tube] */
// Clearance on the Part Inside the Tube (mm, Total) [0.2:0.2 mm (Tight), 0.3:0.3 mm (Default), 0.4:0.4 mm, 0.6:0.6 mm (Loose / Rough Tube)]
body_clear = 0.30;

// How Tight the Ribs Grip (mm of Squeeze, Total) [0:No Ribs, 0.1:0.1 mm (Light), 0.2:0.2 mm (Default), 0.3:0.3 mm, 0.5:0.5 mm (Hard Grip)]
rib_interference = 0.20;

// Number of Ribs [4:4, 6:6 (Default), 8:8]
rib_count = 6;

/* [4. Collar & Height] */
// Collar Diameter — Sits Under the Leg (mm) [16:16 mm, 18.5:18.5 mm (Default), 20:20 mm, 22:22 mm, 25:25 mm (1"), 28:28 mm]
collar_d = 18.5;

// Collar Height — Raises the Leg (mm) [2:2 mm (Just a Lip), 6:6 mm (1/4"), 9.5:9.5 mm (3/8"), 12.5:12.5 mm (Default), 19:19 mm (3/4"), 25.4:25.4 mm (1")]
collar_h = 12.5;

/* [5. How Many] */
// How Many to Print [1:1 (Test Print), 2:2, 4:4 (Default — a Cart), 5:5 (Office Chair), 6:6, 8:8]
qty = 4;

/* [Hidden] */
$fn = 72;
eps = 0.01;
RIB_W = 1.2;                              // rib width
FIT = bore_fit == "press" ? -0.05 : bore_fit == "snug" ? 0.10 : 0.30;
BORE = bore_d + FIT;
MAJ = tube_major - body_clear;            // body, wide way
MIN_ = (tube_shape == "round" ? tube_major : tube_minor) - body_clear;
RIB_MAJ = tube_major + rib_interference;  // rib tips, wide way
RIB_MIN = (tube_shape == "round" ? tube_major : tube_minor) + rib_interference;
CH = 0.8;                                 // collar-to-body taper (narrows upward: no overhang)
TOP_CH = 2.0;                             // lead-in at the top of the body
TOTAL = collar_h + insert_depth;
WALL = min(MAJ, MIN_) / 2 - BORE / 2;     // thinnest wall around the hole
function to_in(mm) = str(round(mm / 25.4 * 100) / 100, "\"");
function r2(x) = round(x * 100) / 100;

// the tube's inside outline, grown by d (negative = smaller)
module tube_2d(maj, mn) {
    if (tube_shape == "square") rect([maj, mn], rounding = max(0.01, min(tube_corner, min(maj, mn) / 2 - 0.01)));
    else scale([1, mn / maj]) circle(d = maj);
}

module adapter() {
    difference() {
        union() {
            // collar (on the bed), then a short taper in to the body
            cylinder(h = collar_h - CH, d = collar_d);
            translate([0, 0, collar_h - CH]) hull() {
                cylinder(h = eps, d = collar_d);
                translate([0, 0, CH - eps]) linear_extrude(eps) tube_2d(MAJ, MIN_);
            }
            // body, with a lead-in taper at the top
            translate([0, 0, collar_h]) {
                linear_extrude(insert_depth - TOP_CH) tube_2d(MAJ, MIN_);
                translate([0, 0, insert_depth - TOP_CH]) hull() {
                    linear_extrude(eps) tube_2d(MAJ, MIN_);
                    translate([0, 0, TOP_CH - eps]) linear_extrude(eps) tube_2d(MAJ - 0.8, MIN_ - 0.8);
                }
                // crush ribs: they stop short of the top so the adapter starts into the tube easily
                if (rib_interference > 0)
                    linear_extrude(insert_depth - TOP_CH - 0.5) intersection() {
                        tube_2d(RIB_MAJ, RIB_MIN);
                        for (i = [0 : rib_count - 1]) rotate(i * 360 / rib_count + (tube_shape == "square" ? 45 : 0))
                            translate([0, -RIB_W / 2]) square([max(RIB_MAJ, RIB_MIN), RIB_W]);
                    }
            }
        }
        // the hole, right through, with a lead-in chamfer at the bottom
        translate([0, 0, -1]) cylinder(h = TOTAL + 2, d = BORE);
        translate([0, 0, -eps]) cylinder(h = 1.2, d1 = BORE + 1.0, d2 = BORE);
        translate([0, 0, TOTAL - 0.8 + eps]) cylinder(h = 0.8, d1 = BORE, d2 = BORE + 0.8);
    }
}

// ------------------------------------------------------------------ plate
COLS = ceil(sqrt(qty));
PITCH = max(collar_d, RIB_MAJ, RIB_MIN) + 4;
for (i = [0 : qty - 1]) translate([(i % COLS) * PITCH, floor(i / COLS) * PITCH, 0]) adapter();

// ------------------------------------------------------------------ spec, warnings, shopping list
SHAPE = tube_shape == "round" ? str(tube_major, " mm round") :
        str(tube_major, " × ", tube_shape == "round" ? tube_major : tube_minor, " mm ", tube_shape == "square" ? "square" : "oval");
echo(str("[PARTS] ", join_names()));
function join_names() = qty == 1 ? "Adapter" : str_join([for (i = [1 : qty]) str("Adapter ", i)], ",");
echo(str("[SPEC] Caster adapter for a ", SHAPE, " tube (", to_in(tube_major), " inside), goes in ", insert_depth, " mm (", to_in(insert_depth),
         ")  |  Hole ", r2(BORE), " mm for a ", bore_d, " mm ", bore_d == 9.4 ? "bushing sleeve" : "stem", " (", bore_fit, " fit)  |  Collar ", collar_d, " × ", collar_h,
         " mm (", to_in(collar_h), " added height)  |  ", r2(TOTAL), " mm (", to_in(TOTAL), ") tall, ", qty, " on the plate  |  Prints collar-down, no supports; PETG recommended"));
if (WALL <= 0) echo("[SPEC] WARNING: The stem is bigger than the tube's inside: this tube can't take this stem.");
else if (WALL < 1.2) echo(str("[SPEC] WARNING: Only ", r2(WALL), " mm of wall around the hole: the tube is too small for this stem."));
else if (WALL < 1.5) echo(str("[SPEC] WARNING: The wall around the hole is thin (", r2(WALL), " mm): use 100% infill or more walls."));
if (collar_d < max(tube_major, tube_shape == "round" ? tube_major : tube_minor) + 1.5)
    echo("[SPEC] WARNING: The collar is barely wider than the tube's inside, so the leg may not sit on it: make the collar wider than the tube's outside.");
if (tube_shape != "round" && tube_minor > tube_major) echo("[SPEC] WARNING: The narrow way is bigger than the wide way; swap them.");
if (insert_depth < 1.5 * tube_major) echo("[SPEC] WARNING: A short plug in a wide tube can wobble; go deeper if the tube allows.");
echo(str("[BOM] ", qty, "|Caster with a ", bore_d == 9.4 ? "stem and 9.4 mm bushing sleeve" : str(bore_d, " mm stem"), "|buy|Measure the stem before printing||"));
