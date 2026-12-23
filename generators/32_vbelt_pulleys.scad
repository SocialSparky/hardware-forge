// @title V-Belt Pulleys
// @group Motion & Mechanisms
// V-belt pulleys (sheaves) for 3L, A/4L, B/5L and metric Z, SPZ, SPA, SPB belts, with 1–3 grooves, keyed or
// plain bores (inch and metric motor shafts) and captive-nut set screws. A V-groove's walls are only 17–19° off
// flat, so a one-piece pulley would print with a 70°+ overhang. Instead it's split at the middle of each groove
// (and each land between grooves), where the belt never touches. Every ring then prints with its groove wall
// facing up. The first ring carries a hex sleeve that drives the others. A hub collar slides on last and holds
// the set-screw nuts; the set screws go through it and the sleeve, which pins the stack, and through-bolts
// stiffen it when there's room.
include <BOSL2/std.scad>

/* [1. Belt & Size] */
// Belt Section [3L:3L — 3/8" Light Duty (FHP), z:Z / 10 mm Classical, a:A / 4L — 1/2" (13 mm) Classical, b:B / 5L — 21/32" (17 mm) Classical, spz:SPZ — 10 mm Narrow Wedge, spa:SPA — 13 mm Narrow Wedge, spb:SPB — 17 mm Narrow Wedge]
section = "a";

// Size Is the [od:Outside Diameter (What a Tape Measure Reads), pitch:Pitch / Datum Diameter (Catalog Ratio Math)]
size_by = "od";

// Diameter (mm) [50.8:2" (50.8 mm), 63.5:2-1/2" (63.5 mm), 76.2:3" (76.2 mm), 88.9:3-1/2" (88.9 mm), 101.6:4" (101.6 mm), 127:5" (127 mm), 152.4:6" (152.4 mm), 50:50 mm, 63:63 mm, 71:71 mm, 80:80 mm, 100:100 mm, 125:125 mm, 160:160 mm]
dia = 76.2;

// Grooves [1:1 Groove, 2:2 Grooves, 3:3 Grooves]
grooves = 1;

/* [2. Shaft] */
// Bore [12.7:1/2" (12.7 mm), 15.875:5/8" (15.9 mm — Common Motor), 19.05:3/4" (19.05 mm), 22.225:7/8" (22.2 mm), 25.4:1" (25.4 mm), 8:8 mm, 10:10 mm, 12:12 mm, 14:14 mm, 16:16 mm, 19:19 mm, 20:20 mm, 24:24 mm, 25:25 mm]
bore = 15.875;

// Keyway [auto:Standard Keyway for This Bore, none:No Keyway (Round Shaft or Flat)]
keyway = "auto";

// Bore Fit (mm per Side) [0.05:0.05 mm (Snug), 0.10:0.10 mm (Standard), 0.15:0.15 mm (Loose), 0.20:0.20 mm (Very Loose)] @fit(snug)
bore_fit = 0.10;

// Set Screws [1:1 (Over the Key), 2:2 (Over the Key + 120°)]
set_screws = 2;

// Set Screw Size [4:M4, 5:M5 (Default), 6:M6, 6.35:1/4-20]
ss_size = 5;

// Hub Length Past the Pulley (mm) [12:12 mm, 16:16 mm (Default), 20:20 mm, 25:25 mm]
hub_len = 16;

/* [3. Assembly] */
// Pieces Held Together With [bolts:Through-Bolts + Nuts (Stiffest), pinned:Set Screws Only (They Pin the Hub Collar to the Sleeve)]
join = "bolts";

/* [4. Drive Calculator (Optional — Speed & Belt Length)] */
// This Pulley Is On the [motor:Motor (Driver), driven:Driven Machine] @show_if(other_od=!0)
on = "motor";

// Motor Speed (RPM) [1140:1140 (6-Pole), 1725:1725 (4-Pole — Most Common), 3450:3450 (2-Pole), 1450:1450 (50 Hz 4-Pole), 2900:2900 (50 Hz 2-Pole)] @show_if(other_od=!0)
motor_rpm = 1725;

// Other Pulley's Outside Diameter (mm, 0 = Skip) — Works Out the Speed and Belt Length [0:Skip, 50.8:2", 63.5:2-1/2", 76.2:3", 101.6:4", 127:5", 152.4:6", 203.2:8", 254:10", 304.8:12"]
other_od = 0;

// Center Distance Between Shafts (mm) [150:150 mm, 200:200 mm, 250:250 mm, 300:300 mm (~12"), 400:400 mm, 500:500 mm] @show_if(other_od=!0)
center_dist = 300;

/* [Hidden] */
$fn = 128;
eps = 0.01;
// groove table [datum width wd, height above datum b, depth below datum h, groove pitch e, edge f, 34°-up-to datum dia, min datum dia]
// ISO 4183 for Z/A/B/SPZ/SPA/SPB (A and B grooves also take 4L/A and 5L/B belts); 3L is sized for its 3/8" × 7/32" belt
function gt(s) =
    s == "3L"  ? [7.6, 1.9, 6.5, 10.5, 7, 60, 38] :
    s == "z"   ? [8.5, 2.0, 7.0, 12, 8, 80, 50] :
    s == "a"   ? [11, 2.75, 8.7, 15, 10, 118, 56] :
    s == "b"   ? [14, 3.5, 10.8, 19, 12.5, 190, 90] :
    s == "spz" ? [8.5, 2.0, 9.0, 12, 8, 80, 63] :
    s == "spa" ? [11, 2.75, 11.0, 15, 10, 118, 90] :
                 [14, 3.5, 14.0, 19, 12.5, 190, 140];
G = gt(section);
WD = G[0]; GB = G[1]; GH = G[2]; GE = G[3]; GF = G[4];
DD = size_by == "od" ? dia - 2 * GB : dia;           // datum (pitch) diameter
OD = DD + 2 * GB;
ALPHA = DD <= G[5] ? 34 : 38;
TA = tan(ALPHA / 2);
RB = DD / 2 - GH;                                     // groove bottom radius
W = (grooves - 1) * GE + 2 * GF;                      // face width
ZC = [for (k = [0 : 1 : grooves - 1]) GF + k * GE];   // groove centers
// split planes: every groove center and every land center between grooves
CUTS = concat([0], [for (k = [0 : 1 : grooves - 1]) each (k < grooves - 1 ? [ZC[k], ZC[k] + GE / 2] : [ZC[k]])], [W]);
NP = len(CUTS) - 1;

// shaft, key, set screw
KEYW = keyway == "none" ? 0 :
       bore == 12.7 ? 3.175 : bore == 15.875 || bore == 19.05 || bore == 22.225 ? 4.7625 : bore == 25.4 ? 6.35 :
       bore < 9 ? 0 : bore <= 10 ? 3 : bore <= 12 ? 4 : bore <= 17 ? 5 : bore <= 22 ? 6 : 8;
INCH_BORE = bore == 12.7 || bore == 15.875 || bore == 19.05 || bore == 22.225 || bore == 25.4;
KEYT = KEYW == 0 ? 0 : INCH_BORE ? KEYW / 2 + 0.25 : KEYW <= 3 ? 1.4 : KEYW <= 4 ? 1.8 : KEYW <= 5 ? 2.3 : KEYW <= 6 ? 2.8 : 3.3;
SS = ss_size == 4 ? [4, 7, 3.2] : ss_size == 5 ? [5, 8, 4] : ss_size == 6 ? [6, 10, 5] : [6.35, 11.1, 5.6];   // d, nut AF, nut thickness
BR = bore / 2 + bore_fit;
// The hex sleeve on the first piece drives the others and runs up through the hub collar. Its corners are
// trimmed to stay inside the groove bottom on small pulleys.
HX = bore + 2 * (KEYT + 2.6);
SLR = min(HX / sqrt(3), RB - 1.5);                   // sleeve's outer radius (trimmed corners)
SLEEVE_FIT = 0.25;
HUB = max(hub_len, SS[1] / cos(30) + 4);
// hub collar: set-screw nut slots just outside the sleeve's flats, bolt nuts on its top
SLOT0 = HX / 2 + SLEEVE_FIT + 1.2;                   // nut slot inner face (from the axis)
SLOT1 = SLOT0 + SS[2] + 0.3;
ROOM = RB - (SLR + SLEEVE_FIT);
BOLT = join == "pinned" ? 0 : ROOM >= 10.5 ? 4 : ROOM >= 8 ? 3 : 0;
BNUT = BOLT == 4 ? [7, 3.2, 7.2, 4] : [5.5, 2.4, 5.8, 3];      // nut AF, nut h, head Ø, head h
RBOLT = (SLR + SLEEVE_FIT + RB) / 2;
RC = max(SLOT1 + KEYT + 3, BOLT > 0 ? RBOLT + (BNUT[0] + 0.3) / sqrt(3) + 2.2 : 0);   // collar radius
CB = BNUT[3] + 0.3;                                   // head counterbore (first piece, bed side)
LSTD = [10, 12, 16, 20, 25, 30, 35, 40, 45, 50, 55, 60, 70, 80];
BLEN = max([for (l = LSTD) if (l <= W + HUB - CB - 1) l]);
NUTD = W + HUB - (CB + BLEN) + BNUT[1] + 0.3;         // nut pocket depth from the collar's top
BOLTS = BOLT > 0 && NUTD <= HUB - 2 && CB <= GF - 1.5;
SSZ = W + HUB / 2;                                    // set screw height (assembly)
SSLEN = [for (l = [5, 6, 8, 10, 12, 16, 20, 25]) if (l >= SLOT0 - BR + SS[2] + 1) l][0];

// ------------------------------------------------------------------ geometry (assembly frame: axis Z, z = 0 .. W)
// half-profile (r, z) of the whole pulley, grooves cut
module profile_2d() {
    difference() {
        square([OD / 2, W]);
        for (zc = ZC) polygon([[RB, zc - (WD / 2 - GH * TA)], [OD / 2 + 1, zc - (WD / 2 + (GB + 1) * TA)],
                               [OD / 2 + 1, zc + (WD / 2 + (GB + 1) * TA)], [RB, zc + (WD / 2 - GH * TA)]]);
    }
}
module sleeve_2d(grow = 0) { offset(delta = grow) intersection() { rotate(30) circle(d = HX / cos(30), $fn = 6); circle(r = SLR, $fn = 96); } }   // flats face 0°, 60°, …
module bolt_holes(z0, h) { if (BOLTS) for (a = [60 : 120 : 300]) rotate([0, 0, a]) translate([RBOLT, 0, z0]) cylinder(d = BOLT + 0.4, h = h, $fn = 24); }
module ring(i) {
    z0 = CUTS[i]; z1 = CUTS[i + 1];
    difference() {
        union() {
            intersection() {
                rotate_extrude($fn = 160) profile_2d();
                translate([0, 0, z0]) cylinder(r = OD, h = z1 - z0);
            }
            if (i == 0) linear_extrude(W + HUB) sleeve_2d();                            // the sleeve
        }
        if (i > 0) translate([0, 0, z0 - 1]) linear_extrude(z1 - z0 + 2) sleeve_2d(SLEEVE_FIT);
        bolt_holes(-1, W + 2);
        if (i == 0 && BOLTS) for (a = [60 : 120 : 300]) rotate([0, 0, a]) translate([RBOLT, 0, -1]) cylinder(d = BNUT[2] + 0.6, h = CB + 1, $fn = 32);
        if (i == 0) {
            translate([0, 0, -1]) cylinder(r = BR, h = W + HUB + 2, $fn = 64);
            if (KEYW > 0) translate([0, -(KEYW / 2 + bore_fit), -1]) cube([BR + KEYT - bore_fit, KEYW + 2 * bore_fit, W + HUB + 2]);
            for (a = set_screws == 2 ? [0, 120] : [0]) rotate([0, 0, a]) translate([(BR + HX / 2) / 2, 0, SSZ]) rotate([0, 0, 90]) teardrop(d = SS[0] + 0.4, h = HX / 2 - BR + 2, $fn = 24);
        }
    }
}
module collar() {   // assembly position: z = W .. W + HUB
    difference() {
        translate([0, 0, W]) cylinder(r = RC, h = HUB, $fn = 96);
        translate([0, 0, W - 1]) linear_extrude(HUB + 2) sleeve_2d(SLEEVE_FIT);
        bolt_holes(W - 1, HUB + 2);
        if (BOLTS) for (a = [60 : 120 : 300]) rotate([0, 0, a]) translate([RBOLT, 0, W + HUB - NUTD]) rotate([0, 0, 30]) cylinder(d = (BNUT[0] + 0.3) / cos(30), h = NUTD + 1, $fn = 6);
        for (a = set_screws == 2 ? [0, 120] : [0]) rotate([0, 0, a]) {
            translate([(SLOT0 + RC) / 2, 0, SSZ]) rotate([0, 0, 90]) teardrop(d = SS[0] + 0.4, h = RC - SLOT0 + 2, $fn = 24);
            translate([SLOT0, -(SS[1] + 0.3) / 2, SSZ - (SS[1] + 0.3) / 2 / cos(30)]) cube([SS[2] + 0.3, SS[1] + 0.3, HUB]);   // nut drops in from the top
            echo(str("[ACCESS] ", RC * cos(a), ",", RC * sin(a), ",", SSZ, ",", cos(a), ",", sin(a), ",0"));
        }
    }
}
// print layout: each piece with its groove wall facing up. Pieces that hold the upper half of a groove (their
// wall faces down in the assembly) are turned over. The collar prints as it sits.
function flips(i) = len([for (z = ZC) if (abs(z - CUTS[i]) < 0.01) 1]) > 0;    // starts at a groove center
module print_piece(i) {
    z0 = CUTS[i]; z1 = CUTS[i + 1];
    if (flips(i)) translate([0, 0, z1]) rotate([180, 0, 0]) ring(i);
    else translate([0, 0, -z0]) ring(i);
}
// grid that fits a ~260 mm bed (the slicer can rearrange the separate objects anyway)
PITCH = OD + 6;
COLS = max(1, floor(260 / PITCH));
ROWS = ceil((NP + 1) / COLS);
function cell(i) = [floor(i / ROWS) * PITCH, (i % ROWS) * PITCH, 0];    // column by column, front to back: the order the server names parts in
for (i = [0 : 1 : NP - 1]) translate(cell(i)) print_piece(i);
translate(cell(NP) + [-(OD / 2 - RC), 0, -W]) collar();

// ------------------------------------------------------------------ spec, drive math, shopping list
function f2(x) = round(x * 100) / 100;
function inch(x) = str(round(x / 25.4 * 100) / 100, "\"");
SECN = section == "3L" ? "3L" : section == "z" ? "Z" : section == "a" ? "A / 4L" : section == "b" ? "B / 5L" : section == "spz" ? "SPZ" : section == "spa" ? "SPA" : "SPB";
function joinp(i = 1) = i >= NP ? "" : str(",Ring_", i + 1, joinp(i + 1));
echo(str("[PARTS] Ring_1_Sleeve", joinp(), ",Hub_Collar"));
echo(str("[SPEC] ", grooves, "-groove ", SECN, " pulley: OD ", f2(OD), " mm (", inch(OD), "), pitch Ø", f2(DD), " mm (", inch(DD), "), ", ALPHA, "° grooves, ",
         f2(W), " mm wide + ", HUB, " mm hub  |  Bore ", f2(bore), " mm", INCH_BORE ? str(" (", bore == 12.7 ? "1/2" : bore == 15.875 ? "5/8" : bore == 19.05 ? "3/4" : bore == 22.225 ? "7/8" : "1", "\")") : "",
         KEYW > 0 ? str(" with a ", f2(KEYW), " mm keyway") : "", "  |  ", NP, " rings + hub collar, each ring printed with its groove wall up. Stack them on the hex sleeve, slide the collar on",
         BOLTS ? str(" and clamp with 3 M", BOLT, " bolts") : "; the set screws pin the collar to the sleeve and hold the stack"));
if (DD < G[6]) echo(str("[SPEC] WARNING: A ", f2(DD), " mm pitch diameter is under the ", G[6], " mm minimum recommended for ", SECN, " belts: they'll wear fast and slip. Fine for light duty and low power."));
if (RB - BR - KEYT < 4.5) echo("[SPEC] WARNING: Very little plastic between the bore and the groove bottom: pick a bigger pulley or a smaller bore.");
if (join == "bolts" && !BOLTS) echo("[SPEC] WARNING: No room for through-bolts on a pulley this small. The set screws pin the hub collar to the sleeve, which still holds the stack together.");
// drive math (pitch diameters, belt top ≈ outside diameter)
OD2 = other_od; DD2 = OD2 - 2 * GB;
if (OD2 > 0) {
    rpm_other = on == "motor" ? motor_rpm * DD / DD2 : motor_rpm * DD2 / DD;
    L = 2 * center_dist + PI * (OD + OD2) / 2 + pow(OD - OD2, 2) / (4 * center_dist);       // belt outside length
    Lin = L / 25.4;
    trade = section == "3L" ? str("3L", round(Lin) * 10) : section == "a" ? str("4L", round(Lin) * 10, " / A", round(Lin) - 2) :
            section == "b" ? str("5L", round(Lin) * 10, " / B", round(Lin) - 3) : str(section == "z" ? "Z" : section == "spz" ? "SPZ " : section == "spa" ? "SPA " : "SPB ", round(L - 2 * PI * GB));
    v = PI * DD / 1000 * (on == "motor" ? motor_rpm : motor_rpm * DD2 / DD) / 60;
    echo(str("[SPEC] Drive: ", on == "motor" ? str("motor ", motor_rpm, " RPM → driven ", round(rpm_other), " RPM") : str("motor ", motor_rpm, " RPM → this pulley ", round(motor_rpm * DD2 / DD), " RPM"),
             "  |  Belt ≈ ", round(Lin * 10) / 10, "\" (", round(L), " mm) outside → about a ", trade, "  |  Belt speed ", round(v * 10) / 10, " m/s"));
    if (v > 25) echo("[SPEC] WARNING: Over 25 m/s belt speed is too fast for a printed pulley.");
}
if (OD > 160) echo("[SPEC] WARNING: Check this fits your bed; the pieces print side by side.");
if (BOLTS) {
    echo(str("[BOM] 3|M", BOLT, " × ", BLEN, " mm socket head cap screw|buy|Through all the rings and the collar; heads in the sleeve ring's outer face||"));
    echo(str("[BOM] 3|M", BOLT, " hex nut|buy|In the pockets on top of the hub collar||"));
}
SSN = ss_size == 6.35 ? "1/4-20" : str("M", ss_size);
echo(str("[BOM] ", set_screws, "|", SSN, " × ", ss_size == 6.35 ? str(round(SSLEN / 25.4 * 8) / 8, "\" (", SSLEN, " mm)") : str(SSLEN, " mm"), " cup-point set screw|buy|Through the collar and the sleeve to the shaft|", "|"));
echo(str("[BOM] ", set_screws, "|", SSN, " hex nut|buy|Drops into the slot in the hub collar from the top", "||"));
if (KEYW > 0) echo(str("[BOM] 1|", INCH_BORE ? (KEYW == 3.175 ? "1/8\"" : KEYW == 4.7625 ? "3/16\"" : "1/4\"") : str(KEYW, " mm"), " square key stock|buy|Usually comes with the motor||"));
echo("[BOM] 1|V-belt|buy|See the drive calculator for the size, or match the old belt's number||");
