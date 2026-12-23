// @title Enclosures & Plates
// @group Electrical, Cable & Enclosures
include <BOSL2/std.scad>
include <lib/hf_text.scad>

/* [1. Enclosure / Mount Type] */
// What to Make [project_box:Vented Electronics Project Enclosure (With Corner Lid Bosses & PCB Standoffs), din_clip:35mm DIN-Rail Snap-On Mounting Clip]
enclosure_type = "project_box";

// What to Print [both:Enclosure Base + Screw-On Lid Side-by-Side, base:Enclosure Base Only, lid:Vented Cover Lid Only] @show_if(enclosure_type=project_box)
render_part = "both";

/* [2. Enclosure Interior Dimensions] */
// Inside Length (mm) [50:50 mm, 65:65 mm, 78:78 mm (Fits a Raspberry Pi Zero), 85:85 mm, 92:92 mm, 98:98 mm (Fits a Raspberry Pi 3/4/5), 110:110 mm, 130:130 mm, 160:160 mm] @show_if(enclosure_type=project_box)
inner_x = 98;

// Inside Width (mm) [35:35 mm, 43:43 mm (Fits a Raspberry Pi Zero), 50:50 mm, 62:62 mm, 69:69 mm (Fits a Raspberry Pi 3/4/5), 75:75 mm, 90:90 mm, 110:110 mm] @show_if(enclosure_type=project_box)
inner_y = 69;

// Inside Height (mm) [20:20 mm (Slim), 30:30 mm (Standard), 40:40 mm, 50:50 mm (Deep), 65:65 mm] @show_if(enclosure_type=project_box)
inner_z = 30;

// Wall Thickness (mm) [2.0:2.0 mm (Standard), 2.4:2.4 mm (Rugged), 3.2:3.2 mm (Heavy Duty)] @show_if(enclosure_type=project_box)
wall_t = 2.4;

/* [3. Vents, Cable Gland & Mounting Ears] */
// Cooling Slots in the Sides and Lid @show_if(enclosure_type=project_box)
cooling_vents = true;

// Screw Ears on the Outside @show_if(enclosure_type=project_box)
mounting_ears = true;

// Cable Hole Diameter (mm, 0 = None) [0:0 mm (Solid Ends), 6:6 mm (USB/Sensor Cable), 10:10 mm (Power Cord), 12.5:12.5 mm (PG7 Cable Gland), 16:16 mm (PG9 / M16 Gland), 20.5:20.5 mm (M20 / 1/2" Knockout)] @show_if(enclosure_type=project_box)
cable_hole_d = 10;

// Internal PCB Standoff Pillars (4 Corners) @show_if(enclosure_type=project_box)
pcb_standoffs = true;

// Circuit Board Hole Pattern — Where the Standoffs Go [auto:Automatic (Raspberry Pi in the Pi-Size Boxes; Otherwise Near the Corners), pi:Raspberry Pi 3 / 4 / 5 (58 × 49 mm), pi_zero:Raspberry Pi Zero (58 × 23 mm), uno:Arduino Uno R3, custom:Custom Spacing] @show_if(enclosure_type=project_box, pcb_standoffs=true)
pcb_pattern = "auto";

// Board Hole Spacing Along the Length (mm), Center to Center [20:20 mm, 30:30 mm, 40:40 mm, 50:50 mm, 60:60 mm, 70:70 mm, 80:80 mm] @show_if(enclosure_type=project_box, pcb_standoffs=true, pcb_pattern=custom)
pcb_span_x = 50;

// Board Hole Spacing Across the Width (mm), Center to Center [15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 40:40 mm, 50:50 mm] @show_if(enclosure_type=project_box, pcb_standoffs=true, pcb_pattern=custom)
pcb_span_y = 30;

// Board Openings — Cut Holes in the Walls for the Plugs [none:None (Cables Go Through the Cable Hole), pi5:Raspberry Pi 5, pi4:Raspberry Pi 4, pi3:Raspberry Pi 3 / 3B+, zero:Raspberry Pi Zero / Zero 2 W, uno:Arduino Uno R3 (USB + Power)] @show_if(enclosure_type=project_box, pcb_standoffs=true, pcb_pattern=!custom)
pi_ports = "none";

/* [4. DIN-Rail Clip Options] */
// Clip Width (mm) [12:12 mm (Narrow), 18:18 mm (Standard, 1 Module), 25:25 mm, 35:35 mm (Wide Heavy Duty)] @show_if(enclosure_type=din_clip)
din_width = 18;

// Distance Between the Two Screws That Hold Your Device [20:20 mm, 25:25 mm, 30:30 mm, 35:35 mm] @show_if(enclosure_type=din_clip)
din_hole_span = 25;

/* [6. Lid Text] */
// Text on the Lid (Empty = None) @show_if(enclosure_type=project_box)
lid_text = "";

// Second Line (Optional) @show_if(enclosure_type=project_box)
lid_text2 = "";

// Lid Text Style — the Lid Prints Outside-Face Down [face_down:Flush Two-Color (Glossy, Printed Text-First), engraved_bottom:Engraved (One Color)] @show_if(enclosure_type=project_box)
lid_text_style = "face_down";

// Text Depth (mm) [0.4:0.4 mm, 0.6:0.6 mm (Default), 0.8:0.8 mm] @show_if(enclosure_type=project_box)
lid_text_depth = 0.6;

// Icon / Logo With the Text [none:None, lightning:⚡ Lightning (Electrical), warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet / Receptacle, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Your Logo (Upload Below)] @show_if(enclosure_type=project_box)
icon = "none";

// Icon on the Left @show_if(enclosure_type=project_box, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_left = true;

// Icon on the Right @show_if(enclosure_type=project_box, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_right = false;

// Icon on Top @show_if(enclosure_type=project_box, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_top = false;

// Icon on the Bottom @show_if(enclosure_type=project_box, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_bottom = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(enclosure_type=project_box, icon=logo)
logo_file = "";

/* [Hidden] */
logo_path = "";         // set by the server from logo_file
color_part = "all";     // the server renders "Base" and "Text" separately for two-color prints
$fn = 48;

LID_LINES = hf_lines(lid_text, lid_text2);
LID_HAS_TEXT = hf_has_art(LID_LINES, icon, logo_path) && enclosure_type == "project_box";
IX = max(30, inner_x);
IY = max(25, inner_y);
IZ = max(15, inner_z);
T  = max(1.6, wall_t);
OX = IX + 2*T;
OY = IY + 2*T;


// ---- box layout
BOSS_D   = 7.5;                                   // corner posts the lid screws go into
BOSS_IN  = 3.5;                                   // post center, in from the inside walls
LIP_ROOM = BOSS_IN + BOSS_D / 2 + 0.4;            // the lid's lip stays this far from the inside corner
CABLE_D  = max(0, cable_hole_d);
// DIN clip: plate thickness, where the spring starts, first screw hole, end of the plate
DC_T = 8;  DC_ROOT = -8;  DC_H1 = -4.5;  DC_END = max(22, DC_H1 + din_hole_span + 5);
// Standoffs: [spacing X, spacing Y, shift X, screw hole Ø, screw]
PCB_PAT = pcb_pattern != "auto" ? pcb_pattern : (IX == 98 && IY == 69) ? "pi" : (IX == 78 && IY == 43) ? "pi_zero" : "corners";
PCB = PCB_PAT == "pi"      ? [58, 49, -10, 2.1, "M2.5"]     // the Pi's holes sit 10 mm toward its SD-card end
    : PCB_PAT == "pi_zero" ? [58, 23, 0, 2.1, "M2.5"]
    : PCB_PAT == "uno"     ? [52.07, 48.26, 0, 2.5, "M3"]          // real hole positions in UNO_H
    : PCB_PAT == "custom"  ? [pcb_span_x, pcb_span_y, 0, 2.5, "M3"]
    :                        [IX - 24, IY - 16, 0, 2.5, "M3"];
BOARD = PCB_PAT == "pi" ? [85, 56] : PCB_PAT == "pi_zero" ? [65, 30] : PCB_PAT == "uno" ? [68.58, 53.34] : [PCB[0] + 7, PCB[1] + 7];
board_room = min(IX - BOARD[0], IY - BOARD[1]);
STAND_D = 6.2;
// The Uno is turned so its USB end faces the wall opposite the cable hole, with the USB socket 1 mm behind that wall
// (the socket sticks out 6.2 mm past the board). Its holes, from the board's center after turning:
UNO = PCB_PAT == "uno";
UNO_X = IX / 2 - 7.2 - 68.58 / 2;
UNO_H = [for (h = [[15.24, 50.8], [66.04, 35.56], [66.04, 7.62], [13.97, 2.54]]) [UNO_X + 68.58 / 2 - h[0], 53.34 / 2 - h[1]]];
STANDS = UNO ? UNO_H : [for (sx = [-1, 1], sy = [-1, 1]) [PCB[2] + sx * PCB[0] / 2, sy * PCB[1] / 2]];
// Openings for the Pi's plugs, wide enough for the plug's plastic body (the board sits about 9 mm behind the wall).
// Each: [side, center along the board from its SD-card corner, width, bottom, top] with heights from the board's top face.
PI_FITS = PCB_PAT == (pi_ports == "zero" ? "pi_zero" : pi_ports == "uno" ? "uno" : "pi") && pcb_standoffs && enclosure_type == "project_box";
PORTS = !PI_FITS || pi_ports == "none" ? [] :
        pi_ports == "zero" ? [["y", 12.4, 17, -2.7, 7.8], ["y", 47.7, 25.5, -2.7, 7.8]] :             // mini HDMI, USB + power
        pi_ports == "uno"  ? [["x", 15.56, 17, -1.5, 14], ["x", 45.72, 13.5, -0.5, 13]] :
        pi_ports == "pi3"  ? [["y", 10.6, 13.5, -2.7, 7.8], ["y", 32, 24, -3, 10], ["y", 53.5, 11, -2, 9],
                              ["x", 10.25, 16.5, -0.5, 15.5], ["x", 29, 16, -0.5, 18], ["x", 47, 16, -0.5, 18]] :
        pi_ports == "pi4"  ? [["y", 11.2, 13.5, -2.7, 7.8], ["y", 32.75, 26.5, -2.7, 7.8], ["y", 54, 11, -2, 9],
                              ["x", 9, 16, -0.5, 18], ["x", 27, 16, -0.5, 18], ["x", 45.75, 16.5, -0.5, 15.5]] :
                             [["y", 11.2, 13.5, -2.7, 7.8], ["y", 32.5, 26.5, -2.7, 7.8],
                              ["x", 10.25, 16.5, -0.5, 15.5], ["x", 29.1, 16, -0.5, 18], ["x", 47, 16, -0.5, 18]];
PORT_Z = T + 5 + 1.5;                             // the board's top face
PORT_TOP = len(PORTS) == 0 ? 0 : max([for (q = PORTS) q[4]]) + 6.5;
module port_cut(q) {                              // flat bottom, corners sloped at the top so only the middle bridges
    w = q[2]; h = q[4] - q[3]; c = min(2.5, h / 3);
    along = q[1] - (q[0] == "x" ? BOARD[1] : BOARD[0]) / 2;
    translate(q[0] == "x" ? [IX / 2 + T / 2, along, PORT_Z + q[3]] : [along, -IY / 2 - T / 2, PORT_Z + q[3]])
        rotate([90, 0, q[0] == "x" ? 90 : 0]) linear_extrude(T + 2, center = true)
            polygon([[-w / 2, 0], [w / 2, 0], [w / 2, h - c], [w / 2 - c, h], [-w / 2 + c, h], [-w / 2, h - c]]);
}

echo(enclosure_type == "project_box"
    ? str("[SPEC] Project box  |  Inside: ", IX, "×", IY, "×", IZ, " mm  |  Outside with lid: ", OX + (mounting_ears ? 22 : 0), "×", OY, "×", IZ + 2*T, " mm",
          pcb_standoffs ? (UNO ? "  |  Board screws: M3, Arduino Uno pattern" : str("  |  Board screws: ", PCB[4], ", ", PCB[0], "×", PCB[1], " mm apart")) : "")
    : str("[SPEC] Clip for 35 mm DIN rail, ", din_width, " mm wide  |  Two M3 screws ", din_hole_span, " mm apart go through your device's back into the clip"));
if (enclosure_type == "project_box") {
    if (CABLE_D > IZ - 4)
        echo(str("[SPEC] WARNING: The Ø", CABLE_D, " mm cable hole is too big for a ", IZ, " mm high box. Make the box at least ", ceil(CABLE_D + 4), " mm high inside."));
    if (pcb_standoffs && UNO && (IX < 84 || IY < 68.5)) echo("[SPEC] WARNING: The Arduino Uno needs a box at least 84 × 68.5 mm inside.");
    else if (pcb_standoffs && !UNO && (PCB[0] / 2 + abs(PCB[2]) + STAND_D / 2 > IX / 2 || PCB[1] / 2 + STAND_D / 2 > IY / 2))
        echo("[SPEC] WARNING: The standoffs don't fit inside this box. Make the box bigger or the board hole spacing smaller.");
    else if (pcb_standoffs && (PCB_PAT == "pi" || PCB_PAT == "pi_zero") && board_room < 12)
        echo(str("[SPEC] WARNING: The board hits the corner posts that hold the lid. Make the box at least ", BOARD[0] + 12, " × ", BOARD[1] + 12, " mm inside."));
    if (len(PORTS) > 0) {
        echo(UNO ? "[SPEC] Openings for the Uno's USB and power plugs, in the wall across from the cable hole."
                 : "[SPEC] Openings for the Pi's plugs: put the SD-card end toward the cable hole. The SD card comes out with the board.");
        if (PORT_TOP > IZ - 3) echo(str("[SPEC] WARNING: The box is too low for the plugs. Make it at least ", ceil(PORT_TOP + 3), " mm high inside."));
    } else if (pi_ports != "none" && pcb_standoffs && pcb_pattern != "custom")
        echo(str("[SPEC] WARNING: No openings were cut: the standoffs aren't set up for this board. Pick the ", pi_ports == "uno" ? "Arduino Uno R3" : pi_ports == "zero" ? "Raspberry Pi Zero" : "Raspberry Pi 3 / 4 / 5", " hole pattern."));
    else if (PCB_PAT == "pi" || PCB_PAT == "pi_zero")
        if (pcb_standoffs) echo("[SPEC] No openings for the Pi's plugs: choose your Pi under Board Openings, or run cables through the cable hole.");
}

module teardrop_cut(d, h) teardrop(d = d, h = h, cap_h = d / 2);

if (enclosure_type == "project_box") {
    if ((render_part == "both" || render_part == "base") && color_part != "Text") {
        bx = (render_part == "both") ? -(OX/2 + 8) : 0;
        translate([bx, 0, 0]) {
            difference() {
                union() {
                    cuboid([OX, OY, IZ + T], rounding = 4, edges = "Z", anchor = BOTTOM);
                    if (mounting_ears) {
                        difference() {
                            cuboid([OX + 22, 16, T * 1.5], rounding = 3, edges = "Z", anchor = BOTTOM);
                            for (sx = [-(OX/2 + 6), (OX/2 + 6)])
                                translate([sx, 0, -0.1]) cylinder(d = 4.2, h = T * 3);
                        }
                    }
                }
                // Hollow interior
                up(T)
                    cuboid([IX, IY, IZ + 2], rounding = 2, edges = "Z", anchor = BOTTOM);

                // Side Cooling Vents
                if (cooling_vents) {
                    for (vx = [-IX*0.28 : 6 : IX*0.28])
                        translate([vx, len(PORTS) > 0 ? OY / 2 : 0, T + IZ * 0.45])      // the plug side keeps a solid wall
                            cuboid([2.4, len(PORTS) > 0 ? 2 * T + 4 : OY + 4, IZ * 0.55], rounding = 1, edges = "Y");
                }
                for (q = PORTS) port_cut(q);
                // Cable Gland Hole on -X End Wall
                if (CABLE_D > 0) {
                    translate([-OX/2, 0, T + IZ/2])
                        rotate(90)
                            teardrop_cut(CABLE_D, T * 4);
                }
            }
            // 4 corner posts for the lid screws (M3, cut their own thread in a 2.7 mm hole)
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * (IX/2 - BOSS_IN), sy * (IY/2 - BOSS_IN), T - 0.5])
                    difference() {
                        cylinder(d = BOSS_D, h = IZ + 0.5, anchor = BOTTOM);
                        translate([0, 0, IZ + 0.5 - 12]) cylinder(d = 2.7, h = 13);
                    }
            // Circuit board standoffs, 5 mm tall
            if (pcb_standoffs)
                for (h = STANDS) translate([h[0], h[1], T - 0.5])
                        difference() {
                            cylinder(d = STAND_D, h = 5.5, anchor = BOTTOM);
                            translate([0, 0, 0.5]) cylinder(d = PCB[3], h = 6, anchor = BOTTOM);
                        }
        }
    }

    if (render_part == "both" || render_part == "lid") {
        lx = (render_part == "both") ? (OX/2 + 8) : 0;
        translate([lx, 0, 0]) hf_apply_text(LID_HAS_TEXT ? lid_text_style : "none", lid_text_depth, 0, color_part) {
            difference() {
                union() {
                    cuboid([OX, OY, T], rounding = 4, edges = "Z", anchor = BOTTOM);
                    // Lip that drops inside the walls and centers the lid; its corners are cut away around the screw posts
                    up(T - 0.5) difference() {
                        cuboid([IX - 0.5, IY - 0.5, 2.9], rounding = 1.8, edges = "Z", anchor = BOTTOM);
                        for (sx = [-1, 1], sy = [-1, 1])
                            translate([sx * IX/2, sy * IY/2, 0.5]) cuboid([2 * LIP_ROOM, 2 * LIP_ROOM, 6], anchor = BOTTOM);
                    }
                }
                up(T)
                    cuboid([IX - 10, IY - 10, 4], rounding = 1.5, edges = "Z", anchor = BOTTOM);
                // 4 Corner M3 Countersunk Lid Screw Holes
                for (sx = [-IX/2 + 3.5, IX/2 - 3.5])
                    for (sy = [-IY/2 + 3.5, IY/2 - 3.5])
                        translate([sx, sy, -0.1]) {
                            cylinder(d = 3.4, h = T + 4);
                            cylinder(d1 = 6.4, d2 = 3.4, h = 1.8);
                        }
                if (cooling_vents) {
                    // with lid text, the vents move to the lower half and the text takes the upper half
                    for (vx = [-IX*0.28 : 6 : IX*0.28])
                        translate([vx, LID_HAS_TEXT ? -IY * 0.18 : 0, T/2])
                            cuboid([2.4, LID_HAS_TEXT ? IY * 0.3 : IY * 0.65, T + 4]);
                }
            }
            // the text art: upper half of the lid if there are vents, otherwise the middle
            translate([0, cooling_vents ? IY * 0.2 : 0]) hf_art_2d(LID_LINES, IX - 12, cooling_vents ? IY * 0.32 : IY * 0.6, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, icon_top, icon_bottom, 0, logo_path);
        }
    }

} else if (enclosure_type == "din_clip") {
    // Clip for 35 mm top-hat rail (EN 60715), drawn from the side and printed standing on that side.
    // X runs across the rail (its edges are at +-17.5), Y points from your device toward the rail.
    // Hang the fixed hook (+X) on the rail's edge, then push the other side on: the latch springs outward
    // and snaps behind the opposite edge. Pull the tab with a finger or a screwdriver to release it.
    difference() {
        linear_extrude(height = din_width) {
            // solid plate, with the fixed hook at +X
            translate([DC_ROOT, 0]) square([DC_END - DC_ROOT, DC_T]);
            polygon([[17.8, DC_T - 1], [22, DC_T - 1], [22, DC_T + 4], [17.0, DC_T + 4], [15.2, DC_T + 1.6], [17.8, DC_T + 1.6]]);
            // rail rest over the spring
            translate([-17.0, 5.0]) square([17.0 + DC_ROOT + 1, DC_T - 5.0]);
            // the spring: a thin floor and an upright leg with the latch nose and the release tab
            offset(r = -0.8) offset(r = 0.8) {
                translate([-20.2, 1.2]) square([20.2 + DC_ROOT + 1, 2.0]);
                translate([-20.2, 1.2]) square([2.2, DC_T + 3]);
            }
            polygon([[-20.2, DC_T + 1.6], [-16.0, DC_T + 1.6], [-18.4, DC_T + 5], [-24, DC_T + 5], [-24, DC_T + 3], [-20.2, DC_T + 3]]);
        }
        // Two blind holes from the device side (M3 screws cut their own thread)
        for (hx = [DC_H1, DC_H1 + din_hole_span])
            translate([hx, 0, din_width / 2]) teardrop(d = 2.7, h = 2 * (DC_T - 1), cap_h = 1.5);
    }
}

// ---- shopping list
if (enclosure_type == "project_box") {
    if (render_part != "base") echo(str("[BOM] 4|M3 × 8 mm countersunk screw (lid)|buy|Cuts its own thread in the corner posts|", "|"));
    if (pcb_standoffs && render_part != "lid") echo(str("[BOM] 4|", PCB[4], " × 6 mm screw (circuit board)|buy|Cuts its own thread in the standoffs|", "|"));
    if (mounting_ears && render_part != "lid") echo(str("[BOM] 2|#6 / M3.5 pan-head screw (mounting ears)|buy||", "|"));
} else {
    echo(str("[BOM] 2|M3 screw, 5 mm longer than your device's back is thick|buy|Go through your device into the clip, ", din_hole_span, " mm apart|", "|"));
}
if (hf_two_color(lid_text_style, LID_HAS_TEXT)) echo("[COLORS] Base,Text");
if (LID_HAS_TEXT) echo(str("[SPEC] Lid text: ", lid_text_style == "face_down" ? "flush two-color on the outside face (prints text-first on the bed; give the Text part your second filament)" : "engraved into the outside face", ", ", lid_text_depth, " mm deep"));
