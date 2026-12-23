// @title Appliance Knobs (Washer, Dryer, Stove, Oven, Grill)
// @group Knobs, Handles & Repair Parts
// Replacement knobs for D-shaft appliance controls, in the common styles. The pointer can be set to any angle
// from the shaft's flat, so the knob points where the old one did. Everything prints base-down (the shaft hole
// opens at the bed): no supports.
include <BOSL2/std.scad>
include <lib/hf_text.scad>

/* [1. Knob Style] */
// Style [fin:Fin / Bar Knob (Washer & Dryer Timers), fluted:Fluted Round Knob (Stove & Oven), chicken_head:Chicken-Head Pointer Knob, skirted_grip:Skirted Grip Knob (Grill & Gas Valves), dome:Dome Knob with Finger Ridge (Microwave & Dryer)]
style = "fin";

// Knob Diameter (mm) [25:25 mm, 30:30 mm, 35:35 mm, 40:40 mm, 45:45 mm (Default), 50:50 mm, 55:55 mm, 60:60 mm]
knob_d = 45;

// Knob Height (mm) [15:15 mm, 18:18 mm, 22:22 mm (Default), 26:26 mm, 30:30 mm, 35:35 mm]
knob_h = 22;

/* [2. Shaft] */
// Shaft Type [d635:1/4" D-Shaft (Most US Appliances), d6:6 mm D-Shaft, double_d:Double-D (Two Flats), round635:1/4" Round + Set Screw, round6:6 mm Round + Set Screw, custom_d:Custom D-Shaft — Measure It]
shaft = "d635";

// Shaft Diameter (mm) — Measure the Round Side [3:0.05:12] @show_if(shaft=custom_d|double_d)
shaft_d = 6.35;

// Across the Flat (mm) — Measure From the Flat to the Round Side (D) or Flat to Flat (Double-D) [2:0.05:12] @show_if(shaft=custom_d|double_d)
shaft_flat = 4.6;

// Where the Shaft's Flat Faces, Measured Clockwise From the Pointer (°) [0:1:359]
flat_angle = 180;

// How Deep the Shaft Goes In (mm) [10:10 mm, 12:12 mm, 15:15 mm (Default), 18:18 mm, 22:22 mm]
shaft_depth = 15;

// Shaft Fit (mm per Side) [0.00:0.00 mm (Press Fit), 0.05:0.05 mm (Snug), 0.10:0.10 mm (Standard), 0.15:0.15 mm (Loose)] @fit(snug)
shaft_fit = 0.05;

// Crush Ribs in the Hole (Grip Without a Clip)
crush_ribs = true;

// Slot for the Metal Spring Clip (Move It From the Old Knob) @show_if(shaft=d635|d6|custom_d|double_d)
clip_slot = false;

/* [3. Pointer] */
// Pointer Mark [line:Engraved Line, raised:Raised Line, arrow:Arrow on the Skirt / Edge, none:None]
pointer = "line";

/* [4. Text & Icon on Top (Fluted & Skirted Styles)] */
// Text on the Top (Empty = None) @show_if(style=fluted|skirted_grip)
top_text = "";

// Text Style [inlay:Inlaid Flush (Two Colors), raised:Raised (Two Colors, or One), engraved:Engraved (One Color)] @show_if(style=fluted|skirted_grip)
text_style = "inlay";

// Icon / Logo With the Text [none:None, lightning:⚡ Lightning, warning:⚠ Warning, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Your Logo (Upload Below)] @show_if(style=fluted|skirted_grip)
icon = "none";

// Icon on the Left @show_if(style=fluted|skirted_grip, icon=lightning|warning|power|bulb|arrow|check|home|star|heart|logo)
icon_left = true;

// Icon on the Right @show_if(style=fluted|skirted_grip, icon=lightning|warning|power|bulb|arrow|check|home|star|heart|logo)
icon_right = false;

// Icon on Top @show_if(style=fluted|skirted_grip, icon=lightning|warning|power|bulb|arrow|check|home|star|heart|logo)
icon_top = false;

// Icon on the Bottom @show_if(style=fluted|skirted_grip, icon=lightning|warning|power|bulb|arrow|check|home|star|heart|logo)
icon_bottom = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(style=fluted|skirted_grip, icon=logo)
logo_file = "";

/* [Hidden] */
logo_path = "";         // set by the server from logo_file
color_part = "all";     // the server renders "Base" and "Text" separately for two-color prints
$fn = 96;
eps = 0.01;
D = max(20, knob_d);
H = max(12, knob_h);
DEPTH = min(shaft_depth, H - 2.5);

// ------------------------------------------------------------------ shaft
ROUND = shaft == "round635" || shaft == "round6";
SD = shaft == "custom_d" || shaft == "double_d" ? shaft_d : (shaft == "d635" || shaft == "round635") ? 6.35 : 6;
SF = shaft == "custom_d" || shaft == "double_d" ? min(shaft_flat, SD - 0.3) : shaft == "d635" ? 4.75 : 4.5;   // across the flat
// The hole, in knob coordinates: the pointer is +Y; the flat faces flat_angle degrees clockwise from it.
module shaft_hole_2d() {
    d = SD + 2 * shaft_fit;
    rotate(-flat_angle) difference() {
        intersection() {
            circle(d = d, $fn = 64);
            if (!ROUND) {
                // D: one flat, facing +Y before the rotation; double-D: flats on both sides
                if (shaft == "double_d") square([2 * d, SF + 2 * shaft_fit], center = true);
                else translate([-d, -d]) square([2 * d, d + (SF - SD / 2) + shaft_fit]);
            }
        }
        // crush ribs on the round side
        if (crush_ribs) for (a = [210, 270, 330]) rotate(a) translate([d / 2 + 0.15, 0]) circle(d = 1.0, $fn = 16);
    }
    // spring-clip slot behind the flat (the clip's tongue sits here)
    if (clip_slot && !ROUND) rotate(-flat_angle) translate([-1.9, (SF - SD / 2) + shaft_fit - eps]) square([3.8, 1.0]);
}
module shaft_cut() {
    down(eps) linear_extrude(DEPTH + eps) shaft_hole_2d();
    down(eps) cylinder(d1 = SD + 1.6, d2 = SD - 0.4, h = 1.2, $fn = 48);            // lead-in
    // round shafts: a side hole for an M3 set screw (horizontal as printed: teardrop), on the pointer side
    if (ROUND) translate([0, SD / 2 + (D * 0.25), max(4, DEPTH * 0.45)]) teardrop(d = 2.6, h = D * 0.5 + 2, $fn = 20);
}

// ------------------------------------------------------------------ styles (pointer = +Y)
module skirt(d, h) { cyl(d = d, h = h, chamfer1 = 0.4, chamfer2 = 0.8, anchor = BOT, $fn = 128); }
TOP_Z = style == "fluted" ? H : style == "skirted_grip" ? H : H;
GRIP_D = D * 0.72;                                   // skirted grip: the body above the skirt
module knob_body() {
    if (style == "fin") {
        fin_w = max(8, D * 0.2);
        skirt(D, 4);
        up(3.5) cyl(d = max(SD + 8, D * 0.42), h = H - 3.5, chamfer2 = 0.8, anchor = BOT);
        up(3.5) intersection() {
            cuboid([fin_w, D - 4, H - 3.5], rounding = min(fin_w / 2 - 0.5, 3), edges = [TOP + FRONT, TOP + BACK, TOP + LEFT, TOP + RIGHT, "Z"], anchor = BOT, $fn = 24);
            cylinder(d = D - 2, h = H);
        }
    } else if (style == "fluted") {
        difference() {
            cyl(d = D, h = H, chamfer1 = 0.5, chamfer2 = 1.4, anchor = BOT);
            n = max(12, round(PI * D / 5));
            for (i = [0 : n - 1]) rotate(i * 360 / n) translate([D / 2 + 0.6, 0, 1.6]) cyl(d = 3.6, h = H - 3.4, chamfer = 1.2, anchor = BOT, $fn = 24);
        }
    } else if (style == "chicken_head") {
        // a tapered pointer: wide round at the shaft, narrowing to a rounded tip at +Y
        cyl(d = D * 0.62, h = 3, chamfer1 = 0.4, anchor = BOT);                                  // collar on the panel
        linear_extrude(H, scale = 0.94) hull() { circle(d = max(SD + 8, D * 0.5)); translate([0, D * 0.52]) circle(d = D * 0.16, $fn = 32); }   // starts on the bed
    } else if (style == "skirted_grip") {
        skirt(D, 3.5);
        up(3) difference() {
            cyl(d = GRIP_D, h = H - 3, chamfer2 = 1.2, anchor = BOT);
            n = 8;
            for (i = [0 : n - 1]) rotate(i * 360 / n + 22.5) translate([GRIP_D / 2 + GRIP_D * 0.06, 0, 1.5]) cyl(d = GRIP_D * 0.26, h = H, anchor = BOT, $fn = 32);
        }
    } else if (style == "dome") {
        dh = min(H * 0.45, D * 0.3);
        rotate_extrude($fn = 128) polygon(concat([[0, 0], [D / 2 - 0.5, 0], [D / 2, 0.5], [D / 2, H - dh]],
            [for (a = [0 : 6 : 90]) [D / 2 * cos(a), H - dh + dh * sin(a)]]));
        // finger ridge across the top, along the pointer
        intersection() {
            translate([0, 0, H - dh]) cuboid([max(6, D * 0.14), D * 0.9, dh + 4], rounding = 2.5, edges = [TOP + LEFT, TOP + RIGHT, TOP + FRONT, TOP + BACK], anchor = BOT, $fn = 24);
            scale([1, 1, (dh + 3) / (D / 2)]) translate([0, 0, (H - dh) * (D / 2) / (dh + 3)]) sphere(d = D + 2, $fn = 96);
        }
    }
}
module pointer_cut() {
    pz = style == "fin" ? H : style == "chicken_head" ? H : style == "dome" ? H : TOP_Z;
    if (pointer == "line") {
        if (style == "fin") translate([-0.7, (D - 4) / 2 - 10, H - 0.8]) cube([1.4, 9, 2]);
        else if (style == "chicken_head") translate([-0.7, D * 0.12, H - 0.8]) cube([1.4, D * 0.38, 2]);
        else if (style == "dome") translate([-0.7, D * 0.1, H - 1.2]) cube([1.4, D * 0.36, 4]);
        else translate([-0.7, D * 0.12, TOP_Z - 0.8]) cube([1.4, (style == "skirted_grip" ? GRIP_D : D) / 2 - D * 0.12 - 2, 2]);
    }
}
module pointer_add() {
    if (pointer == "raised") {
        if (style == "fin") translate([-0.8, (D - 4) / 2 - 10, H - 0.01]) cube([1.6, 8, 0.8]);
        else if (style == "fluted" || style == "skirted_grip") translate([-0.8, D * 0.12, TOP_Z - 0.01]) cube([1.6, (style == "skirted_grip" ? GRIP_D : D) / 2 - D * 0.12 - 2, 0.8]);
        else if (style == "chicken_head") translate([-0.8, D * 0.12, H - 0.01]) cube([1.6, D * 0.36, 0.8]);
    }
    if (pointer == "arrow") {
        // a raised arrowhead at the pointer edge: on the skirt (fin / grip), else on the top edge
        az = style == "fin" ? 4 : style == "skirted_grip" ? 3.5 : style == "chicken_head" ? 3 : TOP_Z;
        ay = style == "fin" || style == "skirted_grip" ? D / 2 - 4.5 : style == "chicken_head" ? D * 0.3 : D / 2 - 5;
        translate([0, ay, az - 0.01]) linear_extrude(1) polygon([[0, 3.2], [-2.6, -1.6], [2.6, -1.6]]);
    }
}
module knob() {
    difference() {
        union() { knob_body(); pointer_add(); }
        shaft_cut();
        pointer_cut();
    }
}

// ------------------------------------------------------------------ output (with optional top text)
LINES = hf_lines(top_text);
FLAT_TOP = style == "fluted" || style == "skirted_grip";
HAS_ART = FLAT_TOP && hf_has_art(LINES, icon, logo_path);
TOP_DIA = style == "skirted_grip" ? GRIP_D - 3 : D - 3;
module top_art() { translate([0, -TOP_DIA * 0.2]) hf_art_2d(LINES, TOP_DIA * 0.62, TOP_DIA * 0.3, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, icon_top, icon_bottom, 0, logo_path); }
if (HAS_ART) hf_apply_text(text_style, 0.6, TOP_Z, color_part) { knob(); top_art(); }
else if (color_part != "Text") knob();

if (hf_two_color(text_style, HAS_ART)) echo("[COLORS] Base,Text");
NAME = style == "fin" ? "Fin knob" : style == "fluted" ? "Fluted knob" : style == "chicken_head" ? "Chicken-head knob" : style == "skirted_grip" ? "Skirted grip knob" : "Dome knob";
echo(str("[SPEC] ", NAME, " Ø", D, " × ", H, " mm for a ", shaft == "custom_d" ? str(SD, " mm D-shaft (", SF, " across the flat)") : shaft == "double_d" ? str(SD, " mm double-D (", SF, " flat to flat)") :
         shaft == "d635" ? "1/4\" D-shaft" : shaft == "d6" ? "6 mm D-shaft" : shaft == "round635" ? "1/4\" round shaft" : "6 mm round shaft",
         ", ", DEPTH, " mm deep  |  Flat faces ", flat_angle, "° clockwise from the pointer  |  Prints base-down, no supports"));
if (DEPTH < 12) echo("[SPEC] WARNING: Appliance shafts usually need 12–18 mm of grip. Make the knob taller or the shaft depth bigger if it pulls off.");
if (ROUND) echo("[BOM] 1|M3 × 4 mm set screw (grub screw)|buy|Cuts its own thread in the side hole||");
if (clip_slot) echo("[SPEC] Spring clip: move the flat metal clip from the old knob into the slot behind the flat (it sits against the shaft's flat).");
