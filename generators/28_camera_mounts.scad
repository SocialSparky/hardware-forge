// @title Camera Mounts & Accessories
// @group Brackets, Clamps & Mounts
// GoPro-style mounts, 1/4"-20 camera adapters, cold shoes, Arca-Swiss plates, lens caps and card holders.
// Every part is laid out to print without supports.
include <BOSL2/std.scad>
include <lib/hf_text.scad>

/* [1. What to Make] */
// Part [gopro_tripod:GoPro 3-Prong Mount → Tripod (1/4"-20 Nut Inside), gopro_camera:GoPro 2-Prong → Camera (Steel 1/4"-20 Bolt), shoe_foot:Cold-Shoe Foot (Slides Into the Camera's Hot Shoe), shoe_receiver:Cold-Shoe Receiver (Add a Shoe to a Rig / Cage), arca_plate:Arca-Swiss Quick-Release Plate, lens_cap:Slip-On Lens Cap, card_holder:SD / microSD Card Holder, gopro_knob:GoPro Thumb Knob (for an M5 Bolt)]
part = "gopro_tripod";

/* [2. GoPro Fingers] */
// Finger Fit — Extra Gap Between Fingers (mm) [0.1:0.10 mm (Tight), 0.2:0.20 mm (Standard), 0.3:0.30 mm (Loose)] @fit(free) @show_if(part=gopro_tripod|gopro_camera|shoe_foot)
finger_fit = 0.2;

/* [3. Cold Shoe] */
// What's on Top of the Shoe Foot [nut_1420:1/4"-20 Threaded Hole (Nut Inside), gopro3:GoPro 3-Prong Mount] @show_if(part=shoe_foot)
shoe_top = "nut_1420";

// Shoe Fit (mm) [0.1:0.10 mm (Tight), 0.2:0.20 mm (Standard), 0.3:0.30 mm (Loose)] @fit(free) @show_if(part=shoe_foot|shoe_receiver)
shoe_fit = 0.2;

// Receiver Mounting [screw_1420:1/4"-20 Flat-Head Screw (Countersunk), screws_m3:2 × M3 Countersunk Screws] @show_if(part=shoe_receiver)
receiver_mount = "screw_1420";

/* [4. Arca-Swiss Plate] */
// Plate Length (mm) [40:40 mm, 50:50 mm, 60:60 mm (Default), 70:70 mm, 90:90 mm, 120:120 mm (Long Lens)] @show_if(part=arca_plate)
arca_len = 60;

// Camera Screw [slot:Adjustable Slot (Slide to Balance), hole:Single Centered Hole] @show_if(part=arca_plate)
arca_screw = "slot";

// Rubber Pad: the plate prints camera-face down, so the top is flat — stick on a thin rubber / cork sheet [0:None, 1:Add It to the Shopping List] @show_if(part=arca_plate)
arca_pad = 1;

/* [5. Lens Cap] */
// Lens Barrel Outside Diameter (mm) — Measure It [50:50 mm, 52:52 mm, 55:55 mm, 58:58 mm, 60:60 mm, 62:62 mm, 65:65 mm, 67:67 mm, 70:70 mm, 72:72 mm, 77:77 mm, 82:82 mm] @show_if(part=lens_cap)
lens_od = 58;

// Cap Depth Over the Barrel (mm) [6:6 mm, 8:8 mm, 10:10 mm (Default), 14:14 mm] @show_if(part=lens_cap)
cap_depth = 10;

// Cap Fit (mm, + Looser) [0.1:0.10 mm (Snug), 0.25:0.25 mm (Standard), 0.4:0.40 mm (Loose)] @fit(free) @show_if(part=lens_cap)
cap_fit = 0.25;

// Text on the Cap (Empty = None; Icon / Logo Options Below) @show_if(part=lens_cap)
cap_text = "";

// Cap Text Style — the Cap Prints Top-Down [engraved_bottom:Engraved (One Color), face_down:Flush Two-Color (Printed Text-First)] @show_if(part=lens_cap)
cap_text_style = "engraved_bottom";

/* [6. Card Holder] */
// SD Card Slots [0:0, 2:2, 4:4, 6:6, 8:8, 10:10] @show_if(part=card_holder)
sd_slots = 4;

// microSD Card Slots [0:0, 2:2, 4:4, 6:6, 8:8, 10:10, 12:12] @show_if(part=card_holder)
micro_slots = 6;

// Label on Top of the Card Holder (Empty = None) @show_if(part=card_holder)
card_text = "";

// Label Style [inlay:Inlaid Flush (Two Colors), raised:Raised (Two Colors, or One), engraved:Engraved (One Color)] @show_if(part=card_holder)
card_text_style = "inlay";

// Icon / Logo With the Text [none:None, lightning:⚡ Lightning (Electrical), warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet / Receptacle, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Your Logo (Upload Below)] @show_if(part=lens_cap|card_holder)
icon = "none";

// Icon on the Left @show_if(part=lens_cap|card_holder, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_left = true;

// Icon on the Right @show_if(part=lens_cap|card_holder, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_right = false;

// Icon on Top @show_if(part=lens_cap|card_holder, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_top = false;

// Icon on the Bottom @show_if(part=lens_cap|card_holder, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_bottom = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(part=lens_cap|card_holder, icon=logo)
logo_file = "";

/* [Hidden] */
logo_path = "";         // set by the server from logo_file
color_part = "all";     // the server renders "Base" and "Text" separately for two-color prints
$fn = 64;
eps = 0.01;
function r1(x) = round(x * 10) / 10;

// ============================================================ GoPro fingers
// Standard GoPro geometry: 3.0 mm fingers, 15 mm wide with a round end, Ø5 mm screw, hole center 8.5 mm up.
GP_T = 3.0;  GP_GAP = 3.0 + finger_fit;  GP_W = 15;  GP_HOLE = 5.3;  GP_Z = 8.5;
// One finger standing on the base: its profile (XZ) is the same through its whole thickness, so it prints
// without supports; the screw hole is a teardrop (pointed top).
module finger_2d(extra = 0) {
    difference() {
        hull() { translate([-GP_W / 2, 0]) square([GP_W, 0.1]); translate([0, GP_Z]) circle(d = GP_W); }
        translate([0, GP_Z]) hull() { circle(d = GP_HOLE, $fn = 32); translate([0, GP_HOLE / 2 * sqrt(2)]) square(0.02, center = true); }
    }
}
module finger(t) { rotate([90, 0, 0]) linear_extrude(t, center = true) finger_2d(); }
// prongs = 3 (mount side: takes the camera's 2 fingers) or 2 (camera side)
module gopro_fingers(prongs) {
    span = prongs * GP_T + (prongs - 1) * GP_GAP;
    for (i = [0 : prongs - 1]) translate([0, -span / 2 + GP_T / 2 + i * (GP_T + GP_GAP), 0]) finger(GP_T);
    if (prongs == 3) {
        // the outer finger gets a thick boss holding an M5 nut (hex with a point up, so its top prints as 60° slopes)
        translate([0, span / 2 + 1.75, 0]) difference() {
            rotate([90, 0, 0]) linear_extrude(4.5, center = true) hull() { translate([-5.5, 0]) square([11, 0.1]); translate([0, GP_Z]) circle(d = 11); }
            // nut pocket, open to the outside face
            // hex (point up) with a 45° peaked roof, so the top of the pocket prints without sagging
            translate([0, 0.35, GP_Z]) rotate([90, 0, 0]) linear_extrude(4.1, center = true) {
                rh = (8 + 0.25) / sqrt(3);
                hull() { rotate(90) circle(r = rh, $fn = 6); translate([0, rh / 2 + rh * cos(30)]) square(0.02, center = true); }
            }
            translate([0, 0, GP_Z]) rotate([90, 0, 0]) linear_extrude(6, center = true) hull() { circle(d = GP_HOLE, $fn = 32); translate([0, GP_HOLE / 2 * sqrt(2)]) square(0.02, center = true); }
        }
    }
}
GP3_SPAN = 3 * GP_T + 2 * GP_GAP + 4;   // with the nut boss
GP2_SPAN = 2 * GP_T + GP_GAP;

// ============================================================ 1/4"-20 helpers
NUT_AF = 11.11 + 0.25; NUT_T = 5.56 + 0.3;     // 1/4"-20 hex nut (7/16")
BOLT_AF = 11.11 + 0.3; BOLT_HH = 4.2 + 0.4;   // 1/4"-20 hex bolt head
CLR = 6.6;                                    // 1/4" clearance

// Side-loaded slot for a hex nut or bolt head: open on +X, flat ceiling (a short bridge), flats against the walls
module side_slot(af, h, z0, len = 40) {
    translate([0, 0, z0]) {
        rotate([0, 0, 30]) cylinder(d = af / cos(30), h = h, $fn = 6);
        translate([0, -af / 2, 0]) cube([len, af, h]);
    }
}

// ============================================================ parts
module gopro_tripod() {
    base_d = 32; base_h = 10;
    difference() {
        cyl(d = base_d, h = base_h, chamfer1 = 0.6, chamfer2 = 1.0, anchor = BOT);
        // tripod screw comes up from below into a 1/4"-20 nut held in the base
        down(eps) rotate([0, 0, 30]) cylinder(d = NUT_AF / cos(30), h = NUT_T + eps, $fn = 6);
        // screw hole starts one layer above the nut, so the nut pocket's ceiling is a full bridge; the tripod screw pushes through
        up(NUT_T + 0.25) cylinder(d = CLR, h = base_h - 1.5 - NUT_T - 0.25, $fn = 32);
    }
    up(base_h - 0.4) gopro_fingers(3);
}
module gopro_camera() {
    // steel 1/4"-20 × 3/8" bolt slides in from the side; 5 mm sticks out of the bottom for the camera
    L = 9.525; protrude = 5; floor_t = L - protrude;
    base_h = floor_t + BOLT_HH + 2.4;
    difference() {
        cuboid([26, 26, base_h], rounding = 3, edges = "Z", anchor = BOT, $fn = 24);
        side_slot(BOLT_AF, BOLT_HH, floor_t);
        translate([0, -CLR / 2, -eps]) cube([40, CLR, floor_t + 2 * eps]);         // shank slot through the floor
        down(eps) cylinder(d = CLR, h = floor_t + 2 * eps, $fn = 32);
    }
    up(base_h - 0.4) gopro_fingers(2);
}
// ISO 518 shoe: 18.6 mm wide, 2 mm thick rails, ~12.5 mm neck
SH_W = 18.6 - shoe_fit; SH_T = 2.0 - shoe_fit / 2; SH_L = 18; SH_NECK = 12.0;
module shoe_foot() {
    neck_h = 3.2;
    cuboid([SH_L, SH_W, SH_T], chamfer = 0.4, edges = "Z", anchor = BOT);
    up(SH_T - eps) cuboid([SH_L, SH_NECK, neck_h + eps], anchor = BOT);
    // above the neck, a 45° flare out to the top block, so nothing hangs out over air
    TOP_W = shoe_top == "gopro3" ? 22 : 24;
    TOP_L = shoe_top == "gopro3" ? GP3_SPAN + 3 : 24;        // long enough for the fingers and the nut boss
    flare = max((TOP_W - SH_NECK) / 2, (TOP_L - SH_L) / 2);
    up(SH_T + neck_h - eps) hull() {
        cuboid([SH_L, SH_NECK, 0.01], anchor = BOT);
        up(flare) cuboid([TOP_L, TOP_W, 0.01], anchor = BOT);
    }
    top_z = SH_T + neck_h + flare;
    if (shoe_top == "gopro3") {
        up(top_z - eps) cuboid([TOP_L, 22, 3 + eps], rounding = 1, edges = "Z", anchor = BOT);
        up(top_z + 3 - 0.4) rotate([0, 0, 90]) gopro_fingers(3);
    } else {
        block_h = 2 + NUT_T + 3;
        up(top_z - eps) difference() {
            cuboid([24, 24, block_h], rounding = 2, edges = "Z", anchor = BOT, $fn = 24);
            side_slot(NUT_AF, NUT_T, 2);                                     // nut slides in from the side
            translate([0, 0, 2 + NUT_T - eps]) cylinder(d = CLR, h = 10, $fn = 32);   // accessory screw comes down from the top
            translate([0, 0, 0.6]) cylinder(d = CLR, h = 2, $fn = 32);       // room for the screw tip under the nut
        }
    }
}
// Receiver: prints standing on end, so every layer is the same profile (the channel with its lips)
RC_BACK = 4; RC_CH = 2.0 + shoe_fit + 0.2; RC_LIP = 1.8; RC_W = 26; RC_IN = 18.6 + 2 * shoe_fit + 0.4; RC_OPEN = 13.0; RC_L = 20;
module receiver_2d() {
    difference() {
        translate([-RC_W / 2, 0]) square([RC_W, RC_BACK + RC_CH + RC_LIP]);
        translate([-RC_IN / 2, RC_BACK]) square([RC_IN, RC_CH]);
        translate([-RC_OPEN / 2, RC_BACK]) square([RC_OPEN, RC_CH + RC_LIP + 1]);
    }
}
module shoe_receiver() {
    difference() {
        linear_extrude(RC_L) receiver_2d();
        // mounting hole(s) through the back (horizontal as printed): teardrop shank + countersink, head flush with the channel floor
        for (z = receiver_mount == "screws_m3" ? [RC_L * 0.3, RC_L * 0.7] : [RC_L * 0.5])
            translate([0, -eps, z]) rotate([-90, 0, 0]) {
                d = receiver_mount == "screws_m3" ? 3.4 : CLR;
                hd = receiver_mount == "screws_m3" ? 6.6 : 13;
                linear_extrude(RC_BACK + 1) rotate(180) hull() { circle(d = d, $fn = 32); translate([0, d / 2 * sqrt(2)]) square(0.02, center = true); }
                translate([0, 0, RC_BACK - (hd - d) / 2 + 2 * eps]) cylinder(d1 = d, d2 = hd, h = (hd - d) / 2, $fn = 32);
            }
    }
}
// Arca-Swiss: 38 mm wide, 45° dovetail bevels underneath (they widen going up: 45°, prints clean)
AR_W = 38; AR_H = 10; AR_BEVEL = 5;
module arca_plate() {
    difference() {
        rotate([90, 0, 90]) linear_extrude(arca_len, center = true)
            polygon([[-AR_W / 2 + AR_BEVEL, 0], [AR_W / 2 - AR_BEVEL, 0], [AR_W / 2, AR_BEVEL], [AR_W / 2, AR_H - 0.6], [AR_W / 2 - 0.6, AR_H],
                     [-AR_W / 2 + 0.6, AR_H], [-AR_W / 2, AR_H - 0.6], [-AR_W / 2, AR_BEVEL]]);
        sl = arca_screw == "slot" ? max(0, arca_len - 26) : 0;
        // screw slot / hole, counterbored from below (the head sits under the plate; the ceiling is a short bridge)
        hull() for (x = [-sl / 2, sl / 2]) translate([x, 0, -eps]) cylinder(d = CLR, h = AR_H + 1, $fn = 32);
        hull() for (x = [-sl / 2, sl / 2]) translate([x, 0, -eps]) cylinder(d = 13, h = AR_H - 4, $fn = 32);
    }
}
CAP_ID = lens_od + 2 * cap_fit; CAP_WALL = 2.2; CAP_TOP = 2;
module lens_cap() {
    difference() {
        cyl(d = CAP_ID + 2 * CAP_WALL, h = CAP_TOP + cap_depth, chamfer1 = 0.8, chamfer2 = 0.6, anchor = BOT, $fn = 160);
        up(CAP_TOP) cylinder(d = CAP_ID, h = cap_depth + 1, $fn = 160);
    }
    // crush ribs inside the rim (squash a little as the cap goes on)
    for (a = [0 : 45 : 315]) rotate(a) translate([CAP_ID / 2, 0, CAP_TOP]) cyl(d = 1.2, h = cap_depth, anchor = BOT, $fn = 12);
    // grip ridges outside
    for (a = [0 : 10 : 350]) rotate(a) translate([CAP_ID / 2 + CAP_WALL, 0, CAP_TOP + 1]) cyl(d = 1.4, h = cap_depth - 2, chamfer = 0.6, anchor = BOT, $fn = 12);
}
SD = [24.6, 2.7, 16]; MSD = [11.6, 1.5, 9];    // slot sizes: width, thickness, depth
CARD_LABEL = 16;                               // extra length at the end for a label
CAP_ART = hf_has_art(hf_lines(cap_text), icon, logo_path);
CARD_ART = hf_has_art(hf_lines(card_text), icon, logo_path);
CH_W = max(sd_slots > 0 ? SD[0] + 6 : 0, micro_slots > 0 ? 2 * (MSD[0] + 3) + 3 : 0, 30);
CH_L = 4 + sd_slots * (SD[1] + 3) + (micro_slots > 0 ? ceil(micro_slots / 2) * (MSD[1] + 3) + 2 : 0) + (CARD_ART ? CARD_LABEL : 0);
CH_H = SD[2] + 3;
module card_holder() {
    pitch_sd = SD[1] + 3; pitch_m = MSD[1] + 3;
    W = max(sd_slots > 0 ? SD[0] + 6 : 0, micro_slots > 0 ? 2 * (MSD[0] + 3) + 3 : 0, 30);
    L = 4 + sd_slots * pitch_sd + (micro_slots > 0 ? ceil(micro_slots / 2) * pitch_m + 2 : 0) + (CARD_ART ? CARD_LABEL : 0);
    H = SD[2] + 3;
    difference() {
        cuboid([L, W, H], rounding = 2, except = BOT, anchor = BOT + LEFT, $fn = 24);
        for (i = [0 : 1 : sd_slots - 1]) translate([3 + i * pitch_sd + pitch_sd / 2, 0, H - SD[2]]) cuboid([SD[1], SD[0], SD[2] + 1], anchor = BOT);
        for (i = [0 : 1 : micro_slots - 1]) translate([3 + sd_slots * pitch_sd + 2 + floor(i / 2) * pitch_m + pitch_m / 2, (i % 2 == 0 ? -1 : 1) * (MSD[0] / 2 + 1.5), H - MSD[2]]) cuboid([MSD[1], MSD[0], MSD[2] + 1], anchor = BOT);
    }
}
module gopro_knob() {
    difference() {
        union() {
            cyl(d = 20, h = 8, chamfer = 0.8, anchor = BOT, $fn = 64);
            for (a = [0 : 30 : 330]) rotate(a) translate([10, 0, 0]) cyl(d = 3, h = 8, chamfer = 0.8, anchor = BOT, $fn = 16);
        }
        down(eps) rotate([0, 0, 30]) cylinder(d = (8 + 0.25) / cos(30), h = 3.6, $fn = 6);     // M5 bolt head (open at the bed)
        down(eps) cylinder(d = 5.4, h = 10, $fn = 32);
    }
}

// ============================================================ output
if (part == "gopro_tripod") gopro_tripod();
else if (part == "gopro_camera") gopro_camera();
else if (part == "shoe_foot") shoe_foot();
else if (part == "shoe_receiver") shoe_receiver();
else if (part == "arca_plate") up(AR_H) rotate([180, 0, 0]) arca_plate();     // camera face on the bed: counterbore opens up, bevels narrow up
else if (part == "lens_cap") hf_apply_text(CAP_ART ? cap_text_style : "none", 0.6, 0, color_part) {
    lens_cap();
    hf_art_2d(hf_lines(cap_text), CAP_ID * 0.7, CAP_ID * 0.4, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, icon_top, icon_bottom, 0, logo_path);
}
else if (part == "card_holder") hf_apply_text(CARD_ART ? card_text_style : "none", 0.6, CH_H, color_part) {
    card_holder();
    // the label strip at the far end, text running across the holder
    translate([CH_L - CARD_LABEL / 2 - 1, 0]) rotate(90) hf_art_2d(hf_lines(card_text), CH_W - 8, CARD_LABEL - 5, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, icon_top, icon_bottom, 0, logo_path);
}
else if (part == "gopro_knob") up(8) rotate([180, 0, 0]) gopro_knob();         // head pocket opens up

if (part == "gopro_tripod") {
    echo("[SPEC] GoPro 3-prong mount on a tripod base: a 1/4\"-20 nut presses into the bottom (the tripod screw goes in there, through a thin printed skin above the nut); an M5 nut goes in the outer finger's hex for the GoPro screw.");
    echo("[BOM] 1|1/4\"-20 hex nut|buy|Presses into the base|01_fasteners.scad|part=nut;unit_system=imperial;size_imperial=1/4-20;thread_type=iso");
    echo("[BOM] 1|M5 × 30 mm bolt + M5 nut (or a GoPro thumb screw)|buy_or_print|Print a thumb knob: this category → GoPro Thumb Knob|28_camera_mounts.scad|part=gopro_knob");
}
if (part == "gopro_camera") {
    echo("[SPEC] GoPro 2-prong adapter for a camera: slide a 1/4\"-20 × 3/8\" hex bolt into the side slot (head inside, thread down); 5 mm sticks out for the camera. The camera holds the bolt in once it's screwed on.");
    echo("[BOM] 1|1/4\"-20 × 3/8\" hex-head bolt (steel)|buy|Slides into the base||");
}
if (part == "shoe_foot") {
    echo(str("[SPEC] Cold-shoe foot: slides into a standard camera hot / cold shoe", shoe_top == "gopro3" ? ", with a GoPro 3-prong mount on top." : ", with a 1/4\"-20 threaded hole on top: slide a 1/4\"-20 nut into the side slot."));
    if (shoe_top == "nut_1420") echo("[BOM] 1|1/4\"-20 hex nut|buy|Slides into the side slot||");
}
if (part == "shoe_receiver") {
    echo(str("[SPEC] Cold-shoe receiver ", RC_W, " × ", RC_L, " mm: prints standing on end (every layer is the same profile). Screw it to your rig; the screw head sits flush with the channel floor."));
    echo(receiver_mount == "screws_m3" ? "[BOM] 2|M3 × 8 mm countersunk screw|buy||" : "[BOM] 1|1/4\"-20 × 3/8\" flat-head (countersunk) screw|buy||");
}
if (part == "arca_plate") {
    echo(str("[SPEC] Arca-Swiss plate (prints camera-side down) ", arca_len, " × ", AR_W, " × ", AR_H, " mm (fits standard Arca clamps)  |  Camera screw ", arca_screw == "slot" ? str("slides along a ", max(0, arca_len - 26), " mm slot") : "in the center", ", counterbored from below"));
    echo("[BOM] 1|1/4\"-20 × 1/2\" socket-head or D-ring camera screw|buy|Goes up through the plate into the camera||");
    if (arca_pad > 0) echo("[BOM] 1|Thin rubber or cork sheet for the top recess|buy|Stops the camera twisting||");
}
if (part == "lens_cap") echo(str("[SPEC] Slip-on lens cap for a Ø", lens_od, " mm barrel (", r1(CAP_ID), " mm inside, with crush ribs)  |  Prints top-down; measure the barrel where the cap will sit"));
if (part == "card_holder") echo(str("[SPEC] Card holder: ", sd_slots, " SD + ", micro_slots, " microSD slots"));
if (part == "gopro_knob") {
    echo("[SPEC] GoPro thumb knob: press an M5 hex bolt's head into the bottom; use with the M5 nut in the mount's outer finger.");
    echo("[BOM] 1|M5 × 30 mm hex-head bolt|buy||01_fasteners.scad|");
}
if ((part == "lens_cap" && hf_two_color(cap_text_style, CAP_ART)) || (part == "card_holder" && hf_two_color(card_text_style, CARD_ART)))
    echo("[COLORS] Base,Text");
