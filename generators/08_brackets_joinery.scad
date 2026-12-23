// @title Brackets & Joinery
// @group Brackets, Clamps & Mounts
include <BOSL2/std.scad>

/* [1. Bracket / Joinery Style] */
// Bracket Type [l_ribbed:Heavy-Duty L-Bracket with Side Gusset Ribs, l_flat:Flat Plate L-Bracket (90° Corner), t_plate:Flat T-Junction Joining Plate, corner_3way:3-Way 90° Box / Frame Corner Bracket, extrusion_gusset:2020 / 4040 Aluminum Extrusion Corner Gusset]
bracket_type = "l_ribbed";

// Inside Corner Shape [triangled:Triangled 45° Web Chamfer (Strongest!), rounded:Rounded Concave Stress-Relief Fillet, squared:Crisp 90° Squared Inside Corner] @show_if(bracket_type=t_plate|l_flat)
inside_corner_style = "triangled";

// Inside Corner Size (mm) [5:5 mm (Small), 8:8 mm, 10:10 mm (Standard), 12:12 mm (Medium), 16:16 mm (Large Heavy Web), 22:22 mm (Extra Large)] @show_if(bracket_type=t_plate|l_flat, inside_corner_style=triangled|rounded)
corner_web_size = 10;

/* [2. Bracket Arm Dimensions (Or Use Visual 2D Designer Above!)] */
// Arm 1 Length (mm) — Each Side of a T-Plate [20:20 mm, 30:30 mm, 40:40 mm (~1.5"), 50:50 mm (~2"), 60:60 mm, 75:75 mm (~3"), 100:100 mm (~4"), 125:125 mm (~5")]
arm_x = 50;

// Arm 2 Length (mm) — the Upright, or the Stem of a T-Plate [20:20 mm, 30:30 mm, 40:40 mm (~1.5"), 50:50 mm (~2"), 60:60 mm, 75:75 mm (~3"), 100:100 mm (~4"), 125:125 mm (~5")]
arm_y = 50;

// Width (mm) [15:15 mm, 20:20 mm (2020 Profile), 25:25 mm (~1"), 30:30 mm, 40:40 mm (4040 Profile), 50:50 mm (~2"), 60:60 mm]
width = 25;

// Thickness (mm) [3.0:3.0 mm (Light), 4.0:4.0 mm (Standard), 5.0:5.0 mm (Heavy Duty), 6.0:6.0 mm (Structural), 8.0:8.0 mm (Extra Heavy)]
thick = 4.0;

// Side Ribs [both:Dual Side Gussets (Maximum Strength), center:Single Center Web Gusset, none:No Gusset] @show_if(bracket_type=l_ribbed)
gusset_style = "both";

/* [3. Mounting Holes & Independent Countersink Side Controls] */
// Screw Size [3.2:M3 (3.2 mm), 4.2:M4 / #8 Screw (4.2 mm), 5.2:M5 / #10 Screw (5.2 mm), 6.4:M6 / 1/4" Bolt (6.4 mm), 8.4:M8 / 5/16" Bolt (8.4 mm), 10.5:M10 / 3/8" Bolt (10.5 mm)]
hole_diam = 5.2;

// Holes per Arm [1:1 Hole / Slot per Arm, 2:2 Holes per Arm, 3:3 Holes per Arm, 4:4 Holes per Arm (2x2 Grid)] @show_if(bracket_type=l_ribbed|l_flat|t_plate|corner_3way)
holes_per_arm = 2;

// Hole Shape [round:Standard Round Holes, slotted:Elongated Adjustment Slots] @show_if(bracket_type=l_ribbed|l_flat|t_plate|corner_3way)
hole_shape = "round";

// Arm 1: Which Side the Screw Heads Go In [inside:Inside / Top Face (+Z), outside:Outside / Bottom Face (-Z), both:Both Faces (Double Countersunk), none:No Countersink (Flat Through-Hole)] @show_if(bracket_type=l_ribbed|l_flat|t_plate|corner_3way)
csk_side_arm1 = "inside";

// Arm 2: Which Side the Screw Heads Go In [inside:Inside Face (Facing Interior of L), outside:Outside Back Face, both:Both Faces (Double Countersunk), none:No Countersink (Flat Through-Hole)] @show_if(bracket_type=l_ribbed|l_flat|t_plate|corner_3way)
csk_side_arm2 = "inside";

/* [Hidden] */
// Edge rounding on the plates: 2 mm, but never more than just under half the plate thickness
// (a 3 mm plate can't take 2 mm rounding on both edges of a face, so that option failed to render)
RND = min(2, thick / 2 - 0.05);
$fn = 48;

L1 = max(15, arm_x);
L2 = max(15, arm_y);
W  = max(10, width);
T  = max(2.0, thick);
HD = max(2.0, hole_diam);
web_sz = min(corner_web_size, min(L1, L2) - W * 0.6);

echo(str("[SPEC] Bracket: ", bracket_type, "  |  Size: ", L1, "×", L2, "×", W, " mm  |  Arm1 CSK: ", csk_side_arm1, " / Arm2 CSK: ", csk_side_arm2));

csk_od = HD * 1.95;                        // countersink width
slot_l = (hole_shape == "slotted") ? HD * 1.8 : 0.01;

// One hole through a plate, from Z=0 (outside / bottom face) to Z=depth (inside / top face). Slots run along X.
// upright = true: the plate stands up when printed and +X points up, so the hole gets a teardrop top.
module plate_hole(depth, csk_mode, upright = false) {
    csk_h = min(depth * 0.55, HD * 0.52);
    hull() for (s = [-slot_l/2, slot_l/2]) translate([s, 0, -0.1])
        cylinder(d = HD, h = depth + 0.2);
    // teardrop top: a small 45-degree roof over the hole
    if (upright) translate([slot_l/2, 0, -0.1]) linear_extrude(depth + 0.2)
        polygon([[HD * 0.34, -HD * 0.34], [HD * 0.55, -HD * 0.15], [HD * 0.55, HD * 0.15], [HD * 0.34, HD * 0.34]]);
    // Inside / top face countersink
    if (csk_mode == "inside" || csk_mode == "both")
        hull() for (s = [-slot_l/2, slot_l/2]) translate([s, 0, depth - csk_h])
            cylinder(d1 = HD, d2 = csk_od, h = csk_h + 0.1);
    // Outside / bottom face countersink
    if (csk_mode == "outside" || csk_mode == "both")
        hull() for (s = [-slot_l/2, slot_l/2]) translate([s, 0, -0.1])
            cylinder(d1 = csk_od, d2 = HD, h = csk_h + 0.1);
}

RIB_T = max(2.8, T * 0.75);
ribs_on = (bracket_type == "l_ribbed") ? gusset_style : "none";
hole_clear_d = (csk_side_arm1 == "none" && csk_side_arm2 == "none") ? HD * 1.95 : csk_od;   // room for the screw head

// Sideways position of the holes: beside a center rib, or two across for the 2x2 pattern (clear of side ribs)
side_y_max = W/2 - (ribs_on == "both" ? RIB_T : 0) - hole_clear_d/2 - 0.3;
pair_y  = min(W * 0.24, max(side_y_max, 0));
rib_y   = (W/2 + RIB_T/2) / 2;

// The holes of one arm, spread between from and to (both measured along X)
module arm_holes(from, to, plate_t, csk_mode, upright = false) {
    usable = max(8, to - from - 6);
    fs = holes_per_arm == 1 ? [0.55] : holes_per_arm == 2 ? [0.30, 0.75] : holes_per_arm == 3 ? [0.22, 0.52, 0.82] : [0.32, 0.76];
    for (i = [0 : len(fs) - 1])
        for (y = ribs_on == "center" ? (holes_per_arm == 4 ? [-rib_y, rib_y] : [i % 2 == 0 ? -rib_y : rib_y])
               : holes_per_arm == 4 ? [-pair_y, pair_y] : [0])
            translate([from + usable * fs[i], y, 0]) plate_hole(plate_t, csk_mode, upright);
}

// ---- extrusion gusset parts
slot_tab_w = (W >= 35) ? 7.8 : 5.8;
slot_tab_h = 2.2;
head_d = min(HD * 2.2, W - 4);            // room for the bolt head and driver
// Tab that sits in the profile's slot. Its underside slopes 45 degrees, so it prints without support.
module slot_tab(len) rotate([90, 0, 90]) linear_extrude(len, center = true)
    polygon([[0.5, -slot_tab_w/2 - 0.5], [-slot_tab_h, -slot_tab_w/2 + slot_tab_h], [-slot_tab_h, slot_tab_w/2 - 0.5], [-slot_tab_h + 0.5, slot_tab_w/2], [0.5, slot_tab_w/2]]);
// Bolt hole plus the clearance above it, both teardrops (they lie on their side when printed)
module gusset_bolt(len) {
    translate([0, len/2 - 5, 0]) teardrop(d = HD, h = len + 10, cap_h = HD * 0.55);
    translate([0, T + len/2, 0]) teardrop(d = head_d, h = len, cap_h = head_d * 0.55);
}

// ---- checks
has_arm_holes = bracket_type != "extrusion_gusset";
shortest = bracket_type == "t_plate" ? min(L1 - W/2, L2) : bracket_type == "corner_3way" ? min(L1 - min(W, L1 * 0.4), L2 - T)
         : bracket_type == "l_flat" ? min(L1, L2) - min(W, min(L1, L2) * 0.4) : min(L1, L2) - T;
fit_pitch = max(8, shortest - 6) * (holes_per_arm == 1 ? 9 : holes_per_arm == 2 ? 0.45 : holes_per_arm == 3 ? 0.30 : 0.44);
if (has_arm_holes && fit_pitch < hole_clear_d + slot_l)
    echo("[SPEC] WARNING: The screw holes run into each other on the shorter arm. Use fewer holes, a smaller screw or a longer arm.");
if (has_arm_holes && holes_per_arm == 4 && ribs_on != "center" && 2 * pair_y < hole_clear_d + 0.5)
    echo(str("[SPEC] WARNING: Two holes side by side don't fit this width. Make the bracket at least ", ceil(2 * (hole_clear_d + 0.6 + (ribs_on == "both" ? RIB_T : 0))), " mm wide, or use 2 or 3 holes per arm."));
if (has_arm_holes && ribs_on == "center" && hole_clear_d / 2 > (W/2 - RIB_T/2) / 2)
    echo(str("[SPEC] WARNING: The screw heads don't fit beside the center rib. Make the bracket at least ", ceil(2 * hole_clear_d + RIB_T + 0.5), " mm wide, or use side ribs."));

if (bracket_type == "l_ribbed") {
    difference() {
        union() {
            // Horizontal Arm 1 along +X (Z=0 is Outside Bottom, Z=T is Inside Top)
            translate([L1/2, 0, T/2])
                cuboid([L1, W, T], rounding = RND, edges = [TOP+RIGHT, BOTTOM+RIGHT]);
            // Vertical Arm 2 along +Z (X=0 is Outside Back, X=T is Inside Face)
            translate([T/2, 0, L2/2])
                cuboid([T, W, L2], rounding = RND, edges = [TOP+LEFT, TOP+RIGHT]);

            if (gusset_style != "none") {
                rib_t = RIB_T;
                y_positions = (gusset_style == "both") ? [-W/2 + rib_t/2, W/2 - rib_t/2] : [0];
                for (ry = y_positions) {
                    translate([0, ry, 0])
                        rotate([90, 0, 0])
                            linear_extrude(height = rib_t, center = true)
                                polygon([[T, T], [L1 - 2, T], [T, L2 - 2]]);
                }
            }
        }
        // Holes on Horizontal Arm 1 (+X): local Z=0 is bottom outside, Z=T is top inside
        arm_holes(T, L1, T, csk_side_arm1);

        // Holes on Vertical Arm 2 (+Z):
        // Rotate([0, -90, 0]) maps local +X -> +Z (up the vertical arm), and local +Z -> -X!
        // So to map local Z=0 to X=0 (Outside Back) and local Z=T to X=T (Inside Face), we mirror Z before rotating!
        translate([0, 0, 0])
            rotate([0, -90, 0])
                mirror([0, 0, 1])
                    arm_holes(T, L2, T, csk_side_arm2, upright = true);
    }

} else if (bracket_type == "l_flat") {
    // Flat Plate L-Bracket (lying flat on XY plane) with Squared, Rounded Concave Fillet, or Triangled 45° Web Corner!
    difference() {
        linear_extrude(height = T) {
            union() {
                // Horizontal bar along +X (0..L1, 0..W)
                offset(r = 2) offset(r = -2)
                union() {
                    square([L1, W]);
                    square([W, L2]);
                }
                // Interior 90° Corner Reinforcement at (W, W)
                if (inside_corner_style == "triangled" && web_sz > 0) {
                    translate([W - 0.1, W - 0.1])
                        polygon([[0, 0], [web_sz, 0], [0, web_sz]]);
                } else if (inside_corner_style == "rounded" && web_sz > 0) {
                    translate([W - 0.1, W - 0.1])
                        difference() {
                            square([web_sz, web_sz]);
                            translate([web_sz, web_sz]) circle(r = web_sz);
                        }
                }
            }
        }
        // Arm 1 Holes (along X)
        translate([0, W/2, 0])
            arm_holes(min(W, L1 * 0.4), L1, T, csk_side_arm1);      // past the corner, so the arms' holes never meet
        // Arm 2 Holes (along Y)
        translate([W/2, 0, 0])
            rotate([0, 0, 90])
                arm_holes(min(W, L2 * 0.4), L2, T, csk_side_arm2);
    }

} else if (bracket_type == "t_plate") {
    // Flat T-Junction Joining Plate with Crisp Squared 90°, Concave Rounded Fillet, or Triangled 45° Corner Webs!
    difference() {
        linear_extrude(height = T) {
            union() {
                // Crossbar from Y = -W/2 to +W/2 and a stem up to Y = W/2 + L2, outside corners rounded 3 mm
                offset(r = 3) offset(delta = -3) {
                    translate([-L1, -W/2]) square([L1 * 2, W]);
                    translate([-W/2, 0]) square([W, W/2 + L2]);
                }

                // Both Interior 90° Armpits at (X = ±W/2, Y = +W/2)
                if (inside_corner_style == "triangled" && web_sz > 0) {
                    for (side = [-1, 1])
                        scale([side, 1])
                            translate([W/2 - 0.1, W/2 - 0.1])
                                polygon([[0, 0], [web_sz, 0], [0, web_sz]]);
                } else if (inside_corner_style == "rounded" && web_sz > 0) {
                    for (side = [-1, 1])
                        scale([side, 1])
                            translate([W/2 - 0.1, W/2 - 0.1])
                                difference() {
                                    square([web_sz, web_sz]);
                                    translate([web_sz, web_sz]) circle(r = web_sz);
                                }
                }
            }
        }
        // Holes on both sides of the crossbar (Arm 1) and up the stem (Arm 2)
        for (a = [0, 180]) rotate(a) arm_holes(W/2, L1, T, csk_side_arm1);
        rotate(90) arm_holes(W/2, W/2 + L2, T, csk_side_arm2);
    }

} else if (bracket_type == "corner_3way") {
    difference() {
        union() {
            cuboid([L1, W, T], rounding = RND, edges = "Z", anchor = BOTTOM+LEFT+FRONT);
            cuboid([W, L1, T], rounding = RND, edges = "Z", anchor = BOTTOM+LEFT+FRONT);
            cuboid([T, W, L2], rounding = RND, edges = "Y", anchor = BOTTOM+LEFT+FRONT);
            cuboid([W, T, L2], rounding = RND, edges = "X", anchor = BOTTOM+LEFT+FRONT);
        }
        // Two arms on the floor, two faces up the corner post
        from1 = min(W, L1 * 0.4);
        translate([0, W/2, 0]) arm_holes(from1, L1, T, csk_side_arm1);
        translate([W/2, 0, 0]) rotate(90) arm_holes(from1, L1, T, csk_side_arm1);
        translate([0, W/2, 0]) rotate([0, -90, 0]) mirror([0, 0, 1]) arm_holes(T, L2, T, csk_side_arm2, upright = true);
        translate([W/2, 0, 0]) rotate([0, 0, 90]) mirror([0, 1, 0]) rotate([0, -90, 0]) mirror([0, 0, 1]) arm_holes(T, L2, T, csk_side_arm2, upright = true);
    }

} else if (bracket_type == "extrusion_gusset") {
    difference() {
        union() {
            linear_extrude(height = W)
                polygon([[0, 0], [L1, 0], [L1, T], [T, L2], [0, L2]]);
            translate([L1/2, 0, W/2]) slot_tab(L1 * 0.6);
            translate([0, L2/2, W/2]) rotate(-90) slot_tab(L2 * 0.6);
        }
        translate([L1 * 0.55, 0, W/2]) gusset_bolt(L2);
        translate([0, L2 * 0.55, W/2]) rotate(-90) gusset_bolt(L1);
    }
    if (head_d < HD * 1.9)
        echo(str("[SPEC] WARNING: The bolt head doesn't fit this width. Make the bracket at least ", ceil(HD * 2.2 + 4), " mm wide or use a smaller screw."));
}
function wood_name(d) = d < 2.8 ? "#2 / M2.5" : d < 3.3 ? "#4 / M3" : d < 3.8 ? "#6 / M3.5" : d < 4.6 ? "#8 / M4" : d < 5.6 ? "#10 / M5" : d < 7 ? "1/4\" / M6" : d < 9 ? "5/16\" / M8" : "3/8\" / M10";

// ---- shopping list
BR_ARMS = (bracket_type == "t_plate") ? 3 : (bracket_type == "corner_3way") ? 4 : 2;
if (has_arm_holes)
    echo(str("[BOM] ", BR_ARMS * holes_per_arm, "|", wood_name(hole_diam - 0.2), " screw or bolt (", hole_diam, " mm holes)|buy|Wood screws for wood; bolts + nuts for metal|", "|"));
else
    echo(str("[BOM] 2|", wood_name(hole_diam - 0.2), " button-head bolt + T-nut|buy|Bolts the gusset into the profile's slots; T-nuts can be printed in Extrusion Accessories|", "|"));
