// =====================================================================
//  22_HINGES.SCAD — Parametric Butt Hinges
//  Print-in-place (45° cone pivots, no pin to insert) or separate leaves
//  joined by filament, a bolt + captive nut, or a Fasteners axle pin.
//  Leaves print flat on the bed; no supports needed.
// =====================================================================

/* [1. Hinge Pin Style] */
// How the Two Leaves Are Joined [print_in_place:Print-in-Place (45° Cone Pivots — Prints Assembled), filament:Scrap Filament Pin (Push a Piece of Filament Through), bolt:Bolt + Captive Nut (Printed or Metal), clip_pin:Axle Pin + Retaining Clip (From Fasteners)]
pin_style = "print_in_place";

// Filament Diameter for the Pin [1.75:1.75 mm, 2.85:2.85 mm] @show_if(pin_style=filament)
filament_d = 1.75;

// Bolt / Axle Pin Size [3:M3, 4:M4, 5:M5, 6:M6, 8:M8] @show_if(pin_style=bolt|clip_pin)
pin_size = 4;

/* [2. Hinge Size] */
// Hinge Length Along the Pin (mm) [30:30 mm, 40:40 mm, 50:50 mm (~2"), 60:60 mm, 75:75 mm (~3"), 100:100 mm (~4")]
hinge_length = 50;

// Leaf Width From Pin to Edge (mm) [15:15 mm, 20:20 mm, 25:25 mm (~1"), 30:30 mm, 40:40 mm]
leaf_width = 20;

// Leaf Thickness (mm) [2:2 mm, 2.5:2.5 mm, 3:3 mm (Standard), 4:4 mm, 5:5 mm (Heavy)]
leaf_thickness = 3;

// Number of Knuckles [3:3 Knuckles, 5:5 Knuckles (Standard), 7:7 Knuckles]
knuckles = 5;

/* [3. Mounting Holes] */
// Screw Holes per Leaf [0:None, 2:2 Holes, 3:3 Holes, 4:4 Holes]
screw_holes = 2;

// Screw Size (Countersunk) [3:M3 / #4 Wood Screw, 3.5:M3.5 / #6 Wood Screw, 4:M4 / #8 Wood Screw, 5:M5 / #10 Wood Screw]
screw_size = 3.5;

/* [4. Fit & Clearance] */
// Gap Between Moving Parts (mm) [0.25:0.25 mm (Tight — Tuned Printer), 0.3:0.30 mm, 0.35:0.35 mm (Recommended), 0.4:0.40 mm, 0.5:0.50 mm (Loose / 0.6 mm Nozzle)]
clearance = 0.35;

/* [Hidden] */
$fn = 64;
eps = 0.01;

PIP = (pin_style == "print_in_place");
L   = hinge_length;
W   = leaf_width;
t   = leaf_thickness;
n   = max(3, knuckles % 2 == 1 ? knuckles : knuckles + 1);   // odd: leaf A owns both end knuckles
g   = clearance;

// Hole through the knuckles for the pin styles
bore_loose = (pin_style == "filament") ? filament_d + 0.35 : pin_size + 0.3;
bore_tight = (pin_style == "filament") ? filament_d + 0.1  : bore_loose;   // filament: grips in leaf A, turns in leaf B

// Nut for the bolt style: [across flats, thickness]; the end knuckle must be big enough to hold it
nut   = (pin_size == 3) ? [5.5, 2.4] : (pin_size == 4) ? [7, 3.2] : (pin_size == 5) ? [8, 4.7] : (pin_size == 6) ? [10, 5.2] : [13, 6.8];
nut_r = (pin_style == "bolt") ? (nut[0] + 0.3) / cos(30) / 2 : 0;   // nut pocket corner radius

// Pivot axis sits at leaf-thickness height, so the hinge closes flat (leaf on leaf).
// Pin styles may need it higher to keep a wall under the hole.
zc = PIP ? t : max(t, bore_loose / 2 + 1.2, nut_r + 0.8);
R  = PIP ? t + 0.5 : max(t + 0.5, bore_loose / 2 + 1.6, nut_r + 1.2, zc + 0.3);   // knuckle radius (flat strip where it meets the bed)

kl = (L - (n - 1) * g) / n;                                   // knuckle length
function seg_x0(i) = i * (kl + g);
function owner_a(i) = (i % 2 == 0);

// 45° cone pivots (print-in-place)
cone_r   = min(R - 1.2, (kl - 1.0) / 2 - g);                  // cone base radius on the face of a leaf-A knuckle
cone_tip = 0.6;                                               // flat tip radius
cone_h   = cone_r - cone_tip;


// Fasteners length menu, for suggestions
len_menu = [10, 16, 20, 25, 30, 35, 40, 50, 60, 75, 100];
bolt_tl  = max(6, ceil(nut[1] + 2));   // threaded length for the bolt style: just enough to pass through the nut
function next_len(x) = [for (v = len_menu) if (v >= x) v][0];

// ---------------------------------------------------------------------
// Geometry helpers (pin axis runs along X at y = 0, z = zc)
// ---------------------------------------------------------------------
// Knuckle = round profile with a flat where it meets the bed, extruded along the pin axis.
// (Built in 2D, then extruded: slicing a 3D cylinder flat leaves paper-thin mesh slivers.)
module knuckle(i) {
    translate([seg_x0(i), 0, 0]) rotate([90, 0, 90])     // 2D (u, v) -> global (y, z), extruded along +x
        linear_extrude(height = kl)
            intersection() {
                translate([0, zc]) circle(r = R);
                translate([-R - 1, 0]) square([2 * R + 2, zc + R + 1]);
            }
}

// Teardrop hole along X, point up, so it prints sideways without sagging
module teardrop_x(d, x0, len) {
    translate([x0, 0, zc]) rotate([0, 90, 0])
        linear_extrude(height = len)
            union() {
                circle(d = d);
                rotate(135) square(d / 2);     // local -x = global up
            }
}

// side = -1 for leaf A (y < 0), +1 for leaf B (y > 0)
module leaf(side, owns_even) {
    difference() {
        union() {
            // flat leaf, cut back around the other leaf's knuckles so they can turn
            difference() {
                translate([0, side < 0 ? -W : 0, 0]) cube([L, W, t]);
                for (i = [0 : n - 1]) if (owner_a(i) != owns_even)
                    translate([seg_x0(i) - g, side < 0 ? -(R + g) : -1, -1])
                        cube([kl + 2 * g, R + g + 1, t + 2]);
            }
            for (i = [0 : n - 1]) if (owner_a(i) == owns_even) knuckle(i);
        }
        // countersunk mounting holes from the top face
        if (screw_holes > 0)
            for (k = [0 : screw_holes - 1]) {
                hx = L * (k + 0.5) / screw_holes;
                hy = side * (R + g + (W - R - g) / 2);
                translate([hx, hy, -1]) cylinder(d = screw_size + 0.4, h = t + 2);
                translate([hx, hy, t - screw_size * 0.6]) cylinder(d1 = screw_size + 0.4, d2 = screw_size * 2 + 0.6, h = screw_size * 0.6 + eps);
            }
    }
}

// ---------------------------------------------------------------------
// Print-in-place: leaf A knuckles carry cones that sit in sockets in leaf B
// ---------------------------------------------------------------------
module cone_at(xface, dir) {     // dir = +1 points +x, -1 points -x
    translate([xface, 0, zc]) rotate([0, dir > 0 ? 90 : -90, 0])
        cylinder(r1 = cone_r, r2 = cone_tip, h = cone_h);
}
module socket_at(xface, dir) {   // cone + clearance, perpendicular to the cone surface
    translate([xface - dir * eps, 0, zc]) rotate([0, dir > 0 ? 90 : -90, 0])
        cylinder(r1 = cone_r + g * sqrt(2), r2 = cone_tip + g * (sqrt(2) - 1), h = cone_h + g + eps);
}

module leaf_a_pip() {
    union() {
        leaf(-1, true);
        for (i = [0 : n - 1]) if (owner_a(i)) {
            if (i > 0)     cone_at(seg_x0(i), -1);          // into the leaf-B knuckle on its left
            if (i < n - 1) cone_at(seg_x0(i) + kl, +1);     // into the leaf-B knuckle on its right
        }
    }
}

module leaf_b_pip() {
    difference() {
        leaf(+1, false);
        for (i = [0 : n - 1]) if (owner_a(i)) {
            if (i > 0)     socket_at(seg_x0(i), -1);
            if (i < n - 1) socket_at(seg_x0(i) + kl, +1);
        }
    }
}

// ---------------------------------------------------------------------
// Pin styles: same leaves with a hole through the knuckles, printed apart
// ---------------------------------------------------------------------
module leaf_a_pinned() {
    difference() {
        leaf(-1, true);
        teardrop_x(bore_tight, -1, L + 2);
        if (pin_style == "bolt")   // captive nut pocket in the first knuckle (vertex up so its top prints cleanly)
            translate([-eps, 0, zc]) rotate([0, 90, 0]) rotate(0) cylinder(d = (nut[0] + 0.3) / cos(30), h = nut[1] + 0.3, $fn = 6);
    }
}
module leaf_b_pinned() {
    difference() {
        leaf(+1, false);
        teardrop_x(bore_loose, -1, L + 2);
    }
}

// ---------------------------------------------------------------------
// Output
// ---------------------------------------------------------------------
if (PIP) {
    echo(str("[SPEC] Print-in-Place Hinge: ", L, " × ", 2 * W, " mm open, ", t, " mm leaves, ", n, " knuckles | Gap: ", g,
             " mm | After printing, flex it back and forth a few times to break it free. Too stiff or fused? Reprint 0.05 mm looser."));
    leaf_a_pip();
    leaf_b_pip();
} else {
    sep = 2 * R + 6;   // print the leaves apart so nothing can fuse
    note = (pin_style == "filament") ?
             str("Pin: a ", L + 2, " mm piece of ", filament_d, " mm filament (push through, trim, melt the ends with a lighter or soldering iron to lock it)")
         : (pin_style == "bolt") ?
             str("Pin: M", pin_size, " bolt with ", L - bolt_tl, " mm unthreaded + ", bolt_tl, " mm threaded (", L, " mm total; the smooth part is the pivot) + M", pin_size,
                 " nut pressed into the end pocket — set those two lengths in Fasteners (use ✏️ for exact values) or use a metal shoulder bolt")
           : str("Pin: Fasteners → Axle Pin + Retaining Clip, size M", pin_size, ", grip length ", next_len(L), " mm (add a washer if there is extra length)");
    echo(str("[SPEC] Hinge (", pin_style, "): ", L, " × ", 2 * W, " mm open, ", t, " mm leaves, ", n, " knuckles, ", round(2 * R * 10) / 10, " mm knuckle diameter | ", note,
             zc > t ? str(" | Closes with a ", round(2 * (zc - t) * 10) / 10, " mm gap between the leaves (room for the pin)") : ""));
    leaf_a_pinned();
    translate([0, sep, 0]) leaf_b_pinned();
}
