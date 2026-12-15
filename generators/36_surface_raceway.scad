// @title Surface Raceway & Fittings
// @group Electrical, Cable & Enclosures
// Surface raceway (base + snap-on lid) and the fittings to go with it: flat 90° elbows, inside and outside
// corners, tees, crosses, joint covers, end caps, a single-gang device box and straps. Every fitting uses the
// same profile as the raceway in Cable Management, so parts from either one fit together. Fitting covers
// slip over the raceway (lid on) and click under the edge of the lid; the raceway just butts up to them.
// Everything prints without supports.
include <BOSL2/std.scad>

/* [1. What to Make] */
// Part [straight:Straight Section (Base + Lid), flat_elbow:Flat Elbow — 90° or Any Angle (Turns Along the Wall), inside_elbow:Inside Corner 90° (Into a Corner / Wall to Ceiling), outside_elbow:Outside Corner 90° (Around a Corner), tee:Tee — 90° or Angled Wye (Branch Off), cross:Cross — 4-Way, Any Crossing Angle, coupling:Joint Cover (Hides a Seam), end_cap:End Cap, device_box:Device Box (Single Gang), strap:Strap / Clamp (Holds Raceway to the Wall)]
item = "flat_elbow";

/* [2. Raceway Size] */
// Inside Width (mm) [10:10 mm (3/8"), 16:16 mm (5/8" — Default), 22:22 mm (7/8"), 30:30 mm (1-3/16"), 40:40 mm (1-9/16")]
race_w = 16;

// Inside Height (mm) [8:8 mm (5/16"), 10:10 mm (3/8" — Default), 12:12 mm (1/2"), 16:16 mm (5/8"), 20:20 mm (13/16")]
race_h = 10;

// Section Length (mm) [100:100 mm (4"), 150:150 mm (6"), 200:200 mm (8" — Default), 250:250 mm (10"), 300:300 mm (12")] @show_if(item=straight)
race_len = 200;

/* [3. Angles] */
// Turn — How Much the Run Changes Direction (°) [15:15°, 22.5:22.5°, 30:30°, 45:45°, 60:60°, 90:90° (Default), 120:120° (Sharp)] @show_if(item=flat_elbow)
turn_angle = 90;

// Branch Angle — Between the Branch and the Run (°) [30:30°, 45:45° (Wye), 60:60°, 90:90° (Default)] @show_if(item=tee)
branch_angle = 90;

// Crossing Angle — Between the Two Runs (°) [30:30°, 45:45°, 60:60°, 90:90° (Default)] @show_if(item=cross)
cross_angle = 90;

/* [4. Fitting Covers] */
// How Far the Cover Slides Over the Raceway (mm) [10:10 mm (3/8"), 15:15 mm (5/8" — Default), 20:20 mm (13/16"), 25:25 mm (1")] @show_if(item=flat_elbow|inside_elbow|outside_elbow|tee|cross|coupling|end_cap)
overlap = 15;

// Cable Exit [none:None — Closed End, end:Notch in the End (Cable Goes Into the Wall), top:Round Hole in the Cover (Cable Comes Out the Front)] @show_if(item=end_cap)
end_exit = "none";

// Cable Exit Size (mm) [6:6 mm (1/4"), 8:8 mm (5/16"), 10:10 mm (3/8" — Default), 13:13 mm (1/2"), 16:16 mm (5/8")] @show_if(item=end_cap, end_exit=end|top)
exit_d = 10;

/* [5. Device Box] */
// Box Depth — Off the Wall (mm) [32:32 mm (1-1/4"), 38:38 mm (1-1/2" — Default), 45:45 mm (1-3/4"), 54:54 mm (2-1/8")] @show_if(item=device_box)
box_depth = 38;

// Raceway Entries [bottom:Bottom, top:Top, bottom_top:Bottom + Top, left:Left, right:Right, left_right:Left + Right, all:All Four Sides, none:None] @show_if(item=device_box)
box_entries = "bottom";

/* [6. Strap] */
// Strap Width — Along the Raceway (mm) [8:8 mm, 12:12 mm (Default), 16:16 mm, 20:20 mm] @show_if(item=strap)
strap_w = 12;

/* [7. Mounting] */
// How It Mounts [screws:Screws, adhesive:Adhesive Strip / Pad (No Holes)] @show_if(item=straight|flat_elbow|tee|cross)
mount = "screws";

// Screw Size [3.5:#6 / M3.5, 4:#8 / M4 (Default), 5:#10 / M5] @show_if(item=straight|flat_elbow|tee|cross|device_box|strap)
screw_d = 4;

/* [Hidden] */
$fn = 48;
eps = 0.01;
SD = screw_d;
WOOD = SD == 3.5 ? "#6 (M3.5)" : SD == 4 ? "#8 (M4)" : "#10 (M5)";
ADH = mount == "adhesive" && (item == "straight" || item == "flat_elbow" || item == "tee" || item == "cross");
function r1(x) = round(x * 10) / 10;
function to_in(mm) = str(round(mm / 25.4 * 100) / 100, "\"");

// ------------------------------------------------------------------ raceway profile (identical to 31_cable_management)
RW = 1.6; RF = 1.8; RL = 1.6;           // wall, floor, lid thickness
RO = race_w / 2 + RW;                   // outside half-width of the base
RT = RF + race_h;                       // top of the base walls
RRG = 0.45;                             // ridge height
LEG = 6;                                // lid leg length
RC = 0.15;                              // clearance
module ridge(o, t) { polygon([[o - eps, t - 2.6], [o + RRG, t - 2.6 + RRG], [o + RRG, t - 1.6], [o - eps, t - 1.6 + RRG]]); }   // 45° faces
module race_base_2d() {
    difference() {
        union() { translate([-RO, 0]) square([2 * RO, RT]); for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) ridge(RO, RT); }
        translate([-race_w / 2, RF]) square([race_w, race_h + 1]);
    }
}
LO = RO + RC;                           // inside face of the lid legs
LT_ = 1.3 + RRG + RC;                   // lid leg thickness
module race_lid_2d_use() {
    difference() {
        union() {
            translate([-LO - LT_, RT]) square([2 * (LO + LT_), RL]);
            for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) translate([LO, RT - LEG]) square([LT_, LEG + eps]);
        }
        for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) offset(delta = RC) ridge(RO, RT);
        for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) polygon([[LO - eps, RT - LEG - eps], [LO + 0.7, RT - LEG - eps], [LO - eps, RT - LEG + 0.7]]);   // lead-in
    }
}
WL = 2 * (LO + LT_);                    // assembled raceway: outside width (lid legs) ...
HL = RT + RL;                           // ... and height off the wall
LEGB = RT - LEG;                        // height of the lid legs' bottom edge (the covers click under it)

// ------------------------------------------------------------------ straight section
RACE_ZS = [for (z = [25 : 100 : race_len - 20]) z];
module countersunk(p) {
    translate([p[0], p[1], -1]) cylinder(d = SD + 0.4, h = RF + 2, $fn = 24);
    translate([p[0], p[1], RF - SD * 0.5 - 0.3]) cylinder(d1 = SD + 0.4, d2 = 2 * SD + 0.6, h = SD * 0.5 + 0.3 + eps, $fn = 32);
    echo(str("[ACCESS] ", p[0], ",", p[1], ",", RF, ",0,0,1"));
}
module straight() {
    difference() {
        rotate([90, 0, 0]) translate([0, 0, -race_len]) linear_extrude(race_len) race_base_2d();
        if (!ADH) for (y = RACE_ZS) countersunk([0, y]);
    }
    // lid prints top-down beside the base
    translate([WL + 2 * RO + 6, 0, HL])
        mirror([0, 0, 1]) rotate([90, 0, 0]) translate([0, 0, -race_len]) linear_extrude(race_len) race_lid_2d_use();
}

// ------------------------------------------------------------------ fitting covers: a hood over the raceway ends
HC = 0.35;                              // clearance around the assembled raceway
HT = 1.8;                               // hood wall
WI = WL + 2 * HC;  WO = WI + 2 * HT;    // hood inside / outside width
HI = HL + HC;      HO = HI + HT;        // hood inside / outside height
BD = HC + 0.5;                          // click bump depth (0.5 mm interference over the lid legs)
EXIT = min(exit_d, WI - 4);
TURN = min(max(turn_angle, 5), 135);      // elbow: how much the run turns (90 = square corner)
BRANCH = min(max(branch_angle, 20), 90);  // tee: branch to run (leans toward the first arm below 90°)
XANG = min(max(cross_angle, 20), 90);     // cross: angle between the two runs
ARMS = item == "flat_elbow" ? [0, 180 - TURN] : item == "tee" ? [0, BRANCH, 180] : item == "cross" ? [0, XANG, 180, 180 + XANG] :
       item == "coupling" ? [0, 180] : [0];
GAP = item == "flat_elbow" ? 180 - TURN : item == "tee" ? BRANCH : item == "cross" ? XANG : 180;   // the tightest angle between two arms
// where the raceway stops, measured from the fitting's centre: far enough out that neighbouring raceway ends clear each other
C0 = item == "coupling" ? 1 : item == "end_cap" ? (end_exit == "top" ? EXIT + 3 : 2) :
     max(WI / 2 + 3, (WI / 2) / tan(GAP / 2) + 2);
ALEN = C0 + overlap;                    // cover arm length from the centre
FLAT_BASE = item == "flat_elbow" || item == "tee" || item == "cross";

module plan_2d(w, ext) {                // round centre + an arm per direction
    circle(d = w);
    for (a = ARMS) rotate(a) translate([0, -w / 2]) square([ALEN + ext, w]);
}
// a 45°-faced bump on the inside of a cover wall, running along +y from 0 to len, at height LEGB
module bump(len) {
    rotate([-90, 0, 0]) linear_extrude(len)
        polygon([[WI / 2 + eps, -(LEGB - 2 * BD)], [WI / 2 - BD, -(LEGB - BD)], [WI / 2 + eps, -LEGB]]);
}
module bump_pair(len) { for (s = [0, 1]) mirror([s, 0, 0]) bump(len); }

module flat_cover() {
    difference() {
        linear_extrude(HO) plan_2d(WO, 0);
        translate([0, 0, -eps]) linear_extrude(HI + eps) plan_2d(WI, 1);
        if (item == "end_cap" && end_exit == "top")
            translate([(C0 - WI / 2) / 2, 0, HI - 1]) cylinder(d = EXIT, h = HT + 2);
        if (item == "end_cap" && end_exit == "end")
            translate([-WO / 2 - 1, 0, 0]) rotate([0, 90, 0]) linear_extrude(HT + 2)
                hull() { translate([1, -EXIT / 2]) square([eps, EXIT]); translate([-(EXIT / 2 + RF), 0]) circle(d = EXIT); }
    }
    for (a = ARMS) rotate(a - 90) translate([0, C0 + 1, 0]) bump_pair(overlap - 1.5);
}

// the base under a flat turn: the raceway base profile (no ridges) along each arm, screwed down in the middle
module flat_base() {
    difference() {
        linear_extrude(RT) { circle(d = 2 * RO); for (a = ARMS) rotate(a) translate([0, -RO]) square([C0 - 0.3, 2 * RO]); }
        translate([0, 0, RF]) linear_extrude(RT) { circle(d = race_w); for (a = ARMS) rotate(a) translate([0, -race_w / 2]) square([C0 + 1, race_w]); }
        if (!ADH) countersunk([0, 0]);
    }
}

// ------------------------------------------------------------------ inside / outside corner covers
// Drawn in a side view: u runs along wall A, v along wall B, x across the raceway. The covers have no
// floor; the raceway stops short of an inside corner, or at the edge of an outside corner.
INSIDE = item == "inside_elbow";
CE = INSIDE ? HI + 2 : 0;               // raceway stops this far from the other wall (inside corners)
CK = CE + overlap + HO;                 // inside corner: arm ends are cut square to the bed (u + v = CK)
CHI = HI * 0.5;                         // outside corner: inner and ...
CHO = CHI + 2 * HT - sqrt(2) * HT;      // ... outer chamfer, so the cover stands on a flat
module below_diag(c) { polygon([[-1000, -1000], [c + 1000, -1000], [-1000, c + 1000]]); }   // u + v <= c
module corner_side_2d(h, grow) {
    if (INSIDE) intersection() {
        union() { translate([-grow, -grow]) square([CK + 2 * grow, h + grow]); translate([-grow, -grow]) square([h + grow, CK + 2 * grow]); }
        below_diag(CK + (grow > 0 ? 1 : 0));
    } else intersection() {
        union() {
            translate([-overlap - grow, -grow]) square([overlap + grow + h, h + grow]);
            translate([-grow, -overlap - grow]) square([h + grow, overlap + grow + h]);
        }
        below_diag(grow > 0 ? 2 * HI - CHI : 2 * HO - CHO);
    }
}
// side view (u, v) -> 3D: u = y, v = z, x across
module side_extrude(w) { rotate([90, 0, 90]) linear_extrude(w, center = true) children(); }
module corner_cover() {
    difference() {
        side_extrude(WO) corner_side_2d(HO, 0);
        side_extrude(WI) corner_side_2d(HI, 1);
    }
    // click bumps along each arm where it sits over the raceway
    if (INSIDE) {
        translate([0, CE + 1, 0]) bump_pair(CK - HO - CE - 2);                          // arm A, along y
        translate([0, 0, CE + 1]) bump_z(CK - HO - CE - 2);                              // arm B, along z
    } else {
        translate([0, -overlap + 0.5, 0]) bump_pair(overlap - 1.5);
        translate([0, 0, -overlap + 0.5]) bump_z(overlap - 1.5);
    }
}
// the same bump for arm B: lies along z, sticks out at height LEGB in y
module bump_z(len) {
    for (s = [0, 1]) mirror([s, 0, 0]) linear_extrude(len)
        polygon([[WI / 2 + eps, LEGB - 2 * BD], [WI / 2 - BD, LEGB - BD], [WI / 2 + eps, LEGB]]);
}
// stand it on its arm ends (inside) or its chamfer (outside), open side up
CORNER_LIFT = (INSIDE ? CK : 2 * HO - CHO) / sqrt(2);
module corner_print() { translate([0, 0, CORNER_LIFT]) rotate([225, 0, 0]) corner_cover(); }

// ------------------------------------------------------------------ single-gang device box
// Sized so a standard 2.75" × 4.5" wallplate covers the opening; 6-32 device screws 3-9/32" (83.3 mm) apart.
BX_O = [76, 120];                       // outside, across × tall
BXW = 5;                                // wall
BXB = 3;                                // back
BX_I = [BX_O[0] - 2 * BXW, BX_O[1] - 2 * BXW];
DEV_PITCH = 83.34;                      // 3.281"
PILOT = 2.85;                           // 6-32 self-tapping pilot
ENTRY_W = WL + 0.6;  ENTRY_H = HL + 0.4;
E_SIDES = box_entries == "bottom" ? ["bottom"] : box_entries == "top" ? ["top"] : box_entries == "bottom_top" ? ["bottom", "top"] :
          box_entries == "left" ? ["left"] : box_entries == "right" ? ["right"] : box_entries == "left_right" ? ["left", "right"] :
          box_entries == "all" ? ["bottom", "top", "left", "right"] : [];
BOX_SCREWS = [[0, -22], [0, 22]];
module entry_2d() {                     // the raceway's outline with a 45° gable roof, so the opening prints without supports
    translate([-ENTRY_W / 2, -1]) square([ENTRY_W, ENTRY_H + 1]);
    translate([0, ENTRY_H]) polygon([[-ENTRY_W / 2, -eps], [ENTRY_W / 2, -eps], [0, ENTRY_W / 2]]);
}
module device_box() {
    difference() {
        translate([-BX_O[0] / 2, -BX_O[1] / 2, 0]) cube([BX_O[0], BX_O[1], box_depth]);
        translate([-BX_I[0] / 2, -BX_I[1] / 2, BXB]) cube([BX_I[0], BX_I[1], box_depth]);
        for (sd = E_SIDES) {
            ang = sd == "bottom" ? 0 : sd == "top" ? 180 : sd == "right" ? 90 : 270;
            reach = (sd == "bottom" || sd == "top") ? BX_O[1] / 2 : BX_O[0] / 2;
            rotate(ang) translate([0, -reach - 1, 0]) rotate([-90, 0, 0]) mirror([0, 1, 0]) linear_extrude(BXW + 1 + eps) entry_2d();
        }
        for (p = BOX_SCREWS) {
            translate([p[0], p[1], -1]) cylinder(d = SD + 0.4, h = BXB + 2, $fn = 24);
            translate([p[0], p[1], BXB - SD * 0.5 - 0.3]) cylinder(d1 = SD + 0.4, d2 = 2 * SD + 0.6, h = SD * 0.5 + 0.3 + eps, $fn = 32);
        }
    }
    // device screw bosses, flush with the front (free-standing, so wires from an end entry pass either side)
    for (s = [-1, 1]) difference() {
        translate([0, s * DEV_PITCH / 2, 0]) cylinder(d = 8, h = box_depth);
        translate([0, s * DEV_PITCH / 2, box_depth - 16]) cylinder(d = PILOT, h = 17, $fn = 20);
    }
    for (p = BOX_SCREWS) echo(str("[ACCESS] ", p[0], ",", p[1], ",", BXB, ",0,0,1"));
}

// ------------------------------------------------------------------ strap: a saddle over the raceway (lid on)
ST = 2.4;                               // strap thickness
SFL = SD + 7;                           // flange length each side
SFT = 3;                                // flange thickness
SX = WI / 2 + ST;                       // outside half-width of the saddle
module strap_2d() {
    difference() {
        union() {
            translate([-SX, 0]) square([2 * SX, HI + ST]);
            translate([-SX - SFL, 0]) square([2 * (SX + SFL), SFT]);
        }
        translate([-WI / 2, -1]) square([WI, HI + 1]);
    }
}
// prints standing on its outline (no overhangs); the screw holes are teardrops
module race_strap() {
    difference() {
        linear_extrude(strap_w) strap_2d();
        for (s = [-1, 1]) translate([s * (SX + SFL / 2), SFT / 2, strap_w / 2]) teardrop(d = SD + 0.4, l = SFT + 2, ang = 45);
    }
}

// ------------------------------------------------------------------ output
// print layout: base on the left, cover (upside down) on the right, 6 mm apart whatever the arm angles
COVER_MINX = min([for (a = ARMS) ALEN * cos(a)]) - WO / 2;
BASE_MAXX = max(0, max([for (a = ARMS) C0 * cos(a)])) + RO;
if (item == "straight") straight();
else if (FLAT_BASE) {
    translate([-(BASE_MAXX + 3), 0, 0]) flat_base();
    translate([3 - min(COVER_MINX, -WO / 2), 0, HO]) mirror([0, 0, 1]) flat_cover();
}
else if (item == "coupling" || item == "end_cap") translate([0, 0, HO]) mirror([0, 0, 1]) flat_cover();
else if (item == "inside_elbow" || item == "outside_elbow") corner_print();
else if (item == "device_box") device_box();
else if (item == "strap") race_strap();

// ------------------------------------------------------------------ spec, warnings, shopping list
NAMES = item == "straight" ? "Base,Lid" : FLAT_BASE ? "Base,Cover" : (item == "device_box") ? "Box" : item == "strap" ? "Strap" : "Cover";
echo(str("[PARTS] ", NAMES));
SIZE = str(race_w, " × ", race_h, " mm raceway (", to_in(race_w), " × ", to_in(race_h), " inside, ", r1(WL), " × ", r1(HL), " mm outside with the lid on)");
if (item == "straight")
    echo(str("[SPEC] Straight section, ", race_len, " mm (", to_in(race_len), "), ", SIZE, "  |  Base prints open side up, lid prints top-down; the lid snaps over the wall ridges"));
if (FLAT_BASE)
    echo(str("[SPEC] ", item == "flat_elbow" ? str("Flat ", TURN, "° elbow") : item == "tee" ? (BRANCH == 90 ? "Tee" : str(BRANCH, "° wye (angled tee)")) : str("Cross at ", XANG, "°"), " for ", SIZE,
             "  |  Cut the raceway ", r1(C0), " mm (", to_in(C0), ") from the centre of the turn; screw the base down, lay the wires, then press the cover on until it clicks under the lids  |  The cover prints top-down"));
if (item == "coupling")
    echo(str("[SPEC] Joint cover for ", SIZE, "  |  Butt the two raceway ends together and press it over the seam; ", 2 * ALEN, " mm (", to_in(2 * ALEN), ") long  |  Prints top-down"));
if (item == "end_cap")
    echo(str("[SPEC] End cap for ", SIZE, end_exit == "top" ? str(", with a ", EXIT, " mm hole in the front for the cable") : end_exit == "end" ? str(", with a ", EXIT, " mm notch for a cable into the wall") : "",
             "  |  Stop the raceway ", r1(C0 + WI / 2), " mm (", to_in(C0 + WI / 2), ") short of where the cap should end  |  Prints top-down"));
if (INSIDE)
    echo(str("[SPEC] Inside corner for ", SIZE, "  |  Stop each raceway ", r1(CE), " mm (", to_in(CE), ") from the other wall (or ceiling), then press the cover on  |  Prints standing on its two arm ends, open side up: use a brim"));
if (item == "outside_elbow")
    echo(str("[SPEC] Outside corner for ", SIZE, "  |  Run each raceway right up to the corner, then press the cover on  |  Prints standing on its chamfered corner, open side up: use a brim"));
if (item == "device_box") {
    VOL = (BX_I[0] * BX_I[1] * (box_depth - BXB) - 2 * PI * 16 * (box_depth - BXB)) / 16387.064;
    echo(str("[SPEC] Single-gang surface box ", BX_O[0], " × ", BX_O[1], " × ", box_depth, " mm (", to_in(BX_O[0]), " × ", to_in(BX_O[1]), " × ", to_in(box_depth),
             "), about ", round(VOL * 10) / 10, " in³  |  Takes a standard 2-3/4\" × 4-1/2\" wallplate; device screws 6-32 into the bosses  |  ",
             len(E_SIDES) == 0 ? "No raceway entries" : str("Raceway enters at the ", box_entries == "all" ? "four sides" : box_entries == "bottom_top" ? "bottom and top" : box_entries == "left_right" ? "left and right" : box_entries),
             "  |  Prints back-down, no supports"));
    echo(str("[SPEC] WARNING: A printed box isn't a listed box (NEC 110.3(B), 314). Use it for low-voltage work (data, coax, speaker, doorbell) unless your inspector accepts it for line voltage. Box fill: about ", floor(VOL / 2.0), " × 14 AWG or ", floor(VOL / 2.25), " × 12 AWG conductor volumes, and a device counts as two."));
    if (WL + 0.6 > BX_I[0] - 4 && (box_entries == "left" || box_entries == "right" || box_entries == "left_right" || box_entries == "all"))
        echo("[SPEC] WARNING: This raceway is nearly as wide as the box; use a smaller raceway for side entries.");
    if (ENTRY_H + ENTRY_W / 2 > box_depth - 2)
        echo("[SPEC] WARNING: The raceway entry is taller than the box is deep; pick a deeper box.");
}
if (item == "strap")
    echo(str("[SPEC] Strap for ", SIZE, ", ", strap_w, " mm wide  |  Fits over the raceway with the lid on  |  Prints standing on its edge, no supports"));
if (item == "end_cap" && exit_d > EXIT) echo(str("[SPEC] WARNING: The cable exit was made ", EXIT, " mm to fit this raceway."));

NSCREWS = ADH ? 0 : item == "straight" ? len(RACE_ZS) : FLAT_BASE ? 1 : item == "device_box" ? len(BOX_SCREWS) : item == "strap" ? 2 : 0;
if (NSCREWS > 0) echo(str("[BOM] ", NSCREWS, "|", WOOD, " × 3/4\" (19 mm) ", item == "strap" ? "pan-head" : "countersunk", " wood screw|buy|Use wall anchors in drywall||"));
if (ADH) echo("[BOM] 1|Double-sided foam tape / adhesive pad|buy|Clean the surface with alcohol first||");
if (item == "device_box") echo("[BOM] 1|Single-gang wallplate (2-3/4\" × 4-1/2\")|buy|Standard size, to suit the device||");
