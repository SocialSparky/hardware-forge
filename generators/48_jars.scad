// @title Jars With Twist Lids
// @group Boxes & Organizers
// Round jars with a screw-on lid and a choice of outside textures. The lid is flush with the jar and closes in a bit
// over one turn. Prints without supports.
include <BOSL2/std.scad>
include <BOSL2/threading.scad>
include <lib/hf_text.scad>

/* [1. What to Make] */
// Print [both:Jar + Lid, jar:Only the Jar, lid:Only the Lid]
jar_part = "both";

/* [2. Size] */
// Inside Diameter (mm) [35:35 mm (Pills, Screws), 50:50 mm, 65:65 mm (Default), 80:80 mm, 100:100 mm (4"), 125:125 mm]
inner_d = 65;

// Inside Height (mm) [30:30 mm, 50:50 mm, 70:70 mm (Default), 100:100 mm, 140:140 mm]
inner_h = 70;

// Wall Thickness Under the Texture (mm) [1.6:1.6 mm, 2:2 mm (Default), 2.8:2.8 mm]
wall = 2;

/* [3. Outside] */
// Texture [smooth:Smooth, ribs:Ribs (Vertical), flutes:Flutes (Hollow Grooves), waves:Soft Waves, spiral:Spiral Ribs, facets:Facets (Cut-Glass Look), diamonds:Diamonds (Knurled), pyramids:Studs, dots:Bumps (Hobnail), honeycomb:Honeycomb, triangles:Triangles, bricks:Bricks, weave:Checker Weave, cubes:Stacked Cubes, stone:Rough Stone]
texture = "diamonds";

// Pattern Size (mm) [4:4 mm (Fine), 7:7 mm (Default), 10:10 mm, 15:15 mm (Bold)] @show_if(texture=!smooth)
tex_size = 7;

// Pattern Depth (mm) [0.6:0.6 mm (Subtle), 1:1 mm (Default), 1.5:1.5 mm, 2:2 mm (Deep)] @show_if(texture=!smooth)
tex_depth = 1;

// Smooth Band for a Label (mm High, 0 = None) [0:0 (None), 20:20 mm, 30:30 mm, 45:45 mm] @show_if(texture=!smooth)
label_band = 0;

// Side of the Lid [ribs:Ribs (Easy Grip), same:Same Texture as the Jar, smooth:Smooth]
lid_side = "ribs";

/* [4. Fit] */
// Thread Clearance (mm per Side) — Raise It if the Lid Binds [0.2:0.2 mm (Tight), 0.3:0.3 mm (Default), 0.45:0.45 mm (Loose)] @fit(free)
clearance = 0.3;

/* [5. Lid Text] */
// Text on the Lid (Empty = None)
label = "";

// Second Line
label2 = "";

// Lid Text Style — the Lid Prints Outside-Face Down [face_down:Flush Two-Color (Printed Text-First), engraved_bottom:Engraved (One Color)]
text_style = "engraved_bottom";

// Icon / Logo With the Text [none:None, star:Star, heart:Heart, home:House, warning:⚠️ Warning, logo:Your Logo (SVG)]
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
$fn = 128;
function r1(x) = round(x * 10) / 10;
ID = max(25, inner_d);
IH = max(20, inner_h);
FL = 2;                                 // floor
LT = 2.4;                               // lid top
LW = 1.8;                               // lid wall outside its thread
TD = 1.3;                               // thread depth
PITCH = 4; STARTS = 2;
R = ID / 2 + wall;                      // jar outside, under the texture
RN = R - LW - clearance;                // thread, outside
RO = RN - TD - 1.8;                     // opening
NECK = 10;
SH = ID / 2 - RO;                       // the inside narrows to the opening at 45°
HB = max(FL + IH - NECK, FL + SH + 4);  // shoulder: the lid sits just above it
HJ = HB + NECK;                         // jar height
DP = texture == "smooth" ? 0 : min(tex_depth, tex_size * (texture == "bricks" || texture == "triangles" ? 0.2 : texture == "honeycomb" || texture == "weave" || texture == "pyramids" ? 0.28 : 0.4));
LINES = hf_lines(label, label2);
ART = hf_has_art(LINES, icon, logo_path);

// The thread: two starts, 45° flanks. Longer than needed at both ends; the jar and lid cut it to length.
module thread(ro, h) translate([0, 0, h / 2]) trapezoidal_threaded_rod(d = 2 * ro, l = h + 4, pitch = PITCH, starts = STARTS, thread_angle = 90, thread_depth = TD, blunt_start = false, bevel = false, $fn = 96);
// a cylinder with pattern p standing out from radius R by up to DP
function wavy(n, f) = [for (i = [0 : n * 12 - 1]) let(a = i * 30 / n, r = R + DP * f((i % 12) / 12)) [r * cos(a), r * sin(a)]];
module textured(h, p) {
    n = max(8, round(2 * PI * R / tex_size));
    // the library's tiles, with their edges sloped 45° so they print without supports: [tile, width, height]
    b = DP / tex_size;
    st = p == "diamonds" ? ["diamonds", 1, 1] : p == "pyramids" ? [texture("trunc_pyramids_vnf", border = b * 1.1), 1, 1] : p == "dots" ? ["dots", 1, 1] :
         p == "honeycomb" ? [texture("hex_grid", border = b * 1.1), 1, 1.732] : p == "triangles" ? [texture("tri_grid", border = b * 0.62), 1.7, 2.944] :
         p == "bricks" ? [texture("bricks_vnf", gap = 0.08, border = b * 1.9), 1.9, 1.2] : p == "weave" ? [texture("checkers", border = b * 1.1), 1, 1] :
         p == "cubes" ? ["cubes", 1, 1] : [texture("rough", n = 12), 5, 5];
    if (p == "smooth") cylinder(r = R, h = h);
    else if (p == "ribs") linear_extrude(h) polygon(wavy(n, function(t) max(0, min(1, 2.2 - abs(t - 0.5) * 6))));
    else if (p == "flutes") linear_extrude(h) polygon(wavy(n, function(t) 1 - sqrt(max(0, 1 - pow(2 * t - 1, 2)))));
    else if (p == "waves") linear_extrude(h) polygon(wavy(n, function(t) 0.5 - 0.5 * cos(360 * t)));
    else if (p == "spiral") linear_extrude(h, twist = -h * 40 / R, slices = max(8, ceil(h / 0.8))) polygon(wavy(n, function(t) 0.5 - 0.5 * cos(360 * t)));
    else if (p == "facets") facets(h, max(6, round(n * 0.7)));
    else cyl(r = R, h = h, anchor = BOTTOM, texture = st[0], tex_size = [tex_size * st[1], tex_size * st[2]], tex_depth = DP);
}
// rings of points, each turned half a step from the last, joined by flat triangles
module facets(h, n) {
    rows = max(1, round(h / (tex_size * 1.4))); rr = (R + 0.05) / cos(180 / n);
    pts = [for (j = [0 : rows], i = [0 : n - 1]) let(a = (i + (j % 2) / 2) * 360 / n, q = rr + (j % 2 == 0 ? DP * 0.5 : 0)) [q * cos(a), q * sin(a), j * h / rows]];
    fs = [for (j = [0 : rows - 1], i = [0 : n - 1]) let(k = (i + 1) % n, a = j * n + i, b = j * n + k, c = a + n, d = b + n)
             each (j % 2 == 0 ? [[a, c, b], [b, c, d]] : [[a, c, d], [a, d, b]])];
    polyhedron(concat(pts), concat(fs, [[for (i = [0 : n - 1]) i], [for (i = [n - 1 : -1 : 0]) rows * n + i]]), convexity = 6);
}
BAND = texture == "smooth" ? 0 : min(label_band, HB - 8);
module jar() difference() {
    union() {
        textured(HB, texture);
        // neck and thread, sloped at the rim so the lid finds its way on
        translate([0, 0, HB - 1]) intersection() { thread(RN, NECK + 1); rotate_extrude($fn = 124) polygon([[0, 0], [RN + 1, 0], [RN + 1, NECK - 1.2], [RN - TD - 0.17, NECK + 1], [0, NECK + 1]]); }
    }
    // inside: straight, then narrowing to the opening
    rotate_extrude() polygon([[0, FL], [ID / 2 - 1.5, FL], [ID / 2, FL + 1.5], [ID / 2, HB - SH - 1], [RO, HB - 1], [RO, HJ - 0.6], [RO + 0.8, HJ + 0.2], [RO + 0.8, HJ + 1], [0, HJ + 1]]);
    if (BAND > 0) translate([0, 0, HB / 2]) rotate(0.77) rotate_extrude($fn = 142) polygon([[R + 0.06, -BAND / 2], [R + 0.06, BAND / 2], [R + 10, BAND / 2 + 10], [R + 10, -BAND / 2 - 10]]);
}
LH = LT + NECK - 0.4;                   // lid height: closes on the rim, 0.4 mm above the shoulder
module lid() difference() {
    textured(LH, lid_side == "same" ? texture : lid_side == "ribs" && texture != "smooth" ? "ribs" : lid_side == "ribs" ? "grip" : "smooth");
    intersection() { translate([0, 0, LT]) thread(RN + clearance, NECK + 1); translate([0, 0, LT]) cylinder(r = R + 1, h = NECK + 2); }
    translate([0, 0, LH - 1]) cylinder(r1 = RN + clearance - 0.95, r2 = RN + clearance + 0.13, h = 1.08);
}
GR = R + max(DP, 1);
if (jar_part != "lid" && color_part != "Text") translate([jar_part == "both" ? -GR - 4 : 0, 0, 0]) jar();
if (jar_part != "jar") translate([jar_part == "both" ? GR + 4 : 0, 0, 0]) hf_apply_text(ART ? text_style : "none", 0.6, 0, color_part) {
    lid();
    hf_art_2d(LINES, R * 1.5, R * 0.9, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, false, false, 0, logo_path);
}

// ------------------------------------------------------------------ messages
ML = (PI * ID * ID / 4 * (HB - SH - FL) + PI * RO * RO * (NECK + SH)) / 1000;
if (jar_part != "jar" && hf_two_color(text_style, ART)) echo("[COLORS] Base,Text");
echo(jar_part == "both" ? "[PARTS] Jar,Lid" : jar_part == "jar" ? "[PARTS] Jar" : "[PARTS] Lid");
echo(str("[SPEC] Jar: ", r1(2 * (R + DP)), " mm across, ", r1(HJ + LT), " mm tall with its lid  |  Inside ", r1(ID), " × ", r1(HJ - FL), " mm, about ", round(ML / 5) * 5, " ml  |  Opening ", r1(2 * RO), " mm"));
echo("[SPEC] Not watertight or food-safe as printed: layer lines let liquids through and hold germs. Fine for wrapped or dry things.");
if (DP < tex_depth && texture != "smooth") echo(str("[SPEC] WARNING: That's too deep for this pattern to print cleanly: using ", r1(DP), " mm."));
if (BAND < label_band && texture != "smooth") echo(str("[SPEC] WARNING: The jar is too short for that label band: using ", r1(BAND), " mm."));
