// @title Latches & Snap-Fits
// @group Motion & Mechanisms
// =====================================================================
//  25_LATCHES_SNAPFITS.SCAD — Snap-Fits, Barrel Bolts, Turn Buttons,
//  Magnet Holders and Friction Catches for boxes, doors and lids
// =====================================================================

/* [1. Type] */
// Latch Type [snap_fit:Snap-Fit Hook + Catch, barrel_bolt:Sliding Barrel Bolt (Housing + Bolt + Keeper), turn_button:Turn Button (Cabinet Door Catch), magnet_holder:Magnet Holder / Magnetic Catch, bump_catch:Friction Bump Catch (Push to Close, Pull to Open)]
latch_type = "snap_fit";

// How Many Sets to Print [1:1, 2:2, 4:4, 6:6]
quantity = 1;

/* [2. Snap-Fit Hook] */
// Parts to Print [both:Hook + Catch, hook:Hook Only (Catch Is Built Into Your Part), catch:Catch Only] @show_if(latch_type=snap_fit)
snap_parts = "both";

// Flexing Arm Length (mm) — Longer Bends More Easily [8:8 mm, 10:10 mm, 12:12 mm (Default), 15:15 mm, 20:20 mm, 25:25 mm] @show_if(latch_type=snap_fit)
arm_length = 12;

// Arm Thickness (mm) [1.2:1.2 mm, 1.6:1.6 mm (Default), 2:2 mm, 2.4:2.4 mm] @show_if(latch_type=snap_fit)
arm_thickness = 1.6;

// Arm Width (mm) [5:5 mm, 6:6 mm, 8:8 mm (Default), 10:10 mm, 12:12 mm] @show_if(latch_type=snap_fit)
arm_width = 8;

// Hook Depth — How Far It Catches (mm) [0.6:0.6 mm (Light), 0.8:0.8 mm, 1.0:1.0 mm (Default), 1.2:1.2 mm, 1.5:1.5 mm (Strong)] @show_if(latch_type=snap_fit)
hook_depth = 1.0;

// Hook Style [permanent:Permanent (Square Catch — Stays Shut), releasable:Releasable (Angled Catch — Pulls Open)] @show_if(latch_type=snap_fit)
hook_style = "releasable";

// Catch Plate Thickness (mm) — Match Your Lid / Panel [1.5:1.5 mm, 2:2 mm (Default), 2.5:2.5 mm, 3:3 mm] @show_if(latch_type=snap_fit)
catch_thickness = 2;

/* [3. Barrel Bolt] */
// Bolt Diameter (mm) [6:6 mm, 8:8 mm (Default), 10:10 mm, 12:12 mm] @show_if(latch_type=barrel_bolt)
bolt_d = 8;

// Bolt Travel (mm) [10:10 mm, 15:15 mm (Default), 20:20 mm, 30:30 mm] @show_if(latch_type=barrel_bolt)
bolt_travel = 15;

// Parts to Print [all:Housing + Bolt + Keeper, housing:Housing Only, bolt:Bolt Only, keeper:Keeper Only] @show_if(latch_type=barrel_bolt)
bolt_parts = "all";

/* [4. Turn Button] */
// Button Length (mm) [25:25 mm, 30:30 mm, 40:40 mm (Default), 50:50 mm, 60:60 mm] @show_if(latch_type=turn_button)
button_length = 40;

// Button Width (mm) [10:10 mm, 12:12 mm (Default), 15:15 mm, 20:20 mm] @show_if(latch_type=turn_button)
button_width = 12;

// Gap Under the Button — Raises It to Clear the Door Edge (mm) [0:0 mm, 1:1 mm, 2:2 mm, 3:3 mm (Default), 5:5 mm, 8:8 mm, 12:12 mm] @show_if(latch_type=turn_button)
button_offset = 3;

/* [5. Magnet Holder] */
// Magnet Diameter (mm) [5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm (Default), 12:12 mm, 15:15 mm, 20:20 mm] @show_if(latch_type=magnet_holder)
magnet_d = 10;

// Magnet Thickness (mm) [1:1 mm, 1.5:1.5 mm, 2:2 mm, 3:3 mm (Default), 4:4 mm, 5:5 mm] @show_if(latch_type=magnet_holder)
magnet_t = 3;

// Magnets per Holder [1:1, 2:2, 3:3, 4:4] @show_if(latch_type=magnet_holder)
magnet_count = 1;

// Print a Matching Pair (Door + Frame) @show_if(latch_type=magnet_holder)
magnet_pair = true;

/* [6. Mounting & Fit] */
// Mounting Screw Size [2.5:#2 / M2.5, 3:#4 / M3 (Default), 3.5:#6 / M3.5, 4:#8 / M4] @show_if(latch_type=snap_fit|barrel_bolt|turn_button|magnet_holder|bump_catch)
screw_size = 3;

// Sliding / Turning Clearance, per Side (mm) [0.15:0.15 mm (Snug), 0.25:0.25 mm (Standard), 0.35:0.35 mm (Easy)] @fit(free) @show_if(latch_type=snap_fit|barrel_bolt|turn_button)
slide_clearance = 0.25;

// Magnet Pocket Fit (Added to the Magnet Diameter, mm) [0:0.00 mm (Press Fit), 0.1:0.10 mm (Standard), 0.2:0.20 mm (Glue In)] @fit(snug,2) @show_if(latch_type=magnet_holder)
magnet_fit = 0.1;

/* [Hidden] */
$fn = 48;
eps = 0.01;
function fmt(v) = round(v * 100) / 100;
CLR  = slide_clearance;
HOLE = screw_size + 0.3;
CS_D = screw_size * 2 + 0.6;
CS_H = (CS_D - HOLE) / 2;

// Countersunk screw hole through a plate of thickness t (head on the top face)
module cs_hole(t) {
    translate([0, 0, -1]) cylinder(d = HOLE, h = t + 2, $fn = 24);
    translate([0, 0, t - CS_H]) cylinder(d1 = HOLE, d2 = CS_D, h = CS_H + eps, $fn = 24);
}

// ---------------------------------------------------------------------
// Snap-fit hook: printed on its side (profile in X/Y, width along Z), so the arm bends along its layers
// instead of across them (an arm printed standing up snaps off at a layer line)
// ---------------------------------------------------------------------
T  = arm_thickness;
L  = arm_length;
YD = hook_depth;
REL = hook_style == "releasable";
BASE_T = 3;
BASE_L = max(14, CS_D + 8);
HEAD_H = YD / tan(30) + 0.5 + (REL ? YD : 0);       // 30° lead-in face, then the catch face
STRAIN = 1.5 * T * YD / (L * L);                      // bending strain at the arm's root (fraction)
TOP = BASE_T + L + HEAD_H;
module snap_hook() {
    linear_extrude(height = arm_width)
        union() {
            // base the arm grows from, and a small root fillet
            square([BASE_L, BASE_T]);
            translate([0, BASE_T - eps]) square([T, L + HEAD_H]);
            translate([T - eps, BASE_T - eps]) difference() { square([1.2, 1.2]); translate([1.2, 1.2]) circle(r = 1.2, $fn = 24); }
            // hook head: catch face (square or 45°), 0.5 mm flat, 30° lead-in back to the arm
            translate([0, BASE_T + L])
                polygon([[T - eps, 0], [T + YD, REL ? YD : 0], [T + YD, (REL ? YD : 0) + 0.5], [T - eps, HEAD_H]]);
        }
}
// screw holes through the base, from the side the base mounts on (they run along Y in print orientation)
module snap_hook_part() {
    difference() {
        snap_hook();
        translate([T + 1.2 + (BASE_L - T - 1.2) / 2, BASE_T + eps, arm_width / 2]) rotate([90, 0, 0]) cs_hole(BASE_T + 2 * eps);
    }
}
// Catch: a plate with a window the hook pushes through; its far edge is what the hook grabs
module snap_catch() {
    win_l = T + YD + 2 * CLR + 0.4;
    win_w = arm_width + 2 * CLR;
    pl_l = win_l + 2 * (CS_D + 4);
    pl_w = win_w + 8;
    difference() {
        translate([-pl_l / 2, -pl_w / 2, 0]) cube([pl_l, pl_w, catch_thickness]);
        translate([-win_l / 2, -win_w / 2, -1]) cube([win_l, win_w, catch_thickness + 2]);
        for (s = [-1, 1]) translate([s * (win_l / 2 + 2 + CS_D / 2), 0, 0]) cs_hole(catch_thickness);
    }
}

// ---------------------------------------------------------------------
// Barrel bolt: D-shaped bolt (flat side down for printing) sliding in two guide blocks
// ---------------------------------------------------------------------
BD = bolt_d;
FLAT = BD * 0.15;                                     // flat on the bolt's underside
KNOB_D = max(5, BD * 0.75);
GUIDE_L = max(10, BD * 1.4);
H_LEN = 2 * GUIDE_L + bolt_travel + KNOB_D + 2 * CLR;  // housing length
BOLT_LEN = H_LEN + bolt_travel;                       // reaches the keeper when slid out
BASE_W = BD * 2.6 + 2 * CS_D;
module d_profile(d) {                                 // circle with a flat underside, sitting on y = 0
    translate([0, d / 2 - FLAT]) intersection() { circle(d = d, $fn = 64); translate([-d, -(d / 2 - FLAT)]) square([2 * d, 2 * d]); }
}
// channel shape: the bolt's D plus clearance, with a pointed (teardrop) roof that prints without support
module channel_profile() {
    d = BD + 2 * CLR;
    union() {
        d_profile(d);
        translate([0, d / 2 - FLAT]) polygon([[-d / 2 * cos(45), d / 2 * sin(45)], [d / 2 * cos(45), d / 2 * sin(45)], [0, d / 2 * sqrt(2)]]);
    }
}
module bolt_housing() {
    bt = 2.5;                                         // base plate thickness
    gh = bt + BD + 2;                                 // guide block height
    difference() {
        union() {
            translate([0, -BASE_W / 2, 0]) cube([H_LEN, BASE_W, bt]);
            for (x = [0, H_LEN - GUIDE_L]) translate([x, -(BD / 2 + 2.4 + CLR), 0]) cube([GUIDE_L, BD + 4.8 + 2 * CLR, gh]);
        }
        // the channel through both guides (the bolt rides on the base)
        translate([-1, 0, bt]) rotate([90, 0, 90]) linear_extrude(height = H_LEN + 2) channel_profile();
        // screw holes along both edges
        for (x = [GUIDE_L / 2, H_LEN - GUIDE_L / 2], s = [-1, 1]) translate([x, s * (BASE_W / 2 - CS_D / 2 - 1), 0]) cs_hole(bt);
    }
}
// The knob is a separate peg: a knob printed onto the bolt couldn't pass through the guides, so the
// bolt could never be slid in. Slide the bolt in, then press the peg into the hole between the guides.
PEG_D = max(3, KNOB_D * 0.55);                       // hole in the bolt; the peg's shaft is the same size (press fit)
KNOB_X = GUIDE_L + KNOB_D / 2 + CLR;                 // peg position from the bolt's back end
module bolt_rod() {
    difference() {
        rotate([90, 0, 90]) linear_extrude(height = BOLT_LEN) d_profile(BD);
        translate([KNOB_X, 0, 0.8]) cylinder(d = PEG_D + 0.1, h = BD, $fn = 24);
    }
}
// knob peg, printed knob-down: a chamfered knob with the press-fit shaft on top
module knob_peg() {
    kh = BD + 2;
    rotate_extrude($fn = 48) polygon([[0, 0], [KNOB_D / 2 - 0.6, 0], [KNOB_D / 2, 0.6], [KNOB_D / 2, kh], [0, kh]]);
    translate([0, 0, kh - eps]) cylinder(d = PEG_D, h = BD - FLAT - 1.2, $fn = 24);
}
module bolt_keeper() {
    bt = 2.5;
    kl = GUIDE_L;
    difference() {
        union() {
            translate([0, -BASE_W / 2, 0]) cube([kl, BASE_W, bt]);
            translate([0, -(BD / 2 + 2.4 + CLR), 0]) cube([kl, BD + 4.8 + 2 * CLR, bt + BD + 2]);
        }
        translate([-1, 0, bt]) rotate([90, 0, 90]) linear_extrude(height = kl + 2) channel_profile();
        for (s = [-1, 1]) translate([kl / 2, s * (BASE_W / 2 - CS_D / 2 - 1), 0]) cs_hole(bt);
    }
}

// ---------------------------------------------------------------------
// Turn button: printed top-down (the countersunk face on the bed), with the spacer boss on top
// ---------------------------------------------------------------------
BTN_T = 4;
module turn_button() {
    boss_d = CS_D + 4;
    difference() {
        union() {
            // rounded bar with a thumb dip at one end
            linear_extrude(height = BTN_T) hull() {
                translate([-button_length / 2 + button_width / 2, 0]) circle(d = button_width, $fn = 48);
                translate([button_length / 2 - button_width / 2, 0]) circle(d = button_width * 0.8, $fn = 48);
            }
            if (button_offset > 0) translate([0, 0, BTN_T - eps]) cylinder(d = boss_d, h = button_offset + eps, $fn = 48);
        }
        // pivot screw hole; the countersink opens on the face that's up in use (on the bed here)
        translate([0, 0, -1]) cylinder(d = HOLE + 2 * CLR, h = BTN_T + button_offset + 2, $fn = 24);
        translate([0, 0, -eps]) cylinder(d1 = CS_D + 2 * CLR, d2 = HOLE + 2 * CLR, h = CS_H + eps, $fn = 24);
        // shallow thumb dip on the long end
        translate([button_length / 2 - button_width * 0.6, 0, -button_width * 0.9 + 0.8]) sphere(r = button_width * 0.9, $fn = 48);
    }
}

// ---------------------------------------------------------------------
// Magnet holder: pockets open on top, with three small crush ribs each for a press fit
// ---------------------------------------------------------------------
MD = magnet_d + magnet_fit;
MT = magnet_t + 0.2;
MH_T = MT + 1.2;
PITCH = MD + 3;
module magnet_holder() {
    n = magnet_count;
    w = MD + 6;
    l = n * PITCH + 2 * (CS_D + 3);
    difference() {
        translate([-l / 2, -w / 2, 0]) cube([l, w, MH_T]);
        for (k = [0 : n - 1]) translate([-(n - 1) * PITCH / 2 + k * PITCH, 0, MH_T - MT]) cylinder(d = MD, h = MT + 1, $fn = 64);
        for (s = [-1, 1]) translate([s * (n * PITCH / 2 + CS_D / 2 + 1), 0, 0]) cs_hole(MH_T);
    }
    // crush ribs: they stand 0.2 mm into each pocket and squash as the magnet is pressed in
    for (k = [0 : n - 1]) for (a = [0 : 120 : 240])
        translate([-(n - 1) * PITCH / 2 + k * PITCH, 0, MH_T - MT]) rotate(a) translate([MD / 2 - 0.2, -0.4, 0]) cube([0.5, 0.8, MT]);
}

// ---------------------------------------------------------------------
// Friction bump catch: a springy arm with a round bump (on the door) + a strike with a ridge (on the frame)
// Printed on its side so the arm flexes along its layers
// ---------------------------------------------------------------------
BC_W = 10;
module bump_catch() {
    arm_t = 1.6; arm_l = 22; base_t = 3; bump_r = 1.6;
    difference() {
        linear_extrude(height = BC_W) union() {
            square([arm_l + 6, base_t]);                                    // base, screws into the door
            translate([0, base_t - eps]) square([4, 6]);                     // post the arm springs from
            translate([0, base_t + 6 - arm_t]) square([arm_l + 4, arm_t]);   // the arm, parallel to the base
            translate([arm_l + 2, base_t + 6]) circle(r = bump_r, $fn = 32); // the bump
        }
        translate([(arm_l + 6) * 0.55, base_t + eps, BC_W / 2]) rotate([90, 0, 0]) cs_hole(base_t + 2 * eps);
    }
}
module bump_strike() {
    pl = 20; pt = 2.5;
    difference() {
        union() {
            translate([-pl / 2, -BC_W / 2 - 3, 0]) cube([pl, BC_W + 6, pt]);
            // rounded ridge the bump rides over and settles behind
            translate([0, 0, pt - 0.6]) rotate([90, 0, 0]) cylinder(r = 1.4, h = BC_W + 6, center = true, $fn = 32);
        }
        for (s = [-1, 1]) translate([s * (pl / 2 - CS_D / 2 - 1), 0, 0]) cs_hole(pt);
    }
}

// ---------------------------------------------------------------------
// Output
// ---------------------------------------------------------------------
// Object names for the .3MF, left to right (one set only; more sets are numbered)
if (quantity == 1) {
    if (latch_type == "snap_fit" && snap_parts == "both") echo("[PARTS] Snap_Hook,Snap_Catch");
    if (latch_type == "barrel_bolt" && bolt_parts == "all") echo("[PARTS] Bolt_Housing,Bolt,Keeper,Knob_Peg");
    if (latch_type == "bump_catch") echo("[PARTS] Bump_Catch,Strike");
}
if (latch_type == "snap_fit") {
    pct = STRAIN * 100;
    echo(str("[SPEC] Snap-fit: ", L, " mm arm, ", T, " mm thick, ", arm_width, " mm wide, ", YD, " mm hook (", REL ? "releasable" : "permanent",
             ") | Bending strain ", fmt(pct), "% (PLA is happy up to about 2.5%, PETG 3.5%, nylon / TPU much more) | Hook prints on its side so the arm bends along its layers | Catch window ",
             fmt(T + YD + 2 * CLR + 0.4), " × ", fmt(arm_width + 2 * CLR), " mm in a ", catch_thickness, " mm plate"));
    if (pct > 3.5) echo(str("[SPEC] WARNING: ", fmt(pct), "% strain will likely crack PLA or PETG. Use a longer or thinner arm, or a shallower hook (e.g. ",
                            fmt(sqrt(1.5 * T * YD / 0.025)), " mm arm for PLA)."));
    else if (pct > 2.5) echo(str("[SPEC] WARNING: ", fmt(pct), "% strain is fine for PETG but may crack PLA after a few uses. A ", fmt(sqrt(1.5 * T * YD / 0.025)), " mm arm brings it to 2.5%."));
    for (i = [0 : quantity - 1]) translate([0, i * (max(TOP, arm_width + 18) + 6), 0]) {
        if (snap_parts != "catch") snap_hook_part();
        if (snap_parts != "hook") translate([snap_parts == "both" ? BASE_L + 6 + (T + YD + 2 * CLR + 0.4) / 2 + CS_D + 4 : 0, arm_width / 2 + 5, 0]) snap_catch();
    }
} else if (latch_type == "barrel_bolt") {
    echo(str("[SPEC] Barrel bolt: Ø", BD, " mm bolt, ", bolt_travel, " mm travel | Housing ", fmt(H_LEN), " × ", fmt(BASE_W), " mm, bolt ", fmt(BOLT_LEN), " mm long | Screw the housing to the door and the keeper to the frame (",
             screw_size, " mm countersunk screws), slide the bolt in from the end, then press the knob peg into the hole between the guides (a drop of glue if it's loose)"));
    for (i = [0 : quantity - 1]) translate([0, i * (BASE_W + BD + 16), 0]) {
        if (bolt_parts == "all" || bolt_parts == "housing") bolt_housing();
        if (bolt_parts == "all" || bolt_parts == "bolt") translate([0, bolt_parts == "all" ? BASE_W / 2 + BD / 2 + 5 : 0, 0]) {
            bolt_rod();
            translate([BOLT_LEN + KNOB_D / 2 + 5, 0, 0]) knob_peg();
        }
        if (bolt_parts == "all" || bolt_parts == "keeper") translate([bolt_parts == "all" ? H_LEN + 6 : 0, 0, 0]) bolt_keeper();
    }
} else if (latch_type == "turn_button") {
    echo(str("[SPEC] Turn button: ", button_length, " × ", button_width, " mm", button_offset > 0 ? str(", raised ", button_offset, " mm to clear the door edge") : "",
             " | Pivot on a #", screw_size, " / M", screw_size, " countersunk screw, snug enough to stay where you turn it | Prints upside down (countersunk face on the bed)"));
    for (i = [0 : quantity - 1]) translate([0, i * (button_width + 6), 0]) turn_button();
} else if (latch_type == "magnet_holder") {
    echo(str("[SPEC] Magnet holder: ", magnet_count, " × ", magnet_d, " × ", magnet_t, " mm magnet", magnet_count > 1 ? "s" : "", ", press fit with crush ribs",
             magnet_pair ? " | Pair: mount one on the door and one on the frame; check the magnets attract (flip one if they push apart) before pressing them in" : ""));
    copies = quantity * (magnet_pair ? 2 : 1);
    for (i = [0 : copies - 1]) translate([0, i * (MD + 12), 0]) magnet_holder();
} else {
    echo(str("[SPEC] Friction bump catch: springy arm with a bump (door) + strike with a ridge (frame) | Arm prints on its side so it flexes along its layers | ", screw_size, " mm countersunk screws"));
    for (i = [0 : quantity - 1]) translate([0, i * 30, 0]) {
        bump_catch();
        translate([45, BC_W / 2, 0]) bump_strike();
    }
}

// ---- shopping list
L_SCREWS = latch_type == "snap_fit" ? (snap_parts == "both" ? 3 : snap_parts == "hook" ? 1 : 2)
         : latch_type == "barrel_bolt" ? (bolt_parts == "all" ? 6 : bolt_parts == "housing" ? 4 : bolt_parts == "keeper" ? 2 : 0)
         : latch_type == "turn_button" ? 1
         : latch_type == "magnet_holder" ? 2 * (magnet_pair ? 2 : 1)
         : latch_type == "bump_catch" ? 3 : 0;
L_WOOD = screw_size == 2.5 ? "#2 / M2.5" : screw_size == 3 ? "#4 / M3" : screw_size == 3.5 ? "#6 / M3.5" : "#8 / M4";
if (L_SCREWS > 0)
    echo(str("[BOM] ", L_SCREWS * quantity, "|", L_WOOD, " × 1/2\" (12 mm) ", latch_type == "turn_button" ? "pan-head" : "countersunk", " screw|buy||", "|"));
if (latch_type == "magnet_holder")
    echo(str("[BOM] ", magnet_count * (magnet_pair ? 2 : 1) * quantity, "|", magnet_d, " × ", magnet_t, " mm neodymium disc magnet|buy|Search: ", magnet_d, "x", magnet_t, "mm neodymium disc magnets|", "|"));
