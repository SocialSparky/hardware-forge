// @title Hooks & Hangers
// @group Storage & Organization
// Wall and coat hooks, headphone hangers, over-door and under-shelf hooks, closet-rod brackets, shelf
// brackets and tool racks. Hooks print lying on their side: the outline is the same on every layer (no
// overhangs) and the layer lines follow the curve of the hook, which is the strong direction.
include <BOSL2/std.scad>

/* [1. What to Make] */
// Hanger Type [wall_hook:Wall Hook (J), coat_hook:Coat Hook (Two Arms), headphone:Headphone Hanger (Under a Desk), over_door:Over-the-Door Hook, under_shelf:Under-Shelf Hook (Clips on a Shelf Edge), rod_bracket:Closet-Rod End Flanges (Pair), shelf_bracket:Shelf Bracket, tool_rack:Tool / Screwdriver Rack]
hanger = "wall_hook";

// Material (Only for the Load Estimate) [pla:PLA, petg:PETG, abs:ABS / ASA, nylon:Nylon] @show_if(hanger=wall_hook|coat_hook|headphone|over_door|under_shelf|shelf_bracket)
material = "petg";

// Width — How Thick the Print Is (mm) [10:10 mm, 15:15 mm, 20:20 mm (Default), 25:25 mm, 30:30 mm, 40:40 mm] @show_if(hanger=wall_hook|coat_hook|headphone|over_door|under_shelf|shelf_bracket)
width = 20;

// Arm Thickness (mm) [4:4 mm, 5:5 mm, 6:6 mm (Default), 8:8 mm, 10:10 mm] @show_if(hanger=wall_hook|coat_hook|headphone|over_door|under_shelf|shelf_bracket)
thick = 6;

/* [2. Hook Shape] */
// Reach — How Far the Hook Sticks Out (mm) [20:20 mm, 30:30 mm, 40:40 mm (Default), 50:50 mm, 60:60 mm, 80:80 mm, 100:100 mm] @show_if(hanger=wall_hook|coat_hook|over_door|under_shelf)
reach = 40;

// Hook Curl Radius (mm) [6:6 mm, 8:8 mm, 10:10 mm (Default), 15:15 mm, 20:20 mm] @show_if(hanger=wall_hook|coat_hook|over_door|under_shelf)
curl = 10;

/* [3. Mounting] */
// How It Mounts [screws:2 Countersunk Screws, adhesive:Adhesive Strip (Flat Back, No Holes)] @show_if(hanger=wall_hook|coat_hook|tool_rack|headphone)
mount = "screws";

// Screw Size [3.5:#6 / M3.5, 4:#8 / M4 (Default), 5:#10 / M5] @show_if(hanger=wall_hook|coat_hook|headphone|tool_rack|rod_bracket|shelf_bracket, mount=screws)
screw_d = 4;

/* [4. Door, Shelf, Rod] */
// Door Thickness (mm) [35:35 mm (1-3/8" Interior), 40:40 mm, 44.5:44.5 mm (1-3/4" Exterior)] @show_if(hanger=over_door)
door_t = 35;

// Shelf Thickness (mm) [12.7:12.7 mm (1/2"), 15.9:15.9 mm (5/8"), 19:19 mm (3/4"), 25.4:25.4 mm (1")] @show_if(hanger=under_shelf)
shelf_t = 19;

// Rod Diameter [25.4:1" (25.4 mm), 31.75:1-1/4" (31.75 mm — Standard Closet Rod), 33.3:1-5/16" (33.3 mm), 25:25 mm, 32:32 mm] @show_if(hanger=rod_bracket)
rod_d = 31.75;

// Rod End Flanges (Screw to the Closet's End Walls) [set:Pair — One Closed + One Open-Top (Standard), closed:Closed Socket Only, open:Open-Top Socket Only] @show_if(hanger=rod_bracket)
rod_style = "set";

// Shelf Depth (mm) [100:100 mm (4"), 150:150 mm (6"), 200:200 mm (8"), 250:250 mm (10")] @show_if(hanger=shelf_bracket)
shelf_depth = 150;

/* [5. Tool Rack] */
// Number of Tool Slots [3:3, 4:4, 5:5, 6:6, 8:8, 10:10, 12:12] @show_if(hanger=tool_rack)
slots = 6;

// Slot Width — Tool Shaft (mm) [5:5 mm, 6:6 mm, 7:7 mm (Screwdrivers), 9:9 mm, 12:12 mm, 16:16 mm (Pliers / Files)] @show_if(hanger=tool_rack)
slot_w = 7;

// Slot Spacing (mm) [15:15 mm, 20:20 mm, 25:25 mm (Default), 30:30 mm, 40:40 mm] @show_if(hanger=tool_rack)
slot_pitch = 25;

/* [Hidden] */
$fn = 48;
eps = 0.01;
T = thick;
PT = max(5, T);                     // wall plate thickness
ADH = mount == "adhesive" && (hanger == "wall_hook" || hanger == "coat_hook" || hanger == "tool_rack" || hanger == "headphone");
// allowable bending stress (MPa) with layers along the hook, about half the material's strength
SIG = material == "pla" ? 22 : material == "petg" ? 18 : material == "abs" ? 18 : 22;
MAT = material == "pla" ? "PLA" : material == "petg" ? "PETG" : material == "abs" ? "ABS/ASA" : "nylon";
WOOD = screw_d < 3.8 ? "#6 / M3.5" : screw_d < 4.6 ? "#8 / M4" : "#10 / M5";
function load_n(L) = SIG * width * T * T / (6 * max(L, 1));     // N, at the hook's tip
function kg(n) = round(n / 9.81 * 10) / 10;
function hf_arc(c, r, a0, a1, step = 10) = [for (a = [a0 : (a1 > a0 ? step : -step) : a1]) c + r * [cos(a), sin(a)]];

// ------------------------------------------------------------------ 2D building blocks (profile in XY, y = up in use)
function fil(L) = min(10, L * 0.3);                                   // size of the fillet under an arm
function tip_y(y0, r) = y0 + r + r * sin(80) + T / 2;                   // top of a hook's curl
HEAD = screw_d + 1.5;                                                   // half a countersunk head + room for the driver
module hook_2d(x0, y0, L, r, fillet = true) {
    // arm out from (x0, y0) to the curl, then up and a little back: a J
    path = concat([[x0, y0]], hf_arc([x0 + L - r, y0 + r], r, -90, 80));
    stroke(path, width = T, endcaps = "round", $fn = 24);
    // fillet under the arm where it meets a wall plate (only where there's a plate face under it)
    if (fillet) polygon([[x0 - eps, y0 - T / 2 - fil(L)], [x0 - eps, y0], [x0 + fil(L), y0]]);
}
module plate_2d(y0, y1) { translate([-PT, y0]) square([PT, y1 - y0]); }

// Countersunk screw hole through the wall plate (axis along X, horizontal as printed): teardrop shank with
// its point up (+Z, the print direction) and a 45° countersink on the front face.
module plate_hole(y, z) {
    translate([-PT / 2, y, z]) rotate([0, 0, 90]) teardrop(d = screw_d + 0.4, h = PT + 2, $fn = 24);                      // axis along X, point up
    translate([eps, y, z]) rotate([0, -90, 0]) cylinder(d1 = screw_d * 2 + 0.6, d2 = screw_d + 0.4, h = screw_d * 0.5 + 0.3 + eps, $fn = 32);
}
module plate_holes(ys) { if (!ADH) for (y = ys) { plate_hole(y, width / 2); echo(str("[ACCESS] ", 0, ",", y, ",", width / 2, ",1,0,0")); } }

// ------------------------------------------------------------------ parts
// Wall hook screws: one above the top of the curl, one below the fillet, so a screwdriver has a straight shot
WH_TOP = tip_y(0, curl) + HEAD + 3;
WH_BOT = -(T / 2 + fil(reach)) - HEAD - 2;
module wall_hook() {
    difference() {
        linear_extrude(width) { plate_2d(WH_BOT - 8, WH_TOP + 8); hook_2d(0, 0, reach, curl); }
        plate_holes([WH_TOP, WH_BOT]);
    }
}
// Coat hook: one screw between the arms (above the lower curl, below the upper fillet), one above the upper curl
CH_UY = tip_y(0, curl) + HEAD * 2 + fil(reach * 0.6) + T / 2 + 6;     // height of the upper arm
CH_UR = max(6, curl * 0.7);
CH_MID = (tip_y(0, curl) + (CH_UY - T / 2 - fil(reach * 0.6))) / 2;
CH_TOP = tip_y(CH_UY, CH_UR) + HEAD + 3;
module coat_hook() {
    difference() {
        linear_extrude(width) {
            plate_2d(-T / 2 - fil(reach) - 4, CH_TOP + 8);
            hook_2d(0, 0, reach, curl);                    // long lower arm
            hook_2d(0, CH_UY, reach * 0.6, CH_UR);         // short upper arm
        }
        plate_holes([CH_TOP, CH_MID]);
    }
}
// Headphone hanger: the desk plate runs back from the drop (away from the saddle), and the screws sit
// there, with nothing under them; the saddle sags between the drop and a raised lip.
HP_DROP = 45; HP_SAD = 70; HP_R = 60; HP_TH = asin(HP_SAD / 2 / HP_R);
module headphone() {
    difference() {
        linear_extrude(width) {
            translate([-42, -PT]) square([42 + T / 2, PT]);                                   // desk plate (top), running back
            translate([-T / 2, -HP_DROP]) square([T, HP_DROP - PT + eps]);                  // drop
            // saddle: from the bottom of the drop to the lip, sagging in the middle
            stroke(hf_arc([HP_SAD / 2, -HP_DROP + HP_R * cos(HP_TH)], HP_R, -90 - HP_TH, -90 + HP_TH, 3), width = T, endcaps = "round", $fn = 24);
            hull() { translate([HP_SAD, -HP_DROP]) circle(d = T); translate([HP_SAD + 2, -HP_DROP + 9]) circle(d = T * 0.9); }   // lip
            polygon([[-T / 2 + eps, -PT - 12], [-T / 2 + eps, -PT], [-T / 2 - 12, -PT]]);    // fillet (back side)
            polygon([[T / 2 - eps, -PT - 12], [T / 2 - eps, -PT], [T / 2 + 12, -PT]]);       // fillet (front side)
        }
        // screws go up into the desk (axis along Y: horizontal as printed, teardrop), countersunk on the bottom
        if (!ADH) for (x = [-22, -36]) echo(str("[ACCESS] ", x, ",", -PT, ",", width / 2, ",0,-1,0"));
        if (!ADH) for (x = [-22, -36]) translate([x, -PT / 2, width / 2]) {
            teardrop(d = screw_d + 0.4, h = PT + 2, $fn = 24);
            translate([0, -PT / 2 - eps, 0]) rotate([-90, 0, 0]) cylinder(d1 = screw_d * 2 + 0.6, d2 = screw_d + 0.4, h = screw_d * 0.5 + 0.3, $fn = 32);
        }
    }
}
module over_door() {
    // U over the top of the door, a flat face down the back, the hook on the front
    lip = 25; drop = 60; g = door_t + 1;
    linear_extrude(width) {
        stroke([[-g - T / 2, -lip], [-g - T / 2, T / 2], [T / 2, T / 2], [T / 2, -drop]], width = T, endcaps = "round", $fn = 24);
        hook_2d(T / 2, -drop, reach, curl, fillet = false);
    }
}
module under_shelf() {
    // a C that slides onto the front edge of a shelf (snug), with the hook hanging below
    g = shelf_t + 0.4; depth = 30; drop = 30;
    linear_extrude(width) {
        stroke([[-depth, g + T / 2], [T / 2, g + T / 2], [T / 2, -drop]], width = T, endcaps = "round", $fn = 24);
        stroke([[-depth, -T / 2], [T / 2, -T / 2]], width = T, endcaps = "round", $fn = 24);
        translate([-depth + 3, g - 0.6]) circle(d = 2.4);               // grip bump inside the top jaw
        hook_2d(T / 2, -drop, reach, curl, fillet = false);
    }
}
// Closet-rod end flanges: they screw to the end walls of the closet facing each other. The closed one holds
// the rod's end all the way round; the open one has a slot at the top so the rod drops in. Each prints
// flat (wall side on the bed) with the socket standing up: no supports.
ROD_W = 4;                                        // socket wall
ROD_DEPTH = 16;                                   // how far the rod end sits in the socket
ROD_IN = rod_d + 1;
ROD_OUT = ROD_IN + 2 * ROD_W;
ROD_F = max(60, ROD_OUT + 30);                    // flange diameter
module rod_flange(open) {
    ft = 5;
    difference() {
        union() {
            cyl(d = ROD_F, h = ft, chamfer2 = 1, anchor = BOT, $fn = 96);
            cyl(d = ROD_OUT, h = ft + ROD_DEPTH, chamfer2 = 0.8, anchor = BOT, $fn = 96);
        }
        up(ft) cylinder(d = ROD_IN, h = ROD_DEPTH + 1, $fn = 96);
        if (open) translate([-ROD_IN / 2, 0, ft]) cube([ROD_IN, ROD_F, ROD_DEPTH + 1]);          // slot to the top (+Y)
        // 3 countersunk screws, away from the slot, countersunk on the room side (the top as printed)
        for (a = [30, 150, 270]) echo(str("[ACCESS] ", cos(a) * (ROD_OUT / 2 + ROD_F / 2) / 2, ",", sin(a) * (ROD_OUT / 2 + ROD_F / 2) / 2, ",", ft, ",0,0,1"));
        for (a = [30, 150, 270]) rotate(a) translate([(ROD_OUT / 2 + ROD_F / 2) / 2, 0, -eps]) {
            cylinder(d = screw_d + 0.4, h = ft + 1, $fn = 24);
            up(ft - screw_d * 0.5 - 0.3) cylinder(d1 = screw_d + 0.4, d2 = screw_d * 2 + 0.6, h = screw_d * 0.5 + 0.3 + 2 * eps, $fn = 32);
        }
        // "UP" arrow on the open one, so it goes on the wall slot-up
        if (open) translate([0, -(ROD_OUT / 2 + ROD_F / 2) / 2 - 1, ft - 0.6]) linear_extrude(1) polygon([[0, 6], [4, 0], [1.4, 0], [1.4, -5], [-1.4, -5], [-1.4, 0], [-4, 0]]);
    }
}
module rod_bracket() {
    if (rod_style == "set") { rod_flange(false); translate([ROD_F + 6, 0, 0]) rod_flange(true); }
    else rod_flange(rod_style == "open");
}
module shelf_bracket() {
    // wall leg + top arm + a diagonal strut (an open truss, so the screws can be reached)
    D = shelf_depth; Hb = D * 0.75; b = max(T, 6); y_s = -Hb + 8;                 // strut starts at y_s on the leg
    h2 = -Hb * 0.45;                                                                 // the middle screw's height
    sx = b / 2 + (D - 15 - b / 2) * (h2 - y_s) / (-b / 2 - y_s);                      // where the strut crosses that height
    difference() {
        linear_extrude(width) {
            plate_2d(-Hb - 22, 0);
            translate([-PT, -b]) square([D + PT, b]);                                    // top arm (the shelf sits on it)
            stroke([[b / 2, y_s], [D - 15, -b / 2]], width = b, endcaps = "round", $fn = 24);
            polygon([[-eps, y_s - 10], [-eps, y_s + 6], [b, y_s + 6]]);                 // fillet at the strut's foot
        }
        plate_holes([-Hb - 13, h2]);
        // driver access through the strut for the middle screw (horizontal as printed: teardrop)
        if (!ADH) translate([sx, h2, width / 2]) rotate([0, 0, 90]) teardrop(d = screw_d * 2 + 2, h = 2 * (b / 2 / sin(atan2(-b / 2 - y_s, D - 15 - b / 2)) + (screw_d + 1) / tan(atan2(-b / 2 - y_s, D - 15 - b / 2))) + 6, $fn = 24);
        // screws up into the shelf through the top arm: one past the end of the strut (nothing under it), one in
        // the middle reached through an access hole in the strut below it
        for (x = [D * 0.5, D - 7]) { translate([x, -b / 2, width / 2]) teardrop(d = screw_d + 0.4, h = b + 2, $fn = 24); echo(str("[ACCESS] ", x, ",", -b, ",", width / 2, ",0,-1,0")); }
        xm = D * 0.5; ym = y_s + (-b / 2 - y_s) * (xm - b / 2) / (D - 15 - b / 2);
        translate([xm, ym, width / 2]) teardrop(d = screw_d * 2 + 2, h = 2 * (b / 2 / cos(atan2(-b / 2 - y_s, D - 15 - b / 2)) + (screw_d + 1) * tan(atan2(-b / 2 - y_s, D - 15 - b / 2))) + 6, $fn = 24);
    }
}
module tool_rack() {
    // prints with the wall plate flat on the bed and the shelf standing up: the slots are open notches
    L = slots * slot_pitch + 10; ph = 40; sd = max(25, slot_w + 16);
    difference() {
        union() {
            cuboid([L, ph, PT], rounding = 3, edges = "Z", anchor = BOT + FRONT);
            translate([0, 0, PT - eps]) cuboid([L, T, sd], anchor = BOT + FRONT);           // shelf (stands up as printed)
            for (x = [-L / 2 + 3, L / 2 - 3 - T]) translate([x, T - eps, PT - eps])            // end gussets
                rotate([90, 0, 90]) linear_extrude(T) polygon([[0, 0], [ph - T - 4, 0], [0, sd - 4]]);
        }
        for (i = [0 : slots - 1]) {
            x = -L / 2 + 5 + slot_pitch / 2 + i * slot_pitch;
            translate([x, -1, PT + sd - (sd - 6)]) cuboid([slot_w, T + 2, sd], anchor = BOT + FRONT);   // notch from the free edge
        }
        if (!ADH) for (x = [-L / 2 + slot_pitch * 0.5 + 5, L / 2 - slot_pitch * 0.5 - 5]) translate([x, ph * 0.65, -eps]) {
            cylinder(d = screw_d + 0.4, h = PT + 1, $fn = 24);
            up(PT - screw_d * 0.5 - 0.3) cylinder(d1 = screw_d + 0.4, d2 = screw_d * 2 + 0.6, h = screw_d * 0.5 + 0.3 + 2 * eps, $fn = 32);
        }
    }
}

// ------------------------------------------------------------------ output (profiles lie on their side: extruded in Z)
if (hanger == "wall_hook") wall_hook();
else if (hanger == "coat_hook") coat_hook();
else if (hanger == "headphone") headphone();
else if (hanger == "over_door") over_door();
else if (hanger == "under_shelf") under_shelf();
else if (hanger == "rod_bracket") rod_bracket();
else if (hanger == "shelf_bracket") shelf_bracket();
else if (hanger == "tool_rack") tool_rack();

L_ARM = hanger == "headphone" ? HP_SAD : hanger == "rod_bracket" ? rod_d : hanger == "shelf_bracket" ? shelf_depth : reach;
NAME = hanger == "wall_hook" ? "Wall hook" : hanger == "coat_hook" ? "Coat hook" : hanger == "headphone" ? "Headphone hanger" : hanger == "over_door" ? "Over-door hook" :
       hanger == "under_shelf" ? "Under-shelf hook" : hanger == "rod_bracket" ? "Closet-rod bracket" : hanger == "shelf_bracket" ? "Shelf bracket" : "Tool rack";
if (hanger != "tool_rack" && hanger != "shelf_bracket" && hanger != "rod_bracket")
    echo(str("[SPEC] ", NAME, ", ", width, " mm wide, ", T, " mm arm  |  Holds about ", kg(load_n(L_ARM)), " kg at the tip in ", MAT,
             " (estimate, with a 2× safety margin)  |  Prints lying on its side: no supports, layers follow the hook"));
if (hanger == "shelf_bracket")
    echo(str("[SPEC] Shelf bracket for a ", shelf_depth, " mm deep shelf  |  Prints lying on its side  |  Use two or more per shelf; ",
             width >= 25 ? "good for books" : "for heavy loads use a 25 mm+ width"));
if (hanger == "rod_bracket") echo(str("[SPEC] Closet-rod end flanges for a Ø", rod_d, " mm rod: screw them to the closet's end walls facing each other. Slide the rod into the closed one, then drop it into the open one (slot up — follow the arrow).  |  Print flat, no supports"));
if (hanger == "tool_rack") echo(str("[SPEC] Tool rack: ", slots, " slots, ", slot_w, " mm wide, ", slot_pitch, " mm apart  |  Prints with the wall plate on the bed and the shelf standing up"));
if (hanger == "headphone") echo("[SPEC] Screws up into the underside of the desk; the lip keeps the headband on.");
if (hanger == "over_door") echo(str("[SPEC] Fits a ", door_t, " mm door (", door_t == 35 ? "1-3/8\" interior" : door_t == 44.5 ? "1-3/4\" exterior" : "measure yours", "); felt pads inside stop scuffs."));
if (hanger == "under_shelf") echo(str("[SPEC] Slides onto the front edge of a ", shelf_t, " mm shelf; the bump inside the top jaw holds it."));
if (load_n(L_ARM) / 9.81 < 1 && (hanger == "wall_hook" || hanger == "coat_hook" || hanger == "over_door" || hanger == "under_shelf"))
    echo("[SPEC] WARNING: Under 1 kg: make the arm thicker or wider, or the reach shorter, for anything heavy.");
// shopping list
NSCREWS = hanger == "shelf_bracket" ? 4 : hanger == "rod_bracket" ? (rod_style == "set" ? 6 : 3) : (hanger == "over_door" || hanger == "under_shelf") ? 0 : 2;
if (!ADH && NSCREWS > 0) echo(str("[BOM] ", NSCREWS, "|", WOOD, " × 1-1/4\" (30 mm) countersunk wood screw|buy|Use wall anchors in drywall||"));
if (ADH && hanger != "over_door" && hanger != "under_shelf") echo(str("[BOM] 1|Removable adhesive strip (", width, " mm wide)|buy|Clean the wall with alcohol first||"));
if (hanger == "over_door") echo("[BOM] 2|Small felt pads|buy|Inside the U, so the door doesn't scuff||");
