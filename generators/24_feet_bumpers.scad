// @title Feet & Bumpers
// @group Fasteners & Shop Hardware
// =====================================================================
//  24_FEET_BUMPERS.SCAD — Feet, Bumpers, Leg Caps & Leveling Feet
//  Print bumpers, pads and leg caps in TPU (95A) for grip and quiet;
//  print leveling-foot threads in PLA / PETG.
// =====================================================================

include <BOSL2/std.scad>
include <BOSL2/threading.scad>

/* [1. Type] */
// Foot / Bumper Type [dome_bumper:Dome Bumper (Cabinet Doors, Lids, Device Feet), round_pad:Round Flat Foot, square_pad:Square Flat Foot, leg_cap:Leg Cap / Chair Tip (Slides Over a Leg), leveling_foot:Leveling Foot (Screw Adjusts the Height)]
foot_type = "dome_bumper";

// How Many to Print [1:1, 2:2, 4:4 (Default), 6:6, 8:8, 12:12, 16:16]
quantity = 4;

/* [2. Size] */
// Diameter or Width (mm) [8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm] @show_if(foot_type=dome_bumper|round_pad|square_pad)
foot_size = 12;

// Height (mm) [1.5:1.5 mm, 2:2 mm, 3:3 mm, 4:4 mm, 5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm, 15:15 mm, 20:20 mm] @show_if(foot_type=dome_bumper|round_pad|square_pad)
foot_height = 3;

// Mounting [adhesive:Flat Back (Stick-On Tape or Glue), screw:Countersunk Screw Hole, magnet:Magnet Pocket in the Back] @show_if(foot_type=dome_bumper|round_pad|square_pad)
mount = "adhesive";

// Screw Size (Countersunk) [2.5:#2 / M2.5, 3:#4 / M3, 3.5:#6 / M3.5, 4:#8 / M4, 5:#10 / M5] @show_if(mount=screw)
screw_size = 3.5;

// Magnet Diameter (mm) [5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm] @show_if(mount=magnet)
magnet_d = 8;

// Magnet Thickness (mm) [1:1 mm, 1.5:1.5 mm, 2:2 mm, 3:3 mm] @show_if(mount=magnet)
magnet_t = 2;

/* [3. Leg Cap] */
// Leg Shape [round:Round Leg, square:Square / Rectangular Leg] @show_if(foot_type=leg_cap)
leg_shape = "round";

// Leg Diameter or Width (mm) [12:12 mm, 16:16 mm, 19:19 mm (3/4"), 22:22 mm (7/8"), 25:25 mm (1"), 32:32 mm (1-1/4"), 38:38 mm (1-1/2"), 45:45 mm] @show_if(foot_type=leg_cap)
leg_size = 25;

// Second Side for Rectangular Legs in mm (0 = Square) @show_if(leg_shape=square)
leg_size_b = 0;

// How Far the Cap Slides Up the Leg (mm) [8:8 mm, 12:12 mm, 15:15 mm (Default), 20:20 mm, 25:25 mm] @show_if(foot_type=leg_cap)
cap_depth = 15;

// Floor Pad Thickness Under the Leg (mm) [2:2 mm, 3:3 mm (Default), 4:4 mm, 6:6 mm] @show_if(foot_type=leg_cap)
cap_floor = 3;

// Recess for a Felt / Rubber Pad Under the Cap (mm deep, 0 = None) [0:None, 1:1 mm, 1.5:1.5 mm, 2:2 mm] @show_if(foot_type=leg_cap)
felt_recess = 0;

/* [4. Leveling Foot] */
// Thread Size [6:M6, 8:M8 (Default), 10:M10, 12:M12, 6.35:1/4"-20, 7.938:5/16"-18, 9.525:3/8"-16, 12.7:1/2"-13] @show_if(foot_type=leveling_foot)
level_thread = 8;

// Adjustment Range — How Much Thread Sticks Up (mm) [10:10 mm, 15:15 mm, 20:20 mm (Default), 30:30 mm, 40:40 mm] @show_if(foot_type=leveling_foot)
level_travel = 20;

// Foot Pad Diameter (mm) [20:20 mm, 25:25 mm, 30:30 mm (Default), 40:40 mm, 50:50 mm] @show_if(foot_type=leveling_foot)
level_pad_d = 30;

// Parts to Print [all:Foot + Receiver Plate + Lock Nut, foot:Foot Only (Screws Into a Metal Insert / Nut), plate:Receiver Plate Only, nut:Lock Nut Only] @show_if(foot_type=leveling_foot)
level_parts = "all";

/* [5. Fit] */
// Leg Cap Fit Around the Leg, per Side (mm) [0:0.00 mm (Tight — TPU), 0.15:0.15 mm (Snug), 0.3:0.30 mm (Easy — PLA / PETG)] @fit(snug) @show_if(foot_type=leg_cap)
cap_clearance = 0.15;

// Magnet Pocket Fit (Added to the Magnet Diameter, mm) [0:0.00 mm (Press Fit), 0.1:0.10 mm (Standard), 0.2:0.20 mm (Glue In)] @fit(snug,2) @show_if(foot_type=dome_bumper|round_pad|square_pad, mount=magnet)
magnet_fit = 0.1;

// Thread Fit (Leveling Foot, mm) [0.1:0.10 mm (Tight), 0.2:0.20 mm (Standard), 0.3:0.30 mm (Loose)] @fit(free) @show_if(foot_type=leveling_foot)
thread_fit = 0.2;

/* [Hidden] */
$fn = 64;
eps = 0.01;
function fmt(v) = round(v * 100) / 100;

D  = foot_size;
H  = foot_height;
CS_D = screw_size * 2 + 0.6;                    // countersink diameter
HOLE = screw_size + 0.3;
CS_H = (CS_D - HOLE) / 2;
MAG_D = magnet_d + magnet_fit;
MAG_T = magnet_t + 0.2;

// Mounting cuts, measured from the back (z = 0, on the bed) for bumpers and pads
module mount_cut(top_h) {
    if (mount == "screw") {
        // screw from the floor side into the furniture: countersink at the floor face
        translate([0, 0, -1]) cylinder(d = HOLE, h = top_h + 2, $fn = 32);
        translate([0, 0, top_h - CS_H]) cylinder(d1 = HOLE, d2 = CS_D, h = CS_H + eps, $fn = 32);
    } else if (mount == "magnet") {
        translate([0, 0, -eps]) cylinder(d = MAG_D, h = MAG_T + eps, $fn = 48);
    }
}
// Rings on the back give the glue / tape something to grip and let air escape
module back_texture(r) {
    if (mount == "adhesive" && r > 5)
        for (rr = [r * 0.35 : 2.5 : r - 1.5])
            translate([0, 0, -eps]) difference() { cylinder(r = rr + 0.4, h = 0.4 + eps); cylinder(r = rr - 0.4, h = 0.4 + eps); }
}

// Dome bumper: flat back on the bed, dome up (the dome touches the floor / door)
module dome_bumper() {
    r = D / 2;
    // spherical cap of height H over a circle of radius r
    R = (r * r + H * H) / (2 * H);
    difference() {
        intersection() {
            translate([0, 0, H - R]) sphere(r = R, $fn = 96);
            cylinder(r = r, h = H, $fn = 96);
        }
        mount_cut(H);
        back_texture(r);
    }
}

module pad(square_shape) {
    ch = min(0.8, H * 0.25);
    difference() {
        if (square_shape) cuboid([D, D, H], rounding = min(2, D * 0.12), edges = "Z", chamfer = 0, anchor = BOTTOM);
        else rotate_extrude($fn = 96) polygon([[0, 0], [D / 2, 0], [D / 2, H - ch], [D / 2 - ch, H], [0, H]]);
        mount_cut(H);
        back_texture(D / 2);
    }
}

// Leg cap: a cup that slides over the leg; printed open end up
LEG_A = leg_size;
LEG_B = leg_shape == "square" && leg_size_b > 0 ? leg_size_b : leg_size;
CAP_WALL = max(1.6, LEG_A * 0.07);
module leg_outline(grow) {
    if (leg_shape == "round") circle(d = LEG_A + 2 * grow, $fn = 96);
    else offset(r = 1 + grow) square([LEG_A - 2, LEG_B - 2], center = true);
}
module leg_cap() {
    total = cap_floor + cap_depth;
    difference() {
        union() {
            // slight outward flare at the floor for stability
            linear_extrude(height = total) leg_outline(cap_clearance + CAP_WALL);
            linear_extrude(height = cap_floor) offset(delta = 1) leg_outline(cap_clearance + CAP_WALL);
        }
        translate([0, 0, cap_floor]) linear_extrude(height = total) leg_outline(cap_clearance);
        // grip ribs are left by cutting shallow flutes from the bore wall
        if (felt_recess > 0) translate([0, 0, -eps]) linear_extrude(height = felt_recess + eps) offset(delta = -1.5) leg_outline(cap_clearance + CAP_WALL);
    }
    // small inward ribs that squeeze the leg (four for round, one per side for square)
    // (on a square leg they sit mid-side, where the wall is closest; at the corners they'd float free)
    rib_h = cap_depth * 0.7;
    for (a = [0 : 90 : 270]) rotate(a + (leg_shape == "round" ? 45 : 0))
        translate([(leg_shape == "round" ? LEG_A : (a % 180 == 0 ? LEG_A : LEG_B)) / 2 + cap_clearance - 0.35, -0.6, cap_floor])
            cube([0.35 + 0.6, 1.2, rib_h]);
}

// Leveling foot: pad + threaded stud, receiver plate with internal thread, knurled lock nut
LT = level_thread;
// [dia, pitch, name]: metric coarse, then UNC
LTHREADS = [[6, 1.0, "M6"], [8, 1.25, "M8"], [10, 1.5, "M10"], [12, 1.75, "M12"],
            [6.35, 1.27, "1/4\"-20"], [7.938, 1.411, "5/16\"-18"], [9.525, 1.588, "3/8\"-16"], [12.7, 1.954, "1/2\"-13"]];
LT_ROW = [for (r = LTHREADS) if (abs(r[0] - LT) < 0.01) r];
LP = len(LT_ROW) ? LT_ROW[0][1] : 1.25;
LT_NAME = len(LT_ROW) ? LT_ROW[0][2] : str("M", LT);
PAD_H = 6;
module knurled_disc(d, h) {
    union() {
        cylinder(d = d - 1.2, h = h, $fn = 64);
        for (a = [0 : 360 / 18 : 359]) rotate(a) translate([d / 2 - 0.9, 0, 0]) cylinder(d = 1.8, h = h, $fn = 12);
    }
}
module leveling_foot_part() {
    // pad (with a chamfered floor edge) + hex for a wrench + threaded stud
    rotate_extrude($fn = 96) polygon([[0, 0], [level_pad_d / 2 - 1, 0], [level_pad_d / 2, 1], [level_pad_d / 2, PAD_H - 1.5], [level_pad_d / 2 - 1.5, PAD_H], [0, PAD_H]]);
    translate([0, 0, PAD_H - eps]) cylinder(d = (LT * 1.6 + 2) / cos(30), h = 5, $fn = 6);
    translate([0, 0, PAD_H + 5 - eps]) threaded_rod(d = LT - thread_fit, l = level_travel + LT, pitch = LP, bevel2 = true, anchor = BOTTOM, $fn = 48);
}
PLATE_D = max(LT * 4, 30);
PLATE_H = max(LT * 0.9, 6);
module receiver_plate() {
    difference() {
        union() {
            cyl(d = PLATE_D, h = 3, chamfer2 = 0.8, anchor = BOTTOM);
            cylinder(d = LT * 1.9, h = PLATE_H, $fn = 64);
        }
        translate([0, 0, -eps]) threaded_rod(d = LT + thread_fit, l = PLATE_H + 2 * eps, pitch = LP, internal = true, bevel = true, anchor = BOTTOM, $fn = 48);
        // three countersunk screw holes
        for (a = [90 : 120 : 330]) rotate(a) translate([PLATE_D / 2 - 4.5, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = 4.3, h = 5, $fn = 24);
            translate([0, 0, 3 - 2]) cylinder(d1 = 4.3, d2 = 8.4, h = 2 + eps, $fn = 24);
        }
    }
}
module lock_nut() {
    h = max(LT * 0.6, 4);
    difference() {
        knurled_disc(LT * 2.3, h);
        translate([0, 0, -eps]) threaded_rod(d = LT + thread_fit, l = h + 2 * eps, pitch = LP, internal = true, bevel = true, anchor = BOTTOM, $fn = 48);
    }
}

// ---------------------------------------------------------------------
// Output
// ---------------------------------------------------------------------
cols = max(1, ceil(sqrt(quantity)));
cell = foot_type == "leg_cap" ? max(LEG_A, LEG_B) + 2 * CAP_WALL + 8 :
       foot_type == "leveling_foot" ? max(level_pad_d, PLATE_D) + 6 : D + 4;

WOOD = screw_size == 2.5 ? "#2 / M2.5" : screw_size == 3 ? "#4 / M3" : screw_size == 3.5 ? "#6 / M3.5" : screw_size == 4 ? "#8 / M4" : "#10 / M5";
mount_txt = mount == "screw" ? str(", countersunk hole for a ", WOOD, " screw") :
            mount == "magnet" ? str(", pocket for a ", magnet_d, " × ", magnet_t, " mm magnet") : ", flat back for tape or glue";
echo(str("[SPEC] ",
    foot_type == "dome_bumper" ? str("Dome bumper Ø", D, " × ", H, " mm", mount_txt, " | Print in TPU, flat side down") :
    foot_type == "round_pad" ? str("Round foot Ø", D, " × ", H, " mm", mount_txt, " | Print in TPU") :
    foot_type == "square_pad" ? str("Square foot ", D, " × ", D, " × ", H, " mm", mount_txt, " | Print in TPU") :
    foot_type == "leg_cap" ? str("Leg cap for a ", leg_shape == "round" ? str("Ø", LEG_A) : str(LEG_A, " × ", LEG_B), " mm leg, ", cap_depth, " mm deep, ", cap_floor, " mm floor pad",
                                 felt_recess > 0 ? str(", ", felt_recess, " mm felt recess") : "", " | TPU grips best; with PLA / PETG use the Easy fit") :
    str("Leveling foot ", LT_NAME, ": ", level_travel, " mm of adjustment, Ø", level_pad_d, " mm pad | Screw the plate under the furniture (3 × #8 / M4 countersunk), thread the foot in, lock with the knurled nut | Print in PETG or PLA"),
    " | Qty: ", quantity));
if (mount == "screw" && (foot_type == "dome_bumper" || foot_type == "round_pad" || foot_type == "square_pad") && (CS_D > D - 2 || H < CS_H + 1))
    echo(str("[SPEC] WARNING: A ", WOOD, " countersink (Ø", fmt(CS_D), ", ", fmt(CS_H), " mm deep) is too big for a ", D, " × ", H, " mm foot. Use a bigger or taller foot, or a smaller screw."));
if (mount == "magnet" && (foot_type == "dome_bumper" || foot_type == "round_pad" || foot_type == "square_pad") && (MAG_D > D - 2 || MAG_T > H - 0.8))
    echo(str("[SPEC] WARNING: A ", magnet_d, " × ", magnet_t, " mm magnet doesn't fit a ", D, " × ", H, " mm foot (needs at least Ø", fmt(MAG_D + 2), " × ", fmt(MAG_T + 0.8), " mm)."));

// ---- shopping list
PADS = foot_type == "dome_bumper" || foot_type == "round_pad" || foot_type == "square_pad";
if (PADS && mount == "screw")
    echo(str("[BOM] ", quantity, "|", WOOD, " × 5/8\" (16 mm) countersunk wood screw|buy||", "|"));
if (PADS && mount == "magnet")
    echo(str("[BOM] ", quantity, "|", magnet_d, " × ", magnet_t, " mm neodymium disc magnet|buy|Search: ", magnet_d, "x", magnet_t, "mm neodymium disc magnets|", "|"));
if (PADS && mount == "adhesive")
    echo(str("[BOM] ", quantity, "|Double-sided foam tape or glue dot (Ø", D, " mm)|buy||", "|"));
if (foot_type == "leveling_foot")
    echo(str("[BOM] ", 3 * quantity, "|#8 × 5/8\" (M4 × 16 mm) countersunk wood screw|buy|3 per receiver plate|", "|"));

// Object names for the .3MF, left to right (one set only; more sets are numbered)
if (foot_type == "leveling_foot" && quantity == 1 && level_parts == "all") echo("[PARTS] Leveling_Foot,Receiver_Plate,Lock_Nut");
if (foot_type == "leveling_foot") {
    show_foot  = level_parts == "all" || level_parts == "foot";
    show_plate = level_parts == "all" || level_parts == "plate";
    show_nut   = level_parts == "all" || level_parts == "nut";
    for (i = [0 : quantity - 1]) translate([0, i * cell, 0]) {
        if (show_foot) leveling_foot_part();
        if (show_plate) translate([show_foot ? cell : 0, 0, 0]) receiver_plate();
        if (show_nut) translate([(show_foot ? cell : 0) + (show_plate ? (PLATE_D + LT * 2.3) / 2 + 6 : 0), 0, 0]) lock_nut();
    }
} else {
    for (i = [0 : quantity - 1]) translate([(i % cols) * cell, floor(i / cols) * cell, 0])
        if (foot_type == "dome_bumper") dome_bumper();
        else if (foot_type == "round_pad") pad(false);
        else if (foot_type == "square_pad") pad(true);
        else leg_cap();
}
