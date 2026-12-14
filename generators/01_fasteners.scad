// @title Fasteners (Bolts, Nuts, Washers & Pins)
// @group Fasteners & Shop Hardware
// =====================================================================
//  01_FASTENERS.SCAD — Powered by the Split & Fold Bolt Engine
//  Strong bolts printed lying on the plate (M3 - M24, or any custom diameter), nuts, acorn nuts,
//  washers, threaded-end rods & optional tools!
// =====================================================================

/* [1. Bolt & Fastener Style] */
// Select Printing Style [split:Split & Fold Bolt (Two Halves Joined by Head Hinge — Strongest!), flat:Flat-Sided One-Piece Lying Bolt, upright:Upright One-Piece Bolt (Stands on Its Head — Round, No Seams, Best for Big Bolts)]
bolt_style = "split";

// Which Part(s) to Generate [both:Bolt + Nut (+ Washers per Setting Below), full_set:Bolt + Nut + 2 Washers (One Each Side), bolt:Bolt Only, nut:Nut Only, washer:Washer Only, tool_only:Matching Installation Tool Only, rod:Threaded-End Rod Only (Plain Rod + Thread on One or Both Ends), rod_set:Threaded-End Rod + a Nut on Each Threaded End (+ Washers), pin_clip:Axle Pin + Retaining Clip (No Threads), pin:Axle Pin Only, clip:Retaining Clip Only]
part = "both";

// Include Matching Installation Tool on Build Plate (Allen Key / Wrench — Optional!)
include_tool = false;

/* [2. Thread Size & Type] */
// Thread Profile Type [print:Print Thread — Coarse & Deep Teeth (Recommended for 3D Printing!), iso:Standard Thread — Fits Real Metal Nuts & Bolts (ISO Metric / UNC Inch)]
thread_type = "print";

// Measurement System [metric:Metric, imperial:Inch (UNC)]
unit_system = "metric";

// Metric Size [M3:M3, M4:M4, M5:M5, M6:M6, M8:M8, M10:M10, M12:M12, M14:M14, M16:M16, M20:M20, M24:M24, custom:Custom Diameter (Any Size — Type It Below)] @show_if(unit_system=metric)
size = "M8";

// Inch Size (UNC Coarse) [#4-40:#4-40, #6-32:#6-32, #8-32:#8-32, #10-24:#10-24, 1/4-20:1/4"-20, 5/16-18:5/16"-18, 3/8-16:3/8"-16, 7/16-14:7/16"-14, 1/2-13:1/2"-13, 5/8-11:5/8"-11, 3/4-10:3/4"-10, custom:Custom Diameter (Any Size — Type It Below)] @show_if(unit_system=imperial)
size_imperial = "1/4-20";

// Custom Diameter (mm) — Pitch, Thread Depth, Head, Nut, Washer & Tool Scale From the Nearest ISO Size [1.6:1.6 mm, 2:2 mm, 2.5:2.5 mm, 7:7 mm, 9:9 mm, 11:11 mm, 17.3:17.3 mm, 18:18 mm, 22:22 mm, 27:27 mm, 30:30 mm, 36:36 mm, 42:42 mm, 48:48 mm, 64:64 mm, 80:80 mm, 100:100 mm, 150:150 mm] @show_if(unit_system=metric, size=custom)
custom_diameter = 30;

// Custom Diameter (Inch) — Type a Decimal or a Fraction (7/8, 1-1/4); Scales From the Nearest UNC Size [0.125:1/8", 0.1875:3/16", 0.875:7/8", 1:1", 1.125:1-1/8", 1.25:1-1/4", 1.5:1-1/2", 2:2", 3:3", 4:4", 6:6"] @show_if(unit_system=imperial, size_imperial=custom)
custom_diameter_in = 1;

// Thread Direction [right:Right-Hand (Standard), left:Left-Hand (Reverse)]
thread_hand = "right";

// Custom Pitch Override in mm (0 = Automatic Print Thread or ISO Coarse Pitch)
custom_pitch = 0;

// Custom Threads per Inch (TPI) Override (0 = Automatic; the mm Pitch Override Wins If Both Are Set) @show_if(unit_system=imperial)
custom_tpi = 0;

/* [3. Bolt Head & Length] */
// Head Type [hex:Hex Head (Wrench Flats), socket:Socket Head (Allen Key), knurled:Knurled Thumb Wheel (Hand Grip), none:No Head (Threaded Stud / Rod)] @show_if(part=both|full_set|bolt|tool_only)
head_type = "hex";

// Unthreaded Shank Length (mm) — Smooth Section Next to the Head [0:0 mm (Fully Threaded), 2:2 mm, 5:5 mm, 8:8 mm, 10:10 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm] @show_if(part=both|full_set|bolt, unit_system=metric)
unthreaded_length = 0;

// Threaded Length (mm) — Total Bolt Length = Unthreaded + Threaded [6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 16:16 mm, 20:20 mm, 25:25 mm, 30:30 mm, 35:35 mm, 40:40 mm, 50:50 mm, 60:60 mm, 75:75 mm, 100:100 mm] @show_if(part=both|full_set|bolt, unit_system=metric)
threaded_length = 30;

// Bolt Length Under the Head (Inch) [0.375:3/8", 0.5:1/2", 0.625:5/8", 0.75:3/4", 1:1", 1.25:1-1/4", 1.5:1-1/2", 1.75:1-3/4", 2:2", 2.5:2-1/2", 3:3", 3.5:3-1/2", 4:4"] @show_if(part=both|full_set|bolt, unit_system=imperial)
inch_length = 1;

// Smooth Shank Next to the Head (Inch) [0:None (Fully Threaded), 0.25:1/4", 0.5:1/2", 0.75:3/4", 1:1", 1.5:1-1/2", 2:2"] @show_if(part=both|full_set|bolt, unit_system=imperial)
inch_shank = 0;

// Add Washer Thickness to the Unthreaded Length (Each Washer Above Lengthens the Smooth Section, So Threads Still Start Where You Set Them) @show_if(part=both|full_set|bolt)
add_washer_thickness = false;

// Chamfer Bolt Tip (Makes Starting the Nut Easier)
chamfer_tip = true;

/* [4. Threaded-End Rod] */
// Rod Diameter (mm) — the Plain Part, Any Size (e.g. 17.3); Inches Work Too [0:Same as the Thread, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 16:16 mm, 17.3:17.3 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm] @show_if(part=rod|rod_set)
rod_diameter = 0;

// Rod Length Overall, Threads Included (mm) [30:30 mm, 50:50 mm, 75:75 mm, 100:100 mm, 150:150 mm, 200:200 mm, 250:250 mm, 300:300 mm] @show_if(part=rod|rod_set)
rod_length = 100;

// Threaded Ends [one:One End, both:Both Ends] @show_if(part=rod|rod_set)
rod_ends = "one";

// Thread Length at Each Threaded End (mm) [0:Auto (1.5× the Thread Diameter), 8:8 mm, 10:10 mm, 12:12 mm, 16:16 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm, 75:75 mm] @show_if(part=rod|rod_set)
rod_thread_length = 0;

/* [5. Split & Fold Hinge Settings] */
// Split Hinge Thickness in mm (2-3 Layers) [0.4:0.4 mm (PLA), 0.6:0.6 mm (Default / PETG), 0.8:0.8 mm (Heavy)] @show_if(bolt_style=split)
hinge_thickness = 0.6;

// Gap Between the Two Halves in mm (= Hinge Length) [1.5:1.5 mm, 2.0:2.0 mm (Default), 3.0:3.0 mm] @show_if(bolt_style=split)
hinge_gap = 2.0;

// Flatten Top of Each Split Half — Threaded Part Only; the Smooth Shank Stays Round (% of Diameter — Removes Top Blobs) [8:8%, 12:12% (Default), 15:15%, 20:20%] @show_if(bolt_style=split)
split_top_cut = 12;

// Flat Mode: Top & Bottom Cut (% of Diameter) [10:10%, 15:15% (Default), 20:20%, 25:25%] @show_if(bolt_style=flat)
flat_cut = 15;

/* [6. Nut & Washer Options] */
// Nut Style [hex:Standard Hex Nut, acorn:Acorn / Cap Nut (Domed Closed End — Covers the Bolt Tip), knurled:Knurled Thumb Nut (Tighten by Hand — No Tools), knurled_acorn:Knurled Acorn Thumb Nut (Hand-Tighten + Domed Cap)]
nut_style = "hex";

// Nut Height in mm (0 = ISO Standard Height)
nut_height = 0;

// Countersink Thread Entry on Both Sides of Nut
chamfer_nut = true;

// Washers per Bolt [0:0 (No Washers), 1:1 Washer (Under the Head or the Nut), 2:2 Washers (One Under the Head, One Under the Nut)] @show_if(part=both|bolt|washer|rod_set)
washers_per_bolt = 1;

// Washer Size [standard:Standard Flat Washer (ISO 7089), fender:Fender / Large Washer (DIN 9021 — About 3× the Bolt Size), custom:Custom Outer Diameter]
washer_size = "standard";

// Custom Washer Outer Diameter (mm) [10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm] @show_if(washer_size=custom)
washer_custom_od = 20;

// Washer Hole Fit [auto:Auto (Snug on the Printed Bolt in This Set; Standard for Washer Only), snug:Snug on a Printed Bolt, standard:Standard (Fits a Metal Bolt)]
washer_fit = "auto";

// Washer Shape [round:Round Washer, square:Square Plate Washer]
washer_shape = "round";

/* [7. Axle Pin & Retaining Clip] */
// Pin Head [round:Round Flat Head (Clevis Pin), none:Headless (Retainer at Both Ends)] @show_if(part=pin_clip|pin)
pin_head = "round";

// Axle Pin Grip Length (mm) — Space Between the Head and the Retainer [5:5 mm, 10:10 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 35:35 mm, 40:40 mm, 50:50 mm, 60:60 mm, 75:75 mm, 100:100 mm] @show_if(part=pin_clip|pin)
pin_grip_length = 20;

// How the Pin Is Held In [groove:Groove + Printed Snap-On Clip, cross_hole:Cross Hole for Filament / Cotter Pin / R-Clip (5 mm+ Pins)] @show_if(part=pin_clip|pin)
pin_retainer = "groove";

// Clips per Pin [1:1 Clip, 2:2 Clips (1 Spare / Headless Pin)] @show_if(part=pin_clip|clip)
clips_per_pin = 1;

/* [8. Print Clearance, Quantity & Bed] */
// Clearance Mode [auto:Auto (Scaled to Thread Size — Recommended), manual:Manual Clearance]
clearance_mode = "auto";

// Auto Fine-Tune Clearance (+ Looser, - Tighter) [-0.15:-0.15 mm, -0.1:-0.10 mm, -0.05:-0.05 mm, 0:0.00 mm (Default), 0.05:+0.05 mm, 0.1:+0.10 mm, 0.2:+0.20 mm] @show_if(clearance_mode=auto) @fit(free,2,signed)
clearance_tweak = 0;

// Manual Bolt Clearance (mm) @show_if(clearance_mode=manual) @fit(free,2)
bolt_clearance = 0.4;

// Manual Nut Clearance (mm) @show_if(clearance_mode=manual) @fit(free,2)
nut_clearance = 0.4;

// Extra Clearance for Allen Key Socket (mm) @fit(free,2)
socket_clearance = 0.2;

// Quantity of Sets to Print [1:1 Set, 2:2 Sets, 4:4 Sets, 6:6 Sets, 10:10 Sets]
quantity = 1;

// Nuts per Bolt (per Threaded End on a Rod) [1:1 Nut, 2:2 Nuts (Nut + Jam Nut)]
nuts_per_bolt = 1;

// Print Bed Size (mm) — Only for the "Won't Fit" Warning @bed(min) [180:180 mm (Mini Printers), 220:220 mm (Ender 3 Class), 256:256 mm (Bambu X1 / P1 / A1), 300:300 mm, 350:350 mm]
bed_size = 256;

/* [Hidden] */
washer_outer = 0;
washer_thickness = 0;
washer_hole_clearance = 0.2;
washer_corner_radius = 1;
columns = 0;
quality = 64;
spacing = 6;
eps = 0.01;
// Thread-fit self test (tools/check_thread_fit.py): "" = normal plate; "bolt" = the round bolt (or rod) standing up;
// "nut" = the nut screwed onto it, in place; "interference" = where they overlap (should be empty);
// "offset" = the same with the nut half a turn out of step (must NOT be empty: proves the test sees collisions)
fit_test = "";

IMP = unit_system == "imperial";
SIZE_REQ = IMP ? size_imperial : size;

// [name, major dia, pitch, nut across flats, nut height, hex head height, socket key across flats]
table_mm = [
  ["M3",  3,  0.5,  5.5,  2.4,  2.0,  2.5],
  ["M4",  4,  0.7,  7,    3.2,  2.8,  3  ],
  ["M5",  5,  0.8,  8,    4.7,  3.5,  4  ],
  ["M6",  6,  1.0,  10,   5.2,  4.0,  5  ],
  ["M8",  8,  1.25, 13,   6.8,  5.3,  6  ],
  ["M10", 10, 1.5,  16,   8.4,  6.4,  8  ],
  ["M12", 12, 1.75, 18,   10.8, 7.5,  10 ],
  ["M14", 14, 2.0,  21,   12.8, 8.8,  12 ],
  ["M16", 16, 2.0,  24,   14.8, 10.0, 14 ],
  ["M20", 20, 2.5,  30,   18.0, 12.5, 17 ],
  ["M24", 24, 3.0,  36,   21.5, 15.0, 19 ]
];
// UNC coarse: pitch = 25.4 / threads per inch; nut and key sizes are the standard inch ones, in mm
table_in = [
  ["#4-40",   2.845, 0.635, 6.35,  2.38,  2.0,  2.38],
  ["#6-32",   3.505, 0.794, 7.94,  2.78,  2.4,  2.78],
  ["#8-32",   4.166, 0.794, 8.73,  3.18,  2.8,  3.57],
  ["#10-24",  4.826, 1.058, 9.53,  3.18,  3.2,  3.97],
  ["1/4-20",  6.35,  1.27,  11.11, 5.56,  4.4,  4.76],
  ["5/16-18", 7.938, 1.411, 12.7,  6.75,  5.6,  6.35],
  ["3/8-16",  9.525, 1.588, 14.29, 8.33,  6.4,  7.94],
  ["7/16-14", 11.11, 1.814, 17.46, 9.53,  7.5,  9.53],
  ["1/2-13",  12.7,  1.954, 19.05, 11.11, 8.0,  9.53],
  ["5/8-11",  15.875,2.309, 23.81, 13.89, 9.9,  12.7],
  ["3/4-10",  19.05, 2.54,  28.58, 16.27, 11.9, 15.88]
];

// Fender washers, DIN 9021: [hole, outer diameter, thickness] for M3 ... M24
fender_mm = [
  [3.2,  9, 0.8], [4.3, 12, 1.0], [5.3, 15, 1.2], [6.4, 18, 1.6],
  [8.4, 24, 2.0], [10.5, 30, 2.5], [13, 37, 3.0], [15, 44, 3.0],
  [17,  50, 3.0], [22, 60, 4.0], [26, 72, 5.0]
];

washer_mm = [
  [3.2,  7,  0.5], [4.3,  9,  0.8], [5.3, 10, 1.0], [6.4, 12, 1.6],
  [8.4, 16,  1.6], [10.5, 20, 2.0], [13,  24, 2.5], [15,  28, 2.5],
  [17,  30,  3.0], [21,  37, 3.0], [25,  44, 4.0]
];
// SAE flat washers and inch fender washers, for #4 ... 3/4"
washer_in = [
  [3.2, 7.9, 0.8], [4.0, 9.5, 0.8], [4.8, 11.1, 1.2], [5.6, 12.7, 1.2], [7.1, 15.9, 1.6], [8.7, 17.5, 1.6],
  [10.3, 20.6, 1.6], [11.9, 23.8, 1.6], [13.5, 27.0, 2.4], [16.7, 33.3, 2.4], [20.6, 37.3, 3.0]
];
fender_in = [
  [3.2, 12.7, 0.8], [4.0, 19.0, 0.8], [4.8, 19.0, 0.9], [5.6, 25.4, 1.0], [7.1, 25.4, 1.6], [8.7, 31.8, 1.6],
  [10.3, 38.1, 1.6], [11.9, 38.1, 1.6], [13.5, 50.8, 2.0], [16.7, 50.8, 2.4], [20.6, 63.5, 2.4]
];

// Reference sizes outside the menu, used only to scale custom diameters from the nearest standard size.
// Same columns as above, then [washer hole, OD, thickness] and [fender hole, OD, thickness] (close to ISO / ASME).
ref_mm_small = [
  ["M1.6", 1.6, 0.35, 3.2, 1.3, 1.1, 1.5, [1.7, 4, 0.3],  [1.7, 5, 0.3]],
  ["M2",   2,   0.4,  4,   1.6, 1.4, 1.5, [2.2, 5, 0.3],  [2.2, 6, 0.3]],
  ["M2.5", 2.5, 0.45, 5,   2.0, 1.7, 2,   [2.7, 6, 0.5],  [2.7, 8, 0.5]]
];
ref_mm_big = [
  ["M30", 30, 3.5, 46, 25.6, 18.7, 22, [31, 56, 4],   [33, 92, 6]],
  ["M36", 36, 4.0, 55, 31,   22.5, 27, [37, 66, 5],   [39, 110, 8]],
  ["M42", 42, 4.5, 65, 34,   26,   32, [43, 78, 8],   [45, 125, 8]],
  ["M48", 48, 5.0, 75, 38,   30,   36, [50, 92, 8],   [52, 145, 8]],
  ["M56", 56, 5.5, 85, 45,   35,   41, [58, 105, 10], [62, 160, 10]],
  ["M64", 64, 6.0, 95, 51,   40,   46, [66, 115, 10], [70, 180, 10]]
];
ref_in_small = [
  ["#0-80", 1.524, 0.3175, 3.97, 1.19, 1.0, 1.27, [1.8, 4.8, 0.5], [1.8, 6.4, 0.5]],
  ["#2-56", 2.184, 0.4536, 4.76, 1.59, 1.5, 1.98, [2.4, 6.4, 0.5], [2.4, 9.5, 0.8]]
];
ref_in_big = [
  ["7/8-9",     22.225, 2.822, 33.34, 19.05, 14.3, 17.46, [23.8, 44.5, 3.4], [23.8, 76.2, 3.0]],
  ["1-8",       25.4,   3.175, 38.1,  21.8,  17.1, 19.05, [27.0, 50.8, 3.4], [27.0, 76.2, 3.0]],
  ["1-1/4-7",   31.75,  3.629, 47.6,  27.0,  21.4, 22.23, [33.3, 63.5, 4.2], [33.3, 88.9, 3.4]],
  ["1-1/2-6",   38.1,   4.233, 57.2,  32.5,  25.4, 25.4,  [39.7, 76.2, 4.2], [39.7, 101.6, 4.0]],
  ["2-4.5",     50.8,   5.644, 76.2,  43.7,  34.9, 38.1,  [54, 108, 5.5],    [54, 127, 5.0]],
  ["3-4",       76.2,   6.35,  114.3, 65.1,  51,   57.15, [80, 159, 7],      [80, 190, 7]],
  ["4-4",       101.6,  6.35,  152.4, 86.5,  68,   76.2,  [105, 210, 8],     [105, 250, 8]]
];
function hf_join_rows(t, w, f) = [for (i = [0 : len(t) - 1]) concat(t[i], [w[i], f[i]])];
REF = IMP ? concat(ref_in_small, hf_join_rows(table_in, washer_in, fender_in), ref_in_big)
          : concat(ref_mm_small, hf_join_rows(table_mm, washer_mm, fender_mm), ref_mm_big);

// "M7" or "M17.3" (as other generators link here) -> 7 or 17.3; anything else -> undef
function hf_num_from(s, i, v, d) =
  i >= len(s) ? v :
  s[i] == "." ? (d == 0 ? hf_num_from(s, i + 1, v, 0.1) : undef) :
  (ord(s[i]) >= 48 && ord(s[i]) <= 57) ? (d == 0 ? hf_num_from(s, i + 1, v * 10 + ord(s[i]) - 48, 0)
                                                 : hf_num_from(s, i + 1, v + (ord(s[i]) - 48) * d, d / 10)) : undef;
function hf_metric_d(s) = (is_string(s) && len(s) > 1 && (s[0] == "M" || s[0] == "m")) ? hf_num_from(s, 1, 0, 0) : undef;

STD_I   = [for (i = [0 : len(REF) - 1]) if (REF[i][0] == SIZE_REQ) i][0];
MENU_I  = [for (i = [0 : len(REF) - 1]) if (REF[i][0] == (IMP ? "1/4-20" : "M8")) i][0];   // fallback
CUSTOM_REQ = SIZE_REQ == "custom";
D_TYPED = CUSTOM_REQ ? (IMP ? custom_diameter_in * 25.4 : custom_diameter)
        : (is_undef(STD_I) && !IMP) ? hf_metric_d(SIZE_REQ) : undef;
CUSTOM  = !is_undef(D_TYPED) && D_TYPED > 0;
D_RAW   = CUSTOM ? D_TYPED : REF[is_undef(STD_I) ? MENU_I : STD_I][1];
D_CAPPED = CUSTOM && (D_RAW < 1 || D_RAW > 300);
D       = CUSTOM ? max(1, min(300, D_RAW)) : D_RAW;
// nearest standard size (for a menu size, that size itself); a custom size scales from it by D / its diameter
NEAR_I  = CUSTOM ? let (dd = [for (r = REF) abs(r[1] - D)], m = min(dd)) [for (i = [0 : len(REF) - 1]) if (dd[i] == m) i][0]
                 : (is_undef(STD_I) ? MENU_I : STD_I);
row     = REF[NEAR_I];
KS      = CUSTOM ? D / row[1] : 1;
function hf_r(x, step) = round(x / step) * step;
EXACT_REF = CUSTOM && abs(KS - 1) < 0.0005;                      // typed a standard size, e.g. 7/8" -> 7/8-9
SCALED  = CUSTOM && !EXACT_REF;
SIZE    = EXACT_REF ? row[0] : CUSTOM ? (IMP ? str(hf_r(D / 25.4, 0.0001), "\" custom") : str("Ø", hf_r(D, 0.01), " mm custom")) : row[0];

PRINT_THREAD = thread_type == "print";
P_ISO   = SCALED ? max(0.2, hf_r(row[2] * KS, 0.01)) : row[2];
// Print thread: about a quarter of the diameter (as always for M3 ... M24); tiny custom sizes a third; above 24 mm
// twice the scaled ISO pitch, so a 150 mm thread isn't a 37 mm corkscrew.
P_PRINT = CUSTOM && D < 3 ? max(0.25, hf_r(D / 3, 0.05))
        : D <= 24 ? max(1, round(D * 0.25 * 4) / 4)
        : hf_r(2 * P_ISO, 0.25);
P_ASKED = custom_pitch > 0 ? custom_pitch : (IMP && custom_tpi > 0) ? 25.4 / custom_tpi : (PRINT_THREAD ? P_PRINT : P_ISO);
P_MAX   = 0.45 * D;                      // deeper than that eats the core
P       = min(P_ASKED, P_MAX);
S       = SCALED ? hf_r(row[3] * KS, 0.1) : row[3];
NUT_H   = nut_height > 0 ? nut_height : (SCALED ? hf_r(row[4] * KS, 0.1) : row[4]);
HEAD_K  = SCALED ? hf_r(row[5] * KS, 0.1) : row[5];
// Allen key: a custom size rounds to the nearest 0.5 mm (metric) or 1/64" (inch), like real keys
KEY     = SCALED ? max(0.7, IMP ? hf_r(row[6] * KS, 25.4 / 64) : hf_r(row[6] * KS, 0.5)) : row[6];
LEFT    = thread_hand == "left";
// more facets on big threads, so a 150 mm bolt isn't visibly faceted (the menu sizes keep the usual 64)
N       = D > 24 ? min(160, 4 * ceil(quality * sqrt(D / 24) / 4)) : quality;
KNURL_D = max(12.0, D * 2.2);
KNURL_H = max(5.5, HEAD_K * 1.35);

IS_ROD  = part == "rod" || part == "rod_set";
W_COUNT = (part == "full_set") ? 2 : washers_per_bolt;                                                  // washers in this set
W_REF   = row[washer_size == "fender" ? 8 : 7];                                                           // [hole, OD, thickness]
// a custom size keeps the reference washer's hole clearance (scaled) and scales its OD and thickness
W_ROW_SEL = SCALED ? [D + (W_REF[0] - row[1]) * KS, hf_r(W_REF[1] * KS, 0.1), hf_r(W_REF[2] * KS, 0.1)] : W_REF;
WT_ONE  = washer_thickness > 0 ? washer_thickness : max(1.0, W_ROW_SEL[2]);                                // one washer's thickness
UL_ADD  = add_washer_thickness ? W_COUNT * WT_ONE : 0;                                           // washers added to the smooth section
UL      = max(0, IMP ? inch_shank * 25.4 : unthreaded_length) + UL_ADD;  // smooth shank next to the head
TL      = max(1, IMP ? max(inch_length - inch_shank, 0.125) * 25.4 : threaded_length);            // threaded section at the tip
L       = UL + TL;                            // total length under the head

// Above 6 mm pitch the print thread switches to 45° flanks: the nut's thread ceiling then prints without
// supports however big it gets (the usual steep flanks only work because the teeth are small).
// Upright bolts and rods always get the 45° print thread: standing up, the underside of every thread
// turn is an overhang, and 45° prints without supports.
UPRIGHT   = bolt_style == "upright";
PROFILE45 = PRINT_THREAD && (P > 6 || UPRIGHT);
T_DEPTH = PRINT_THREAD ? (PROFILE45 ? 0.33 * P : 0.45 * P) : 0.5413 * P;

// Clearance: as before up to 24 mm; bigger prints get a little extra, because they shrink more in absolute terms
// (45° flanks need less radial clearance than the steep ones for the same gap on the flanks: 0.2 P keeps
// the same thread engagement as the usual 0.32 P does on the steep thread)
AUTO_CL = max(0.15, min(0.6, (PROFILE45 ? 0.2 : 0.32) * P)) + (D > 24 ? 0.002 * (D - 24) : 0);
BOLT_CL = clearance_mode == "auto" ? max(0, AUTO_CL + clearance_tweak) : bolt_clearance;
NUT_CL  = clearance_mode == "auto" ? max(0, AUTO_CL + clearance_tweak) : nut_clearance;

module thread_ribbon(R, len) {
  r0 = R - T_DEPTH;
  ri = r0 - (PROFILE45 ? 0.05 : 0.1) * P;
  prof = PROFILE45   ? [[ri, -0.48*P], [R, -0.08*P], [R, 0.08*P], [ri, 0.48*P]]      // 46° flanks
       : PRINT_THREAD ? [[ri, -0.37*P], [R, -0.15*P], [R, 0.15*P], [ri, 0.37*P]]
                      : [[ri, -0.375*P], [R, -P/16], [R, P/16], [ri, 0.375*P]];
  z0 = -P;
  steps = ceil((len + 2*P) / P * N);
  pts = [for (k = [0:steps])
           let (a = k * 360 / N, z = z0 + k * P / N)
           for (p = prof) [p[0]*cos(a), p[0]*sin(a), p[1] + z]];
  faces = concat(
    [[3, 2, 1, 0]],
    [[steps*4, steps*4+1, steps*4+2, steps*4+3]],
    [for (k = [0:steps-1]) for (j = [0:3])
       let (a = k*4 + j, b = k*4 + (j+1)%4,
            c = (k+1)*4 + (j+1)%4, d = (k+1)*4 + j)
       each [[a, b, c], [a, c, d]]]
  );
  mirror([LEFT ? 1 : 0, 0, 0]) polyhedron(points = pts, faces = faces);
}

module thread_raw(R, len) {
  union() {
    thread_ribbon(R, len);
    translate([0, 0, -P]) cylinder(r = R - T_DEPTH, h = len + 2*P, $fn = N);
  }
}

module trim(R, len, chamfer_bottom, chamfer_top) {
  r0 = R - T_DEPTH;
  Rv = R + 0.5;
  c  = Rv - r0;
  // Chamfers end 0.2 mm inside the thread core, so the chamfer cone crosses the core cylinder
  // instead of ending exactly on its edge (an exact match leaves non-manifold slivers at the tip).
  d = 0.2;
  bottom = chamfer_bottom ? [[r0 - d, 0], [Rv, c + d]]          : [[Rv, 0]];
  top    = chamfer_top    ? [[Rv, len - c - d], [r0 - d, len]]  : [[Rv, len]];
  rotate_extrude($fn = N)
    polygon(concat([[0, 0]], bottom, top, [[0, len]]));
}

module external_thread(R, len, chamfer_bottom, chamfer_top) {
  intersection() {
    thread_raw(R, len);
    trim(R, len, chamfer_bottom, chamfer_top);
  }
}

module hex_body(s, h) {
  e  = s / cos(30);
  rc = 0.475 * s;
  E  = e/2 + 0.5;
  t  = (E - rc) * tan(30);
  intersection() {
    cylinder(d = e, h = h, $fn = 6);
    // turned half a facet so none of its vertices sits exactly on the middle of a hex flat
    rotate([0, 0, 180 / N]) rotate_extrude($fn = N)
      polygon([[0, 0], [rc, 0], [E, t], [E, h - t], [rc, h], [0, h]]);
  }
}

// on_bed: the grip ribs start on the bed (a nut, or an upright bolt's head) instead of 0.5 mm above it,
// where their undersides hung in the air
module knurled_body(d_k, h_k, on_bed = false) {
  union() {
    rotate_extrude($fn = N)
      polygon([[0, 0], [d_k/2 - 0.6, 0], [d_k/2, 0.6],
               [d_k/2, h_k - 0.6], [d_k/2 - 0.6, h_k], [0, h_k]]);
    for (a = [0 : 24 : 336])
      rotate([0, 0, a])
      translate([d_k/2, 0, on_bed ? 0 : 0.5])
        cylinder(d = max(1.5, D * 0.22), h = h_k - (on_bed ? 0.5 : 1.0), $fn = 16);
  }
}

module bolt() {
  Rb = (D - BOLT_CL) / 2;
  if (head_type == "none") {
    if (UL > 0) {
      ch = min(0.8, Rb * 0.2);
      // built like the headed bolt's smooth shank (plain cylinders), so its facets line up with the thread core
      cylinder(r1 = Rb - ch, r2 = Rb, h = ch + eps, $fn = N);
      translate([0, 0, ch]) cylinder(r = Rb, h = UL - ch + eps, $fn = N);
      translate([0, 0, UL - 0.01]) external_thread(Rb, TL + 0.01, false, chamfer_tip);
    } else {
      external_thread(Rb, L, chamfer_tip, chamfer_tip);
    }
  } else {
    hh = head_type == "socket" ? D : (head_type == "knurled" ? KNURL_H : HEAD_K);
    union() {
      if (head_type == "hex") {
        hex_body(S, hh);
      } else if (head_type == "knurled") {
        knurled_body(KNURL_D, hh, UPRIGHT);
      } else {
        dh = 1.5 * D;
        difference() {
          rotate_extrude($fn = N)
            polygon([[0, 0], [dh/2 - 0.5, 0], [dh/2, 0.5],
                     [dh/2, hh - 0.5], [dh/2 - 0.5, hh], [0, hh]]);
          // upright, the socket opens at the bed, so it ends in a hex point (49°) instead of a flat ceiling
          kd = (KEY + socket_clearance) / cos(30);
          sd = UPRIGHT ? max(0.3 * D, min(0.6 * D, hh - kd / 2 - 0.3)) : 0.6 * D;
          translate([0, 0, -eps])
            cylinder(d = kd, h = sd + eps, $fn = 6);
          if (UPRIGHT) translate([0, 0, sd]) cylinder(d1 = kd, d2 = 0, h = kd / 2, $fn = 6);
        }
      }
      if (TL < L)
        translate([0, 0, hh - eps])
          cylinder(r = Rb, h = L - TL + 2*eps, $fn = N);
      translate([0, 0, hh + L - TL - 0.01])
        external_thread(Rb, TL + 0.01, false, chamfer_tip);
    }
  }
}

HEAD_LEN  = head_type == "none" ? 0 : (head_type == "socket" ? D : (head_type == "knurled" ? KNURL_H : HEAD_K));
BOLT_LEN  = HEAD_LEN + L;
HALF_W    = head_type == "hex" ? S / 2 : head_type == "knurled" ? (KNURL_D / 2 + 0.5) : head_type == "socket" ? 0.75 * D : (D - BOLT_CL) / 2;
FLAT_T    = D * (1 - 2 * flat_cut / 100);
R_CORE    = (D - BOLT_CL) / 2 - T_DEPTH;
SPLIT_OFF = HALF_W + hinge_gap / 2;

// ---------------------------------------------------------------------
// Threaded-end rod: a plain rod (any diameter) with a thread on one or both ends.
//   Built standing on z = 0; the top end is always threaded, the bottom one too with "Both Ends".
// ---------------------------------------------------------------------
R_BT     = (D - BOLT_CL) / 2;                                   // printed thread's outside radius
// plain part's radius; "same as the thread" (or a size within 0.05 mm of it) sits 0.05 mm under the thread's
// crests, because surfaces that match exactly leave zero-size slivers in the mesh
ROD_RP_ASK = rod_diameter > 0 ? rod_diameter / 2 : R_BT;
ROD_RP   = abs(ROD_RP_ASK - R_BT) < 0.05 ? R_BT - 0.05 : ROD_RP_ASK;
ROD_BOTH = rod_ends == "both";
ROD_TL_ASK = rod_thread_length > 0 ? rod_thread_length : hf_r(max(1.5 * D, 3 * P), 0.5);
ROD_L    = max(rod_length, 2);
ROD_TL   = min(ROD_TL_ASK, (ROD_L - 2) / (ROD_BOTH ? 2 : 1));    // leaves at least 2 mm of plain rod
ROD_Z0   = ROD_BOTH ? ROD_TL : 0;                               // plain part: ROD_Z0 ... ROD_Z1
ROD_Z1   = ROD_L - ROD_TL;
ROD_RMAX = max(ROD_RP, R_BT);
// edge chamfers on the plain part: a full one on a plain end, a small one on a shoulder, none where the thread is wider
// (a shoulder chamfer stops halfway to the thread's crest, never exactly on it)
function rod_end_ch(threaded) = threaded ? (ROD_RP > R_BT + 0.05 ? min(0.6, (ROD_RP - R_BT) / 2) : 0) : min(0.8, ROD_RP * 0.2);
// Upright with both ends threaded, the plain part's lower shoulder faces down: make it a 45° cone instead of a flat ledge
// (the cone starts inside the thread core, so it doesn't hang over the thread groove either)
ROD_CB   = UPRIGHT && ROD_BOTH && ROD_RP > R_BT + 0.15
           ? min(ROD_RP - (R_BT - T_DEPTH - 0.2), ROD_Z1 - ROD_Z0 - rod_end_ch(true) - 0.5) : rod_end_ch(ROD_BOTH);
ROD_CT   = rod_end_ch(true);
// thinner than the thread core (or upright and thinner than the thread): chamfer the thread's inner end,
// so the thread doesn't start with a flat ledge hanging over the thinner rod
ROD_INNER_CH = ROD_RP < R_BT - T_DEPTH || (UPRIGHT && ROD_RP < R_BT - 0.05);

module rod_round() {
  union() {
    rotate_extrude($fn = N)
      polygon(concat([[0, ROD_Z0]],
                     ROD_CB > 0 ? [[ROD_RP - ROD_CB, ROD_Z0], [ROD_RP, ROD_Z0 + ROD_CB]] : [[ROD_RP, ROD_Z0]],
                     ROD_CT > 0 ? [[ROD_RP, ROD_Z1 - ROD_CT], [ROD_RP - ROD_CT, ROD_Z1]] : [[ROD_RP, ROD_Z1]],
                     [[0, ROD_Z1]]));
    translate([0, 0, ROD_Z1 - 0.01]) external_thread(R_BT, ROD_TL + 0.01, ROD_INNER_CH, chamfer_tip);
    if (ROD_BOTH)
      // turned end for end, so both ends are right-handed (a mirror would make one left-handed)
      translate([0, 0, ROD_TL + 0.01]) rotate([180, 0, 0]) external_thread(R_BT, ROD_TL + 0.01, ROD_INNER_CH, chamfer_tip);
  }
}

module rod_lying() { rotate([0, 90, 0]) rotate([0, 0, 180 / N]) rod_round(); }

ROD_FLAT_T = 2 * min(ROD_RP, R_BT) * (1 - 2 * flat_cut / 100);
module rod_flat() {
  translate([0, 0, ROD_FLAT_T / 2])
    intersection() {
      rod_lying();
      translate([-1, -BIG / 2, -ROD_FLAT_T / 2]) cube([ROD_L + 2, BIG, ROD_FLAT_T]);
    }
}

ROD_SPLIT_OFF = ROD_RMAX + hinge_gap / 2;
ROD_GAP_P     = 2 * (ROD_SPLIT_OFF - ROD_RP);                    // gap between the plain parts (= hinge_gap unless the thread is wider)
module rod_half(upper) {
  rotate([upper ? 0 : 180, 0, 0])
    intersection() {
      rod_lying();
      // plain part stays round; the threaded ends get the flattened top, like the bolt (step 0.3 mm into the threads)
      xa = ROD_BOTH ? ROD_Z0 - 0.3 : -1;
      xb = ROD_Z1 + 0.3;
      mirror([0, 0, upper ? 0 : 1])
        rotate([90, 0, 0]) linear_extrude(height = BIG, center = true)
          polygon(concat([[-1, 0], [ROD_L + 1, 0], [ROD_L + 1, HALF_H], [xb, HALF_H], [xb, BIG], [xa, BIG]],
                         ROD_BOTH ? [[xa, HALF_H], [-1, HALF_H]] : []));
    }
}

ROD_PLAIN_L = ROD_Z1 - ROD_Z0;
ROD_HINGE_L = max(1, min(max(3, ROD_PLAIN_L * 0.25), max(6, 2 * ROD_RP), ROD_PLAIN_L - 2 * ROD_CB - 1));
ROD_HX0     = ROD_BOTH ? ROD_Z0 + (ROD_PLAIN_L - ROD_HINGE_L) / 2 : ROD_CB + 0.5;   // plain end, or the middle
module rod_split() {
  translate([0, -ROD_SPLIT_OFF, 0]) rod_half(true);
  translate([0,  ROD_SPLIT_OFF, 0]) rod_half(false);
  translate([ROD_HX0, -ROD_GAP_P / 2 - 0.8, 0]) cube([ROD_HINGE_L, ROD_GAP_P + 1.6, hinge_thickness]);
}

module rod_printed() {
  if (UPRIGHT) rod_round();                  // standing on its end
  else if (bolt_style == "flat") rod_flat();
  else rod_split();
}

BIG       = 2 * (KNURL_D + S + D + BOLT_LEN + (IS_ROD ? ROD_L + 2 * ROD_RMAX : 0));

module bolt_lying() {
  // Half a facet turn about the bolt axis keeps thread/shaft vertices off the split and flat-cut planes.
  rotate([0, 90, 0]) rotate([0, 0, 180 / N]) bolt();
}

module bolt_flat() {
  translate([0, 0, FLAT_T / 2])
    intersection() {
      bolt_lying();
      translate([-1, -BIG / 2, -FLAT_T / 2]) cube([BOLT_LEN + 2, BIG, FLAT_T]);
    }
}

HALF_H = D / 2 - D * split_top_cut / 100;

module bolt_half(upper) {
  rotate([upper ? 0 : 180, 0, 0])
    intersection() {
      bolt_lying();
      // One step-shaped cutter (full-height head, half-height shaft), drawn as a single outline.
      // The step sits 0.3 mm inside the head rather than exactly on its top face, and there is no
      // seam between two boxes: both exact matches leave non-manifold slivers in the mesh.
      // The smooth (unthreaded) section stays fully round so it can spin in a wheel or hinge; only the
      // threaded part gets the flattened top. With a smooth section, the step sits 0.3 mm into the threads.
      xs = (UL > 0) ? HEAD_LEN + UL + 0.3 : max(0, HEAD_LEN - 0.3);
      mirror([0, 0, upper ? 0 : 1])
        rotate([90, 0, 0]) linear_extrude(height = BIG, center = true)
          polygon([[-1, 0], [HEAD_LEN + L + 1, 0], [HEAD_LEN + L + 1, HALF_H], [xs, HALF_H], [xs, BIG], [-1, BIG]]);
    }
}

module bolt_split() {
  translate([0, -SPLIT_OFF, 0]) bolt_half(true);
  translate([0,  SPLIT_OFF, 0]) bolt_half(false);
  hx0 = head_type == "none" ? 0.5 : HEAD_LEN * 0.15;
  hx1 = head_type == "none" ? min(6, L * 0.3) : HEAD_LEN * 0.85;
  ov = (head_type == "knurled" ? 1.5 : 0.8) + (head_type == "none" ? T_DEPTH : 0);
  hx0b = head_type == "none" ? max(hx0, T_DEPTH + 1) : hx0;
  translate([hx0b, -hinge_gap / 2 - ov, 0])
    cube([max(1, hx1 - hx0b), hinge_gap + 2 * ov, hinge_thickness]);
}

module bolt_printed() {
  if (UPRIGHT) bolt();                       // standing on its head (a headless stud on its end)
  else if (bolt_style == "flat") bolt_flat();
  else bolt_split();
}

// Knurled (thumb) nuts use the knurled bolt-head grip and are a bit taller than a hex nut, for finger room
KNURLED_NUT = (nut_style == "knurled" || nut_style == "knurled_acorn");
ACORN       = (nut_style == "acorn" || nut_style == "knurled_acorn");
NUT_BODY_H  = KNURLED_NUT ? max(NUT_H, KNURL_H, 0.9 * D) : NUT_H;
NUT_OUTER_D = KNURLED_NUT ? KNURL_D + max(1.5, D * 0.22) : S / cos(30);   // across the corners / ribs
RN_NUT      = (D + NUT_CL) / 2;
// Acorn dome: a squashed half-sphere on the body's top edge. It's tall enough to keep a solid cap
// (ACORN_WALL) over the 45° cone that closes the thread, so nothing inside needs supports.
// (0.15 mm inside the body's top edge: a dome base right on the edge left zero-size slivers along the chamfer)
ACORN_RD    = (KNURLED_NUT ? KNURL_D / 2 - 0.6 : 0.475 * S) - 0.15;
ACORN_WALL  = max(1.2, D * 0.12);
ACORN_DH    = max(ACORN_RD * 0.85, D * 0.6, RN_NUT + 0.5 + ACORN_WALL);
NUT_TOTAL_H = NUT_BODY_H + (ACORN ? ACORN_DH : 0);

module nut_body(h) {
  if (KNURLED_NUT) knurled_body(KNURL_D, h, true); else hex_body(S, h);
}

module fastener_nut() {
  Rn = RN_NUT;
  r0 = Rn - T_DEPTH;
  c  = Rn - r0 + 0.2;
  H  = NUT_BODY_H;
  difference() {
    nut_body(H);
    // 1 mm longer than the nut at both ends, so the thread cutter's end caps are well clear of its faces
    // (without the chamfers, an end cap near a face left a zero-size broken sliver)
    translate([0, 0, -1]) thread_raw(Rn, H + 2);
    if (chamfer_nut) {
      translate([0, 0, -eps])
        cylinder(r1 = Rn + 0.2, r2 = r0 - 0.01, h = c, $fn = N);
      translate([0, 0, H - c + eps])
        cylinder(r1 = r0 - 0.01, r2 = Rn + 0.2, h = c, $fn = N);
    }
  }
}

// Acorn (cap) nut, printed dome-up: hex (or knurled) body + dome. The thread runs through the body, then
// a 45° cone closes it off, so the blind end has no flat ceiling at any size and prints without supports.
module acorn_nut() {
  Rn  = RN_NUT;
  r0  = Rn - T_DEPTH;
  c   = Rn - r0 + 0.2;
  H   = NUT_BODY_H;
  rd  = ACORN_RD;
  dh  = ACORN_DH;
  re  = Rn + 0.5;                                    // cavity envelope radius (just outside the thread)
  difference() {
    union() {
      nut_body(H);
      translate([0, 0, H - eps])
        scale([1, 1, dh / rd]) intersection() {
          sphere(r = rd, $fn = N);
          translate([-rd, -rd, 0]) cube([2 * rd, 2 * rd, rd + eps]);
        }
    }
    intersection() {
      translate([0, 0, -1]) thread_raw(Rn, H + re + 2);
      // the cone starts 0.3 mm below the body's top face: starting exactly on that plane left zero-size slivers
      // (turned half a facet, so its seams don't line up with the thread's vertices)
      translate([0, 0, -1]) rotate([0, 0, 180 / N]) rotate_extrude($fn = N) polygon([[0, 0], [re, 0], [re, H + 0.7], [0, H + 0.7 + re]]);
    }
    if (chamfer_nut)
      translate([0, 0, -eps]) cylinder(r1 = Rn + 0.2, r2 = r0 - 0.01, h = c, $fn = N);
  }
}

module any_nut() {
  if (ACORN) acorn_nut(); else fastener_nut();
}

WROW    = W_ROW_SEL;
// Printed bolts are thinner than metal ones (thread clearance), so a standard washer hole is sloppy on them.
// Snug = the printed bolt's outside diameter + 0.35 mm (horizontal holes print slightly small).
W_SNUG  = washer_fit == "snug" || (washer_fit == "auto" && (part == "both" || part == "full_set" || part == "bolt" || part == "rod_set"));   // a washer printed with its bolt fits it snugly (it holds a split bolt's head halves together)
W_HOLE  = W_SNUG ? (D - BOLT_CL) + 0.35 : WROW[0] + washer_hole_clearance;
W_OUT   = max(washer_outer > 0 ? washer_outer : (washer_size == "custom" ? washer_custom_od : WROW[1]), W_HOLE + 2);
W_T     = washer_thickness > 0 ? washer_thickness : max(1.0, WROW[2]);
W_R     = min(washer_corner_radius, W_OUT / 2 - 0.01);

module washer() {
  difference() {
    if (washer_shape == "square") {
      linear_extrude(W_T)
        offset(r = W_R) offset(delta = -W_R)
          square(W_OUT, center = true);
    } else {
      cylinder(d = W_OUT, h = W_T, $fn = max(N, 64));
    }
    translate([0, 0, -eps]) cylinder(d = W_HOLE, h = W_T + 2*eps, $fn = max(N, 48));
  }
}

// Flat-Printed Matching Installation Tools (Allen Key or Hex Wrench)
// Sizes for the standard menu (keys up to 19 mm, wrenches up to 36 mm) are unchanged; bigger custom
// sizes grow more slowly, so a 150 mm bolt's tool is long but not ten times its key size.
function key_long(af)  = af <= 19 ? max(45, af * 10) : 190 + (af - 19) * 3;
function key_short(af) = max(16, af * 3.8);
function wrench_thick(s) = s <= 36 ? max(4.0, min(7.0, s * 0.45)) : 7 + (s - 36) * 0.15;
function wrench_arm(s)   = s <= 36 ? max(45, s * 4.5) : 162 + (s - 36) * 2.5;
function wrench_head_r(s) = (s + 0.20) * 0.95;

module printable_allen_key(af_size) {

  k_af    = af_size - 0.12;
  k_rad   = (k_af / cos(30)) / 2;
  long_l  = key_long(af_size);
  short_l = key_short(af_size);

  // Calculate if it's a whole or half metric size for the notches
  whole_mm = floor(af_size + 0.01);
  rem_mm   = abs(af_size - whole_mm);
  is_metric_whole = (rem_mm < 0.05);
  is_metric_half  = (abs(rem_mm - 0.5) < 0.05);

  translate([0, 0, k_af / 2])
  difference() {
    union() {
      rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(r = k_rad, h = long_l, $fn = 6);
      // both arms lie on a flat (the short arm isn't turned 30°: turned, it stood on a corner, below the bed)
      hull() {
        rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(r = k_rad, h = 1.0, $fn = 6);
        rotate([90, 0, 0]) cylinder(r = k_rad, h = 1.0, $fn = 6);
      }
      rotate([90, 0, 0]) cylinder(r = k_rad, h = short_l, $fn = 6);
    }

    // Tactile Metric Sizing V-Notches along the +Y Side Edge
    if (is_metric_whole || is_metric_half) {
      notch_depth = min(0.9, k_af * 0.22);
      start_x     = long_l - 8.0;
      pitch_x     = 2.6;
      for (n = [0 : whole_mm - 1]) {
        nx = start_x - (n * pitch_x);
        if (nx > k_af * 2.5) {
          translate([nx, k_rad, 0]) rotate([0, 0, 45])
            cube([notch_depth * 1.414, notch_depth * 1.414, k_af + 2], center = true);
        }
      }
      // Half-mm indicator notch
      if (is_metric_half) {
        hx = start_x - (whole_mm * pitch_x) - 1.2;
        if (hx > k_af * 2.5) {
          translate([hx, k_rad, 0]) rotate([0, 0, 45])
            cube([notch_depth * 0.85, notch_depth * 0.85, k_af + 2], center = true);
        }
      }
    }
  }

}



module printable_hex_wrench(s_flats) {
  w_af   = s_flats + 0.20;
  head_r = wrench_head_r(s_flats);
  thick  = wrench_thick(s_flats);
  arm_l  = wrench_arm(s_flats);

  linear_extrude(height = thick) {
    difference() {
      union() {
        circle(r = head_r, $fn = 48);
        hull() {
          translate([head_r * 0.5, 0]) circle(d = w_af * 0.85);
          translate([arm_l, 0]) circle(d = w_af * 1.05);
        }
      }
      circle(d = w_af / cos(30), $fn = 6);
      translate([-head_r, 0]) square([head_r * 1.4, w_af], center = true);
      translate([arm_l, 0]) circle(d = max(4.0, w_af * 0.4), $fn = 24);
    }
  }
}

TOOL_KEY = head_type == "socket" && !IS_ROD;
module matching_tool() {
  if (TOOL_KEY) {
    printable_allen_key(KEY);
  } else {
    printable_hex_wrench(S);
  }
}
// tool footprint: [x extent, y below its origin, y above its origin]
TOOL_X  = TOOL_KEY ? key_long(KEY) : wrench_head_r(S) + wrench_arm(S) + (S + 0.2) * 0.525;
TOOL_YN = TOOL_KEY ? key_short(KEY) : wrench_head_r(S);
TOOL_YP = TOOL_KEY ? (KEY - 0.12) / cos(30) / 2 : wrench_head_r(S);

// ---------------------------------------------------------------------
// Axle pin + retaining clip
//   Grip length (pin_grip_length) = space between the head and the retainer:
//   the thickness of everything the pin passes through, plus any washers.
// ---------------------------------------------------------------------
PIN_L    = pin_grip_length;
PIN_D    = D - 0.1;                                   // pin runs in clearance holes sized for the nominal size
PIN_HD   = max(PIN_D + 4, 1.6 * D);                   // round head diameter
PIN_HH   = pin_head == "none" ? 0 : max(1.6, 0.35 * D);
GROOVE_D = max(0.5, 0.15 * D);                        // groove depth
GROOVE_W = max(1.5, 0.2 * D);                         // groove width (clip thickness + 0.3)
CLIP_T   = GROOVE_W - 0.3;
ROOT_D   = PIN_D - 2 * GROOVE_D;
XHOLE_D  = D >= 10 ? 3.2 : 2.1;                       // fits 1.75 mm filament (2.1) or a 3 mm cotter pin (3.2)
USE_XH   = pin_retainer == "cross_hole" && D >= 5;
RET_LEN  = USE_XH ? XHOLE_D + 2.5 : GROOVE_W + 2.0;  // retainer zone + end land
PIN_TOT  = PIN_HH + PIN_L + RET_LEN + (pin_head == "none" ? RET_LEN : 0);
PIN_FLAT = D * (1 - 2 * flat_cut / 100);

module retainer_cut(x0, toward_end) {
  // x0 = where the gripped length ends; the retainer sits just beyond it
  if (USE_XH)
    translate([x0 + XHOLE_D / 2 + 0.3, 0, -D]) cylinder(d = XHOLE_D, h = 2 * D, $fn = 24);
  else
    translate([x0, 0, 0]) rotate([0, 90, 0])
      difference() {
        cylinder(d = PIN_D + 2, h = GROOVE_W, $fn = N);
        translate([0, 0, -eps]) cylinder(d = ROOT_D, h = GROOVE_W + 2 * eps, $fn = N);
      }
}

module axle_pin_round() {
  ch = min(0.8, D * 0.1);
  difference() {
    union() {
      if (pin_head == "round")
        rotate([0, 90, 0]) cylinder(d = PIN_HD, h = PIN_HH + eps, $fn = N);
      // shaft with chamfered tip(s)
      translate([PIN_HH, 0, 0]) rotate([0, 90, 0])
        rotate_extrude($fn = N) polygon([
          [0, 0], [PIN_D / 2 - (pin_head == "none" ? ch : 0), 0], [PIN_D / 2, (pin_head == "none" ? ch : 0)],
          [PIN_D / 2, PIN_TOT - PIN_HH - ch], [PIN_D / 2 - ch, PIN_TOT - PIN_HH], [0, PIN_TOT - PIN_HH]]);
    }
    retainer_cut(PIN_HH + (pin_head == "none" ? RET_LEN : 0) + PIN_L, true);
    if (pin_head == "none") retainer_cut(RET_LEN - (USE_XH ? XHOLE_D + 0.6 : GROOVE_W), false);
  }
}

// Printed lying down with flats top and bottom, like the flat-style bolt (strong along its length)
module axle_pin() {
  translate([0, 0, PIN_FLAT / 2])
    intersection() {
      axle_pin_round();
      translate([-1, -BIG / 2, -PIN_FLAT / 2]) cube([PIN_TOT + 2, BIG, PIN_FLAT]);
    }
}

// Snap-on retaining clip: printed flat, opens over the groove root and snaps in
module retaining_clip() {
  ro    = ROOT_D / 2 + max(2.2, D * 0.35);
  mouth = ROOT_D * 0.82;                   // narrower than the groove root, so it snaps on
  linear_extrude(height = CLIP_T)
    difference() {
      union() {
        circle(r = ro, $fn = N);
        translate([-ro - 3, 0]) circle(r = 3.2, $fn = 32);           // finger tab
        translate([-ro - 3, -2.2]) square([3, 4.4]);
      }
      circle(d = ROOT_D + 0.1, $fn = N);
      translate([0, -mouth / 2]) square([ro + 1, mouth]);
      // lead-in so it starts over the pin easily
      translate([ro, 0]) polygon([[0.01, mouth / 2 + 1.2], [0.01, -mouth / 2 - 1.2], [-1.4, -mouth / 2], [-1.4, mouth / 2]]);
      translate([-ro - 3, 0]) circle(d = 2.6, $fn = 24);             // hole for a pick to pull it off
    }
}

PIN_MODE = (part == "pin_clip" || part == "pin" || part == "clip");

head_width = head_type == "socket" ? 1.5 * D : (head_type == "knurled" ? KNURL_D + max(1.5, D * 0.22) : (head_type == "none" ? D : S / cos(30)));
LYING      = !UPRIGHT;
bolt_fx = IS_ROD ? (LYING ? ROD_L : 2 * ROD_RMAX) : (LYING ? BOLT_LEN : head_width);
bolt_fy = UPRIGHT ? bolt_fx
        : IS_ROD ? (bolt_style == "split" ? 4 * ROD_RMAX + hinge_gap : 2 * ROD_RMAX)
                 : (bolt_style == "split" ? 4 * HALF_W + hinge_gap : 2 * HALF_W);
nut_width  = NUT_OUTER_D;
washer_width = W_OUT;

cell_bolts   = (part == "both" || part == "full_set" || part == "bolt" || IS_ROD) ? 1 : 0;
cell_nuts    = (part == "both" || part == "full_set" || part == "nut") ? nuts_per_bolt
             : part == "rod_set" ? nuts_per_bolt * (ROD_BOTH ? 2 : 1) : 0;
cell_washers = (part == "both" || part == "full_set" || part == "bolt" || part == "rod_set") ? W_COUNT : part == "washer" ? max(1, washers_per_bolt) : 0;
cell_w = cell_bolts * (bolt_fx + spacing) + cell_nuts * (nut_width + spacing) + cell_washers * (washer_width + spacing);
TOOL_ON_PLATE = include_tool && !PIN_MODE && part != "tool_only";
TOOL_DY = bolt_fy / 2 + spacing + TOOL_YP;                       // the tool sits below the bolt, clear of it
cell_d = max(cell_bolts > 0 ? bolt_fy : 0, cell_nuts > 0 ? nut_width : 0, cell_washers > 0 ? washer_width : 0) + spacing
         + (TOOL_ON_PLATE ? spacing + TOOL_YP + TOOL_YN : 0);

PIN_CELL_W = (part == "clip" ? 0 : PIN_TOT + spacing) + ((part == "pin" || (part == "pin_clip" && USE_XH)) ? 0 : clips_per_pin * (ROOT_D + 2 * max(2.2, D * 0.35) + 7 + spacing));

cell_w_eff = PIN_MODE ? PIN_CELL_W : part == "tool_only" ? TOOL_X + spacing : max(cell_w, TOOL_ON_PLATE ? TOOL_X + spacing : 0);
cell_d_eff = PIN_MODE ? max(PIN_HD, 2 * (ROOT_D / 2 + max(2.2, D * 0.35))) + spacing
           : part == "tool_only" ? TOOL_YN + TOOL_YP + spacing : cell_d;
cols = columns > 0 ? min(columns, quantity) : max(1, ceil(sqrt(quantity * cell_d_eff / cell_w_eff)));
rows = ceil(quantity / cols);

// ---------------------------------------------------------------------
// Messages for the app
// ---------------------------------------------------------------------
CUSTOM_NOTE = CUSTOM ? str(EXACT_REF ? " — standard size" : str(" — scaled ×", hf_r(KS, 0.001), " from ", row[0]), ": nut/head ", S, " mm across flats",
                          head_type == "socket" && !IS_ROD ? str(", key ", KEY, " mm") : "") : "";
if (!PIN_MODE) echo(str("[SPEC] ", SIZE, PRINT_THREAD ? " (Print Thread" : (IMP ? " (UNC" : " (ISO"), PROFILE45 ? ", 45° flanks)" : ")",
    " P=", hf_r(P, 0.001), " mm", IMP ? str(" (", hf_r(25.4 / P, 0.1), " TPI)") : "", ", depth ", hf_r(T_DEPTH, 0.01), " mm", CUSTOM_NOTE,
    IS_ROD ? str(" | Rod: Ø", hf_r(2 * ROD_RP, 0.01), " × ", ROD_L, " mm, ", ROD_TL, " mm of thread on ", ROD_BOTH ? "both ends" : "one end",
                 ROD_RP > R_BT + 0.05 ? " (the nut stops at the shoulder)" : "")
           : str(" | Head: ", head_type),
    (cell_washers > 0 ? str(" | Washer: ", washer_size == "fender" ? "fender " : washer_size == "custom" ? "custom " : "", "Ø", hf_r(W_OUT, 0.01), " × ", hf_r(W_T, 0.01), " mm, hole Ø", hf_r(W_HOLE, 0.01), W_SNUG ? " (snug on the printed bolt)" : " (standard)") : ""),
    IS_ROD ? "" : str(" | Length: ", UL, " unthreaded", UL_ADD > 0 ? str(" (", unthreaded_length, " + ", W_COUNT, " washer", W_COUNT > 1 ? "s" : "", " × ", WT_ONE, ")") : "", " + ", TL, " threaded = ", L, " mm"),
    (ACORN && (part == "both" || part == "full_set" || part == "nut" || part == "rod_set"))
      ? str(" | Acorn nut: print dome-up; the thread is ", hf_r(NUT_BODY_H, 0.1), " mm deep, so the bolt end must stop within that") : ""));

// Upright: no seam and fully round, but the layers run across the bolt, so it is weakest pulled along its length
UP_THIN  = IS_ROD ? ROD_L / (2 * min(ROD_RP, R_BT)) : BOLT_LEN / D;
if (UPRIGHT && cell_bolts > 0)
  echo(str("[SPEC] Upright: prints standing on its ", IS_ROD ? "end" : head_type == "none" ? "end" : "head", ", one piece, no supports (45° thread flanks). ",
           "The layers run across it, so it's weakest when pulled along its length: great for big bolts, clamping and covers; for small bolts under high load, Split & Fold is stronger."));
if (UPRIGHT && cell_bolts > 0 && UP_THIN > 12)
  echo(str("[SPEC] WARNING: Standing up it is ", hf_r(UP_THIN, 0.1), "× taller than it is thick: use a brim and slow down near the top, or print it lying (Split & Fold)."));
if (UPRIGHT && !PRINT_THREAD && P > 2)
  echo("[SPEC] WARNING: Upright, an ISO/UNC thread's 60° flanks overhang more than 45°; Print Thread uses 45° flanks and prints cleanly.");
if (UPRIGHT && PRINT_THREAD && part == "nut")
  echo("[SPEC] This nut has the 45° upright thread, to match bolts printed with Printing Style = Upright. For split or flat bolts, switch the style back.");
if (IS_ROD && bolt_style == "split")
  echo(str("[SPEC] Split rod: fold the halves together and glue them (CA or epoxy); a nut on the thread clamps that end. Trim the hinge strip off once it's set."));
if (IS_ROD && rod_diameter > 0 && ROD_RP < R_BT - T_DEPTH)
  echo(str("[SPEC] WARNING: The rod (Ø", 2 * ROD_RP, ") is thinner than the thread's core (Ø", hf_r(2 * (R_BT - T_DEPTH), 0.1), "): the thread end is wider than the rod, like an upset end."));
if (IS_ROD && ROD_TL < ROD_TL_ASK)
  echo(str("[SPEC] WARNING: The threads were shortened to ", hf_r(ROD_TL, 0.1), " mm to leave some plain rod; make the rod longer for ", ROD_TL_ASK, " mm threads."));
if (IS_ROD && bolt_style == "flat" && rod_diameter > 0 && ROD_RP < R_BT * 0.85)
  echo("[SPEC] WARNING: Flat style cuts the thread down to the thinner rod's height, which costs thread grip. Split & Fold keeps the full thread.");
if (D_CAPPED)
  echo(str("[SPEC] WARNING: The custom diameter is limited to 1 ... 300 mm; using ", D, " mm."));
if (P_ASKED > P_MAX + 1e-6)
  echo(str("[SPEC] WARNING: A ", hf_r(P_ASKED, 0.01), " mm pitch is too coarse for a ", hf_r(D, 0.01), " mm thread; using ", hf_r(P, 0.01), " mm."));
if (!PIN_MODE && D < 3 && PRINT_THREAD)
  echo("[SPEC] WARNING: Under 3 mm, printed threads are fragile: use a 0.2 mm nozzle and fine layers, or a metal screw.");
if (!PIN_MODE && !PRINT_THREAD && D < 2)
  echo("[SPEC] WARNING: An ISO thread this small is finer than a printer can form; it prints as a rough rod. Use Print Thread.");
if (!PIN_MODE && !PRINT_THREAD && P > 3)
  echo("[SPEC] WARNING: ISO threads have 60° flanks, so a big nut's thread ceiling overhangs a lot. Print Thread switches to 45° flanks at this size and prints without supports.");
if (!PIN_MODE && CUSTOM && !EXACT_REF && !PRINT_THREAD)
  echo("[SPEC] WARNING: A custom-size ISO/UNC thread is scaled, not a real standard: it fits the printed parts here, not a hardware-store nut.");

if (PIN_MODE)
  echo(str("[SPEC] Axle Pin ", SIZE, " (Ø", PIN_D, " mm) | Grip length: ", PIN_L, " mm (head to retainer) | Retainer: ",
           USE_XH ? str("cross hole Ø", XHOLE_D, " mm — use 1.75 mm filament", D >= 10 ? ", a 3 mm cotter pin or an R-clip" : " or a cotter pin")
                  : str("groove + snap clip (", CLIP_T, " mm thick)"),
           (pin_retainer == "cross_hole" && D < 5) ? " (cross hole needs 5 mm+ pins, using a groove)" : "",
           " | Drill/print mating holes Ø", D + 0.3, " mm | Pairs with: ", SIZE, " washers (Fasteners), ", SIZE, " bushings (Spacers & Standoffs)"));

// Does it fit the bed? Each piece as [name, x, y]; a piece that doesn't fit straight may still fit corner to corner.
PIECES = concat(
  PIN_MODE ? [] : part == "tool_only" ? [["tool", TOOL_X, TOOL_YN + TOOL_YP]] :
  concat(cell_bolts > 0 ? [[IS_ROD ? "rod" : "bolt", bolt_fx, bolt_fy]] : [],
         // a hex nut turned 15° needs the least room: 0.966 × across the corners each way
         cell_nuts > 0 ? [["nut", KNURLED_NUT ? nut_width : nut_width * cos(15), KNURLED_NUT ? nut_width : nut_width * cos(15)]] : [],
         cell_washers > 0 ? [["washer", washer_width, washer_width]] : [],
         TOOL_ON_PLATE ? [["tool", TOOL_X, TOOL_YN + TOOL_YP]] : []),
  PIN_MODE && part != "clip" ? [["pin", PIN_TOT, PIN_HD]] : []);
function fits_straight(p) = max(p[1], p[2]) <= bed_size && min(p[1], p[2]) <= bed_size;
function fits_diag(p) = (p[1] + p[2]) / sqrt(2) <= bed_size;
TOO_BIG  = [for (p = PIECES) if (!fits_straight(p) && !fits_diag(p)) p];
DIAG     = [for (p = PIECES) if (!fits_straight(p) && fits_diag(p)) p];
PLATE_X  = cols * cell_w_eff - spacing;
PLATE_Y  = rows * cell_d_eff - spacing;
TALLEST  = max(cell_nuts > 0 ? NUT_TOTAL_H : 0, cell_bolts > 0 ? (UPRIGHT ? (IS_ROD ? ROD_L : BOLT_LEN) : bolt_style == "split" ? max(HALF_W, ROD_RMAX) : max(FLAT_T, ROD_FLAT_T)) : 0);
// a split bolt or rod is two halves side by side; the flat style is half as wide
FLAT_HINT = bolt_style == "split" ? let (fp = ["", bolt_fx, IS_ROD ? 2 * ROD_RMAX : 2 * HALF_W]) (fits_straight(fp) ? " Flat-Sided style is half as wide and fits." : "") : "";
for (p = TOO_BIG)
  echo(str("[SPEC] WARNING: The ", p[0], " is ", hf_r(p[1], 1), " × ", hf_r(p[2], 1), " mm on the plate: it won't fit a ", bed_size,
           " mm bed even corner to corner. Make it shorter or smaller, or print it on a bigger printer.", p[0] == "bolt" || p[0] == "rod" ? FLAT_HINT : ""));
for (p = DIAG)
  echo(str("[SPEC] WARNING: The ", p[0], " (", hf_r(p[1], 1), " × ", hf_r(p[2], 1), " mm on the plate) only fits a ", bed_size,
           " mm bed corner to corner: turn it 45° in the slicer, and print it on its own plate.", p[0] == "bolt" || p[0] == "rod" ? FLAT_HINT : ""));
if (len(TOO_BIG) == 0 && len(DIAG) == 0 && (PLATE_X > bed_size || PLATE_Y > bed_size))
  echo(str("[SPEC] WARNING: The whole plate is ", hf_r(PLATE_X, 1), " × ", hf_r(PLATE_Y, 1), " mm, bigger than a ", bed_size,
           " mm bed: print the pieces on separate plates (Which Part(s) to Generate) or fewer sets at a time."));
if (TALLEST > 250)
  echo(str("[SPEC] WARNING: The tallest piece is ", hf_r(TALLEST, 1), " mm high; check your printer's height."));

module one_set() {
  if (PIN_MODE) {
    if (part != "clip") axle_pin();
    if (part == "clip" || (part == "pin_clip" && !USE_XH)) for (k = [0 : clips_per_pin - 1]) {
      cw = ROOT_D + 2 * max(2.2, D * 0.35) + 7;
      translate([(part == "clip" ? 0 : PIN_TOT + spacing) + 7 + cw / 2 - 3.5 + k * (cw + spacing), 0, 0]) retaining_clip();
    }
  } else if (part == "tool_only") {
    translate([TOOL_KEY ? 0 : wrench_head_r(S), 0, 0]) matching_tool();
  } else {
    if (cell_bolts > 0) translate([LYING ? 0 : bolt_fx / 2, 0, 0]) { if (IS_ROD) rod_printed(); else bolt_printed(); }
    if (cell_nuts > 0) for (j = [0 : cell_nuts - 1])
      translate([cell_bolts * (bolt_fx + spacing) + nut_width / 2 + j * (nut_width + spacing), 0, 0])
        any_nut();
    if (cell_washers > 0) for (k = [0 : cell_washers - 1])
      translate([cell_bolts * (bolt_fx + spacing) + cell_nuts * (nut_width + spacing) + washer_width / 2 + k * (washer_width + spacing), 0, 0])
        washer();
    if (TOOL_ON_PLATE) {
      translate([TOOL_KEY ? 0 : wrench_head_r(S), -TOOL_DY, 0])
        matching_tool();
    }
  }
}

// Object names for the .3MF, left to right (the app splits the plate into separate objects and only
// uses these names when they match the pieces it finds; otherwise it numbers them)
function name_list(name, n) = n <= 0 ? "" : n == 1 ? name : str(name, ",", name_list(name, n - 1));
function join2(a, b) = a == "" ? b : b == "" ? a : str(a, ",", b);
if (fit_test == "" && quantity == 1 && !PIN_MODE && part != "tool_only" && !include_tool)
  echo(str("[PARTS] ", join2(join2(name_list(IS_ROD ? "Rod" : "Bolt", cell_bolts), name_list(nut_style == "hex" ? "Nut" : nut_style == "acorn" ? "Acorn_Nut" : nut_style == "knurled" ? "Knurled_Nut" : "Knurled_Acorn_Nut", cell_nuts)), name_list("Washer", cell_washers))));

// ---------------------------------------------------------------------
// Thread-fit self test: the round bolt (or rod) standing up, and the nut screwed onto it.
// The thread ribbon starts its helix at (its own z) - P, so the nut is in step when its ribbon start
// is a whole number of pitches from the bolt's.
// ---------------------------------------------------------------------
FT_HH     = head_type == "none" ? 0 : HEAD_LEN;
FT_TZ     = IS_ROD ? ROD_Z1 - 0.01 : head_type == "none" ? (UL > 0 ? UL - 0.01 : 0) : FT_HH + L - TL - 0.01;   // thread origin
FT_TEND   = IS_ROD ? ROD_L : FT_HH + L;                                                                       // thread end (tip)
FT_NZ     = ACORN ? -1 : -1;                                     // both nuts start their thread cutter 1 mm below their base
FT_BASE   = FT_TZ - FT_NZ;                                       // a nut base in step with the bolt's thread
FT_K      = ACORN ? ceil((FT_TEND - NUT_BODY_H - FT_BASE) / P)  // acorn: the bolt tip just inside its thread
                  : floor((FT_TEND - NUT_BODY_H - FT_BASE) / P); // hex: the nut's top at or below the tip
FT_ZN     = FT_BASE + FT_K * P + (fit_test == "offset" ? P / 2 : 0);
if (fit_test != "")
  echo(str("[FIT] D=", D, " P=", P, " depth=", T_DEPTH, " bolt_r=", R_BT, " nut_r=", RN_NUT, " nut_z=", FT_ZN, " nut_h=", NUT_BODY_H,
           " thread_from=", FT_TZ, " thread_to=", FT_TEND, " engagement=", T_DEPTH - (RN_NUT - R_BT)));
module ft_male() { if (IS_ROD) rod_round(); else bolt(); }
module ft_nut()  { translate([0, 0, FT_ZN]) any_nut(); }

if (fit_test == "bolt") ft_male();
else if (fit_test == "nut") ft_nut();
else if (fit_test == "interference" || fit_test == "offset") intersection() { ft_male(); ft_nut(); }
else
for (i = [0 : quantity - 1])
  translate([(i % cols) * cell_w_eff, floor(i / cols) * cell_d_eff, 0])
    one_set();
