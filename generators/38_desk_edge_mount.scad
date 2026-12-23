// @title Desk Edge Mount (Swivel Plugs, Camera Bolts & Accessory Plates)
// @group Brackets, Clamps & Mounts
// =====================================================================
//  38_DESK_EDGE_MOUNT.SCAD — Clamp-On Mount for the Front or Side Edge of a Desk
//  Holds anything that mounts by a swivel plug (clip fans, lamps, lights and other
//  clip-on accessories: their plug goes up through a plate and screws into the
//  device from below), a camera or gadget on a 1/4"-20 (or metric) bolt, or
//  anything screwed to a two-hole plate. The plate sits over the desk (the
//  weight presses straight down) or out
//  past the edge. A short lower jaw reaches under the desk only as far as the
//  frame rail allows and locks with a self-locking 1:10 sliding wedge (no
//  hardware), or a big printed thumb bolt where there's room under the desk.
//  Printed on its side: no supports.
// =====================================================================

/* [1. Desk] */
// Measure In [mm:Millimeters, inch:Inches]
units = "mm";

// Desk Top Thickness (mm) — Measure Right at the Edge [10:0.1:60] @show_if(units=mm)
desk_thickness = 16.3;

// Desk Top Thickness (Inch) [0.375:0.0625:2.375] @show_if(units=inch)
desk_thickness_in = 0.625;

// Room Under the Desk (mm) — From the Edge Back to the First Frame Rail or Apron (Measure Under the Top) [6:0.1:80] @show_if(units=mm)
under_room = 9;

// Room Under the Desk (Inch) — From the Edge Back to the First Frame Rail or Apron [0.25:0.03125:3] @show_if(units=inch)
under_room_in = 0.375;

/* [2. Clamp] */
// How It Locks On [wedge:Sliding Wedge (No Hardware — Self-Locking 1:10 Taper, Fits Tight Spaces), bolt:Big Printed Thumb Bolt + Captive Nut (Needs ~20–30 mm of Room Under the Desk)]
clamp_lock = "wedge";

// Thumb Bolt Size [M10:M10, 3/8-16:3/8"-16, M12:M12, 1/2-13:1/2"-13] @show_if(clamp_lock=bolt)
bolt_size = "M10";

// Thumb Bolt Head [knurled:Thumb Screw (Knurled Wheel — Tighten by Hand), hex:Hex Head (Wrench), socket:Socket Head (Allen Key)] @show_if(clamp_lock=bolt)
bolt_head = "knurled";

// Clamp Width Along the Desk Edge (Wider Holds Steadier) [40:40 mm (~1-9/16"), 50:50 mm (~2"), 60:60 mm (~2-3/8"), 75:75 mm (~3")]
clamp_width = 50;

// Base Length on the Desk — How Far It Reaches Back Over the Top [0:Auto (Just Past the Mount), 40:40 mm (~1-9/16"), 60:60 mm (~2-3/8"), 80:80 mm (~3-1/8"), 100:100 mm (~4"), 120:120 mm (~4-3/4")]
base_depth = 0;

/* [3. Mount] */
// What Mounts On It [plug:Swivel Plug Through a Hole (Clip-On Fans, Lamps, Lights… — the Plug Screws Up Into the Device), bolt:Camera / Accessory Bolt Sticking Up (1/4"-20 Tripod Thread and Others), holes:Plate With Two Screw Holes]
mount_type = "plug";

// Where the Mount Sits [over:Over the Desk (Strongest — the Weight Presses Straight Down), out:Out Past the Desk Edge (Leverage Pries the Clamp — Light Things Only)]
mount_pos = "over";

// Plate Thickness (mm) — the Original Clip's Plate Thickness for a Swivel Plug [3:0.5:10]
plate_t = 5;

// Hole for the Swivel Plug (mm) — Measure the Hole in the Original Clip [6:0.5:40] @show_if(mount_type=plug)
plug_hole = 18;

// Plug Flange Diameter (mm) — the Wide Disc Under the Plate; Sizes the Pocket [10:0.5:70] @show_if(mount_type=plug)
plug_flange = 38;

// Bolt [1/4-20:1/4"-20 (Camera Tripod Thread), 3/8-16:3/8"-16 (Big Tripod / Mic Stand), M5:M5, M6:M6, M8:M8] @show_if(mount_type=bolt)
mount_bolt = "1/4-20";

// How Far the Bolt Sticks Up Above Its Nut [6:6 mm (~1/4") — Camera Mounts, 10:10 mm (~3/8"), 13:13 mm (~1/2"), 19:19 mm (~3/4")] @show_if(mount_type=bolt)
stud_len = 6;

// Screw Size [M3:M3, M4:M4, 6:#6, 8:#8] @show_if(mount_type=holes)
hole_size = "M4";

// Screw Hole Spacing (mm) — Center to Center, Across the Desk Edge [10:1:100] @show_if(mount_type=holes)
hole_spacing = 30;

// Pocket Height Under the Plate (mm) — Room for the Plug's Flange or the Screw Heads [3:0.5:30] @show_if(mount_pos=over)
pocket_h = 10;

// Screwdriver Hole Through the Base (mm) — Under the Plug, for Its Screw and the Driver [6:0.5:24] @show_if(mount_pos=over, mount_type=plug)
access_d = 12;

// Size of What Sits on the Plate (mm) — the Device's Swivel Hub or Foot; the Plate Is at Least This Wide [20:1:100]
hub_d = 45;

/* [4. Swivel Plug] */
// Swivel Plug [print:Print a New Swivel Plug (Copy of the Original — Measure It Below), original:Use the Device's Original Plug] @show_if(mount_type=plug)
plug_print = "print";

// Plug Flange Thickness (mm) — the Wide Disc Under the Plate [1.5:0.5:8] @show_if(mount_type=plug)
plug_flange_t = 3;

// Plug Post Height (mm) — From the Underside of the Flange to the Top of the Post [3:0.5:40] @show_if(mount_type=plug)
plug_post_h = 13;

// Key Pocket in the Top of the Post, Width (mm) — for the Rectangular Boss in the Device's Hub (0 = None) [0:0.5:20] @show_if(mount_type=plug)
plug_key_w = 8;

// Key Pocket Length (mm) [0:0.5:20] @show_if(mount_type=plug)
plug_key_l = 12;

// Key Pocket Depth (mm) [0:0.5:20] @show_if(mount_type=plug)
plug_key_d = 5;

// Device Screw Size (mm) — Its Thread Diameter; It Passes Through the Plug and Threads Into the Device [2:0.5:6] @show_if(mount_type=plug)
plug_screw_d = 4;

// Device Screw Head Diameter (mm) — Recessed Into the Underside of the Flange [4:0.5:12] @show_if(mount_type=plug)
plug_screw_head = 8;

/* [5. Parts] */
// Which Part(s) to Print [all:Everything, clamp:Clamp Only, lock:Wedge (or Bolt Pad) Only, plug:Swivel Plug Only]
parts = "all";

/* [6. Fit] */
// Wedge Slide Clearance (mm per Side) — in Its Dovetail Track [0.15:0.15 mm (Snug), 0.25:0.25 mm (Default), 0.35:0.35 mm (Free)] @fit(free) @show_if(clamp_lock=wedge)
slide_clear = 0.25;

// Swivel Plug in Its Hole (mm, on the Diameter) — How Freely the Device Turns [0.2:0.2 mm (Firm), 0.4:0.4 mm (Default), 0.6:0.6 mm (Free)] @fit(free)
plug_clear = 0.4;

/* [Hidden] */
_asm = "";        // check mode: "clamp", "wedge", "desk", "rail", "pad", "nut", "bolt" in the in-use position
$fn = 96;
eps = 0.01;
BIG = 1000;

// ---------------------------------------------------------------------
// Inputs in mm
// ---------------------------------------------------------------------
IN    = units == "inch";
T     = IN ? desk_thickness_in * 25.4 : desk_thickness;
ROOM  = IN ? under_room_in * 25.4 : under_room;
WEDGE = clamp_lock == "wedge";
OUT   = mount_pos == "out";
PLUG  = mount_type == "plug";
MBOLT = mount_type == "bolt";
HOLES = mount_type == "holes";
function fmt(x) = round(x * 10) / 10;
function inch(x) = round(x / 25.4 * 100) / 100;

// Mount hardware: [name, diameter, nut across flats, nut height, socket head Ø]
MB_T = [["1/4-20", 6.35, 11.11, 5.56, 9.53], ["3/8-16", 9.53, 14.29, 8.33, 14.29], ["M5", 5, 8, 4, 8.5], ["M6", 6, 10, 5, 10], ["M8", 8, 13, 6.5, 13]];
MB = [for (b = MB_T) if (b[0] == mount_bolt) b][0];
// Screws for the two-hole plate: [name, clearance hole, head Ø]
HS_T = [["M3", 3.4, 5.5], ["M4", 4.5, 7], ["6", 3.7, 5.7], ["8", 4.4, 7]];
HSZ = [for (h = HS_T) if (h[0] == hole_size) h][0];
HOLE_NAME = hole_size == "6" ? "#6" : hole_size == "8" ? "#8" : hole_size;

// ---------------------------------------------------------------------
// Frame (in use): x = from the desk's edge face (x = 0) back into the desk (+) / out in front (−),
// y = up, desk top at y = 0 (underside at y = −T), z = along the desk edge, 0 … WC.
// Printed as drawn: z (along the desk edge) is up, so every layer holds the whole C shape.
// ---------------------------------------------------------------------
SP_T   = 7;            // front spine
BASE_T = 5;            // base / top jaw on the desk
WALL_W = 5;            // side walls of the pocket under a raised plate
PT     = plate_t;

// What has to fit under the plate (Ø), and how far apart the mount points are
POCKET_D = PLUG ? plug_flange : MBOLT ? MB[4] + 4 : HSZ[2] + 4;
SPAN     = HOLES ? hole_spacing : 0;
// clamp width: the pocket walls either side of what's under the plate (a plate out front just needs a margin), and the hub on top
WC_MIN = max(36, POCKET_D + (OUT ? 4 : 2 * WALL_W + 1), hub_d, WEDGE ? 36 : 40);
WC = max(clamp_width, WC_MIN);
wc_bumped = WC > clamp_width + 0.01;
CZ = WC / 2;
PR = WC / 2;           // plate end: round, the full width of the clamp

// ---------------------------------------------------------------------
// Lower jaw and lock
// ---------------------------------------------------------------------
// Wedge: 1:10 ramp rising along the desk edge, a flat-topped wedge rides it in a dovetail track.
W_S  = 0.1;
W_L  = max(16, round(WC * 0.48));                         // wedge length on the ramp
W_TRV = WC - W_L;                                         // travel
W_T0 = 3;                                                 // wedge thickness at its thin end
W_NOM = W_TRV / 2;                                        // nominal: middle of its travel
Y0   = -T - W_T0 - W_S * (W_L + W_NOM);                   // ramp height at z = 0 (rises toward z = WC)
function ramp_y(z) = Y0 + W_S * z;
W_HL = W_TRV + 6;                                         // handle, so the tab is still outside the clamp at full travel
W_TAB = 5;
CH0  = 0.4;                                               // channel starts just behind the spine's inner face
REACH_MIN_W = 6.6;
// Bolt: [size, Ø, nut across flats, nut height]
BT_T = [["M10", 10, 16, 8.4], ["3/8-16", 9.525, 14.29, 8.33], ["M12", 12, 18, 10.8], ["1/2-13", 12.7, 19.05, 11.11]];
BR = [for (b = BT_T) if (b[0] == bolt_size) b][0];
BOLT_D = BR[1]; NUT_AF = BR[2] + 0.4; NUT_H = BR[3] + 0.3; NUT_AC = NUT_AF / cos(30);
PP_H = 6; BOLT_PROT = 6; LIP = 5;
BOLT_X = NUT_AF / 2 + 0.8;                                // the nut drops in from above, beside the spine
PP_D = min(round(BOLT_D * 1.7), 2 * BOLT_X - 1);
REACH_MIN_B = BOLT_X + NUT_AF / 2 + 3;

REACH0 = ROOM - 0.7;                                      // stop 0.7 mm short of the rail
REACH  = max(REACH0, WEDGE ? REACH_MIN_W : REACH_MIN_B);
reach_bumped = REACH > REACH0 + 0.01;
W_W  = REACH - 0.3 - CH0;                                 // wedge width
DT_TOP = min(3, W_W - 2.6); DT_BOT = DT_TOP + 1.4; DT_D = 2; DT_X = CH0 + W_W / 2;

Y_BI  = -T - PP_H - BOLT_PROT;                            // bolt jaw's inner face
Y_BOT = WEDGE ? Y0 - 10 : Y_BI - NUT_H - LIP;
JAW_TOP_MAX = WEDGE ? ramp_y(WC) : Y_BI;
BOLT_Z = CZ;

// Mount points along x (first one nearest the edge) and the plate end's center
// Over the desk, the screw goes in from below through a hole in the base, so the first mount point sits back
// past the lower jaw (which is under the base, as far as the room under the desk): the driver needs a clear path
ACC_D = PLUG ? access_d : MBOLT ? max(access_d, MB[4] + 1.5) : HSZ[2] + 1.5;   // driver (and screw head) goes through
M_IN_SPINE = POCKET_D / 2 + 2;                           // clear of the spine
M_IN_JAW   = REACH + ACC_D / 2 + 2;                      // driver clears the lower jaw
M_IN  = max(M_IN_SPINE, M_IN_JAW);
moved_back = !OUT && M_IN_JAW > M_IN_SPINE + 0.01;
M_OUT = -(SP_T + POCKET_D / 2 + 2);                       // out past the edge: clear of the spine
MX    = OUT ? M_OUT - SPAN / 2 : M_IN + SPAN / 2;         // middle of the mount
M_PTS = HOLES ? [MX - SPAN / 2, MX + SPAN / 2] : [MX];
PEX   = OUT ? MX - SPAN / 2 : MX + SPAN / 2;              // plate end circle center (outermost point)

// Raised plate over the desk
PH  = pocket_h;
PY0 = OUT ? 0 : BASE_T + PH;                              // plate underside
PY1 = PY0 + PT;                                           // plate top
TOP = max(PY1, BASE_T);
BASE_AUTO = OUT ? 30 : PEX + PR + 6;
BASE_L = base_depth == 0 ? BASE_AUTO : max(base_depth, OUT ? 20 : PEX + PR + 2);
base_bumped = base_depth > 0 && BASE_L > base_depth + 0.01;
WALL_L = OUT ? 0 : PEX;                                   // side walls run back to the plate end's center


// ---------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------
module hf_rnd(r) { offset(r = r) offset(delta = -r) children(); }
module hf_slab(x0, x1, y0, y1, z) { translate([x0, y0, z]) cube([x1 - x0, y1 - y0, eps]); }
// (x, z) outline extruded along y from y0 to y1
module hf_xz(y0, y1) { multmatrix([[1, 0, 0, 0], [0, 0, 1, y0], [0, 1, 0, 0]]) linear_extrude(y1 - y0) children(); }
// 45° tangent peak on a circle (dir 1: toward +z, −1: toward −z), its tip pulled 6% further out
// so the flanks are a touch steeper than 45° (an exact 45° face counts as an overhang after rounding)
module hf_peak(r, x, z, dir) {
    k = r / sqrt(2);
    polygon([[x - k, z + dir * k], [x + k, z + dir * k], [x, z + dir * r * sqrt(2) * 1.06]]);
}
// teardrop in the (x, z) plane, point toward +z (up as printed), trimmed `trim` mm above the circle
module hf_tear(d, x, z, trim = 1) {
    intersection() {
        union() { translate([x, z]) circle(d = d); hf_peak(d / 2, x, z, 1); }
        translate([x - d, z - d]) square([2 * d, 1.5 * d + trim]);
    }
}
// plate end: round, with a 45° flank down to z = 0 (the bed) so it needs no support
module hf_plate_end(x) {
    intersection() {
        union() { translate([x, CZ]) circle(r = PR); hf_peak(PR, x, CZ, -1); }
        translate([x - 2 * PR, 0]) square([4 * PR, WC]);
    }
}

// ---------------------------------------------------------------------
// Clamp body
// ---------------------------------------------------------------------
module c_profile() {         // C shape, cut through the middle of the clamp (no pocket walls)
    hf_rnd(1.5) union() {
        translate([-SP_T, Y_BOT]) square([SP_T, TOP - Y_BOT]);                      // spine
        translate([0, 0]) square([BASE_L, BASE_T]);                                  // base on the desk
        translate([-SP_T, Y_BOT]) square([SP_T + REACH, JAW_TOP_MAX - Y_BOT]);     // lower jaw (ramp cut later)
        if (OUT) translate([PEX, 0]) square([-PEX - SP_T + 1, PT]);                 // plate out front
        else     translate([-SP_T, PY0]) square([SP_T + PEX, PT]);                  // raised plate
    }
}
module wall_profile() {      // pocket side walls: the pocket filled in, back to the plate end's center
    hf_rnd(1.5) union() { translate([-SP_T, 0]) square([SP_T + WALL_L, PY1]); }
}

module clamp_raw() {
    difference() {
        union() {
            linear_extrude(WC) c_profile();
            if (!OUT) for (z0 = [0, WC - WALL_W]) translate([0, 0, z0]) linear_extrude(WALL_W) wall_profile();
            hf_xz(PY0, PY1) hf_plate_end(PEX);
        }
        // the desk: keep its slot clear, with a round relief in the top inside corner (any desk edge seats)
        translate([0, -T, -1]) cube([BIG, T, WC + 2]);
        translate([0, 0, -1]) cylinder(r = 1.2, h = WC + 2, $fn = 24);
    }
}

module lower_jaw_cuts() {
    if (WEDGE) {
        // 1:10 ramp across the jaw, rising toward z = WC
        hull() { hf_slab(0, REACH + 5, ramp_y(-1), -T + eps, -1); hf_slab(0, REACH + 5, ramp_y(WC + 1), -T + eps, WC + 1); }
        // dovetail track (narrow at the surface, wide below), so the wedge can't lift out
        hull() for (z = [-1, WC + 1]) translate([0, ramp_y(z), z]) linear_extrude(eps)
            polygon([[DT_X - DT_TOP / 2, 0.3], [DT_X - DT_BOT / 2, -DT_D], [DT_X + DT_BOT / 2, -DT_D], [DT_X + DT_TOP / 2, 0.3]]);
    } else {
        // captive nut pocket (corners up, 45° peak so its ceiling prints), dropped in from above, and a teardrop bolt hole
        hx = [for (t = [0 : 60 : 300]) [BOLT_X + NUT_AC / 2 * sin(t), BOLT_Z + NUT_AC / 2 * cos(t)]];
        peak = [[BOLT_X - NUT_AF / 2, BOLT_Z + NUT_AC / 4], [BOLT_X + NUT_AF / 2, BOLT_Z + NUT_AC / 4], [BOLT_X, BOLT_Z + NUT_AC / 4 + NUT_AF / 2]];
        rb = BOLT_D / 2 + 0.6;
        hf_xz(Y_BI - NUT_H, Y_BI + 1) union() { polygon(hx); polygon(peak); }
        hf_xz(Y_BOT - 1, Y_BI - NUT_H + eps) union() { translate([BOLT_X, BOLT_Z]) circle(r = rb); translate([BOLT_X, BOLT_Z]) rotate(45) square(rb); }
    }
}

module mount_cuts() {
    for (mx = M_PTS) {
        hd = PLUG ? plug_hole : MBOLT ? MB[1] + 0.5 : HSZ[1];
        hf_xz(PY0 - 1, PY1 + 1) hf_tear(hd, mx, CZ, 0.8);                    // through the plate
        if (!OUT) hf_xz(-1, BASE_T + 1) hf_tear(ACC_D, mx, CZ, 1);           // screwdriver hole through the base
    }
}

module clamp() { difference() { clamp_raw(); lower_jaw_cuts(); mount_cuts(); } }

// ---------------------------------------------------------------------
// Wedge (in use, at the start of its travel) and bolt pressure pad
// ---------------------------------------------------------------------
W_TOP = ramp_y(W_L) + W_T0;                // flat top at the start of travel (rises W_S per mm it slides)
module lock_wedge_inuse() {
    c = slide_clear;
    x0 = CH0; x1 = CH0 + W_W;
    union() {
        // tapered body on the ramp; its thin end chamfered so it starts into the jaw easily
        difference() {
            hull() { hf_slab(x0, x1, ramp_y(0), W_TOP, 0); hf_slab(x0, x1, ramp_y(W_L), W_TOP, W_L - eps); }
            translate([0, ramp_y(W_L), W_L]) rotate([45, 0, 0]) translate([-1, -1.5, -1.5]) cube([BIG, 3, 3]);
        }
        // dovetail tongue under it
        hull() for (z = [0.8, W_L - 2.6]) translate([0, ramp_y(z), z]) linear_extrude(eps)
            polygon([[DT_X - DT_TOP / 2 + c, 0.5], [DT_X - DT_BOT / 2 + c, -DT_D + c], [DT_X + DT_BOT / 2 - c, -DT_D + c], [DT_X + DT_TOP / 2 - c, 0.5]]);
        // handle and thumb tab, hanging down past the end of the clamp
        translate([x0, ramp_y(0), -W_HL]) cube([W_W, W_TOP - ramp_y(0), W_HL + eps]);
        translate([x0, Y_BOT + 1, -W_HL]) cube([W_W, W_TOP - Y_BOT - 1, W_TAB]);
    }
}
// printed desk face down: in-use +y goes to −z
module lock_wedge() { rotate([-90, 0, 0]) translate([-CH0, -W_TOP, W_HL]) lock_wedge_inuse(); }

module pressure_pad() {
    difference() {
        cylinder(d = PP_D, h = PP_H);
        translate([0, 0, PP_H - 3]) cylinder(d = BOLT_D + 1, h = 4);    // socket for the bolt tip, opens upward as printed
    }
}

// ---------------------------------------------------------------------
// Swivel plug: a copy of the device's own plug. The flange sits in the pocket under the plate, the post goes up
// through the hole into the device's hub, and the device's screw goes up through it from below into the device.
// Printed flange down; the screw head's recess has a 45° roof so it needs no support. No fillet at the post:
// the flange has to seat flat against the plate's underside.
// ---------------------------------------------------------------------
PRINT_PLUG = PLUG && plug_print == "print";
PG_FL_D  = plug_flange - 1;                      // a little smaller than the pocket it sits in
PG_FL_T  = plug_flange_t;
PG_POST_D = plug_hole - plug_clear;
PG_H     = max(plug_post_h, PG_FL_T + 1);
PG_SCR   = plug_screw_d + 0.4;                   // clearance: it threads into the device, not the plug
PG_HEAD  = max(plug_screw_head + 0.6, PG_SCR + 1);
PG_KEY   = plug_key_w > 0 && plug_key_l > 0 && plug_key_d > 0;
PG_KEY_D = PG_KEY ? min(plug_key_d, PG_H - 3) : 0;
PG_FLOOR = 2.5;                                  // solid floor between the head recess and the key pocket
PG_HEAD_DEPTH = max(0, PG_H - PG_KEY_D - PG_FLOOR - (PG_HEAD - PG_SCR) / 2);
module swivel_plug() {
    difference() {
        union() {
            cylinder(d = PG_FL_D, h = PG_FL_T);
            cylinder(d = PG_POST_D, h = PG_H);
        }
        translate([0, 0, -1]) cylinder(d = PG_SCR, h = PG_H + 2, $fn = 48);                    // screw
        // screw head recess from below, 45° roof up to the screw hole
        rotate_extrude($fn = 48) polygon([[0, -1], [PG_HEAD / 2, -1], [PG_HEAD / 2, PG_HEAD_DEPTH],
                                          [PG_SCR / 2 - 0.1, PG_HEAD_DEPTH + (PG_HEAD - PG_SCR) / 2 * 1.12], [0, PG_HEAD_DEPTH + (PG_HEAD - PG_SCR) / 2 * 1.12]]);
        // key pocket for the boss in the device's hub
        if (PG_KEY) translate([-plug_key_w / 2, -plug_key_l / 2, PG_H - PG_KEY_D]) cube([plug_key_w, plug_key_l, PG_KEY_D + 1]);
        // light chamfer on the post top so it starts into the hole
        translate([0, 0, PG_H - 0.6]) difference() { cylinder(d = PG_POST_D + 2, h = 1); cylinder(d1 = PG_POST_D, d2 = PG_POST_D - 1.2, h = 0.6); }
    }
}

// ---------------------------------------------------------------------
// Messages
// ---------------------------------------------------------------------
MOUNT_TXT = PLUG ? str("swivel-plug plate (", plug_hole, " mm hole, ", PT, " mm thick)")
          : MBOLT ? str(mount_bolt == "1/4-20" ? "1/4\"-20" : mount_bolt == "3/8-16" ? "3/8\"-16" : mount_bolt, " bolt sticking up ", stud_len, " mm")
          : str("two-hole plate (", HOLE_NAME, " screws, ", hole_spacing, " mm apart)");
HEAD_TXT = bolt_head == "hex" ? "hex-head" : bolt_head == "socket" ? "socket-head" : "thumb-screw";
LOCK_TXT = WEDGE ? str("sliding wedge (1:10, ±", fmt(W_S * W_NOM), " mm take-up)") : str(bolt_size, " printed ", HEAD_TXT, " bolt + captive nut");
echo(str("[SPEC] Desk ", fmt(T), " mm (", inch(T), "\") | reaches ", fmt(REACH), " mm (", inch(REACH), "\") under the desk",
         " | Locks with: ", LOCK_TXT, " | Clamp ", fmt(WC), " mm (", inch(WC), "\") wide, base ", fmt(BASE_L), " mm (", inch(BASE_L), "\") on the desk"));
echo(str("[SPEC] Mount: ", MOUNT_TXT, OUT ? str(", ", fmt(-MX), " mm out in front of the desk edge")
         : str(", ", fmt(MX), " mm back from the edge, plate top ", fmt(PY1), " mm (", inch(PY1), "\") above the desk, ", PH, " mm pocket under it")));
echo(str("[SPEC] Print as placed, on its side — no supports needed.", OUT ? "" : str(" The pocket's far side wall bridges ", fmt(PH), " mm between the base and the plate; the holes have small flat-topped peaks that bridge.")));
if (PLUG && !OUT) echo("[SPEC] Fitting the device: with the clamp OFF the desk, slide the plug into the pocket from the back, up through the hole, set the device on it and drive its screw up through the hole in the base. Then slide the clamp onto the desk and lock it. (The desk covers the screwdriver hole once it's on.)");
if (PLUG && OUT) echo("[SPEC] Fitting the device: push the plug up through the hole from underneath, set the device on it and drive its screw up from below.");
if (MBOLT) echo(str("[SPEC] Bolt: push it up through the plate from underneath", OUT ? "" : " (through the hole in the base, with the clamp off the desk)", ", run the nut down tight on top, then screw your device onto the part sticking up and lock it against the nut."));
if (HOLES) echo(str("[SPEC] Screws: go up through the plate into the device's base from underneath", OUT ? "." : " — with the clamp off the desk, pass each screw and the driver through the holes in the base."));
if (WEDGE) echo(str("[SPEC] Wedge: slide the clamp on, push the wedge into the track from the end, thin end first, then push the tab to tighten; it holds itself (1:10 taper). Fits ", fmt(T - W_S * W_NOM), "–", fmt(T + W_S * W_NOM), " mm (", inch(T - W_S * W_NOM), "–", inch(T + W_S * W_NOM), "\") desks. Pull the tab back to release."));
else echo(str("[SPEC] Bolt: the ", bolt_size, " ", HEAD_TXT, " bolt, its nut and washer come from Fasteners, on this plate (or listed to print separately if you turned that off). Drop the nut into the pocket from inside the jaw, thread the bolt up from below, and put the pressure pad on its tip."));
if (OUT) echo("[SPEC] WARNING: out past the edge, the weight pries the clamp off the desk's edge with a lot of leverage, and particleboard edges slowly crush. Fine for light things; mount anything heavier, or anything that moves (like a fan), over the desk.");
if (reach_bumped) echo(str("[SPEC] WARNING: ", WEDGE ? "the wedge" : str("the ", bolt_size, " bolt and nut"), " needs ", fmt(REACH), " mm under the desk, but there's only ", fmt(ROOM), " mm before the rail. ",
                           WEDGE ? "Check there really is that much room." : "Use the sliding wedge, which fits tight spaces."));
if (moved_back) echo(str("[SPEC] The mount sits ", fmt(M_IN), " mm back from the edge so a screwdriver from below clears the lower jaw (which reaches ", fmt(REACH), " mm under the desk)."));
if (wc_bumped) echo(str("[SPEC] WARNING: the clamp needs to be at least ", fmt(WC_MIN), " mm wide for this mount — using ", fmt(WC), " mm."));
if (base_bumped) echo(str("[SPEC] WARNING: the base has to reach past the mount — using ", fmt(BASE_L), " mm instead of ", base_depth, " mm."));
if (!OUT && PH > 25) echo(str("[SPEC] WARNING: the pocket's side wall bridges ", fmt(PH), " mm as it prints. Most printers manage this cleanly; slow the bridge speed if it sags."));
if (PRINT_PLUG) echo(str("[SPEC] Swivel plug: ", fmt(PG_FL_D), " mm flange × ", PG_FL_T, " mm, post Ø", fmt(PG_POST_D), " × ", fmt(PG_H), " mm", PG_KEY ? str(", ", plug_key_w, " × ", plug_key_l, " mm key pocket") : "",
                           ", for a ", plug_screw_d, " mm screw. Measure your original plug and match these; print it flange down."));
if (PRINT_PLUG && !OUT && PG_FL_D > 0 && PH < PG_FL_T + 1) echo(str("[SPEC] WARNING: the pocket (", PH, " mm) is barely taller than the plug's flange (", PG_FL_T, " mm) — make the pocket taller so the plug slides in."));
if (PRINT_PLUG && PG_H < PG_FL_T + PT + 1) echo(str("[SPEC] WARNING: the plug's post only reaches ", fmt(PG_H - PG_FL_T), " mm above its flange, but the plate is ", PT, " mm thick — make the post taller so it reaches the device."));
if (PRINT_PLUG && PG_POST_D - 1.2 < PG_SCR + 2.4) echo("[SPEC] WARNING: the screw hole leaves a thin wall in the post — check the hole and screw sizes.");
if (PRINT_PLUG && PG_KEY && max(plug_key_w, plug_key_l) * 1.0 > PG_POST_D - 2) echo("[SPEC] WARNING: the key pocket is nearly as wide as the post — check its size.");
if (PLUG && plug_hole > plug_flange - 4) echo("[SPEC] WARNING: the plug's flange should be wider than the hole it holds in — check the flange diameter.");
if (MBOLT && !OUT && PH < MB[3] + 1) echo(str("[SPEC] WARNING: a ", fmt(PH), " mm pocket is shallow for the bolt head; give it at least ", fmt(MB[3] + 1), " mm."));

// ---------------------------------------------------------------------
// Shopping list
// ---------------------------------------------------------------------
if (PLUG && PRINT_PLUG) echo(str("[BOM] 1|Your device's own screw (from its original plug)|buy|Reused: it goes up through the printed plug into the device|", "|"));
if (PLUG && !PRINT_PLUG) echo(str("[BOM] 1|Your device's own swivel plug and its screw|included|Taken off the original clip|", "|"));
if (MBOLT) {
    BL_NEED = PT + MB[3] + stud_len;
    IMPM = mount_bolt == "1/4-20" || mount_bolt == "3/8-16";
    BLI = [for (l = [0.5, 0.625, 0.75, 1, 1.25, 1.5, 1.75, 2]) if (l * 25.4 >= BL_NEED) l][0];
    BLM = [for (l = [10, 12, 16, 20, 25, 30, 35, 40, 45, 50]) if (l >= BL_NEED) l][0];
    echo(str("[BOM] 1|", IMPM ? str(mount_bolt == "1/4-20" ? "1/4\"-20" : "3/8\"-16", " × ", BLI, "\"") : str(mount_bolt, " × ", BLM, " mm"),
             " socket head bolt + nut|buy_or_print|The nut clamps it to the plate; the rest sticks up for your device|01_fasteners.scad|",
             IMPM ? str("part=both;unit_system=imperial;size_imperial=", mount_bolt, ";inch_length=", BLI)
                  : str("part=both;unit_system=metric;size=", mount_bolt, ";threaded_length=", BLM)));
}
if (HOLES) echo(str("[BOM] 2|", HOLE_NAME, " screws, long enough for ", PT, " mm of plate plus your device's thread depth|buy|Driven up from underneath|", "|"));
if (!WEDGE) {
    BLEN = [for (l = [25, 30, 35, 40, 50, 60]) if (l >= LIP + NUT_H + BOLT_PROT + 8 + 4) l][0];
    IMPB = bolt_size == "3/8-16" || bolt_size == "1/2-13";
    HEAD_NAME = bolt_head == "hex" ? "hex head" : bolt_head == "socket" ? "socket head" : "thumb-screw (knurled) head";
    echo(str("[BOM] 1|", bolt_size, " × ", IMPB ? str(round(BLEN / 25.4 * 4) / 4, "\"") : str(BLEN, " mm"), " split & fold bolt, ", HEAD_NAME, ", + washer and print-thread nut|print|Fasteners → split bolt (strongest printed bolt); the washer holds the head halves together|01_fasteners.scad|",
             IMPB ? str("part=both;bolt_style=split;unit_system=imperial;size_imperial=", bolt_size, ";thread_type=print;head_type=", bolt_head, ";nut_style=hex;inch_length=", round(BLEN / 25.4 * 4) / 4, ";inch_shank=0;washers_per_bolt=1;washer_size=standard")
                  : str("part=both;bolt_style=split;unit_system=metric;size=", bolt_size, ";thread_type=print;head_type=", bolt_head, ";nut_style=hex;unthreaded_length=0;threaded_length=", BLEN, ";washers_per_bolt=1;washer_size=standard")));
}
// screwdriver access, in the plate's frame (clamp as placed), driver coming from below the base
CL_X0 = min(-SP_T, OUT ? PEX - PR : 0) - 1;
CL_Y0 = Y_BOT - 1;
if (!OUT) for (mx = M_PTS) echo(str("[ACCESS] ", mx - CL_X0, ",", -CL_Y0, ",", CZ, ",0,-1,0"));

// ---------------------------------------------------------------------
// Plate: left to right
// ---------------------------------------------------------------------
SP = 8;
show_clamp = parts == "all" || parts == "clamp";
show_lock  = parts == "all" || parts == "lock";
show_plug  = PRINT_PLUG && (parts == "all" || parts == "plug");
CL_W = max(BASE_L, REACH) - CL_X0 + 1;
if (!show_clamp && !show_lock && !show_plug)
    echo(str("[SPEC] WARNING: there is nothing to print: ", PLUG ? "you chose to reuse the original swivel plug, but only the plug is selected. Set Swivel Plug to print a new one, or print" : "this mount has no swivel plug. Print", " all the parts."));
PART_LIST = [if (show_clamp) "Clamp", if (show_lock) (WEDGE ? "Wedge" : "Bolt_Pad"), if (show_plug) "Swivel_Plug"];
if (len(PART_LIST) > 0) echo(str("[PARTS] ", PART_LIST[0], len(PART_LIST) > 1 ? str(",", PART_LIST[1]) : "", len(PART_LIST) > 2 ? str(",", PART_LIST[2]) : ""));

// ---------------------------------------------------------------------
// In-use assembly (check mode only: _asm names one piece)
// ---------------------------------------------------------------------
module asm_piece() {
    if (_asm == "clamp") clamp();
    if (_asm == "desk") translate([0, -T, -100]) cube([300, T, WC + 200]);
    if (_asm == "rail") translate([ROOM, -T - 20, -100]) cube([20, 20, WC + 200]);
    if (_asm == "wedge" && WEDGE) translate([0, W_S * W_NOM, W_NOM]) lock_wedge_inuse();
    if (_asm == "pad" && !WEDGE) translate([BOLT_X, -T, BOLT_Z]) rotate([90, 0, 0]) pressure_pad();
    if (_asm == "nut" && !WEDGE) translate([BOLT_X, Y_BI - NUT_H + 0.15, BOLT_Z]) rotate([-90, 0, 0]) rotate(30) cylinder(d = (NUT_AF - 0.4) / cos(30), h = NUT_H - 0.3, $fn = 6);
    if (_asm == "plug" && PRINT_PLUG) translate([MX, PY0 - PG_FL_T - 0.01, CZ]) rotate([-90, 0, 0]) swivel_plug();   // as fitted: the screw pulls its flange up against the plate
    if (_asm == "driver" && !OUT) for (mx = M_PTS) translate([mx, Y_BOT - 30, CZ]) rotate([-90, 0, 0]) cylinder(d = ACC_D - 2, h = 30 + (Y_BOT < 0 ? -Y_BOT : 0) + BASE_T + 1);
    if (_asm == "bolt" && !WEDGE) translate([BOLT_X, -T - PP_H + 3, BOLT_Z]) rotate([90, 0, 0]) cylinder(d = BOLT_D, h = 40);
}

if (_asm != "") asm_piece(); else {
    if (show_clamp) translate([-CL_X0, -CL_Y0, 0]) clamp();
    x_lock = show_clamp ? CL_W + SP : 0;
    if (show_lock) {
        if (WEDGE) translate([x_lock, 0, 0]) lock_wedge();
        else translate([x_lock + PP_D / 2, PP_D / 2, 0]) pressure_pad();
    }
    x_plug = (show_lock ? x_lock + (WEDGE ? W_W : PP_D) + SP : x_lock) + PG_FL_D / 2;
    if (show_plug) translate([x_plug, PG_FL_D / 2, 0]) swivel_plug();
}
