// @title French Cleat Storage
// @group Storage & Organization
// Wall rails with a 45° top edge, and hooks, shelves, tool racks, bins and blank plates that hang on them.
// Lift a part off and move it anywhere along the rail. Also fits wooden 45° cleats. No supports.
include <BOSL2/std.scad>
include <lib/hf_text.scad>
include <lib/hf_cleat.scad>

/* [1. Part] */
// Part [rail:Wall Rail — Screws to the Wall, hook:Hook, shelf:Shelf or Tool Rack, bin:Bin (Slides Into Its Own Hangers), plate:Blank Plate — Screw Your Own Things to It]
part = "rail";

// Cleat Thickness (mm) — Use the Same for Every Part, or Match Your Wooden Cleats [9.5:9.5 mm (3/8"), 12:12 mm (Default, for Printed Rails), 12.7:12.7 mm (1/2"), 15:15 mm, 18:18 mm Plywood, 19.05:19 mm (3/4" Board)]
cleat_t = 12;

// How Many to Print [1:1, 2:2, 3:3, 4:4, 6:6]
quantity = 1;

/* [2. Wall Rail] */
// Rail Length (mm) [100:100 mm, 150:150 mm, 200:200 mm (Default), 250:250 mm, 300:300 mm] @show_if(part=rail)
rail_len = 200;

// Rail Height (mm) [35:35 mm, 40:40 mm (Default), 50:50 mm, 60:60 mm] @show_if(part=rail)
rail_h = 40;

// Most Space Between Wall Screws (mm) [50:50 mm, 75:75 mm, 100:100 mm (Default), 150:150 mm] @show_if(part=rail)
screw_gap = 100;

// Wall Screw Size [s8:#8 / M4 (Default), s10:#10 / M5, q14:1/4" / M6] @show_if(part=rail|plate)
screw = "s8";

/* [3. Hook] */
// Arm Length (mm) [25:25 mm, 40:40 mm, 60:60 mm (Default), 80:80 mm, 100:100 mm, 150:150 mm] @show_if(part=hook)
arm_len = 60;

// Hook Width (mm) [12:12 mm, 16:16 mm, 20:20 mm (Default), 30:30 mm, 40:40 mm] @show_if(part=hook)
hook_w = 20;

// Tip Height (mm) — Keeps Things From Sliding Off [0:0 (None), 8:8 mm, 15:15 mm (Default), 25:25 mm] @show_if(part=hook)
tip_h = 15;

/* [4. Shelf, Bin or Plate Size] */
// Width (mm) [50:50 mm, 80:80 mm, 100:100 mm, 120:120 mm (Default), 150:150 mm, 200:200 mm, 250:250 mm] @show_if(part=shelf|bin|plate)
width = 120;

// Depth, Out From the Rail (mm) [40:40 mm, 60:60 mm, 80:80 mm (Default), 100:100 mm, 120:120 mm, 150:150 mm] @show_if(part=shelf|bin)
depth = 80;

// Bin Height (mm) [30:30 mm, 40:40 mm, 60:60 mm (Default), 80:80 mm, 100:100 mm] @show_if(part=bin)
bin_h = 60;

// Bin Wall Thickness (mm) [1.6:1.6 mm, 2:2 mm (Default), 3:3 mm] @show_if(part=bin)
bin_wall = 2;

// Openings in the Shelf [none:None — Plain Shelf, round:Round Holes (Screwdrivers, Cans), slot:Slots (Pliers, Scissors), u_slot:Open-Front Slots (Hammers, Wrenches, Drills)] @show_if(part=shelf)
openings = "none";

// Number of Openings (0 = as Many as Fit) [0:0 (Automatic), 1:1, 2:2, 3:3, 4:4, 5:5, 6:6, 8:8] @show_if(part=shelf, openings=round|slot|u_slot)
count = 0;

// Opening Size — Hole Diameter or Slot Width (mm) [8:8 mm, 10:10 mm, 14:14 mm (Default), 20:20 mm, 25.4:25.4 mm (1"), 32:32 mm, 40:40 mm, 68:68 mm (Spray Can)] @show_if(part=shelf, openings=round|slot|u_slot)
hole = 14;

/* [5. Fit] */
// Room Where the Bin Slides Into Its Hangers (mm per Side) [0.1:0.1 mm (Snug), 0.2:0.2 mm (Default), 0.3:0.3 mm (Easy)] @show_if(part=bin) @fit(free)
slide_fit = 0.2;

/* [6. Label on the Bin] */
// Label (Empty = None) @show_if(part=bin)
label = "";

// Label Style @show_if(part=bin) [inlay:Inlaid Flush (Two Colors), raised:Raised (Two Colors, or One), engraved:Engraved (One Color)]
text_style = "raised";

// Icon / Logo With the Label @show_if(part=bin) [none:None, lightning:⚡ Lightning, warning:⚠️ Warning, bulb:Light Bulb, arrow:Arrow, check:✓ Check Mark, home:House, star:Star, heart:Heart, logo:Your Logo (SVG)]
icon = "none";

// Icon on the Left @show_if(part=bin, icon=!none)
icon_left = true;

// Icon on the Right @show_if(part=bin, icon=!none)
icon_right = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(part=bin, icon=logo)
logo_file = "";

/* [Hidden] */
logo_path = "";
color_part = "all";
$fn = 48;
eps = 0.01;
T = cleat_t;
RH = max(rail_h, T + 18);
SC = screw == "s8" ? [4.5, 9.4, "#8 / M4"] : screw == "s10" ? [5.5, 11, "#10 / M5"] : [6.8, 13.4, "1/4\" / M6"];   // [hole, countersunk head, name]
function r1(x) = round(x * 10) / 10;

// ---- rail: front face down, so the bevel leans inward
RN = max(2, ceil((rail_len - 30) / max(20, screw_gap)) + 1);
RX = rail_len < 45 ? [0] : [for (i = [0 : RN - 1]) -rail_len / 2 + 15 + i * (rail_len - 30) / (RN - 1)];
module csk(depth) {            // countersunk hole, head at z = 0
    translate([0, 0, -1]) cylinder(d = SC[0], h = depth + 2);
    translate([0, 0, -eps]) cylinder(d1 = SC[1], d2 = SC[0], h = (SC[1] - SC[0]) / 2);
}
module rail() difference() {
    hfc_front_down(rail_len, T) polygon(hfc_rail_pts(T, RH));
    for (x = RX) translate([x, -T - (RH - T) / 2, 0]) csk(T);
}

// ---- hook: an outline lying on its side, layers along the arm
SP = 10;                       // spine thickness
DROP = 52;                     // spine length below the rail's top edge
AR = max(12, min(26, 8 + arm_len * 0.12));      // arm height at the spine
module hook() linear_extrude(hook_w) {
    polygon(hfc_hook_pts(T, 1));
    difference() {
        offset(r = -5) offset(r = 5) {
            translate([T, -DROP]) square([SP, DROP + HFC_NECK]);
            hull() { translate([T + SP / 2, -DROP]) square([1, AR]); translate([T + SP + arm_len - 4, -DROP + AR - 4]) circle(r = 4); translate([T + SP + arm_len - 4, -DROP + AR - 6]) circle(r = 4); }
            if (tip_h > 0) hull() for (z = [0, tip_h]) translate([T + SP + arm_len - 4, -DROP + AR - 4 + z]) circle(r = 4);
        }
        translate([T - 20, -DROP - 1]) square([20, 200]);
    }
}

// ---- shelf: upside down, top face on the bed. Coordinates: y from the wall, z down from the shelf's top
ST = 6;
SPT = 5;                       // back plate thickness
SPH = 58;                      // back plate height
GT = 5;                        // side ribs
HOLE = min(hole, depth - SPT - 8, width - 2 * GT - 6);
FITS = max(1, floor((width - 2 * GT - 2) / (HOLE + 7)));
NO = openings == "none" ? 0 : count > 0 ? min(count, FITS) : FITS;
OP = NO > 0 ? (width - 2 * GT - 2) / NO : 0;
OC = T + SPT + (depth - SPT) / 2;
RIBS = concat([-width / 2 + GT / 2 + 0.4, width / 2 - GT / 2 - 0.4], width < 110 ? [] : NO == 0 ? [0] : OP - HOLE < GT + 2 ? [] : [NO % 2 == 0 ? 0 : OP / 2]);
module opening() {
    if (openings == "round") translate([0, OC]) circle(d = HOLE, $fn = 72);
    else if (openings == "slot") hull() for (s = [-1, 1]) translate([0, OC + s * max(0, (depth - SPT - 12 - HOLE) / 2)]) circle(d = HOLE);
    else hull() { translate([0, T + SPT + 5 + HOLE / 2]) circle(d = HOLE); translate([0, T + depth + HOLE]) circle(d = HOLE); }
}
module shelf() {
    translate([-width / 2, 0, 0]) linear_extrude(ST) difference() {
        translate([0, T + 2]) rect([width, depth - 2], rounding = [4, 4, 0, 0], anchor = FRONT + LEFT);
        if (NO > 0) for (i = [0 : NO - 1]) translate([width / 2 + (i - (NO - 1) / 2) * OP, 0]) opening();
    }
    // hook and back plate in one outline, then the ribs. Each sits a hair inside the last: faces that only almost
    // line up (rounding, at sizes like 101.6) leave the model open.
    translate([-width / 2 + 0.15, 0, 0]) rotate([90, 0, 90]) linear_extrude(width - 0.3)
        polygon([[HFC_GAP, 0], [T + SPT, 0], [T + SPT, SPH], [T, SPH], [T, HFC_NECK], [HFC_GAP + 1.5, HFC_NECK + T - HFC_GAP - 1.5], [HFC_GAP, HFC_NECK + T - HFC_GAP - 1.5]]);
    for (x = RIBS) translate([x - GT / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(GT)
        polygon([[T + 3, 1], [T + 3, SPH - 1], [T + SPT + 1, SPH - 1], [T + depth - 5, ST + 3], [T + depth - 5, 1]]);
}

// ---- bin: upright, dovetail ridges on the back, front at y = 0
RXB = hfc_ridge_x(width);
LINES = hf_lines(label);
ART = part == "bin" && hf_has_art(LINES, icon, logo_path);
module bin() {
    difference() {
        translate([0, depth / 2, 0]) cuboid([width, depth, bin_h], rounding = 3, edges = "Z", anchor = BOTTOM);
        translate([0, (bin_wall + depth - 3) / 2, 2.4]) cuboid([width - 2 * bin_wall, depth - 3 - bin_wall, bin_h], rounding = 2, edges = "Z", anchor = BOTTOM);
    }
    for (x = RXB) translate([x, depth, 0]) hfc_ridge(hfc_ridge_h(bin_h));
}
module bin_art() if (ART) rotate([90, 0, 0]) hf_apply_text(text_style, 0.6, 0, color_part) {
    rotate([-90, 0, 0]) bin();
    translate([0, bin_h / 2]) hf_art_2d(LINES, width - 12, min(bin_h - 8, 22), "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, false, false, 0, logo_path);
} else if (color_part != "Text") bin();

// ---- blank plate: front face down; screws go in from behind, heads flush
PT = 6;
PH = 60;
PX = width < 60 ? [0] : [-width / 2 + 12, width / 2 - 12];
PZ = [-T - 6, HFC_NECK - PH + 9];           // below the hook's tip, so a screwdriver gets straight in
module plate() difference() {
    hfc_front_down(width, T + PT) { polygon(hfc_hook_pts(T, 1)); translate([T, HFC_NECK - PH]) square([PT, PH]); }
    for (x = PX, z = PZ) translate([x, z, PT]) mirror([0, 0, 1]) csk(PT);
}

// ------------------------------------------------------------------ plate
STEP = part == "rail" ? RH + 6 : part == "hook" ? DROP + HFC_NECK + 6 : part == "shelf" ? T + depth + 6 : part == "bin" ? max(depth + 10, HFC_H * 1 + 6) : PH + 6;
for (i = [0 : quantity - 1]) translate([0, i * STEP, 0]) {
    if (part == "rail") rail();
    else if (part == "hook") hook();
    else if (part == "shelf") shelf();
    else if (part == "plate") plate();
    else {
        bin_art();
        if (color_part != "Text") for (k = [0 : len(RXB) - 1]) translate([width / 2 + 6 + HFC_W / 2 + k * (HFC_W + 5), HFC_H - HFC_NECK, 0]) hfc_hanger(T, slide_fit);
    }
}
if (part == "rail") for (i = [0 : quantity - 1], x = RX) echo(str("[ACCESS] ", x, ",", i * STEP - T - (RH - T) / 2, ",0,0,0,-1"));
if (part == "plate") for (i = [0 : quantity - 1], x = PX, z = PZ) echo(str("[ACCESS] ", x, ",", i * STEP + z, ",", PT, ",0,0,1"));

// ------------------------------------------------------------------ messages
if (hf_two_color(text_style, ART)) echo("[COLORS] Base,Text");
NAME = part == "rail" ? "Rail" : part == "hook" ? "Hook" : part == "shelf" ? "Shelf" : part == "bin" ? "Bin" : "Plate";
function num(n, i) = quantity * n > 1 ? str("_", i) : "";
echo(str("[PARTS] ", str_join(concat([for (i = [1 : quantity]) str(NAME, num(1, i))],
    part == "bin" ? [for (k = [0 : len(RXB) - 1], i = [0 : quantity - 1]) str("Hanger", num(len(RXB), k * quantity + i + 1))] : []), ",")));
if (part == "rail") echo(str("[SPEC] Wall rail, ", r1(rail_len), " × ", r1(RH), " × ", r1(T), " mm  |  ", len(RX), " × ", SC[2], " screws", len(RX) > 1 ? str(", ", r1(RX[1] - RX[0]), " mm apart") : ""));
if (part == "rail") echo(str("[SPEC] Mount it with the sloped edge up and the groove against the wall. Leave ", r1(T + HFC_NECK + 3), " mm free above it so parts can lift off."));
if (part == "hook") echo(str("[SPEC] Hook for a ", r1(T), " mm cleat  |  Arm ", r1(arm_len), " mm, ", r1(hook_w), " mm wide"));
if (part == "shelf") echo(str("[SPEC] ", NO > 0 ? str("Tool rack, ", NO, NO == 1 ? " opening, " : " openings, ", r1(HOLE), " mm") : "Shelf", " for a ", r1(T), " mm cleat  |  ", r1(width), " × ", r1(depth), " mm  |  Prints upside down"));
if (part == "bin") echo(str("[SPEC] Bin for a ", r1(T), " mm cleat  |  Outside: ", r1(width), " × ", r1(depth), " × ", r1(bin_h), " mm  |  Inside: ", r1(width - 2 * bin_wall), " × ", r1(depth - 3 - bin_wall), " × ", r1(bin_h - 2.4), " mm"));
if (part == "bin") echo(str("[SPEC] Slide the bin down into ", len(RXB) == 1 ? "its hanger" : "both hangers", ", then hang it on the rail. Add a drop of glue if you want them to stay together."));
if (part == "plate") echo(str("[SPEC] Blank plate for a ", r1(T), " mm cleat  |  ", r1(width), " × ", PH, " × ", PT, " mm  |  ", len(PX) * 2, " × ", SC[2], " screws, put in from behind"));
if (part == "rail" && rail_h < RH) echo(str("[SPEC] WARNING: That rail is too low for a ", r1(T), " mm cleat: using ", r1(RH), " mm."));
if (part == "shelf" && NO > 0 && HOLE < hole) echo(str("[SPEC] WARNING: The opening is too big for this shelf: using ", r1(HOLE), " mm."));
if (part == "shelf" && count > NO && openings != "none") echo(str("[SPEC] WARNING: Only ", NO, NO == 1 ? " opening fits." : " openings fit."));
if ((part == "hook" && arm_len > 100) || ((part == "shelf" || part == "bin") && depth > 120)) echo("[SPEC] WARNING: Weight this far from the wall pulls hard on the rail. Keep the load light, or screw the rail into studs.");
if (part == "rail") echo(str("[BOM] ", quantity * len(RX), "|", SC[2], " countersunk wood screw, at least ", ceil((T + 25) / 5) * 5, " mm long|buy|Put them into studs, or use wall anchors||"));
if (part == "plate") echo(str("[BOM] ", quantity * len(PX) * 2, "|", SC[2], " countersunk screw|buy|Length depends on what you attach||"));
