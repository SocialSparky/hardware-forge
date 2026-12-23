// @title Raceway Fittings (Wiremold Style)
// @group Electrical, Cable & Enclosures
// Elbows, tees, crosses, corners, couplings and end caps for surface raceway: Wiremold, CordMate, or any raceway you
// measure. The base screws to the wall and is as wide as the raceway needs, the raceway drops in between its walls, and
// the cover clicks over the outside of the base. Print the test piece first. For low-voltage cable only.
include <BOSL2/std.scad>

/* [1. What to Make] */
// Part [test:Test Piece — Print This First, elbow:Flat Elbow (Turns Along the Wall), tee:Tee (Branch Off), cross:Cross (4-Way), inside:Inside Corner 90° (Into a Corner / Wall to Ceiling), outside:Outside Corner 90° (Around a Corner), coupling:Coupling (Joins Two Straight Pieces), end_cap:End Cap]
fitting = "test";

// Turn — How Much the Run Changes Direction (°) [30:30°, 45:45°, 60:60°, 90:90° (Default)] @show_if(fitting=elbow)
turn_angle = 90;

// Cable Exit in the End Cap [none:None — Closed, front:Round Hole in the Front, end:Slot in the End] @show_if(fitting=end_cap)
cable_exit = "none";

// Cable Exit Size (mm) [5:5 mm, 7:7 mm (Default), 10:10 mm] @show_if(fitting=end_cap, cable_exit=front|end)
exit_d = 7;

/* [2. Your Raceway] */
// Raceway — Measure Yours to Be Sure [wm700:Wiremold 700 Steel (3/4 × 21/32"), wm500:Wiremold 500 Steel (3/4 × 17/32"), cm1:CordMate (9/16 × 7/16"), cm2:CordMate II (1 × 1/2"), hf16:Printed Raceway, 16 × 10 mm Inside (From Cable Management), custom:Any Other — Measure It]
raceway = "custom";

// Raceway Outside Width (mm) — Across Its Widest Point [14.3:14.3 mm (9/16"), 19.05:19.05 mm (3/4"), 23.3:23.3 mm, 25.4:25.4 mm (1"), 31.75:31.75 mm (1-1/4"), 38.1:38.1 mm (1-1/2")] @show_if(raceway=custom)
race_w = 19.05;

// Raceway Outside Height (mm) — How Far It Sticks Out From the Wall [11.1:11.1 mm (7/16"), 12.7:12.7 mm (1/2"), 13.4:13.4 mm, 16.7:16.7 mm (21/32"), 19.05:19.05 mm (3/4"), 25.4:25.4 mm (1")] @show_if(raceway=custom)
race_h = 16.7;

/* [3. Fit — Set These With the Test Piece] */
// Room Around the Raceway (mm per Side) [0.2:0.2 mm (Snug), 0.35:0.35 mm (Default), 0.6:0.6 mm (Loose)] @fit(free)
clearance = 0.35;

// Click — How Far the Cover Catches the Base (mm) [0.5:0.5 mm (Easy), 0.8:0.8 mm (Default), 1.1:1.1 mm (Strong)]
click = 0.8;

// Room Between Cover and Base (mm per Side) — Lower This if the Cover Wiggles [0.1:0.1 mm (Tight), 0.2:0.2 mm (Default), 0.3:0.3 mm (Loose)] @fit(snug)
cover_gap = 0.2;

/* [4. Size & Mounting] */
// How Far the Fitting Covers Each Raceway End (mm) [15:15 mm, 20:20 mm (Default), 30:30 mm]
reach = 20;

// How It Mounts [screws:Screws, adhesive:Adhesive Pad (No Holes)]
mount = "screws";

// Screw Size [3.5:#6 / M3.5 (Default), 4:#8 / M4] @show_if(mount=screws)
screw_d = 3.5;

/* [Hidden] */
$fn = 64;
eps = 0.01;
RS_ = raceway == "wm700" ? [19.05, 16.7, "Wiremold 700"] : raceway == "wm500" ? [19.05, 13.5, "Wiremold 500"] : raceway == "cm1" ? [14.3, 11.1, "CordMate"] :
      raceway == "cm2" ? [25.4, 12.7, "CordMate II"] : raceway == "hf16" ? [23.3, 13.4, "printed raceway"] : [max(8, race_w), max(8, race_h), "your raceway"];
RW = RS_[0]; RH = RS_[1];
function r1(x) = round(x * 10) / 10;
SD = screw_d;
ADH = mount == "adhesive";
FLAT = fitting != "inside" && fitting != "outside";
INSIDE = fitting == "inside";
FT = 2.6;                               // base floor
BW = 2;                                 // base wall
LEG = 1.6;                              // cover leg
PT = 2;                                 // cover plate
ZT = RH + 0.4;                          // top of the base walls; the cover's plate sits on them
WI = RW + 2 * clearance;                // between the base walls
WB = WI + 2 * BW;                       // base, outside
// The click. Seen in section, with x measured from the base wall: a ridge runs along the bottom of the base wall, and a hook at
// the bottom of the cover's long leg slides over it and catches underneath. Both faces are 45°, touching with no play, so
// the cover is pulled down onto the walls. The ridge also centers the cover (cover_gap per side).
HG = 0.15;                              // hook tip to base wall
RP = click + HG;                        // ridge sticks out this far
CI = WB + 2 * (RP + cover_gap);         // inside of the cover's legs
CO = CI + 2 * LEG;                      // cover, outside
LB = 0.4;                               // the legs stop this far above the wall
HP = click + cover_gap;                 // hook sticks out this far from the leg
HZ = LB + HP + 0.3;                     // hook: top of its flat tip
RZ = HZ - HG + 0.03;                    // ridge: where its underside leaves the base wall
module ridge_2d() translate([WB / 2, 0]) polygon([[-0.5, RZ - 0.5], [RP, RZ + RP], [RP, RZ + RP + 0.3], [-0.5, RZ + 2 * RP + 0.8]]);
module hook_2d() translate([CI / 2, 0]) polygon([[0.5, LB + 0.06], [-0.06, LB + 0.06], [-HP, LB + HP], [-HP, HZ], [0.5, HZ + HP + 0.5]]);
// both sides of an arm, from a0 to a1 along +y. Low raceways have shorter, stiffer legs: less ridge keeps the push reasonable.
FLEX = min(1, max(0.35, pow((ZT - HZ) / 13, 3)));
module both_sides(a0, a1, trim) {
    l = max(6, (a1 - a0) * FLEX) - 2 * trim; c = (a0 + a1) / 2;
    for (s = [0, 1]) mirror([s, 0, 0]) translate([0, c + l / 2, 0]) rotate([90, 0, 0]) linear_extrude(l) children();
}
module countersunk() { translate([0, 0, -1]) cylinder(d = SD + 0.5, h = FT + 2); translate([0, 0, FT - SD * 0.5 - 0.4]) cylinder(d1 = SD + 0.5, d2 = 2 * SD + 1, h = SD * 0.5 + 0.3); translate([0, 0, FT - 0.11]) cylinder(d = 2 * SD + 1, h = 60); }

// ------------------------------------------------------------------ flat fittings
TURN = min(max(turn_angle, 5), 120);
ARMS = fitting == "elbow" ? [0, 180 - TURN] : fitting == "tee" ? [0, 90, 180] : fitting == "cross" ? [0, 90, 180, 270] : fitting == "end_cap" ? [0] : [0, 180];
GAP = fitting == "elbow" ? 180 - TURN : (fitting == "tee" || fitting == "cross") ? 90 : 180;
C0 = max(SD + 3.5, GAP == 180 ? 0 : WI / 2 / tan(GAP / 2) + 1.5);         // the raceway stops here, against the floor
A0 = max(C0 + 1, GAP == 180 ? 0 : CO / 2 / tan(GAP / 2) + 1);             // ridges start here, past the corner between arms
FA = max(C0 + (fitting == "test" ? 14 : reach), A0 + 8);                  // end of the arms
// the round middle is a hair narrower than the arms: circles that exactly touch their sides leave slivers
module plan(w, l) { rotate(1.7) circle(d = w - 0.12); for (a = ARMS) rotate(a) translate([0, -w / 2]) square([l, w]); }
module flat_base() difference() {
    union() {
        difference() {
            linear_extrude(ZT) plan(WB, FA);
            translate([0, 0, FT]) linear_extrude(ZT) plan(WI, FA + 1);
            // no floor under the raceway ends: they lie on the wall
            translate([0, 0, -1]) linear_extrude(FT + 1.5) for (a = ARMS) rotate(a) translate([C0, -WI / 2 + 0.05]) square([FA, WI - 0.1]);
        }
        for (a = ARMS) rotate(a - 90) both_sides(A0, FA - 0.6, 0) ridge_2d();
    }
    if (!ADH) countersunk();
    if (fitting == "end_cap" && cable_exit == "end") translate([-WB / 2 - 1, -EX / 2, FT]) cube([WB / 2, EX, ZT]);
}
EX = min(exit_d, WI - 4, ZT - FT - 1);
module flat_cover() difference() {                // in place, over the base
    union() {
        difference() {
            translate([0, 0, LB]) linear_extrude(ZT + PT - LB) plan(CO, FA);
            translate([0, 0, LB - 1]) linear_extrude(ZT - LB + 1) plan(CI, FA + 1);
        }
        for (a = ARMS) rotate(a - 90) both_sides(A0, FA - 0.6, 0.3) hook_2d();
    }
    if (fitting == "end_cap" && cable_exit == "front") cylinder(d = EX, h = 100);
    if (fitting == "end_cap" && cable_exit == "end") translate([-CO / 2 - 1, -EX / 2, -1]) cube([CO / 2, EX, FT + EX + 1]);
}

// ------------------------------------------------------------------ inside and outside corners
// Side view: u along one wall, v along the other (3D: y = u, z = v, x across). hug(h) is everything within h of the two walls.
KC = INSIDE ? max(SD * 2 + 7, RH * 0.6 + 7) : SD + 9;    // the raceway stops this far from the corner
KR = INSIDE ? KC + reach : KC + reach * 0.7;             // the base walls reach this far along the wall
FI = 4;                                 // fill in the corner, so the part has a flat edge to stand on
module hug(h, far) {
    if (INSIDE) { square([far, h]); square([h, far]); }
    else { translate([-far, 0]) square([far + h, h]); translate([0, -far]) square([h, far + h]); }
}
module below(c) polygon([[-500, -500], [c + 500, -500], [-500, c + 500]]);       // u + v <= c
module across(w) rotate([90, 0, 90]) linear_extrude(w, center = true) children();
module on_arms() {                      // children: arm along +y, height along +z
    if (INSIDE) { children(); mirror([0, 1, -1]) children(); }
    else { mirror([0, 1, 0]) children(); mirror([0, 1, -1]) mirror([0, 1, 0]) children(); }
}
// outside corner: the arm ends are cut square to the bed, so the walls are longer at the top than at the wall
module bed_cut() { if (INSIDE) children(); else difference() { children(); below(-KR); } }
FINS = INSIDE || FLAT ? 0 : ceil(WI / 21) - 1;
module prop_2d() { h = (KR - KC + FT) / 2; k = KC - FT; polygon([[k - 0.1, 0.1], [KC - 0.1, FT - 0.1], [KC + h + 3, FT - h + 3], [k + h - 3, -h - 3]]); }
module corner_base() difference() {
    union() {
        difference() {
            across(WB) bed_cut() intersection() { hug(ZT, INSIDE ? KR : KR + ZT + 5); if (!INSIDE) below(2 * ZT - FI - 0.6); else square(500); }
            across(WI) hug(ZT + 1, 400);
        }
        if (INSIDE) across(WI + 1) { hug(FT, KC); polygon([[0, 0], [2 * FT + FI, 0], [0, 2 * FT + FI]]); }
        else across(WI + 1) difference() { hug(FT, 400); below(FT - KC); }
        on_arms() both_sides(KC + 1, INSIDE ? KR - 0.6 : KR - 0.2, 0) ridge_2d();
        // wide outside corners: thin props under the floor's edges while printing; they snap off afterwards
        if (FINS > 0) for (i = [1 : FINS]) translate([-WI / 2 + i * WI / (FINS + 1), 0, 0]) on_arms() across(0.9) prop_2d();
    }
    if (INSIDE) across(400) below(6);
    if (!ADH) on_arms() translate([0, INSIDE ? KC - SD - 1.2 : (KC - 0.5) / 2 + 0.8, 0]) countersunk();
}
CK = KR + ZT + PT;                      // inside corner's cover: ends cut square to the bed
module cover_end() { if (INSIDE) intersection() { children(); below(CK); } else children(); }
module corner_cover() {
    difference() {
        across(CO) cover_end() difference() {
            intersection() { hug(ZT + PT, INSIDE ? 400 : KR + ZT); if (!INSIDE) below(2 * (ZT + PT) - 6); else square(500); }
            hug(LB, 500);
        }
        across(CI) intersection() { hug(ZT, 500); if (INSIDE) square(500); else below(2 * ZT - FI); }
    }
    on_arms() both_sides(KC + 1, INSIDE ? KR - 0.6 : KR - 0.2, 0.3) hook_2d();
}
// standing on the corner's flat edge, or on the arm ends
module stand_v(c) translate([0, 0, -c / sqrt(2)]) rotate([45, 0, 0]) children();                        // corner side down
module stand_a(c) translate([0, 0, c / sqrt(2)]) rotate([225, 0, 0]) children();                         // turned over

EXT = CO + 8;
if (FLAT) {
    flat_base();
    // turned over by rotating, not mirroring, so an angled cover still matches its base
    if (fitting == "cross") translate([2 * FA + 6, 0, ZT + PT]) rotate([180, 0, 0]) flat_cover();
    else translate([0, -(CO + 6), ZT + PT]) rotate([180, 0, 0]) flat_cover();
} else {
    translate([-EXT / 2, 0, 0]) { if (INSIDE) stand_v(6) corner_base(); else stand_v(-KR) corner_base(); }
    translate([EXT / 2, 0, 0]) { if (INSIDE) stand_a(CK) corner_cover(); else stand_a(2 * (ZT + PT) - 6) corner_cover(); }
}
if (!ADH && FLAT) echo(str("[ACCESS] 0,0,", FT, ",0,0,1"));

// ------------------------------------------------------------------ messages
NAME = fitting == "test" ? "Test piece" : fitting == "elbow" ? str("Flat elbow, ", TURN, "°") : fitting == "tee" ? "Tee" : fitting == "cross" ? "Cross" : fitting == "inside" ? "Inside corner" :
       fitting == "outside" ? "Outside corner" : fitting == "coupling" ? "Coupling" : "End cap";
echo(fitting == "cross" || !FLAT ? "[PARTS] Base,Cover" : "[PARTS] Cover,Base");
echo(str("[SPEC] ", NAME, " for ", RS_[2], ", ", r1(RW), " × ", r1(RH), " mm outside  |  Cover ", r1(CO), " mm wide, ", r1(ZT + PT), " mm off the wall"));
if (fitting == "test") echo("[SPEC] Lay your raceway in the base and click the cover on. Raceway too tight or loose: change Room Around the Raceway. Cover hard to press on or falls off: change Click. Cover wiggles: lower Room Between Cover and Base. Then use the same numbers for every fitting.");
else echo(str("[SPEC] Stop each raceway ", r1(FLAT ? C0 : KC), " mm from the ", FLAT ? "center of the fitting" : "corner", ". Screw the base on, lay the raceway and cable in, then press the cover on, one arm at a time. To open it, pull one side out at the end."));
if (!FLAT) echo(str("[SPEC] The base and cover print standing up, at 45°. Use a brim.", FINS > 0 ? " Snap the thin props off the base before you mount it." : ""));
echo("[SPEC] WARNING: For low-voltage cable only (network, speaker, doorbell, LED). House wiring needs the listed metal or fire-rated fittings: steel ones also carry the ground.");
if (raceway == "custom" && (race_w < 8 || race_h < 8)) echo("[SPEC] WARNING: The raceway can't be smaller than 8 mm. Using 8 mm.");
if (WI < 2 * SD + 2 && !ADH) echo("[SPEC] WARNING: The raceway is too narrow for this screw's head. Use a smaller screw or an adhesive pad.");
if (!ADH) echo(str("[BOM] ", FLAT ? 1 : 2, "|", SD == 3.5 ? "#6 (M3.5)" : "#8 (M4)", " × 25 mm countersunk wood screw|buy|Use wall anchors in drywall||"));
