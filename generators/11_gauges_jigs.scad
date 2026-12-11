// @title Gauges, Jigs & Calibration
// @group Labels, Gauges & Jigs
include <BOSL2/std.scad>
include <BOSL2/screws.scad>

/* [1. Shop Gauge or Jig Type] */
// Select Calibration Gauge or Drilling Jig [fit_calibration:Printer Calibration Test Print (For Printer Profiles — Recommended), tolerance_test:Quick Slop Gauge (0.08–0.25 mm Hex & Round Pegs), bolt_gauge:Metric & SAE Bolt Diameter + Hex Nut Gauge Card, v_drill_jig:Center-Drilling V-Block Jig (For Drilling Dead-Center Through Round Pipe/Rod)]
gauge_type = "fit_calibration";

// Your Label on the Calibration Test Print — e.g. Printer + Filament (Optional, Up to ~22 Characters) @show_if(gauge_type=fit_calibration)
cal_label = "";

/* [2. V-Block Drill Jig Options] */
// Drill Bushings / Guide Hole Diameter [3.0:3.0 mm (M3 / 1/8"), 4.0:4.0 mm (M4 / 5/32"), 5.0:5.0 mm (M5 / 3/16"), 6.35:6.35 mm (1/4" / M6), 8.0:8.0 mm (M8 / 5/16"), 10.0:10.0 mm (M10 / 3/8")] @show_if(gauge_type=v_drill_jig)
drill_hole_d = 5.0;

// V-Block Width (Max Round Stock Diameter) [25:25 mm (Up to 1" Stock), 40:40 mm (Up to 1.5" Stock), 60:60 mm (Up to 2.25" Stock)] @show_if(gauge_type=v_drill_jig)
v_block_size = 40;

/* [Hidden] */
$fn = 64;

// Printer calibration test print: per-side gaps between the 10 mm peg and each hole.
// Keep this list in sync with FIT_STEPS in app/static/js/box_designer.js.
FIT_STEPS = [0.00, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30, 0.40, 0.50];
FIT_LABELS = ["0.00", "0.05", "0.10", "0.15", "0.20", "0.25", "0.30", "0.40", "0.50"];
FIT_PEG_D = 10;

guide_msg = (gauge_type == "fit_calibration")
    ? "Calibration test print: print the plate and peg, try the peg in each hole, then click 📏 Calibrate Printer (top left) and pick the snug and free holes. Labels are the gap per side in mm"
    : (gauge_type == "tolerance_test")
    ? "Fit Guide: Tight Push = Press/Nut Traps | Smooth Slide = Threads/Tools/Gears | Zero Drag = Bearings/Drawers"
    : (gauge_type == "bolt_gauge")
    ? "Sizer Guide: Push unknown bolts through top holes & test nuts in bottom hex pockets (M3 to M10)"
    : str("Drill Guide: Place on top of round pipe/rod & drill through center ", drill_hole_d, "mm guide bore");

echo(str("[SPEC] ", gauge_type, "  |  ", guide_msg));

if (gauge_type == "fit_calibration") {
    n     = len(FIT_STEPS);
    pitch = 15;
    pl_l  = n * pitch + 6;
    pl_w  = 36;
    pl_h  = 6;
    ch    = 0.5;                              // chamfer on both hole edges (removes elephant foot)
    difference() {
        cuboid([pl_l, pl_w, pl_h], rounding = 3, edges = "Z", anchor = BOTTOM);
        for (i = [0 : n - 1]) {
            hx = -pl_l / 2 + 3 + pitch / 2 + i * pitch;
            hd = FIT_PEG_D + 2 * FIT_STEPS[i];
            translate([hx, 0, 0]) {
                translate([0, 0, -0.1]) cylinder(d = hd, h = pl_h + 0.2, $fn = 96);
                translate([0, 0, -0.1]) cylinder(d1 = hd + 2 * ch + 0.2, d2 = hd, h = ch + 0.1, $fn = 96);
                translate([0, 0, pl_h - ch]) cylinder(d1 = hd, d2 = hd + 2 * ch + 0.2, h = ch + 0.1, $fn = 96);
            }
            translate([hx, -12.5, pl_h - 0.6])
                linear_extrude(height = 1)
                    text(text = FIT_LABELS[i],
                         size = 3.2, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }
        // Brand line (left) and your label (right) along the back edge, so the plate explains itself later
        translate([0, 0, pl_h - 0.6]) linear_extrude(height = 1) {
            translate([-pl_l / 2 + 5, 12.6]) text("HARDWARE FORGE FIT TEST (mm/side)", size = 2.8, font = "Liberation Sans:style=Bold", halign = "left", valign = "center");
            // Your label fills the space to the right, shrunk sideways if it's long
            lbl_room = pl_l / 2 - 5 - (-pl_l / 2 + 5 + 76 + 9);
            lbl_w    = len(cal_label) * 3.2 * 0.66;
            if (cal_label != "")
                translate([pl_l / 2 - 5, 12.6]) scale([min(1, lbl_room / max(1, lbl_w)), 1])
                    text(cal_label, size = 3.2, font = "Liberation Sans:style=Bold", halign = "right", valign = "center");
        }
    }
    // Test peg: prints head-down with the 10 mm shaft standing up, so it's round like a printed hole
    translate([0, -pl_w / 2 - 12, 0]) {
        cylinder(d = 15, h = 3, $fn = 96);
        translate([0, 0, 3]) cylinder(d = FIT_PEG_D, h = 9.5, $fn = 96);
        difference() {
            translate([0, 0, 12.5]) cylinder(d1 = FIT_PEG_D, d2 = FIT_PEG_D - 1.2, h = 0.6, $fn = 96);
            translate([0, 0, 12.7]) linear_extrude(height = 1) text("HF", size = 3.6, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }
    }

} else if (gauge_type == "tolerance_test") {
    slops = [0.08, 0.12, 0.16, 0.20, 0.25];
    labels = [".08", ".12", ".16", ".20", ".25"];
    block_l = 95;
    block_w = 34;
    block_h = 8;

    difference() {
        cuboid([block_l, block_w, block_h], rounding = 3, edges = "Z", anchor = BOTTOM);
        for (i = [0 : 4]) {
            sx = -36 + i * 18;
            s_val = slops[i];
            translate([sx, 7, -0.1])
                linear_extrude(height = block_h + 1)
                    hexagon(id = 8.0 + s_val * 2);
            translate([sx, -6, -0.1])
                cylinder(d = 8.0 + s_val * 2, h = block_h + 1, anchor = BOTTOM);
            translate([sx, -14, block_h - 0.8])
                linear_extrude(height = 1.2)
                    text(text = labels[i], size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }
    }

    translate([0, 28, 0]) {
        cuboid([32, 12, 5], rounding = 2, edges = "Z", anchor = BOTTOM);
        translate([-8, 0, 5]) linear_extrude(height = 12) hexagon(id = 8.0);
        translate([ 8, 0, 5]) cyl(d = 8.0, h = 12, chamfer2 = 0.5, anchor = BOTTOM);
    }

} else if (gauge_type == "bolt_gauge") {
    sizes = [3.2, 4.2, 5.2, 6.2, 8.2, 10.2];
    hexes = [5.6, 7.1, 8.1, 10.1, 13.1, 16.1];
    names = ["M3", "M4", "M5", "M6", "M8", "M10"];
    xs    = [-45, -29, -13, 4, 23, 44];

    difference() {
        cuboid([116, 44, 5], rounding = 4, edges = "Z", anchor = BOTTOM);
        for (i = [0 : 5]) {
            translate([xs[i], 10, -0.1])
                cylinder(d = sizes[i], h = 6, anchor = BOTTOM);
            translate([xs[i], -6, 1.5])
                linear_extrude(height = 5)
                    hexagon(id = hexes[i]);
            translate([xs[i], -18, 4.0])
                linear_extrude(height = 1.5)
                    text(text = names[i], size = 4.2, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }
    }

} else if (gauge_type == "v_drill_jig") {
    vw = max(25, v_block_size);
    vl = vw * 1.35;
    vh = vw * 0.72;

    difference() {
        cuboid([vl, vw, vh], rounding = 2, edges = "Z", anchor = BOTTOM);
        translate([0, 0, vh])
            rotate([45, 0, 0])
                cuboid([vl + 4, vw * 0.72, vw * 0.72]);
        translate([0, 0, -0.1])
            cylinder(d = drill_hole_d, h = vh + 2, anchor = BOTTOM);
    }
}
