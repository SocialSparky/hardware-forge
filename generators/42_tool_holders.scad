// @title Tool & Battery Holders
// @group Storage & Organization
// Bench, wall or French cleat blocks that hold drill bits (each size labeled), hex bits, sockets, batteries or anything round.
// Prints standing up with no supports.
include <BOSL2/std.scad>
include <lib/hf_text.scad>
include <lib/hf_cleat.scad>

/* [1. What It Holds] */
// Holder Type [drill:Drill Bit Set (Labeled Sizes), bits:1/4" Hex Driver Bits, socket:Sockets on Square Posts, battery:Batteries, round:Anything Round (Pens, Punches, Files…)]
holder = "drill";

// Drill Bit Set [mm10:1–10 mm in 0.5 mm Steps (19), mm13:1–13 mm in 0.5 mm Steps (25), mm10w:1–10 mm Whole Sizes (10), in4:1/16"–1/4" in 1/64" Steps (13), in8:1/16"–1/2" in 1/32" Steps (15), in29:1/16"–1/2" in 1/64" Steps (29)] @show_if(holder=drill)
drill_set = "mm10";

// Battery Size [aaa:AAA, aa:AA, c:C, d:D, 9v:9 Volt, 18650:18650, 21700:21700, cr123:CR123A] @show_if(holder=battery)
battery = "aa";

// Socket Drive Size [6.35:1/4", 9.525:3/8", 12.7:1/2"] @show_if(holder=socket)
drive = 9.525;

// Space per Socket (mm) — a Little More Than the Biggest Socket's Diameter [16:16 mm, 20:20 mm, 24:24 mm (Default), 28:28 mm, 32:32 mm, 38:38 mm] @show_if(holder=socket)
socket_pitch = 24;

// Item Diameter (mm) [5:5 mm, 8:8 mm, 10:10 mm, 12.7:12.7 mm (1/2"), 16:16 mm, 20:20 mm, 25.4:25.4 mm (1"), 32:32 mm] @show_if(holder=round)
item_d = 10;

// How Many Across [2:2, 3:3, 4:4, 5:5, 6:6 (Default), 8:8, 10:10] @show_if(holder=bits|socket|battery|round)
across = 6;

/* [2. Shape] */
// Rows, Front to Back [1:1, 2:2 (Default), 3:3, 4:4]
rows = 2;

// How Much Higher Each Row Behind Is (mm) [0:0 (Flat), 5:5 mm, 10:10 mm (Default), 15:15 mm, 20:20 mm]
row_step = 10;

// Hole Depth (mm, 0 = Automatic) [0:0 (Automatic), 10:10 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm] @show_if(holder=drill|bits|battery|round)
hole_depth = 0;

// Space Between Holes (mm) [2:2 mm, 3:3 mm (Default), 4:4 mm, 6:6 mm, 10:10 mm] @show_if(holder=drill|bits|battery|round)
gap = 3;

// How It Sits [bench:Stands on the Bench, wall:Screws to a Wall (2 Screws), cleat:Hangs on a French Cleat Rail]
mount = "bench";

// Cleat Thickness (mm) — the Same as Your Rail [9.5:9.5 mm (3/8"), 12:12 mm (Default, for Printed Rails), 12.7:12.7 mm (1/2"), 15:15 mm, 18:18 mm Plywood, 19.05:19 mm (3/4" Board)] @show_if(mount=cleat)
cleat_t = 12;

/* [3. Fit] */
// Room Around Each Item (mm Added to Its Size) [0.2:0.2 mm (Close), 0.4:0.4 mm (Default), 0.6:0.6 mm, 1:1 mm (Easy)] @fit(free,2)
clearance = 0.4;

// Room Where the Holder Slides Into Its Hangers (mm per Side) [0.1:0.1 mm (Snug), 0.2:0.2 mm (Default), 0.3:0.3 mm (Easy)] @show_if(mount=cleat) @fit(free)
slide_fit = 0.2;

/* [4. Label on the Front] */
// Label (Empty = None)
label = "";

// Label Style [inlay:Inlaid Flush (Two Colors), raised:Raised (Two Colors, or One), engraved:Engraved (One Color)]
text_style = "engraved";

// Icon / Logo With the Label [none:None, lightning:⚡ Lightning, warning:⚠️ Warning, bulb:Light Bulb, arrow:Arrow, check:✓ Check Mark, home:House, star:Star, heart:Heart, logo:Your Logo (SVG)]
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
FLOOR = 2.4;
RIM_W = 3;                      // outer wall
LBL = 3.4;                     // height of the size labels
function sum_to(v, n) = n <= 0 ? 0 : v[n - 1] + sum_to(v, n - 1);
function frac(n, d) = n % 2 == 0 && d > 1 ? frac(n / 2, d / 2) : str(n, "/", d);

// ---- what goes in the holes: [size, label]
DR = drill_set == "mm10" ? [for (i = [2 : 20]) i / 2] : drill_set == "mm13" ? [for (i = [2 : 26]) i / 2] : drill_set == "mm10w" ? [for (i = [1 : 10]) i] :
     drill_set == "in4" ? [for (n = [4 : 16]) n] : drill_set == "in8" ? [for (n = [4 : 2 : 32]) n] : [for (n = [4 : 32]) n];
DR_IN = drill_set == "in4" || drill_set == "in8" || drill_set == "in29";
// batteries: [width, depth (0 = round), length], the largest size the standard allows
BAT = battery == "aaa" ? [10.5, 0, 44.5] : battery == "aa" ? [14.5, 0, 50.5] : battery == "c" ? [26.2, 0, 50] : battery == "d" ? [34.2, 0, 61.5] :
      battery == "9v" ? [26.5, 17.5, 48.5] : battery == "18650" ? [18.6, 0, 65.2] : battery == "21700" ? [21.7, 0, 70.5] : [17, 0, 34.5];
ONE = holder == "bits" ? 6.35 / cos(30) : holder == "socket" ? socket_pitch : holder == "battery" ? BAT[0] : item_d;
ITEMS = holder == "drill" ? [for (x = DR) DR_IN ? [x / 64 * 25.4, frac(x, 64)] : [x, str(x)]] : [for (i = [0 : across * rows - 1]) [ONE, ""]];
N = len(ITEMS);
PER = ceil(N / rows);
NR = ceil(N / PER);            // rows really used
HAS_LBL = holder == "drill";
DEPTH_Y = holder == "battery" && BAT[1] > 0 ? BAT[1] : 0;
function lbl_w(s) = hf_line_em(s, "") * 1.36 * LBL + 1.6;
G = holder == "socket" ? 0 : gap;
function cell(it) = max(it[0] + (holder == "socket" ? 0 : clearance) + G, HAS_LBL ? lbl_w(it[1]) : 0);
function row_items(r) = [for (i = [r * PER : 1 : min(N, (r + 1) * PER) - 1]) ITEMS[i]];
function row_w(r) = let(c = [for (it = row_items(r)) cell(it)]) sum_to(c, len(c));
function row_dy(r) = (DEPTH_Y > 0 ? DEPTH_Y : max([for (it = row_items(r)) it[0]])) + (holder == "socket" ? 0 : clearance) + G + (HAS_LBL ? LBL + 1.6 : 0);
RDY = [for (r = [0 : NR - 1]) row_dy(r)];
W = max([for (r = [0 : NR - 1]) row_w(r)]) + 2 * RIM_W;
DY = sum_to(RDY, NR) + 2 * RIM_W - G / 2;
HD = holder == "socket" ? 0 : hole_depth > 0 ? hole_depth : holder == "drill" ? 20 : holder == "bits" ? 12 : holder == "battery" ? round(BAT[2] * 0.4) : max(20, round(item_d * 1.5));
H0 = max(holder == "socket" ? 8 : HD + FLOOR, 10);
function row_h(r) = H0 + r * row_step;
function row_y(r) = r == 0 ? 0 : RIM_W - G / 2 + sum_to(RDY, r);      // where row r's step starts
TOP_H = row_h(NR - 1);
WALL = mount == "wall";
CLEAT = mount == "cleat";
RXC = hfc_ridge_x(W);
BP_T = 5;                      // back plate
BP_H = TOP_H + 24;
SX = W < 50 ? [0] : [-W / 2 + 12, W / 2 - 12];
LINES = hf_lines(label);
ART = hf_has_art(LINES, icon, logo_path);

module one_hole(it, z) {
    d = it[0] + clearance;
    translate([0, 0, z - HD]) {
        if (DEPTH_Y > 0) translate([0, 0, HD / 2 + 0.5]) cuboid([BAT[0] + clearance, BAT[1] + clearance, HD + 1], rounding = 1.5, edges = "Z");
        else if (holder == "bits") cylinder(d = (6.35 + clearance) / cos(30), h = HD + 1, $fn = 6);
        else {
            cylinder(d = d, h = HD + 1);
            translate([0, 0, HD - 0.6]) cylinder(d1 = d, d2 = d + 1.2 + eps, h = 0.6 + eps);     // easy start
        }
    }
}
// calls children() at each item of every row: $it = the item, $z = the row's top
module each_item() for (r = [0 : NR - 1]) let(its = row_items(r), c = [for (it = its) cell(it)], w = sum_to(c, len(c)))
    for (i = [0 : len(its) - 1])
        translate([-w / 2 + sum_to(c, i) + c[i] / 2, RIM_W + sum_to(RDY, r) + RDY[r] - G / 2 - (RDY[r] - G - (HAS_LBL ? LBL + 1.6 : 0)) / 2 - G / 2, 0]) {
            $it = its[i]; $z = row_h(r); children();
        }
module holder_body() {
    difference() {
        union() {
            for (r = [0 : NR - 1]) translate([-W / 2, row_y(r), 0]) cube([W, DY - row_y(r), row_h(r)]);
            if (CLEAT) for (x = RXC) translate([x, DY, 0]) hfc_ridge(hfc_ridge_h(TOP_H));
            if (WALL) translate([-W / 2, DY - eps, 0]) cube([W, BP_T, BP_H]);
        }
        if (holder != "socket") each_item() one_hole($it, $z);
        if (HAS_LBL) each_item() translate([0, -($it[0] + clearance) / 2 - 1.2 - LBL / 2, $z - 0.5]) linear_extrude(1)
            text($it[1], size = LBL, font = "Liberation Sans:style=Bold", halign = "center", valign = "center", $fn = 16);
        // wall screws: teardrop holes, heads flush with the front of the back plate
        if (WALL) for (x = SX) translate([x, DY, BP_H - 10]) {
            translate([0, BP_T / 2, 0]) teardrop(d = 4.5, h = BP_T + 2, cap_h = 2.5);
            teardrop(d1 = 9.4, d2 = 4.5, h = 5, cap_h1 = 5.2, cap_h2 = 2.5);
        }
        // break the sharp vertical corners
        for (sx = [-1, 1]) translate([sx * W / 2, 0, -1]) rotate(45) cube([2, 2, 2 * BP_H], center = true);
    }
    if (holder == "socket") each_item() translate([0, 0, $z - eps]) {
        s = drive - 0.35 - (clearance - 0.4) / 2;
        linear_extrude(9) rect(s, rounding = s * 0.12);
        translate([0, 0, 9 - eps]) linear_extrude(1.5, scale = (s - 1.8) / s) rect(s, rounding = s * 0.12);
    }
}
// the label goes on the front (y = 0), upright
if (ART) rotate([90, 0, 0]) hf_apply_text(text_style, 0.6, 0, color_part) {
    rotate([-90, 0, 0]) holder_body();
    translate([0, H0 / 2]) hf_art_2d(LINES, W - 8, min(H0 - 5, 14), "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, false, false, 0, logo_path);
} else if (color_part != "Text") holder_body();
if (CLEAT && color_part != "Text") for (k = [0 : len(RXC) - 1]) translate([max(W, 40) / 2 + 6 + HFC_W / 2 + k * (HFC_W + 5), HFC_H - HFC_NECK, 0]) hfc_hanger(cleat_t, slide_fit);
if (WALL) for (x = SX) echo(str("[ACCESS] ", x, ",", DY, ",", BP_H - 10, ",0,-1,0"));

// ------------------------------------------------------------------ messages
if (hf_two_color(text_style, ART)) echo("[COLORS] Base,Text");
WHAT = holder == "drill" ? str(N, " drill bits, ", ITEMS[0][1], " to ", ITEMS[N - 1][1], DR_IN ? "\"" : " mm") : holder == "bits" ? str(N, " hex driver bits (1/4\")") :
       holder == "socket" ? str(N, " sockets, ", drive == 6.35 ? "1/4\"" : drive == 9.525 ? "3/8\"" : "1/2\"", " drive") :
       holder == "battery" ? str(N, " ", battery == "9v" ? "9 V" : battery == "cr123" ? "CR123A" : battery == "aaa" ? "AAA" : battery == "aa" ? "AA" : battery == "c" ? "C" : battery == "d" ? "D" : battery, " batteries") : str(N, " items, ", item_d, " mm");
echo(str("[PARTS] Holder", CLEAT ? (len(RXC) == 1 ? ",Hanger" : ",Hanger_1,Hanger_2") : ""));
echo(str("[SPEC] Holds ", WHAT, " in ", NR, NR == 1 ? " row" : " rows", "  |  ", round(W * 10) / 10, " × ", round((DY + (WALL ? BP_T : 0)) * 10) / 10, " × ", WALL ? BP_H : TOP_H + (holder == "socket" ? 10.5 : 0), " mm", holder == "socket" ? "" : str("  |  Holes ", HD, " mm deep")));
if (holder == "drill" && ITEMS[0][0] < 2) echo("[SPEC] The smallest holes can print tight. Run the drill bit through once by hand to clear them.");
if (holder == "battery") echo("[SPEC] Put batteries in the same way up, and don't line the holder with anything metal.");
if (TOP_H > 2.2 * DY && mount == "bench") echo("[SPEC] WARNING: This holder is tall and narrow and can tip over. Use more rows, a smaller step, or screw it to a wall.");
if (WALL) echo(str("[BOM] ", len(SX), "|#8 / M4 countersunk wood screw|buy|Put it into a stud or use a wall anchor||"));
if (CLEAT) echo(str("[SPEC] Slide the holder down into ", len(RXC) == 1 ? "its hanger" : "both hangers", ", then hang it on a ", cleat_t, " mm French cleat rail. Add a drop of glue if you want them to stay together."));
if (CLEAT) echo(str("[BOM] 1|Wall rail for a ", cleat_t, " mm French cleat|buy_or_print|One rail holds as many parts as fit|43_french_cleats.scad|part=rail;cleat_t=", cleat_t));
