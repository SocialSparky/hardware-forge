// @title Wheels & Pulleys
// @group Motion & Mechanisms
// =====================================================================
//  03_WHEELS_PULLEYS.SCAD — Wheels, TPU Tires & Pulleys
//  V-groove wheels, tire wheels (with a separate TPU tire), GT2 timing
//  pulleys and round-belt pulleys. Centers take a plain axle, a printed
//  bushing, metal bearings, or a set screw. Prints flat, no supports.
// =====================================================================

/* [1. Wheel / Pulley Type] */
// Type — For Motor V-Belts (3L, A/4L, B/5L, SPZ…) Use the V-Belt Pulleys Category [v_groove:V-Groove Wheel (Rope, Angle Track, V-Rail), tire_wheel:Tire Wheel (Rim + Separate TPU Tire), gt2:GT2 Timing Belt Pulley, round_belt:Round Belt / O-Ring Pulley]
wheel_type = "tire_wheel";

// Which Part(s) to Print (Tire Wheels) [both:Wheel + Tire, wheel:Wheel / Rim Only, tire:TPU Tire Only] @show_if(wheel_type=tire_wheel)
tire_parts = "both";

/* [2. Size] */
// Outside Diameter (mm) — Overall; for Tire Wheels, the Outside of the Tire (Rim = This − 2 × Tire Thickness) [20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm (~2"), 60:60 mm, 75:75 mm (~3"), 80:80 mm, 100:100 mm (~4")] @show_if(wheel_type=v_groove|tire_wheel|round_belt)
wheel_od = 50;

// Width (mm) [6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm (~1")] @show_if(wheel_type=v_groove|tire_wheel|round_belt)
wheel_width = 15;

/* [3. V-Groove, Tire & Belt Details] */
// V-Groove Depth (mm) [1.5:1.5 mm, 2:2 mm, 3:3 mm, 4:4 mm, 5:5 mm] @show_if(wheel_type=v_groove)
v_depth = 3;

// Tire Thickness (mm) [3:3 mm, 4:4 mm, 5:5 mm (Standard), 6:6 mm, 8:8 mm] @show_if(wheel_type=tire_wheel)
tire_thickness = 5;

// Tire Tread [smooth:Smooth, ribbed:Ribbed (Circumferential Grooves), knobby:Knobby (Cross Grooves — Off-Road)] @show_if(wheel_type=tire_wheel)
tire_tread = "ribbed";

// Tire Grip — How Much Smaller the Tire Is Inside Than the Rim (Tighter = Harder to Fit) [0.01:1% (Easy On), 0.02:2% (Default), 0.03:3% (Tight)] @show_if(wheel_type=tire_wheel)
tire_grip = 0.02;

// GT2 Tooth Count [16:16 Teeth, 20:20 Teeth (Standard), 24:24 Teeth, 30:30 Teeth, 36:36 Teeth, 40:40 Teeth, 60:60 Teeth] @show_if(wheel_type=gt2)
gt2_teeth = 20;

// GT2 Belt Width (mm) [6:6 mm (Standard), 9:9 mm, 10:10 mm] @show_if(wheel_type=gt2)
gt2_belt_width = 6;

// GT2 Tooth Fit (+ Looser on the Belt) [-0.1:-0.10 mm, 0:0.00 mm (Default), 0.1:+0.10 mm, 0.2:+0.20 mm] @show_if(wheel_type=gt2)
gt2_tweak = 0;

// Round Belt / O-Ring Cord Diameter (mm) [2:2 mm, 3:3 mm, 4:4 mm, 5:5 mm, 6:6 mm] @show_if(wheel_type=round_belt)
belt_d = 4;

/* [4. Center / Hub] */
// Center Type [plain:Plain Axle Hole (Spins on a Bolt or Axle Pin), bushing:Press-Fit Pocket for a Printed Bushing (From Spacers & Standoffs), bearing:Metal Bearing Pocket(s), set_screw:Shaft Hole + Set Screw (Locks to a Motor Shaft)]
hub_type = "plain";

// Axle / Shaft Diameter (mm) [3:3 mm (M3), 4:4 mm (M4), 5:5 mm (M5 / Motor Shaft), 6:6 mm (M6), 8:8 mm (M8), 10:10 mm (M10), 12:12 mm (M12)] @show_if(hub_type=plain|bushing|set_screw)
axle_d = 8;

// Metal Bearing [608:608 (8 × 22 × 7 mm — Skate), 625:625 (5 × 16 × 5 mm), 623:623 (3 × 10 × 4 mm), 688:688 (8 × 16 × 5 mm), MR105:MR105 (5 × 10 × 4 mm), 6000:6000 (10 × 26 × 8 mm), 6001:6001 (12 × 28 × 8 mm)] @show_if(hub_type=bearing)
bearing = "608";

// Bearings per Wheel [1:1 Bearing, 2:2 Bearings (One in Each Face — Steadier)] @show_if(hub_type=bearing)
bearing_count = 2;

// Bearing Pocket Fit (Added to Bearing OD) [0:0.00 mm (Tight Press), 0.1:0.10 mm (Standard Press), 0.2:0.20 mm (Light Press / Glue)] @show_if(hub_type=bearing) @fit(snug,2)
bearing_fit = 0.1;

// Set Screw Size (Its Nut Drops Into a Slot in the End of the Hub) [3:M3, 4:M4] @show_if(hub_type=set_screw)
set_screw = 3;

// Thinnest Solid Wall Allowed Around the Center (mm) — a Tire or Groove That Would Leave Less Is Made Shallower [2:2 mm (Light Duty), 2.5:2.5 mm, 3:3 mm (Standard), 4:4 mm (Heavy Duty), 5:5 mm] @show_if(wheel_type=v_groove|tire_wheel|round_belt)
min_wall = 3;

/* [5. Lightening & Quantity] */
// Holes in the Wheel to Save Plastic (Big Wheels Only) [0:None, 4:4 Holes, 5:5 Holes, 6:6 Holes, 8:8 Holes] @show_if(wheel_type=v_groove|tire_wheel|round_belt)
lightening_holes = 5;

// How Many to Print [1:1, 2:2, 4:4]
quantity = 1;

/* [Hidden] */
$fn = 96;
eps = 0.01;

// Bearing table: name -> [bore, OD, width]
btab = [["608", [8, 22, 7]], ["625", [5, 16, 5]], ["623", [3, 10, 4]], ["688", [8, 16, 5]],
        ["MR105", [5, 10, 4]], ["6000", [10, 26, 8]], ["6001", [12, 28, 8]]];
B = [for (b = btab) if (b[0] == bearing) b[1]][0];

// Printed bushing from 04 (Auto Standard Wall): OD = 2 × shaft + 1.5
bushing_od = axle_d * 2.0 + 1.5;

// ---------------------------------------------------------------------
// Overall size of the hub area the wheel profile must leave solid
// ---------------------------------------------------------------------
GT2_PD   = gt2_teeth * 2 / PI;               // pitch diameter
GT2_OD   = GT2_PD - 0.508;                   // tooth tip diameter
OD       = (wheel_type == "gt2") ? GT2_OD : wheel_od;
WID      = (wheel_type == "gt2") ? gt2_belt_width + 1.5 : wheel_width;

hub_need = (hub_type == "bearing") ? B[1] + 2 * 2.4 :
           (hub_type == "bushing") ? bushing_od + 2 * 2.4 :
           (hub_type == "set_screw") ? axle_d + 2 * 6 : axle_d + 2 * 3;

// One bearing per face only if the width allows a 1 mm shoulder between them
n_bear = (hub_type == "bearing") ? ((bearing_count == 2 && WID >= 2 * B[2] + 1) ? 2 : 1) : 0;

// Radius of the hole / bushing pocket / bearing pocket in the center
hole_r = (hub_type == "bearing") ? (B[1] + bearing_fit) / 2 : (hub_type == "bushing") ? (bushing_od - 0.1) / 2 : (axle_d + 0.3) / 2;

// Keep at least min_wall of solid plastic from the edge of that hole out to the floor of the
// tire channel / groove / teeth. Without this, a thick tire or deep groove could eat the whole wheel.
// (The tire lips sit outside the channel floor, so they don't need room of their own.)
WALL      = (wheel_type == "gt2") ? 2.5 : min_wall;             // GT2: fixed 2.5 mm (a stock 20T / 5 mm pulley has ~2.7 mm)
hub_min   = 2 * (hole_r + WALL);                              // smallest diameter the solid center needs
tire_max  = OD / 2 - hole_r - WALL;
TT        = max(1.5, min(tire_thickness, tire_max));             // tire thickness actually used
tire_capped = (wheel_type == "tire_wheel") && tire_thickness > TT;
VD        = max(0.8, min(v_depth, WID / 2 - 0.8, OD / 2 - hole_r - WALL));   // V-groove depth actually used
v_capped  = (wheel_type == "v_groove") && v_depth > VD;
belt_root = OD / 2 - belt_d * 0.7 - 0.2;                          // bottom of the round-belt groove
belt_bad  = (wheel_type == "round_belt") && (belt_root - hole_r < WALL || WID < belt_d + 1.6);

// ---------------------------------------------------------------------
// 2D half-profiles (r, z) for rotate_extrude
// ---------------------------------------------------------------------
module v_profile() {
    r = OD / 2; d = VD; ch = 0.6;
    polygon([[0, 0], [r - ch, 0], [r, ch], [r, WID / 2 - d], [r - d, WID / 2], [r, WID / 2 + d], [r, WID - ch], [r - ch, WID], [0, WID]]);
}

rim_r   = OD / 2 - TT;               // channel floor
lip_w   = 1.5;                       // side lips that keep the tire on
lip_h   = min(1.5, TT * 0.4);
module tire_rim_profile() {
    ch = 0.5;
    polygon([[0, 0], [rim_r + lip_h - ch, 0], [rim_r + lip_h, ch], [rim_r + lip_h, lip_w], [rim_r, lip_w + lip_h],
             [rim_r, WID - lip_w - lip_h], [rim_r + lip_h, WID - lip_w], [rim_r + lip_h, WID - ch], [rim_r + lip_h - ch, WID], [0, WID]]);
}

module round_belt_profile() {
    r = OD / 2; gr = belt_d / 2 + 0.2; ch = 0.6;
    difference() {
        polygon([[0, 0], [r - ch, 0], [r, ch], [r, WID - ch], [r - ch, WID], [0, WID]]);
        translate([r - belt_d * 0.2, WID / 2]) circle(r = gr);
        // 45° sides above the groove so its top half prints without sagging
        translate([r - belt_d * 0.2, WID / 2]) rotate(45) square(gr);
    }
}

// ---------------------------------------------------------------------
// Bodies
// ---------------------------------------------------------------------
module lightening(inner_r, outer_r, h) {
    if (lightening_holes > 0 && outer_r - inner_r > 8) {
        hr = (outer_r - inner_r) / 2 - 1.5;
        rc = (outer_r + inner_r) / 2;
        for (i = [0 : lightening_holes - 1]) rotate(i * 360 / lightening_holes + 90)
            translate([rc, 0, -1]) cylinder(r = min(hr, rc * sin(180 / lightening_holes) - 2.5), h = h + 2, $fn = 48);
    }
}

module wheel_body() {
    outer_web = (wheel_type == "tire_wheel") ? rim_r - 2.5 : OD / 2 - max(3, (wheel_type == "v_groove") ? VD + 2.5 : belt_d + 2.5);
    difference() {
        rotate_extrude() {
            if (wheel_type == "v_groove") v_profile();
            else if (wheel_type == "tire_wheel") tire_rim_profile();
            else round_belt_profile();
        }
        lightening(hub_need / 2, outer_web, WID);
    }
}

// GT2: teeth extruded straight, flanges either side (top one with a 45° underside)
module gt2_tooth_gap() {
    w_mid = 1.11 + gt2_tweak; w_top = 1.49 + gt2_tweak; depth = 0.764 + gt2_tweak / 2;
    union() {
        translate([GT2_OD / 2 - depth + w_mid / 2, 0]) circle(d = w_mid, $fn = 24);
        polygon([[GT2_OD / 2 - depth + w_mid / 2, -w_mid / 2], [GT2_OD / 2 - depth + w_mid / 2, w_mid / 2],
                 [GT2_OD / 2 + 0.01, w_top / 2], [GT2_OD / 2 + 1, w_top / 2], [GT2_OD / 2 + 1, -w_top / 2], [GT2_OD / 2 + 0.01, -w_top / 2]]);
    }
}
module gt2_body() {
    fl = 1.2;                               // flange thickness
    fo = GT2_OD / 2 + 1.6;                  // flange radius
    belt = gt2_belt_width + 0.5;
    union() {
        cylinder(r = fo, h = fl);                                          // bottom flange (on the bed)
        translate([0, 0, fl - eps]) linear_extrude(height = belt + 2 * eps)
            difference() {
                circle(d = GT2_OD);
                for (i = [0 : gt2_teeth - 1]) rotate(i * 360 / gt2_teeth) gt2_tooth_gap();
            }
        translate([0, 0, fl + belt]) cylinder(r1 = GT2_OD / 2 - 0.8, r2 = fo, h = fo - GT2_OD / 2 + 0.8);   // 45° top flange
    }
}
GT2_H = 1.2 + gt2_belt_width + 0.5 + (GT2_OD / 2 + 1.6 - GT2_OD / 2 + 0.8);

// ---------------------------------------------------------------------
// Hub cut-outs and set-screw boss
// ---------------------------------------------------------------------
H = (wheel_type == "gt2") ? GT2_H : WID;
ss = (set_screw == 4) ? [4, 7, 3.2] : [3, 5.5, 2.4];
boss_h = (hub_type == "set_screw") ? max(6, ss[1] + 2) : 0;
boss_d = axle_d + 2 * (ss[2] + 0.6 + 2.2);

module hub_cut(total_h) {
    if (hub_type == "plain" || hub_type == "set_screw") {
        translate([0, 0, -1]) cylinder(d = axle_d + 0.3, h = total_h + 2);
    } else if (hub_type == "bushing") {
        translate([0, 0, -1]) cylinder(d = bushing_od - 0.1, h = total_h + 2);
    } else if (hub_type == "bearing") {
        // Whole bearing cut drawn as ONE outline (no overlapping cut shapes = no mesh slivers):
        // bottom pocket opening onto the bed, a 0.6 mm seat, a 45° cone up to the through-hole
        // (prints without a flat ceiling), and an optional top pocket.
        po = (B[1] + bearing_fit) / 2;     // pocket radius
        bo = (B[0] + 1) / 2;               // through-hole radius (clears the axle, touches only the inner race)
        bw = B[2];
        sh = 0.6;
        cz = bw + (po - sh - bo);          // where the 45° cone reaches the through-hole
        tz = total_h - bw;                 // floor of the top pocket
        rotate_extrude() polygon(concat(
            [[0, -1], [po, -1], [po, bw], [po - sh, bw]],
            (n_bear == 2 && cz > tz) ? [[po - sh - (tz - bw), tz], [po, tz], [po, total_h + 1]]   // cone meets the top pocket floor
          : (n_bear == 2)            ? [[bo, cz], [bo, tz], [po, tz], [po, total_h + 1]]
          :                            [[bo, cz], [bo, total_h + 1]],
            [[0, total_h + 1]]));
    }
}

module set_screw_cut(z0) {
    // radial teardrop screw hole + nut slot that loads from the bottom face
    translate([0, 0, z0 + boss_h / 2]) rotate([0, 90, 0])
        linear_extrude(height = boss_d) union() { circle(d = ss[0] + 0.4, $fn = 24); rotate(135) square((ss[0] + 0.4) / 2); }
    translate([axle_d / 2 + 1.2, -(ss[1] + 0.3) / 2, z0 - 1]) cube([ss[2] + 0.4, ss[1] + 0.3, boss_h / 2 + 1 + (ss[1] + 0.3) / 2]);
}

module one_wheel() {
    difference() {
        union() {
            if (hub_type == "set_screw") cylinder(d = boss_d, h = boss_h + eps);   // boss (on top when printed, see below)
            translate([0, 0, boss_h]) {
                if (wheel_type == "gt2") gt2_body(); else wheel_body();
            }
        }
        hub_cut(H + boss_h);
        if (hub_type == "set_screw") set_screw_cut(0);
    }
}

// ---------------------------------------------------------------------
// TPU tire: ring that stretches over the rim channel
// ---------------------------------------------------------------------
module tire() {
    ir = rim_r * (1 - tire_grip);                       // smaller inside, so it grips the rim
    tw = WID - 2 * lip_w - 0.3;
    // The rim's channel has 45° ramps up to the lips, and the tire overlaps them by about lip_h at each edge.
    // Its inside edges are chamfered to match, so the tire sits flat instead of riding up the ramps.
    ch = max(0, lip_h - 0.15) * (1 - tire_grip);
    difference() {
        rotate_extrude() polygon([[ir + ch, 0], [OD / 2 - 0.6, 0], [OD / 2, 0.6], [OD / 2, tw - 0.6], [OD / 2 - 0.6, tw], [ir + ch, tw], [ir, tw - ch], [ir, ch]]);
        if (tire_tread == "ribbed")
            for (z = [tw / 3, 2 * tw / 3]) translate([0, 0, z]) rotate_extrude() translate([OD / 2, 0]) circle(d = 1.2, $fn = 16);
        if (tire_tread == "knobby") {
            n = round(PI * OD / 5);
            for (i = [0 : n - 1]) rotate(i * 360 / n) translate([OD / 2, 0, -1]) cylinder(d = 1.6, h = tw + 2, $fn = 12);
        }
    }
}

// ---------------------------------------------------------------------
// Pairing suggestions
// ---------------------------------------------------------------------
len_menu = [10, 16, 20, 25, 30, 35, 40, 50, 60, 75, 100];
function next_len(x) = [for (v = len_menu) if (v >= x) v][0];
axle_for_pairs = (hub_type == "bearing") ? B[0] : axle_d;
grip = next_len(H + boss_h + 2 * 1.6 + 2);    // wheel + a washer each side + mounting allowance
bolt_ul = ceil(H + boss_h + 2 * 1.6);              // smooth through the wheel and a washer each side
bolt_tl = max(8, ceil(axle_for_pairs * 1.25 + 3)); // enough thread for the nut and mounting
pairs = str("Pairs with: M", axle_for_pairs, " bolt with ", bolt_ul, " mm unthreaded + ", bolt_tl, " mm threaded (wheel spins on the smooth part) + nut, or Axle Pin M", axle_for_pairs, " grip ", grip, " mm (Fasteners); ",
            "2× M", axle_for_pairs, " washers (Fasteners); M", axle_for_pairs, " spacers to set the gap (Spacers & Standoffs)",
            (hub_type == "bearing") ? str("; ", n_bear, "× ", bearing, " bearing", n_bear > 1 ? "s" : "") : "",
            (hub_type == "bushing") ? str("; Plain or Flanged Bushing M", axle_d, ", ", ceil(H), " mm long, Auto Standard Wall (Spacers & Standoffs)") : "",
            (hub_type == "set_screw") ? str("; 1× M", set_screw, " set screw + M", set_screw, " nut") : "");

desc = (wheel_type == "gt2") ? str("GT2 Pulley ", gt2_teeth, "T (pitch Ø", round(GT2_PD * 100) / 100, " mm) for ", gt2_belt_width, " mm belt")
     : (wheel_type == "v_groove") ? str("V-Groove Wheel Ø", OD, " × ", WID, " mm, ", round(VD * 10) / 10, " mm groove")
     : (wheel_type == "round_belt") ? str("Round-Belt Pulley Ø", OD, " × ", WID, " mm for ", belt_d, " mm belt / O-ring cord")
     : str("Tire Wheel Ø", OD, " × ", WID, " mm (rim Ø", round(2 * rim_r * 10) / 10, " + ", round(TT * 10) / 10, " mm TPU tire, ", tire_tread, "; ", round((TT - lip_h) * 10) / 10, " mm of tire past the rim)");
hubdesc = (hub_type == "bearing") ? str(n_bear, "× ", bearing, " pocket", (bearing_count == 2 && n_bear == 1) ? " (too narrow for 2 — using 1)" : "")
        : (hub_type == "bushing") ? str("bushing pocket Ø", bushing_od - 0.1, " mm") : str("Ø", axle_d + 0.3, " mm axle hole", hub_type == "set_screw" ? " + set screw" : "");
// Largest center that still leaves a solid ring under the groove / teeth / tire channel
hub_room = (wheel_type == "gt2") ? GT2_OD - 2 * 0.8 :
           (wheel_type == "v_groove") ? OD - 2 * VD :
           (wheel_type == "round_belt") ? 2 * belt_root : 2 * rim_r;
too_big = hub_min > hub_room;
if (tire_capped) echo(str("[SPEC] WARNING: a ", tire_thickness, " mm tire is too thick for a Ø", OD, " mm wheel with this center — using ", round(TT * 10) / 10, " mm so at least ", min_wall, " mm of solid wheel stays around the center (Minimum Solid Wall setting). Pick a bigger wheel, a smaller center or a thinner wall for a thicker tire."));
if (v_capped) echo(str("[SPEC] WARNING: a ", v_depth, " mm groove doesn't fit this wheel — using ", round(VD * 10) / 10, " mm."));
if (belt_bad) echo(str("[SPEC] WARNING: a ", belt_d, " mm belt is too big for a Ø", OD, " × ", WID, " mm pulley with this center. Pick a bigger or wider pulley, or a thinner belt."));
if (too_big) echo(str("[SPEC] WARNING: this center (needs Ø", round(hub_min * 10) / 10, " mm with a ", WALL, " mm wall) is too big for this wheel (room for Ø", round(hub_room * 10) / 10,
                      " mm). Pick a bigger wheel / more teeth, a smaller bearing, or a plain axle hole."));
wall_left = (wheel_type == "gt2") ? GT2_OD / 2 - 0.8 - hole_r : hub_room / 2 - hole_r;
echo(str("[SPEC] ", desc, " | Center: ", hubdesc, " (", round(wall_left * 10) / 10, " mm solid wall to the ", wheel_type == "tire_wheel" ? "tire" : wheel_type == "gt2" ? "teeth" : "groove", ") | ", pairs,
         (wheel_type == "tire_wheel" && tire_parts != "wheel") ? " | Print the tire in TPU (95A), stretch it on (warm it in hot water if tight)" : ""));

// ---------------------------------------------------------------------
// Plate layout
// ---------------------------------------------------------------------
cell = max(OD, boss_d) + 6;
show_wheel = !(wheel_type == "tire_wheel" && tire_parts == "tire");
show_tire  = (wheel_type == "tire_wheel" && tire_parts != "wheel");
// Object names for the .3MF, left to right on the plate (the app splits the plate into separate objects)
body_name = (wheel_type == "gt2") ? "GT2_Pulley" : (wheel_type == "round_belt") ? "Pulley" : (wheel_type == "v_groove") ? "V_Wheel" : "Wheel";
one_set_names = str(show_wheel ? body_name : "", show_wheel && show_tire ? "," : "", show_tire ? "Tire_TPU" : "");
function repeat_names(n) = n <= 1 ? one_set_names : str(one_set_names, ",", repeat_names(n - 1));
echo(str("[PARTS] ", repeat_names(quantity)));
for (q = [0 : quantity - 1]) translate([q * cell * (show_wheel && show_tire ? 2 : 1), 0, 0]) {
    // with a set-screw hub the wheel is turned over, so it prints with the boss up and nothing overhangs
    if (show_wheel) translate([OD / 2, OD / 2, 0])
        if (hub_type == "set_screw") translate([0, 0, H + boss_h]) rotate([180, 0, 0]) one_wheel(); else one_wheel();
    if (show_tire) translate([(show_wheel ? cell : 0) + OD / 2, OD / 2, 0]) tire();
}

// ---- shopping list
if (hub_type == "bearing")
    echo(str("[BOM] ", n_bear * quantity, "|", bearing, " ball bearing (", B[0], " × ", B[1], " × ", B[2], " mm)|buy|Search: ", bearing, " bearing|", "|"));
if (hub_type == "plain")
    echo(str("[BOM] ", quantity, "|", axle_d, " mm axle: bolt, rod or printed axle pin|buy_or_print|Fasteners → Axle Pin + Retaining Clip|01_fasteners.scad|part=pin_clip;unit_system=metric;size=M", axle_d));
if (hub_type == "bushing")
    echo(str("[BOM] ", quantity, "|Printed bushing for a ", axle_d, " mm axle|print|Spacers & Standoffs → Plain Bushing|04_spacers_standoffs.scad|spacer_type=bushing;unit_system=metric;metric_spec=M", axle_d));
if (hub_type == "set_screw") {
    echo(str("[BOM] ", quantity, "|M", set_screw, " × 6 mm set screw (grub screw)|buy||", "|"));
    echo(str("[BOM] ", quantity, "|M", set_screw, " hex nut|buy_or_print|Goes in the captive pocket|01_fasteners.scad|part=nut;unit_system=metric;thread_type=iso;size=M", set_screw));
}
