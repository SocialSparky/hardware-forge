// @title Pipe & Tube Connectors
// @group Brackets, Clamps & Mounts
// Elbows, tees, crosses, corners, joiners, feet and end caps that slide over pipe, conduit, dowel or square tube,
// for frames, racks and stands. For building with, not for water, gas or air. No supports.
include <BOSL2/std.scad>

/* [1. Connector] */
// Connector Type [elbow:Elbow (90°), angle:Angled Elbow (Any Angle), tee:Tee, cross:Cross (4-Way, Flat), corner:Corner (3-Way), tee_up:Tee + Upright (4-Way), cross_up:Cross + Upright (5-Way), joiner:Straight Joiner, foot:Foot — Screws to a Floor or Wall, cap:End Cap]
fitting_type = "elbow";

// Angle Between the Two Pipes (°) [60:60°, 90:90°, 108:108° (Pentagon), 120:120° (Hexagon), 135:135° (Octagon — Default), 150:150°] @show_if(fitting_type=angle)
angle = 135;

// How Many to Print [1:1, 2:2, 3:3, 4:4 (Default), 6:6, 8:8]
quantity = 4;

/* [2. Pipe or Tube] */
// Pipe Shape [round:Round, square:Square]
shape = "round";

// Outside Diameter or Width (mm) — Pipe Names Aren't Real Sizes, So Measure Yours [10:10 mm, 12:12 mm, 12.7:12.7 mm (1/2" Dowel), 16:16 mm, 17.93:17.9 mm (1/2" EMT Conduit), 19.05:19.05 mm (3/4" Dowel or Tube), 20:20 mm, 21.34:21.3 mm (1/2" PVC — Default), 23.42:23.4 mm (3/4" EMT Conduit), 25:25 mm, 25.4:25.4 mm (1" Dowel or Tube), 26.67:26.7 mm (3/4" PVC), 29.54:29.5 mm (1" EMT Conduit), 32:32 mm, 33.4:33.4 mm (1" PVC), 40:40 mm, 42.16:42.2 mm (1-1/4" PVC)]
od = 21.34;

// Size of the Other Pipe (mm, 0 = Same) — the Branch, the Upright, or the Joiner's Second End [0:0 (Same Size), 12.7:12.7 mm (1/2" Dowel), 16:16 mm, 17.93:17.9 mm (1/2" EMT Conduit), 19.05:19.05 mm (3/4"), 20:20 mm, 21.34:21.3 mm (1/2" PVC), 23.42:23.4 mm (3/4" EMT Conduit), 25.4:25.4 mm (1"), 26.67:26.7 mm (3/4" PVC), 33.4:33.4 mm (1" PVC)] @show_if(fitting_type=elbow|angle|tee|cross|corner|tee_up|cross_up|joiner)
od_b = 0;

// Let the Main Pipe Run Straight Through (No Need to Cut It) @show_if(fitting_type=tee|cross|tee_up|cross_up)
through = false;

/* [3. Strength] */
// How Deep the Pipe Goes In (mm, 0 = Automatic) [0:0 (Automatic), 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm]
depth = 0;

// Wall Thickness (mm) [3:3 mm, 4:4 mm (Default), 5:5 mm, 6:6 mm (Heavy)]
wall = 4;

// Braces in the Corners @show_if(fitting_type=elbow|angle|tee|cross|corner|tee_up|cross_up)
brace = true;

/* [4. Holding the Pipe] */
// How the Pipe Is Held [none:Press In or Glue, screw:One Screw per Pipe (#8 / M4, Into the Pipe), m5:Bolt Through — M5, q1420:Bolt Through — 1/4"-20, m6:Bolt Through — M6]
hold = "screw";

// Mounting Screw Size @show_if(fitting_type=foot) [s8:#8 / M4, s10:#10 / M5 (Default), q14:1/4" / M6]
foot_screw = "s10";

/* [5. Fit] */
// Room Around the Pipe (mm Added to Its Size) [0.1:0.1 mm (Tight), 0.3:0.3 mm (Default), 0.5:0.5 mm (Easy), 0.8:0.8 mm (Loose)] @fit(free,2)
clearance = 0.3;

/* [Hidden] */
$fn = 72;
eps = 0.01;
RND = shape == "round";
SINGLE = fitting_type == "foot" || fitting_type == "cap";
DB = SINGLE || od_b <= 0 ? od : od_b;
BIG = max(od, DB);
OW = BIG + clearance + 2 * wall;                         // outside width of every arm
L = depth > 0 ? depth : max(20, round(BIG * 1.1));
ANG = fitting_type == "angle" ? min(170, max(45, angle)) : 90;
THRU = through && (fitting_type == "tee" || fitting_type == "cross" || fitting_type == "tee_up" || fitting_type == "cross_up");
HAS_UP = fitting_type == "corner" || fitting_type == "tee_up" || fitting_type == "cross_up";
// flat arms: [direction, pipe size]. The first pipe runs along x.
ARMS = fitting_type == "elbow" || fitting_type == "angle" ? [[0, od], [ANG, DB]] : fitting_type == "tee" ? [[0, od], [180, od], [90, DB]] :
       fitting_type == "cross" || fitting_type == "cross_up" ? [[0, od], [180, od], [90, DB], [270, DB]] : fitting_type == "corner" ? [[0, od], [90, od]] :
       fitting_type == "tee_up" ? [[0, od], [180, od], [90, od]] : fitting_type == "joiner" ? [[0, od], [180, DB]] : [];
// each pipe stops where it can't run into its neighbors
STOP = fitting_type == "joiner" ? 1.5 : ((BIG + clearance) / 2 + 1.5) / tan(ANG / 2);
RL = STOP + L;                                           // arm length from the center
HS = hold == "screw" ? 4.5 : hold == "m5" ? 5.5 : hold == "q1420" ? 6.9 : hold == "m6" ? 6.6 : 0;
BOLT = hold == "m5" || hold == "q1420" || hold == "m6";
SPOS = STOP + L * 0.65;                                  // screw position along an arm
ZC = OW / 2;
FS = foot_screw == "s8" ? [4.5, 9.4, "#8 / M4"] : foot_screw == "s10" ? [5.5, 11, "#10 / M5"] : [6.8, 13.4, "1/4\" / M6"];
FT = 6;
FR = OW / 2 + FS[1] / 2 + 3;                             // foot: screw distance from the center
CAP_T = 3;
TRIM = 0.05;
function r1(x) = round(x * 10) / 10;

module outer_2d(w = OW) if (RND) rotate(22.5) circle(d = w / cos(22.5), $fn = 8); else rect(w, chamfer = min(4, wall));
module bore_2d(d) if (RND) circle(d = d + clearance); else square(d + clearance, center = true);
// bore of a lying pipe: the roof ends in a small flat instead of drooping
module bore_lying_2d(d) {
    bore_2d(d);
    r = (d + clearance) / 2;
    if (RND) polygon([[-r * sin(45), r * cos(45)], [-r * (sqrt(2) - 1.03), r * 1.03], [r * (sqrt(2) - 1.03), r * 1.03], [r * sin(45), r * cos(45)]]);
    else translate([0, 0.2]) square(d + clearance, center = true);
}
// children() (a 2D section, y up) along the direction a, from s to e
module along(a, s, e) translate([0, 0, ZC]) rotate([0, 0, a]) translate([s, 0, 0]) rotate([90, 0, 90]) linear_extrude(e - s) children();
module flare(d, len = 0.8) linear_extrude(len + eps, scale = (d + clearance + 2 * len) / (d + clearance)) bore_2d(d);

module web(a1, a2) {             // brace between two flat arms, lying on the bed
    w = RL * 0.99; k = OW / 2 - 1;
    p1 = [cos(a1), sin(a1)]; p2 = [cos(a2), sin(a2)];
    inner = (OW / 2) / tan((a2 - a1) / 2);
    f = min(w, inner + L * 0.55);
    translate([0, 0, -1]) linear_extrude(max(4, wall) + 1.3) polygon([[0, 0], p1 * f, p1 * f + [-sin(a1), cos(a1)] * k, p2 * f + [sin(a2), -cos(a2)] * k, p2 * f]);
}
module web_up(a) translate([0, 0, ZC]) rotate([0, 0, a]) rotate([90, 0, 0]) translate([0, 0, -max(4, wall) / 2])
    linear_extrude(max(4, wall)) polygon([[0, 0], [OW / 2 + L * 0.28, OW / 2 - 1], [OW / 2 - 1, OW / 2 + L * 0.28], [0, OW / 2 + L * 0.28]]);

// Opposite arms are one piece, and the flats are trimmed by one cut at the end: faces that only almost line up
// (rounding, after turning) would leave the model open.
module fitting() translate([0, 0, -TRIM]) difference() {
    fitting_body();
    translate([0, 0, TRIM - 50]) cube([6 * RL, 6 * RL, 100], center = true);
    if (!HAS_UP) translate([0, 0, OW - TRIM + 50]) cube([6 * RL, 6 * RL, 100], center = true);
}
module fitting_body() difference() {
    union() {
        if (len(ARMS) > 0) along(0, len([for (q = ARMS) if (q[0] == 180) 1]) > 0 ? -RL : 0, RL) outer_2d();
        for (a = ARMS) if (a[0] != 0 && a[0] != 180 && a[0] != 270) along(a[0], len([for (q = ARMS) if (q[0] == 270) 1]) > 0 ? -RL : 0, RL) outer_2d(OW - 0.06);
        if (fitting_type != "joiner") translate([0, 0, -1]) linear_extrude(HAS_UP ? ZC + RL + 1 : OW + 2) outer_2d(OW - 0.1);
        if (brace && fitting_type != "joiner") for (i = [0 : len(ARMS) - 1], j = [0 : len(ARMS) - 1])
            let(d = ARMS[j][0] - ARMS[i][0]) if (d > 0 && d < 171) web(ARMS[i][0], ARMS[j][0]); else if (d == 270) web(-90, 0);
        if (brace && HAS_UP) for (a = ARMS) web_up(a[0]);
    }
    for (a = ARMS) {
        along(a[0], STOP, RL + 1) bore_lying_2d(a[1]);
        translate([0, 0, ZC]) rotate([0, 0, a[0]]) translate([RL - 0.8, 0, 0]) rotate([90, 0, 90]) flare(a[1]);
        if (HS > 0) rotate([0, 0, a[0]]) translate([SPOS, 0, BOLT ? -1 : ZC]) cylinder(d = HS, h = OW + 2, $fn = 32);
    }
    if (THRU) along(0, -RL - 1, RL + 1) bore_lying_2d(od);
    if (HAS_UP) translate([0, 0, ZC]) {
        translate([0, 0, STOP]) linear_extrude(L + 1) bore_2d(DB);
        translate([0, 0, RL - 0.8]) flare(DB);
        // the upright's screw goes in on the open side, or between two arms (square tube: always into a flat face)
        if (HS > 0) translate([0, 0, SPOS]) rotate([0, 0, fitting_type == "tee_up" ? 270 : fitting_type == "corner" ? (RND ? 225 : 180) : RND ? 45 : 0]) side_hole();
    }
}
module side_hole() translate([BOLT ? 0 : OW / 2, 0, 0]) rotate([0, 0, 90]) teardrop(d = HS, h = BOLT ? 2 * OW : OW, cap_h = HS / 2 + 0.3, $fn = 32);

module single() difference() {
    union() {
        linear_extrude((fitting_type == "foot" ? FT : CAP_T) + L) outer_2d();
        if (fitting_type == "foot") hull() for (a = [45 : 90 : 359]) rotate(a) translate([FR, 0, 0]) cylinder(d = FS[1] + 5, h = FT);
        if (fitting_type == "foot" && brace) for (a = [0, 90]) rotate(a) translate([0, 0, FT - 1]) rotate([90, 0, 0]) translate([0, 0, -2]) linear_extrude(4)
            polygon([[-FR * 0.7 - FS[1] / 2, 0], [FR * 0.7 + FS[1] / 2, 0], [OW / 2 - 1, L * 0.5], [-OW / 2 + 1, L * 0.5]]);
    }
    translate([0, 0, fitting_type == "foot" ? FT : CAP_T]) { linear_extrude(L + 1) bore_2d(od); translate([0, 0, L - 0.8]) flare(od); }
    if (HS > 0) translate([0, 0, (fitting_type == "foot" ? FT : CAP_T) + L * 0.7]) rotate([0, 0, RND ? 45 : 0]) side_hole();
    if (fitting_type == "foot") for (a = [45 : 90 : 359]) rotate(a) translate([FR, 0, -1]) {
        cylinder(d = FS[0], h = FT + 2, $fn = 32);
        translate([0, 0, FT + 1 - (FS[1] - FS[0]) / 2]) cylinder(d1 = FS[0], d2 = FS[1] + 2 * eps, h = (FS[1] - FS[0]) / 2 + eps, $fn = 32);
        translate([0, 0, FT + 1]) cylinder(d = FS[1] + 1, h = L, $fn = 32);
    }
}

// ------------------------------------------------------------------ plate
FW = FR * sqrt(2) + FS[1] + 5;
XS = fitting_type == "foot" ? FW : fitting_type == "cap" ? OW : max([for (a = ARMS) max(0, cos(a[0]) * RL) + OW / 2]) + max([for (a = ARMS) max(0, -cos(a[0]) * RL) + OW / 2]);
YS = fitting_type == "foot" ? FW : fitting_type == "cap" ? OW : fitting_type == "joiner" ? OW : max([for (a = ARMS) max(0, sin(a[0]) * RL)]) + max([for (a = ARMS) max(0, -sin(a[0]) * RL)]) + OW;
NX = quantity < 3 ? 1 : quantity <= 6 ? 2 : 3;
for (i = [0 : quantity - 1]) translate([floor(i / ceil(quantity / NX)) * (XS + 6), (i % ceil(quantity / NX)) * (YS + 6), 0])
    if (SINGLE) single(); else fitting();
if (fitting_type == "foot") for (a = [45 : 90 : 359]) echo(str("[ACCESS] ", FR * cos(a), ",", FR * sin(a), ",", FT, ",0,0,1"));

// ------------------------------------------------------------------ messages
NAME = fitting_type == "elbow" ? "Elbow" : fitting_type == "angle" ? "Angled_Elbow" : fitting_type == "tee" ? "Tee" : fitting_type == "cross" ? "Cross" : fitting_type == "corner" ? "Corner" :
       fitting_type == "tee_up" ? "Tee_4_Way" : fitting_type == "cross_up" ? "Cross_5_Way" : fitting_type == "joiner" ? "Joiner" : fitting_type == "foot" ? "Foot" : "End_Cap";
echo(str("[PARTS] ", str_join([for (i = [1 : quantity]) str(NAME, quantity > 1 ? str("_", i) : "")], ",")));
function sz(d) = str(r1(d), " mm (", round(d / 25.4 * 100) / 100, "\")");
NP = SINGLE ? 1 : len(ARMS) + (HAS_UP ? 1 : 0);
echo(str("[SPEC] ", str_replace_char(NAME, "_", " "), " for ", shape, " pipe, ", sz(od), " outside", DB != od ? str(" and ", sz(DB)) : "", "  |  Each pipe goes in ", r1(L), " mm  |  Wall ", r1((OW - BIG - clearance) / 2), " mm"));
if (!SINGLE && fitting_type != "joiner") echo(str("[SPEC] Cutting pipes: each one ends ", r1(STOP), " mm from the center of the joint", THRU ? ", except the main pipe, which runs straight through." : "."));
if (fitting_type == "joiner") echo(str("[SPEC] The two pipes end ", r1(2 * STOP), " mm apart."));
echo("[SPEC] For frames and stands, not for water, gas or air. Test the fit with one end cap before you print a whole set.");
if (fitting_type == "angle" && ANG != angle) echo(str("[SPEC] WARNING: The angle has to be between 45° and 170°: using ", ANG, "°."));
if (!RND && od_b > 0 && od_b != od && THRU) echo("[SPEC] The bolts or screws keep the through pipe from sliding.");
if (THRU && hold == "none") echo("[SPEC] WARNING: Nothing stops the through pipe from sliding. Glue it, or choose screws or bolts.");
if (hold == "screw") echo(str("[BOM] ", NP * quantity, "|#8 / M4 self-drilling screw, about ", ceil(wall + 8), " mm long|buy|Drill a small pilot hole in hard pipe||"));
if (BOLT) echo(str("[BOM] ", NP * quantity, "|", hold == "m5" ? "M5" : hold == "m6" ? "M6" : "1/4\"-20", " bolt, about ", ceil((OW + 8) / 5) * 5, " mm long, + nut and washers|buy|Drill through the pipe using the connector as a guide||"));
if (fitting_type == "foot") echo(str("[BOM] ", 4 * quantity, "|", FS[2], " countersunk screw|buy|Length depends on what you mount it to||"));
