// @title Bearing & Shaft Mounts
// @group Motion & Mechanisms
// Pillow blocks and flange mounts that hold a standard ball bearing, and split clamps for a smooth rod or a
// linear bearing. Blocks print lying on their side, so the load runs along the layers. No supports. PETG or ABS for motors.
include <BOSL2/std.scad>

/* [1. Type] */
// Mount Type [pillow:Pillow Block — Shaft Runs Along the Surface, flange:Flange Mount — Shaft Goes Through the Surface, clamp:Split Clamp — Holds a Rod or a Linear Bearing]
mount_type = "pillow";

// How Many to Print [1:1, 2:2 (Default — One per Shaft End), 3:3, 4:4]
quantity = 2;

/* [2. Bearing or Rod] */
// Ball Bearing (Bore × Outside × Width, mm) [623:623 (3 × 10 × 4), 624:624 (4 × 13 × 5), 625:625 (5 × 16 × 5), 626:626 (6 × 19 × 6), 688:688 (8 × 16 × 5), 608:608 (8 × 22 × 7 — Skate Bearing), 6000:6000 (10 × 26 × 8), 6200:6200 (10 × 30 × 9), 6001:6001 (12 × 28 × 8), 6201:6201 (12 × 32 × 10), 6002:6002 (15 × 32 × 9), 6202:6202 (15 × 35 × 11), 6003:6003 (17 × 35 × 10), 6004:6004 (20 × 42 × 12), R4:R4 (1/4" × 5/8" × 0.196"), R6:R6 (3/8" × 7/8" × 9/32"), R8:R8 (1/2" × 1-1/8" × 5/16"), custom:Custom — Measure It] @show_if(mount_type=pillow|flange)
bearing = "608";

// Custom Bearing Bore (mm) @show_if(mount_type=pillow|flange, bearing=custom) [5:5 mm, 8:8 mm, 10:10 mm, 12:12 mm, 12.7:12.7 mm (1/2"), 15:15 mm, 15.875:15.9 mm (5/8"), 19.05:19.05 mm (3/4"), 25:25 mm]
custom_bore = 12;

// Custom Bearing Outside Diameter (mm) @show_if(mount_type=pillow|flange, bearing=custom) [16:16 mm, 22:22 mm, 28:28 mm, 32:32 mm, 34.925:34.9 mm (1-3/8"), 40:40 mm, 47:47 mm]
custom_od = 28;

// Custom Bearing Width (mm) @show_if(mount_type=pillow|flange, bearing=custom) [5:5 mm, 7:7 mm, 8:8 mm, 9:9 mm, 11.1:11.1 mm (7/16"), 12:12 mm, 14:14 mm]
custom_w = 8;

// What the Clamp Holds @show_if(mount_type=clamp) [rod:A Smooth Rod or Tube, lm6:LM6UU Linear Bearing (12 × 19), lm8:LM8UU Linear Bearing (15 × 24), lm10:LM10UU Linear Bearing (19 × 29), lm12:LM12UU Linear Bearing (21 × 30)]
clamp_for = "rod";

// Rod Diameter (mm) @show_if(mount_type=clamp, clamp_for=rod) [5:5 mm, 6:6 mm, 6.35:6.35 mm (1/4"), 8:8 mm (Default), 9.525:9.5 mm (3/8"), 10:10 mm, 12:12 mm, 12.7:12.7 mm (1/2"), 16:16 mm, 19.05:19.05 mm (3/4"), 20:20 mm, 25.4:25.4 mm (1")]
rod_d = 8;

// How the Bearing Is Held In @show_if(mount_type=pillow|flange) [press:Pressed In Against a Lip, cover:Lip + Screw-On Cover (Can't Work Loose)]
retain = "press";

/* [3. Body] */
// Shaft Height Above the Surface (mm, 0 = As Low as It Goes) @show_if(mount_type=pillow|clamp) [0:0 (Lowest), 20:20 mm, 25:25 mm, 30:30 mm, 35:35 mm, 40:40 mm, 50:50 mm, 60:60 mm]
shaft_h = 0;

// Wall Around the Bearing or Rod (mm) [3:3 mm (Light), 4:4 mm, 5:5 mm (Default), 6:6 mm, 8:8 mm (Heavy)]
wall = 5;

// Base Thickness Under the Screws (mm) [4:4 mm, 5:5 mm, 6:6 mm (Default), 8:8 mm, 10:10 mm]
base_t = 6;

/* [4. Mounting Screws] */
// Screw Size [m4:M4, m5:M5 (Default), m6:M6, m8:M8, n10:#10, q1420:1/4"-20, f516:5/16"]
screw = "m5";

// Number of Screws @show_if(mount_type=flange) [2:2 (Slim), 4:4 (Square)]
flange_screws = 4;

// Slotted Holes — Lets You Slide the Block to Line Up the Shaft @show_if(mount_type=pillow|clamp)
slotted = true;

/* [5. Fit] */
// Bearing or Rod Fit (mm Added to the Diameter) [0:0 mm (Very Tight), 0.05:0.05 mm, 0.1:0.10 mm (Press Fit — Default), 0.15:0.15 mm, 0.2:0.20 mm (Loose)] @fit(snug)
bearing_fit = 0.1;

/* [Hidden] */
$fn = 96;
eps = 0.01;
BRG = [["623", 3, 10, 4], ["624", 4, 13, 5], ["625", 5, 16, 5], ["626", 6, 19, 6], ["688", 8, 16, 5], ["608", 8, 22, 7], ["6000", 10, 26, 8],
       ["6200", 10, 30, 9], ["6001", 12, 28, 8], ["6201", 12, 32, 10], ["6002", 15, 32, 9], ["6202", 15, 35, 11], ["6003", 17, 35, 10], ["6004", 20, 42, 12],
       ["R4", 6.35, 15.875, 4.978], ["R6", 9.525, 22.225, 7.142], ["R8", 12.7, 28.575, 7.938], ["custom", custom_bore, custom_od, custom_w]];
BR = [for (b = BRG) if (b[0] == bearing) b][0];
CLAMP = mount_type == "clamp";
FLANGE = mount_type == "flange";
COVER = !CLAMP && retain == "cover";
LM = clamp_for == "lm6" ? [12, 19] : clamp_for == "lm8" ? [15, 24] : clamp_for == "lm10" ? [19, 29] : clamp_for == "lm12" ? [21, 30] : undef;
D = CLAMP ? (is_undef(LM) ? rod_d : LM[0]) : BR[2];        // what sits in the hole
BW = CLAMP ? 0 : BR[3];
HOLE = D + bearing_fit;
// screws: [clearance hole, washer or head Ø, name]
SC = screw == "m4" ? [4.5, 9, "M4"] : screw == "m5" ? [5.5, 10, "M5"] : screw == "m6" ? [6.6, 12, "M6"] : screw == "m8" ? [9, 16, "M8"] :
     screw == "n10" ? [5.3, 12.7, "#10"] : screw == "q1420" ? [6.9, 16, "1/4\"-20"] : [8.5, 17.5, "5/16\""];
LIP_D = CLAMP ? 0 : D - 2 * max(0.9, (D - BR[1]) * 0.12);  // the lip only touches the bearing's outer ring
LIP_T = 1.8;
CV_SD = 2.6;                                               // the cover's M3 screws cut their own thread
WL = COVER ? max(wall, 8) : wall;
R = HOLE / 2 + WL;
CV_R = HOLE / 2 + 4;                                       // cover screw circle
PROUD = 0.2;                                               // with a cover, the bearing stands this proud so the cover clamps it
POCKET = BW - (COVER ? PROUD : 0);
// clamp screw: [clearance, nut across flats, nut height, head Ø, name]
CS = D <= 8 ? [3.4, 5.5, 2.4, 6, "M3"] : D <= 16 ? [4.5, 7, 3.2, 7.5, "M4"] : [5.5, 8, 4.7, 9, "M5"];
DEPTH = CLAMP ? max(is_undef(LM) ? 0 : LM[1], SC[1] + 2, CS[1] + 5) : max(POCKET + LIP_T, FLANGE ? base_t + 2 : SC[1] + 2);
CH_MIN = ceil(HOLE / 2 + max(3, min(base_t, WL)));
CH = max(shaft_h, CH_MIN);
SL = slotted && !FLANGE ? 6 : 0;                           // slot travel
BX = R + SC[1] / 2 + 2.5 + SL / 2;                         // screw center, from the shaft
HALF = BX + SL / 2 + SC[1] / 2 + 1;
CS_Y = CH + HOLE / 2 + 1.5 + CS[0] / 2;
TOP_Y = CLAMP ? CS_Y + CS[3] / 2 + 1.5 : CH + R;
FR = R + SC[1] / 2 + 1.5;                                  // flange: screw distance from the shaft
FHALF = flange_screws == 4 ? FR / sqrt(2) + SC[1] / 2 + 1 : FR + SC[1] / 2 + 1;
function r2(x) = round(x * 100) / 100;

// the block from the side; it prints lying on this face
module side_2d() {
    offset(r = -2) offset(r = 2) {
        translate([-HALF, 0]) rect([2 * HALF, base_t], rounding = [1.5, 1.5, 0, 0], anchor = FRONT + LEFT);
        if (CLAMP) translate([0, TOP_Y / 2]) rect([2 * R, TOP_Y], rounding = [2, 2, 0, 0]);
        else hull() { translate([0, CH]) circle(r = R); translate([0, 0.5]) square([2 * R, 1], center = true); }
    }
}
module cover_holes(h, d) for (a = [90, 210, 330]) rotate(a) translate([CV_R, 0, 0]) cylinder(d = d, h = h, $fn = 24);
// bearing pocket from the top (the open side while printing), with the lip at the bottom
module pocket() {
    translate([0, 0, -1]) cylinder(d = LIP_D, h = DEPTH + 2);
    translate([0, 0, DEPTH - POCKET]) cylinder(d = HOLE, h = POCKET + 1);
    translate([0, 0, DEPTH - 0.6]) cylinder(d1 = HOLE, d2 = HOLE + 1.2 + eps, h = 0.6 + eps);
    if (COVER) translate([0, 0, DEPTH - min(10, DEPTH - 1)]) cover_holes(20, CV_SD);
}
module block() {
    difference() {
        linear_extrude(DEPTH) side_2d();
        if (CLAMP) {
            translate([0, CH, -1]) cylinder(d = HOLE, h = DEPTH + 2);
            translate([-1, CH, -1]) cube([2, TOP_Y, DEPTH + 2]);
            // clamp screw, side to side, with a nut pocket on the left
            translate([0, CS_Y, DEPTH / 2]) rotate([0, 0, 90]) teardrop(d = CS[0], h = 2 * R + 2, cap_h = CS[0] / 2 + 0.3);
            translate([-R - 1, CS_Y, DEPTH / 2]) rotate([0, 90, 0]) cylinder(d = (CS[1] + 0.3) / cos(30), h = CS[2] + 1.3, $fn = 6);
        } else translate([0, CH, 0]) pocket();
        // base screws
        for (sx = [-1, 1]) hull() for (e = SL > 0 ? [-1, 1] : [0])
            translate([sx * BX + e * SL / 2, base_t / 2, DEPTH / 2]) teardrop(d = SC[0], h = base_t + 8, cap_h = SC[0] / 2 + 0.3);
    }
}
module flange_mount() {
    difference() {
        union() {
            linear_extrude(base_t) {
                if (flange_screws == 4) rect(2 * FHALF, rounding = SC[1] / 2 + 1);
                else hull() { circle(r = R - 1); for (sx = [-1, 1]) translate([sx * FR, 0]) circle(r = SC[1] / 2 + 1); }
            }
            cylinder(r = R, h = DEPTH);
        }
        pocket();
        for (a = flange_screws == 4 ? [45 : 90 : 359] : [0, 180]) rotate(a) translate([FR, 0, -1]) cylinder(d = SC[0], h = base_t + 2, $fn = 48);
    }
}
module cover_plate() difference() {
    cylinder(r = R, h = 3);
    translate([0, 0, -1]) cylinder(d = LIP_D, h = 5);
    translate([0, 0, -1]) cover_holes(5, 3.4);
    translate([0, 0, 1.2]) for (a = [90, 210, 330]) rotate(a) translate([CV_R, 0, 0]) cylinder(d1 = 3.4, d2 = 7, h = 1.8 + eps, $fn = 24);
}

// ------------------------------------------------------------------ plate
PY = (FLANGE ? 2 * max(FHALF, R) : TOP_Y) + 6;
PY2 = max(PY, 2 * R + 4);
for (i = [0 : quantity - 1]) translate([0, i * PY2, 0]) {
    if (FLANGE) flange_mount(); else block();
    if (COVER) translate([(FLANGE ? FHALF : HALF) + R + 5, FLANGE ? 0 : R, 0]) cover_plate();
}
if (!FLANGE) for (sx = [-1, 1]) echo(str("[ACCESS] ", sx * BX, ",", base_t, ",", DEPTH / 2, ",0,1,0"));

// ------------------------------------------------------------------ messages
NAME = FLANGE ? "Flange_Mount" : CLAMP ? "Clamp" : "Pillow_Block";
echo(str("[PARTS] ", str_join(concat([for (i = [1 : quantity]) str(NAME, quantity > 1 ? str("_", i) : "")], COVER ? [for (i = [1 : quantity]) str("Cover", quantity > 1 ? str("_", i) : "")] : []), ",")));
HOLDS = CLAMP ? (is_undef(LM) ? str(r2(rod_d), " mm rod") : str(clamp_for == "lm6" ? "LM6UU" : clamp_for == "lm8" ? "LM8UU" : clamp_for == "lm10" ? "LM10UU" : "LM12UU", " linear bearing"))
              : str(bearing == "custom" ? "" : str(bearing, " "), "bearing, ", r2(BR[1]), " × ", r2(BR[2]), " × ", r2(BR[3]), " mm");
echo(str("[SPEC] ", FLANGE ? "Flange mount" : CLAMP ? "Split clamp" : "Pillow block", " for a ", HOLDS, "  |  ",
    FLANGE ? str(flange_screws, " × ", SC[2], " screws, ", r2(flange_screws == 4 ? FR * sqrt(2) : 2 * FR), " mm apart  |  ", r2(DEPTH), " mm deep")
           : str("Shaft center ", r2(CH), " mm above the surface  |  2 × ", SC[2], " screws, ", r2(2 * BX), " mm apart", SL > 0 ? str(" (slots: ± ", SL / 2, " mm)") : "", "  |  ", r2(DEPTH), " mm deep, ", r2(2 * HALF), " mm long")));
if (!CLAMP) echo("[SPEC] Push on the bearing's outer ring only (a socket the same size works). If it won't start, use a looser fit.");
if (!FLANGE && shaft_h > 0 && shaft_h < CH_MIN) echo(str("[SPEC] WARNING: The shaft can't sit that low with this size: using ", CH_MIN, " mm."));
if (COVER && wall < WL) echo(str("[SPEC] The wall is ", WL, " mm so the cover's screws have room."));
if (!CLAMP && BR[2] <= BR[1] + 3) echo("[SPEC] WARNING: The bearing's outside diameter must be bigger than its bore. Check the custom sizes.");
if (!CLAMP) echo(str("[BOM] ", quantity, "|", bearing == "custom" ? "Bearing" : str(bearing, bearing == "R4" || bearing == "R6" || bearing == "R8" ? "-2RS" : "-2RS"), " ball bearing, ", r2(BR[1]), " × ", r2(BR[2]), " × ", r2(BR[3]), " mm|buy|||"));
else if (!is_undef(LM)) echo(str("[BOM] ", quantity, "|", HOLDS, "|buy|||"));
if (CLAMP) {
    echo(str("[BOM] ", quantity, "|", CS[4], " × ", ceil((2 * R + 2) / 5) * 5, " mm screw (clamp)|buy|||"));
    echo(str("[BOM] ", quantity, "|", CS[4], " hex nut|buy|Goes in the pocket on the side||"));
}
if (COVER) echo(str("[BOM] ", 3 * quantity, "|M3 × 10 mm countersunk screw (cover)|buy|Cuts its own thread||"));
echo(str("[BOM] ", quantity * (FLANGE ? flange_screws : 2), "|", SC[2], " screw, at least ", base_t + 10, " mm long, + washer|buy|Length depends on what you mount it to||"));
