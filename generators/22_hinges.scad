// @title Hinges
// @group Motion & Mechanisms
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

// Bolt / Axle Pin Size [3:M3, 3.505:#6-32, 4:M4, 4.166:#8-32, 4.826:#10-24, 5:M5, 6:M6, 6.35:1/4"-20, 8:M8] @show_if(pin_style=bolt|clip_pin)
pin_size = 4;

/* [2. Hinge Size] */
// Hinge Length Along the Pin (mm) [30:30 mm, 40:40 mm, 50:50 mm (~2"), 60:60 mm, 75:75 mm (~3"), 100:100 mm (~4")]
hinge_length = 50;

// Leaf Width From Pin to Edge (mm) [15:15 mm, 20:20 mm, 25:25 mm (~1"), 30:30 mm, 40:40 mm]
leaf_width = 20;

// Leaf Thickness (mm) [2:2 mm, 2.5:2.5 mm, 3:3 mm (Standard), 4:4 mm, 5:5 mm (Heavy)]
leaf_thickness = 3;

// Rounded Outer Corners (Radius, mm) [0:Square Corners, 2:2 mm, 3:3 mm, 5:5 mm, 8:8 mm, 99:Fully Rounded Ends]
corner_radius = 0;

// Number of Knuckles [3:3 Knuckles, 5:5 Knuckles (Standard), 7:7 Knuckles]
knuckles = 5;

/* [3. Mounting Holes] */
// Screw Holes per Leaf [0:None, 2:2 Holes, 3:3 Holes, 4:4 Holes]
screw_holes = 2;

// Screw Hole Layout [auto:Auto (Evenly Spaced), custom:Custom Spacing (Match an Existing Hinge or Holes)] @show_if(screw_holes=1|2|3|4|5|6)
hole_layout = "auto";

// Hole Spacing — Center to Center Along the Pin (mm) [15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 35:35 mm, 40:40 mm, 50:50 mm, 60:60 mm, 70:70 mm, 80:80 mm] @show_if(hole_layout=custom, screw_holes=1|2|3|4|5|6)
hole_spacing = 30;

// Hole Distance From the Pin Center (mm) [0:Auto (Middle of the Leaf), 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 18:18 mm, 20:20 mm, 25:25 mm] @show_if(hole_layout=custom, screw_holes=1|2|3|4|5|6)
hole_offset = 0;

// Screw Size (Countersunk) [3:M3 / #4 Wood Screw, 3.5:M3.5 / #6 Wood Screw, 4:M4 / #8 Wood Screw, 5:M5 / #10 Wood Screw]
screw_size = 3.5;

/* [4. Fit & Clearance] */
// Gap Between Moving Parts (mm) [0.25:0.25 mm (Tight — Tuned Printer), 0.3:0.30 mm, 0.35:0.35 mm (Recommended), 0.4:0.40 mm, 0.5:0.50 mm (Loose / 0.6 mm Nozzle)] @fit(free)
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
// metric nuts, then inch hex nuts (#6, #8, #10, 1/4") in mm
NUTS  = [[3, 5.5, 2.4], [3.505, 7.94, 2.78], [4, 7, 3.2], [4.166, 8.73, 3.18], [4.826, 9.53, 3.18], [5, 8, 4.7], [6, 10, 5.2], [6.35, 11.11, 5.56], [8, 13, 6.8]];
nut_row = [for (r = NUTS) if (abs(r[0] - pin_size) < 0.01) r];
nut   = len(nut_row) ? [nut_row[0][1], nut_row[0][2]] : [pin_size * 1.7, pin_size * 0.8];
PIN_NAME = abs(pin_size - 3.505) < 0.01 ? "#6-32" : abs(pin_size - 4.166) < 0.01 ? "#8-32" : abs(pin_size - 4.826) < 0.01 ? "#10-24" : abs(pin_size - 6.35) < 0.01 ? "1/4\"-20" : str("M", pin_size);
nut_r = (pin_style == "bolt") ? (nut[0] + 0.3) / cos(30) / 2 : 0;   // nut pocket corner radius

// Pivot axis sits at leaf-thickness height, so the hinge closes flat (leaf on leaf).
// Pin styles may need it higher to keep a wall under the hole.
zc = PIP ? t : max(t, bore_loose / 2 + 1.2, nut_r + 0.8);
R  = PIP ? t + 0.5 : max(t + 0.5, bore_loose / 2 + 1.6, nut_r + 1.2, zc + 0.3);   // knuckle radius (flat strip where it meets the bed)

kl = (L - (n - 1) * g) / n;                                   // knuckle length

// Corner rounding on the leaf's outer edge, capped so it stays clear of the knuckle area
CR_MAX = max(0, min(L / 2 - 0.01, W - R - g - 1));
CR     = min(corner_radius, CR_MAX);

// Screw holes: centered across the leaf; along it, evenly spaced but moved in from the ends
// when a rounded corner would cut into the countersink
CS_M    = (screw_size * 2 + 0.6) / 2 + 1;                            // countersink radius + 1 mm wall
CUSTOM  = hole_layout == "custom" && screw_holes > 0;
HOLE_Y_AUTO = R + g + (W - R - g) / 2;                               // middle of the leaf
HOLE_Y_MIN  = R + g + CS_M - 0.5;                                    // countersink stays clear of the knuckle cut-back
HOLE_Y_MAX  = W - CS_M + 0.5;                                        // ...and 0.5 mm in from the outer edge
HOLE_Y  = (CUSTOM && hole_offset > 0) ? max(HOLE_Y_MIN, min(hole_offset, HOLE_Y_MAX)) : HOLE_Y_AUTO;   // distance from the pin line
OFFSET_CAPPED = CUSTOM && hole_offset > 0 && abs(HOLE_Y - hole_offset) > 0.01;
HOLE_DY = max(0, HOLE_Y - (W - CR));                                  // how far into the corner's height band
HOLE_X_MIN = (CR <= 0.01) ? 0 : (CR - CS_M > HOLE_DY) ? max(CS_M, CR - sqrt(pow(CR - CS_M, 2) - pow(HOLE_DY, 2))) : max(CS_M, CR);
HOLE_X0 = max(L / (2 * max(1, screw_holes)), HOLE_X_MIN);
function hole_x(k) = CUSTOM ? L / 2 + (k - (screw_holes - 1) / 2) * hole_spacing
                   : screw_holes == 1 ? L / 2 : HOLE_X0 + k * (L - 2 * HOLE_X0) / (screw_holes - 1);
HOLE_PITCH    = screw_holes > 1 ? (CUSTOM ? hole_spacing : (L - 2 * HOLE_X0) / (screw_holes - 1)) : 0;
HOLES_CROWDED = screw_holes > 1 && HOLE_PITCH < 2 * CS_M - 1;
HOLE_END_MIN  = max(CS_M - 0.5, HOLE_X_MIN);                         // closest a hole center may sit to an end
HOLES_PAST_END = CUSTOM && screw_holes > 1 && hole_x(0) < HOLE_END_MIN - 0.01;
LEN_NEEDED    = (screw_holes - 1) * hole_spacing + 2 * HOLE_END_MIN;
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

// Leaf outline from y = 0 (pin side) to y = W (outer edge), outer corners rounded by CR
module leaf_outline() {
    if (CR <= 0.01) square([L, W]);
    else intersection() {
        square([L, W]);                 // never reach past the pin line into the other leaf
        hull() {
            square([L, W - CR]);
            translate([CR, W - CR]) circle(r = CR, $fn = 48);
            translate([L - CR, W - CR]) circle(r = CR, $fn = 48);
        }
    }
}

// side = -1 for leaf A (y < 0), +1 for leaf B (y > 0)
module leaf(side, owns_even) {
    difference() {
        union() {
            // flat leaf, cut back around the other leaf's knuckles so they can turn
            difference() {
                linear_extrude(height = t) mirror([0, side < 0 ? 1 : 0]) leaf_outline();
                for (i = [0 : n - 1]) if (owner_a(i) != owns_even)
                    translate([seg_x0(i) - g, side < 0 ? -(R + g) : -1, -1])
                        cube([kl + 2 * g, R + g + 1, t + 2]);
            }
            for (i = [0 : n - 1]) if (owner_a(i) == owns_even) knuckle(i);
        }
        // countersunk mounting holes from the top face
        if (screw_holes > 0)
            for (k = [0 : screw_holes - 1]) {
                hx = hole_x(k);
                hy = side * HOLE_Y;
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
if (screw_holes > 0)
    echo(str("[SPEC] Screw holes: ", screw_holes, " per leaf", screw_holes > 1 ? str(", ", round(HOLE_PITCH * 10) / 10, " mm apart") : "",
             ", ", round(HOLE_Y * 10) / 10, " mm from the pin center (", round((2 * HOLE_Y) * 10) / 10, " mm between the two rows when open)"));
if (OFFSET_CAPPED) echo(str("[SPEC] WARNING: Holes ", hole_offset, " mm from the pin don't fit this leaf (", round(HOLE_Y_MIN * 10) / 10, "–", round(HOLE_Y_MAX * 10) / 10,
                            " mm fits): using ", round(HOLE_Y * 10) / 10, " mm. Change the leaf width or screw size to match your holes."));
if (HOLES_PAST_END) echo(str("[SPEC] WARNING: ", screw_holes, " holes ", hole_spacing, " mm apart don't fit on a ", L, " mm hinge", CR > 0 ? " with these corners" : "",
                             ": the end holes break out. Make the hinge at least ", ceil(LEN_NEEDED), " mm long", CR > 0 ? " or use smaller corners" : "", "."));
if (HOLES_CROWDED) echo(str("[SPEC] WARNING: ", screw_holes, " screw holes are crowded on a ", L, " mm hinge with these corners. Use fewer holes, smaller corners or a longer hinge."));
// ---- shopping list
WOOD = screw_size == 3 ? ["#4", "M3"] : screw_size == 3.5 ? ["#6", "M3.5"] : screw_size == 4 ? ["#8", "M4"] : ["#10", "M5"];
if (screw_holes > 0)
    echo(str("[BOM] ", 2 * screw_holes, "|", WOOD[0], " × 5/8\" (", WOOD[1], " × 16 mm) countersunk wood screw|buy|Use machine screws + nuts for metal or plastic|", "|"));
PIN_IMP = abs(pin_size - round(pin_size)) > 0.01;
if (!PIP && pin_style == "bolt")
    echo(str("[BOM] 1|", PIN_NAME, " bolt, ", L, " mm long", PIN_IMP ? str(" (", ceil(L / 25.4 * 4) / 4, "\")") : "", " — or a shoulder bolt + nut|buy_or_print|The smooth part is the pivot|01_fasteners.scad|",
             PIN_IMP ? str("part=both;unit_system=imperial;size_imperial=", PIN_NAME == "1/4\"-20" ? "1/4-20" : PIN_NAME, ";inch_length=", ceil(L / 25.4 * 4) / 4, ";washers_per_bolt=0")
                     : str("part=both;unit_system=metric;size=M", pin_size, ";unthreaded_length=", L - bolt_tl, ";threaded_length=", bolt_tl, ";washers_per_bolt=0")));
if (!PIP && pin_style == "clip_pin")
    echo(str("[BOM] 1|", PIN_NAME, " axle pin + retaining clip, ", next_len(L), " mm grip|print|Fasteners → Axle Pin + Retaining Clip|01_fasteners.scad|",
             PIN_IMP ? str("part=pin_clip;unit_system=imperial;size_imperial=", PIN_NAME == "1/4\"-20" ? "1/4-20" : PIN_NAME, ";pin_grip_length=", next_len(L))
                     : str("part=pin_clip;unit_system=metric;size=M", pin_size, ";pin_grip_length=", next_len(L))));
if (!PIP && pin_style == "filament")
    echo(str("[BOM] 1|", filament_d, " mm filament, ", L + 2, " mm piece|included|From your spool: push through, trim, melt the ends to lock|", "|"));
if (PIP) {
    echo(str("[SPEC] Print-in-Place Hinge: ", L, " × ", 2 * W, " mm open, ", t, " mm leaves, ", n, " knuckles", CR > 0 ? str(", ", round(CR * 10) / 10, " mm corners") : "", " | Gap: ", g,
             " mm | After printing, flex it back and forth a few times to break it free. Too stiff or fused? Reprint 0.05 mm looser."));
    leaf_a_pip();
    leaf_b_pip();
} else {
    sep = 2 * R + 6;   // print the leaves apart so nothing can fuse
    note = (pin_style == "filament") ?
             str("Pin: a ", L + 2, " mm piece of ", filament_d, " mm filament (push through, trim, melt the ends with a lighter or soldering iron to lock it)")
         : (pin_style == "bolt") ?
             str("Pin: ", PIN_NAME, " bolt with ", L - bolt_tl, " mm unthreaded + ", bolt_tl, " mm threaded (", L, " mm total; the smooth part is the pivot) + ", PIN_NAME,
                 " nut pressed into the end pocket — set those two lengths in Fasteners (use ✏️ for exact values) or use a metal shoulder bolt")
           : str("Pin: Fasteners → Axle Pin + Retaining Clip, size ", PIN_NAME, ", grip length ", next_len(L), " mm (add a washer if there is extra length)");
    echo(str("[SPEC] Hinge (", pin_style, "): ", L, " × ", 2 * W, " mm open, ", t, " mm leaves, ", n, " knuckles, ", CR > 0 ? str(round(CR * 10) / 10, " mm corners, ") : "", round(2 * R * 10) / 10, " mm knuckle diameter | ", note,
             zc > t ? str(" | Closes with a ", round(2 * (zc - t) * 10) / 10, " mm gap between the leaves (room for the pin)") : ""));
    leaf_a_pinned();
    translate([0, sep, 0]) leaf_b_pinned();
}
