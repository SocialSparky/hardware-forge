// @title Knobs & Handles
// @group Knobs, Handles & Repair Parts
include <BOSL2/std.scad>
include <BOSL2/screws.scad>
include <lib/hf_text.scad>

/* [1. Knob / Handle Type] */
// Knob or Handle Type [cabinet_knob:Cabinet / Drawer Knob (Mushroom), bar_pull:Drawer Bar Pull (Two Posts), cup_pull:Cup / Bin Pull (Screws From the Front), shaft_knob:Shaft Knob (Potentiometer / Switch / Encoder), star_knob:Ergonomic Star Clamping Knob (4 to 8 Lobes), knurled_wheel:Knurled Thumbwheel / Finger Rosette Cap, t_wing_knob:Wing / Butterfly Thumb Nut Knob, u_handle:Heavy-Duty U-Pull Equipment / Enclosure Handle]
knob_type = "cabinet_knob";

// Measurement System [metric:Metric, imperial:Inch] @show_if(knob_type=cabinet_knob|bar_pull|star_knob|knurled_wheel|t_wing_knob|u_handle)
unit_system = "metric";

// Printed Screw Style [split:Split & Fold Bolt + Washer from Fasteners (Strongest — Recommended), onepiece:One-Piece Screw Printed With the Knob] @show_if(knob_type=cabinet_knob|bar_pull, mount_style=printed_screw)
screw_print = "split";

// What to Print [both:Knob / Pull + Its Printed Screw(s), handle:Knob / Pull Only, screws:Printed Screw(s) Only] @show_if(knob_type=cabinet_knob|bar_pull, mount_style=printed_screw, screw_print=onepiece)
print_part = "both";

/* [2. Cabinet Knob & Bar Pull: Mounting] */
// How It Mounts [printed_screw:Printed Screw — No Hardware to Buy (Tool-Free Knurled Head), machine_screw:Store-Bought Machine Screw] @show_if(knob_type=cabinet_knob|bar_pull)
mount_style = "printed_screw";

// Drawer / Door Face Thickness (mm) — the Screw Passes Through This [12.7:12.7 mm (1/2"), 15.9:15.9 mm (5/8"), 18:18 mm, 19:19 mm (3/4"), 22:22 mm (7/8"), 25.4:25.4 mm (1"), 31.8:31.8 mm (1-1/4" — False Front + Box)] @show_if(knob_type=cabinet_knob|bar_pull)
face_thickness = 19;

// Printed Screw Size — Metric [M6:M6 (Drill 6.5 mm), M8:M8 (Drill 8.5 mm — Recommended), M10:M10 (Drill 10.5 mm)] @show_if(knob_type=cabinet_knob|bar_pull, mount_style=printed_screw, unit_system=metric)
printed_metric = "M8";

// Printed Screw Size — Inch [1/4-20:1/4"-20 (Drill 17/64"), 5/16-18:5/16"-18 (Drill 11/32" — Recommended), 3/8-16:3/8"-16 (Drill 13/32")] @show_if(knob_type=cabinet_knob|bar_pull, mount_style=printed_screw, unit_system=imperial)
printed_imperial = "5/16-18";

// Machine Screw Size — Metric [M3:M3, M4:M4 (Standard Cabinet Screw), M5:M5] @show_if(knob_type=cabinet_knob|bar_pull, mount_style=machine_screw, unit_system=metric)
cab_metric = "M4";

// Machine Screw Size — Inch [#6-32:#6-32, #8-32:#8-32 (Standard US Cabinet Screw), #10-24:#10-24] @show_if(knob_type=cabinet_knob|bar_pull, mount_style=machine_screw, unit_system=imperial)
cab_imperial = "#8-32";

// What the Machine Screw Threads Into [tap_hole:Plain Hole — the Screw Cuts Its Own Thread (Nothing Extra to Buy), heat_set:Brass Heat-Set Insert (Strongest)] @show_if(knob_type=cabinet_knob|bar_pull, mount_style=machine_screw)
screw_anchor = "tap_hole";

// Thread Fit (mm) — Printed Threads [0.05:0.05 mm (Tight), 0.10:0.10 mm (Standard), 0.15:0.15 mm (Loose), 0.20:0.20 mm (Very Loose)] @fit(snug) @show_if(knob_type=cabinet_knob|bar_pull)
thread_fit = 0.10;

/* [3. Cabinet Knob Shape] */
// Knob Diameter (mm) [20:20 mm, 25:25 mm (~1"), 30:30 mm, 32:32 mm (1-1/4"), 35:35 mm, 38:38 mm (1-1/2"), 45:45 mm] @show_if(knob_type=cabinet_knob)
knob_dia = 32;

// Knob Height — How Far It Sticks Out (mm) [20:20 mm, 25:25 mm (~1"), 28:28 mm, 32:32 mm (1-1/4"), 38:38 mm (1-1/2")] @show_if(knob_type=cabinet_knob)
knob_height = 28;

// Knob Top [dome:Gentle Dome, flat:Flat with Rounded Edge] @show_if(knob_type=cabinet_knob)
knob_top = "dome";

/* [4. Bar Pull Shape] */
// Hole Spacing, Center to Center [64:64 mm (2-1/2"), 76.2:76.2 mm (3"), 96:96 mm (3-3/4"), 101.6:101.6 mm (4"), 128:128 mm (5"), 160:160 mm (6-5/16"), 192:192 mm (7-1/2"), 256:256 mm (10")] @show_if(knob_type=bar_pull)
pull_cc = 96;

// Bar Overhang Past Each Post (mm) [0:0 mm (Ends at the Posts), 8:8 mm, 12:12 mm, 16:16 mm, 25:25 mm] @show_if(knob_type=bar_pull)
pull_overhang = 12;

// Finger Gap Between Bar and Drawer (mm) [20:20 mm, 25:25 mm (Standard), 30:30 mm, 35:35 mm (Gloves)] @show_if(knob_type=bar_pull)
pull_gap = 25;

// Bar Width (Face, mm) [12:12 mm, 14:14 mm, 16:16 mm, 20:20 mm] @show_if(knob_type=bar_pull)
pull_width = 14;

// Bar Thickness (mm) [8:8 mm, 10:10 mm, 12:12 mm] @show_if(knob_type=bar_pull)
pull_thick = 10;

/* [5. Cup Pull Shape] */
// Finger Opening Width (mm) [64:64 mm (2-1/2"), 76:76 mm (3"), 96:96 mm (3-3/4")] @show_if(knob_type=cup_pull)
cup_width = 76;

// Cup Depth — Room for the Fingertips (mm) [15:15 mm, 18:18 mm, 22:22 mm] @show_if(knob_type=cup_pull)
cup_depth = 18;

// Finger Opening Height (mm) [16:16 mm, 20:20 mm, 25:25 mm] @show_if(knob_type=cup_pull)
cup_open = 20;

// Mounting Screws [3.5:#6 / 3.5 mm Flat-Head Wood Screw, 4:#8 / 4 mm Flat-Head Wood Screw] @show_if(knob_type=cup_pull)
cup_screw = 3.5;

/* [6. Shaft Knob] */
// Shaft Knob Style [cap:Round Cap Knob (Pots, Encoders, Switches), appliance:Appliance Knob — Skirt + Grip Fin (More Styles: Appliance Knobs Category)] @show_if(knob_type=shaft_knob)
shaft_knob_style = "cap";

// Shaft Type [d6:6 mm D-Shaft (Most Pots & Encoders), round6:6 mm Round Shaft (Set Screw), d635:1/4" D-Shaft (Many Appliances), round635:1/4" Round Shaft (Set Screw), custom_d:Custom D-Shaft — Measure It] @show_if(knob_type=shaft_knob)
shaft_type = "d6";

// Custom Shaft Diameter (mm) — Measure the Round Side [3:0.05:12] @show_if(knob_type=shaft_knob, shaft_type=custom_d)
custom_shaft_d = 6.35;

// Custom Shaft Across the Flat (mm) — From the Flat to the Round Side [2:0.05:12] @show_if(knob_type=shaft_knob, shaft_type=custom_d)
custom_shaft_flat = 4.6;

// Where the Shaft's Flat Faces, Measured Clockwise From the Pointer (°) [0:1:359] @show_if(knob_type=shaft_knob, shaft_type=d6|d635|custom_d)
shaft_flat_angle = 0;

// Shaft Knob Diameter (mm) [12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 35:35 mm, 40:40 mm, 45:45 mm, 50:50 mm] @show_if(knob_type=shaft_knob)
shaft_knob_dia = 20;

// Shaft Knob Height (mm) [12:12 mm, 15:15 mm, 18:18 mm, 22:22 mm, 26:26 mm, 30:30 mm] @show_if(knob_type=shaft_knob)
shaft_knob_h = 15;

// How Deep the Shaft Goes In (mm) [8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 18:18 mm, 22:22 mm] @show_if(knob_type=shaft_knob)
shaft_depth = 10;

// How It Grips the Shaft [plain:Plain Hole, crush_ribs:Crush Ribs — Snug Without a Spring Clip] @show_if(knob_type=shaft_knob)
shaft_hold = "plain";

// Pointer Mark [line:Engraved Line on Top, notch:Notch in the Side, none:None] @show_if(knob_type=shaft_knob)
shaft_pointer = "line";

// Knob Edge [ribs:Ribbed, smooth:Smooth] @show_if(knob_type=shaft_knob)
shaft_grip = "ribs";

// Shaft Fit (mm per Side) [0.00:0.00 mm (Press Fit), 0.05:0.05 mm (Snug), 0.10:0.10 mm (Standard), 0.15:0.15 mm (Loose)] @fit(snug) @show_if(knob_type=shaft_knob)
shaft_fit = 0.05;

/* [7. Clamping Knobs & U-Handle] */
// Metric Bolt / Nut Size [M3:M3 (5.5mm Hex), M4:M4 (7.0mm Hex), M5:M5 (8.0mm Hex), M6:M6 (10.0mm Hex), M8:M8 (13.0mm Hex), M10:M10 (16.0mm Hex), M12:M12 (18.0mm Hex)] @show_if(knob_type=star_knob|knurled_wheel|t_wing_knob|u_handle, unit_system=metric)
metric_spec = "M6";

// Inch Bolt / Nut Size [#6-32:#6-32 (5/16" Hex), #8-32:#8-32 (11/32" Hex), #10-24:#10-24 (3/8" Hex), 1/4-20:1/4"-20 (7/16" Hex), 5/16-18:5/16"-18 (1/2" Hex), 3/8-16:3/8"-16 (9/16" Hex), 1/2-13:1/2"-13 (3/4" Hex)] @show_if(knob_type=star_knob|knurled_wheel|t_wing_knob|u_handle, unit_system=imperial)
imperial_spec = "1/4-20";

// How the Bolt or Nut Is Held [hex_trap_top:Press-Fit Hex Nut / Bolt Head Trap on Top, hex_trap_bottom:Press-Fit Hex Trap on Bottom (Flush Top), printed_threads:Direct 3D-Printed Female Threads Inside Knob] @show_if(knob_type=star_knob|knurled_wheel|t_wing_knob)
insert_mode = "hex_trap_top";

// Knob Diameter, or Handle Hole Spacing (mm) [25:25 mm (~1"), 32:32 mm (~1-1/4"), 40:40 mm (~1-1/2"), 50:50 mm (~2"), 65:65 mm (~2-1/2"), 80:80 mm (~3"), 100:100 mm (~4" Handle), 120:120 mm (~4-3/4" Handle)] @show_if(knob_type=star_knob|knurled_wheel|t_wing_knob|u_handle)
outer_size = 40;

// Number of Lobes [3:3-Lobe Triangular Knob, 4:4-Lobe Cross Knob, 5:5-Lobe Star Knob, 6:6-Lobe Classic Star Knob, 8:8-Lobe Rosette Knob] @show_if(knob_type=star_knob)
lobes = 5;

// Collar Height Under the Grip (mm) [0:0 mm (No Collar), 4:4 mm, 8:8 mm (Standard Collar), 12:12 mm (Tall Standoff Collar), 18:18 mm] @show_if(knob_type=star_knob|knurled_wheel|t_wing_knob)
collar_h = 8;

// Grip Thickness (mm) [10:10 mm, 12:12 mm, 14:14 mm (Standard), 15:15 mm, 18:18 mm, 22:22 mm] @show_if(knob_type=star_knob|knurled_wheel|t_wing_knob|u_handle)
grip_h = 14;

// Panel Thickness (mm) — Only Sets the Bolt Length in the Shopping List [3:3 mm, 6:6 mm, 10:10 mm, 12:12 mm, 19:19 mm] @show_if(knob_type=u_handle)
panel_thickness = 6;

// Clearance Around the Nut or Bolt (mm) [0.08:0.08 mm (Tight Press Fit), 0.14:0.14 mm (Standard Snug Fit), 0.20:0.20 mm (Easy Drop-In Fit)] @fit(snug) @show_if(knob_type=star_knob|knurled_wheel|t_wing_knob|u_handle)
printer_slop = 0.14;

/* [8. Text on Top (Cabinet & Round Shaft Knobs)] */
// Text on the Top (Empty = None) @show_if(knob_type=cabinet_knob|shaft_knob)
knob_text = "";

// Second Line (Optional) @show_if(knob_type=cabinet_knob|shaft_knob)
knob_text2 = "";

// Text Style [inlay:Inlaid Flush (Two Colors — Smooth Top), raised:Raised (Two Colors, or One), engraved:Engraved (One Color)] @show_if(knob_type=cabinet_knob|shaft_knob)
knob_text_style = "inlay";

// Text Depth / Height (mm) [0.4:0.4 mm, 0.6:0.6 mm (Default), 0.8:0.8 mm, 1.0:1.0 mm] @show_if(knob_type=cabinet_knob|shaft_knob)
knob_text_depth = 0.6;

// Font [Liberation Sans:style=Bold:Sans Bold, Liberation Sans Narrow:style=Bold:Narrow Bold (Fits More), Liberation Mono:style=Bold:Mono Bold] @show_if(knob_type=cabinet_knob|shaft_knob)
knob_font = "Liberation Sans:style=Bold";

// Icon / Logo With the Text [none:None, lightning:⚡ Lightning (Electrical), warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet / Receptacle, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Your Logo (Upload Below)] @show_if(knob_type=cabinet_knob|shaft_knob)
icon = "none";

// Icon on the Left @show_if(knob_type=cabinet_knob|shaft_knob, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_left = true;

// Icon on the Right @show_if(knob_type=cabinet_knob|shaft_knob, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_right = false;

// Icon on Top @show_if(knob_type=cabinet_knob|shaft_knob, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_top = false;

// Icon on the Bottom @show_if(knob_type=cabinet_knob|shaft_knob, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_bottom = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(knob_type=cabinet_knob|shaft_knob, icon=logo)
logo_file = "";

/* [Hidden] */
logo_path = "";         // set by the server from logo_file
color_part = "all";     // the server renders "Base" and "Text" separately for two-color prints
$fn = 64;
$slop = printer_slop;
IMP = unit_system == "imperial";

// ---------------------------------------------------------------- shared helpers
function lookup_row(tbl, key) = let(r = [for (row = tbl) if (row[0] == key) row]) len(r) ? r[0] : tbl[0];
// Imperial lengths as [mm, label]
IMP_LEN = [[9.525,"3/8\""],[12.7,"1/2\""],[15.875,"5/8\""],[19.05,"3/4\""],[22.225,"7/8\""],[25.4,"1\""],[31.75,"1-1/4\""],
           [38.1,"1-1/2\""],[44.45,"1-3/4\""],[50.8,"2\""],[57.15,"2-1/4\""],[63.5,"2-1/2\""],[76.2,"3\""]];
MET_LEN = [6,8,10,12,14,16,20,25,30,35,40,45,50,55,60,70,80];
function std_len(need) = IMP ? let(c = [for (r = IMP_LEN) if (r[0] >= need - 0.01) r]) (len(c) ? c[0] : IMP_LEN[len(IMP_LEN)-1])
                             : let(c = [for (l = MET_LEN) if (l >= need - 0.01) l]) (len(c) ? [c[0], str(c[0], " mm")] : [80, "80 mm"]);
function fmt_bom(q, item, kind, note = "", gen = "", params = "") = str("[BOM] ", q, "|", item, "|", kind, "|", note, "|", gen, "|", params);

// Machine screws: [spec, nominal d, tap hole, heat-set hole, heat-set length, pan head dia]
MACH = [["M3",3,2.6,4.0,5.7,5.6],["M4",4,3.4,5.6,8.1,7.0],["M5",5,4.3,6.4,9.5,8.8],
        ["#6-32",3.51,2.9,4.4,6.4,6.9],["#8-32",4.17,3.5,5.3,6.4,8.0],["#10-24",4.83,4.0,6.0,7.9,9.4]];
// Printed screws: [spec, nominal d, drill text]
PRN = [["M6",6,"6.5 mm"],["M8",8,"8.5 mm"],["M10",10,"10.5 mm"],
       ["1/4-20",6.35,"17/64\" (6.7 mm)"],["5/16-18",7.94,"11/32\" (8.7 mm)"],["3/8-16",9.53,"13/32\" (10.3 mm)"]];

IS_CAB = knob_type == "cabinet_knob" || knob_type == "bar_pull";
PRINTED = mount_style == "printed_screw";
SCREW_SPEC = PRINTED ? (IMP ? printed_imperial : printed_metric) : (IMP ? cab_imperial : cab_metric);
SROW = PRINTED ? lookup_row(PRN, SCREW_SPEC) : lookup_row(MACH, SCREW_SPEC);
SD = SROW[1];
T_FACE = max(3, face_thickness);
N_SCREWS = knob_type == "bar_pull" ? 2 : 1;

// Room for threads inside the knob or post (from the drawer face inward)
CK_D = max(knob_dia, 16);
CK_H = max(knob_height, 14);
BP_POST_D = max(SD + 7, 11);
BP_W = max(pull_width, BP_POST_D);
BP_T = max(pull_thick, 6);
BP_GAP = max(pull_gap, 12);
AVAIL = knob_type == "cabinet_knob" ? CK_H - 3 : BP_GAP + BP_T - 2.5;

// Engagement: how far the screw goes into the knob
E_MIN = PRINTED ? max(1.5 * SD, 10) : (screw_anchor == "heat_set" ? SROW[4] + 1 : max(2 * SD, 7));
E_WANT = min(E_MIN, AVAIL - 1);
// Printed: exact length.  Store-bought: the next standard length up.
NEED_LEN = T_FACE + E_WANT;
BUY = std_len(NEED_LEN);
SCREW_L = PRINTED ? ceil(NEED_LEN * 2) / 2 : BUY[0];
ENGAGE = SCREW_L - T_FACE;
HOLE_DEPTH = min(ENGAGE + 1.5, AVAIL);
DRILL_TXT = PRINTED ? SROW[2] : str(round((SD + 0.5) * 10) / 10, " mm", IMP ? str(" (", SD < 4 ? "5/32\"" : SD < 4.5 ? "3/16\"" : "13/64\"", ")") : "");

// ---------------------------------------------------------------- clamping knobs (original styles)
spec_str = IMP ? imperial_spec : metric_spec;
s_info = screw_info(spec_str);
nom_d = struct_val(s_info, "diameter");
n_info = nut_info(spec_str, shape = "hex", thickness = "normal");
nut_af = struct_val(n_info, "width") + (printer_slop * 1.4);
nut_h  = struct_val(n_info, "thickness") + 0.6;
OD = max(20, outer_size);
total_h = collar_h + grip_h;

// ---------------------------------------------------------------- threaded socket for cabinet knobs / pulls
// Opens at z = 0 and goes up `depth`.
module thread_socket(depth) {
    $slop = thread_fit;
    entry = SD + 1.2;
    if (PRINTED) {
        down(0.5) screw_hole(SCREW_SPEC, length = depth + 0.5, thread = true, anchor = BOT, $fn = 48);
    } else if (screw_anchor == "heat_set") {
        ins = min(SROW[4] + 0.6, depth);
        down(0.5) cylinder(d = SROW[3], h = ins + 0.5);
        down(0.5) cylinder(d = SROW[2], h = depth + 0.5, $fn = 24);
    } else {
        down(0.5) cylinder(d = SROW[2], h = depth + 0.5, $fn = 24);
    }
    // lead-in chamfer
    down(0.5) cylinder(d1 = entry + 1, d2 = entry - 1, h = 1.5, $fn = 32);
}

// Printed screw with a knurled, tool-free head. Head on the bed, threads up.
HEAD_D = SD * 2.2 + 5;
HEAD_H = max(4, SD * 0.6);
module printed_screw() {
    difference() {
        cyl(d = HEAD_D, h = HEAD_H, chamfer = 0.6, anchor = BOT, $fn = 64);
        for (i = [0 : 23]) rotate(i * 15 + 7.5)
            translate([HEAD_D / 2 + 0.15, 0, -1]) cylinder(d = 1.8, h = HEAD_H + 2, $fn = 12);
    }
    up(HEAD_H - 0.6)
        screw(SCREW_SPEC, head = "none", length = SCREW_L + 0.6, bevel1 = false, bevel2 = true, anchor = BOT, $fn = 48);
}

// ---------------------------------------------------------------- cabinet (mushroom) knob
CK_RC = CK_D / 2;
CK_RB = max(SD / 2 + 4.5, CK_D * 0.3);
CK_RN = max(SD / 2 + 3.2, CK_RB * 0.82);
KNOB_LINES = hf_lines(knob_text, knob_text2);
HAS_KTEXT = hf_has_art(KNOB_LINES, icon, logo_path) && (knob_type == "cabinet_knob" || (knob_type == "shaft_knob" && shaft_knob_style != "appliance"));
CK_DOME = (knob_top == "dome" && !HAS_KTEXT) ? min(3, CK_D * 0.08) : 0;   // text needs a flat top
CK_RR = min(2.5, CK_D * 0.08);
CK_EDGE = CK_H - CK_DOME;                       // top of the side wall (before the dome)
CK_BAND = max(3, CK_H * 0.16);
CK_ZF = CK_EDGE - CK_BAND;                      // flare ends here
CK_ZN0 = CK_ZF - (CK_RC - CK_RN);              // neck height for a 45° flare
CK_ZN = max(2.5, CK_ZN0);
CK_STEEP = CK_ZN0 < 2.5;

module cabinet_knob() {
    rr = CK_RR;
    dome = [for (k = [1 : 12]) let(r = (CK_RC - rr) * (1 - k / 12)) [r, CK_EDGE + CK_DOME * (1 - pow(r / (CK_RC - rr), 2))]];
    arc = [for (a = [0 : 15 : 90]) [CK_RC - rr + rr * cos(a), CK_EDGE - rr + rr * sin(a)]];
    prof = concat(
        [[0, 0], [CK_RB - 0.6, 0], [CK_RB, 0.6], [CK_RB, 1.5], [CK_RN, CK_ZN], [CK_RC, CK_ZF]],
        arc, dome);
    difference() {
        rotate_extrude($fn = 96) polygon(prof);
        thread_socket(HOLE_DEPTH);
    }
}

// ---------------------------------------------------------------- bar pull (front face on the bed, posts up)
BP_L = pull_cc + 2 * pull_overhang + BP_POST_D;
module bar_pull() {
    top = BP_T + BP_GAP;
    difference() {
        union() {
            cuboid([BP_L, BP_W, BP_T], rounding = min(3, BP_T / 2 - 0.5), except = BOT, anchor = BOT, $fn = 32);
            for (sx = [-1, 1]) translate([sx * pull_cc / 2, 0, BP_T - 1])
                cyl(d = BP_POST_D, h = BP_GAP + 1, chamfer2 = 0.6, anchor = BOT, $fn = 64);
        }
        for (sx = [-1, 1]) translate([sx * pull_cc / 2, 0, top]) rotate([180, 0, 0]) thread_socket(HOLE_DEPTH);   // rotate, not mirror: a mirror turns the thread left-handed
    }
}

// ---------------------------------------------------------------- cup pull (stands on its open edge)
CP_WALL = 2.4;
CP_HD = cup_screw * 2 + 0.6;                       // countersink diameter
CP_PT = max(3, (CP_HD - cup_screw) / 2 + 1.6);     // plate thickness
CP_A = cup_width / 2 + CP_WALL;
CP_D = cup_depth + CP_WALL;
CP_TOP = cup_open + CP_D;                          // where the 45° roof meets the plate
CP_FL = 12;                                        // flange each side for the screws
CP_W = 2 * CP_A + 2 * CP_FL;
CP_H = CP_TOP + 5;
module half_ellipse(a, b) { polygon([for (t = [0 : 5 : 180]) [a * cos(t), b * sin(t)]]); }
module cup_pull() {
    hole_z = CP_H / 2;
    difference() {
        union() {
            translate([0, CP_PT / 2, 0])
                cuboid([CP_W, CP_PT, CP_H], rounding = 4, edges = [TOP + LEFT, TOP + RIGHT], anchor = BOT, $fn = 32);
            difference() {
                hull() {
                    translate([0, CP_PT - 1, 0]) linear_extrude(cup_open) half_ellipse(CP_A, CP_D + 1);
                    translate([-CP_A, CP_PT - 1, CP_TOP - 0.01]) cube([2 * CP_A, 1, 0.01]);
                }
                hull() {
                    translate([0, CP_PT - 0.5, -1]) linear_extrude(cup_open + 1) half_ellipse(CP_A - CP_WALL, CP_D - CP_WALL + 0.5);
                    translate([-(CP_A - CP_WALL), CP_PT - 0.5, CP_TOP - CP_WALL * 1.414 - 0.01]) cube([2 * (CP_A - CP_WALL), 0.5, 0.01]);
                }
            }
        }
        for (sx = [-1, 1]) translate([sx * (CP_A + CP_FL / 2), 0, hole_z]) {
            translate([0, CP_PT / 2, 0]) teardrop(d = cup_screw + 0.4, h = CP_PT + 2, $fn = 24);
            translate([0, CP_PT + 0.01, 0]) rotate([90, 0, 0])
                cylinder(d1 = CP_HD + 0.4, d2 = cup_screw + 0.4, h = (CP_HD - cup_screw) / 2, $fn = 32);
        }
    }
}

// ---------------------------------------------------------------- shaft knob
SH_ROUND = shaft_type == "round6" || shaft_type == "round635";
SH_D = shaft_type == "custom_d" ? custom_shaft_d : (shaft_type == "d635" || shaft_type == "round635") ? 6.35 : 6;
SH_FLAT = shaft_type == "custom_d" ? min(custom_shaft_flat, custom_shaft_d - 0.3) : shaft_type == "d635" ? 4.8 : 4.5;   // across the D flat
SK_APP = shaft_knob_style == "appliance";
SK_D = max(shaft_knob_dia, SH_ROUND ? SH_D + 7 : SH_D + 4, SK_APP ? 25 : 0);
SK_H = max(shaft_knob_h, SK_APP ? 12 : 8);
SK_DEPTH = min(shaft_depth, SK_H - 2);
SK_SKIRT = 4;                                   // appliance skirt thickness
SK_HUB = max(SH_D + 6, SK_D * 0.42);            // appliance hub around the shaft
SK_FIN = max(7, SK_D * 0.18);                   // appliance grip-fin width
module shaft_hole_2d() {
    d = SH_D + 2 * shaft_fit;
    rotate(-shaft_flat_angle) difference() {
        if (SH_ROUND) circle(d = d, $fn = 48);
        else intersection() {
            circle(d = d, $fn = 48);
            translate([-d, -d]) square([d + (SH_FLAT - SH_D / 2) + shaft_fit, 2 * d]);
        }
        // crush ribs: three small bumps on the round side that squash as the knob is pushed on
        if (shaft_hold == "crush_ribs")
            for (a = [120, 180, 240]) rotate(a) translate([d / 2 + 0.15, 0]) circle(d = 1.0, $fn = 16);
    }
}
module appliance_body() {
    // skirt disc, hub, and a raised grip fin across the face (pointer end at +X)
    cyl(d = SK_D, h = SK_SKIRT, chamfer1 = 0.4, chamfer2 = 0.8, anchor = BOT, $fn = 96);
    up(SK_SKIRT - 0.5) cyl(d = SK_HUB, h = SK_H - SK_SKIRT + 0.5, chamfer2 = 0.8, anchor = BOT, $fn = 64);
    up(SK_SKIRT - 0.5) intersection() {
        cuboid([SK_D - 4, SK_FIN, SK_H - SK_SKIRT + 0.5], rounding = min(SK_FIN / 2 - 0.5, 3), edges = [TOP + LEFT, TOP + RIGHT, TOP + FRONT, TOP + BACK, "Z"], anchor = BOT, $fn = 24);
        cylinder(d = SK_D - 2, h = SK_H, $fn = 96);
    }
}
module shaft_knob() {
    difference() {
        if (SK_APP) appliance_body();
        else cyl(d = SK_D, h = SK_H, chamfer1 = 0.4, chamfer2 = 0.8, anchor = BOT, $fn = 96);
        down(0.5) linear_extrude(SK_DEPTH + 0.5) shaft_hole_2d();
        down(0.5) cylinder(d1 = SH_D + 1.6, d2 = SH_D - 0.4, h = 1.5, $fn = 32);
        if (shaft_grip == "ribs" && !SK_APP) {
            n = max(10, round(PI * SK_D / 3.5));
            for (i = [0 : n - 1]) rotate(i * 360 / n + 180 / n)
                translate([SK_D / 2 + 0.25, 0, 1.2]) cylinder(d = 1.4, h = SK_H - 2.4, $fn = 12);
        }
        if (shaft_pointer == "line") {
            if (SK_APP) translate([SK_D / 2 - 14, -0.6, SK_H - 0.8]) cube([10, 1.2, 2]);       // on the fin's pointer end
            else if (HAS_KTEXT) translate([SK_D / 2 - 4.5, -0.6, SK_H - 0.8]) cube([3.4, 1.2, 2]);   // short tick, leaves room for text
            else translate([1.5, -0.6, SK_H - 0.8]) cube([SK_D / 2 - 2.6, 1.2, 2]);
        }
        if (shaft_pointer == "notch")
            translate([SK_D / 2, 0, -1]) rotate(45) cube([1.6, 1.6, (SK_APP ? SK_SKIRT : SK_H) + 2], center = false);
        if (SK_APP && shaft_pointer != "none")      // arrow mark on the skirt
            translate([SK_D / 2 - 1.5, 0, SK_SKIRT - 0.7]) linear_extrude(2) polygon([[0, 0], [-4, 2.2], [-4, -2.2]]);
        if (SH_ROUND)
            translate([(SH_D / 2 + SK_D / 2) / 2, 0, max(3, SK_DEPTH * 0.5)]) rotate(90)
                teardrop(d = 2.6, h = SK_D / 2 - SH_D / 2 + 2, $fn = 20);
    }
}

// ---------------------------------------------------------------- original clamping knobs
module center_fastener_cut() {
    if (insert_mode == "printed_threads") {
        down(0.5) screw_hole(spec_str, length = total_h + 1, thread = true, anchor = BOT);
    } else {
        down(0.1) cylinder(d = nom_d + printer_slop * 2.5, h = total_h + 0.2);
        if (insert_mode == "hex_trap_top") {
            up(total_h - nut_h) linear_extrude(height = nut_h + 1) hexagon(id = nut_af);
        } else {
            down(0.1) linear_extrude(height = nut_h + 0.1) hexagon(id = nut_af);
        }
    }
}

module legacy_knob() {
    if (knob_type == "star_knob") {
        lobe_r = OD * 0.16; valley_r = OD * 0.13; ring_r = (OD / 2) - lobe_r;
        difference() {
            union() {
                if (collar_h > 0) cyl(d = max(nut_af * 1.45, OD * 0.45), h = collar_h + 1, chamfer1 = 0.6, anchor = BOTTOM);
                up(collar_h) linear_extrude(height = grip_h)
                    offset(r = valley_r) offset(r = -valley_r) union() {
                        circle(r = ring_r * 0.82);
                        for (i = [0 : lobes - 1]) rotate(i * 360 / lobes) translate([ring_r, 0]) circle(r = lobe_r);
                    }
            }
            center_fastener_cut();
        }
    } else if (knob_type == "knurled_wheel") {
        difference() {
            union() {
                if (collar_h > 0) cyl(d = max(nut_af * 1.45, OD * 0.48), h = collar_h + 1, chamfer1 = 0.6, anchor = BOTTOM);
                up(collar_h) {
                    cyl(d = OD, h = grip_h, chamfer = 1.0, anchor = BOTTOM);
                    for (a = [0 : 12 : 348]) rotate(a) translate([OD / 2, 0, grip_h / 2])
                        cylinder(d = 2.0, h = grip_h - 1.6, center = true, $fn = 16);
                }
            }
            center_fastener_cut();
        }
    } else if (knob_type == "t_wing_knob") {
        difference() {
            union() {
                cyl(d = max(nut_af * 1.5, 16), h = total_h, chamfer1 = 0.6, anchor = BOTTOM);
                up(collar_h) cuboid([OD, max(12, nut_af * 1.25), grip_h], rounding = 4, edges = "Z", anchor = BOTTOM);
            }
            center_fastener_cut();
        }
    } else if (knob_type == "u_handle") {
        span = max(50, OD); bar_d = max(12, grip_h); clearance_h = max(28, span * 0.35);
        pad_w = bar_d * 1.5;
        difference() {
            union() {
                hull() for (sx = [-1, 1]) translate([sx * span / 2, clearance_h, 0]) cyl(d = bar_d, h = bar_d, chamfer = 1.5, anchor = BOTTOM);
                // legs, cut flat where they touch the panel (y = 0)
                intersection() {
                    for (sx = [-span / 2, span / 2]) hull() {
                        translate([sx, 0, 0]) cyl(d = bar_d * 1.25, h = bar_d, chamfer = 1.0, anchor = BOTTOM);
                        translate([sx, clearance_h, 0]) cyl(d = bar_d, h = bar_d, chamfer = 1.5, anchor = BOTTOM);
                    }
                    translate([-span, 0, -1]) cube([2 * span, clearance_h + bar_d, bar_d + 2]);
                }
                // flat mounting pads
                for (sx = [-span / 2, span / 2]) translate([sx, 0, 0])
                    cuboid([pad_w, 5, bar_d], rounding = 1.2, edges = [FWD + LEFT, FWD + RIGHT, BACK + LEFT, BACK + RIGHT], anchor = BOT + FWD, $fn = 16);
            }
            for (sx = [-span / 2, span / 2]) translate([sx, -1, bar_d / 2]) rotate([-90, 0, 0]) {
                cylinder(d = nom_d + printer_slop * 2.5, h = clearance_h + bar_d + 4);
                translate([0, 0, 12]) cylinder(d = nut_af * 1.25, h = clearance_h + bar_d);
            }
        }
    }
}

// ================================================================ build + specs + shopping list
SPLIT_SCREW = IS_CAB && PRINTED && screw_print == "split";            // the screws come from Fasteners (split & fold + washer)
SHOW_HANDLE = !(IS_CAB && PRINTED && !SPLIT_SCREW && print_part == "screws");
SHOW_SCREWS = IS_CAB && PRINTED && !SPLIT_SCREW && print_part != "handle";
HANDLE_HALF_W = knob_type == "cabinet_knob" ? CK_RC : BP_L / 2;

// text area on the flat top (inside the rounded / chamfered edge)
KT_R = knob_type == "cabinet_knob" ? CK_RC - CK_RR - 1 : SK_D / 2 - 1.6;
KT_W = 2 * KT_R * (knob_type == "shaft_knob" ? 0.72 : 0.86);
KT_H = 2 * KT_R * 0.55;
KT_Z = knob_type == "cabinet_knob" ? CK_EDGE : SK_H;
module knob_text_art() { translate([0, knob_type == "shaft_knob" ? -KT_R * 0.15 : 0]) hf_art_2d(KNOB_LINES, KT_W, KT_H, knob_font, 0, icon, icon_left, icon_right, icon_top, icon_bottom, 0, logo_path); }
if (SHOW_HANDLE) {
    if (HAS_KTEXT && knob_type == "cabinet_knob") hf_apply_text(knob_text_style, knob_text_depth, KT_Z, color_part) { cabinet_knob(); knob_text_art(); }
    else if (HAS_KTEXT && knob_type == "shaft_knob") hf_apply_text(knob_text_style, knob_text_depth, KT_Z, color_part) { shaft_knob(); knob_text_art(); }
    else if (color_part == "Text") { }
    else if (knob_type == "cabinet_knob") cabinet_knob();
    else if (knob_type == "bar_pull") bar_pull();
    else if (knob_type == "cup_pull") cup_pull();
    else if (knob_type == "shaft_knob") shaft_knob();
    else if (knob_type == "u_handle") legacy_knob();
    else up(total_h) rotate([180, 0, 0]) legacy_knob();   // grip on the bed, collar up: no overhang
}
if (SHOW_SCREWS && color_part != "Text")
    for (i = [0 : N_SCREWS - 1])
        translate([(SHOW_HANDLE ? HANDLE_HALF_W + 5 + HEAD_D / 2 : 0) + i * (HEAD_D + 5), 0, 0]) printed_screw();

if (hf_two_color(knob_text_style, HAS_KTEXT)) echo("[COLORS] Base,Text");
if (HAS_KTEXT) echo(str("[SPEC] Text on top: ", knob_text_style == "inlay" ? "inlaid flush" : knob_text_style, ", ", knob_text_depth, " mm, ",
                        round(hf_text_size(KNOB_LINES, KT_W, KT_H, 0, knob_font) * 10) / 10, " mm letters", knob_text_style == "engraved" ? "" : "  |  Two colors: give the Text part your second filament"));
if (len(KNOB_LINES) > 0 && !HAS_KTEXT && (knob_type == "cabinet_knob" || knob_type == "shaft_knob")) echo("[SPEC] WARNING: Text goes on round-cap shaft knobs and cabinet knobs; the appliance style's fin has no room for it.");
if (HAS_KTEXT && len(KNOB_LINES) > 0 && hf_text_size(KNOB_LINES, KT_W, KT_H, 0, knob_font) < 3) echo("[SPEC] WARNING: Letters under 3 mm are hard to print and read. Use fewer letters, the Narrow font, or a bigger knob.");
if (IS_CAB) {
    nm = knob_type == "cabinet_knob" ? "Knob" : "Pull";
    if (SHOW_HANDLE && SHOW_SCREWS)
        echo(str("[PARTS] ", nm, N_SCREWS == 1 ? ",Screw" : ",Screw_1,Screw_2"));
    face_txt = str(T_FACE, " mm face");
    if (knob_type == "cabinet_knob")
        echo(str("[SPEC] Cabinet knob Ø", CK_D, " × ", CK_H, " mm"));
    else
        echo(str("[SPEC] Bar pull: ", pull_cc, " mm hole spacing, ", round(BP_L), " mm long, ", BP_GAP, " mm finger gap"));
    if (PRINTED) {
        echo(str("[SPEC] Printed ", SCREW_SPEC, SPLIT_SCREW ? " split bolt " : " screw ", SCREW_L, " mm (", face_txt, " + ", round(ENGAGE * 10) / 10, " mm into the ", nm == "Knob" ? "knob" : "post", ")  |  Drill ", DRILL_TXT));
        if (SPLIT_SCREW)
            echo(fmt_bom(N_SCREWS, str(SCREW_SPEC, " × ", SCREW_L, " mm split & fold bolt, knurled head, + washer"), "print",
                         "Fasteners → split bolt (strongest printed bolt); the washer holds the head halves together", "01_fasteners.scad",
                         IMP ? str("part=bolt;bolt_style=split;unit_system=imperial;size_imperial=", SCREW_SPEC, ";thread_type=iso;head_type=knurled;inch_length=", round(SCREW_L / 25.4 * 100) / 100, ";inch_shank=0;washers_per_bolt=1;washer_size=standard")
                             : str("part=bolt;bolt_style=split;unit_system=metric;size=", SCREW_SPEC, ";thread_type=iso;head_type=knurled;unthreaded_length=0;threaded_length=", SCREW_L, ";washers_per_bolt=1;washer_size=standard")));
        else
            echo(fmt_bom(N_SCREWS, str("Printed ", SCREW_SPEC, " × ", SCREW_L, " mm knurled screw"), "included", "Prints with this part — hand-tighten from inside the drawer"));
    } else {
        echo(str("[SPEC] Buy ", SCREW_SPEC, " × ", BUY[1], " pan-head machine screw (", face_txt, " + ", round(ENGAGE * 10) / 10, " mm into the ", nm == "Knob" ? "knob" : "post", ")  |  Drill ", DRILL_TXT));
        echo(fmt_bom(N_SCREWS, str(SCREW_SPEC, " × ", BUY[1], " pan-head machine screw"), "buy", str("Search: ", SCREW_SPEC, " x ", BUY[1], " pan head machine screw")));
        if (screw_anchor == "heat_set")
            echo(fmt_bom(N_SCREWS, str(SCREW_SPEC, " brass heat-set insert (", SROW[3], " mm hole, up to ", SROW[4], " mm long)"), "buy",
                         "Check your insert's recommended hole size; press in with a soldering iron"));
    }
    if (E_MIN > AVAIL - 1)
        echo(str("[SPEC] WARNING: The ", nm == "Knob" ? "knob is" : "posts are", " too short for full-strength threads: only ", round(ENGAGE * 10) / 10, " mm of thread engages (want ", round(E_MIN), "). Make it taller."));
    if (!PRINTED && ENGAGE + 0.5 > AVAIL)
        echo(str("[SPEC] WARNING: The next standard screw length (", BUY[1], ") is too long for this ", nm == "Knob" ? "knob" : "pull", ". Add a washer under the head or pick a taller ", nm == "Knob" ? "knob" : "finger gap", "."));
    if (knob_type == "cabinet_knob" && CK_STEEP)
        echo("[SPEC] WARNING: This knob is too short for a 45° underside. It may need supports under the cap; make it taller or narrower.");
} else if (knob_type == "cup_pull") {
    wood = cup_screw < 3.8 ? (IMP ? "#6 × 5/8\" flat-head wood screw" : "3.5 × 16 mm countersunk wood screw")
                           : (IMP ? "#8 × 5/8\" flat-head wood screw" : "4 × 16 mm countersunk wood screw");
    echo(str("[SPEC] Cup pull: ", cup_width, " mm opening, ", round(CP_W), " × ", round(CP_H), " mm plate  |  Prints standing on its open edge — no supports"));
    echo(fmt_bom(2, wood, "buy", str("Search: ", wood)));
} else if (knob_type == "shaft_knob") {
    echo(str("[SPEC] ", SK_APP ? "Appliance knob" : "Shaft knob", " Ø", SK_D, " × ", SK_H, " mm for a ", shaft_type == "custom_d" ? str(SH_D, " mm (", SH_FLAT, " across the flat)") : SH_D == 6 ? "6 mm" : "1/4\"", SH_ROUND ? " round" : " D", " shaft, ", SK_DEPTH, " mm deep"));
    if (SK_APP && SK_DEPTH < 10) echo("[SPEC] WARNING: Appliance shafts usually need 12–18 mm of grip. Increase the shaft depth (and height) if the knob pulls off.");
    if (SH_ROUND) echo(fmt_bom(1, IMP ? "#4-40 × 1/8\" set screw (or M3 × 4 mm)" : "M3 × 4 mm set screw (grub screw)", "buy",
                               "Cuts its own thread in the side hole"));
} else {
    echo(str("[SPEC] Knob/Handle: ", knob_type, "  |  Fastener: ", spec_str, " (", round(nut_af * 10) / 10, " mm Hex Trap)  |  Size: ", OD, " mm"));
    nut_params = IMP ? str("part=nut;unit_system=imperial;size_imperial=", spec_str, ";thread_type=iso") : str("part=nut;unit_system=metric;size=", spec_str, ";thread_type=iso");
    if (knob_type == "u_handle") {
        need = 12 + panel_thickness + nut_h + 2;
        L = std_len(need);
        echo(fmt_bom(2, str(spec_str, " × ", L[1], " bolt"), "buy", str("Through the ", panel_thickness, " mm panel; search: ", spec_str, " x ", L[1], " socket head bolt")));
        echo(fmt_bom(2, str(spec_str, " hex nut"), "buy_or_print", "", "01_fasteners.scad", nut_params));
        echo(fmt_bom(2, str(spec_str, " washer"), "buy"));
    } else if (insert_mode == "printed_threads") {
        echo(fmt_bom(1, str(spec_str, " bolt or threaded rod (length to suit)"), "buy"));
    } else {
        echo(fmt_bom(1, str(spec_str, " hex nut (or a hex-head bolt)"), "buy_or_print", "Presses into the hex pocket", "01_fasteners.scad", nut_params));
        echo(fmt_bom(1, str(spec_str, " bolt or threaded rod (length to suit)"), "buy"));
    }
}
