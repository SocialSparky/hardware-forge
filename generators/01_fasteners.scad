// @title Fasteners (Bolts, Nuts, Washers & Pins)
// @group Fasteners & Shop Hardware
// =====================================================================
//  01_FASTENERS.SCAD — Powered by the Split & Fold Bolt Engine
//  Strong bolts printed lying on the plate (M3 - M24), nuts, washers & optional tools!
// =====================================================================

/* [1. Bolt & Fastener Style] */
// Select Printing Style [split:Split & Fold Bolt (Two Halves Joined by Head Hinge — Strongest!), flat:Flat-Sided One-Piece Lying Bolt]
bolt_style = "split";

// Which Part(s) to Generate [both:Bolt + Nut (+ Washers per Setting Below), full_set:Bolt + Nut + 2 Washers (One Each Side), bolt:Bolt Only, nut:Nut Only, washer:Washer Only, tool_only:Matching Installation Tool Only, pin_clip:Axle Pin + Retaining Clip (No Threads), pin:Axle Pin Only, clip:Retaining Clip Only]
part = "both";

// Include Matching Installation Tool on Build Plate (Allen Key / Wrench — Optional!)
include_tool = false;

/* [2. Thread Size & Type] */
// Thread Profile Type [print:Print Thread — Coarse & Deep Teeth (Recommended for 3D Printing!), iso:Standard Thread — Fits Real Metal Nuts & Bolts (ISO Metric / UNC Inch)]
thread_type = "print";

// Measurement System [metric:Metric, imperial:Inch (UNC)]
unit_system = "metric";

// Metric Size [M3:M3, M4:M4, M5:M5, M6:M6, M8:M8, M10:M10, M12:M12, M14:M14, M16:M16, M20:M20, M24:M24] @show_if(unit_system=metric)
size = "M8";

// Inch Size (UNC Coarse) [#4-40:#4-40, #6-32:#6-32, #8-32:#8-32, #10-24:#10-24, 1/4-20:1/4"-20, 5/16-18:5/16"-18, 3/8-16:3/8"-16, 7/16-14:7/16"-14, 1/2-13:1/2"-13, 5/8-11:5/8"-11, 3/4-10:3/4"-10] @show_if(unit_system=imperial)
size_imperial = "1/4-20";

// Thread Direction [right:Right-Hand (Standard), left:Left-Hand (Reverse)]
thread_hand = "right";

// Custom Pitch Override in mm (0 = Automatic Print Thread or ISO Coarse Pitch)
custom_pitch = 0;

/* [3. Bolt Head & Length] */
// Head Type [hex:Hex Head (Wrench Flats), socket:Socket Head (Allen Key), knurled:Knurled Thumb Wheel (Hand Grip), none:No Head (Threaded Stud / Rod)]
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

/* [4. Split & Fold Hinge Settings] */
// Split Hinge Thickness in mm (2-3 Layers) [0.4:0.4 mm (PLA), 0.6:0.6 mm (Default / PETG), 0.8:0.8 mm (Heavy)] @show_if(bolt_style=split)
hinge_thickness = 0.6;

// Gap Between the Two Halves in mm (= Hinge Length) [1.5:1.5 mm, 2.0:2.0 mm (Default), 3.0:3.0 mm] @show_if(bolt_style=split)
hinge_gap = 2.0;

// Flatten Top of Each Split Half — Threaded Part Only; the Smooth Shank Stays Round (% of Diameter — Removes Top Blobs) [8:8%, 12:12% (Default), 15:15%, 20:20%] @show_if(bolt_style=split)
split_top_cut = 12;

// Flat Mode: Top & Bottom Cut (% of Diameter) [10:10%, 15:15% (Default), 20:20%, 25:25%] @show_if(bolt_style=flat)
flat_cut = 15;

/* [5. Nut & Washer Options] */
// Nut Style [hex:Standard Hex Nut, acorn:Acorn / Cap Nut (Domed Closed End — Covers the Bolt Tip), knurled:Knurled Thumb Nut (Tighten by Hand — No Tools), knurled_acorn:Knurled Acorn Thumb Nut (Hand-Tighten + Domed Cap)]
nut_style = "hex";

// Nut Height in mm (0 = ISO Standard Height)
nut_height = 0;

// Countersink Thread Entry on Both Sides of Nut
chamfer_nut = true;

// Washers per Bolt [0:0 (No Washers), 1:1 Washer (Under the Head or the Nut), 2:2 Washers (One Under the Head, One Under the Nut)] @show_if(part=both|bolt|washer)
washers_per_bolt = 1;

// Washer Size [standard:Standard Flat Washer (ISO 7089), fender:Fender / Large Washer (DIN 9021 — About 3× the Bolt Size), custom:Custom Outer Diameter]
washer_size = "standard";

// Custom Washer Outer Diameter (mm) [10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm] @show_if(washer_size=custom)
washer_custom_od = 20;

// Washer Hole Fit [auto:Auto (Snug on the Printed Bolt in This Set; Standard for Washer Only), snug:Snug on a Printed Bolt, standard:Standard (Fits a Metal Bolt)]
washer_fit = "auto";

// Washer Shape [round:Round Washer, square:Square Plate Washer]
washer_shape = "round";

/* [6. Axle Pin & Retaining Clip] */
// Pin Head [round:Round Flat Head (Clevis Pin), none:Headless (Retainer at Both Ends)] @show_if(part=pin_clip|pin)
pin_head = "round";

// Axle Pin Grip Length (mm) — Space Between the Head and the Retainer [5:5 mm, 10:10 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 35:35 mm, 40:40 mm, 50:50 mm, 60:60 mm, 75:75 mm, 100:100 mm] @show_if(part=pin_clip|pin)
pin_grip_length = 20;

// How the Pin Is Held In [groove:Groove + Printed Snap-On Clip, cross_hole:Cross Hole for Filament / Cotter Pin / R-Clip (5 mm+ Pins)] @show_if(part=pin_clip|pin)
pin_retainer = "groove";

// Clips per Pin [1:1 Clip, 2:2 Clips (1 Spare / Headless Pin)] @show_if(part=pin_clip|clip)
clips_per_pin = 1;

/* [7. Print Clearance & Quantity] */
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

// Nuts per Bolt [1:1 Nut, 2:2 Nuts (Nut + Jam Nut)]
nuts_per_bolt = 1;

/* [Hidden] */
washer_outer = 0;
washer_thickness = 0;
washer_hole_clearance = 0.2;
washer_corner_radius = 1;
columns = 0;
quality = 64;
spacing = 6;
eps = 0.01;

IMP = unit_system == "imperial";
SIZE = IMP ? size_imperial : size;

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
table = IMP ? table_in : table_mm;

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
washer_table = IMP ? washer_in : washer_mm;
fender_table = IMP ? fender_in : fender_mm;

idx = [for (i = [0:len(table)-1]) if (table[i][0] == SIZE) i][0];
row = table[is_undef(idx) ? 4 : idx];

D       = row[1];
PRINT_THREAD = thread_type == "print";
P_PRINT = max(1, round(D * 0.25 * 4) / 4);
P       = custom_pitch > 0 ? custom_pitch : (PRINT_THREAD ? P_PRINT : row[2]);
S       = row[3];
NUT_H   = nut_height > 0 ? nut_height : row[4];
HEAD_K  = row[5];
KEY     = row[6];
LEFT    = thread_hand == "left";
N       = quality;
KNURL_D = max(12.0, D * 2.2);
KNURL_H = max(5.5, HEAD_K * 1.35);

W_COUNT = (part == "full_set") ? 2 : washers_per_bolt;                                                  // washers in this set
W_ROW_SEL = (washer_size == "fender" ? fender_table : washer_table)[is_undef(idx) ? 4 : idx];          // [hole, OD, thickness]
WT_ONE  = washer_thickness > 0 ? washer_thickness : max(1.0, W_ROW_SEL[2]);                                // one washer's thickness
UL_ADD  = add_washer_thickness ? W_COUNT * WT_ONE : 0;                                           // washers added to the smooth section
UL      = max(0, IMP ? inch_shank * 25.4 : unthreaded_length) + UL_ADD;  // smooth shank next to the head
TL      = max(1, IMP ? max(inch_length - inch_shank, 0.125) * 25.4 : threaded_length);            // threaded section at the tip
L       = UL + TL;                            // total length under the head

T_DEPTH = PRINT_THREAD ? 0.45 * P : 0.5413 * P;

AUTO_CL = max(0.15, min(0.6, 0.32 * P));
BOLT_CL = clearance_mode == "auto" ? max(0, AUTO_CL + clearance_tweak) : bolt_clearance;
NUT_CL  = clearance_mode == "auto" ? max(0, AUTO_CL + clearance_tweak) : nut_clearance;
if (!(part == "pin_clip" || part == "pin" || part == "clip")) echo(str("[SPEC] ", SIZE, PRINT_THREAD ? " (Print Thread)" : (IMP ? " (UNC)" : " (ISO)"), " P=", P, " mm | Head: ", head_type, (cell_washers > 0 ? str(" | Washer: ", washer_size == "fender" ? "fender " : washer_size == "custom" ? "custom " : "", "Ø", W_OUT, " × ", W_T, " mm, hole Ø", W_HOLE, W_SNUG ? " (snug on the printed bolt)" : " (standard)") : ""), " | Length: ", UL, " unthreaded", UL_ADD > 0 ? str(" (", unthreaded_length, " + ", W_COUNT, " washer", W_COUNT > 1 ? "s" : "", " × ", WT_ONE, ")") : "", " + ", TL, " threaded = ", L, " mm",
    ((nut_style == "acorn" || nut_style == "knurled_acorn") && (part == "both" || part == "full_set" || part == "nut")) ? " | Acorn nut: print dome-up; the closed end limits how far the bolt can go in, so keep the bolt tip within the nut body plus a few threads" : ""));

module thread_ribbon(R, len) {
  r0 = R - T_DEPTH;
  ri = r0 - 0.1 * P;
  prof = PRINT_THREAD ? [[ri, -0.37*P], [R, -0.15*P], [R, 0.15*P], [ri, 0.37*P]]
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

module knurled_body(d_k, h_k) {
  union() {
    rotate_extrude($fn = N)
      polygon([[0, 0], [d_k/2 - 0.6, 0], [d_k/2, 0.6],
               [d_k/2, h_k - 0.6], [d_k/2 - 0.6, h_k], [0, h_k]]);
    for (a = [0 : 24 : 336])
      rotate([0, 0, a])
      translate([d_k/2, 0, h_k/2])
        cylinder(d = max(1.5, D * 0.22), h = h_k - 1.0, center = true, $fn = 16);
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
        knurled_body(KNURL_D, hh);
      } else {
        dh = 1.5 * D;
        difference() {
          rotate_extrude($fn = N)
            polygon([[0, 0], [dh/2 - 0.5, 0], [dh/2, 0.5],
                     [dh/2, hh - 0.5], [dh/2 - 0.5, hh], [0, hh]]);
          translate([0, 0, -eps])
            cylinder(d = (KEY + socket_clearance) / cos(30),
                     h = 0.6 * D + eps, $fn = 6);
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
BIG       = 2 * (KNURL_D + S + D + BOLT_LEN);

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
  if (bolt_style == "flat") bolt_flat();
  else bolt_split();
}

// Knurled (thumb) nuts use the knurled bolt-head grip and are a bit taller than a hex nut, for finger room
KNURLED_NUT = (nut_style == "knurled" || nut_style == "knurled_acorn");
NUT_BODY_H  = KNURLED_NUT ? max(NUT_H, KNURL_H, 0.9 * D) : NUT_H;
NUT_OUTER_D = KNURLED_NUT ? KNURL_D + max(1.5, D * 0.22) : S / cos(30);   // across the corners / ribs

module nut_body(h) {
  if (KNURLED_NUT) knurled_body(KNURL_D, h); else hex_body(S, h);
}

module fastener_nut() {
  Rn = (D + NUT_CL) / 2;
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

// Acorn (cap) nut: hex body + dome, blind thread that ends in a 45° point (prints without a flat ceiling)
module acorn_nut() {
  Rn  = (D + NUT_CL) / 2;
  r0  = Rn - T_DEPTH;
  c   = Rn - r0 + 0.2;
  H   = NUT_BODY_H;
  rd  = KNURLED_NUT ? KNURL_D / 2 - 0.6 : 0.475 * S;   // dome radius = top edge of the body (inside its chamfer)
  dh  = max(rd * 0.85, D * 0.6);                     // dome height
  thr = max(H, H + dh - r0 - max(1.2, D * 0.15));    // threaded depth, leaving a solid wall at the top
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
      thread_raw(Rn, thr);
      translate([0, 0, -1]) cylinder(r = Rn + 1, h = thr + 1, $fn = N);
    }
    translate([0, 0, thr - eps]) cylinder(r1 = r0, r2 = 0.2, h = r0 - 0.2, $fn = N);   // drill-point end
    if (chamfer_nut)
      translate([0, 0, -eps]) cylinder(r1 = Rn + 0.2, r2 = r0 - 0.01, h = c, $fn = N);
  }
}

module any_nut() {
  if (nut_style == "acorn" || nut_style == "knurled_acorn") acorn_nut(); else fastener_nut();
}

WROW    = W_ROW_SEL;
// Printed bolts are thinner than metal ones (thread clearance), so a standard washer hole is sloppy on them.
// Snug = the printed bolt's outside diameter + 0.35 mm (horizontal holes print slightly small).
W_SNUG  = washer_fit == "snug" || (washer_fit == "auto" && (part == "both" || part == "full_set" || part == "bolt"));   // a washer printed with its bolt fits it snugly (it holds a split bolt's head halves together)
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
module printable_allen_key(af_size) {

  k_af    = af_size - 0.12;
  k_rad   = (k_af / cos(30)) / 2;
  long_l  = max(45, af_size * 10);
  short_l = max(16, af_size * 3.8);
  
  // Calculate if it's a whole or half metric size for the notches
  whole_mm = floor(af_size + 0.01);
  rem_mm   = abs(af_size - whole_mm);
  is_metric_whole = (rem_mm < 0.05);
  is_metric_half  = (abs(rem_mm - 0.5) < 0.05);

  translate([0, 0, k_af / 2])
  difference() {
    union() {
      rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(r = k_rad, h = long_l, $fn = 6);
      hull() {
        rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(r = k_rad, h = 1.0, $fn = 6);
        rotate([90, 0, 0]) rotate([0, 0, 30]) cylinder(r = k_rad, h = 1.0, $fn = 6);
      }
      rotate([90, 0, 0]) rotate([0, 0, 30]) cylinder(r = k_rad, h = short_l, $fn = 6);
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
  head_r = w_af * 0.95;
  thick  = max(4.0, min(7.0, s_flats * 0.45));
  arm_l  = max(45, s_flats * 4.5);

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

module matching_tool() {
  if (head_type == "socket") {
    printable_allen_key(KEY);
  } else {
    printable_hex_wrench(S);
  }
}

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
if (PIN_MODE)
  echo(str("[SPEC] Axle Pin ", SIZE, " (Ø", PIN_D, " mm) | Grip length: ", PIN_L, " mm (head to retainer) | Retainer: ",
           USE_XH ? str("cross hole Ø", XHOLE_D, " mm — use 1.75 mm filament", D >= 10 ? ", a 3 mm cotter pin or an R-clip" : " or a cotter pin")
                  : str("groove + snap clip (", CLIP_T, " mm thick)"),
           (pin_retainer == "cross_hole" && D < 5) ? " (cross hole needs 5 mm+ pins, using a groove)" : "",
           " | Drill/print mating holes Ø", D + 0.3, " mm | Pairs with: ", SIZE, " washers (Fasteners), ", SIZE, " bushings (Spacers & Standoffs)"));

head_width = head_type == "socket" ? 1.5 * D : (head_type == "knurled" ? KNURL_D : (head_type == "none" ? D : S / cos(30)));
LYING      = true;
bolt_fx = LYING ? BOLT_LEN : head_width;
bolt_fy = bolt_style == "split" ? 4 * HALF_W + hinge_gap : 2 * HALF_W;
nut_width  = NUT_OUTER_D;
washer_width = W_OUT;

cell_bolts   = (part == "both" || part == "full_set" || part == "bolt") ? 1 : 0;
cell_nuts    = (part == "both" || part == "full_set" || part == "nut") ? nuts_per_bolt : 0;
cell_washers = (part == "both" || part == "full_set" || part == "bolt") ? W_COUNT : part == "washer" ? max(1, washers_per_bolt) : 0;
cell_w = cell_bolts * (bolt_fx + spacing) + cell_nuts * (nut_width + spacing) + cell_washers * (washer_width + spacing);
cell_d = max(cell_bolts > 0 ? bolt_fy : 0, cell_nuts > 0 ? nut_width : 0, cell_washers > 0 ? washer_width : 0) + spacing;

PIN_CELL_W = (part == "clip" ? 0 : PIN_TOT + spacing) + ((part == "pin" || (part == "pin_clip" && USE_XH)) ? 0 : clips_per_pin * (ROOT_D + 2 * max(2.2, D * 0.35) + 7 + spacing));

cell_w_eff = PIN_MODE ? PIN_CELL_W : cell_w;
cell_d_eff = PIN_MODE ? max(PIN_HD, 2 * (ROOT_D / 2 + max(2.2, D * 0.35))) + spacing : cell_d;
cols = columns > 0 ? min(columns, quantity) : max(1, ceil(sqrt(quantity * cell_d_eff / cell_w_eff)));
rows = ceil(quantity / cols);

module one_set() {
  if (PIN_MODE) {
    if (part != "clip") axle_pin();
    if (part == "clip" || (part == "pin_clip" && !USE_XH)) for (k = [0 : clips_per_pin - 1]) {
      cw = ROOT_D + 2 * max(2.2, D * 0.35) + 7;
      translate([(part == "clip" ? 0 : PIN_TOT + spacing) + 7 + cw / 2 - 3.5 + k * (cw + spacing), 0, 0]) retaining_clip();
    }
  } else if (part == "tool_only") {
    matching_tool();
  } else {
    if (cell_bolts > 0) translate([LYING ? 0 : head_width / 2, 0, 0]) bolt_printed();
    if (cell_nuts > 0) for (j = [0 : cell_nuts - 1])
      translate([cell_bolts * (bolt_fx + spacing) + nut_width / 2 + j * (nut_width + spacing), 0, 0])
        any_nut();
    if (cell_washers > 0) for (k = [0 : cell_washers - 1])
      translate([cell_bolts * (bolt_fx + spacing) + cell_nuts * (nut_width + spacing) + washer_width / 2 + k * (washer_width + spacing), 0, 0])
        washer();
    if (include_tool) {
      translate([0, -(bolt_fy / 2 + 18), 0])
        matching_tool();
    }
  }
}

// Object names for the .3MF, left to right (the app splits the plate into separate objects and only
// uses these names when they match the pieces it finds; otherwise it numbers them)
function name_list(name, n) = n <= 0 ? "" : n == 1 ? name : str(name, ",", name_list(name, n - 1));
function join2(a, b) = a == "" ? b : b == "" ? a : str(a, ",", b);
if (quantity == 1 && !PIN_MODE && part != "tool_only" && !include_tool)
  echo(str("[PARTS] ", join2(join2(name_list("Bolt", cell_bolts), name_list(nut_style == "hex" ? "Nut" : nut_style == "acorn" ? "Acorn_Nut" : nut_style == "knurled" ? "Knurled_Nut" : "Knurled_Acorn_Nut", cell_nuts)), name_list("Washer", cell_washers))));

for (i = [0 : quantity - 1])
  translate([(i % cols) * cell_w_eff, floor(i / cols) * cell_d_eff, 0])
    one_set();
