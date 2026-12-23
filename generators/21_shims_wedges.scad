// @title Shims & Wedges
// @group Fasteners & Shop Hardware
// =====================================================================
//  21_SHIMS_WEDGES.SCAD — Parametric Shims, Wedges & Leveling Pairs
//  Everything prints flat on the bed with no supports.
// =====================================================================

/* [1. Shim Style] */
// Shim Type [wedge:Tapered Wedge Shim (Doors, Furniture, Cabinets), horseshoe:U-Shaped Slotted Shim (Slides Around a Bolt), flat_set:Flat Shim Set (Labeled Thicknesses on a Ring), stepped:Stepped Shim / Height Gauge (Staircase), leveling_pair:Interlocking Leveling Wedge Pair (Slide to Set Height)]
shim_type = "wedge";

/* [2. Wedge Size] */
// Wedge Length (mm) [40:40 mm, 50:50 mm, 75:75 mm (~3"), 100:100 mm (~4"), 125:125 mm, 150:150 mm (~6")] @show_if(shim_type=wedge|leveling_pair)
wedge_length = 75;

// Wedge Width (mm) [15:15 mm, 20:20 mm, 25:25 mm (~1"), 30:30 mm, 40:40 mm, 50:50 mm (~2")] @show_if(shim_type=wedge|leveling_pair)
wedge_width = 25;

// Thin End Thickness (mm) [0.6:0.6 mm, 1:1 mm, 2:2 mm, 3:3 mm, 4:4 mm] @show_if(shim_type=wedge|leveling_pair)
thin_end = 1;

// Thick End Thickness (mm) [4:4 mm, 5:5 mm, 6:6 mm (~1/4"), 8:8 mm, 10:10 mm (~3/8"), 12:12 mm (~1/2"), 15:15 mm, 20:20 mm (~3/4")] @show_if(shim_type=wedge|leveling_pair)
thick_end = 8;

// Grip Ridges Across the Top (Stops the Wedge Sliding Out) @show_if(shim_type=wedge)
grip_ridges = true;

// Snap-Off Score Lines Every 10 mm (Break to Shorten) @show_if(shim_type=wedge)
snap_scores = false;

/* [3. U-Shaped Slotted Shim] */
// Bolt / Screw Size the Slot Fits [3:M3 / #4, 4:M4 / #8, 5:M5 / #10, 6:M6 / 1/4", 8:M8 / 5/16", 10:M10 / 3/8", 12:M12 / 1/2"] @show_if(shim_type=horseshoe)
bolt_size = 6;

// Shim Thickness (mm) [0.5:0.5 mm, 1:1 mm, 1.5:1.5 mm, 2:2 mm, 2.5:2.5 mm, 3:3 mm (~1/8"), 4:4 mm, 5:5 mm, 6:6 mm (~1/4")] @show_if(shim_type=horseshoe)
horseshoe_thickness = 1;

// Shim Body Size [small:Small (Compact Around the Bolt), standard:Standard, large:Large (Wide Bearing Area)] @show_if(shim_type=horseshoe)
horseshoe_size = "standard";

/* [4. Flat Shim Set] */
// Thickness Set [half_mm:0.5 / 1 / 1.5 / 2 / 2.5 / 3 mm, whole_mm:1 / 2 / 3 / 4 / 5 / 6 mm, binary:0.5 / 1 / 2 / 4 / 8 mm (Stack to Any Half-mm Height), fine:0.4 / 0.6 / 0.8 / 1 / 1.2 / 1.5 mm, imperial:1/64 / 1/32 / 1/16 / 1/8 / 3/16 / 1/4 in] @show_if(shim_type=flat_set)
shim_set = "half_mm";

// Shim Size in the Set [20x40:20 × 40 mm, 25x50:25 × 50 mm, 30x60:30 × 60 mm] @show_if(shim_type=flat_set)
set_shim_size = "25x50";

/* [5. Stepped Shim] */
// Number of Steps [3:3 Steps, 4:4 Steps, 5:5 Steps, 6:6 Steps, 8:8 Steps, 10:10 Steps] @show_if(shim_type=stepped)
step_count = 5;

// Height Added Per Step (mm) [0.5:0.5 mm, 1:1 mm, 2:2 mm, 3:3 mm, 5:5 mm] @show_if(shim_type=stepped)
step_height = 1;

// Step Length (mm) [8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm] @show_if(shim_type=stepped)
step_length = 12;

// Stepped Shim Width (mm) [15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm] @show_if(shim_type=stepped)
step_width = 25;

/* [6. Labels & Quantity] */
// Engrave Thickness Labels (Flat-Topped Shims Only) @show_if(shim_type=horseshoe|flat_set|stepped)
engrave_labels = true;

// How Many to Print [1:1, 2:2, 4:4, 6:6, 8:8, 10:10] @show_if(shim_type=wedge|horseshoe|leveling_pair)
quantity = 2;

/* [Hidden] */
$fn = 48;
eps = 0.01;
font = "Liberation Sans:style=Bold";
gap = 5;   // spacing between parts on the plate

function join(l, sep = " / ", i = 0) = (i >= len(l)) ? "" : str(l[i], (i < len(l) - 1) ? sep : "", join(l, sep, i + 1));
function fmt(v) = (round(v * 100) / 100 == round(v)) ? str(round(v)) : str(round(v * 100) / 100);

// Thickness of a tapered wedge at position x along its length
function wedge_z(x, L, t0, t1) = t0 + (t1 - t0) * x / L;

// ---------------------------------------------------------------------
// Tapered wedge: side profile extruded across its width
// ---------------------------------------------------------------------
module tapered_wedge(L, W, t0, t1, ridges, scores) {
    ridge_h = 0.4;
    difference() {
        union() {
            rotate([90, 0, 0]) translate([0, 0, -W])
                linear_extrude(height = W)
                    polygon([[0, 0], [L, 0], [L, t1], [0, t0]]);
            if (ridges) {
                // Low triangular ridges across the top, following the slope, starting where the wedge is >= 2 mm thick
                for (x = [6 : 4 : L - 3]) if (wedge_z(x, L, t0, t1) >= 2)
                    translate([x, 0, wedge_z(x, L, t0, t1) - eps])
                        rotate([-90, 0, 0])
                            linear_extrude(height = W)
                                polygon([[-0.7, 0], [0.7, 0], [0, -ridge_h]]);
            }
        }
        if (scores) {
            // V-groove score lines (35% of local thickness) to snap the wedge shorter
            for (x = [10 : 10 : L - 10]) {
                d = wedge_z(x, L, t0, t1) * 0.35;
                translate([x, -1, wedge_z(x, L, t0, t1) + eps])
                    rotate([-90, 0, 0])
                        linear_extrude(height = W + 2)
                            polygon([[-d * 0.6, 0], [-max(d * 0.6, 0.8), -1], [max(d * 0.6, 0.8), -1], [d * 0.6, 0], [0, d]]);   // reaches up through the grip ridges too
            }
        }
    }
}

// ---------------------------------------------------------------------
// Leveling wedge: same taper, sloped face covered in symmetric V-teeth.
// Two identical wedges face-to-face mesh at any tooth position, so the pair
// locks at the height you slide it to.
// ---------------------------------------------------------------------
module leveling_wedge(L, W, t0, t1) {
    pitch = 2.0;
    tooth = 0.6;
    n = floor(L / pitch);
    top = [for (i = [0 : 2 * n]) let(x = i * pitch / 2)
              [x, wedge_z(x, L, t0, t1) + ((i % 2 == 0) ? 0 : -tooth)]];
    rotate([90, 0, 0]) translate([0, 0, -W])
        linear_extrude(height = W)
            polygon(concat([[0, 0], [n * pitch, 0]], [for (i = [len(top) - 1 : -1 : 0]) top[i]]));
}

// ---------------------------------------------------------------------
// U-shaped slotted shim
// ---------------------------------------------------------------------
module horseshoe_shim(d, t, size, label) {
    slot = d + 0.6;
    W = slot + ((size == "small") ? 8 : (size == "large") ? 20 : 12);
    L = W * 1.35 + 8;
    hole_y = W / 2;                 // slot center distance from the open end... measured from bolt center to closed end below
    difference() {
        linear_extrude(height = t)
            difference() {
                offset(r = 2) offset(delta = -2) square([W, L]);
                // slot from the open end down to the bolt position, with a flared mouth
                translate([W / 2, L - hole_y]) circle(d = slot);
                translate([W / 2 - slot / 2, L - hole_y]) square([slot, hole_y + 1]);
                translate([W / 2, L + 0.01]) polygon([[-slot / 2 - 1.2, 0], [slot / 2 + 1.2, 0], [slot / 2, -1.5], [-slot / 2, -1.5]]);
            }
        if (label) engrave_text(str(fmt(t), " mm"), W / 2, (L - hole_y - slot / 2) / 2, t, min(5, W * 0.22));
    }
}

module engrave_text(txt, x, y, t, size) {
    depth = min(0.4, t * 0.45);
    translate([x, y, t - depth])
        linear_extrude(height = depth + 0.1)
            text(txt, size = size, font = font, halign = "center", valign = "center");
}

// ---------------------------------------------------------------------
// Flat shim with hanging hole and label
// ---------------------------------------------------------------------
module flat_shim(t, w, l, label) {
    difference() {
        linear_extrude(height = t)
            difference() {
                offset(r = 2) offset(delta = -2) square([w, l]);
                translate([w / 2, l - 5]) circle(d = 4.5);   // ring / hook hole
            }
        engrave_text(label, w / 2, (l - 10) / 2, t, min(6, w * 0.24));
    }
}

// ---------------------------------------------------------------------
// Stepped shim
// ---------------------------------------------------------------------
module stepped_shim(n, h, sl, w, label) {
    difference() {
        union() for (i = [0 : n - 1])
            translate([i * sl, 0, 0]) cube([sl + ((i < n - 1) ? eps : 0), w, h * (i + 1)]);
        if (label && sl >= 8) for (i = [0 : n - 1])
            translate([i * sl, 0, 0]) engrave_text(fmt(h * (i + 1)), sl / 2, w / 2, h * (i + 1), min(4, sl * 0.32));
    }
}

// ---------------------------------------------------------------------
// Layout helpers
// ---------------------------------------------------------------------
module grid(count, cell_x, cell_y) {
    cols = max(1, ceil(sqrt(count * cell_y / cell_x)));
    for (i = [0 : count - 1])
        translate([(i % cols) * cell_x, floor(i / cols) * cell_y, 0]) children();
}

// Flat-set thickness lists and labels
set_vals = (shim_set == "whole_mm") ? [1, 2, 3, 4, 5, 6] :
           (shim_set == "binary")   ? [0.5, 1, 2, 4, 8] :
           (shim_set == "fine")     ? [0.4, 0.6, 0.8, 1, 1.2, 1.5] :
           (shim_set == "imperial") ? [25.4 / 64, 25.4 / 32, 25.4 / 16, 25.4 / 8, 25.4 * 3 / 16, 25.4 / 4] :
                                      [0.5, 1, 1.5, 2, 2.5, 3];
set_labels = (shim_set == "imperial") ? ["1/64", "1/32", "1/16", "1/8", "3/16", "1/4"] :
             [for (v = set_vals) str(fmt(v))];
set_w = (set_shim_size == "20x40") ? 20 : (set_shim_size == "30x60") ? 30 : 25;
set_l = set_w * 2;

layer_tip = (shim_type == "flat_set" && shim_set == "imperial") ? "use 0.1 mm layers (imperial sizes are not whole layer counts)"
          : "for exact thickness, use a layer height that divides it evenly (0.1 mm works for all; 0.25 mm for half-mm sizes)";

if (shim_type == "wedge") {
    echo(str("[SPEC] Tapered Wedge: ", wedge_length, " × ", wedge_width, " mm | ", fmt(thin_end), " → ", fmt(thick_end), " mm thick | Qty: ", quantity));
    grid(quantity, wedge_length + gap, wedge_width + gap)
        tapered_wedge(wedge_length, wedge_width, thin_end, max(thick_end, thin_end + 0.5), grip_ridges, snap_scores);
} else if (shim_type == "leveling_pair") {
    echo(str("[SPEC] Leveling Wedge Pair: ", wedge_length, " × ", wedge_width, " mm | Stacked height adjusts about ", fmt(thin_end + thick_end), " mm (centered) ± ", fmt((thick_end - thin_end) / 2), " mm | Print 2 per pair, stack teeth-to-teeth | Pairs: ", quantity));
    grid(quantity * 2, wedge_length + gap, wedge_width + gap)
        leveling_wedge(wedge_length, wedge_width, max(thin_end, 1.2), max(thick_end, thin_end + 1));
} else if (shim_type == "horseshoe") {
    W = bolt_size + 0.6 + ((horseshoe_size == "small") ? 8 : (horseshoe_size == "large") ? 20 : 12);
    echo(str("[SPEC] U-Shaped Shim: for ", bolt_size, " mm bolt | ", fmt(horseshoe_thickness), " mm thick | Qty: ", quantity, " | Tip: ", layer_tip));
    grid(quantity, W + gap, W * 1.35 + 8 + gap)
        horseshoe_shim(bolt_size, horseshoe_thickness, horseshoe_size, engrave_labels);
} else if (shim_type == "flat_set") {
    echo(str("[SPEC] Flat Shim Set: ", len(set_vals), " shims, ", set_w, " × ", set_l, " mm | Thicknesses: ", join(set_labels), (shim_set == "imperial") ? " in" : " mm", " | Tip: ", layer_tip));
    for (i = [0 : len(set_vals) - 1])
        translate([i * (set_w + gap), 0, 0])
            flat_shim(set_vals[i], set_w, set_l, engrave_labels ? set_labels[i] : "");
} else if (shim_type == "stepped") {
    echo(str("[SPEC] Stepped Shim: ", step_count, " steps of ", fmt(step_height), " mm (", fmt(step_height), " → ", fmt(step_height * step_count), " mm) | ", step_count * step_length, " × ", step_width, " mm"));
    stepped_shim(step_count, step_height, step_length, step_width, engrave_labels);
}
