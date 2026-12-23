// @title Small Board Cases (ESP32, Pico…)
// @group Electrical, Cable & Enclosures
// Snap-shut cases for small boards that have no screw holes to use: ESP32, D1 mini, Raspberry Pi Pico, Arduino Nano and
// XIAO, or any board you measure. The board rests on two rails and the lid keeps it down. No screws, no supports.
include <BOSL2/std.scad>
include <lib/hf_text.scad>

/* [1. Board] */
// Board — Copies Vary, So Measure Yours [devkit30:ESP32 DevKit V1, 30 Pins (51.5 × 28.3), devkitc:ESP32-DevKitC, 38 Pins (54.4 × 27.9), s3:ESP32-S3-DevKitC-1 (69.2 × 25.4), c6:ESP32-C6-DevKitC-1 (57.9 × 25.4), d1mini:D1 Mini / C3 Mini / S3 Mini (34.3 × 25.6), pico:Raspberry Pi Pico (51 × 21), nano:Arduino Nano (43.2 × 17.8), xiao:Seeed XIAO (21 × 17.8), custom:Any Other Board — Measure It]
board = "devkit30";

// Board Length From the USB End, Antenna Included (mm) [22.5:22.5 mm, 30:30 mm, 40:40 mm, 48:48 mm, 50:50 mm, 58:58 mm, 65:65 mm] @show_if(board=custom)
board_l = 48;

// Board Width (mm) [18:18 mm, 21:21 mm, 23:23 mm, 26:26 mm, 28:28 mm, 31:31 mm] @show_if(board=custom)
board_w = 26;

// Two USB Ports Side by Side @show_if(board=custom)
two_usb = false;

/* [2. Room Inside] */
// Room Under the Board (mm) — for the Pins [3:3 mm (No Pins), 10:10 mm (Pins Soldered On — Default), 22:22 mm (Pins With Jumper Wires Plugged On)]
under = 10;

// Room Above the Board (mm) [6:6 mm (Low), 8:8 mm (Default), 14:14 mm (Pins Facing Up), 22:22 mm (Jumper Wires on Top)]
over = 8;

// Extra Length for Wires or a Sensor (mm) [0:0 (None), 10:10 mm, 20:20 mm, 40:40 mm]
extra_l = 0;

/* [3. Case] */
// Wall Thickness (mm) [1.6:1.6 mm, 2:2 mm (Default), 2.4:2.4 mm]
wall = 2;

// Cable Hole at the Far End (mm, 0 = None) [0:0 (None), 4:4 mm, 6:6 mm (Default), 8:8 mm]
cable_hole = 6;

// Cooling Slots in the Lid
vents = true;

// Screw Ears on the Ends
ears = false;

/* [4. Fit] */
// Room Around the Board (mm per Side) [0.2:0.2 mm, 0.4:0.4 mm (Default), 0.7:0.7 mm (Loose)] @fit(free)
clearance = 0.4;

// How Tight the Lid Snaps (mm) [0.2:0.2 mm (Easy), 0.3:0.3 mm (Default), 0.45:0.45 mm (Tight)]
snap = 0.3;

/* [5. Lid Text] */
// Text on the Lid (Empty = None)
label = "";

// Lid Text Style — the Lid Prints Outside-Face Down [face_down:Flush Two-Color (Printed Text-First), engraved_bottom:Engraved (One Color)]
text_style = "engraved_bottom";

// Icon / Logo With the Text [none:None, lightning:⚡ Lightning, warning:⚠️ Warning, power:⏻ Power, bulb:Light Bulb, home:House, star:Star, heart:Heart, logo:Your Logo (SVG)]
icon = "none";

// Icon on the Left @show_if(icon=!none)
icon_left = true;

// Icon on the Right @show_if(icon=!none)
icon_right = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(icon=logo)
logo_file = "";

/* [Hidden] */
logo_path = "";
color_part = "all";
$fn = 48;
eps = 0.01;
// [length with antenna, width, two USB ports, name]. Sizes: Espressif's KiCad footprints and board drawings, Wemos's docs, NopSCADlib.
BD = board == "devkit30" ? [51.5, 28.3, false, "ESP32 DevKit V1"] : board == "devkitc" ? [54.4, 27.9, false, "ESP32-DevKitC"] : board == "s3" ? [69.2, 25.4, true, "ESP32-S3-DevKitC-1"] :
     board == "c6" ? [57.9, 25.4, true, "ESP32-C6-DevKitC-1"] : board == "d1mini" ? [34.3, 25.6, false, "D1 mini size board"] : board == "pico" ? [51, 21, false, "Raspberry Pi Pico"] :
     board == "nano" ? [43.2, 17.8, false, "Arduino Nano"] : board == "xiao" ? [21, 17.8, false, "Seeed XIAO"] : [max(12, board_l), max(12, board_w), two_usb, "board"];
PCB_T = 1.6;
FL = 2;                                     // floor and lid thickness
IL = BD[0] + 2 * clearance + max(0, extra_l);
IW = BD[1] + 2 * clearance;
OL = IL + 2 * wall;
OW = IW + 2 * wall;
ZB = FL + under;                            // the board's underside
H = ZB + PCB_T + over;                      // height of the case without its lid
BC = -IL / 2 + clearance + BD[0] / 2;       // the board's center: the USB end is at -x
UW = BD[2] ? 26.5 : 13.5;                   // opening for the plug's plastic body, not just the socket
UH = 9;
UZ = ZB + PCB_T + 1.6 - UH / 2;             // its bottom edge
UB = max(UZ, FL + 0.6);
LIP = 3;                                    // lid lip height
LT = 1.2;                                   // lid lip thickness
LC = 0.15;                                  // lid lip to wall
RAIL_IN = min(3.5, IW / 2 - 3.5);           // support rails: this far in from the board's edge, inside the pins
KEEP = max(1, over - 0.4);                  // the lid's fingers reach down to just above the board
LINES = hf_lines(label);
ART = hf_has_art(LINES, icon, logo_path);
function r1(x) = round(x * 10) / 10;

module ridge(len, r) rotate([0, 90, 0]) rotate(45) cube([r * sqrt(2), r * sqrt(2), len], center = true);
SL = IL * 0.5;                              // snap ridge length
SZ = H - LIP * 0.55;                        // its height in the case
module case_body() difference() {
    union() {
        translate([0, 0, 0]) cuboid([OL, OW, H], rounding = 2.5, edges = "Z", anchor = BOTTOM);
        if (ears) difference() {
            cuboid([OL + 22, 14, 3], rounding = 3, edges = "Z", anchor = BOTTOM);
            for (s = [-1, 1]) translate([s * (OL / 2 + 5.5), 0, -1]) cylinder(d = 4.3, h = 6);
        }
    }
    difference() {
        translate([0, 0, FL]) cuboid([IL, IW, H], rounding = 0.8, edges = "Z", anchor = BOTTOM);
        // two rails under the board, between its rows of pins
        for (s = [-1, 1]) translate([BC, s * (BD[1] / 2 - RAIL_IN - 0.75), FL - 1]) cuboid([max(6, BD[0] - 9), 1.5, under + 1], anchor = BOTTOM);
    }
    // USB opening, corners sloped at the top
    translate([-OL / 2 + wall / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(wall + 2, center = true) {
        t = UZ + UH; c = 2;
        polygon([[-UW / 2, UB], [UW / 2, UB], [UW / 2, t - c], [UW / 2 - c, t], [-UW / 2 + c, t], [-UW / 2, t - c]]);
    }
    if (cable_hole > 0) translate([OL / 2 - wall / 2, 0, CZ]) rotate(90) teardrop(d = CD, h = wall + 2, cap_h = CD / 2 + 0.3);
    // grooves the lid snaps into, and a notch to pry it open
    for (s = [-1, 1]) translate([0, s * (IW / 2 - 0.03), SZ]) ridge(SL + 1, snap + 0.18);
    translate([OL / 2, 0, H]) cuboid([2 * wall - 1.2, 10, 1.6]);
}
CD = min(cable_hole, H - LIP - FL - 2);
CZ = max(FL + 1 + CD / 2, min(FL + under / 2, H - LIP - 1 - CD / 2));

// the lid, outside face down
module lid_body() difference() {
    union() {
        cuboid([OL, OW, FL], rounding = 2.5, edges = "Z", anchor = BOTTOM);
        difference() {
            translate([0, 0, FL - 0.5]) cuboid([IL - 2 * LC, IW - 2 * LC, LIP + 0.5], rounding = 0.7, edges = "Z", anchor = BOTTOM);
            translate([0, 0, FL - 1]) cuboid([IL - 2 * LC - 2 * LT, IW - 2 * LC - 2 * LT, LIP + 3], anchor = BOTTOM);
            // keep the lip clear of the plug opening
            translate([-IL / 2, 0, FL + max(0, H - UZ - UH - 0.5)]) cuboid([8, UW + 1.5, 20], anchor = BOTTOM);
        }
        for (s = [-1, 1]) intersection() {
            translate([0, s * (IW / 2 - LC - 0.03), FL + H - SZ]) ridge(SL, snap + LC + 0.03);
            translate([0, 0, FL]) cuboid([IL + 2, IW + 2, LIP], anchor = BOTTOM);
        }
        // fingers that keep the board down, along its long edges
        for (sx = [-1, 1], s = [-1, 1]) translate([BC + sx * BD[0] * 0.25, s * (IW / 2 - LC - 0.78), FL - 0.5]) cuboid([5, 1.4, KEEP + 0.5], anchor = BOTTOM);
    }
    if (vents) for (x = [-IL * 0.32 : 5 : IL * 0.32 + eps]) translate([x, ART ? -IW * 0.24 : 0, 0]) cuboid([2, IW * (ART ? 0.3 : 0.6), 20]);
}

if (color_part != "Text") translate([-OL / 2 - (ears ? 11 : 0) - 4, 0, 0]) case_body();
translate([OL / 2 + 4, 0, 0]) hf_apply_text(ART ? text_style : "none", 0.6, 0, color_part) {
    lid_body();
    translate([0, vents ? IW * 0.2 : 0]) hf_art_2d(LINES, IL - 6, vents ? IW * 0.36 : IW * 0.6, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, false, false, 0, logo_path);
}
if (ears) for (s = [-1, 1]) echo(str("[ACCESS] ", -OL / 2 - 15 + s * (OL / 2 + 5.5), ",0,3,0,0,1"));

// ------------------------------------------------------------------ messages
if (hf_two_color(text_style, ART)) echo("[COLORS] Base,Text");
echo("[PARTS] Case,Lid");
echo(str("[SPEC] Board case: ", BD[3], ", ", r1(BD[0]), " × ", r1(BD[1]), " mm  |  Outside: ", r1(OL + (ears ? 22 : 0)), " × ", r1(OW), " × ", r1(H + FL), " mm  |  No screws needed"));
echo("[SPEC] Copies of these boards vary by a millimeter or more. Measure yours; if it differs, choose \"Any Other Board\".");
echo("[SPEC] To put the board in, tip its USB end into the opening first, then press the other end down. The end of the lid with the cut-away rim goes over the USB plug. Pry it off at the notch.");
if (cable_hole > 0 && CD < 2) echo("[SPEC] WARNING: There's no room for a cable hole in a case this low.");
else if (cable_hole > 0 && CD < cable_hole) echo(str("[SPEC] WARNING: The cable hole is too big for this case: using ", r1(CD), " mm."));
if (over < 6) echo("[SPEC] WARNING: With so little room above the board, the lid may press on the chip or the USB plug. Use at least 6 mm.");
if (ears) echo("[BOM] 2|#8 / M4 pan-head screw (ears)|buy|||");
