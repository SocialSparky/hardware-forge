include <BOSL2/std.scad>

/* [1. Bearing Standard & Rolling Element] */
// Bearing Rolling Style [roller:Captive Crowned Rollers (High Load / Easy Print), ball:Flat-Bottom Balls in 45° V-Groove (Low Friction / No Cleanup), ball_support:Round Balls on Breakaway Ring (Pull Ring Out After Printing)]
bearing_type = "roller";

// Standard Bearing Size Preset [608:608 Skate Bearing (8×22×7 mm), 606:606 Bearing (6×17×6 mm), 625:625 Bearing (5×16×5 mm), 6000:6000 Bearing (10×26×8 mm), 6001:6001 Bearing (12×28×8 mm), 6002:6002 Bearing (15×32×9 mm), 6004:6004 Bearing (20×42×12 mm), custom:Custom Dimensions (Use Dropdowns Below)]
preset = "608";

/* [2. Custom Dimensions] */
// Custom Inner Bore (ID) [5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm] @show_if(preset=custom)
custom_id = 8;

// Custom Outer Diameter (OD) [18:18 mm, 22:22 mm, 26:26 mm, 30:30 mm, 35:35 mm, 40:40 mm, 50:50 mm] @show_if(preset=custom)
custom_od = 24;

// Custom Width / Thickness [6:6 mm, 7:7 mm, 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm] @show_if(preset=custom)
custom_width = 8;

/* [3. 3D Print Clearance] */
// Print-in-Place Air Gap [0.12:0.12 mm (Ultra Tuned Printer), 0.15:0.15 mm (Snug Fit), 0.18:0.18 mm (Recommended PLA/PETG), 0.22:0.22 mm (Free Spinning), 0.28:0.28 mm (Loose / 0.6mm Nozzle)]
clearance = 0.18;

/* [Hidden] */
$fn = 72;

dims = (preset == "608")  ? [8, 22, 7] :
       (preset == "606")  ? [6, 17, 6] :
       (preset == "625")  ? [5, 16, 5] :
       (preset == "6000") ? [10, 26, 8] :
       (preset == "6001") ? [12, 28, 8] :
       (preset == "6002") ? [15, 32, 9] :
       (preset == "6004") ? [20, 42, 12] :
                            [custom_id, custom_od, custom_width];

ID = dims[0];
OD = max(dims[1], ID + 3.0);
W  = dims[2];

pitch_r = (ID/2 + OD/2) / 2;
radial_span = (OD - ID) / 2;
elem_r = radial_span * 0.28;
// How far the races wrap around each ball/roller. The race lip holds (groove_depth - clearance) of it.
// FDM rounds off small lips, so aim for ~1 mm on balls (rollers a bit less, to keep their base on the bed wide).
groove_depth = elem_r * ((bearing_type == "roller") ? 0.50 : 0.60);

// As many balls/rollers as fit with a printable gap between neighbors. Printed bearings have no cage,
// so the elements bunch up; any spare room around the circle lets the races tilt into the empty
// stretch and open the groove on the other side, which is how elements fall out.
elem_gap  = 0.3;   // closest gap between neighboring elements (mm)
num_elems = max([for (n = [3 : 200]) if (2 * pitch_r * sin(180 / n) - 2 * elem_r >= elem_gap) n]);

// Every rolling element must start ON the build plate. If it starts in mid-air the slicer
// prints floating islands that sag, and the nozzle knocks them loose before the races close over them.
bed_z     = -W/2;               // build plate, in the centered coordinates used below
foot_ch   = 0.15;               // bottom chamfer on each roller: widens the first-layer gap against elephant's foot
ball_lift = elem_r * 0.85;      // "ball" style: ball center height above the bed (ball is flattened slightly where it meets the bed)
is_ball   = (bearing_type == "ball" || bearing_type == "ball_support");
// "ball" sits low on its flat; "ball_support" stays centered and fully round, held up by a breakaway ring
ball_z    = (bearing_type == "ball") ? bed_z + ball_lift : 0;

// Breakaway support ring ("ball_support" style): a thin ring standing in the gap between the races,
// touching the bottom of every ball through a single-line-wide peaked top edge. Pry it out from the bottom after printing.
ring_wall   = 0.9;              // ring body: two 0.45 mm lines, stiff enough to print cleanly
ring_neck_w = 0.45;             // top edge: one line wide, so each ball's contact point snaps off easily
ball_bottom = ball_z - elem_r;
ring_top    = ball_bottom - 0.1;                             // flat top of the neck, just below the balls
ring_peak   = ball_bottom + 0.2;                             // peaked ridge rising into each ball for the contact
ring_neck_h = min(0.6, (ring_top - bed_z) * 0.5);
// (The peak meets the ball at a steep angle. A flat top meeting the bottom of a sphere is almost
//  edge-on, which leaves paper-thin slivers that slicers report as non-manifold edges.)

// 2D Profile of the rolling element (extra_gap = 0) or of the raceway cut (extra_gap = clearance)
module track_cutout_2d(extra_gap) {
    r = elem_r + extra_gap;
    if (is_ball) {
        if (extra_gap > 0) {
            // Raceway cut for balls, drawn as ONE shape: the straight channel between the races above and
            // below, and a 45-degree diamond groove (faces tangent to the ball + air gap) in the middle.
            // It runs 1 mm past both faces. One shape means no two cut surfaces cross each other,
            // which is what leaves the paper-thin slivers slicers report as non-manifold edges.
            c  = elem_r - groove_depth + clearance;   // half-width of the channel between the races
            d  = r * sqrt(2);                         // diamond corner distance from the ball center
            k  = r + 0.2;                             // diamond tips flattened here (they hold nothing and thin the races)
            lo = max(ball_z - (d - c), bed_z - 0.9);
            hi = ball_z + (d - c);
            polygon([
                [-c, bed_z - 1], [-c, lo], [-k, ball_z - (d - k)], [-k, ball_z + (d - k)], [-c, hi], [-c, W/2 + 1],
                [ c, W/2 + 1],   [ c, hi], [ k, ball_z + (d - k)], [ k, ball_z - (d - k)], [ c, lo], [ c, bed_z - 1]
            ]);
        } else {
            translate([0, ball_z]) circle(r = r);
        }
    } else if (extra_gap > 0) {
        // Raceway cut for the roller, drawn as ONE shape: the straight channel between the races at the
        // top and bottom, and the V-groove (roller + air gap) in the middle. It runs 1 mm past both faces.
        // Cutting the channel and the groove as separate shapes made them cross at a very shallow angle,
        // which leaves paper-thin slivers that slicers report as non-manifold edges.
        e = r - groove_depth;
        polygon([
            [-e, bed_z - 1], [-e, bed_z + foot_ch], [-r, 0], [-e, W/2], [-e, W/2 + 1],
            [ e, W/2 + 1],   [ e, W/2],             [ r, 0], [ e, bed_z + foot_ch], [ e, bed_z - 1]
        ]);
    } else {
        // Double-conical crowned roller, full height so it stands on the bed (self-capturing in the V-groove)
        polygon([
            [-r + groove_depth + foot_ch, bed_z],
            [-r + groove_depth, bed_z + foot_ch],
            [-r, 0],
            [-r + groove_depth,  W/2],
            [ r - groove_depth,  W/2],
            [ r, 0],
            [ r - groove_depth, bed_z + foot_ch],
            [ r - groove_depth - foot_ch, bed_z]
        ]);
    }
}

up(W/2) {
    // Inner & Outer Races
    difference() {
        cylinder(d = OD, h = W, center = true, chamfer = 0.5);
        cylinder(d = ID, h = W + 1, center = true, chamfer = -0.5);

        // Cut the separation channel + captive raceway groove (one shape, see track_cutout_2d)
        rotate_extrude()
            translate([pitch_r, 0])
                track_cutout_2d(clearance);
    }

    // Place Rolling Elements Around Pitch Circle (trimmed flat at the bed)
    for (i = [0 : num_elems - 1]) {
        rotate([0, 0, i * (360 / num_elems)])
        translate([pitch_r, 0, 0])
            if (is_ball) {
                // Ball built with its poles facing sideways: the pole of a faceted sphere is a fan of
                // thin wedges, and having it at the bottom (where the ball meets the bed or the support
                // ring) produces paper-thin slivers in the mesh.
                intersection() {
                    translate([0, 0, ball_z]) rotate([180 / $fn, 0, 0]) rotate([0, 90, 0]) sphere(r = elem_r);  // half-facet turn: no sphere edge sits exactly at the bottom
                    translate([-elem_r, -elem_r, bed_z]) cube([elem_r * 2, elem_r * 2, W]);
                }
            } else {
                rotate_extrude()
                    intersection() {
                        track_cutout_2d(0);
                        translate([0, bed_z]) square([elem_r * 2, W]);
                    }
            }
    }

    // Breakaway support ring under the balls
    if (bearing_type == "ball_support") {
        rotate_extrude()
            polygon([
                [pitch_r - ring_wall/2,   bed_z],
                [pitch_r + ring_wall/2,   bed_z],
                [pitch_r + ring_wall/2,   ring_top - ring_neck_h],
                [pitch_r + ring_neck_w/2, ring_top - ring_neck_h],
                [pitch_r + ring_neck_w/2, ring_top],
                [pitch_r,                 ring_peak],
                [pitch_r - ring_neck_w/2, ring_top],
                [pitch_r - ring_neck_w/2, ring_top - ring_neck_h],
                [pitch_r - ring_wall/2,   ring_top - ring_neck_h]
            ]);
    }
}
