// Shared French cleat shapes (45°), used by 43_french_cleats.scad and 42_tool_holders.scad.
// Side view: y = distance from the wall, z = height above the rail's front top edge. t = cleat thickness.
// Bins and holders can't print with a hook on the back (its tip would start in mid-air), so they get dovetail
// ridges and slide down into separate hangers, which print front face down.
HFC_NECK = 12;                 // how far the hook stands above the rail
HFC_GAP = 1.5;                 // room left between the hook and the wall, so the bevels do the work
HFC_PLATE = 8;                 // hanger plate thickness
HFC_W = 36;                    // hanger width
HFC_H = 60;                    // hanger height
HFC_STOP = 4;                  // the ridge rests on this
HFC_RIDGE = [12, 18, 4];       // ridge: width at the root, width at the tip, depth

function hfc_rail_pts(t, h) = [[0, -h], [t, -h], [t, -1.5], [t - 1.5, -1.5], [0, -t]];
// the hook; it reaches [over] past the rail's face so it joins whatever carries it
function hfc_hook_pts(t, over = 0.01) = [[t + over, HFC_NECK], [t + over, 0], [t, 0], [HFC_GAP + 1.5, HFC_GAP + 1.5 - t], [HFC_GAP, HFC_GAP + 1.5 - t], [HFC_GAP, HFC_NECK]];

// a side outline, w wide, printed with the plane y = front on the bed; the top edge points to +y
module hfc_front_down(w, front) translate([-w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(w)
    multmatrix([[0, 1, 0, 0], [-1, 0, 0, front], [0, 0, 1, 0]]) children();

// one hanger, front face on the bed, z = 0 of the side view at y = 0
module hfc_hanger(t, fit = 0.2) difference() {
    hfc_front_down(HFC_W, t + HFC_PLATE) {
        polygon(hfc_hook_pts(t));
        translate([t, HFC_NECK - HFC_H]) square([HFC_PLATE, HFC_H]);
    }
    translate([0, HFC_NECK + 1, 0]) rotate([90, 0, 0]) linear_extrude(HFC_H - HFC_STOP + 1) {
        a = HFC_RIDGE[0] / 2 + fit; b = HFC_RIDGE[1] / 2 + fit; d = HFC_RIDGE[2] + 0.3;
        polygon([[-a, -0.01], [-b, d], [b, d], [a, -0.01]]);
        polygon([[-a - 0.5, -0.01], [-a, 0.5], [a, 0.5], [a + 0.5, -0.01]]);      // room for a squashed first layer
    }
}
// ridge on the back of an upright part whose back is the plane y = 0; it sticks out to +y
module hfc_ridge(h) {
    a = HFC_RIDGE[0] / 2; b = HFC_RIDGE[1] / 2; d = HFC_RIDGE[2];
    translate([0, 0, 0.6]) linear_extrude(h - 0.6) polygon([[-a, -0.5], [-a, 0], [-b, d], [b, d], [a, 0], [a, -0.5]]);
    linear_extrude(0.7) polygon([[-a + 0.4, -0.5], [-a + 0.4, 0], [-b + 0.5, d - 0.3], [b - 0.5, d - 0.3], [a - 0.4, 0], [a - 0.4, -0.5]]);
}
function hfc_ridge_h(h) = max(h, 30);
function hfc_ridge_x(w) = w < 90 ? [0] : [-w / 2 + 20, w / 2 - 20];
