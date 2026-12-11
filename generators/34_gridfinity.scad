// @title Gridfinity
// @group Storage & Organization
// Gridfinity bins and baseplates built to the published spec, so they mix with Gridfinity parts from anywhere:
// 42 mm grid, 7 mm height units, bins 0.5 mm under size with 3.75 mm corners. Profiles (from gridfinity-rebuilt-
// openscad): foot 0.8 / 1.8 / 2.15 mm (45°, straight, 45°), baseplate 0.7 / 1.8 / 2.15 mm, stacking lip
// 0.7 / 1.8 / 1.9 mm on top of the height units; magnets 6 × 2 mm in 6.5 × 2.4 mm pockets 8 mm from the sides.
// Every 45° face prints as-is; the only bridges are magnet-pocket ceilings and the 0.5 mm gaps between feet.
include <BOSL2/std.scad>
include <lib/hf_text.scad>

/* [1. What to Make] */
// Item [bin:Bin (Compartments, Scoop, Label Tab), bits:1/4" Hex Bit Holder, baseplate:Baseplate (Grid for a Drawer or Bench)]
item = "bin";

// Width — Grid Units (42 mm Each) [1:1 (42 mm), 2:2 (84 mm), 3:3 (126 mm), 4:4 (168 mm), 5:5 (210 mm), 6:6 (252 mm), 7:7, 8:8, 10:10, 12:12]
grid_x = 2;

// Depth — Grid Units (42 mm Each) [1:1 (42 mm), 2:2 (84 mm), 3:3 (126 mm), 4:4 (168 mm), 5:5 (210 mm), 6:6 (252 mm), 7:7, 8:8, 10:10, 12:12]
grid_y = 1;

/* [2. Bin] */
// Height — Units of 7 mm [2:2 (14 mm), 3:3 (21 mm — Default), 4:4 (28 mm), 5:5 (35 mm), 6:6 (42 mm), 8:8 (56 mm), 10:10 (70 mm), 12:12 (84 mm)] @show_if(item=bin|bits)
height_u = 3;

// Stacking Lip (Another Bin Sits on Top; Adds 4.4 mm) @show_if(item=bin|bits)
lip = true;

// Magnet Pockets in the Feet (6 × 2 mm Magnets, 4 per Cell) @show_if(item=bin|bits)
magnets = false;

// Compartments Across (X) [1:1, 2:2, 3:3, 4:4, 5:5, 6:6, 8:8] @show_if(item=bin)
div_x = 1;

// Compartments Front to Back (Y) [1:1, 2:2, 3:3, 4:4] @show_if(item=bin)
div_y = 1;

// Scoop — Curved Front Inside Each Compartment (Easy to Grab Small Parts) @show_if(item=bin)
scoop = true;

// Label Tab — Sloped Shelf Along the Back of Each Compartment @show_if(item=bin)
label_tab = true;

// Label Text on the Tabs (Empty = None) @show_if(item=bin)
label = "";

// Label Style [engraved:Engraved (One Color), inlay:Inlaid Flush (Two Colors), raised:Raised] @show_if(item=bin)
text_style = "inlay";

// Icon / Logo With the Label [none:None, lightning:⚡ Lightning, warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Your Logo (Upload Below)] @show_if(item=bin)
icon = "none";

// Icon on the Left @show_if(item=bin, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_left = true;

// Icon on the Right @show_if(item=bin, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_right = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(item=bin, icon=logo)
logo_file = "";

/* [3. Bit Holder] */
// Bit Hole Depth (mm) [8:8 mm, 10:10 mm, 12:12 mm (Default), 15:15 mm] @show_if(item=bits)
bit_depth = 12;

// Bit Hole Fit (mm Across Flats, Added to 1/4") [0.2:0.20 mm (Snug), 0.3:0.30 mm (Standard), 0.4:0.40 mm (Easy)] @show_if(item=bits) @fit(free)
bit_fit = 0.3;

/* [4. Baseplate] */
// Size By [units:Grid Units (Above), drawer:Fit a Drawer — Enter Its Inside Size] @show_if(item=baseplate)
fit_mode = "units";

// Drawer Inside Width (mm) [150:150 mm, 200:200 mm, 250:250 mm, 300:300 mm, 350:350 mm, 400:400 mm, 450:450 mm, 500:500 mm, 550:550 mm] @show_if(item=baseplate, fit_mode=drawer)
drawer_w = 300;

// Drawer Inside Depth (mm) [150:150 mm, 200:200 mm, 250:250 mm, 300:300 mm, 350:350 mm, 400:400 mm, 450:450 mm, 500:500 mm, 550:550 mm] @show_if(item=baseplate, fit_mode=drawer)
drawer_d = 400;

// Baseplate Style [frame:Light Frame (Open Bottom — Least Plastic), magnet:Solid Floor + Magnet Pockets, solid:Solid Floor (No Magnets)] @show_if(item=baseplate)
bp_style = "frame";

// Screw Holes — One per Cell to Fix It Down (Solid Floor Styles) @show_if(item=baseplate, bp_style=magnet|solid)
bp_screws = false;

// Largest Piece (Grid Units per Side — Splits Bigger Plates to Fit Your Bed) [3:3 (126 mm), 4:4 (168 mm), 5:5 (210 mm), 6:6 (252 mm — Default), 7:7 (294 mm)] @show_if(item=baseplate)
max_piece = 6;

/* [Hidden] */
logo_path = "";
color_part = "all";
$fn = 40;
eps = 0.01;
GU = 42; HU = 7;
TOL = 0.5;
R_BIN = 3.75; R_BP = 4;
FOOT_H = 4.75; BP_H = 4.65; LIP_H = 4.4;
WALL = 1.2;
FLOOR_Z = FOOT_H + 1.2;                  // inside floor of a bin
MAG_D = 6.5; MAG_H = 2.4; MAG_OFF = GU / 2 - 8;   // 13 mm from a cell's center
NX = grid_x; NY = grid_y;
BX = NX * GU - TOL; BY = NY * GU - TOL;   // bin outer size
H = height_u * HU;                        // bin height without the lip

module rsq(sx, sy, r) { offset(r = max(r, 0.01)) square([max(sx - 2 * r, 0.02), max(sy - 2 * r, 0.02)], center = true); }
module slab(z, sx, sy, r) { translate([0, 0, z]) linear_extrude(eps) rsq(sx, sy, r); }
function cells(n) = [for (i = [0 : 1 : n - 1]) (i - (n - 1) / 2) * GU];

// ------------------------------------------------------------------ bin
module foot() {   // one cell's foot: 0.8 mm 45°, 1.8 mm straight, 2.15 mm 45° (convex, so a hull of its levels)
    s = GU - TOL;
    hull() { slab(0, s - 2 * 2.95, s - 2 * 2.95, R_BIN - 2.95); slab(0.8, s - 2 * 2.15, s - 2 * 2.15, R_BIN - 2.15);
             slab(2.6, s - 2 * 2.15, s - 2 * 2.15, R_BIN - 2.15); slab(FOOT_H - eps, s, s, R_BIN); }
}
module lv(z, inset) { slab(z, BX - 2 * inset, BY - 2 * inset, max(0.5, R_BIN - inset)); }
// the inside, from the floor up: walls 1.2 mm, then (with a lip) a 45° support up to the lip and the lip's profile
module cavity(top_extra = 1) {
    if (lip) {
        hull() { lv(FLOOR_Z, WALL); lv(H - 1.4, WALL); }
        hull() { lv(H - 1.4, WALL); lv(H, 2.6); }                 // support under the lip (narrows upward at 45°)
        hull() { lv(H, 2.6); lv(H + 0.7, 1.9); }
        hull() { lv(H + 0.7, 1.9); lv(H + 2.5, 1.9); }
        hull() { lv(H + 2.5, 1.9); lv(H + 4.1, 0.3); }
        hull() { lv(H + 4.1, 0.3); lv(H + LIP_H + 1, 0.3); }      // 0.3 mm flat on top (a stacked foot is 40.8 mm wide there)
    } else hull() { lv(FLOOR_Z, WALL); lv(H + top_extra, WALL); }
}
TOP_Z = lip ? H - 0.8 : H;                  // dividers and tabs stop below a stacked bin's foot
module shell() {
    difference() {
        union() {
            for (x = cells(NX), y = cells(NY)) translate([x, y, 0]) foot();
            translate([0, 0, FOOT_H - eps]) linear_extrude(H + (lip ? LIP_H : 0) - FOOT_H + eps) rsq(BX, BY, R_BIN);
        }
        if (magnets) for (x = cells(NX), y = cells(NY), sx = [-1, 1], sy = [-1, 1])
            translate([x + sx * MAG_OFF, y + sy * MAG_OFF, -1]) cylinder(d = MAG_D, h = MAG_H + 1, $fn = 32);
    }
}
IX = BX - 2 * WALL; IY = BY - 2 * WALL;   // inside
CW = (IX - (div_x - 1) * WALL) / div_x;   // compartment size
CD = (IY - (div_y - 1) * WALL) / div_y;
function cx(i) = -IX / 2 + CW / 2 + i * (CW + WALL);
function cy(j) = -IY / 2 + CD / 2 + j * (CD + WALL);
TAB_W = min(13, CD * 0.4);                // how far the tab reaches forward
SC_R = min(12, (TOP_Z - FLOOR_Z) * 0.55, CD * 0.35);
module bin_body() {
    difference() { shell(); cavity(); }
    // dividers
    for (i = [1 : 1 : div_x - 1]) translate([cx(i) - CW / 2 - WALL, -IY / 2 - eps, FLOOR_Z - eps]) cube([WALL, IY + 2 * eps, TOP_Z - FLOOR_Z + eps]);
    for (j = [1 : 1 : div_y - 1]) translate([-IX / 2 - eps, cy(j) - CD / 2 - WALL, FLOOR_Z - eps]) cube([IX + 2 * eps, WALL, TOP_Z - FLOOR_Z + eps]);
    for (j = [0 : 1 : div_y - 1]) {
        // scoop: a curved fillet where the floor meets the front of each row
        if (scoop) translate([-IX / 2, cy(j) - CD / 2 - eps, FLOOR_Z - eps]) rotate([90, 0, 90]) linear_extrude(IX)
            difference() { square([SC_R, SC_R]); translate([SC_R, SC_R]) circle(r = SC_R, $fn = 48); }
        // label tab: a shelf along the back of each row, flat on top, 45° underneath
        if (label_tab) translate([-IX / 2, cy(j) + CD / 2 + eps, 0]) rotate([90, 0, 90]) linear_extrude(IX)
            polygon([[0, TOP_Z], [-TAB_W, TOP_Z], [-TAB_W, TOP_Z - 1.2], [0, TOP_Z - 1.2 - TAB_W]]);
    }
}
LINES = hf_lines(label);
HAS_ART = item == "bin" && label_tab && hf_has_art(LINES, icon, logo_path);
module tab_art() { for (i = [0 : 1 : div_x - 1], j = [0 : 1 : div_y - 1]) translate([cx(i), cy(j) + CD / 2 - TAB_W / 2]) hf_art_2d(LINES, CW - 4, TAB_W - 3, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, false, false, 0, logo_path); }
module bin() {
    if (HAS_ART) hf_apply_text(text_style, 0.6, TOP_Z, color_part) { bin_body(); tab_art(); }
    else if (color_part != "Text") bin_body();
}

// ------------------------------------------------------------------ 1/4" hex bit holder: solid, with hex holes from the top
BIT_AF = 6.35 + bit_fit; BIT_P = BIT_AF + 3.2;
module bits() {
    nbx = floor((BX - 6) / BIT_P); nby = floor((BY - 6) / BIT_P);
    difference() {
        union() { shell(); }
        if (lip) { difference() { cavity(); translate([0, 0, -1]) cube([BX + 2, BY + 2, 2 * TOP_Z + 2], center = true); } }   // keep the lip's inside
        for (i = [0 : 1 : nbx - 1], j = [0 : 1 : nby - 1])
            translate([(i - (nbx - 1) / 2) * BIT_P, (j - (nby - 1) / 2) * BIT_P, TOP_Z - bit_depth]) cylinder(d = BIT_AF / cos(30), h = bit_depth + LIP_H + 1, $fn = 6);
    }
}
NBITS = floor((BX - 6) / BIT_P) * floor((BY - 6) / BIT_P);

// ------------------------------------------------------------------ baseplate
BP_FLOOR = bp_style == "frame" ? 0 : bp_style == "magnet" ? MAG_H + 0.8 : 1.6;
BP_T = BP_FLOOR + BP_H;
PNX = fit_mode == "drawer" ? floor((drawer_w - 1) / GU) : NX;
PNY = fit_mode == "drawer" ? floor((drawer_d - 1) / GU) : NY;
PAD_X = fit_mode == "drawer" ? (drawer_w - 1 - PNX * GU) / 2 : 0.5;   // solid rim on each side (fills the drawer)
PAD_Y = fit_mode == "drawer" ? (drawer_d - 1 - PNY * GU) / 2 : 0.5;
function chunks(n, m) = let(k = ceil(n / m), b = floor(n / k), extra = n - b * k) [for (i = [0 : 1 : k - 1]) b + (i < extra ? 1 : 0)];
function csum(v, i) = i <= 0 ? 0 : v[i - 1] + csum(v, i - 1);
CHX = chunks(PNX, max_piece); CHY = chunks(PNY, max_piece);
module bp_cell() {   // the pocket a foot drops into: 2.15 mm 45°, 1.8 mm straight, 0.7 mm 45° (from the top down)
    z0 = BP_FLOOR;
    hull() { slab(z0 + BP_H + 1, GU + 2, GU + 2, R_BP + 1); slab(z0 + BP_H - 2.15, GU - 2 * 2.15, GU - 2 * 2.15, R_BP - 2.15); }
    hull() { slab(z0 + BP_H - 2.15, GU - 2 * 2.15, GU - 2 * 2.15, R_BP - 2.15); slab(z0 + 0.7, GU - 2 * 2.15, GU - 2 * 2.15, R_BP - 2.15); }
    hull() { slab(z0 + 0.7, GU - 2 * 2.15, GU - 2 * 2.15, R_BP - 2.15); slab(z0 - eps, GU - 2 * 2.85, GU - 2 * 2.85, R_BP - 2.85); }
    if (bp_style == "frame") translate([0, 0, -1]) linear_extrude(BP_H + 2) rsq(GU - 2 * 2.85, GU - 2 * 2.85, R_BP - 2.85);
    if (bp_style == "magnet") for (sx = [-1, 1], sy = [-1, 1]) translate([sx * MAG_OFF, sy * MAG_OFF, BP_FLOOR - MAG_H]) cylinder(d = MAG_D, h = MAG_H + 1, $fn = 32);
    if (bp_screws && bp_style != "frame") {
        translate([0, 0, -1]) cylinder(d = 3.8, h = BP_FLOOR + 2, $fn = 24);
        translate([0, 0, BP_FLOOR - 1.9]) cylinder(d1 = 3.8, d2 = 7.6, h = 1.9 + eps, $fn = 32);
        echo(str("[ACCESS] 0,0,", BP_FLOOR, ",0,0,1"));
    }
}
module bp_piece(ci, cj) {   // piece (ci, cj) of the split plate
    nx = CHX[ci]; ny = CHY[cj];
    pl = ci == 0 ? PAD_X : 0; pr = ci == len(CHX) - 1 ? PAD_X : 0;
    pf = cj == 0 ? PAD_Y : 0; pb = cj == len(CHY) - 1 ? PAD_Y : 0;
    w = nx * GU + pl + pr; d = ny * GU + pf + pb;
    difference() {
        translate([-pl, -pf, 0]) linear_extrude(BP_T) translate([w / 2, d / 2]) rsq(w, d, R_BP);
        for (i = [0 : 1 : nx - 1], j = [0 : 1 : ny - 1]) translate([GU / 2 + i * GU, GU / 2 + j * GU, 0]) bp_cell();
    }
}
GAP = 8;
module baseplate() {
    for (ci = [0 : 1 : len(CHX) - 1], cj = [0 : 1 : len(CHY) - 1])
        translate([csum(CHX, ci) * GU + ci * GAP, csum(CHY, cj) * GU + cj * GAP, 0]) bp_piece(ci, cj);
}
NPIECES = len(CHX) * len(CHY);

// ------------------------------------------------------------------ output, spec, shopping list
if (item == "bin") bin();
else if (item == "bits") bits();
else baseplate();
if (item == "bin" && hf_two_color(text_style, HAS_ART)) echo("[COLORS] Base,Text");
function pnames(i = 0) = i >= NPIECES ? "" : str(i > 0 ? "," : "", "Piece_", i + 1, pnames(i + 1));
if (item == "baseplate" && NPIECES > 1) echo(str("[PARTS] ", pnames()));

if (item == "bin" || item == "bits")
    echo(str("[SPEC] Gridfinity ", item == "bits" ? "bit holder " : "bin ", NX, "×", NY, "×", height_u, ": ", BX, " × ", BY, " × ", H, " mm", lip ? str(" + ", LIP_H, " mm stacking lip") : "",
             item == "bits" ? str("  |  ", NBITS, " × 1/4\" hex bits, ", bit_depth, " mm deep") : str("  |  ", div_x * div_y, " compartment", div_x * div_y > 1 ? "s" : "", " ", round(CW * 10) / 10, " × ", round(CD * 10) / 10, " mm"),
             magnets ? str("  |  ", 4 * NX * NY, " magnet pockets") : "", "  |  Prints as-is, no supports"));
if (item == "baseplate")
    echo(str("[SPEC] Gridfinity baseplate ", PNX, "×", PNY, " (", PNX * GU, " × ", PNY * GU, " mm", fit_mode == "drawer" ? str(" + ", round(PAD_X * 10) / 10, " / ", round(PAD_Y * 10) / 10, " mm rim to fill a ", drawer_w, " × ", drawer_d, " mm drawer") : "", ")",
             "  |  ", bp_style == "frame" ? "light frame" : bp_style == "magnet" ? "solid floor + magnet pockets" : "solid floor", ", ", BP_T, " mm thick",
             NPIECES > 1 ? str("  |  ", NPIECES, " pieces (", len(CHX), " × ", len(CHY), "), up to ", max_piece, " units each: they butt together in the drawer") : ""));
if (item == "baseplate" && fit_mode == "drawer" && (PNX < 1 || PNY < 1)) echo("[SPEC] WARNING: The drawer is smaller than one 42 mm grid square.");
if ((item == "bin" || item == "bits") && (BX > 300 || BY > 300)) echo("[SPEC] WARNING: Over 300 mm: check it fits your bed.");
if (item == "bin" && (CW < 12 || CD < 15)) echo("[SPEC] WARNING: Very small compartments: use fewer, or a bigger bin.");
NMAG = item == "baseplate" ? (bp_style == "magnet" ? 4 * PNX * PNY : 0) : (magnets ? 4 * NX * NY : 0);
if (NMAG > 0) echo(str("[BOM] ", NMAG, "|6 × 2 mm neodymium disc magnet|buy|Press into the pockets", item == "baseplate" ? "; bins with magnets need the same number per cell" : "; glue if loose", "||"));
if (item == "baseplate" && bp_screws && bp_style != "frame") echo(str("[BOM] ", PNX * PNY, "|#6 × 1/2\" (13 mm) flat-head wood screw|buy|One per cell, into the drawer bottom||"));
