// @title Bottle & Syringe Clip
// @group Storage & Organization
// =====================================================================
//  18_BOTTLE_SYRINGE_CLIP.SCAD — Grip-Nub Bottle Clip with 1–4 Item Clips
//  Snaps onto a bottle neck and holds syringes, plungers, pens or tubes
//  beside it. The spacing is worked out from the bottle and item sizes,
//  so the clips never overlap.
// =====================================================================

/* [1. Bottle] */
// Bottle Neck Diameter (mm) [18:18 mm, 20:20 mm, 22:22 mm, 23:23 mm (Default Bottle Neck), 25:25 mm, 28:28 mm (P38 / Standard Cap), 32:32 mm, 38:38 mm]
bottle_neck_dia = 23.0;

// Bottle Body Diameter — the Widest Part Below the Neck That the Items Hang Beside (mm) [0:Same as the Neck, 30:30 mm, 35:35 mm, 40:40 mm, 45:45 mm, 50:50 mm, 55:55 mm, 60:60 mm, 70:70 mm, 80:80 mm]
bottle_body_dia = 0;

// Gap Between the Items and the Bottle Body (mm) — Used Only When a Body Diameter Is Set [1:1 mm, 2:2 mm (Default), 3:3 mm, 5:5 mm]
body_clearance = 2;

/* [2. Items Held Beside the Bottle] */
// How Many Items to Hold [1:1 Item (e.g. Syringe with Plunger In), 2:2 Items (e.g. Syringe + Plunger — Default), 3:3 Items, 4:4 Items]
item_count = 2;

// Item 1 Diameter (mm) — Leftmost [8:8 mm, 10:10 mm (1–3 mL Syringe), 12.5:12.5 mm (5 mL Syringe), 13.5:13.5 mm, 14.5:14.5 mm, 16:16 mm (10 mL Oral Syringe), 18.5:18.5 mm (20 mL Syringe), 22:22 mm]
item1_dia = 16.0;

// Item 2 Diameter (mm) [8:8 mm, 10:10 mm (1–3 mL Syringe), 10.5:10.5 mm, 12:12 mm, 12.5:12.5 mm (5 mL Syringe), 13.5:13.5 mm (Plunger), 14.5:14.5 mm, 16:16 mm (10 mL Oral Syringe), 18.5:18.5 mm (20 mL Syringe)] @show_if(item_count=2|3|4)
item2_dia = 13.5;

// Item 3 Diameter (mm) [8:8 mm, 10:10 mm (1–3 mL Syringe), 12:12 mm, 12.5:12.5 mm (5 mL Syringe), 13.5:13.5 mm, 16:16 mm (10 mL Oral Syringe), 18.5:18.5 mm (20 mL Syringe)] @show_if(item_count=3|4)
item3_dia = 12.0;

// Item 4 Diameter (mm) [8:8 mm, 10:10 mm (1–3 mL Syringe), 12:12 mm, 12.5:12.5 mm (5 mL Syringe), 13.5:13.5 mm, 16:16 mm (10 mL Oral Syringe), 18.5:18.5 mm (20 mL Syringe)] @show_if(item_count=4)
item4_dia = 10.0;

/* [3. Spacing] */
// Arm Length Between the Bottle Clip and Each Item Clip (mm) [0:Auto (Shortest That Fits — Recommended), 3:3 mm, 5:5 mm, 8:8 mm, 12:12 mm, 16:16 mm, 20:20 mm]
arm_length = 0;

// Minimum Gap Between Neighboring Item Clips (mm) [1.5:1.5 mm, 3:3 mm (Default), 5:5 mm, 8:8 mm (Room for Fingers)]
item_gap = 3;

// Arm Width (mm) [0:Auto (Scaled to Each Item), 5:5 mm, 6.5:6.5 mm, 8:8 mm, 10:10 mm]
arm_width = 0;

/* [4. Clip Band & Grip Nubs] */
// Clip Height (mm) [6:6 mm, 8:8 mm (Default), 10:10 mm, 12:12 mm]
part_height = 8.0;

// Clip Wall Thickness (mm) [2.6:2.6 mm (Flexible), 3.4:3.4 mm (Default), 4.2:4.2 mm (Stiff)]
wall_thickness = 3.4;

// Grip Bumps — How Far They Stick In (mm) [0.4:0.4 mm (Gentle), 0.8:0.8 mm (Standard Grip), 1.2:1.2 mm (Tight Snap)]
nub_protrusion = 0.8;

// Grip Bumps — Size (Radius, mm) [1.0:1.0 mm, 1.4:1.4 mm (Default), 1.8:1.8 mm]
nub_radius = 1.4;

// Bottle Clip Opening (Degrees) — Wider Snaps On Easier, Holds Less [95:95° (Tight), 115:115° (Default), 130:130° (Easy Clip)]
bottle_open_deg = 115;

// Item Clip Opening (Degrees) — Wider Snaps On Easier, Holds Less [95:95°, 110:110° (Default), 125:125°]
syringe_open_deg = 110;

// Rounded Joint Where the Arms Meet the Clips (Radius, mm)
fillet_radius = 3.5;

/* [Hidden] */
$fn = 80;

N     = max(1, min(4, round(item_count)));
DIAS  = [item1_dia, item2_dia, item3_dia, item4_dia];
WT    = wall_thickness;
RB    = bottle_neck_dia / 2 + nub_protrusion;                    // bottle clip inner radius
R_IN  = [for (i = [0 : N - 1]) DIAS[i] / 2 + nub_protrusion];   // item clip inner radii
R_OUT = [for (i = [0 : N - 1]) R_IN[i] + WT];                    // item clip outer radii

// Items fan out above the bottle; keep them clear of the bottle clip's own mouth (at the bottom)
THETA_MAX = 180 - bottle_open_deg / 2 - 30;

function sumv(v, i = 0) = i >= len(v) ? 0 : v[i] + sumv(v, i + 1);
function dist(i, a) = RB + WT + a + R_OUT[i];                     // bottle center -> item center
// Angle needed between items i and j so their rings keep item_gap apart (law of cosines)
function sep(i, j, a) =
    let (di = dist(i, a), dj = dist(j, a), s = R_OUT[i] + R_OUT[j] + item_gap,
         c = (di * di + dj * dj - s * s) / (2 * di * dj))
    c <= -1 ? 999 : c >= 1 ? 0 : acos(c);
function clip_spread(a) = N == 1 ? 0 : sumv([for (i = [0 : N - 2]) sep(i, i + 1, a)]);
function find_arm(a) = (clip_spread(a) <= 2 * THETA_MAX || a >= 80) ? a : find_arm(a + 0.5);

// Shortest arm that keeps every item body_clearance away from the bottle body.
// (Item surface to body surface = center distance - body/2 - item/2, the same for every item.)
BODY_D   = max(bottle_body_dia, bottle_neck_dia);
ARM_BODY = BODY_D / 2 + body_clearance - bottle_neck_dia / 2 - 2 * nub_protrusion - 2 * WT;
ARM_AUTO = find_arm(max(item_gap, 2, ARM_BODY));
ARM      = arm_length > 0 ? arm_length : ARM_AUTO;
SPREAD   = clip_spread(ARM);
FITS     = SPREAD <= 2 * THETA_MAX;
CLEARS   = ARM >= ARM_BODY - 0.01;
function body_gap(i) = dist(i, ARM) - BODY_D / 2 - DIAS[i] / 2;     // item surface to bottle body surface
// Angle of each item, measured from straight up, clockwise; item 1 is leftmost
function ang(i) = -SPREAD / 2 + (i == 0 ? 0 : sumv([for (k = [0 : i - 1]) sep(k, k + 1, ARM)]));
function pos(i) = [dist(i, ARM) * sin(ang(i)), dist(i, ARM) * cos(ang(i))];
function aw(i) = arm_width > 0 ? arm_width : max(5, min(10, 0.35 * 2 * R_OUT[i]));

function fmt(v) = round(v * 10) / 10;
function item_line(i) = str("item ", i + 1, " Ø", DIAS[i], " at ", fmt(dist(i, ARM)), " mm", N > 1 ? str(" (", fmt(ang(i)), "°)") : "");
function join(v, i = 0) = i >= len(v) ? "" : str(v[i], i < len(v) - 1 ? ", " : "", join(v, i + 1));

echo(str("[SPEC] Bottle Clip: Ø", bottle_neck_dia, " mm neck", BODY_D > bottle_neck_dia ? str(", Ø", BODY_D, " mm body") : "", " + ", N, " item", N > 1 ? "s" : "", " | Arm ", fmt(ARM), " mm", arm_length > 0 ? "" : " (auto)",
         " | Distances from the bottle center: ", join([for (i = [0 : N - 1]) item_line(i)]), " | Items hang ", fmt(body_gap(0)), " mm clear of the bottle body | Height ", part_height, " mm"));
if (!CLEARS)
    echo(str("[SPEC] WARNING: With ", fmt(ARM), " mm arms the items press against the Ø", BODY_D, " mm bottle body. Set Arm Length to Auto, or at least ", fmt(ARM_BODY), " mm."));
if (!FITS)
    echo(str("[SPEC] WARNING: With ", fmt(ARM), " mm arms the item clips overlap. Set Arm Length to Auto, or at least ", fmt(ARM_AUTO), " mm."));

module clip_cutout_3d(r_in, wall, h, open_deg, dir_deg) {
    r_out = r_in + wall + 2;
    a1 = open_deg / 2;
    a2 = 360 - a1;
    rotate([0, 0, dir_deg])
        linear_extrude(height = h)
            union() {
                circle(r = r_in);
                polygon([[0, 0], [r_out * 2 * cos(a1), r_out * 2 * sin(a1)], [r_out * 2, r_out * 2],
                         [r_out * 2, -r_out * 2], [r_out * 2 * cos(a2), r_out * 2 * sin(a2)]]);
            }
}

module clip_details_3d(r_in, wall, h, open_deg, dir_deg, num_nubs, n_rad, n_prot) {
    mid_r = r_in + wall / 2;
    a1 = open_deg / 2;
    a2 = 360 - a1;
    rotate([0, 0, dir_deg]) {
        for (a = [a1, a2]) translate([mid_r * cos(a), mid_r * sin(a), 0]) cylinder(r = wall / 2, h = h);   // rounded mouth tips
        nub_margin = 18;
        start_nub = a1 + nub_margin;
        end_nub = a2 - nub_margin;
        step = (end_nub - start_nub) / (num_nubs - 1);
        for (i = [0 : num_nubs - 1]) {
            a = start_nub + i * step;
            nub_dist = r_in + n_rad - n_prot;
            translate([nub_dist * cos(a), nub_dist * sin(a), 0]) cylinder(r = n_rad, h = h);
        }
    }
}

union() {
    difference() {
        linear_extrude(height = part_height)
            offset(r = -fillet_radius) offset(r = fillet_radius)
                union() {
                    circle(r = RB + WT);
                    for (i = [0 : N - 1]) {
                        translate(pos(i)) circle(r = R_OUT[i]);
                        rotate(-ang(i)) translate([-aw(i) / 2, 0]) square([aw(i), dist(i, ARM)]);
                    }
                }
        translate([0, 0, -1]) {
            clip_cutout_3d(RB, WT, part_height + 2, bottle_open_deg, -90);
            for (i = [0 : N - 1])
                translate(pos(i)) clip_cutout_3d(R_IN[i], WT, part_height + 2, syringe_open_deg, 90 - ang(i));   // mouth faces away from the bottle
        }
    }
    clip_details_3d(RB, WT, part_height, bottle_open_deg, -90, 7, nub_radius, nub_protrusion);
    for (i = [0 : N - 1])
        translate(pos(i)) clip_details_3d(R_IN[i], WT, part_height, syringe_open_deg, 90 - ang(i), 5, nub_radius * 0.85, nub_protrusion * 0.85);
}
