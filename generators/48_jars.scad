// @title Jars With Lids
// @group Boxes & Organizers
// Round jars with a choice of outside textures and seven kinds of lid: screw-on, bayonet, snap-on, slip-on, stopper,
// hinged and magnetic. The lid is flush with the jar. Prints without supports.
include <BOSL2/std.scad>
include <BOSL2/threading.scad>
include <lib/hf_text.scad>

/* [1. What to Make] */
// Print [both:Jar + Lid, fit:Fit Test — Just the Jar's Neck, and the Lid, jar:Only the Jar, lid:Only the Lid]
jar_part = "both";

/* [2. Lid] */
// How the Lid Closes [screw:Screw-On (Default), bayonet:Bayonet — Push Down, Short Twist, Click, snap:Snap-On, slip:Slip-On (Tea Tin Style), plug:Stopper — Pushes Into a Wide Opening, hinged:Hinged Flip-Top (Filament as the Pin), magnet:Magnetic]
lid_style = "screw";

// What's on Top of the Lid [plain:Plain — Room for Text or a Logo, knob:Knob (Printed Separately, Glued In), shaker:Shaker Holes, coin:Coin Slot, hole:One Round Hole (Straw, Yarn, Cable)]
lid_top = "plain";

// Hole Size (mm) [2:2 mm (Salt), 3.5:3.5 mm (Spices — Default), 5:5 mm, 8:8 mm (Straw), 12:12 mm (Yarn, Cable)] @show_if(lid_top=shaker|hole)
lid_hole_d = 3.5;

// TPU Gasket Ring Under the Lid — Seals Out Dust and Moisture @show_if(lid_style=screw|bayonet)
gasket = false;

// Magnets — You Need Two of Each Position [5x2:5 × 2 mm, 6x2:6 × 2 mm (Default), 6x3:6 × 3 mm, 8x3:8 × 3 mm] @show_if(lid_style=magnet)
magnet = "6x2";

/* [3. Size] */
// Inside Diameter (mm) [35:35 mm (Pills, Screws), 50:50 mm, 65:65 mm (Default), 80:80 mm, 100:100 mm (4"), 125:125 mm]
inner_d = 65;

// Inside Height (mm) [30:30 mm, 50:50 mm, 70:70 mm (Default), 100:100 mm, 140:140 mm]
inner_h = 70;

// Wall Thickness Under the Texture (mm) [1.6:1.6 mm, 2:2 mm (Default), 2.8:2.8 mm]
wall = 2;

/* [4. Outside] */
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

/* [5. Fit] */
// Lid Clearance (mm per Side) — Raise It if the Lid Binds [0.2:0.2 mm (Tight), 0.3:0.3 mm (Default), 0.45:0.45 mm (Loose)] @fit(free)
clearance = 0.3;

// Push-Fit Gap (mm per Side) — Lower It if the Lid or Stopper Is Loose [0:0 mm (Tight), 0.1:0.1 mm (Default), 0.2:0.2 mm (Easy)] @show_if(lid_style=slip|plug) @fit(snug)
push_fit = 0.1;

// How Firmly It Clicks — Print the Fit Test First if You Change It [0.6:Light, 1:Normal (Default), 1.4:Firm] @show_if(lid_style=bayonet|snap|hinged)
click = 1;

/* [6. Lid Text] */
// Text on the Lid (Empty = None) @show_if(lid_top=plain)
label = "";

// Second Line @show_if(lid_top=plain)
label2 = "";

// Lid Text Style — the Lid Prints Outside-Face Down [face_down:Flush Two-Color (Printed Text-First), engraved_bottom:Engraved (One Color)] @show_if(lid_top=plain)
text_style = "engraved_bottom";

// Icon / Logo With the Text [none:None, star:Star, heart:Heart, home:House, warning:⚠️ Warning, logo:Your Logo (SVG)] @show_if(lid_top=plain)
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
SCREW = lid_style == "screw"; BAY = lid_style == "bayonet"; SNAP = lid_style == "snap"; SLIP = lid_style == "slip";
PLUG = lid_style == "plug"; HINGE = lid_style == "hinged"; MAG = lid_style == "magnet";
PITCH = 4; STARTS = 2;
TD = SCREW ? 1.3 : BAY ? 1.5 : SNAP ? 0.7 : 0;           // depth of the thread, lugs or snap ridge
R = ID / 2 + wall;                      // jar outside, under the texture
RN = R - LW - clearance;                // neck, outside (over the thread)
MD = magnet == "5x2" ? 5 : magnet == "8x3" ? 8 : 6;
MH = magnet == "6x3" || magnet == "8x3" ? 3 : 2;
RO = PLUG ? ID / 2 : MAG ? min(ID / 2, R - MD - 2.6) : RN - TD - 1.8;    // opening
NECK = SCREW || BAY ? 10 : SNAP ? 7 : SLIP ? 12 : HINGE ? 4.5 : 0;
SH = ID / 2 - RO;                       // the inside narrows to the opening at 45°
CO = MAG ? MH + 1.8 : 1;                // and stays that narrow for this long (solid under the magnets)
HB = max(FL + IH - NECK, FL + SH + (PLUG ? 14 : HINGE ? 12 : MAG ? 8 : 4));      // shoulder: the lid sits just above it
HJ = HB + NECK;                         // jar height
GT = 1.6;                               // gasket, and how far it's squeezed
GC = gasket && (SCREW || BAY) ? GT - 0.3 : 0;
DP = texture == "smooth" ? 0 : min(tex_depth, tex_size * (texture == "bricks" || texture == "triangles" ? 0.2 : texture == "honeycomb" || texture == "weave" || texture == "pyramids" ? 0.28 : 0.4));
LINES = hf_lines(label, label2);
ART = lid_top == "plain" && hf_has_art(LINES, icon, logo_path);

// The thread: two starts, 45° flanks. Longer than needed at both ends; the jar and lid cut it to length.
module thread(ro, h) translate([0, 0, h / 2]) trapezoidal_threaded_rod(d = 2 * ro, l = h + 4, pitch = PITCH, starts = STARTS, thread_angle = 90, thread_depth = TD, blunt_start = false, bevel = false, $fn = 96);
// a cylinder with pattern p standing out from radius R by up to DP
function wavy(n, f) = [for (i = [0 : n * 12 - 1]) let(a = i * 30 / n, r = R + DP * f((i % 12) / 12)) [r * cos(a), r * sin(a)]];
module textured(h, p) {
    n0 = max(8, round(2 * PI * R / tex_size));
    n = HINGE ? 2 * ceil(n0 / 2) : n0;       // even, so the jar's and the hinged lid's patterns line up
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
// a closed solid from a (r, z) outline carried around the axis: a list of [angle, height shift]
module arc_sweep(outline, steps) {
    v = vnf_vertex_array([for (s = steps) [for (p = outline) [p[0] * cos(s[0]), p[0] * sin(s[0]), p[1] + s[1]]]], caps = true, col_wrap = true);
    vnf_polyhedron(vnf_volume(v) < 0 ? vnf_reverse_faces(v) : v, convexity = 6);
}
function arc_steps(a0, a1, z = 0) = let(n = max(2, ceil(abs(a1 - a0) / 3))) [for (i = [0 : n]) [a0 + (a1 - a0) * i / n, z]];

// ------------------------------------------------------------------ bayonet: lugs in the lid, slots in the neck
// A lug's section widens at 45° toward the lid wall; the slot is the same shape, a little bigger. Heights are above the shoulder.
LUGS = R < 45 ? 3 : 4;
TURN = 36;                              // how far the lid turns (degrees)
ZL = 4.4;                               // lug height when closed
LH2 = 0.8;                              // half the lug's height at its tip
RT = RN - TD + clearance;               // lug tip
LA = max(24, 6.6 / RT * 180 / PI);      // a lug's width (degrees)
SF = RT - clearance - 0.05;             // slot floor
ED = 1.2 / RN * 180 / PI;               // room beside a lug (degrees)
module lug() difference() {
    arc_sweep([[RT, -LH2], [RN + clearance + 0.6, -LH2 - (RN + clearance + 0.6 - RT)], [RN + clearance + 0.6, LH2 + (RN + clearance + 0.6 - RT)], [RT, LH2]], arc_steps(-LA / 2, LA / 2));
    mirror([0, 1, 0]) bump_at(0.1, -5, 10);      // mirrored: the lid is printed upside down
}
module slot() {
    ro = RN + 1; up = 0.2; dn = 0.5;
    prof = [[SF, -LH2 - dn], [RT, -LH2 - dn], [ro, -LH2 - dn - (ro - RT)], [ro, LH2 + up + (ro - RT)], [RT, LH2 + up], [SF, LH2 + up]];
    // the slot leads down 0.5 mm over the first part of the turn, which pulls the lid onto the rim
    arc_sweep(prof, [for (i = [0 : 24]) let(a = LA / 2 + ED - 1.5 - i * (LA + TURN + 1.3 * ED - 1.5) / 24, t = min(1, max(0, i / 24 * 1.5 - 0.35))) [a, 0.5 * (1 - t)]]);
    arc_sweep([[SF - 0.02, -LH2 - dn + 0.4], [RT, -LH2 - dn + 0.4], [ro, -LH2 - dn - (ro - RT) + 0.4], [ro, NECK], [SF - 0.02, NECK]], arc_steps(-LA / 2 - ED, LA / 2 + ED));
}
// A bump on the slot's floor drops into a notch in the middle of the lug at the end of the turn: that's the click.
// It has a gentle slope on the way in and a steeper one on the way out. The lid and neck are stiff, so a little goes a
// long way: in test prints an overlap of 0.33 mm only closed when forced, and 0.45 mm wouldn't close at all. Wide jars
// have a fourth lug and more leverage to overcome, so theirs is smaller.
CLICK = click * (LUGS == 4 ? 0.13 : 0.18);
module bump_at(gap, z0, h) {
    b = 0.6;                            // starts this far inside the lug's tip circle
    in = (CLICK + b) / tan(15); out = (CLICK + b) / tan(30);
    translate([0, 0, z0]) linear_extrude(h) offset(delta = gap) polygon([for (q = [[-0.5 - out, -b - 0.6], [-0.5 - out, -b], [-0.5, CLICK], [0.5, CLICK], [0.5 + in / 2, (CLICK - b) / 2], [0.5 + in, -b], [0.5 + in, -b - 0.6]])
        let(a = q[0] / RT * 180 / PI) [(RT + q[1]) * cos(a), (RT + q[1]) * sin(a)]]);
}
// raised ridges on the jar and the lid that line up when it's fully closed, taller than any pattern
RE = R + DP + 1.2;
module ridge(h) linear_extrude(h) polygon([[-2.5, -R + 0.6], [-1.2, -RE], [1.2, -RE], [2.5, -R + 0.6]]);
module jar_ridge() translate([0, 0, HB]) hull() { translate([0, 0, -3]) ridge(3); translate([-1.2, -R, -3 - (RE - R)]) cube([2.4, 0.6, 1]); }
module bump() rotate(-TURN) bump_at(0, HB + ZL - 2.6, 5.2);

// ------------------------------------------------------------------ snap-on: a ridge around the neck, another inside the lid
SE = (0.1 + 0.0025 * RN) * click;       // how far they overlap; kept small, like the bayonet's bump
SZ = 2.2;                               // the lid's ridge, above the shoulder
SN = SZ + 0.45 + SE;                    // the neck's: the 45° faces meet when the lid is down

// ------------------------------------------------------------------ hinge: two knuckles on the jar, one on the lid
BR = 3.2;                               // knuckle
HL = min(22, R * 0.75);                 // all three together
HY = R + max(DP, lid_side == "smooth" ? 0 : 1) + 0.6 + BR;      // pin, at the height where jar and lid meet
module knuckle_2d() {                   // (y, z), z = 0 at the pin
    circle(r = BR, $fn = 40);
    hull() { intersection() { circle(r = BR, $fn = 40); translate([-20, -20]) square([40, 19.7]); } translate([R - 8 - HY, -(HY - R + 8) - BR * 1.414]) square([0.1, HY - R + 8 + BR * 1.414 - 0.3]); }
}
module knuckle(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) translate([HY, 0]) knuckle_2d();
module pin_hole(d) translate([-HL, HY, 0]) rotate([0, 90, 0]) cylinder(d = d, h = 2 * HL, $fn = 24);

// ------------------------------------------------------------------ jar
BAND = texture == "smooth" ? 0 : min(label_band, HB - 8);
MN = R < 30 ? 4 : R < 50 ? 6 : 8;       // magnets on each part
MR = R - 1.3 - MD / 2;
module magnets(z) for (i = [0 : MN - 1]) rotate((i + 0.5) * 360 / MN - 90) translate([MR, 0, z]) cylinder(d = MD + 0.2, h = MH + 5, $fn = 40);
module neck() {
    if (SCREW) translate([0, 0, HB - 1]) intersection() { thread(RN, NECK + 1); rotate_extrude($fn = 124) polygon([[0, 0], [RN + 1, 0], [RN + 1, NECK - 1.2], [RN - TD - 0.17, NECK + 1], [0, NECK + 1]]); }
    else if (BAY) difference() {
        translate([0, 0, HB - 1]) cylinder(r1 = RN, r2 = RN, h = NECK + 1);
        for (i = [0 : LUGS - 1]) rotate(i * 360 / LUGS) translate([0, 0, HB + ZL]) slot();
    }
    else if (SNAP) translate([0, 0, HB]) rotate_extrude() polygon([[0, -1], [RN - TD, -1], [RN - TD, SN - 0.2 - TD], [RN, SN - 0.2], [RN, SN + 0.2], [RN - TD, SN + 0.2 + TD], [RN - TD, NECK - 0.5], [RN - TD - 0.5, NECK], [0, NECK]]);
    else if (NECK > 0) translate([0, 0, HB]) rotate_extrude() polygon([[0, -1], [RN, -1], [RN, NECK - 0.8], [RN - 0.8, NECK], [0, NECK]]);
    if (BAY) for (i = [0 : LUGS - 1]) rotate(i * 360 / LUGS) bump();
    if (HINGE) translate([0, 0, HB]) catch(RN, clearance + 0.25 * click);
}
// hinged lid: a low ridge at the front of the neck; the lid has a matching groove
module catch(r, h) translate([0, 0, 1.9]) arc_sweep([[r - 0.5, -h - 0.5 - 0.15], [r + h, -0.15], [r + h, 0.15], [r - 0.5, h + 0.5 + 0.15]], arc_steps(-110, -70));
module jar() difference() {
    union() {
        textured(HB, texture);
        neck();
        if (BAY) jar_ridge();
        if (HINGE) translate([0, 0, HB]) for (s = [-1, 1]) knuckle(s > 0 ? HL / 6 + 0.2 : -HL / 2, s > 0 ? HL / 2 : -HL / 6 - 0.2);
    }
    // inside: straight, then narrowing to the opening
    rotate_extrude() polygon(concat([[0, FL], [ID / 2 - 1.5, FL], [ID / 2, FL + 1.5]], SH > 0.01 ? [[ID / 2, HB - SH - CO], [RO, HB - CO]] : [], [[RO, HJ - 0.6], [RO + 0.8, HJ + 0.2], [RO + 0.8, HJ + 1], [0, HJ + 1]]));
    if (BAND > 0) translate([0, 0, HB / 2]) rotate(0.77) rotate_extrude($fn = 142) polygon([[R + 0.06, -BAND / 2], [R + 0.06, BAND / 2], [R + 10, BAND / 2 + 10], [R + 10, -BAND / 2 - 10]]);
    if (MAG) magnets(HB - MH - 0.2);
    if (HINGE) translate([0, 0, HB]) pin_hole(2);
    // a notch for a fingernail or coin
    if (SNAP || MAG) translate([-6, -R - 10, HB - 1.6]) cube([12, 11.5, 5]);
}

// ------------------------------------------------------------------ lid, outside face down
CAP = PLUG ? 8 : MAG ? LT + MH + 0.6 : LT + NECK + GC - 0.4;      // height of the lid's side; screw-type lids stop 0.4 mm above the shoulder
IZ = LT + GC + NECK;                    // print height that matches the jar's shoulder
module lid_shell() textured(CAP, lid_side == "same" ? texture : lid_side == "ribs" && texture != "smooth" ? "ribs" : lid_side == "ribs" ? "grip" : "smooth");
PD = 10;                                // stopper depth
module lid_top_cut() {
    if (lid_top == "shaker") { p = SHD + 2.2; rm = TOP_R - SHD / 2; n = ceil(rm / p) + 1;
        for (i = [-n : n], j = [-n : n]) let(x = (i + j / 2) * p, y = j * p * 0.866) if (norm([x, y]) <= rm) translate([x, y, -1]) cylinder(d = SHD, h = LT + 2, $fn = 24); }
    if (lid_top == "hole") translate([0, 0, -1]) cylinder(d = SHD, h = LT + 2);
    if (lid_top == "coin" && COIN) translate([0, 0, LT / 2]) cuboid([29, 3.4, LT + 2], rounding = 1.6, edges = "Z");
    if (lid_top == "knob") translate([0, 0, -1]) cylinder(d = 8 + 2 * push_fit, h = LT + 2);
}
TOP_R = (PLUG ? RO - 3 : MAG ? RO - 2.5 : RO) - 1.5;      // free inside the lid
SHD = min(max(1, lid_hole_d), TOP_R);
COIN = TOP_R > 15.5;
module lid() difference() {
    union() {
        difference() {
            union() {
                lid_shell();
                if (BAY) mirror([0, 1, 0]) ridge(CAP);
                if (PLUG) translate([0, 0, CAP - 1]) rotate_extrude() let(r = RO - push_fit) polygon([[0, 0], [r - 0.6, 0], [r - 0.6, 1.8], [r, 2.4], [r - 0.4, PD], [r - 1.2, PD + 1], [0, PD + 1]]);
                if (MAG) translate([0, 0, CAP - 1]) cylinder(r1 = RO - 0.35, r2 = RO - 0.7, h = 4);
                if (HINGE) {
                    translate([0, 0, IZ]) knuckle(-HL / 6 + 0.2, HL / 6 - 0.2);
                    translate([0, -R - max(DP, 1) + 1, 0]) linear_extrude(CAP) hull() for (s = [-1, 1]) translate([s * 5, 0]) circle(r = 3, $fn = 24);      // thumb tab
                }
            }
            if (HINGE) translate([-100, -100, -50]) cube([200, 300, 50]);      // the knuckle's slope ends at the bed
            // inside
            if (SCREW) {
                translate([0, 0, LT]) cylinder(r = RN - TD + clearance, h = 40);
                intersection() { translate([0, 0, LT]) thread(RN + clearance, NECK + GC + 1); translate([0, 0, LT + GC]) cylinder(r = R + 1, h = NECK + 2); }
                translate([0, 0, CAP - 1]) cylinder(r1 = RN + clearance - 0.95, r2 = RN + clearance + 0.13, h = 1.08);
            } else if (PLUG || MAG) translate([0, 0, LT]) cylinder(r = PLUG ? RO - push_fit - 2.6 : RO - 2.5, h = 40);
            else {
                translate([0, 0, LT]) cylinder(r = RN + clearance, h = 40);
                translate([0, 0, CAP - 0.6]) cylinder(r1 = RN + clearance - 0.05, r2 = RN + clearance + 0.6, h = 0.65);
            }
            if (MAG) magnets(CAP - MH - 0.2);
            if (HINGE) { translate([0, 0, IZ]) pin_hole(2.3); translate([0, 0, IZ - 3.8]) catch(RN + 0.1, clearance + 0.25 * click); }
        }
        if (BAY) translate([0, 0, IZ - ZL]) for (i = [0 : LUGS - 1]) rotate(TURN + i * 360 / LUGS) lug();      // patterns line up when it's closed
        // short ridges, so the lid can flex over the neck between them
        if (SNAP) translate([0, 0, IZ - SZ]) for (i = [0 : LUGS - 1]) rotate(90 + i * 360 / LUGS) arc_sweep([[RN - SE, -0.2], [RN + clearance + 0.5, -0.7 - SE - clearance], [RN + clearance + 0.5, 0.7 + SE + clearance], [RN - SE, 0.2]], arc_steps(-13, 13));
        // slip-on: eight pads carry the friction, so the lid isn't gripped all the way round
        if (SLIP) for (i = [0 : 7]) rotate(i * 45) intersection() {
            translate([RN + push_fit + 1.5, 0, LT - 0.5]) { cylinder(r = 1.5, h = CAP - LT - 1.5, $fn = 32); translate([0, 0, CAP - LT - 1.5]) cylinder(r1 = 1.5, r2 = 0.7, h = 0.8, $fn = 32); }
            cylinder(r = RN + clearance + 0.5, h = 60);
        }
    }
    lid_top_cut();
}
// flat rings and knobs beside the lid
module gasket_ring() difference() { cylinder(r = RN - TD + clearance - 0.15, h = GT); translate([0, 0, -1]) cylinder(r = RO - 0.6, h = GT + 2); }
KD = min(30, max(16, R * 0.65));
module knob() {
    rotate_extrude() polygon([[0, 0], [KD / 2 - 1, 0], [KD / 2, 1], [KD / 2, 5], [6, 5 + KD / 2 - 6], [6, 7 + KD / 2 - 6], [4, 7 + KD / 2 - 6], [4, 7 + KD / 2 - 6 + LT - 0.6], [3.6, 7 + KD / 2 - 6 + LT - 0.2], [0, 7 + KD / 2 - 6 + LT - 0.2]]);
}
FIT = jar_part == "fit"; BOTH = jar_part == "both" || FIT;
// fit test: only the top of the jar, down to its straight wall
ZC = max(0, HB - (HINGE ? 16 : PLUG ? 12 : SH + CO + 3));
module jar_top() translate([0, 0, -ZC]) intersection() { jar(); translate([-500, -500, ZC]) cube(1000); }
GR = R + max(DP, 1);
if (jar_part != "lid" && color_part != "Text") translate([BOTH ? -GR - 4 : 0, 0, 0]) if (FIT) jar_top(); else jar();
if (jar_part != "jar") translate([BOTH ? GR + 4 : 0, 0, 0]) hf_apply_text(ART ? text_style : "none", 0.6, 0, color_part) {
    lid();
    hf_art_2d(LINES, R * 1.5, R * 0.9, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, false, false, 0, logo_path);
}

ROW = 2 * GR + (HINGE ? 18 : 8);
if (jar_part != "jar" && color_part != "Text") {
    if (GC > 0) translate([BOTH ? -GR - 2 : 2, ROW, 0]) gasket_ring();
    if (lid_top == "knob" && !FIT) translate([BOTH ? GR + 6 : GR + KD, GC > 0 && jar_part == "lid" ? 0 : ROW, 0]) knob();
}

// ------------------------------------------------------------------ messages
ML = (PI * ID * ID / 4 * (HB - SH - FL) + PI * RO * RO * (NECK + SH) - (PLUG ? PI * RO * RO * 1 : 0)) / 1000;
if (jar_part != "jar" && hf_two_color(text_style, ART)) echo("[COLORS] Base,Text");
echo(str("[PARTS] ", str_join(concat(jar_part == "lid" ? [] : ["Jar"], BOTH && GC > 0 ? ["Gasket_TPU"] : [], jar_part == "jar" ? [] : ["Lid"], jar_part == "lid" && GC > 0 ? ["Gasket_TPU"] : [],
    jar_part != "jar" && !FIT && lid_top == "knob" ? ["Knob"] : []), ",")));
echo(str("[SPEC] Jar: ", r1(2 * (R + DP)), " mm across, ", r1(HB + (PLUG || MAG ? CAP : NECK + GC + LT)), " mm tall with its lid  |  Inside ", r1(ID), " × ", r1(HJ - FL), " mm, about ", round(ML / 5) * 5, " ml  |  Opening ", r1(2 * RO), " mm"));
if (jar_part != "jar") echo(str("[SPEC] ", SCREW ? "Screw-on lid: a bit over one turn." : BAY ? str("Bayonet lid: line up the ", LUGS, " lugs with the gaps, push down and turn clockwise, past the click, until the ridges on the jar and lid line up (about a tenth of a turn).") :
    SNAP ? "Snap-on lid: press down all around. To open it, lift at the notch." : SLIP ? "Slip-on lid: slides down over the neck and holds by friction." : PLUG ? "Stopper: pushes into the opening and holds by friction. Twist it as you pull." :
    HINGE ? str("Hinged lid: cut ", ceil(HL), " mm of 1.75 mm filament and push it through the hinge as the pin. Lift the tab to open.") :
    str("Magnetic lid: glue ", MN, " magnets into the jar and ", MN, " into the lid. Check each pair attracts before gluing: the lid's magnets face the other way.")));
if (GC > 0 && jar_part != "jar") echo("[SPEC] Print the gasket in TPU, on its own. Push it past the threads or lugs until it lies flat inside the lid.");
if (FIT) echo("[SPEC] Fit test: the jar has no bottom. Once the lid closes the way you like, print Jar + Lid with the same settings.");
if (lid_top == "knob" && jar_part != "jar") echo("[SPEC] Glue the knob's peg into the hole in the lid.");
echo("[SPEC] Not watertight or food-safe as printed: layer lines let liquids through and hold germs. Fine for wrapped or dry things.");
if (lid_top != "plain" && hf_has_art(LINES, icon, logo_path)) echo("[SPEC] WARNING: Text and icons only go on a plain lid. Choose Plain, or clear them.");
if (MAG && RO < ID * 0.35) echo(str("[SPEC] WARNING: The magnets leave an opening of only ", r1(2 * RO), " mm. Make the jar wider, or use smaller magnets."));
if (lid_top == "coin" && !COIN) echo("[SPEC] WARNING: The lid is too small for a coin slot. Make the jar wider.");
if ((lid_top == "shaker" || lid_top == "hole") && SHD < lid_hole_d) echo(str("[SPEC] WARNING: That hole is too big for this lid: using ", r1(SHD), " mm."));
if (MAG && jar_part != "jar") echo(str("[BOM] ", 2 * MN, "|", MD, " × ", MH, " mm round magnet|buy|Half in the jar, half in the lid||"));
if (HINGE && jar_part != "jar") echo(str("[BOM] 1|", ceil(HL), " mm piece of 1.75 mm filament (hinge pin)|buy|A leftover piece is fine||"));
if (DP < tex_depth && texture != "smooth") echo(str("[SPEC] WARNING: That's too deep for this pattern to print cleanly: using ", r1(DP), " mm."));
if (BAND < label_band && texture != "smooth") echo(str("[SPEC] WARNING: The jar is too short for that label band: using ", r1(BAND), " mm."));
