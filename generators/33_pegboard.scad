// @title Pegboard
// @group Storage & Organization
// Hooks, shelf brackets, tool racks and bins for 1/4" and 1/8" pegboard and IKEA SKÅDIS. Hooks and brackets
// are flat outlines printed lying on their side (no overhangs, layers along the hook): a J-curl at the top goes
// through the hole and curls up behind the board, and the arm continues past the spine as a stub into the hole
// below. Racks and bins print standing up with diamond-section pegs; SKÅDIS racks and bins get clips. No hardware.
include <BOSL2/std.scad>
include <lib/hf_text.scad>

/* [1. Board & Item] */
// Board [us14:1/4" Pegboard (9/32" Holes, 1" Grid), us18:1/8" Pegboard (3/16" Holes, 1" Grid), skadis:IKEA SKÅDIS (5 × 15 mm Slots, 40 mm Grid)]
board = "us14";

// Item [hook:Hook — Straight Tip (Prints Flat), hook_v:Hook — Angled Tip (Prints Flat), bracket:Shelf Bracket — Braced (Prints Flat), rack:Tool Rack / Shelf (Holes, Slots or Plain), bin:Bin (With Optional Label)]
item = "hook";

// Width — Grid Columns It Spans [1:1, 2:2 (Default), 3:3, 4:4, 5:5, 6:6, 8:8] @show_if(item=rack|bin)
span = 2;

/* [2. Hook / Bracket] */
// Arm Length (mm) [25:25 mm (1"), 38:38 mm (1-1/2"), 50:50 mm (2"), 75:75 mm (3" — Default), 100:100 mm (4"), 125:125 mm (5"), 150:150 mm (6")] @show_if(item=hook|hook_v|bracket)
arm_len = 75;

// Bar Width — In the Plane of the Hook (mm) [5:5 mm, 6:6 mm (Default), 8:8 mm, 10:10 mm] @show_if(item=hook|hook_v|bracket)
arm_t = 6;

// Tip Height (mm) [0:None, 6:6 mm, 10:10 mm (Default), 15:15 mm, 20:20 mm] @show_if(item=hook|bracket)
tip_h = 10;

// Spine Height — Curl to Arm [1:1 Grid (1" / 40 mm), 2:2 Grids (2" / 80 mm — Stiffer)] @show_if(item=hook|hook_v|bracket)
rise = 1;

// Print Thickness (mm, 0 = Largest That Fits the Hole) [0:Auto, 3:3 mm, 4:4 mm, 4.4:4.4 mm, 4.6:4.6 mm] @show_if(item=hook|hook_v|bracket)
flat_t = 0;

/* [3. Rack / Shelf] */
// Openings [round:Round Holes (Screwdrivers, Bits, Cans), slot:Slots (Pliers, Scissors), u_slot:Open-Front Slots (Wrenches, Drills, Hammers), none:Plain Shelf] @show_if(item=rack)
openings = "round";

// Number of Openings (0 = Fit as Many as Will Go) [0:Auto, 1:1, 2:2, 3:3, 4:4, 5:5, 6:6, 8:8, 10:10, 12:12] @show_if(item=rack, openings=round|slot|u_slot)
count = 0;

// Opening Size — Hole Ø or Slot Width (mm) [5:5 mm (Bits), 8:8 mm, 10:10 mm (Small Screwdrivers), 12:12 mm, 14:14 mm (Screwdrivers), 18:18 mm, 25:25 mm (Pliers, Hammers), 32:32 mm, 40:40 mm (Drills), 68:68 mm (Spray Cans)] @show_if(item=rack, openings=round|slot|u_slot)
hole = 14;

// Shelf Depth (mm) [25:25 mm (1"), 38:38 mm, 50:50 mm (2" — Default), 75:75 mm (3"), 100:100 mm (4")] @show_if(item=rack)
depth = 50;

// Front Lip Height (mm) [0:None, 5:5 mm, 10:10 mm, 20:20 mm] @show_if(item=rack)
lip = 0;

/* [4. Bin] */
// Bin Depth (mm) [25:25 mm, 38:38 mm, 50:50 mm (Default), 75:75 mm, 100:100 mm] @show_if(item=bin)
bin_d = 50;

// Bin Height (mm) [20:20 mm, 30:30 mm, 40:40 mm (Default), 50:50 mm, 75:75 mm, 100:100 mm] @show_if(item=bin)
bin_h = 40;

// Label on the Front (Empty = None) @show_if(item=bin)
label = "";

// Label Style [engraved:Engraved (One Color), inlay:Inlaid Flush (Two Colors), raised:Raised] @show_if(item=bin)
text_style = "engraved";

// Icon / Logo With the Label [none:None, lightning:⚡ Lightning, warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Your Logo (Upload Below)] @show_if(item=bin)
icon = "none";

// Icon on the Left @show_if(item=bin, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_left = true;

// Icon on the Right @show_if(item=bin, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_right = false;

// Icon on Top @show_if(item=bin, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_top = false;

// Icon on the Bottom @show_if(item=bin, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_bottom = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(item=bin, icon=logo)
logo_file = "";

/* [5. SKÅDIS Connectors] */
// Key Fit — How Tight the Locking Key Presses Into the Slot (mm per Side) [0.05:0.05 mm (Tight), 0.10:0.10 mm (Snug), 0.15:0.15 mm (Standard), 0.20:0.20 mm (Easy)] @show_if(board=skadis, item=rack|bin) @fit(snug)
key_fit = 0.10;

// Also Lock It to the Board (Optional) — a Pin Through the Back Into the Slot Below, So It Can't Be Lifted Off @show_if(board=skadis, item=rack|bin)
board_lock = false;

/* [Hidden] */
logo_path = "";
color_part = "all";
$fn = 48;
eps = 0.01;
SK = board == "skadis";
G = SK ? 40 : 25.4;                        // grid pitch along a row
HOLE = board == "us14" ? 7.14 : 4.76;      // 9/32", 3/16"
BOARD_T = SK ? 5.0 : board == "us14" ? 6.35 : 3.2;
DG = HOLE - 0.5;                           // diamond peg: corner to corner
DS = DG / sqrt(2);                         // its side
BT = SK ? 5 : 4;                           // back plate thickness (SKÅDIS: room for the clip groove)
W = span * G - (SK ? 4 : 2);               // leaves a little gap between neighbors
COLS = span == 1 ? [0] : [-(span - 1) * G / 2, (span - 1) * G / 2];   // pegs on the outer columns
// peg rows: the thin top peg rests on the bottom of its hole, so the lower peg sits (HOLE - DT) / 2 higher than
// one grid below it, centered in its hole (functions, since DT is worked out further down)
function z_low() = DG / 2 + 4;
function z_top() = z_low() + 25.4 - (HOLE - DT) / 2;
function plate_h(min_h) = SK ? max(min_h, !board_lock ? 6 + 15.4 + 8 : span == 1 ? 13 + 40 + 7 : 13 + 20 + 7) : max(min_h, z_top() + DT / 2 + TIP_L * sin(TIP_A) + 3);   // above the top peg's tip

// ------------------------------------------------------------------ pegs (on the plate's back face, y = 0, pointing -Y)
// Round holes: the top peg is thinner than the hole and its tip angles back and up at TIP_A°. To hang it, tilt
// the top in, slide the tip through, and swing the bottom down: a bend of TIP_A° only gets through a hole of
// diameter D in a board of thickness t if  t·tan(TIP_A/2) + d / cos(TIP_A/2) <= D  (d = the peg's corner-to-
// corner size), so d is worked out from that. The lower peg is straight and fills the hole.
TIP_A = 35;
DT = (HOLE - 0.3 - BOARD_T * tan(TIP_A / 2)) * cos(TIP_A / 2) - 0.15;    // top peg, corner to corner
TIP_L = board == "us14" ? 10 : 7;
module peg_oct(r) polyhedron([[r, 0, 0], [-r, 0, 0], [0, r, 0], [0, -r, 0], [0, 0, r], [0, 0, -r]],
                         [[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4], [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]]);
module diamond_path(pts, d) { for (i = [0 : 1 : len(pts) - 2]) hull() { translate(pts[i]) peg_oct(d / 2); translate(pts[i + 1]) peg_oct(d / 2); } }
module us_pegs() {
    yb = -(BOARD_T + 0.3);                 // the bend, just past the back of the board
    for (x = COLS) {
        diamond_path([[x, 1, z_top()], [x, yb, z_top()], [x, yb - TIP_L * cos(TIP_A), z_top() + TIP_L * sin(TIP_A)]], DT);
        diamond_path([[x, 1, z_low()], [x, -(BOARD_T + 1.2), z_low()]], DG);
    }
}
// SKÅDIS racks and bins: the item's back has SKÅDIS-style slots, and each one gets a Z-shaped connector (printed
// flat) locked in with a key, so it becomes a permanent hook on the part, like IKEA's own containers. Push the
// connector into the item's slot from behind (front lip first), slide it to the top of the slot, and press the
// key in from the front under its bar: the key fills the rest of the slot. Then hang the item: the connectors'
// back lips go straight into the board slots (14 mm, the slots are 15) and it drops, so the lips hang down
// behind the board and the front lips hold the item's back flat against it.
SLOT_H = 15.4; SLOT_W = 5.2;
function sk_slot_top(hp) = hp - 6;                                  // top edge of the item's slots
module clip_2d() {   // (y, z): board front at y = 0, the bar's bottom on the board slot's bottom edge at z = 0
    union() {
        translate([-5.4, 0]) square([5.4 + BT + 0.4, 7]);          // bar: through the board and the item's back
        translate([-8.2, -7]) square([2.8, 14]);                    // back lip, hangs down behind the board
        translate([BT + 0.4, 0]) square([2.8, 13]);                 // front lip, rises inside the item
    }
}
module sk_slots(hp) {
    for (x = COLS) translate([x - SLOT_W / 2, -1, sk_slot_top(hp) - SLOT_H]) cube([SLOT_W, BT + 2, SLOT_H]);
    if (board_lock) translate([LOCK_X - SLOT_W / 2, -1, lock_z0(hp) - key_fit]) cube([SLOT_W, BT + 2, 13 + 2 * key_fit]);   // lock pin window
}
// Board lock: SKÅDIS rows are 20 mm apart with every other row shifted 20 mm, so there's a board slot 20 mm down
// and 20 mm over from a connector (or 40 mm straight down). A pin through a window in the item's back fills 13 mm
// of that 15 mm slot, so the item can only lift about 1 mm, not the 7 mm it needs to come off.
LOCK_X = span == 1 ? 0 : COLS[0] + 20;
function lock_z0(hp) = (hp - 13) - (span == 1 ? 40 : 20) + 1;     // the board slot's bottom + 1 mm
module lock_pin_2d() {   // (y, z), z = 0 at the pin's bottom
    union() {
        translate([-4.5, 0]) square([4.5 + BT + 0.2, 13]);             // through the back and into the board slot
        translate([BT + 0.2, -3]) square([1.8, 19]);                    // flange inside the item
        translate([BT + 0.2, 16 - eps]) square([1.8, 5]);               // grip
    }
}
// key: fills the item's slot under the connector's bar (SLOT_H - 7 tall, through the back), with a flange on the
// inside face; prints standing on its flange
KEY_H = SLOT_H - 7 - 2 * key_fit; KEY_W = SLOT_W - 2 * key_fit;
module key() {
    translate([-KEY_W / 2 - 2.5, 0, 0]) cube([KEY_W + 5, KEY_H + 3, 1.6]);                       // flange (inside face)
    translate([-KEY_W / 2, 0, 1.6 - eps]) cube([KEY_W, KEY_H, BT + eps - 0.2]);                   // fills the slot
    translate([-KEY_W / 2 - 2.5, KEY_H + 3 - eps, 0]) cube([KEY_W + 5, 4, 1.6]);                 // grip tab to pull it out
}
module sk_clips(hp, x0) {   // connectors printed flat (4.4 mm thick) and keys, beside the item, in pairs
    for (i = [0 : 1 : len(COLS) - 1]) {
        translate([x0 + 14 + i * 40, 10, 0]) linear_extrude(4.4) clip_2d();
        translate([x0 + 14 + i * 40 + 22, 0, 0]) key();
    }
    if (board_lock) translate([x0 + 14 + len(COLS) * 40, 5, 0]) linear_extrude(4.6) lock_pin_2d();
}
module pegs() { if (!SK) us_pegs(); }
module back_plate(h) { difference() { translate([-W / 2, 0, 0]) cube([W, BT, h]); if (SK) sk_slots(h); } }

// ------------------------------------------------------------------ flat hooks & brackets (profile in (y, z), printed lying flat, PT thick)
// The pegs are PT (print thickness) × PW (in the plane). In a round hole the rectangle's corners set the room, so
// the opening that matters is the chord at ±PT/2: OPEN = 2·sqrt((D/2)² − (PT/2)²). The curl starts just behind
// the board and rises (radius CR), like a bent steel hook. Hanging it on (tip the top in, feed the curl through,
// swing the bottom down) was checked with a motion search over tilt and position on the actual outline.
PT = flat_t > 0 ? flat_t : SK ? 4.4 : board == "us14" ? 4.0 : 3.0;
PW = SK ? 7 : board == "us14" ? 4.0 : 2.6;
OPEN = SK ? 15 : 2 * sqrt(pow(HOLE / 2, 2) - pow(PT / 2, 2));
CLR_F = OPEN - PW;
CR = SK ? 0 : board == "us14" ? 6 : 3.2;
RISE = rise * (SK ? 40 : 25.4) - (SK ? 0 : (OPEN - PW) / 2);   // top bar rests on its hole's bottom; the stub sits centered below
SPW = max(arm_t, PW + 2);                                       // spine width
module seg(a, b, w) { hull() { translate(a) circle(d = w, $fn = 24); translate(b) circle(d = w, $fn = 24); } }
module path2(pts, w) { for (i = [0 : 1 : len(pts) - 2]) seg(pts[i], pts[i + 1], w); }
// z = the bar's centerline: straight back through the hole, then the arc rises behind the board
function curl_pts(z) = let(y0 = -(BOARD_T + 0.3), c = [y0, z + CR])
    concat([[SPW / 2, z], [y0, z]], [for (a = [265 : -5 : 180]) c + CR * [cos(a), sin(a)]], [[c[0] - CR, z + CR + 2]]);
module flat_2d() {
    za = arm_t / 2;                        // arm centerline (the profile's bottom is at 0)
    zt = za + RISE;                        // top peg centerline
    L = arm_len;
    zb = item == "bracket" ? za - L * 0.7 : za;   // bracket: the brace meets the spine this far down
    union() {
        path2([[SPW / 2, zb], [SPW / 2, zt]], SPW);                                    // spine
        if (SK) {   // tab straight back through the slot, lip hanging down behind the board
            translate([-5.4, zt - 3.5]) square([5.4 + SPW / 2, 7]);
            translate([-8.2, zt - 10.5]) square([2.8, 14]);
        } else {
            path2(curl_pts(zt), PW);                                                    // J-curl
            seg([SPW / 2, za], [-(BOARD_T + 1.5), za], PW);                            // stub into the hole below
        }
        seg([SPW / 2, za], [L, za], arm_t);                                            // arm
        if (item == "hook_v") seg([L, za], [L + 18 * cos(30), za + 18 * sin(30)], arm_t);
        else if (tip_h > 0) seg([L, za], [L, za + tip_h], arm_t);
        if (item == "bracket") seg([L * 0.92, za], [SPW / 2, zb], arm_t);              // brace
    }
}
module flat_item() { linear_extrude(PT) flat_2d(); }

// ------------------------------------------------------------------ rack / shelf: shelf on the bed, plate rising behind, end gussets
ST = 5;                                     // shelf thickness
NH = openings == "none" ? 0 : count > 0 ? count : max(1, floor((W - 4) / (hole + (openings == "round" ? 4 : 5))));
HOLE_Y = BT + (openings == "u_slot" ? depth * 0.45 : depth * 0.5);
SLOT_L = min(depth * 0.6, max(hole * 2.2, 20));
module opening_2d() {
    if (openings == "round") circle(d = hole + 0.4, $fn = 64);
    else if (openings == "slot") hull() for (s = [-1, 1]) translate([0, s * (SLOT_L - hole) / 2]) circle(d = hole + 0.4, $fn = 48);
    else if (openings == "u_slot") union() { circle(d = hole + 0.4, $fn = 64); translate([-(hole + 0.4) / 2, 0]) square([hole + 0.4, depth]); }
}
module rack() {
    h = plate_h(25);
    gus = min(depth, h) * 0.8;
    difference() {
        union() {
            back_plate(h);
            translate([-W / 2, BT - eps, 0]) cube([W, depth, ST]);
            if (lip > 0) translate([-W / 2, BT + depth - 3, 0]) cube([W, 3, ST + lip]);
            for (x = [-W / 2, W / 2 - 3]) translate([x, BT - eps, 0]) rotate([90, 0, 90]) linear_extrude(3) polygon([[0, 0], [gus, 0], [0, gus]]);
        }
        if (NH > 0) for (i = [0 : 1 : NH - 1]) translate([(i - (NH - 1) / 2) * (W / NH), HOLE_Y, -1]) linear_extrude(ST + lip + 2) opening_2d();
    }
    pegs();
}

// ------------------------------------------------------------------ bin: open box, back wall = plate, optional label on the front
BW = 2;
module bin_body() {
    h = plate_h(bin_h);
    difference() {
        union() { back_plate(h); translate([-W / 2, BT - eps, 0]) cube([W, bin_d, bin_h]); }
        translate([-W / 2 + BW, BT, BW]) cube([W - 2 * BW, bin_d - BW, bin_h]);
    }
}
LINES = hf_lines(label);
B_ART = item == "bin" && hf_has_art(LINES, icon, logo_path);
FRONT_Y = BT + bin_d;
// author frame: the front face (normal +Y) turned to face up; rotate(180) keeps the text upright when it's turned back
module bin() {
    if (B_ART) rotate([-90, 0, 0]) hf_apply_text(text_style, 0.6, FRONT_Y, color_part) {
        rotate([90, 0, 0]) bin_body();
        translate([0, -bin_h / 2]) rotate(180) hf_art_2d(LINES, W - 6, min(bin_h - 6, 16), "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, icon_top, icon_bottom, 0, logo_path);
    }
    else if (color_part != "Text") bin_body();
    if (color_part != "Text") pegs();
}

// ------------------------------------------------------------------ output
FLAT = item == "hook" || item == "hook_v" || item == "bracket";
if (FLAT) flat_item();
else if (item == "rack") rack();
else bin();
HP = item == "rack" ? plate_h(25) : plate_h(bin_h);
if (SK && !FLAT && color_part != "Text") sk_clips(HP, W / 2);
if (SK && !FLAT) echo(str("[PARTS] ", item == "rack" ? "Rack" : "Bin", len(COLS) == 2 ? ",Connector_1,Key_1,Connector_2,Key_2" : ",Connector,Key", board_lock ? ",Lock_Pin" : ""));
if (item == "bin" && hf_two_color(text_style, B_ART)) echo("[COLORS] Base,Text");

BNAME = board == "us14" ? "1/4\" pegboard" : board == "us18" ? "1/8\" pegboard" : "SKÅDIS";
if (FLAT) echo(str("[SPEC] ", item == "bracket" ? "Shelf bracket" : item == "hook_v" ? "Hook with angled tip" : "Hook", ", ", arm_len, " mm arm, ", rise, SK ? " × 40 mm" : "\"", " spine, for ",
                   board == "us14" ? "1/4\" pegboard" : board == "us18" ? "1/8\" pegboard" : "SKÅDIS", "  |  Prints lying flat, ", PT, " mm thick, no supports",
                   SK ? "" : str("  |  Pegs ", PT, " × ", PW, " mm, curl radius ", round(CR * 10) / 10, " mm")));
if (!FLAT) echo(str("[SPEC] ", item == "rack" ? (openings == "none" ? str("Shelf ", depth, " mm deep") : str("Rack: ", NH, " × ", openings == "round" ? str("Ø", hole, " holes") : str(hole, " mm ", openings == "u_slot" ? "open-front slots" : "slots"))) :
                    str("Bin ", round(W - 2 * BW), " × ", bin_d - BW, " × ", bin_h - BW, " mm inside"),
         " for ", BNAME, "  |  ", round(W), " mm wide (", span, " column", span > 1 ? "s" : "", ")  |  Prints standing up, no supports, no hardware"));
if (!FLAT) echo(str("[SPEC] ", SK ? str("Fit the hook", len(COLS) > 1 ? "s" : "", " once: push each connector into the item's slot from behind, slide it to the top of the slot, and press the key in from the front under its bar. To hang it: push the back lips straight into the board slots and drop.",
                                  board_lock ? " Then push the lock pin through the window in the back (from inside) into the board slot behind it; pull it out by its grip to take the item down." : "", " The connectors, keys and pin print flat.") :
                                  str("To hang it: tilt the top in, slide the angled tips through the holes, then swing the bottom down so the lower pegs go in. Top peg ", round(DT * 10) / 10, " mm (it has to be thinner than the hole so its bend gets through)")));
if (board == "us18") echo("[SPEC] WARNING: 3/16\" holes only fit a thin peg (about 3 mm): keep loads light, or use 1/4\" pegboard for heavy tools.");
if (FLAT) echo(str("[SPEC] To hang it: ", SK ? "push the tab straight into a slot and drop it; the spine's bottom rests against the board." :
                   "tip the top in, roll the curl through the hole and up behind the board, then swing the bottom down so the stub goes into the hole below."));
if (!SK) echo("[SPEC] WARNING: The board needs a gap behind it (furring strips or standoffs, 1/2\" or more) for the pegs to hook in.");
if (item == "bin" && len(LINES) == 0 && icon != "none" && !B_ART) echo("[SPEC] WARNING: Upload your logo SVG, or pick an icon.");
