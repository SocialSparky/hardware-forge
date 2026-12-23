// @title Shaft Couplers
// @group Motion & Mechanisms
// Joins two shafts of the same or different sizes, such as a 5 mm motor shaft to an 8 mm lead screw. The rigid one is
// two halves bolted around the shafts; the flexible one is two hubs with a TPU spider between them. No supports.
include <BOSL2/std.scad>

/* [1. Coupler] */
// Coupler Type [rigid:Rigid — Two Halves Bolted Around the Shafts, jaw:Flexible — Two Hubs and a Rubber (TPU) Spider]
coupler = "rigid";

// What to Print @show_if(coupler=jaw) [all:Hubs + Spider, hubs:Only the Two Hubs (PETG, ABS or Nylon), spider:Only the Spider (TPU)]
jaw_part = "all";

/* [2. Shafts] */
// First Shaft Diameter (mm) [3.175:3.175 mm (1/8"), 4:4 mm, 5:5 mm (Default — NEMA 17 Motor), 6:6 mm, 6.35:6.35 mm (1/4" — NEMA 23 Motor), 8:8 mm, 9.525:9.5 mm (3/8"), 10:10 mm, 12:12 mm, 12.7:12.7 mm (1/2"), 15.875:15.9 mm (5/8")]
shaft_a = 5;

// Second Shaft Diameter (mm) [3.175:3.175 mm (1/8"), 4:4 mm, 5:5 mm, 6:6 mm, 6.35:6.35 mm (1/4"), 8:8 mm (Default — Lead Screw), 9.525:9.5 mm (3/8"), 10:10 mm, 12:12 mm, 12.7:12.7 mm (1/2"), 15.875:15.9 mm (5/8")]
shaft_b = 8;

// Flat on the First Shaft — How Much Is Cut Away (mm, 0 = Round) [0:0 (Round), 0.5:0.5 mm (5 mm Motor Shaft), 0.8:0.8 mm, 1:1 mm]
flat_a = 0;

// Flat on the Second Shaft — How Much Is Cut Away (mm, 0 = Round) [0:0 (Round), 0.5:0.5 mm, 0.8:0.8 mm, 1:1 mm]
flat_b = 0;

/* [3. Size and Screws] */
// Clamp Screw Size [m3:M3 (Default), m4:M4, m5:M5, n8:#8-32, n10:#10-24, q1420:1/4"-20]
screw = "m3";

// Length That Grips Each Shaft (mm, 0 = Automatic) [0:0 (Automatic), 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm]
grip = 0;

// Extra Wall Thickness (mm) [0:0 (Default), 1:1 mm, 2:2 mm, 4:4 mm (Heavy)]
extra_wall = 0;

/* [4. Fit] */
// Room Around the Shaft (mm Added to Its Diameter) [0:0 mm (Tight), 0.1:0.1 mm (Default), 0.2:0.2 mm, 0.3:0.3 mm] @fit(snug)
clearance = 0.1;

// Room Between the Spider and the Jaws (mm per Side) [0:0 mm (Snug, No Play — Default), 0.1:0.1 mm, 0.2:0.2 mm] @show_if(coupler=jaw)
spider_fit = 0;

/* [Hidden] */
$fn = 64;
eps = 0.01;
RIGID = coupler == "rigid";
// screws: [clearance hole, head Ø, head height, nut across flats, nut height, name]
SC = screw == "m3" ? [3.4, 6, 3, 5.5, 2.4, "M3"] : screw == "m4" ? [4.5, 7.4, 4, 7, 3.2, "M4"] : screw == "m5" ? [5.5, 9, 5, 8, 4.7, "M5"] :
     screw == "n8" ? [4.5, 7.3, 4.2, 8.75, 3.3, "#8-32"] : screw == "n10" ? [5.2, 8.4, 4.9, 9.6, 3.3, "#10-24"] : [6.8, 10, 6.4, 11.2, 5.6, "1/4\"-20"];
HD = SC[1] + 0.6;                                          // head pocket
NC = (SC[3] + 0.3) / cos(30);                              // nut pocket across corners
PK = max(HD, NC);
DM = max(shaft_a, shaft_b) + clearance;
function r1(x) = round(x * 10) / 10;
module bore_2d(d, fl) intersection() {                     // the flat faces -y
    circle(d = d + clearance);
    translate([0, fl > 0 ? 50 - d / 2 + fl - clearance / 2 : 0]) square([100, 100], center = true);
}

// ================= rigid: two halves, each printed with the shaft groove facing up
SX = DM / 2 + 1.2 + SC[0] / 2;                             // screw center, from the shaft axis
W = 2 * (SX + PK / 2 + 2 + extra_wall);                    // width
GAP = 0.8;                                                 // between the halves once bolted together
HH = max(DM / 2 + 3 + extra_wall, SC[2] + 5.5, SC[4] + 5.5);   // height of a half, from the axis
GL = max(grip, ceil(max(2 * PK + 5, 1.5 * max(shaft_a, shaft_b))));    // grip length per shaft: room for two screws
PX = PK + 2;                                               // distance between the two screws of one shaft
FACE = HH - GAP / 2;                                       // top of a half as printed
// a pocket in the bed side; two thin steps let the ceiling around the hole bridge
module pocket(h, nut) {
    translate([0, 0, -1]) if (nut) rotate(30) cylinder(d = NC, h = h + 1, $fn = 6); else cylinder(d = HD, h = h + 1);
    for (k = [0, 1]) translate([0, 0, h - eps]) linear_extrude(0.3 * (k + 1) + eps) intersection() {
        if (nut) rotate(30) circle(d = NC - 0.02, $fn = 6); else circle(d = HD - 0.02);
        square(k == 0 ? [PK + 2, SC[0] + 0.1] : [SC[0] + 0.06, SC[0] + 0.06], center = true);
    }
    cylinder(d = SC[0], h = 100, $fn = 32);
}
module half(nut) difference() {
    // chamfered bar along y, from y = -GL (first shaft) to +GL (second shaft)
    translate([0, GL, 0]) rotate([90, 0, 0]) linear_extrude(2 * GL)
        polygon([[-W / 2 + 2.5, 0], [W / 2 - 2.5, 0], [W / 2, 2.5], [W / 2, FACE], [-W / 2, FACE], [-W / 2, 2.5]]);
    // shaft grooves; the flats go in the nut half
    translate([0, 0.5 - eps, HH]) rotate([90, 0, 0]) linear_extrude(GL + 5) bore_2d(shaft_a, nut ? flat_a : 0);
    translate([0, GL + 5, HH]) rotate([90, 0, 0]) linear_extrude(GL + 5 - 0.5) bore_2d(shaft_b, nut ? flat_b : 0);
    for (sx = [-1, 1], sy = [-1, 1], k = [-1, 1]) translate([sx * SX, sy * (GL / 2 + 0.5) + k * PX / 2, 0]) pocket(nut ? SC[4] + 0.6 : SC[2] + 0.4, nut);
}

// ================= jaw: hubs print standing, jaws up
HSX = function(d) (d + clearance) / 2 + 1 + SC[0] / 2;     // clamp screw, from the axis
HC = 4 + SC[0] * 0.4;                                      // half the thickness squeezed by the screw
JR = max([for (d = [shaft_a, shaft_b]) max(norm([HSX(d) + PK / 2, 0]) + 1.6, norm([HSX(d) + SC[0] / 2, HC + 1.5]) + 0.5, d / 2 + 5)]) + extra_wall;
HL = max(grip, PK + 5, 1.4 * max(shaft_a, shaft_b));       // hub height
JH = max(7, JR * 0.55);                                    // jaw height
ARM = max(3, JR * 0.3);                                    // spider arm thickness
RIN = max(max(shaft_a, shaft_b) / 2 + 1.5, JR * 0.42);     // jaws start here
// everything between the jaws: the hollow middle and the three gaps, each a sixth of a turn plus the spider's arms
module gaps_2d() {
    circle(r = RIN);
    for (a = [60, 180, 300]) rotate(a) hull() {
        k = ARM / 2 + spider_fit;                          // both edges run parallel to a spider arm
        for (e = [-30, 30]) rotate(e) translate([0, sign(e) * k]) square([4 * JR, 0.01]);
        rotate(-30) translate([0, -k]) square([0.01, 0.01]); rotate(30) translate([0, k]) square([0.01, 0.01]);
    }
}
module hub(d, fl) difference() {
    cylinder(r = JR, h = HL + JH);
    translate([0, 0, HL]) linear_extrude(JH + 1) gaps_2d();
    translate([0, 0, -1]) linear_extrude(HL + 2) rotate(-90) bore_2d(d, fl);          // the flat is opposite the slit
    translate([0, 0, -eps]) rotate(1.3) cylinder(d1 = d + clearance + 1, d2 = d + clearance - 0.2, h = 0.6);
    // slit on +y, between two jaws, and the clamp screw across it
    rotate(90) translate([0, -0.75, -1]) cube([JR + 1, 1.5, HL + 1 + eps]);
    rotate(90) translate([HSX(d), 0, HL / 2]) {
        teardrop(d = SC[0], h = 3 * JR, cap_h = SC[0] / 2 + 0.3, $fn = 32);
        translate([0, HC + JR, 0]) teardrop(d = HD, h = 2 * JR, cap_h = HD / 2 + 0.4);
        translate([0, -HC, 0]) rotate([90, 0, 0]) cylinder(d = NC, h = 2 * JR, $fn = 6);
    }
}
module spider() linear_extrude(JH - 0.5) difference() {
    intersection() {
        circle(r = JR);
        union() { circle(r = RIN - 0.3); for (a = [0 : 60 : 359]) rotate(a) translate([0, -ARM / 2]) square([JR + 1, ARM]); }
    }
    circle(d = max(shaft_a, shaft_b) * 0.6);
}

// ------------------------------------------------------------------ plate
STEP = RIGID ? W + 5 : 2 * JR + 5;
HUBS = !RIGID && jaw_part != "spider";
SPID = !RIGID && jaw_part != "hubs";
if (RIGID) { half(true); translate([STEP, 0, 0]) half(false); }
if (HUBS) { hub(shaft_a, flat_a); translate([STEP, 0, 0]) hub(shaft_b, flat_b); }
if (SPID) translate([HUBS ? 2 * STEP : 0, 0, 0]) spider();

// ------------------------------------------------------------------ messages
echo(str("[PARTS] ", RIGID ? "Nut_Half,Screw_Half" : jaw_part == "all" ? "Hub_A,Hub_B,Spider" : HUBS ? "Hub_A,Hub_B" : "Spider"));
echo(str("[SPEC] ", RIGID ? "Rigid" : "Flexible", " coupler, ", r1(shaft_a), " mm to ", r1(shaft_b), " mm  |  ", RIGID ? str(r1(W), " × ", r1(2 * HH), " mm, ", r1(2 * GL), " mm long  |  Grips ", r1(GL), " mm of each shaft")
    : str(r1(2 * JR), " mm across, ", r1(2 * HL + JH + 0.5), " mm long  |  Grips ", r1(HL), " mm of each shaft")));
if (RIGID) echo("[SPEC] Both shafts must line up exactly. If they don't, use the flexible coupler: a rigid one will wear out the bearings.");
else echo("[SPEC] Print the spider in TPU, on its own (choose Only the Spider under What to Print). It takes up small errors in how the shafts line up. Keep the shaft ends out of the spider.");
echo("[SPEC] WARNING: For hand cranks and slow, light drives. Not for power tools or fast motors: a printed part can break and fly apart.");
if (shaft_a >= 2 * shaft_b || shaft_b >= 2 * shaft_a) echo("[SPEC] The thinner shaft limits how much force this can carry.");
if (flat_a >= shaft_a / 2 || flat_b >= shaft_b / 2) echo("[SPEC] WARNING: That flat cuts away half the shaft or more. Measure how much is missing, not how much is left.");
SLEN = RIGID ? 2 * HH - SC[2] - 1 : 2 * HC + SC[4] + 1;
if (RIGID || HUBS) {
    echo(str("[BOM] ", RIGID ? 8 : 2, "|", SC[5], " socket-head screw, about ", SC[5] == "M3" || SC[5] == "M4" || SC[5] == "M5" ? str(floor(SLEN / 2) * 2, " mm") : str(round(SLEN / 25.4 * 8) / 8, "\""), " long|buy|||"));
    echo(str("[BOM] ", RIGID ? 8 : 2, "|", SC[5], " hex nut|buy|||"));
}
