// @title Gears
// @group Motion & Mechanisms
include <BOSL2/std.scad>
include <BOSL2/gears.scad>

/* [1. Gear Type & Tooth Profile] */
// Gear Type [spur:Standard Spur Gear (Straight), helical:Helical Gear (Angled Teeth), herringbone:Herringbone Gear (Double Helical)]
gear_style = "spur";

// Tooth Size — Module (Both Gears in a Pair Must Match) [0.5:Module 0.5 (Fine Mini Gear), 0.8:Module 0.8, 1.0:Module 1.0 (Standard RC/Robotics), 1.25:Module 1.25, 1.5:Module 1.5 (Medium Mechanical), 2.0:Module 2.0 (Heavy Duty), 2.5:Module 2.5, 3.0:Module 3.0 (Large Industrial)]
mod = 1.5;

// Number of Teeth [8:8 Teeth, 10:10 Teeth, 12:12 Teeth, 14:14 Teeth, 15:15 Teeth, 16:16 Teeth, 18:18 Teeth, 20:20 Teeth, 24:24 Teeth, 25:25 Teeth, 30:30 Teeth, 32:32 Teeth, 36:36 Teeth, 40:40 Teeth, 48:48 Teeth, 50:50 Teeth, 60:60 Teeth, 72:72 Teeth, 80:80 Teeth, 100:100 Teeth]
teeth = 24;

// Gear Thickness (mm) [3:3 mm, 4:4 mm, 5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm, 25:25 mm]
thickness = 8;

// Pressure Angle — Tooth Shape (Both Gears Must Match) [14.5:14.5° (Legacy / Fine), 20:20° (Universal Standard), 25:25° (High Torque / Strong Root)]
pressure_angle = 20;

// Tooth Slant Angle (Both Gears Must Match) [15:15° (Gentle), 20:20° (Standard), 25:25°, 30:30° (Steep / Quiet), 35:35°] @show_if(gear_style=helical|herringbone)
helix_angle = 25;

// Which Way the Teeth Lean — Two Helical Gears on Parallel Shafts Need One of Each [left:Left-Hand, right:Right-Hand] @show_if(gear_style=helical|herringbone)
helix_hand = "left";

/* [2. Shaft Bore & Keyway] */
// Shaft Diameter (mm) — the Hole Is Made Slightly Bigger [3.0:3.0 mm (M3 Shaft), 3.175:3.175 mm (1/8" RC Motor Shaft), 4.0:4.0 mm (M4 Shaft), 5.0:5.0 mm (NEMA 17 Stepper Shaft), 6.0:6.0 mm (M6 / 6mm Shaft), 6.35:6.35 mm (1/4" Imperial Shaft), 8.0:8.0 mm (M8 / 608 Bearing Bore), 10.0:10.0 mm (10mm Rod), 12.0:12.0 mm (12mm Rod)]
shaft_diam = 5.0;

// Shaft Hole Shape [round:Round Smooth Bore, d_flat:D-Shaft Flat (Stepper Motor), keyway:Square Keyway Slot]
bore_style = "d_flat";

// D-Shaft: How Much the Flat Cuts Off the Round (mm) [0.4:0.4 mm (Light Flat), 0.5:0.5 mm (Standard NEMA 17), 0.75:0.75 mm, 1.0:1.0 mm (Deep Flat)] @show_if(bore_style=d_flat)
d_flat_depth = 0.5;

/* [3. Hub Boss Options] */
// Raised Hub Around the Shaft
add_hub = false;

// Hub Diameter (mm) [12:12 mm, 14:14 mm, 16:16 mm, 18:18 mm, 20:20 mm, 25:25 mm] @show_if(add_hub=true)
hub_diam = 16;

// Hub Height Above the Gear (mm) [4:4 mm, 6:6 mm, 8:8 mm, 10:10 mm] @show_if(add_hub=true)
hub_height = 6;

/* [4. 3D Print Tuning] */
// Clearance (mm) — Play Between the Teeth and Around the Shaft [0.08:Tight (0.08 mm), 0.12:Fine PLA (0.12 mm), 0.15:Standard (0.15 mm), 0.20:Loose / High Speed (0.20 mm)] @fit(free)
backlash = 0.15;

/* [Hidden] */
$fn = 72;
$slop = backlash;

is_hb   = (gear_style == "herringbone");
h_ang   = (gear_style == "spur") ? 0 : helix_angle * (helix_hand == "left" ? 1 : -1);   // BOSL2: a positive angle is left-hand
total_h = thickness + (add_hub ? hub_height : 0);
eff_bore = shaft_diam + (backlash * 1.5);

// Keyway: standard key widths and hub-side depths (ISO/DIN 6885; inch keys for the inch shafts).
// Shafts under 6 mm have no standard key, so the slot is in proportion there.
is_inch_shaft = len([for (d = [6.35, 9.525, 12.7]) if (abs(shaft_diam - d) < 0.02) 1]) > 0;
key_std = is_inch_shaft ? (shaft_diam < 8 ? [1.5875, 0.8] : shaft_diam < 11 ? [2.38125, 1.2] : [3.175, 1.6])
        : shaft_diam < 6   ? [shaft_diam * 0.3, shaft_diam * 0.15]
        : shaft_diam <= 8  ? [2, 1.0]
        : shaft_diam <= 10 ? [3, 1.4]
        : shaft_diam <= 12 ? [4, 1.8]
        :                    [5, 2.3];
key_w = key_std[0] + backlash;                    // slides onto the key
key_top = shaft_diam / 2 + key_std[1] + backlash; // top of the slot, from the shaft center

// Real sizes, including the tooth shift that keeps small gears from undercutting
g_pitch_d = 2 * pitch_radius(mod = mod, teeth = teeth, helical = h_ang);
g_out_d   = 2 * outer_radius(mod = mod, teeth = teeth, helical = h_ang, pressure_angle = pressure_angle);
g_root_d  = 2 * root_radius(mod = mod, teeth = teeth, helical = h_ang, pressure_angle = pressure_angle, backlash = backlash);
cut_r     = (bore_style == "keyway") ? key_top : eff_bore / 2;
rim_wall  = g_root_d / 2 - cut_r;
hub_wall  = hub_diam / 2 - cut_r;

function r2(v) = round(v * 100) / 100;
echo(str("[SPEC] Gear: ", teeth, " teeth, module ", mod, "  |  Outside Ø", r2(g_out_d), " mm, pitch Ø", r2(g_pitch_d), " mm  |  Bore Ø", r2(eff_bore), " mm",
         bore_style == "keyway" ? str(" with a ", r2(key_std[0]), " mm key slot") : ""));
if (gear_style != "spur")
    echo(str("[SPEC] ", helix_hand == "left" ? "Left" : "Right", "-hand ", helix_angle, "° teeth: its partner on a parallel shaft needs the same module and angle, ", helix_hand == "left" ? "right" : "left", "-hand."));
if (rim_wall < 0.4)
    echo("[SPEC] WARNING: The bore is too big for this gear and cuts through the teeth. Use more teeth, a bigger module or a smaller shaft.");
else if (rim_wall < 2)
    echo(str("[SPEC] WARNING: Only ", r2(rim_wall), " mm of plastic between the bore and the teeth. 2 mm or more is safer: use more teeth, a bigger module or a smaller shaft."));
if (add_hub && hub_wall < 1.5)
    echo(str("[SPEC] WARNING: The hub wall is only ", r2(max(0, hub_wall)), " mm around the bore. Pick a hub at least ", ceil(2 * cut_r + 3), " mm across."));
if (add_hub && hub_diam > g_root_d)
    echo("[SPEC] WARNING: The hub is wider than the gear body, so it covers the ends of the teeth and the meshing gear must be no thicker than this one's teeth. Pick a smaller hub or a bigger gear.");

difference() {
    union() {
        spur_gear(
            mod = mod,
            teeth = teeth,
            thickness = thickness,
            shaft_diam = 0,
            pressure_angle = pressure_angle,
            helical = h_ang,
            herringbone = is_hb,
            backlash = backlash,
            anchor = BOTTOM
        );
        if (add_hub) {
            // starts 0.5 mm inside the gear, so the two are one solid
            up(thickness - 0.5)
            cylinder(d = hub_diam, h = hub_height + 0.5, anchor = BOTTOM);
        }
    }

    // Center Bore Cutout
    down(0.1)
    linear_extrude(height = total_h + 0.2) {
        if (bore_style == "d_flat") {
            difference() {
                circle(d = eff_bore);
                translate([eff_bore/2 - d_flat_depth, -eff_bore])
                    square([eff_bore, eff_bore * 2]);
            }
        } else {
            circle(d = eff_bore);
            if (bore_style == "keyway")
                translate([-key_w / 2, 0]) square([key_w, key_top]);
        }
    }
}

// ---- shopping list
if (bore_style == "keyway")
    echo(str("[BOM] 1|", r2(key_std[0]), " mm square key, ", total_h, " mm long|buy|Locks the gear to the shaft|", "|"));
