// @title Tags, Labels & Plates
// @group Labels, Gauges & Jigs
// Name tags, equipment / panel labels, cable flags and desk signs, with raised, recessed, inlaid or
// face-down text, built-in icons, your own SVG logo, and true two-color output (Base + Text parts in the .3MF).
include <BOSL2/std.scad>

/* [1. What to Make] */
// Tag Type [keychain:Keychain / Bag Tag (Ring Hole), label_plate:Label Plate (Equipment, Panel, Shelf, Door), cable_flag:Cable Flag (Zip-Ties onto a Wire or Cable), desk_sign:Desk Sign (Plate + Stand)]
tag_type = "label_plate";

// Text Line 1
line1 = "MAIN PANEL";

// Text Line 2 (Leave Empty for One Line)
line2 = "";

// Batch: Many Different Tags at Once — Separate Tags with ;  and Lines with |   (e.g. KITCHEN;BATH;GARAGE|20A). Overrides the Lines Above.
batch_text = "";

// Copies of Each Tag [1:1, 2:2, 3:3, 4:4, 5:5, 6:6, 8:8, 10:10]
copies = 1;

/* [2. Text Style & Colors] */
// Text Style [raised:Raised (Two Colors, or One), inlay:Inlaid Flush (Two Colors — Smooth Top), face_down:Face-Down Flush (Two Colors — Glossy Bed-Side Face, Printed Text-First), recessed:Engraved (One Color)]
text_style = "inlay";

// Text Thickness / Depth (mm) — 3 Layers at 0.2 mm = 0.6 [0.4:0.4 mm, 0.6:0.6 mm (Default), 0.8:0.8 mm, 1.0:1.0 mm, 1.2:1.2 mm]
text_thickness = 0.6;

// Font [Liberation Sans:style=Bold:Sans Bold, Liberation Sans:Sans Regular, Liberation Sans Narrow:style=Bold:Narrow Bold (Fits More), Liberation Serif:style=Bold:Serif Bold, Liberation Mono:style=Bold:Mono Bold (Wire Numbers)]
font = "Liberation Sans:style=Bold";

// Text Height (mm, 0 = Auto-Fit) [0:Auto-Fit, 4:4 mm, 5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm]
text_size = 0;

// Border Around the Edge (Text Color) [none:None, thin:Thin (1.0 mm), bold:Bold (1.8 mm)]
border = "thin";

/* [3. Icons & Logos — Two Art Slots] */
// Art 1 [none:None, lightning:⚡ Lightning (Electrical), warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet / Receptacle, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Uploaded Logo 1]
icon = "none";

// Art 1 Placement [left:Left of the Text, right:Right of the Text, both:Both Sides (Left + Right), top:Top Center (Above the Text), bottom:Bottom Center (Below the Text), only:Art Only — No Text]
icon_place = "left";

// Art 2 [none:None, lightning:⚡ Lightning (Electrical), warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet / Receptacle, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo2:🖼️ Uploaded Logo 2]
icon2 = "none";

// Art 2 Placement [right:Right of the Text, left:Left of the Text, both:Both Sides (Left + Right), top:Top Center (Above the Text), bottom:Bottom Center (Below the Text)]
icon2_place = "right";

// Icon / Logo Size (mm, 0 = Auto) [0:Auto, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm]
art_size = 0;

// Logo 1 File (Upload an SVG with 🖼️ in the Visual Panel)
logo_file = "";

// Logo 2 File (Upload an SVG with 🖼️ in the Visual Panel)
logo2_file = "";

/* [4. Size & Mounting] */
// Plate Width (mm, 0 = Auto from the Text) [0:Auto, 40:40 mm, 50:50 mm, 60:60 mm, 75:75 mm, 90:90 mm, 100:100 mm, 120:120 mm, 150:150 mm, 200:200 mm]
plate_w = 0;

// Plate Height (mm) [10:10 mm (Wire / Breaker Label), 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm, 60:60 mm, 80:80 mm]
plate_h = 20;

// Plate Thickness (mm) [1.2:1.2 mm (Flexible), 1.6:1.6 mm, 2:2 mm (Default), 2.4:2.4 mm, 3:3 mm, 4:4 mm]
plate_t = 2;

// Corner Radius (mm) [0:Square, 1:1 mm, 2:2 mm, 3:3 mm (Default), 5:5 mm, 8:8 mm]
corner_r = 3;

// How the Label Plate Mounts [none:Nothing (Tape or Glue), screws:2 Countersunk Screw Holes, magnets:2 Magnet Pockets in the Back] @show_if(tag_type=label_plate)
mount = "none";

// Screw Size [3:#4 / M3, 3.5:#6 / M3.5, 4:#8 / M4] @show_if(tag_type=label_plate, mount=screws)
screw_d = 3.5;

// Magnet Size (Diameter × Thickness) [6x2:6 × 2 mm, 8x2:8 × 2 mm, 10x2:10 × 2 mm, 10x3:10 × 3 mm, 12x3:12 × 3 mm] @show_if(tag_type=label_plate, mount=magnets)
magnet = "8x2";

// Keychain Hole Diameter (mm) [4:4 mm, 5:5 mm (Split Ring), 6:6 mm, 8:8 mm (Lanyard)] @show_if(tag_type=keychain)
ring_hole = 5;

// Cable Diameter — Sets the Zip-Tie Slot Spacing (mm) [3:3 mm, 5:5 mm, 8:8 mm, 12:12 mm, 20:20 mm, 30:30 mm] @show_if(tag_type=cable_flag)
cable_d = 8;

// How Far the Desk Sign Leans Back [15:15°, 20:20° (Default), 30:30°] @show_if(tag_type=desk_sign)
sign_angle = 20;

/* [5. Fit] */
// Fit of the Sign in Its Stand (mm Clearance) [0.15:0.15 mm (Snug), 0.25:0.25 mm, 0.35:0.35 mm (Loose)] @fit(free) @show_if(tag_type=desk_sign)
slot_fit = 0.25;

/* [Hidden] */
color_part = "all";        // the server renders "Base" and "Text" separately for the multi-color .3MF
logo_path = "";            // set by the server from logo_file (an uploaded SVG)
logo2_path = "";           // set by the server from logo2_file
$fn = 48;
eps = 0.01;

// ------------------------------------------------------------------ strings
function _split(s, sep, i = 0, cur = "", acc = []) =
    i >= len(s) ? concat(acc, [cur]) :
    s[i] == sep ? _split(s, sep, i + 1, "", concat(acc, [cur])) : _split(s, sep, i + 1, str(cur, s[i]), acc);
function _ltrim(s, i = 0) = i < len(s) && s[i] == " " ? _ltrim(s, i + 1) : i >= len(s) ? "" : _sub(s, i, len(s));
function _rtrim(s, j = -1) = let(k = j < 0 ? len(s) - 1 : j) k >= 0 && s[k] == " " ? _rtrim(s, k - 1) : _sub(s, 0, k + 1);
function _sub(s, a, b) = a >= b ? "" : str(s[a], _sub(s, a + 1, b));
function trim(s) = _rtrim(_ltrim(s));
function maxlen(lines) = max([for (l = lines) len(l)]);

ENTRIES = batch_text != "" ? [for (e = _split(batch_text, ";")) let(t = trim(e)) if (t != "") [for (l = _split(t, "|")) trim(l)]]
                           : [line2 == "" ? [line1] : [line1, line2]];
N_TAGS = len(ENTRIES) * max(1, copies);

// ------------------------------------------------------------------ layout numbers
// ---- art slots: [kind, placement]; a logo slot only counts once its file is uploaded
ART1 = icon == "none" && logo_path != "" ? "logo" : icon;       // older presets: a logo with no icon chosen
function art_ok(k) = k != "none" && (k != "logo" || logo_path != "") && (k != "logo2" || logo2_path != "");
ARTS = concat(art_ok(ART1) ? [[ART1, icon_place]] : [], art_ok(icon2) ? [[icon2, icon2_place == "only" ? "right" : icon2_place]] : []);
ONLY = len(ARTS) > 0 && ARTS[0][0] == ART1 && icon_place == "only";
LOGO_ONLY = ONLY;                                                   // (name kept for the checks below)
function side_list(side) = [for (a = ARTS) if (a[1] == side || a[1] == "both") a[0]];
function band_list(side) = [for (a = ARTS) if (a[1] == side) a[0]];
L_ARTS = ONLY ? [] : side_list("left");
R_ARTS = ONLY ? [] : side_list("right");
T_ARTS = ONLY ? [] : band_list("top");
B_ARTS = ONLY ? [] : band_list("bottom");
BW = border == "bold" ? 1.8 : border == "thin" ? 1.0 : 0;
MARGIN = max(2, BW + 1.2);
H = max(8, plate_h);
BAND = art_size > 0 ? art_size : (H - 2 * MARGIN) * 0.4;          // height of top / bottom art
TY0 = -H / 2 + MARGIN + (len(B_ARTS) > 0 ? BAND + 1.5 : 0);         // text area, bottom
TY1 =  H / 2 - MARGIN - (len(T_ARTS) > 0 ? BAND + 1.5 : 0);         // text area, top
TH = max(2, TY1 - TY0);
TYC = (TY0 + TY1) / 2;
SIDE = art_size > 0 ? art_size : TH + 1.5;                           // size of left / right art
LEFT_ZONE = tag_type == "keychain" ? ring_hole + 5 : (tag_type == "label_plate" && mount == "screws") ? screw_d * 2 + 6 : 0;
RIGHT_ZONE = (tag_type == "label_plate" && mount == "screws") ? screw_d * 2 + 6 : 0;
L_ART_W = len(L_ARTS) * (SIDE + 2);
R_ART_W = len(R_ARTS) * (SIDE + 2);
BAND_W = max(len(T_ARTS), len(B_ARTS)) * (BAND + 2);
// Text width from per-character advance widths (Liberation / Arial Bold, in em). OpenSCAD's text size
// is about 0.74 em, so width = sum(advance) × size × EM_K (measured: 1.32; 1.36 leaves a little room).
UPS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
UPW = [.722,.722,.722,.722,.667,.611,.778,.722,.278,.556,.722,.611,.833,.722,.778,.667,.778,.722,.667,.611,.722,.667,.944,.667,.667,.611];
LOS = "abcdefghijklmnopqrstuvwxyz";
LOW = [.556,.611,.556,.611,.556,.333,.611,.611,.278,.278,.556,.278,.889,.611,.611,.611,.611,.389,.556,.333,.611,.556,.778,.556,.556,.5];
function char_adv(c) =
    let(u = search(c, UPS), l = search(c, LOS))
    len(u) ? UPW[u[0]] : len(l) ? LOW[l[0]] :
    search(c, "0123456789") != [] ? 0.556 : c == " " ? 0.278 : search(c, ".,:;'|!il") != [] ? 0.3 : search(c, "-/()[]") != [] ? 0.36 : 0.6;
function sumv(v, i = 0) = i >= len(v) ? 0 : v[i] + sumv(v, i + 1);
MONO = font == "Liberation Mono:style=Bold";
NARROW = font == "Liberation Sans Narrow:style=Bold";
EM_K = 1.36;
function line_em(l) = MONO ? len(l) * 0.6 : sumv([for (i = [0 : len(l) - 1]) char_adv(l[i])]) * (NARROW ? 0.82 : 1);
function max_em(e) = max([for (l = e) len(l) ? line_em(l) : 0]);
function n_lines(e) = len(e);
function h_max(n) = TH / (n + 0.4 * (n - 1));                                  // tallest text that fits
function h_auto(n) = h_max(n) * (n == 1 ? 0.65 : 0.85);                        // auto-fit: leave some plate around it
function size_for(e, avail_w) =
    let(n = n_lines(e), by_w = avail_w / max(0.1, max_em(e) * EM_K),
        s = text_size > 0 ? min(text_size, h_max(n)) : h_auto(n))
    max(2, min(s, by_w));
function auto_w(e) = let(n = n_lines(e), s = text_size > 0 ? min(text_size, h_max(n)) : h_auto(n))
    ONLY ? H : max(BAND_W + 2 * MARGIN, LEFT_ZONE + RIGHT_ZONE + 2 * MARGIN + L_ART_W + R_ART_W + max_em(e) * EM_K * s);
AUTO_W_MAX = 180;                                                               // auto width stops here (fits most beds); text shrinks instead
W_ALL = plate_w > 0 ? plate_w : min(AUTO_W_MAX, max([for (e = ENTRIES) max(H, auto_w(e))]));   // one width for the whole batch, so they line up
W = W_ALL;
TEXT_X0 = -W / 2 + LEFT_ZONE + MARGIN + L_ART_W;
TEXT_X1 = W / 2 - RIGHT_ZONE - MARGIN - R_ART_W;
TEXT_W = TEXT_X1 - TEXT_X0;
T = plate_t;
TT = min(text_thickness, T - 0.4);           // inlaid / face-down / engraved depth (keeps a floor)
TWO_COLOR = text_style != "recessed";
FACE_DOWN = text_style == "face_down";
TAB = tag_type == "cable_flag" ? max(14, cable_d * 0.9 + 10) : 0;    // zip-tie tab on the left of a cable flag

// ------------------------------------------------------------------ 2D: plate outline (with holes)
module rr_rect(w, h, r) { if (r > 0) offset(r = r) square([max(0.1, w - 2 * r), max(0.1, h - 2 * r)], center = true); else square([w, h], center = true); }
module outline_2d() {
    difference() {
        union() {
            rr_rect(W, H, min(corner_r, H / 2 - 0.5));
            if (tag_type == "cable_flag") translate([-W / 2 - TAB / 2 + 1, 0]) rr_rect(TAB + 2, min(H, 14), 2);
        }
        if (tag_type == "keychain") translate([-W / 2 + ring_hole / 2 + 2.5, 0]) circle(d = ring_hole);
        if (tag_type == "cable_flag")      // two zip-tie slots, cable_d apart, across the tab
            for (s = [-1, 1]) translate([-W / 2 - TAB / 2 + s * (min(TAB, cable_d + 5) / 2 - 1.5), 0]) square([2.4, 5.5], center = true);
        if (tag_type == "label_plate" && mount == "screws")
            for (s = [-1, 1]) translate([s * (W / 2 - screw_d - 3), 0]) circle(d = screw_d + 0.4);
    }
}
OUTLINE_INNER_R = max(0, min(corner_r, H / 2 - 0.5) - BW);

// ------------------------------------------------------------------ 2D: icons (fit a 1 × 1 box centered at 0)
module icon_2d(name) {
    if (name == "lightning") polygon([[-0.05, 0.5], [0.32, 0.5], [0.08, 0.1], [0.3, 0.1], [-0.2, -0.5], [-0.02, -0.04], [-0.24, -0.04]]);
    else if (name == "warning") union() {
        difference() {
            polygon([[0, 0.5], [0.52, -0.42], [-0.52, -0.42]]);
            polygon([[0, 0.3], [0.34, -0.31], [-0.34, -0.31]]);
        }
        translate([-0.045, -0.1]) square([0.09, 0.28]);                 // the "!"
        translate([0, -0.2]) circle(d = 0.1, $fn = 16);
    }
    else if (name == "ground") union() {
        translate([-0.05, 0]) square([0.1, 0.5]);
        for (k = [0 : 2]) translate([-0.45 + k * 0.15, -0.05 - k * 0.2]) square([0.9 - k * 0.3, 0.1]);
    }
    else if (name == "outlet") difference() {
        offset(r = 0.1) square([0.7, 0.8], center = true);
        for (s = [-1, 1]) translate([s * 0.17, 0.12]) square([0.07, 0.26], center = true);
        translate([0, -0.22]) circle(d = 0.16, $fn = 20);
    }
    else if (name == "power") union() {
        difference() { circle(d = 0.92, $fn = 40); circle(d = 0.7, $fn = 40); translate([-0.17, 0]) square([0.34, 0.6]); }
        translate([-0.055, -0.02]) square([0.11, 0.54]);
    }
    else if (name == "bulb") union() {
        translate([0, 0.12]) circle(d = 0.7, $fn = 40);
        translate([-0.18, -0.5]) square([0.36, 0.42]);
    }
    else if (name == "arrow") polygon([[-0.5, -0.12], [0.08, -0.12], [0.08, -0.35], [0.5, 0], [0.08, 0.35], [0.08, 0.12], [-0.5, 0.12]]);
    else if (name == "check") polygon([[-0.5, 0.02], [-0.32, 0.2], [-0.12, -0.02], [0.34, 0.46], [0.5, 0.28], [-0.12, -0.38]]);
    else if (name == "home") difference() {
        polygon([[0, 0.5], [0.5, 0.05], [0.38, 0.05], [0.38, -0.45], [-0.38, -0.45], [-0.38, 0.05], [-0.5, 0.05]]);
        translate([-0.1, -0.46]) square([0.2, 0.34]);
    }
    else if (name == "star") polygon([for (k = [0 : 9]) let(r = k % 2 == 0 ? 0.52 : 0.21, a = 90 + k * 36) [r * cos(a), r * sin(a) - 0.04]]);
    else if (name == "heart") translate([0, -0.06]) union() {
        for (s = [-1, 1]) translate([s * 0.2, 0.18]) circle(d = 0.5, $fn = 32);
        polygon([[-0.44, 0.1], [0.44, 0.1], [0, -0.42]]);
    }
}

// ------------------------------------------------------------------ 2D: everything in the Text color for one tag
module text_lines_2d(e) {
    s = size_for(e, TEXT_W);
    n = n_lines(e);
    pitch = s * 1.4;
    translate([(TEXT_X0 + TEXT_X1) / 2, TYC])
        for (i = [0 : n - 1])
            translate([0, (n - 1) / 2 * pitch - i * pitch])
                text(e[i], size = s, font = font, halign = "center", valign = "center");
}
module art_item(kind, size) {
    if (kind == "logo") resize([0, size], auto = true) import(logo_path, center = true);
    else if (kind == "logo2") resize([0, size], auto = true) import(logo2_path, center = true);
    else scale(size) icon_2d(kind);
}
module art_2d(e) {
    if (!ONLY) text_lines_2d(e);
    if (ONLY) art_item(ARTS[0][0], art_size > 0 ? art_size : min(W, H) - 2 * MARGIN);
    for (i = [0 : 1 : len(L_ARTS) - 1])                       // left: arrows turn to point outward
        translate([-W / 2 + LEFT_ZONE + MARGIN + SIDE / 2 + i * (SIDE + 2), TYC]) mirror([L_ARTS[i] == "arrow" ? 1 : 0, 0]) art_item(L_ARTS[i], SIDE);
    for (i = [0 : 1 : len(R_ARTS) - 1])
        translate([W / 2 - RIGHT_ZONE - MARGIN - SIDE / 2 - i * (SIDE + 2), TYC]) art_item(R_ARTS[i], SIDE);
    for (i = [0 : 1 : len(T_ARTS) - 1])
        translate([(i - (len(T_ARTS) - 1) / 2) * (BAND + 2), H / 2 - MARGIN - BAND / 2]) art_item(T_ARTS[i], BAND);
    for (i = [0 : 1 : len(B_ARTS) - 1])
        translate([(i - (len(B_ARTS) - 1) / 2) * (BAND + 2), -H / 2 + MARGIN + BAND / 2]) art_item(B_ARTS[i], BAND);
    if (BW > 0) difference() {
        rr_rect(W, H, min(corner_r, H / 2 - 0.5));
        rr_rect(W - 2 * BW, H - 2 * BW, OUTLINE_INNER_R);
    }
}

// ------------------------------------------------------------------ 3D for one tag, split by color
module mount_cuts() {
    if (tag_type == "label_plate" && mount == "screws")      // countersinks on the face you look at
        for (s = [-1, 1]) translate([s * (W / 2 - screw_d - 3), 0, FACE_DOWN ? -eps : T + eps])
            mirror([0, 0, FACE_DOWN ? 1 : 0]) cylinder(d1 = screw_d + 0.4, d2 = screw_d * 2 + 0.6, h = screw_d * 0.6 + 0.3, anchor = TOP);
    if (tag_type == "label_plate" && mount == "magnets") {
        md = magnet == "6x2" ? 6 : magnet == "8x2" ? 8 : magnet == "12x3" ? 12 : 10;
        mt = (magnet == "10x3" || magnet == "12x3") ? 3 : 2;
        for (s = [-1, 1]) translate([s * W / 4, 0, FACE_DOWN ? T - mt - 0.2 : -eps])
            cylinder(d = md + 0.2, h = mt + 0.2 + eps);
    }
}
module tag_part(e, which) {
    if (text_style == "raised") {
        if (which != "Text") difference() { linear_extrude(T) outline_2d(); mount_cuts(); }
        if (which != "Base") translate([0, 0, T]) linear_extrude(TT) intersection() { art_2d(e); offset(delta = -0.01) rr_rect(W, H, min(corner_r, H / 2 - 0.5)); }
    } else if (text_style == "recessed") {
        if (which != "Text") difference() {
            linear_extrude(T) outline_2d();
            translate([0, 0, T - TT]) linear_extrude(TT + 1) art_2d(e);
            mount_cuts();
        }
    } else {
        // inlay (text flush at the top) or face-down (text flush at the bed, mirrored so it reads right)
        z0 = FACE_DOWN ? 0 : T - TT;
        mirror([FACE_DOWN ? 1 : 0, 0, 0]) {
            if (which != "Text") difference() {
                linear_extrude(T) outline_2d();
                translate([0, 0, FACE_DOWN ? -1 : z0]) linear_extrude(TT + 1) art_2d(e);
                mount_cuts();
            }
            if (which != "Base") translate([0, 0, z0]) linear_extrude(TT) difference() { art_2d(e); offset(delta = 0.001) difference() { square([4 * W, 4 * H], center = true); outline_2d(); } }
        }
    }
}
// Desk-sign stand: a wedge with a leaning slot the plate drops into (Base color)
STAND_D = max(30, H * 0.7);
module stand() {
    sl = T + 2 * slot_fit;
    depth = min(14, H * 0.45);
    L = W * 0.8;
    difference() {
        hull() {
            translate([-L / 2, -STAND_D / 2, 0]) cube([L, STAND_D, 3]);
            translate([-L / 2, -3, 0]) cube([L, 10, depth + 3]);
        }
        translate([0, 2, 3]) rotate([-sign_angle, 0, 0]) translate([-L, -sl / 2, 0]) cube([2 * L, sl, depth * 2]);
    }
}

// ------------------------------------------------------------------ layout: every tag (and copy) in a grid
CELL_W = W + TAB + 5;
CELL_H = H + 5 + (tag_type == "desk_sign" ? STAND_D + 5 : 0);
COLS = max(1, ceil(sqrt(N_TAGS * CELL_H / CELL_W)));
for (k = [0 : N_TAGS - 1]) {
    e = ENTRIES[floor(k / max(1, copies))];
    translate([(k % COLS) * CELL_W + TAB, -floor(k / COLS) * CELL_H, 0]) {
        if (color_part == "all" || color_part == "Base" || color_part == "Text") tag_part(e, color_part == "all" ? "both" : color_part);
        if (tag_type == "desk_sign" && color_part != "Text") translate([0, -(H / 2 + 5 + STAND_D / 2), 0]) stand();
    }
}

// ------------------------------------------------------------------ specs, colors, shopping list
if (TWO_COLOR) echo("[COLORS] Base,Text");
echo(str("[SPEC] ", N_TAGS, " × ", tag_type == "keychain" ? "keychain tag" : tag_type == "cable_flag" ? "cable flag" : tag_type == "desk_sign" ? "desk sign" : "label plate",
         " ", round(W * 10) / 10, " × ", H, " × ", T, " mm  |  Text: ",
         text_style == "raised" ? str("raised ", TT, " mm") : text_style == "inlay" ? str("inlaid flush, ", TT, " mm deep") :
         text_style == "face_down" ? str("face-down flush, ", TT, " mm (prints text-first on the bed)") : str("engraved ", TT, " mm"),
         TWO_COLOR ? "  |  Two colors: the .3MF has Base and Text parts — set the Text part to your second filament (or one filament for a single color)" : ""));
for (e = ENTRIES) if (!LOGO_ONLY && max_em(e) * EM_K * size_for(e, TEXT_W) > TEXT_W + 0.5)
    echo(str("[SPEC] WARNING: \"", e[0], "\" may not fit; make the plate wider or use the Narrow font."));
for (e = ENTRIES) if (!LOGO_ONLY && text_size > 0 && size_for(e, TEXT_W) < text_size - 0.05)
    echo(str("[SPEC] WARNING: \"", e[0], "\" was shrunk to ", round(size_for(e, TEXT_W) * 10) / 10, " mm text to fit the plate."));
if (!ONLY && (len(T_ARTS) > 0 || len(B_ARTS) > 0) && TH < 5)
    echo(str("[SPEC] WARNING: Top / bottom art leaves only ", round(TH * 10) / 10, " mm for the text. Make the plate taller (about ", ceil(H + 10 - TH), " mm) or the art smaller."));
if (min([for (e = ENTRIES) size_for(e, TEXT_W)]) < 3.5 && !LOGO_ONLY)
    echo("[SPEC] WARNING: Text under 3.5 mm tall gets hard to print and read. Use a taller plate, fewer letters, or a 0.2 mm nozzle.");
if (text_style == "face_down" && TT < 0.6)
    echo("[SPEC] WARNING: Face-down text thinner than 0.6 mm (3 layers) can let the base color show through.");
if (tag_type == "keychain") echo(str("[BOM] ", N_TAGS, "|Split ring or lanyard clip (", ring_hole, " mm hole)|buy||", "|"));
if (tag_type == "cable_flag") echo(str("[BOM] ", 2 * N_TAGS, "|Zip tie, 2.5 mm wide (", round(PI * (cable_d + 4) + 20), " mm or longer)|buy|Two per flag|", "|"));
if (tag_type == "label_plate" && mount == "screws") echo(str("[BOM] ", 2 * N_TAGS, "|", screw_d == 3 ? "#4 / M3" : screw_d == 3.5 ? "#6 / M3.5" : "#8 / M4", " × 1/2\" (12 mm) countersunk screw|buy||", "|"));
if (tag_type == "label_plate" && mount == "magnets") echo(str("[BOM] ", 2 * N_TAGS, "|", magnet == "6x2" ? "6 × 2" : magnet == "8x2" ? "8 × 2" : magnet == "10x2" ? "10 × 2" : magnet == "10x3" ? "10 × 3" : "12 × 3", " mm neodymium disc magnet|buy|Press or glue into the back pockets|", "|"));
if (tag_type == "label_plate" && mount == "none") echo(str("[BOM] ", N_TAGS, "|Double-sided tape (", round(W), " × ", H, " mm)|buy||", "|"));
