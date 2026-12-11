// @title Pivots, Ball Joints & Flexures
// @group Motion & Mechanisms
// Lockable ball joints (camera / light / phone arms), printed springs, living hinges and snap pivot pins.
include <BOSL2/std.scad>
include <BOSL2/threading.scad>

/* [1. What to Make] */
// Part Type [ball_joint:Lockable Ball Joint (Ball Stud + Socket + Clamp Nut), zigzag_spring:Zigzag Compression Spring (Prints Lying on Its Side), flat_spring:Flat Serpentine Spring (Prints Flat), living_hinge:Living Hinge — Thin Film (Two Panels), lattice_hinge:Lattice Flex Panel (Bends Like Kerfed Plywood), snap_pin:Snap Pivot Pin (Joins Two Parts Through Holes)]
part_type = "ball_joint";

// Material (for the stiffness and strain estimates) [pla:PLA, petg:PETG, abs:ABS / ASA, nylon:Nylon, tpu:TPU (95A), pp:Polypropylene]
material = "petg";

/* [2. Ball Joint] */
// Ball Diameter (mm) [16:16 mm (Small), 20:20 mm (Default), 25:25 mm (Camera / Light), 30:30 mm (Heavy)] @show_if(part_type=ball_joint)
ball_d = 20;

// Which Parts [all:Ball (2 Halves) + Socket + Clamp Nut, stud:Ball Halves Only, socket:Socket Only, nut:Clamp Nut Only] @show_if(part_type=ball_joint)
ball_parts = "all";

// Stem Length — Ball to Stud End (mm) [8:8 mm, 12:12 mm, 18:18 mm, 25:25 mm, 40:40 mm] @show_if(part_type=ball_joint)
stem_len = 12;

// How the Ball Is Split for Printing [equator:Across the Middle — Two Flat Hemispheres (Best Ball Surface; Steel Bolt Option), lengthwise:Lengthwise Like the Split Bolts — Strongest Printed Stem (Filament Pins + Glue)] @show_if(part_type=ball_joint)
ball_split = "equator";

// Stud End (Goes on Your Camera / Device) [captive_1420:Steel 1/4"-20 Bolt Through the Stem (Strongest — Recommended for Cameras), male_1420:Printed 1/4"-20 Screw (Light Loads Only), female_1420:Printed 1/4"-20 Threaded Hole, screw_boss:Tapped Hole for an M4 / #8 Screw] @show_if(part_type=ball_joint)
stud_end = "captive_1420";

// Socket Base (Goes on the Mount) [plate:Flat Base with 3 Screw Holes, female_1420:1/4"-20 Threaded Hole (Tripod Screw)] @show_if(part_type=ball_joint)
socket_base = "plate";
SB = socket_base == "female_1420" ? "female_1420" : "plate";   // (the 1/4"-20 stud base was removed: it printed on its tip)

// Ball Fit in the Socket (mm) [0.1:0.10 mm (Stiff), 0.2:0.20 mm (Default), 0.3:0.30 mm (Free)] @fit(free) @show_if(part_type=ball_joint)
ball_fit = 0.2;

// Clamp Nut Thread Fit (mm) [0.1:0.10 mm, 0.2:0.20 mm (Default), 0.3:0.30 mm] @fit(free) @show_if(part_type=ball_joint)
thread_fit = 0.2;

/* [3. Springs] */
// Number of Beams (Zigzag) / Turns (Flat) [3:3, 4:4, 5:5, 6:6, 8:8, 10:10, 12:12] @show_if(part_type=zigzag_spring|flat_spring)
spring_n = 6;

// Beam Length (mm) [15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm] @show_if(part_type=zigzag_spring|flat_spring)
beam_len = 25;

// Beam Thickness (mm) — Stiffness Goes With the Cube of This [0.8:0.8 mm, 1:1.0 mm, 1.2:1.2 mm, 1.6:1.6 mm, 2:2.0 mm, 2.4:2.4 mm] @show_if(part_type=zigzag_spring|flat_spring)
beam_t = 1.2;

// Gap Between Beams — Travel per Beam (mm) [1:1 mm, 1.5:1.5 mm, 2:2 mm, 3:3 mm, 4:4 mm] @show_if(part_type=zigzag_spring|flat_spring)
beam_gap = 2;

// Spring Width (mm) [5:5 mm, 8:8 mm, 10:10 mm, 15:15 mm, 20:20 mm] @show_if(part_type=zigzag_spring|flat_spring)
spring_w = 10;

// End Mounting Holes (mm, 0 = None) [0:None, 3.2:M3, 4.2:M4 / #8] @show_if(part_type=zigzag_spring|flat_spring)
spring_hole = 3.2;

/* [4. Living Hinges] */
// Panel Length — Each Side (mm) [20:20 mm, 30:30 mm, 40:40 mm, 60:60 mm, 80:80 mm] @show_if(part_type=living_hinge|lattice_hinge)
panel_len = 40;

// Width Along the Hinge (mm) [20:20 mm, 30:30 mm, 40:40 mm, 60:60 mm, 100:100 mm] @show_if(part_type=living_hinge|lattice_hinge)
panel_w = 40;

// Panel Thickness (mm) [1.6:1.6 mm, 2:2 mm, 3:3 mm, 4:4 mm] @show_if(part_type=living_hinge|lattice_hinge)
panel_t = 2;

// Hinge Film Thickness (mm) — 2 Layers at 0.2 = 0.4 [0.3:0.3 mm, 0.4:0.4 mm (Default), 0.5:0.5 mm, 0.6:0.6 mm] @show_if(part_type=living_hinge)
film_t = 0.4;

// Hinge Film Length (mm) [1:1 mm, 1.5:1.5 mm, 2:2 mm (Default), 3:3 mm, 4:4 mm] @show_if(part_type=living_hinge)
film_len = 2;

// Flex Zone Length (mm) — Longer Bends Further [15:15 mm, 20:20 mm, 30:30 mm, 40:40 mm, 60:60 mm] @show_if(part_type=lattice_hinge)
flex_len = 30;

// Slot Width / Beam Width in the Flex Zone (mm) [0.6:0.6 mm, 0.8:0.8 mm, 1.0:1.0 mm, 1.2:1.2 mm] @show_if(part_type=lattice_hinge)
lattice_slot = 0.8;

/* [5. Snap Pivot Pin] */
// Hole Diameter in Your Parts (mm) [4:4 mm, 5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm] @show_if(part_type=snap_pin)
pin_hole = 6;

// Total Thickness of the Parts It Joins (mm) [3:3 mm, 5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm] @show_if(part_type=snap_pin)
pin_grip = 8;

// Number of Pins [1:1, 2:2, 4:4, 6:6, 8:8] @show_if(part_type=snap_pin)
pin_qty = 2;

/* [Hidden] */
$fn = 64;
eps = 0.01;
E_MPA = material == "pla" ? 3500 : material == "petg" ? 2100 : material == "abs" ? 2200 : material == "nylon" ? 1600 : material == "tpu" ? 30 : 1300;
STRAIN_MAX = material == "pla" ? 0.02 : material == "petg" ? 0.03 : material == "abs" ? 0.03 : material == "nylon" ? 0.05 : material == "tpu" ? 0.3 : 0.08;
MAT_NAME = material == "pla" ? "PLA" : material == "petg" ? "PETG" : material == "abs" ? "ABS/ASA" : material == "nylon" ? "nylon" : material == "tpu" ? "TPU" : "polypropylene";
function r1(x) = round(x * 10) / 10;
function r2(x) = round(x * 100) / 100;

// =========================================================================== BALL JOINT
R      = ball_d / 2;
WALL   = 2.4;
TPITCH = ball_d >= 25 ? 2.5 : 2.0;
TD     = ball_d + 2 * WALL + 2 * 0.65 * TPITCH;    // clamp thread major diameter
TLEN   = max(8, R * 0.9);                          // thread length on the cup
// Top of the socket's base: the clamp nut's thread must start at least 1 mm above it
SOCKET_Z0 = 0;
BASE_TOP = SB == "plate" ? 4 : 0;
FLOOR  = max(SB == "female_1420" ? 10 : 3, BASE_TOP + 2 + TLEN - R);   // floor under the ball
ZC     = FLOOR + R;                                // ball center height in the socket
CUP_TOP = ZC - 1;                                  // cup ends just under the equator, so the ball drops in
RO     = 0.9 * R;                                  // clamp-nut opening: the ball can't pass, the stem can tilt
STEM_D = 0.5 * ball_d;
STEM_R = STEM_D / 2;
FIL    = 1.2;                                      // small fillet where the stem meets the ball (strength only)
NUT_OD = TD + 2 * 3;
LIP_Z  = ZC + sqrt(pow(R + ball_fit, 2) - RO * RO);   // top of the nut's spherical lip band
// Tilt: until the stem (plus its fillet) touches the nut's opening rim
RIM_D  = sqrt(RO * RO + pow(LIP_Z - ZC, 2));
TILT   = atan2(RO, LIP_Z - ZC) - asin(min(1, (STEM_R + FIL / 2) / RIM_D));
NUT_H  = (LIP_Z + 0.8 + 2.2) - (CUP_TOP - TLEN);       // total nut height (0.8 mm lip band + 2.2 mm top)
STUD_END_D = stud_end == "female_1420" ? 14 : stud_end == "screw_boss" ? 10 : 6.35;
// ---- split ball: the stud half (hemisphere + stem) and the cap half both print flat side down.
// A hex key in the middle lines them up: the head of the steel bolt, or a small printed hex key.
BOLT_AF = 11.11; BOLT_HH = 4.2;                    // 1/4"-20 hex bolt head (7/16" across flats)
BOLT_LENS = [[12.7, "1/2\""], [15.875, "5/8\""], [19.05, "3/4\""], [22.225, "7/8\""], [25.4, "1\""], [31.75, "1-1/4\""], [38.1, "1-1/2\""], [44.45, "1-3/4\""], [50.8, "2\""]];
PROTRUDE = 5;                                       // bolt sticks out this far (camera sockets are ~5.5 mm deep)
LENGTHWISE = ball_split == "lengthwise";
CAPTIVE = stud_end == "captive_1420" && !LENGTHWISE;
// With the steel bolt, the head sits centered across the split (half in each hemisphere, so it is also the
// alignment key) and the stem length is nudged to the nearest standard bolt length.
function stem_for(L) = L + BOLT_HH / 2 - PROTRUDE - R;
BOLT_COST = [for (b = BOLT_LENS) stem_for(b[0]) >= 4 ? abs(stem_for(b[0]) - stem_len) : 999];
BOLT = BOLT_LENS[[for (i = [0 : len(BOLT_COST) - 1]) if (BOLT_COST[i] == min(BOLT_COST)) i][0]];
STEM_L = CAPTIVE ? stem_for(BOLT[0]) : stem_len;
STEM_TOP = R + STEM_L;                              // stud half, print coordinates: flat face z = 0, stem end at STEM_TOP
HB = BOLT_HH / 2;                                   // head underside: half the head above the split
KEY_AF = 8; KEY_H = 6;                              // printed hex key when there's no bolt
module hex_pocket(af, h0, h1) { translate([0, 0, h0]) linear_extrude(h1 - h0) circle(d = af / cos(30), $fn = 6); }
module stud_half() {
    difference() {
        union() {
            intersection() { sphere(r = R, $fn = 96); translate([-R, -R, 0]) cube([2 * R, 2 * R, R + 1]); }   // hemisphere, flat side down
            fz0 = sqrt(max(0, R * R - pow(STEM_R + FIL, 2)));
            up(fz0) cyl(d = STEM_D, h = STEM_TOP - fz0, anchor = BOT);
            // small fillet where the stem meets the dome; it narrows upward, so it never overhangs
            fz = sqrt(max(0, R * R - pow(STEM_R + FIL, 2)));
            up(fz) cyl(r1 = STEM_R + FIL, r2 = STEM_R, h = FIL, anchor = BOT);
            if (stud_end == "male_1420") up(STEM_TOP - 0.5) male_1420(8.5);
            if (stud_end == "female_1420" || stud_end == "screw_boss") {
                up(STEM_TOP - 0.5) cyl(d1 = STEM_D, d2 = STUD_END_D, h = max(0.5, (STUD_END_D - STEM_D) / 2), anchor = BOT);
                up(STEM_TOP - 0.5 + max(0.5, (STUD_END_D - STEM_D) / 2) - 0.01) cyl(d = STUD_END_D, h = 8, chamfer2 = 0.6, anchor = BOT);
            }
        }
        if (CAPTIVE) {
            hex_pocket(BOLT_AF + 0.3, -1, HB + 0.2);                                     // head pocket (open at the flat face)
            down(1) cylinder(d = 6.35 + 0.4, h = STEM_TOP + 2, $fn = 32);              // shank through the stem
        } else hex_pocket(KEY_AF + 0.25, -1, KEY_H / 2 + 0.2);
        END_TOP = STEM_TOP - 0.5 + max(0.5, (STUD_END_D - STEM_D) / 2) + 8;
        if (stud_end == "female_1420") translate([0, 0, END_TOP - 8]) female_1420(8.01);
        if (stud_end == "screw_boss") translate([0, 0, END_TOP - 10]) cylinder(d = 3.4, h = 10.1, $fn = 24);
    }
}
module cap_half() {
    difference() {
        intersection() { sphere(r = R, $fn = 96); translate([-R, -R, 0]) cube([2 * R, 2 * R, R + 1]); }
        if (CAPTIVE) hex_pocket(BOLT_AF + 0.3, -1, BOLT_HH - HB + 0.2);
        else hex_pocket(KEY_AF + 0.25, -1, KEY_H / 2 + 0.2);
        // a 6.8 mm relief for the bolt's tip of thread / key is not needed; leave the far pole solid
    }
}
// ---- lengthwise split: the whole stud (ball + stem + end) cut in half along its axis, each half printed
// lying on the cut face, like the split bolts. Two 1.75 mm filament pins line the halves up.
PIN_ZS = [R * 0.35, R + STEM_L * 0.55];           // along the axis: one in the ball, one in the stem
module whole_stud() {
    difference() {
        union() {
            sphere(r = R, $fn = 96);
            fz0 = sqrt(max(0, R * R - pow(STEM_R + FIL, 2)));
            up(fz0) cyl(d = STEM_D, h = STEM_TOP - fz0, anchor = BOT, $fn = 64);
            up(fz0) cyl(r1 = STEM_R + FIL, r2 = STEM_R, h = FIL, anchor = BOT, $fn = 64);
            if (stud_end == "male_1420" || stud_end == "captive_1420") up(STEM_TOP - 0.5) male_1420(8.5);
            if (stud_end == "female_1420" || stud_end == "screw_boss") {
                up(STEM_TOP - 0.5) cyl(d1 = STEM_D, d2 = STUD_END_D, h = max(0.5, (STUD_END_D - STEM_D) / 2), anchor = BOT);
                up(STEM_TOP - 0.5 + max(0.5, (STUD_END_D - STEM_D) / 2) - 0.01) cyl(d = STUD_END_D, h = 8, chamfer2 = 0.6, anchor = BOT);
            }
        }
        END_TOP = STEM_TOP - 0.5 + max(0.5, (STUD_END_D - STEM_D) / 2) + 8;
        if (stud_end == "female_1420") translate([0, 0, END_TOP - 8]) female_1420(8.01);
        if (stud_end == "screw_boss") translate([0, 0, END_TOP - 10]) cylinder(d = 3.4, h = 10.1, $fn = 24);
        for (z = PIN_ZS) translate([0, 0, z]) rotate([90, 0, 0]) cylinder(d = 1.95, h = 9, center = true, $fn = 16);   // filament pin holes
    }
}
module lengthwise_half(side) {
    // side +1: the y >= 0 half; -1: the y <= 0 half. Both end up lying on the cut face, stem toward -X.
    rotate([0, 0, side > 0 ? -90 : 90]) rotate([side > 0 ? 90 : -90, 0, 0])      // cut face down, stem toward -X
        intersection() { whole_stud(); translate([-50, side > 0 ? 0 : -100, -50]) cube([100, 100, 200]); }
}
module hex_key() { cyl(d = KEY_AF / cos(30), h = KEY_H, chamfer = 0.4, $fn = 6, anchor = BOT); }

module thread_rod(d, l, pitch, internal = false) {
    $slop = thread_fit;
    threaded_rod(d = d, l = l, pitch = pitch, internal = internal, bevel = !internal, anchor = BOT, $fn = 64);
}
// 1/4"-20 helpers
module male_1420(l) { thread_rod(6.35, l, 1.27); }
module female_1420(l) { down(eps) thread_rod(6.35, l + eps, 1.27, internal = true); }


module socket() {
    base_h = SB == "plate" ? 4 : SB == "female_1420" ? 0 : 0;
    difference() {
        union() {
            if (SB == "plate") cyl(d = TD + 18, h = base_h, chamfer2 = 0.8, anchor = BOT);
            zb = SOCKET_Z0;
            up(zb) cyl(d = TD - 1.6, h = CUP_TOP - TLEN - zb + 0.5, anchor = BOT);        // plain body under the thread
            up(CUP_TOP - TLEN) thread_rod(TD, TLEN, TPITCH);
        }
        // spherical seat + relief at the bottom of the bowl
        up(ZC) sphere(r = R + ball_fit, $fn = 96);
        up(FLOOR - 1) cylinder(d = ball_d * 0.45, h = R);
        if (SB == "female_1420") female_1420(8);
        if (SB == "plate")
            for (a = [90, 210, 330]) rotate(a) translate([TD / 2 + 4.5, 0, -eps]) {
                cylinder(d = 3.9, h = base_h + 1, $fn = 20);
                up(base_h - 2) cylinder(d1 = 3.9, d2 = 7.6, h = 2 + 2 * eps, $fn = 24);
            }
    }
}
module clamp_nut() {
    // printed lip-down (upside down): the inside is a bowl, so it needs no supports
    z0 = CUP_TOP - TLEN;
    up(NUT_H) rotate([180, 0, 0]) translate([0, 0, -z0]) difference() {   // rotate, not mirror: a mirror turns the thread left-handed
        union() {
            up(z0) cyl(d = NUT_OD, h = NUT_H, chamfer = 0.8, anchor = BOT, $fn = 96);
            // grip ribs, with 45° tapered ends so neither end is a flat ledge in mid-air
            for (a = [0 : 30 : 330]) rotate(a) translate([NUT_OD / 2, 0, z0 + 0.4]) cyl(d = 2.4, h = NUT_H - 0.8, chamfer = 1.1, anchor = BOT, $fn = 16);
        }
        // thread, with 1.5 mm of extra travel so it can keep tightening; centered on the cup's thread so the
        // two are in step (BOSL2 phases a thread from the rod's center)
        up(z0 - 1.5) thread_rod(TD, TLEN + 3, TPITCH, internal = true);
        up(ZC) sphere(r = R + ball_fit, $fn = 96);
        cylinder(r = RO, h = 200);
        // flare the opening so the stem can tilt further
        up(LIP_Z + 0.8) cylinder(r1 = RO, r2 = RO + 4, h = 4.01);
    }
}

// =========================================================================== SPRINGS
ZZ_P = beam_t * 1.6;                  // post width
ZZ_PAD = max(2.4, beam_t * 2);       // end pads
ZZ_H = 2 * ZZ_PAD + spring_n * beam_t + (spring_n + 1) * beam_gap;
module pad_with_hole(L, t) {
    difference() {
        cube([L, spring_w, t]);
        // teardrop pointing +Y, which is up once the spring lies on its side, so the hole's top is a 45° slope
        if (spring_hole > 0) translate([L / 2, spring_w / 2, -1]) linear_extrude(t + 2)
            hull() { circle(d = spring_hole, $fn = 24); translate([0, spring_hole / 2 * sqrt(2)]) square(0.02, center = true); }
    }
}
module zigzag_spring() {
    // drawn standing (profile in XZ, spring_w deep in Y); the output lays it on its side, so every layer is
    // the same zigzag outline: no overhangs, and the beams bend along the printed lines
    pad_with_hole(beam_len, ZZ_PAD);
    for (i = [0 : spring_n]) {
        z = ZZ_PAD + i * (beam_t + beam_gap);
        x = (i % 2 == 0) ? beam_len - ZZ_P : 0;
        translate([x, 0, z - eps]) cube([ZZ_P, spring_w, beam_gap + 2 * eps]);                       // post
        if (i < spring_n) translate([0, 0, z + beam_gap]) cube([beam_len, spring_w, beam_t]);        // beam
    }
    translate([0, 0, ZZ_H - ZZ_PAD]) pad_with_hole(beam_len, ZZ_PAD);
}
FS_TAB = 8;
FS_B = 2 * spring_n;                                        // beams
function fs_x(i) = FS_TAB + beam_gap + i * (beam_t + beam_gap);   // left edge of beam i
FS_L = 2 * FS_TAB + beam_gap + FS_B * (beam_t + beam_gap);
module flat_spring() {
    // in-plane serpentine: beams across Y, joined alternately at the top and bottom; tabs at both ends
    t = beam_t; L = beam_len;
    difference() {
        union() {
            cube([FS_TAB, L, spring_w]);
            translate([FS_L - FS_TAB, 0, 0]) cube([FS_TAB, L, spring_w]);
            for (i = [0 : FS_B - 1]) translate([fs_x(i), 0, 0]) cube([t, L, spring_w]);
            translate([FS_TAB - eps, 0, 0]) cube([fs_x(0) + t - FS_TAB + eps, t, spring_w]);                       // tab → first beam
            for (i = [0 : FS_B - 2]) translate([fs_x(i), (i % 2 == 0) ? L - t : 0, 0]) cube([fs_x(i + 1) + t - fs_x(i), t, spring_w]);
            translate([fs_x(FS_B - 1), ((FS_B - 1) % 2 == 0) ? L - t : 0, 0]) cube([FS_L - FS_TAB - fs_x(FS_B - 1) + eps, t, spring_w]);   // last beam → tab
        }
        if (spring_hole > 0) for (x = [FS_TAB / 2, FS_L - FS_TAB / 2]) translate([x, L / 2, -1]) cylinder(d = spring_hole, h = spring_w + 2, $fn = 24);
    }
}
// Stiffness (cantilever beams in series): k ≈ E·w·t³ / (4·L³) per beam, divided by the number of beams
K_BEAM = E_MPA * spring_w * pow(beam_t, 3) / (4 * pow(beam_len, 3));     // N/mm
N_BEAMS = part_type == "zigzag_spring" ? spring_n : 2 * spring_n;
K_SPRING = K_BEAM / N_BEAMS;
TRAVEL = (part_type == "zigzag_spring" ? (spring_n + 1) : 2 * spring_n) * beam_gap * 0.8;
STRAIN = 1.5 * beam_t * beam_gap / pow(beam_len, 2);                    // per beam at full gap closure

// =========================================================================== LIVING HINGES
module living_hinge() {
    T = panel_t; ft = min(film_t, T - 0.4); fl = film_len;
    // two panels joined by a thin film along Y; the film sits on the bed (z = 0..ft)
    difference() {
        union() {
            cube([panel_len, panel_w, T]);
            translate([panel_len + fl, 0, 0]) cube([panel_len, panel_w, T]);
            translate([panel_len - eps, 0, 0]) cube([fl + 2 * eps, panel_w, ft]);
        }
        // round the inside corners where the panels meet the film (spreads the bend, lasts longer)
        for (x = [panel_len, panel_len + fl]) translate([x, -1, ft + min(1, T - ft) ]) rotate([-90, 0, 0]) cylinder(r = min(1, T - ft) - eps, h = panel_w + 2, $fn = 24);
    }
}
module lattice_hinge() {
    T = panel_t; s = lattice_slot; pitch = 2 * s;
    L = 2 * panel_len + flex_len;
    slot_l = min(14, panel_w * 0.35);
    bridge = 2.0;
    difference() {
        cube([L, panel_w, T]);
        for (i = [0 : floor(flex_len / pitch) - 1]) {
            x = panel_len + s / 2 + i * pitch;
            off = (i % 2 == 0) ? 0 : (slot_l + bridge) / 2;
            for (y = [-slot_l + off : slot_l + bridge : panel_w + slot_l])
                translate([x, y, -1]) cube([s, slot_l, T + 2]);
        }
    }
}

// =========================================================================== SNAP PIN
PIN_D = pin_hole - 0.25;
PIN_FLAT = 0.15;                                  // flats top and bottom (prints lying down, strong along its length)
HEAD_D = pin_hole + 4;
HEAD_T = max(1.6, pin_hole * 0.3);
BARB = min(0.8, pin_hole * 0.12);
LEAD = max(3, pin_hole * 0.6);
module flex_snap_pin() {
    shank = pin_grip + 0.3;
    total = HEAD_T + shank + 1.2 + LEAD;
    slot_len = LEAD + 1.2 + min(shank * 0.6, shank - 1);
    intersection() {
        difference() {
            rotate([0, 90, 0]) union() {
                cylinder(d = HEAD_D, h = HEAD_T);
                cylinder(d = PIN_D, h = HEAD_T + shank + eps);
                up(HEAD_T + shank) cylinder(d1 = PIN_D + 2 * BARB, d2 = PIN_D + 2 * BARB, h = 1.2);
                up(HEAD_T + shank + 1.2 - eps) cylinder(d1 = PIN_D + 2 * BARB, d2 = PIN_D * 0.7, h = LEAD);
            }
            // split the tip into two prongs (slot is vertical, so it prints cleanly)
            translate([total - slot_len, -PIN_D * 0.11, -HEAD_D]) cube([slot_len + 1, PIN_D * 0.22, 2 * HEAD_D]);
        }
        translate([-1, -HEAD_D, -PIN_D / 2 * (1 - 2 * PIN_FLAT)]) cube([total + 2, 2 * HEAD_D, PIN_D * (1 - 2 * PIN_FLAT)]);
    }
}

// =========================================================================== OUTPUT
if (part_type == "ball_joint") {
    gap = 6;
    sx = ball_parts == "all" ? -(NUT_OD / 2 + gap + ball_d / 2) : 0;
    nx = ball_parts == "all" ?  (NUT_OD / 2 + gap + TD / 2 + 9) : 0;
    if (ball_parts == "all" || ball_parts == "stud") {
        if (LENGTHWISE) {
            translate([sx, 0, 0]) lengthwise_half(1);
            translate([sx, -(ball_d + gap), 0]) lengthwise_half(-1);
        } else {
            translate([sx, 0, 0]) stud_half();
            translate([sx, -(ball_d + gap), 0]) cap_half();
            if (!CAPTIVE) translate([sx + ball_d / 2 + gap + KEY_AF / 2, -(ball_d + gap), 0]) hex_key();
        }
    }
    if (ball_parts == "all" || ball_parts == "socket") socket();
    if (ball_parts == "all" || ball_parts == "nut") translate([nx, 0, 0]) clamp_nut();
    if (ball_parts == "all") echo(LENGTHWISE ? "[PARTS] Stud_Half_A,Stud_Half_B,Socket,Clamp_Nut" : CAPTIVE ? "[PARTS] Ball_Stud_Half,Ball_Cap_Half,Socket,Clamp_Nut" : "[PARTS] Ball_Stud_Half,Ball_Cap_Half,Hex_Key,Socket,Clamp_Nut");
    echo(str("[SPEC] Ball joint Ø", ball_d, " mm ball  |  Tilts about ±", round(TILT), "° in every direction and turns 360°  |  Clamp nut ",
             r1(TD), " mm thread, ", TPITCH, " mm pitch  |  Assemble: stud through the nut, ball into the socket, screw the nut down, tighten by hand to lock"));
    if (stud_end == "female_1420" && STUD_END_D > 2 * RO - 1)
        echo("[SPEC] WARNING: The 1/4\"-20 boss on the stud won't fit through the clamp nut. Use a bigger ball (25 mm+) or the 1/4\"-20 screw end.");
    if (SB == "plate") echo("[BOM] 3|#6 / M3.5 countersunk screw (socket base)|buy|||");
    if (stud_end == "screw_boss") echo("[BOM] 1|M4 / #8 screw into the stud (self-tapping)|buy|||");
    if (CAPTIVE) echo(str("[BOM] 1|1/4\"-20 × ", BOLT[1], " hex-head bolt (steel)|buy|Head goes in the ball, ", PROTRUDE, " mm sticks out of the stem for the camera|", "|"));
    if (CAPTIVE) echo(str("[SPEC] Ball: two halves, both print flat side down. Drop a 1/4\"-20 × ", BOLT[1], " hex bolt into the stud half (thread up through the stem), slide the clamp nut over the stem, press the cap half on, drop the ball into the socket and screw the nut down. ", PROTRUDE, " mm of bolt sticks out for the camera."));
    if (!CAPTIVE && !LENGTHWISE) echo("[SPEC] Ball: two halves, both print flat side down, lined up by the printed hex key (a drop of CA glue makes assembly easier).");
    if (LENGTHWISE) echo(str("[SPEC] Stud split lengthwise like the split bolts: both halves print lying on the cut face, so the layers run along the stem (about twice as strong in bending). Push two 8 mm pieces of 1.75 mm filament into the pin holes, glue the halves with CA, slide the clamp nut over the stem: the socket and the nut's lip squeeze the ball halves together.",
                             stud_end == "captive_1420" ? " (The steel-bolt end only works with the middle split, so this uses a printed 1/4\"-20 screw, which is strong printed this way.)" : ""));
    if (LENGTHWISE) echo("[BOM] 2|8 mm piece of 1.75 mm filament (alignment pins)|included|From your spool||");
    if (LENGTHWISE) echo("[BOM] 1|CA glue (super glue)|buy|A drop on the cut faces||");
    if (CAPTIVE && abs(STEM_L - stem_len) > 0.05) echo(str("[SPEC] Stem set to ", round(STEM_L * 10) / 10, " mm (instead of ", stem_len, ") so a standard ", BOLT[1], " bolt sticks out exactly ", PROTRUDE, " mm."));
    if (stud_end == "male_1420" && !LENGTHWISE) echo("[SPEC] WARNING: A printed 1/4\"-20 screw is the weak point (its layers run across it): fine for a phone or light, but use the steel bolt end for a camera.");
    if (CAPTIVE && ball_d < 20) echo("[SPEC] WARNING: A 1/4\"-20 bolt head barely fits a 16 mm ball. Use a 20 mm ball or bigger with the steel bolt.");
} else if (part_type == "zigzag_spring") {
    rotate([90, 0, 0]) zigzag_spring();       // lying on its side: the zigzag is the outline of every layer
    echo(str("[SPEC] Zigzag spring ", beam_len, " × ", r1(ZZ_H), " mm, ", spring_w, " mm thick, ", spring_n, " beams  |  ≈ ", r2(K_SPRING), " N/mm (", MAT_NAME, ")  |  Travel ≈ ", r1(TRAVEL),
             " mm, ≈ ", r1(K_SPRING * TRAVEL), " N at full travel  |  Prints lying on its side: every layer is the same zigzag, no supports"));
} else if (part_type == "flat_spring") {
    flat_spring();
    echo(str("[SPEC] Flat serpentine spring ", r1(FS_L), " × ", beam_len, " × ", spring_w, " mm, ", spring_n, " turns  |  ≈ ", r2(K_SPRING), " N/mm along its length (", MAT_NAME, ")  |  Travel ≈ ±", r1(TRAVEL / 2), " mm"));
} else if (part_type == "living_hinge") {
    living_hinge();
    echo(str("[SPEC] Living hinge: two ", panel_len, " × ", panel_w, " mm panels joined by a ", min(film_t, panel_t - 0.4), " mm film  |  Print the film flat on the bed, 100% infill, lines across the hinge  |  ",
             material == "pp" || material == "petg" || material == "nylon" ? "Flex it a few times right after printing, while it's still warm" : "PLA hinges crack after a few bends; use PETG, nylon or polypropylene"));
    if (material == "pla" || material == "abs") echo("[SPEC] WARNING: Thin-film hinges in PLA or ABS break after a few bends. Use PETG, nylon or polypropylene, or the lattice flex panel.");
} else if (part_type == "lattice_hinge") {
    lattice_hinge();
    echo(str("[SPEC] Lattice flex panel ", 2 * panel_len + flex_len, " × ", panel_w, " × ", panel_t, " mm with a ", flex_len, " mm flex zone  |  Bends about ", round(min(180, flex_len / (panel_t * 0.35) * 10)), "° in PETG; less in PLA"));
} else if (part_type == "snap_pin") {
    for (i = [0 : pin_qty - 1]) translate([0, i * (HEAD_D + 3), 0]) flex_snap_pin();
    echo(str("[SPEC] Snap pivot pin for Ø", pin_hole, " mm holes through ", pin_grip, " mm of parts  |  Push in until the barbs click; the parts can still turn on it  |  Drill or print the holes Ø", pin_hole, " mm"));
}
if ((part_type == "zigzag_spring" || part_type == "flat_spring") && STRAIN > STRAIN_MAX)
    echo(str("[SPEC] WARNING: At full travel the beams bend to ", round(STRAIN * 1000) / 10, "% strain, more than ", MAT_NAME, " takes (", STRAIN_MAX * 100, "%). Use thinner or longer beams, smaller gaps, or a tougher material."));
if ((part_type == "zigzag_spring" || part_type == "flat_spring") && spring_hole > 0)
    echo(str("[BOM] 2|", spring_hole < 4 ? "M3" : "M4 / #8", " screw for the end tabs|buy|||"));
