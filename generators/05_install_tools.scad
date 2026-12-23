// @title Install Tools (Drivers & Wrenches)
// @group Fasteners & Shop Hardware
include <BOSL2/std.scad>
include <BOSL2/screws.scad>

/* [1. Tool Type & Measurement System] */
// Tool [master_screwdriver:Master 1/4" Bit-Holding Screwdriver Handle, master_thandle:Master 1/4" Bit-Holding T-Handle Driver, hex_bit:1/4" Hex Insert Bit (Allen / Phillips / Flat), screwdriver_direct:One-Piece Fluted Screwdriver (Allen / Phillips / Flat), t_driver:One-Piece Ergonomic T-Handle Driver, l_key:Classic 90° L-Key (Metric Tactile Sizing Notches!), wrench_combo:Combination Open + 12-Pt Box Wrench, wrench_adjustable:Adjustable Spanner Wrench (Sliding Jaw + Lock Nut), nut_driver:Knurled Finger Nut Driver Socket, bit_socket:1/4" Hex-Shank Nut Driver Socket Bit]
tool_category = "wrench_combo";

// Measurement System [metric:Metric (mm), imperial:Imperial / SAE (Inches)] @show_if(tool_category=hex_bit|screwdriver_direct|t_driver|l_key|wrench_combo|nut_driver|bit_socket)
unit_system = "metric";

// Size Marking on the Tool [engraved:Engraved Text / Metric L-Key Notches (On), embossed:Embossed Raised Text / Metric L-Key Notches, none:Unmarked / Smooth (Off)]
label_mode = "engraved";

// Your Own Marking (Empty = the Size, e.g. 10mm or PH2) @show_if(tool_category=!l_key, label_mode=!none)
custom_label_text = "";

/* [2. Driver Tip Profile & Size (For Bits, Screwdrivers, T-Handles & L-Keys)] */
// Tip Type [hex:Allen / Hex Key Tip, phillips:Phillips 4-Wing Cross Tip, slot:Flat Slotted Blade Tip] @show_if(tool_category=hex_bit|screwdriver_direct|t_driver|l_key)
tip_type = "hex";

// Allen Key Size — Metric [1.3:1.3 mm (M2 Button), 1.5:1.5 mm (M2 Socket), 2.0:2.0 mm (M2.5 Socket / M3 Button), 2.5:2.5 mm (M3 Socket / M4 Button), 3.0:3.0 mm (M4 Socket / M5 Button), 4.0:4.0 mm (M5 Socket / M6 Button), 5.0:5.0 mm (M6 Socket / M8 Button), 6.0:6.0 mm (M8 Socket), 8.0:8.0 mm (M10 Socket), 10.0:10.0 mm (M12 Socket), 12.0:12.0 mm (M14 Socket)] @show_if(tool_category=hex_bit|screwdriver_direct|t_driver|l_key, tip_type=hex, unit_system=metric)
metric_allen_tip = 5.0;

// Allen Key Size — Inch [1.5875:1/16" (1.59 mm), 1.9844:5/64" (1.98 mm), 2.38125:3/32" (2.38 mm - #4 Socket), 2.7781:7/64" (2.78 mm - #6 Socket), 3.175:1/8" (3.18 mm), 3.5719:9/64" (3.57 mm - #8 Socket), 3.96875:5/32" (3.97 mm - #10 Socket), 4.7625:3/16" (4.76 mm - 1/4" Socket), 5.55625:7/32" (5.56 mm), 6.35:1/4" (6.35 mm - 5/16" Socket), 7.9375:5/16" (7.94 mm - 3/8" Socket), 9.525:3/8" (9.53 mm - 1/2" Socket)] @show_if(tool_category=hex_bit|screwdriver_direct|t_driver|l_key, tip_type=hex, unit_system=imperial)
imperial_allen_tip = 4.7625;

// Phillips Tip Size [PH0:PH0 (Micro - M2), PH1:PH1 (Small - M2.5/M3/#4), PH2:PH2 (Standard - M4/M5/#6-#10), PH3:PH3 (Large - M6/M8/1/4"/5/16"), PH4:PH4 (Heavy - M10+/3/8"+)] @show_if(tool_category=hex_bit|screwdriver_direct|t_driver|l_key, tip_type=phillips)
phillips_tip_code = "PH2";

// Flat Blade Thickness (mm) [0.8:0.8 mm Fine Blade, 1.0:1.0 mm Blade, 1.2:1.2 mm Standard Blade, 1.6:1.6 mm Medium Blade, 2.0:2.0 mm Wide Blade, 2.5:2.5 mm Heavy Blade] @show_if(tool_category=hex_bit|screwdriver_direct|t_driver|l_key, tip_type=slot)
slot_blade_thick = 1.2;

// Flat Blade Width (mm) [3.0:3.0 mm Wide, 4.0:4.0 mm Wide, 5.0:5.0 mm Wide, 6.0:6.0 mm Wide, 8.0:8.0 mm Wide, 10.0:10.0 mm Wide] @show_if(tool_category=hex_bit|screwdriver_direct|t_driver|l_key, tip_type=slot)
slot_blade_span = 5.0;

/* [3. Handle & Shaft Dimensions] */
// Handle Size [compact:Compact / Precision (75 mm Handle), standard:Standard Workshop (95 mm Handle), heavy:Heavy High-Torque (115 mm Handle)] @show_if(tool_category=master_screwdriver|master_thandle|screwdriver_direct|t_driver)
handle_size = "standard";

// Shaft / Tip Length (mm) [12:12 mm (Stubby Bit), 20:20 mm (Standard Bit), 35:35 mm (Extended Bit / Short Blade), 55:55 mm (Standard Screwdriver Blade), 80:80 mm (Long Reach Blade)] @show_if(tool_category=hex_bit|screwdriver_direct|t_driver|l_key)
shaft_len = 20;

/* [4. Wrench & Nut Socket Sizing] */
// Nut or Bolt Head Size — Across the Flats, Metric [4.0:4.0 mm (M2 Hex), 5.0:5.0 mm (M2.5 Hex), 5.5:5.5 mm (M3 Hex), 7.0:7.0 mm (M4 Hex), 8.0:8.0 mm (M5 Hex), 10.0:10.0 mm (M6 Hex), 13.0:13.0 mm (M8 Hex), 15.0:15.0 mm (M10 Alt), 16.0:16.0 mm (M10 ISO), 17.0:17.0 mm (M10 DIN), 18.0:18.0 mm (M12 ISO), 19.0:19.0 mm (M12 DIN), 21.0:21.0 mm (M14 Hex), 24.0:24.0 mm (M16 Hex), 30.0:30.0 mm (M20 Hex)] @show_if(tool_category=wrench_combo|nut_driver|bit_socket, unit_system=metric)
metric_wrench_af = 10.0;

// Nut or Bolt Head Size — Across the Flats, Inch [6.35:1/4" (6.35 mm - #4 Hex), 7.9375:5/16" (7.94 mm - #6 Hex), 8.73125:11/32" (8.73 mm - #8 Hex), 9.525:3/8" (9.53 mm - #10 Hex), 11.1125:7/16" (11.11 mm - 1/4" Hex), 12.7:1/2" (12.70 mm - 5/16" Hex), 14.2875:9/16" (14.29 mm - 3/8" Hex), 15.875:5/8" (15.88 mm - 7/16" Hex), 19.05:3/4" (19.05 mm - 1/2" Hex), 23.8125:15/16" (23.81 mm - 5/8" Hex), 28.575:1-1/8" (28.58 mm - 3/4" Hex)] @show_if(tool_category=wrench_combo|nut_driver|bit_socket, unit_system=imperial)
imperial_wrench_af = 11.1125;

// Adjustable Wrench Size [compact:Compact (0–18 mm / 0–3/4" Jaw Capacity), standard:Standard (0–28 mm / 0–1-1/8" Jaw Capacity), heavy:Heavy Duty (0–40 mm / 0–1-1/2" Jaw Capacity)] @show_if(tool_category=wrench_adjustable)
adj_size_class = "standard";

/* [5. 3D Print Clearance] */
// Fit on the Screw or Nut (mm Clearance) [0.08:Tight Fit (0.08 mm), 0.12:Fine Fit (0.12 mm), 0.16:Standard PLA/PETG Fit (0.16 mm), 0.22:Loose / Easy Fit (0.22 mm)] @fit(free)
printer_slop = 0.16;

/* [Hidden] */
$fn = 64;
$slop = printer_slop;

target_af  = (unit_system == "metric") ? metric_wrench_af : imperial_wrench_af;
jaw_af     = target_af + (printer_slop * 2.0);
hex_tip_sz = (unit_system == "metric") ? metric_allen_tip : imperial_allen_tip;

function mm_to_sae_label(val) =
    (abs(val - 1.5875) < 0.03) ? "1/16\"" :
    (abs(val - 1.9844) < 0.03) ? "5/64\"" :
    (abs(val - 2.38125)< 0.03) ? "3/32\"" :
    (abs(val - 2.7781) < 0.03) ? "7/64\"" :
    (abs(val - 3.175)  < 0.03) ? "1/8\""  :
    (abs(val - 3.5719) < 0.03) ? "9/64\"" :
    (abs(val - 3.96875)< 0.03) ? "5/32\"" :
    (abs(val - 4.7625) < 0.03) ? "3/16\"" :
    (abs(val - 5.55625)< 0.03) ? "7/32\"" :
    (abs(val - 6.35)   < 0.03) ? "1/4\""  :
    (abs(val - 7.9375) < 0.03) ? "5/16\"" :
    (abs(val - 8.73125)< 0.03) ? "11/32\"":
    (abs(val - 9.525)  < 0.03) ? "3/8\""  :
    (abs(val - 11.1125)< 0.03) ? "7/16\"" :
    (abs(val - 12.7)   < 0.03) ? "1/2\""  :
    (abs(val - 14.2875)< 0.03) ? "9/16\"" :
    (abs(val - 15.875) < 0.03) ? "5/8\""  :
    (abs(val - 19.05)  < 0.03) ? "3/4\""  :
    (abs(val - 23.8125)< 0.03) ? "15/16\"":
    (abs(val - 28.575) < 0.03) ? "1-1/8\"":
    str(round((val / 25.4) * 1000) / 1000, "\"");

auto_wrench_str = (unit_system == "metric") ? str(round(target_af * 10) / 10, "mm") : mm_to_sae_label(target_af);
auto_hex_str    = (unit_system == "metric") ? str(round(hex_tip_sz * 10) / 10, "mm") : mm_to_sae_label(hex_tip_sz);
auto_tip_str    = (tip_type == "phillips") ? phillips_tip_code :
                  (tip_type == "slot")     ? str("SL", round(slot_blade_span*10)/10) : auto_hex_str;

resolved_label = (len(str_strip(custom_label_text, " ")) > 0) ? custom_label_text :
                 (tool_category == "master_screwdriver" || tool_category == "master_thandle") ? "1/4\" BIT" :
                 (tool_category == "wrench_combo" || tool_category == "nut_driver" || tool_category == "bit_socket") ? auto_wrench_str :
                 (tool_category == "wrench_adjustable") ? ((adj_size_class == "compact") ? "ADJ 18mm" : (adj_size_class == "heavy") ? "ADJ 40mm" : "ADJ 28mm") :
                 auto_tip_str;

echo(str("[SPEC] Tool: ", tool_category, "  |  Size: \"", resolved_label, "\"  |  Clearance: ±", printer_slop, " mm"));

module driver_tip_2d() {
    if (tip_type == "slot") {
        square([slot_blade_span - printer_slop, max(0.5, slot_blade_thick - printer_slop * 0.6)], center = true);
    } else if (tip_type == "phillips") {
        span = ((phillips_tip_code == "PH0") ? 2.0 :
                (phillips_tip_code == "PH1") ? 3.0 :
                (phillips_tip_code == "PH2") ? 4.6 :
                (phillips_tip_code == "PH3") ? 6.2 : 7.8) - (printer_slop * 0.8);
        arm_w = max(0.6, span * 0.23 - printer_slop * 0.5);
        union() {
            square([span, arm_w], center = true);
            square([arm_w, span], center = true);
            rotate([0, 0, 45]) square([arm_w * 1.35, arm_w * 1.35], center = true);
        }
    } else {
        // Default to Allen / Hex Tip
        hexagon(id = max(1.0, hex_tip_sz - printer_slop * 0.85));
    }
}

module driver_shaft_3d(len) {
    if (tip_type == "phillips") {
        span = ((phillips_tip_code == "PH0") ? 2.0 :
                (phillips_tip_code == "PH1") ? 3.0 :
                (phillips_tip_code == "PH2") ? 4.6 :
                (phillips_tip_code == "PH3") ? 6.2 : 7.8) - (printer_slop * 0.8);
        arm_w = max(0.6, span * 0.23 - printer_slop * 0.5);
        taper_h = min(len * 0.45, span * 1.3);
        stem_h = max(1, len - taper_h);

        cylinder(d = span, h = stem_h, anchor = BOTTOM);
        up(stem_h) {
            hull() {
                linear_extrude(height = 0.1) square([span, arm_w], center = true);
                up(taper_h) linear_extrude(height = 0.1) square([span * 0.30, arm_w * 0.55], center = true);
            }
            hull() {
                linear_extrude(height = 0.1) square([arm_w, span], center = true);
                up(taper_h) linear_extrude(height = 0.1) square([arm_w * 0.55, span * 0.30], center = true);
            }
            rotate([0, 0, 45])
            hull() {
                linear_extrude(height = 0.1) square([arm_w * 1.4, arm_w * 1.4], center = true);
                up(taper_h * 0.88) linear_extrude(height = 0.1) square([arm_w * 0.5, arm_w * 0.5], center = true);
            }
        }
    } else if (tip_type == "slot") {
        w = slot_blade_span - printer_slop;
        t = max(0.6, slot_blade_thick - printer_slop * 0.6);
        wedge_h = min(len * 0.5, w * 1.5);
        stem_h = max(1, len - wedge_h);
        cylinder(d = w, h = stem_h, anchor = BOTTOM);
        up(stem_h)
        hull() {
            linear_extrude(height = 0.1) circle(d = w);
            up(wedge_h) linear_extrude(height = 0.1) square([w, t], center = true);
        }
    } else {
        linear_extrude(height = len)
            driver_tip_2d();
    }
}

module stamp_text_3d(txt_str, font_sz, depth = 1.0) {
    linear_extrude(height = depth, center = true)
        text(text = txt_str, size = font_sz, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

module fluted_screwdriver_handle(h_scale = 1.0, hex_socket_top = false, lbl = "") {
    h_len = 92 * h_scale;
    h_od  = 28 * h_scale;
    neck_od = 16 * h_scale;
    ferrule_od = 18 * h_scale;

    difference() {
        union() {
            // Handle body as ONE revolved outline (base taper, grip, neck taper, ferrule with a 1 mm top
            // chamfer). Four stacked cylinders left hair-width gaps at their joins from rounding, so the
            // handle came apart into separate pieces.
            rotate_extrude($fn = 96)
                polygon([[0, 0], [h_od * 0.36, 0], [h_od / 2, h_len * 0.15], [h_od / 2, h_len * 0.63],
                         [neck_od / 2, h_len * 0.83], [ferrule_od / 2, h_len - 1.0], [ferrule_od / 2 - 1.0, h_len], [0, h_len]]);

            if (label_mode == "embossed" && len(lbl) > 0) {
                translate([0, -h_od/2 + 0.3, h_len * 0.39])
                    rotate([90, -90, 0])
                        stamp_text_3d(lbl, font_sz = 5.5 * h_scale, depth = 1.4);
            }
        }

        for (a = [30, 90, 150, 210, 330]) {
            rotate([0, 0, a])
            translate([h_od * 0.58, 0, h_len * 0.39])
                cyl(d = h_od * 0.42, h = h_len * 0.46, chamfer = 2.0);
        }
        translate([0, -h_od * 0.63, h_len * 0.39])
            cuboid([h_od * 0.55, h_od * 0.35, h_len * 0.46], chamfer = 1.5);

        if (label_mode == "engraved" && len(lbl) > 0) {
            translate([0, -h_od * 0.455, h_len * 0.39])
                rotate([90, -90, 0])
                    stamp_text_3d(lbl, font_sz = 5.5 * h_scale, depth = 1.6);
        }

        if (hex_socket_top) {
            sock_af = 6.35 + (printer_slop * 1.5);
            sock_depth = 20;
            up(h_len - sock_depth)
                linear_extrude(height = sock_depth + 1)
                    hexagon(id = sock_af);
        }
    }

    if (hex_socket_top) {
        sock_af = 6.35 + (printer_slop * 1.5);
        // Grip ribs on three of the socket's flat sides. (They were aimed at its corners, where the wall is
        // further out, so they floated loose in the socket.)
        for (a = [30 : 120 : 270]) {
            rotate([0, 0, a])
            translate([sock_af/2 - 0.12, 0, h_len - 10])
                cylinder(d = 0.6, h = 14, center = true, $fn = 16);
        }
    }
}

module ergonomic_thandle(h_scale = 1.0, hex_socket_top = false, lbl = "") {
    handle_w = 72 * h_scale;
    handle_d = 16 * h_scale;
    handle_h = 14 * h_scale;
    col_od   = 17 * h_scale;
    col_h    = 26 * h_scale;

    difference() {
        union() {
            cuboid([handle_w, handle_d, handle_h], rounding = 4 * h_scale, edges = "Z", anchor = BOTTOM);
            cyl(d = col_od, h = handle_h + col_h, chamfer2 = 1.2, anchor = BOTTOM);

            if (label_mode == "embossed" && len(lbl) > 0) {
                for (side = [-1, 1])
                    translate([side * handle_w * 0.25, -handle_d/2, handle_h/2])
                        rotate([90, 0, 0])
                            stamp_text_3d(lbl, font_sz = 5.2 * h_scale, depth = 1.4);
            }
        }
        if (label_mode == "engraved" && len(lbl) > 0) {
            for (side = [-1, 1])
                translate([side * handle_w * 0.25, -handle_d/2, handle_h/2])
                    rotate([90, 0, 0])
                        stamp_text_3d(lbl, font_sz = 5.2 * h_scale, depth = 1.6);
        }
        if (hex_socket_top) {
            sock_af = 6.35 + (printer_slop * 1.5);
            sock_depth = 20;
            up(handle_h + col_h - sock_depth)
                linear_extrude(height = sock_depth + 1)
                    hexagon(id = sock_af);
        }
    }
    if (hex_socket_top) {
        sock_af = 6.35 + (printer_slop * 1.5);
        for (a = [30 : 120 : 270]) {   // on the socket's flat sides, not its corners (where they floated loose)
            rotate([0, 0, a])
            translate([sock_af/2 - 0.12, 0, handle_h + col_h - 10])
                cylinder(d = 0.6, h = 14, center = true, $fn = 16);
        }
    }
}

h_mult = (handle_size == "compact") ? 0.78 : (handle_size == "heavy") ? 1.22 : 1.0;

if (tool_category == "master_screwdriver") {
    fluted_screwdriver_handle(h_mult, hex_socket_top = true, lbl = resolved_label);
} else if (tool_category == "master_thandle") {
    ergonomic_thandle(h_mult, hex_socket_top = true, lbl = resolved_label);
} else if (tool_category == "hex_bit") {
    shank_af = 6.35 - (printer_slop * 0.5);
    difference() {
        union() {
            linear_extrude(height = 20)
                hexagon(id = shank_af);
            // grip collar, widening at 45° from the shank so it prints without supports
            hull() {
                up(13) linear_extrude(height = 0.1) hexagon(id = shank_af - 0.1);
                up(15.7) cuboid([11.5, 8.2, 4.3], rounding = 1.5, edges = "Z", anchor = BOTTOM);
            }
            if (label_mode == "embossed") {
                translate([0, -4.1, 17.4])
                    rotate([90, 0, 0])
                        stamp_text_3d(resolved_label, font_sz = 3.6, depth = 1.2);
            }
        }
        if (label_mode == "engraved") {
            translate([0, -4.1, 17.4])
                rotate([90, 0, 0])
                    stamp_text_3d(resolved_label, font_sz = 3.6, depth = 1.4);
        }
    }
    up(20)
        driver_shaft_3d(shaft_len);

} else if (tool_category == "screwdriver_direct") {
    h_len = 92 * h_mult;
    fluted_screwdriver_handle(h_mult, hex_socket_top = false, lbl = resolved_label);
    up(h_len)
        driver_shaft_3d(shaft_len);

} else if (tool_category == "t_driver") {
    top_z = (14 + 26) * h_mult;
    ergonomic_thandle(h_mult, hex_socket_top = false, lbl = resolved_label);
    up(top_z)
        driver_shaft_3d(shaft_len);

} else if (tool_category == "l_key") {
    // =========================================================================
    // FLAG-FREE 90° L-KEY WITH TACTILE METRIC V-NOTCHES (OPTION B)
    // =========================================================================
    // 1. Flat-bottomed hex orientation (`Z = 0` to `Z = k_af`) so the entire L-key
    //    prints with 100% bed contact and zero overhangs!
    // 2. For Metric Hex sizes (when label_mode != "none"), carves tactile 45°
    //    V-notches along the outer edge of the long arm:
    //      - 1 full V-notch per whole millimeter (e.g. 5mm = 5 notches)
    //      - +1 smaller half-notch for .5mm sizes (e.g. 2.5mm = 2 full + 1 small)
    //    Imperial/SAE keys remain clean and unmarked!
    k_af    = max(1.2, hex_tip_sz - printer_slop * 0.85);
    k_rad   = (k_af / cos(30)) / 2;
    long_l  = max(48, max(shaft_len * 2.0, hex_tip_sz * 9.5));
    short_l = max(18, max(shaft_len * 0.85, hex_tip_sz * 3.6));

    whole_mm = floor(hex_tip_sz + 0.01);
    rem_mm   = abs(hex_tip_sz - whole_mm);
    is_metric_whole = (unit_system == "metric") && (rem_mm < 0.05) && (whole_mm >= 2);
    is_metric_half  = (unit_system == "metric") && (abs(rem_mm - 0.5) < 0.05) && (whole_mm >= 1);

    if (tip_type == "hex") {
        translate([0, 0, k_af / 2])
        difference() {
            union() {
                // Long Hex Arm along +X (with flat face resting on Z=0 build plate!)
                rotate([0, 90, 0])
                    rotate([0, 0, 30])
                        cylinder(r = k_rad, h = long_l, $fn = 6);

                // Clean 90° Corner Elbow at X=0, Y=0
                hull() {
                    rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(r = k_rad, h = 1.0, $fn = 6);
                    rotate([90, 0, 0]) rotate([0, 0, 30]) cylinder(r = k_rad, h = 1.0, $fn = 6);
                }

                // Short Hex Arm along -Y
                rotate([90, 0, 0])
                    rotate([0, 0, 30])
                        cylinder(r = k_rad, h = short_l, $fn = 6);
            }

            // Option B: Tactile Metric Sizing V-Notches along the +Y spine of the long arm
            if (label_mode != "none" && (is_metric_whole || is_metric_half)) {
                notch_depth = min(1.0, max(0.45, k_af * 0.22));
                pitch_x     = max(2.2, min(3.2, k_af * 0.55));
                start_x     = long_l - 6.0;

                for (n = [0 : whole_mm - 1]) {
                    nx = start_x - (n * pitch_x);
                    if (nx > k_af * 2.2) {
                        translate([nx, k_rad, 0])
                            rotate([0, 0, 45])
                                cube([notch_depth * 1.45, notch_depth * 1.45, k_af + 2], center = true);
                    }
                }
                if (is_metric_half) {
                    hx = start_x - (whole_mm * pitch_x) - (pitch_x * 0.85);
                    if (hx > k_af * 2.2) {
                        translate([hx, k_rad, 0])
                            rotate([0, 0, 45])
                                cube([notch_depth * 0.9, notch_depth * 0.9, k_af + 2], center = true);
                    }
                }
            }
        }
    } else {
        // Phillips or Slotted L-Key (Flag-free!)
        tip_r = (tip_type == "slot") ? (slot_blade_span / 2) : 3.0;
        up(tip_r) {
            rotate([0, 90, 0]) driver_shaft_3d(long_l);
            rotate([90, 0, 0]) driver_shaft_3d(short_l);
            sphere(r = tip_r * 0.85, $fn = 24);
        }
    }

} else if (tool_category == "wrench_combo") {
    w_thick = max(5, min(10, target_af * 0.65));
    head_od = jaw_af * 1.75;
    handle_l = max(65, target_af * 6.5);
    handle_w = max(9.5, jaw_af * 0.88);
    txt_sz = min(handle_w * 0.62, handle_l * 0.14);

    difference() {
        union() {
            linear_extrude(height = w_thick) {
                difference() {
                    union() {
                        translate([-handle_l/2, 0]) circle(d = head_od);
                        translate([ handle_l/2, 0]) circle(d = head_od * 1.08);
                        square([handle_l, handle_w], center = true);
                    }
                    translate([-handle_l/2, 0]) {
                        hexagon(id = jaw_af);
                        rotate([0, 0, 30]) hexagon(id = jaw_af);
                    }
                    translate([handle_l/2, 0])
                        rotate([0, 0, 15]) {
                            hexagon(id = jaw_af);
                            translate([jaw_af * 0.6, 0])
                                square([head_od, jaw_af], center = true);
                        }
                }
            }
            if (label_mode == "embossed") {
                translate([0, 0, w_thick])
                    stamp_text_3d(resolved_label, font_sz = txt_sz, depth = 1.4);
            }
        }
        if (label_mode == "engraved") {
            translate([0, 0, w_thick])
                stamp_text_3d(resolved_label, font_sz = txt_sz, depth = 1.6);
        }
    }

} else if (tool_category == "wrench_adjustable") {
    scale_f = (adj_size_class == "compact") ? 0.75 : (adj_size_class == "heavy") ? 1.35 : 1.0;
    bar_l = 115 * scale_f;
    bar_w = 16 * scale_f;
    bar_h = 8 * scale_f;
    jaw_depth = 26 * scale_f;
    jaw_thick = 10 * scale_f;

    translate([0, -20 * scale_f, 0]) {
        difference() {
            union() {
                cuboid([bar_l, bar_w, bar_h], rounding = 2, edges = "Z", anchor = BOTTOM);
                translate([-bar_l/2 + jaw_thick/2, bar_w/2 + jaw_depth/2 - 1, 0])
                    cuboid([jaw_thick, jaw_depth + 2, bar_h], rounding = 2, edges = "Z", anchor = BOTTOM);
                if (label_mode == "embossed") {
                    translate([bar_l * 0.22, 0, bar_h])
                        stamp_text_3d(resolved_label, font_sz = 4.5 * scale_f, depth = 1.2);
                }
            }
            translate([-bar_l * 0.08, 0, -0.1])
                cuboid([bar_l * 0.48, 6.4, bar_h + 1], rounding = 3, edges = "Z", anchor = BOTTOM);
            translate([bar_l/2 - 8 * scale_f, 0, -0.1])
                cylinder(d = 6 * scale_f, h = bar_h + 1, anchor = BOTTOM);
            if (label_mode == "engraved") {
                translate([bar_l * 0.22, 0, bar_h])
                    stamp_text_3d(resolved_label, font_sz = 4.5 * scale_f, depth = 1.4);
            }
        }
    }

    translate([-15 * scale_f, 22 * scale_f, 0]) {
        cuboid([jaw_thick * 1.15, jaw_depth + bar_w + 6, bar_h], rounding = 2, edges = "Z", anchor = BOTTOM);
        translate([0, -jaw_depth/2, bar_h])
            screw(spec = "M6", head = "none", length = bar_h + 8, bevel = true, anchor = BOTTOM, orient = UP);
    }

    translate([25 * scale_f, 22 * scale_f, 0]) {
        difference() {
            union() {
                cyl(d = 20 * scale_f, h = 7, chamfer = 0.8, anchor = BOTTOM);
                for (a = [0 : 20 : 340]) {
                    rotate([0, 0, a])
                    translate([10 * scale_f, 0, 3.5])
                        cylinder(d = 2.0, h = 6, center = true);
                }
            }
            down(0.1)
                nut(spec = "M6", shape = "hex", nutwidth = 18 * scale_f, thickness = 7.2, bevel = true, anchor = BOTTOM);
        }
        nut(spec = "M6", shape = "hex", nutwidth = 14 * scale_f, thickness = 7, bevel = true, anchor = BOTTOM);
    }

} else if (tool_category == "nut_driver") {
    sock_od = max(14, jaw_af * 1.65);
    sock_h = max(20, target_af * 1.8);
    difference() {
        union() {
            cyl(d = sock_od, h = sock_h, chamfer = 0.8, anchor = BOTTOM);
            for (a = [30 : 15 : 240]) {
                rotate([0, 0, a])
                translate([sock_od/2, 0, sock_h/2])
                     cylinder(d = 1.6, h = sock_h - 2, center = true, $fn = 16);
            }
            for (a = [300 : 15 : 345]) {
                rotate([0, 0, a])
                translate([sock_od/2, 0, sock_h/2])
                     cylinder(d = 1.6, h = sock_h - 2, center = true, $fn = 16);
            }
            if (label_mode == "embossed") {
                translate([0, -sock_od/2 + 0.4, sock_h/2])
                    rotate([90, -90, 0])
                        stamp_text_3d(resolved_label, font_sz = min(5.0, sock_od * 0.28), depth = 1.4);
            }
        }
        translate([0, -sock_od * 0.55, sock_h/2])
            cuboid([sock_od * 0.65, sock_od * 0.22, sock_h - 4]);
        if (label_mode == "engraved") {
            translate([0, -sock_od * 0.44, sock_h/2])
                rotate([90, -90, 0])
                    stamp_text_3d(resolved_label, font_sz = min(5.0, sock_od * 0.28), depth = 1.6);
        }
        up(3)
            linear_extrude(height = sock_h)
                hexagon(id = jaw_af);
        down(0.1)
            cylinder(d = target_af * 0.72, h = sock_h + 1, anchor = BOTTOM);
    }

} else if (tool_category == "bit_socket") {
    shank_id = 6.35 - (printer_slop * 0.5);
    sock_od = max(12, jaw_af * 1.55);
    sock_depth = max(10, target_af * 0.95);
    linear_extrude(height = 18)
        hexagon(id = shank_id);
    up(18)
        cylinder(d1 = max(8, shank_id * 1.15), d2 = sock_od, h = 5, anchor = BOTTOM);
    up(23)
        difference() {
            union() {
                cyl(d = sock_od, h = sock_depth + 3, chamfer2 = 0.6, anchor = BOTTOM);
                if (label_mode == "embossed") {
                    translate([0, -sock_od/2 + 0.3, (sock_depth + 3)/2])
                        rotate([90, -90, 0])
                            stamp_text_3d(resolved_label, font_sz = min(4.2, sock_od * 0.26), depth = 1.2);
                }
            }
            translate([0, -sock_od * 0.56, (sock_depth + 3)/2])
                cuboid([sock_od * 0.65, sock_od * 0.22, sock_depth]);
            if (label_mode == "engraved") {
                translate([0, -sock_od * 0.45, (sock_depth + 3)/2])
                    rotate([90, -90, 0])
                        stamp_text_3d(resolved_label, font_sz = min(4.2, sock_od * 0.26), depth = 1.4);
            }
            up(3)
                linear_extrude(height = sock_depth + 1)
                    hexagon(id = jaw_af);
        }
}
