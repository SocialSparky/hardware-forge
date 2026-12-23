// @title Spacers, Standoffs & Bushings
// @group Fasteners & Shop Hardware
include <BOSL2/std.scad>
include <BOSL2/screws.scad>

/* [1. Spacer / Standoff Style & System] */
// Part Type [unthreaded_round:Round Unthreaded Clearance Spacer, unthreaded_hex:Hex Unthreaded Clearance Spacer, female_hex:Female-Female Threaded Hex Standoff, female_round:Female-Female Threaded Round Standoff, male_female_hex:Male-Female Threaded Hex Standoff, bushing:Plain Bushing (Shaft Turns or Slides Inside), flanged_bushing:Flanged Bushing (Flange Stops It Pushing Through), shaft_collar:Shaft Collar (Set Screw Locks It in Place on a Shaft)]
spacer_type = "unthreaded_round";

// Measurement System [metric:Metric (M2 – M20), imperial:Imperial (#4-40 – 3/4")]
unit_system = "metric";

// Screw / Shaft Size — Metric [M2:M2 (2.0 mm), M2.5:M2.5 (2.5 mm - Pi), M3:M3 (3.0 mm - Electronics), M4:M4 (4.0 mm), M5:M5 (5.0 mm), M6:M6 (6.0 mm), M8:M8 (8.0 mm), M10:M10 (10.0 mm), M12:M12 (12.0 mm), M14:M14 (14.0 mm), M16:M16 (16.0 mm), M20:M20 (20.0 mm)] @show_if(unit_system=metric)
metric_spec = "M6";

// Screw / Shaft Size — Inch [#4-40:#4-40 (0.112"), #6-32:#6-32 (0.138" - PC/Elec), #8-32:#8-32 (0.164" - Box Screw), #10-24:#10-24 (0.190"), #10-32:#10-32 (0.190"), 1/4-20:1/4"-20 (6.35 mm), 5/16-18:5/16"-18 (7.94 mm), 3/8-16:3/8"-16 (9.53 mm), 1/2-13:1/2"-13 (12.70 mm), 5/8-11:5/8"-11 (15.88 mm), 3/4-10:3/4"-10 (19.05 mm)] @show_if(unit_system=imperial)
imperial_spec = "1/4-20";

/* [2. Body Height & Outer Diameter] */
// Length (mm) [2:2 mm, 3:3 mm, 4:4 mm, 5:5 mm, 6:6 mm (~1/4"), 8:8 mm (~5/16"), 10:10 mm (~3/8"), 12:12 mm (~1/2"), 15:15 mm, 16:16 mm (~5/8"), 20:20 mm (~3/4"), 25:25 mm (~1"), 30:30 mm (~1-1/4"), 35:35 mm, 40:40 mm (~1-1/2"), 50:50 mm (~2"), 60:60 mm (~2-3/8"), 75:75 mm (~3"), 100:100 mm (~4")]
height = 15;

// Outside Size — How Thick the Wall Is [auto_thin:Auto Thin Wall (1.5x Bore), auto_std:Auto Standard Wall (2.0x Bore), auto_heavy:Auto Heavy Duty Wall (2.8x Bore), custom:Custom Outer Diameter / Width (Select Below)]
od_mode = "auto_std";

// Outside Diameter (mm) — Across the Flats on Hex Parts [4:4 mm, 5:5 mm, 6:6 mm, 7:7 mm, 8:8 mm, 10:10 mm, 12:12 mm, 14:14 mm, 15:15 mm, 16:16 mm, 18:18 mm, 20:20 mm, 22:22 mm, 25:25 mm (~1"), 30:30 mm, 35:35 mm, 40:40 mm (~1-1/2"), 45:45 mm, 50:50 mm (~2"), 60:60 mm] @show_if(od_mode=custom)
custom_od = 15;

// Threaded Stud Length (mm) [4:4 mm, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm] @show_if(spacer_type=male_female_hex)
stud_length = 8;

/* [3. Bushing & Shaft Collar Options] */
// Grease Grooves Inside the Bushing (Hold Lubricant, Shed Debris) @show_if(spacer_type=bushing|flanged_bushing)
grease_grooves = true;

// Flange Width Beyond the Body (mm) [2:2 mm, 3:3 mm (Standard), 4:4 mm, 6:6 mm] @show_if(spacer_type=flanged_bushing)
flange_width = 3;

// Flange Thickness (mm) [1.5:1.5 mm, 2:2 mm (Standard), 3:3 mm, 4:4 mm] @show_if(spacer_type=flanged_bushing)
flange_thickness = 2;

// Set Screw and Nut Size [M3:M3 Set Screw + M3 Nut, M4:M4 Set Screw + M4 Nut, M5:M5 Set Screw + M5 Nut] @show_if(spacer_type=shaft_collar)
set_screw = "M3";

/* [4. 3D Print Clearance] */
// Clearance in the Hole or Thread (mm) [0.12:Snug Fit (0.12 mm), 0.16:Standard Fit (0.16 mm), 0.22:Loose Clearance (0.22 mm), 0.30:Free Slip Fit (0.30 mm)] @fit(free)
printer_slop = 0.16;

/* [Hidden] */
$fn = 64;
$slop = printer_slop;

spec_str = (unit_system == "metric") ? metric_spec : imperial_spec;
info = screw_info(spec_str);
nom_d = struct_val(info, "diameter");

calc_od = (od_mode == "auto_thin")  ? (nom_d * 1.55 + 1.2) :
          (od_mode == "auto_std")   ? (nom_d * 2.0 + 1.5) :
          (od_mode == "auto_heavy") ? (nom_d * 2.8 + 2.0) : custom_od;

od = max(calc_od, nom_d + 0.4);
bore_d = nom_d + (printer_slop * 2.2);

MF_CAP = (nom_d + 0.7) / 2 + 1.6;       // male-female standoff: height of the closed part under the stud

// --- Bushing & shaft collar helpers -------------------------------------
is_running = (spacer_type == "bushing" || spacer_type == "flanged_bushing");
// Set screw: [screw d, nut across flats, nut thickness]
ss = (set_screw == "M5") ? [5, 8, 4.0] : (set_screw == "M4") ? [4, 7, 3.2] : [3, 5.5, 2.4];
// A collar needs room for the captive nut between the bore and the outside
collar_od = max(od, bore_d + 2 * (ss[2] + 0.6 + 1.6));
collar_h  = max(height, ss[1] + 3);

module bushing_body(h, outer_d) {
    ch = min(0.6, (outer_d - bore_d) / 4);   // chamfers: easy shaft entry and no elephant-foot lip in the bore
    difference() {
        cylinder(d = outer_d, h = h);
        translate([0, 0, -0.01]) cylinder(d = bore_d, h = h + 0.02);
        translate([0, 0, -0.01]) cylinder(d1 = bore_d + 2 * ch, d2 = bore_d, h = ch);
        translate([0, 0, h - ch + 0.01]) cylinder(d1 = bore_d, d2 = bore_d + 2 * ch, h = ch);
        if (grease_grooves && h >= 6)
            for (a = [0 : 120 : 359]) rotate(a)
                translate([bore_d / 2 - 0.3, -0.6, 1.5]) cube([0.9, 1.2, h - 3]);
    }
}

if (is_running)
    echo(str("[SPEC] Bushing for ", spec_str, " (", round(nom_d*100)/100, " mm) shaft  |  Bore: ", round(bore_d*100)/100, " mm (running fit)  |  Outer: ", round(od*10)/10, " mm (drill/print the housing hole ", round((od - 0.1)*10)/10, " mm for a press fit)  |  Length: ", height, " mm  |  Pairs with: a smooth ", spec_str, " shaft, dowel or bolt; washers from Fasteners"));
else if (spacer_type == "shaft_collar")
    echo(str("[SPEC] Shaft Collar for ", spec_str, " (", round(nom_d*100)/100, " mm) shaft  |  Outer: ", round(collar_od*10)/10, " mm  |  Width: ", collar_h, " mm  |  Needs: 1× ", set_screw, " set screw (or short bolt) + 1× ", set_screw, " hex nut — drop the nut in the slot from the top"));
else
    echo(str("[SPEC] Fastener: ", spec_str, " (", round(nom_d*100)/100, " mm)  |  Outer Size: ", round(od*10)/10, " mm  |  Length: ", height, " mm"));

if (spacer_type == "unthreaded_round") {
    linear_extrude(height = height)
        difference() {
            circle(d = od);
            circle(d = bore_d);
        }
} else if (spacer_type == "unthreaded_hex") {
    linear_extrude(height = height)
        difference() {
            hexagon(id = od);
            circle(d = bore_d);
        }
} else if (spacer_type == "female_hex") {
    nut(spec = spec_str, shape = "hex", nutwidth = od, thickness = height, bevel = true, anchor = BOTTOM);
} else if (spacer_type == "female_round") {
    // Round Knurled/Smooth Female Threaded Standoff
    difference() {
        cyl(d = od, h = height, chamfer = 0.5, anchor = BOTTOM);
        down(0.1)
            screw_hole(spec_str, length = height + 0.2, thread = true, anchor = BOTTOM);   // screw_hole() adds the clearance ($slop); screw() is exact size
    }
} else if (spacer_type == "bushing") {
    bushing_body(height, od);
} else if (spacer_type == "flanged_bushing") {
    union() {
        difference() {
            cylinder(d = od + 2 * flange_width, h = flange_thickness);
            translate([0, 0, -0.01]) cylinder(d = od - 0.1, h = flange_thickness + 0.02);
        }
        bushing_body(height, od);
    }
} else if (spacer_type == "shaft_collar") {
    nut_z = collar_h / 2;
    difference() {
        cylinder(d = collar_od, h = collar_h);
        translate([0, 0, -0.01]) cylinder(d = bore_d, h = collar_h + 0.02);
        // entry chamfers
        translate([0, 0, -0.01]) cylinder(d1 = bore_d + 1.2, d2 = bore_d, h = 0.6);
        translate([0, 0, collar_h - 0.59]) cylinder(d1 = bore_d, d2 = bore_d + 1.2, h = 0.6);
        // Set screw hole (teardrop so it prints without support), from the bore out to the side
        translate([0, 0, nut_z]) rotate([0, 90, 0])
            linear_extrude(height = collar_od) union() {
                circle(d = ss[0] + 0.4);
                rotate(135) square((ss[0] + 0.4) / 2);   // teardrop point faces up (local -x is global +z)
            }
        // Captive nut slot, open at the top, between the bore and the outside
        translate([bore_d / 2 + 1.2, 0, nut_z]) rotate([0, 90, 0])
            linear_extrude(height = ss[2] + 0.4)
                union() {
                    circle(d = (ss[1] + 0.3) / cos(30), $fn = 6);   // flats line up with the drop-in slot
                    translate([-(collar_h), -(ss[1] + 0.3) / 2]) square([collar_h, ss[1] + 0.3]);
                }
    }
} else if (spacer_type == "male_female_hex") {
    nut(spec = spec_str, shape = "hex", nutwidth = od, thickness = height, bevel = true, anchor = BOTTOM);
    // close the threaded hole under the stud, with a 45° ceiling, so the stud stands on solid plastic
    intersection() {
        difference() {
            translate([0, 0, height - MF_CAP]) cylinder(d = nom_d + 1.3, h = MF_CAP - 0.15);
            translate([0, 0, height - MF_CAP - 0.01]) cylinder(d1 = nom_d + 0.7, d2 = 0, h = (nom_d + 0.7) / 2);
        }
        translate([0, 0, 0.6]) cylinder(d = nom_d + 5, h = height);
    }
    up(height - 0.5)
        screw(spec = spec_str, tolerance = (unit_system == "metric" ? "6h" : "3A"), head = "none", length = stud_length + 0.5, bevel = true, anchor = BOTTOM);
}

if (spacer_type == "male_female_hex") {
    echo(str("[SPEC] The threaded hole is ", round(max(0, height - MF_CAP) * 10) / 10, " mm deep: it stops below the stud, so use a screw that isn't longer."));
    if (height - MF_CAP < nom_d * 0.8) echo("[SPEC] WARNING: That leaves too few threads for the screw. Make the standoff longer.");
}

// ---- shopping list
if (spacer_type == "shaft_collar") {
    echo(str("[BOM] 1|", set_screw, " × 6 mm set screw (grub screw)|buy||", "|"));
    echo(str("[BOM] 1|", set_screw, " hex nut|buy_or_print|Goes in the captive pocket|01_fasteners.scad|part=nut;unit_system=metric;thread_type=iso;size=", set_screw));
} else if (spacer_type == "female_hex" || spacer_type == "female_round") {
    echo(str("[BOM] 2|", spec_str, " screw (length = your part + ~5 mm)|buy|One into each end|", "|"));
} else if (spacer_type == "male_female_hex") {
    echo(str("[BOM] 1|", spec_str, " screw or nut for the female end|buy||", "|"));
} else if (spacer_type == "unthreaded_round" || spacer_type == "unthreaded_hex") {
    echo(str("[BOM] 1|", spec_str, " bolt (through the spacer) + nut|buy||", "|"));
}
