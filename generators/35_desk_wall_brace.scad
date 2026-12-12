// @title Desk Anti-Wobble Wall Brace
// @group Brackets, Clamps & Mounts
// =====================================================================
//  35_DESK_WALL_BRACE.SCAD — Standing-Desk Anti-Wobble Wall Roller
//  Clamps on the back edge of a desk; a wheel rolls on the wall behind it,
//  so the desk can't rock toward the wall but still moves up and down.
//  The wheel's axle sits on the desk's mid-plane, so the wall pushes
//  straight into the desk edge (no lever prying the clamp open).
//  Fixed-gap clamp sized to your desk, locked with a tap-in wedge
//  (or a big printed thumb bolt). Prints without supports.
// =====================================================================

/* [1. Desk & Wall] */
// Measure In [mm:Millimeters, inch:Inches]
units = "mm";

// Desk Top Thickness (mm) — Measure at the Back Edge [10:0.1:60] @show_if(units=mm)
desk_thickness = 25;

// Desk Top Thickness (Inch) [0.375:0.0625:2.375] @show_if(units=inch)
desk_thickness_in = 1;

// Gap From the Desk's Back Edge to the Wall (mm) — Measure With the Desk Where You Want It [30:0.5:250] @show_if(units=mm)
wall_gap = 60;

// Gap From the Desk's Back Edge to the Wall (Inch) [1.25:0.0625:10] @show_if(units=inch)
wall_gap_in = 2.375;

// Preload — How Far the Wheel Presses Into the Wall [0:None (Just Touching), 0.5:0.5 mm (~1/64") — Hard Wheel, 1:1 mm (~1/32") — TPU Tire, 2:2 mm (~1/16") — Thick TPU Tire]
preload = 0.5;


/* [2. Clamp] */
// How It Locks On [wedge:Tap-In Wedge (No Screw — Self-Locking 1:10 Taper), bolt:Big Printed Thumb Bolt + Captive Nut]
clamp_lock = "wedge";

// Thumb Bolt Size [M16:M16, 5/8-11:5/8"-11, M20:M20, 3/4-10:3/4"-10] @show_if(clamp_lock=bolt)
bolt_size = "M16";

// Jaw Depth — How Far the Clamp Reaches Onto the Desk (Keep It Short of Any Frame Rail Under the Top) [20:20 mm (~3/4"), 25:25 mm (~1"), 30:30 mm (~1-3/16"), 35:35 mm (~1-3/8"), 40:40 mm (~1-9/16"), 50:50 mm (~2"), 60:60 mm (~2-3/8")]
jaw_depth = 35;

// Clamp Width Along the Desk Edge (Wider Resists Twisting) [0:Same as the Wheel Fork, 50:50 mm (~2"), 60:60 mm (~2-3/8"), 75:75 mm (~3")]
clamp_width = 0;

/* [3. Wheel & Axle] */
// Wheel Diameter (mm) [30:30 mm (~1-3/16"), 40:40 mm (~1-9/16"), 50:50 mm (~2"), 60:60 mm (~2-3/8"), 75:75 mm (~3")]
wheel_od = 40;

// Wheel Width (mm) — Match It to Your Tape [12:12 mm (~1/2"), 16:16 mm (5/8" — Fits 5/8" Tape), 19:19 mm (3/4" — Fits Standard 3/4" Hook & Loop Tape), 25:25 mm (1" — Fits 1" Tape)]
wheel_width = 19;

// Wheel Surface — What Rolls on the Wall [loop:Soft Loop Side of Hook & Loop Tape Wrapped Around It, Ends Butted, strap:Hook & Loop Strap Wrapped Around It (One-Wrap / Cable-Tie Style — Its Overlap Is Double Thick), sleeve:Seamless TPU Sleeve Stretched Over the Plain Wheel (Recommended — Quiet, No Seam to Catch), tpu:Thin TPU Band (Rim + Separate TPU Tire), pad:Other Padding Wrapped Around It (Felt, Rubber Tape), hard:Hard Plastic (Only Against Concrete / Block — Marks Drywall and Paint)]
wheel_surface = "sleeve";

// Padding Thickness, One Layer Squeezed (Measure It) — the Clamp Is Sized So the Padded Wheel Meets the Wall [1:1 mm (~1/32"), 1.5:1.5 mm (~1/16") — Typical Loop Side, 2:2 mm (~5/64") — TPU Sleeve / Typical Strap, 2.5:2.5 mm (~3/32"), 3:3 mm (~1/8") — Hook + Loop Mated, 4:4 mm (~5/32"), 5:5 mm (~3/16")] @show_if(wheel_surface=loop|strap|pad|sleeve)
wheel_pad = 2;

// TPU Band Thickness (mm) [2:2 mm (Thin Band), 3:3 mm, 4:4 mm, 5:5 mm] @show_if(wheel_surface=tpu)
tire_thickness = 2;

// Band Grip — How Much Smaller the Band Is Inside Than the Rim [0.01:1% (Easy On), 0.02:2% (Default), 0.03:3% (Tight)] @show_if(wheel_surface=tpu)
tire_grip = 0.02;

// Axle [pin16:Printed Axle Pin M16 (~5/8") + Snap Clip (Chunky — Recommended), pin20:Printed Axle Pin M20 (~3/4") + Snap Clip, b608_m8:2× 608 Skate Bearings on an M8 Bolt, b608_516:2× 608 Skate Bearings on a 5/16" Bolt]
axle = "pin16";

/* [4. Shims & Parts] */
// Which Part(s) to Print [all:Everything, set:Clamp + Wedge (or Bolt Pad — Follows How It Locks On), clamp:Clamp Only, lock:Wedge (or Bolt Pad) Only, shims:Shims Only, pin:Axle Pin + Snap Clip + Thrust Washers, wheel:Wheel Only (or the Rim for a TPU Band), wheel_tire:Wheel + TPU Band or Sleeve, tire:TPU Band or Sleeve Only]
parts = "all";

// Desk-Edge Shims — U-Shaped Plates That Slip Between the Desk Edge and the Clamp to Push the Wheel Harder Into the Wall (Their End Tabs Hook Around the Clamp) [0:None, 1:1, 2:2, 3:3, 4:4]
shim_count = 2;

// Shim Thickness (Up to 4 mm of Shims Fit in Total) [0.5:0.5 mm (~1/64"), 1:1 mm (~1/32"), 1.5:1.5 mm (~1/16"), 2:2 mm (~5/64"), 3:3 mm (~1/8"), 4:4 mm (~5/32")]
shim_thickness = 1;

/* [5. Fit] */
// Thrust Washer Thickness (Printed Pin) — Thinner Fits a Slot That Came Out Tight [0.6:0.6 mm (3 Layers at 0.2 mm — Default), 0.8:0.8 mm, 1:1.0 mm, 1.2:1.2 mm] @show_if(axle=pin16|pin20)
thrust_washer = 0.6;

// Skin Over the Top Axle Hole — a Thin Layer That Lets the Wheel Slot's Ceiling Print as One Clean Bridge; Cut It Out With a Knife After Printing [0.4:0.4 mm (2 Layers — Recommended), 0.2:0.2 mm (1 Layer at 0.2 mm Layer Height), 0:None — Hole Left Open (Its Edge May Sag a Little)]
axle_skin = 0.4;

// Axle Hole Clearance (Added to the Axle Size in the Fork) [0.2:0.20 mm (Snug), 0.3:0.30 mm (Default), 0.4:0.40 mm (Free)] @fit(free)
axle_clear = 0.3;

// Bearing Pocket Fit (Added to Bearing OD) [0:0.00 mm (Tight Press), 0.1:0.10 mm (Standard Press), 0.2:0.20 mm (Light Press / Glue)] @show_if(axle=b608_m8|b608_516) @fit(snug,2)
bearing_fit = 0.1;

/* [Hidden] */
tire = wheel_surface == "tpu" ? "tpu" : "none";
_asm = "";        // check mode: "clamp", "wedge", "wheel", "axle", "desk", "wall", "shims", "nut", "bolt", "pad" in the in-use position
$fn = 96;
eps = 0.01;
BIG = 1000;

// ---------------------------------------------------------------------
// Inputs in mm
// ---------------------------------------------------------------------
IN    = units == "inch";
T     = IN ? desk_thickness_in * 25.4 : desk_thickness;
GAP   = IN ? wall_gap_in * 25.4 : wall_gap;
PAD   = 0;          // jaws bear straight on the desk (fine adjustment is the shims)
PADE  = 0;
WRAP  = wheel_surface == "loop" || wheel_surface == "strap" || wheel_surface == "pad" || wheel_surface == "sleeve";
SLEEVE = wheel_surface == "sleeve";
TPU_ASK = parts == "tire" || parts == "wheel_tire";
SLEEVE_PART = SLEEVE || (WRAP && TPU_ASK);   // asked for the TPU part with padding set: make a sleeve that size
WPAD  = WRAP ? wheel_pad : 0;   // a TPU sleeve is sized just like wrapped padding                                // padding wrapped around the tread
SEAM  = wheel_surface == "strap" ? wheel_pad : 0;            // a strap's overlap sticks out one more layer
NSH   = parts == "shims" ? max(1, shim_count) : shim_count;   // printing just shims: at least one
WEDGE = clamp_lock == "wedge";
BEAR  = axle == "b608_m8" || axle == "b608_516";
function fmt(x) = round(x * 10) / 10;
function inch(x) = round(x / 25.4 * 100) / 100;

// ---------------------------------------------------------------------
// Wheel, axle and fork width
// ---------------------------------------------------------------------
R      = wheel_od / 2;
WW     = BEAR ? max(15, wheel_width) : wheel_width;          // two 608s need 7 + 1 + 7 mm
ww_bumped = BEAR && wheel_width < 15;
AX_D   = axle == "pin16" ? 16 : axle == "pin20" ? 20 : axle == "b608_m8" ? 8 : 7.94;   // nominal axle size
PIN_D  = AX_D - 0.1;                                          // Fasteners → Axle Pin is 0.1 under nominal
HOLE_D = AX_D + axle_clear;                                   // hole through the fork
BORE_D = AX_D + 0.5;                                          // wheel spins on the pin (pin mode)
SPACER_T = 1.6;                                               // printed spacer between fork and bearing inner race
TW     = thrust_washer;                                       // printed thrust washer, one each side of the wheel (pin mode)
// slot: bearings sit between spacers on their inner races; a pin-mounted wheel between two thrust washers,
// so only the washers (close to the axle) can touch the fork. Wrapped padding can bulge a little past the wheel's edges.
SLOT   = BEAR ? WW + 2 * SPACER_T + 0.2 + ((WRAP && !SLEEVE) ? 2 : 0) : WW + 2 * TW + 0.6 + ((WRAP && !SLEEVE) ? 1 : 0);   // a sleeve is no wider than the wheel
PLATE  = 6;                                                   // fork plates: the box walls above and below the wheel carry the load
G      = SLOT + 2 * PLATE;                                     // fork outside width (the printed pin is made to match)
TINE   = (G - SLOT) / 2;
B608   = [8, 22, 7];

// ---------------------------------------------------------------------
// Clamp: in-use frame. x = away from the desk edge into the desk (+) / toward the wall (−),
// y = up, desk mid-plane at y = 0, desk edge face at x = 0. Printed as drawn: z (along the desk edge) is up.
// ---------------------------------------------------------------------
BW     = 12;                         // back wall
TJ     = 9;                          // top jaw
SHIM_W = 4.3;                        // room for up to 4 mm of shims at the back, plus clearance
JTIP   = PADE + jaw_depth;           // jaw tip
YT     = T / 2 + PAD;                // underside of the top jaw
Y_LEDGE = -T / 2 - PAD - 2;          // the shims stand on this ledge

// Wedge: 1:10 taper, self-locking. Nominal is the middle of its travel, ±1.5 mm of take-up.
W_S = 0.1; W_T0 = 3; W_TRAVEL = 30; W_NOM = W_TRAVEL / 2; W_TAB = 12;
// Bolt: [nominal size, across flats, nut height] from Fasteners' size table
BT = [["M16", 16, 24, 14.8], ["5/8-11", 15.875, 23.81, 13.89], ["M20", 20, 30, 18], ["3/4-10", 19.05, 28.58, 16.27]];
BR = [for (b = BT) if (b[0] == bolt_size) b][0];
BOLT_D = BR[1]; NUT_AF = BR[2] + 0.4; NUT_H = BR[3] + 0.3; NUT_AC = NUT_AF / cos(30);
PP_H = 8; PP_D = round(BOLT_D * 1.7); BOLT_PROT = 8;          // pressure pad and nominal bolt tip protrusion
LIP = 5;                                                      // plastic under the nut

// Clamp width along the desk edge: at least the fork, and enough for the nut pocket's 45° peak
NUT_SPAN = NUT_AC / 2 + NUT_AC / 4 + NUT_AF / 2;              // nut pocket height above/below its center
WC_MIN = WEDGE ? G : max(G, NUT_SPAN + NUT_AC / 2 + 9);
WC = max(clamp_width, WC_MIN);
wc_bumped = clamp_width > 0 && clamp_width < WC_MIN;

// Lower jaw
Y_FLOOR_HI = -T / 2 - PAD - W_T0 - W_S * W_NOM;             // wedge channel floor at z = 0 (highest)
function y_floor(z) = Y_FLOOR_HI - W_S * z;                   // floor drops along the desk edge
Y_BI   = -T / 2 - PAD - PP_H - BOLT_PROT;                    // bolt jaw inner face
Y_BOT  = WEDGE ? y_floor(WC) - 8 : Y_BI - NUT_H - LIP;
Y_TOP  = YT + TJ;
BOLT_X = WEDGE ? 0 : max(PADE + jaw_depth / 2 + 2, SHIM_W + NUT_AF / 2 + 3);
JTIP_E = WEDGE ? JTIP : max(JTIP, BOLT_X + NUT_AF / 2 + 4);  // bolt needs room for its nut
jaw_bumped = JTIP_E > JTIP + 0.01;
BOLT_Z = max(NUT_AC / 2 + 4.5, min(WC / 2, WC - NUT_AC / 4 - NUT_AF / 2 - 4.5));   // centered when there's room for the pocket's peak

// Wheel position: its edge reaches the wall plus the preload
X_WALL = PADE - GAP;
R_OUT  = R + WPAD;                   // wheel plus its padding
XW     = X_WALL - preload + R_OUT;   // axle center
C_W    = 2.5;                        // clearance around the wheel
RC     = R_OUT + SEAM + C_W;           // room for a strap's double-thick overlap too
ARM    = 6;                          // the box walls above and below the wheel
RA     = RC + ARM;
LOBE_R = HOLE_D / 2 + 6;
X_ARM0 = X_WALL + 10;                // fork ends 10 mm short of the wall,
X_ARM  = min(X_ARM0, XW - LOBE_R);   // or further out if the axle needs the plastic
WALL_LEFT = -(XW + RC);              // back wall left behind the wheel pocket
gap_min = 2 * R_OUT + SEAM + C_W + 6 + PADE - preload;
too_close = WALL_LEFT < 6 - 0.01;
LOBE_GAP = X_ARM - X_WALL;           // fork end to the wall
BRIDGE = 2 * RC;

// Wheel center/hub
hub_r   = BEAR ? (B608[1] + bearing_fit) / 2 : BORE_D / 2;
// keep at least 3 mm of solid wheel around the center: a thick tire on a small wheel gets thinner
TIRE_T  = tire == "tpu" ? max(1.5, min(tire_thickness, R - hub_r - 3)) : 0;
tire_capped = tire == "tpu" && TIRE_T < tire_thickness;
rim_r   = R - TIRE_T;
hub_bad = rim_r - hub_r < 3;
pin_lobe_bad = !BEAR && LOBE_GAP < 3;

// ---------------------------------------------------------------------
// 2D profiles (x, y)
// ---------------------------------------------------------------------
module rnd(r) { offset(r = r) offset(delta = -r) children(); }

// Outer outline of the C (jaw tips rounded)
module c_envelope() {
    rnd(3) union() {
        translate([-BW, Y_BOT]) square([BW + JTIP_E, Y_TOP - Y_BOT]);
    }
}

// Wheel fork: plates above and below the wheel slot, joined to the back wall
module fork_2d() {
    // Square-ended box: the walls above and below the wheel run the full length of the plates, so every line of
    // the slot ceiling's bridge, right out to the tip, is anchored on a wall at both ends.
    // Closing (grow, then shrink) fills the inside corners where the fork meets the back wall.
    offset(delta = -3) offset(r = 3) union() {
        rnd(2) translate([X_ARM, -RA]) square([-BW - X_ARM + 1, 2 * RA]);
        // fair the fork into the back wall where they're different heights
        rnd(4) hull() {
            translate([-BW - 14, -RA]) square([14, 2 * RA]);
            translate([-BW, Y_BOT]) square([1, Y_TOP - Y_BOT]);
        }
        translate([-BW, Y_BOT + 3]) square([BW, Y_TOP - Y_BOT - 6]);
    }
}

module slot_2d() {
    union() {
        translate([-BIG, -RC]) square([BIG + XW, 2 * RC]);
        translate([XW, 0]) circle(r = RC);
    }
}

// ---------------------------------------------------------------------
// Clamp body
// ---------------------------------------------------------------------
module slab(x0, x1, y0, y1, z) { translate([x0, y0, z]) cube([x1 - x0, y1 - y0, eps]); }

module lower_jaw() {
    if (WEDGE) {
        difference() {
            // jaw with a lip at the tip, its top following the sloped floor
            hull() { slab(-BW, JTIP_E, Y_BOT, y_floor(0) + 2, 0); slab(-BW, JTIP_E, Y_BOT, y_floor(WC) + 2, WC - eps); }
            // wedge channel between the shim ledge and the lip
            hull() { slab(SHIM_W, JTIP_E - 3, y_floor(-1), Y_TOP + 1, -1); slab(SHIM_W, JTIP_E - 3, y_floor(WC + 1), Y_TOP + 1, WC + 1); }
        }
    } else {
        translate([-BW, Y_BOT, 0]) cube([BW + JTIP_E, Y_BI - Y_BOT, WC]);
    }
    // shim ledge at the back
    translate([-BW, Y_BOT, 0]) cube([BW + SHIM_W, Y_LEDGE - Y_BOT, WC]);
}

module c_raw() {
    union() {
        translate([-BW, Y_BOT, 0]) cube([BW, Y_TOP - Y_BOT, WC]);                       // back wall
        translate([-BW, YT, 0]) cube([BW + JTIP_E, TJ, WC]);                             // top jaw
        lower_jaw();
    }
}

// Captive nut pocket (corners up, with a 45° peak so its ceiling prints) and a teardrop bolt hole
module bolt_cuts() {
    hx = [for (t = [0 : 60 : 300]) [BOLT_X + NUT_AC / 2 * sin(t), BOLT_Z + NUT_AC / 2 * cos(t)]];
    peak = [[BOLT_X - NUT_AF / 2, BOLT_Z + NUT_AC / 4], [BOLT_X + NUT_AF / 2, BOLT_Z + NUT_AC / 4], [BOLT_X, BOLT_Z + NUT_AC / 4 + NUT_AF / 2]];
    rb = BOLT_D / 2 + 0.6;
    // extrude (x, z) outlines along y
    multmatrix([[1, 0, 0, 0], [0, 0, 1, Y_BI - NUT_H], [0, 1, 0, 0]]) linear_extrude(NUT_H + 1) union() { polygon(hx); polygon(peak); }
    multmatrix([[1, 0, 0, 0], [0, 0, 1, Y_BOT - 1], [0, 1, 0, 0]]) linear_extrude(LIP + 2)
        union() { translate([BOLT_X, BOLT_Z]) circle(r = rb); translate([BOLT_X, BOLT_Z]) rotate(45) square(rb); }
}

module clamp() {
    difference() {
        union() {
            intersection() {
                difference() {
                    c_raw();
                    // round relief groove in the top jaw's inside corner: no sharp notch, and a square desk corner still seats
                    translate([0, YT, -1]) cylinder(r = 1.2, h = WC + 2, $fn = 24);
                }
                translate([0, 0, -1]) linear_extrude(WC + 2) c_envelope();
            }
            linear_extrude(G) fork_2d();
        }
        // wheel slot, its ceiling bridges between the box walls above and below the wheel
        translate([0, 0, TINE]) linear_extrude(SLOT) slot_2d();
        // axle hole; a thin skin over it in the top plate lets the slot ceiling bridge cleanly
        translate([XW, 0, -1]) cylinder(d = HOLE_D, h = TINE + 1 + eps);
        translate([XW, 0, TINE + SLOT + axle_skin - (axle_skin > 0 ? 0 : eps)]) cylinder(d = HOLE_D, h = TINE + 1);
        // 45° countersink in the top plate for the printed pin's cone-shaped head (opens upward, so it prints clean)
        if (!BEAR) translate([XW, 0, G - CS_D]) cylinder(r1 = HOLE_D / 2, r2 = HOLE_D / 2 + CS_D + 1, h = CS_D + 1);
        if (!WEDGE) bolt_cuts();
    }
}

// ---------------------------------------------------------------------
// Wedge (printed desk-face down) and bolt pressure pad
// ---------------------------------------------------------------------
W_W  = (JTIP_E - 3 - 0.3) - (SHIM_W + 0.3);
W_LT = WC + W_TRAVEL;                  // tapered length
module wedge() {
    hend = W_T0 + W_S * W_LT;
    difference() {
        // side profile (length, height) extruded across the width; desk face on the bed, taper on top,
        // thin end chamfered so it starts into the jaw easily
        multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0]]) linear_extrude(W_W)
            polygon([[0, 0], [W_LT + W_TAB, 0], [W_LT + W_TAB, hend], [W_LT, hend], [1.2, W_T0 + 0.12], [0, W_T0 - 1.2]]);
        translate([W_LT + W_TAB / 2, W_W / 2, -1]) cylinder(d = 5, h = BIG, $fn = 32);   // pull-out hole
    }
}

module pressure_pad() {
    difference() {
        cylinder(d = PP_D, h = PP_H);
        translate([0, 0, PP_H - 4]) cylinder(d = BOLT_D + 1, h = 5);     // socket for the bolt tip, opens upward as printed
    }
}

// ---------------------------------------------------------------------
// Wheel (rim profile and TPU tire as in Wheels & Pulleys)
// ---------------------------------------------------------------------
lip_w = 1.5;
lip_h = min(1.5, TIRE_T * 0.4);
module wheel() {
    ch = 1;
    difference() {
        rotate_extrude() {
            if (tire == "tpu")
                polygon([[0, 0], [rim_r + lip_h - 0.5, 0], [rim_r + lip_h, 0.5], [rim_r + lip_h, lip_w], [rim_r, lip_w + lip_h],
                         [rim_r, WW - lip_w - lip_h], [rim_r + lip_h, WW - lip_w], [rim_r + lip_h, WW - 0.5], [rim_r + lip_h - 0.5, WW], [0, WW]]);
            else
                polygon([[0, 0], [R - ch, 0], [R, ch], [R, WW - ch], [R - ch, WW], [0, WW]]);
        }
        if (BEAR) {
            // bearing pocket each face: seat, 45° cone up to the through-hole (no flat ceiling)
            po = hub_r; bo = (B608[0] + 1) / 2; bw = B608[2]; sh = 0.6; cz = bw + (po - sh - bo); tz = WW - bw;
            rotate_extrude() polygon(concat([[0, -1], [po, -1], [po, bw], [po - sh, bw]],
                cz > tz ? [[po - sh - (tz - bw), tz], [po, tz], [po, WW + 1]] : [[bo, cz], [bo, tz], [po, tz], [po, WW + 1]],
                [[0, WW + 1]]));
        } else {
            translate([0, 0, -1]) cylinder(d = BORE_D, h = WW + 2);
        }
        // lightening holes on bigger wheels
        web_in = hub_r + 3; web_out = rim_r - 3;
        if (web_out - web_in > 9)
            for (i = [0 : 4]) rotate(i * 72 + 90) translate([(web_in + web_out) / 2, 0, -1])
                cylinder(r = min((web_out - web_in) / 2 - 1.5, (web_in + web_out) / 2 * sin(36) - 2.5), h = WW + 2, $fn = 48);
    }
}

// Seamless TPU sleeve over the plain (hard) wheel: a hair smaller inside so it grips, with inner lips
// that hook over the wheel's 1 mm edge chamfers. Same width as the wheel, so nothing bulges toward the fork.
module tpu_sleeve() {
    ir = R * (1 - tire_grip); ro = R + WPAD; ch = 0.8; oc = min(0.6, WPAD / 3);
    rotate_extrude() polygon([[ir - ch, 0], [ro - oc, 0], [ro, oc], [ro, WW - oc], [ro - oc, WW], [ir - ch, WW], [ir, WW - ch], [ir, ch]]);
}
module tire_ring() {
    ir = rim_r * (1 - tire_grip);
    tw = WW - 2 * lip_w - 0.3;
    ch = max(0, lip_h - 0.15) * (1 - tire_grip);
    rotate_extrude() polygon([[ir + ch, 0], [R - 0.6, 0], [R, 0.6], [R, tw - 0.6], [R - 0.6, tw], [ir + ch, tw], [ir, tw - ch], [ir, ch]]);
}

// Axle pin + snap clip, sized like Fasteners → Axle Pin + Retaining Clip but printed ROUND, standing on its tip,
// so the wheel turns on a true cylinder. Grip (clip groove to head) = the fork's outside width.
//   tip on the bed → clip groove (its tip-side wall is flat and faces up: that's the wall the clip bears on;
//   its head-side wall is a 45° cone) → shaft → head with a 45° cone underneath (no overhang).
P_D    = AX_D;
P_HD   = min(max(PIN_D + 4, 1.6 * P_D), HOLE_D + 2 * (TINE - 1.6));   // head: its countersink stays clear of the skin under the top plate
CS_D   = P_HD / 2 + 0.2 - HOLE_D / 2;              // depth of the 45° countersink in the top plate
P_GD   = max(0.5, 0.15 * P_D);                      // groove depth
P_GW   = max(1.5, 0.2 * P_D);                       // groove width at the root
P_CT   = P_GW - 0.3;                                // clip thickness
P_ROOT = PIN_D - 2 * P_GD;
P_LAND = 2.0;                                       // pin end below the groove
P_HC   = P_HD / 2 - PIN_D / 2;                      // head's 45° cone height
P_ZH   = P_LAND + P_GW + G - P_HC;                  // the head's cone sits in the fork's countersink
P_TOT  = P_ZH + P_HC + 1.2;                         // overall height as printed (1.2 mm of head above the countersink)
module axle_pin() {
    r = PIN_D / 2; rr = P_ROOT / 2; ch = 0.6; hr = P_HD / 2;
    rotate_extrude() polygon([
        [0, 0], [r - ch, 0], [r, ch],                                    // chamfered tip on the bed
        [r, P_LAND], [rr, P_LAND],                                      // groove: flat bearing wall facing up
        [rr, P_LAND + P_GW], [r, P_LAND + P_GW + (r - rr)],             // 45° wall back out to the shaft
        [r, P_ZH], [hr, P_ZH + P_HC],                                    // 45° cone under the head
        [hr, P_TOT - 0.5], [hr - 0.5, P_TOT], [0, P_TOT]]);
}
module pin_clip_centered() { translate([0, 0, 0]) pin_clip(); }
P_RO = P_ROOT / 2 + max(2.2, P_D * 0.35);
module pin_clip() {
    mouth = P_ROOT * 0.82;                            // narrower than the groove root, so it snaps on
    linear_extrude(height = P_CT) difference() {
        union() {
            circle(r = P_RO);
            translate([-P_RO - 3, 0]) circle(r = 3.2, $fn = 32);      // finger tab
            translate([-P_RO - 3, -2.2]) square([3, 4.4]);
        }
        circle(d = P_ROOT + 0.1);
        translate([0, -mouth / 2]) square([P_RO + 1, mouth]);
        translate([P_RO, 0]) polygon([[0.01, mouth / 2 + 1.2], [0.01, -mouth / 2 - 1.2], [-1.4, -mouth / 2], [-1.4, mouth / 2]]);
        translate([-P_RO - 3, 0]) circle(d = 2.6, $fn = 24);          // hole for a pick to pull it off
    }
}

// Spacer between the fork and a bearing's inner race (clears the outer race and seals)
// Thrust washer: rides on the pin between the wheel and the fork plate, so the wheel's face never rubs the plate
W_ID = AX_D + 0.4; W_OD = min(W_ID + 10, 2 * rim_r - 4);
module thrust_washer() { difference() { cylinder(d = W_OD, h = TW); translate([0, 0, -1]) cylinder(d = W_ID, h = TW + 2); } }
module spacer() { difference() { cylinder(d = 12, h = SPACER_T); translate([0, 0, -1]) cylinder(d = HOLE_D, h = SPACER_T + 2); } }

// Desk-edge shim: flanges hook around the clamp's ends so it can't slide out
SH_H = (YT - 1.5) - Y_LEDGE - 0.4;     // stops under the top jaw's corner groove
module shim() {
    union() {
        cube([WC + 0.6 + 4, SH_H, shim_thickness]);
        for (x = [0, WC + 0.6 + 2]) translate([x, 0, 0]) cube([2, SH_H, shim_thickness + 4]);
    }
}

// ---------------------------------------------------------------------
// Messages
// ---------------------------------------------------------------------
LOCK_TXT = WEDGE ? str("tap-in wedge (1:10, ±", W_S * W_NOM, " mm take-up)") : str(bolt_size, " thumb bolt + captive nut");
AXLE_TXT = axle == "pin16" ? "printed M16 axle pin + clip" : axle == "pin20" ? "printed M20 axle pin + clip"
         : axle == "b608_m8" ? "2× 608 bearings on an M8 bolt" : "2× 608 bearings on a 5/16\" bolt";
echo(str("[SPEC] Desk ", fmt(T), " mm (", inch(T), "\") | wall gap ", fmt(GAP), " mm (", inch(GAP), "\") + ", preload, " mm preload",
         " | Locks with: ", LOCK_TXT, " | Jaw depth ", fmt(JTIP_E - PADE), " mm (", inch(JTIP_E - PADE), "\"), clamp ", fmt(WC), " mm (", inch(WC), "\") wide"));
echo(str("[SPEC] Wheel Ø", wheel_od, " × ", WW, " mm", tire == "tpu" ? str(" (rim + ", TIRE_T, " mm TPU band)") : WPAD > 0 ? "" : " (hard plastic)",
         WPAD > 0 ? str(" + ", WPAD, " mm ", wheel_surface == "loop" ? "loop-side hook & loop tape" : wheel_surface == "strap" ? "hook & loop strap" : SLEEVE ? "TPU sleeve" : "padding", SLEEVE ? " over it" : " wrapped around it (Ø", wheel_od + 2 * WPAD, " padded)") : "", " on a ", AXLE_TXT,
         " | Axle on the desk's mid-plane, ", fmt(-XW), " mm out from the desk edge | Fork ", G, " mm wide (", fmt(TINE), " mm plates, ", fmt(SLOT), " mm slot)",
         " | Smallest wall gap for this wheel: ", fmt(gap_min), " mm (", inch(gap_min), "\")"));
echo(str("[SPEC] Print as placed — no supports needed. The wheel slot's ceiling bridges ", fmt(BRIDGE), " mm between the walls above and below the wheel",
         axle_skin > 0 ? str("; the top axle hole has a ", axle_skin, " mm skin over it so that bridge stays whole — cut it out with a knife before fitting the axle.") : "; the top axle hole is left open (no skin)."));
if (!BEAR) echo(str("[SPEC] Thrust washers: slide one onto the pin on each side of the wheel as you assemble it. They keep the wheel centered, so its sides never rub the fork (a thin film of silicone grease on them quiets it further)."));
if (!BEAR) echo(str("[SPEC] Axle pin: round, printed standing on its tip. Push it in from the countersunk side of the fork (the top as printed) so its cone-shaped head seats in the countersink, then snap the clip into the groove on the other side."));
if (WEDGE) echo(str("[SPEC] Wedge: push it in from the side, thin end first, then tap it snug; it holds itself (1:10 taper). Range ", fmt(T - W_S * W_NOM), "–", fmt(T + W_S * W_NOM), " mm desks with this setting. Tap the thin end to release."));
else echo(str("[SPEC] Bolt: drop the ", bolt_size, " nut into the pocket from inside the jaw, thread the bolt up from below, and put the pressure pad on its tip."));
if (NSH > 0) echo(str("[SPEC] Shims: each ", shim_thickness, " mm shim between the desk edge and the clamp pushes the wheel ", shim_thickness, " mm harder into the wall (up to 4 mm total). Their end tabs hook around the clamp."));
if (too_close) echo(str("[SPEC] WARNING: a ", fmt(GAP), " mm wall gap is too small for a Ø", wheel_od, " mm wheel (the wheel would hit the clamp). This wheel needs at least ", fmt(gap_min), " mm (", inch(gap_min), "\"). Pick a smaller wheel."));
if (pin_lobe_bad) echo(str("[SPEC] WARNING: the end of the fork comes within ", fmt(max(0, LOBE_GAP)), " mm of the wall (it has to reach past the ", AX_D, " mm axle). Use a bigger wheel or the 608 bearing axle."));
if (hub_bad) echo(str("[SPEC] WARNING: the Ø", wheel_od, " mm wheel is too small for this axle", tire == "tpu" ? " and tire" : "", BEAR ? ". Pick a bigger wheel or a hard wheel (no tire)." : ". Pick a bigger wheel, a thinner tire or the 608 bearings."));
if (BRIDGE > 60) echo(str("[SPEC] WARNING: the slot ceiling bridges ", fmt(BRIDGE), " mm over the wheel. Most printers bridge 50–60 mm cleanly; slow the bridge speed or pick a smaller wheel."));
if (tire_capped) echo(str("[SPEC] WARNING: a ", tire_thickness, " mm tire is too thick for a Ø", wheel_od, " mm wheel with this axle — using ", fmt(TIRE_T), " mm so 3 mm of solid wheel stays around the center."));
if (ww_bumped) echo(str("[SPEC] WARNING: two 608 bearings need a 15 mm wide wheel — using 15 mm."));
if (wc_bumped) echo(str("[SPEC] WARNING: the clamp needs to be at least ", fmt(WC_MIN), " mm wide here — using ", fmt(WC), " mm."));
if (jaw_bumped) echo(str("[SPEC] WARNING: the ", bolt_size, " nut needs a ", fmt(JTIP_E - PADE), " mm jaw — using that instead of ", jaw_depth, " mm."));
if (NSH * shim_thickness > 4) echo(str("[SPEC] WARNING: only 4 mm of shims fit; ", NSH, " × ", shim_thickness, " mm is ", NSH * shim_thickness, " mm."));
if (GAP - 2 * R > 160) echo(str("[SPEC] WARNING: that's a long reach to the wall. A bigger wheel shortens the fork."));

// ---------------------------------------------------------------------
// Shopping list
// ---------------------------------------------------------------------
if (!BEAR)
    echo(str("[BOM] 2|Thrust washer, Ø", fmt(W_OD), " × ", TW, " mm|included|One each side of the wheel on the pin, so only the washers touch the fork|", "|"));
    echo(str("[BOM] 1|M", AX_D, " axle pin (", G, " mm grip) + snap clip|included|On this plate: round, printed standing on its tip so the wheel turns on a true cylinder|", "|"));
if (BEAR) {
    BL = [for (l = [40, 45, 50, 55, 60, 65, 70, 75, 80]) if (l >= G + 2 * 1.6 + 8 + 2) l][0];
    echo(str("[BOM] 2|608 skate bearing (8 × 22 × 7 mm)|buy|Search: 608 bearing|", "|"));
    if (axle == "b608_m8") echo(str("[BOM] 1|M8 × ", BL, " mm bolt + M8 nyloc nut + 2 washers|buy||", "|"));
    else echo(str("[BOM] 1|5/16\" × ", ceil(BL / 25.4 * 4) / 4, "\" bolt + 5/16\" nyloc nut + 2 washers|buy||", "|"));
    echo(str("[BOM] 2|Bearing spacer, 12 × 1.6 mm|included|Between the fork and each bearing's inner race|", "|"));
}
if (!WEDGE) {
    BLEN = [for (l = [30, 35, 40, 50, 60, 75]) if (l >= LIP + NUT_H + BOLT_PROT + 8 + 4) l][0];
    IMPB = bolt_size == "5/8-11" || bolt_size == "3/4-10";
    echo(str("[BOM] 1|", bolt_size, " × ", IMPB ? str(round(BLEN / 25.4 * 4) / 4, "\"") : str(BLEN, " mm"), " split & fold bolt, knurled head, + washer and print-thread nut|print|Fasteners → split bolt (strongest printed bolt); the washer holds the head halves together|01_fasteners.scad|",
             IMPB ? str("part=both;bolt_style=split;unit_system=imperial;size_imperial=", bolt_size, ";thread_type=print;head_type=knurled;inch_length=", round(BLEN / 25.4 * 4) / 4, ";inch_shank=0;washers_per_bolt=1;washer_size=standard")
                  : str("part=both;bolt_style=split;unit_system=metric;size=", bolt_size, ";thread_type=print;head_type=knurled;unthreaded_length=0;threaded_length=", BLEN, ";washers_per_bolt=1;washer_size=standard")));
}
TAPE = WW == 16 ? "5/8\" (16 mm)" : WW == 19 ? "3/4\" (19 mm)" : WW == 25 ? "1\" (25 mm)" : str(WW, " mm");
if (WPAD > 0 && !SLEEVE) echo(str("[BOM] 1|", wheel_surface == "loop" ? str(TAPE, " adhesive hook & loop tape — the soft loop side, ", ceil(PI * wheel_od) + 5, " mm long")
                                  : wheel_surface == "strap" ? str(TAPE, " hook & loop strap (one-wrap / cable-tie style), ", ceil(PI * (wheel_od + WPAD)) + 25, " mm long")
                                  : str(TAPE, " felt or rubber tape, ", WPAD, " mm, ", ceil(PI * wheel_od) + 5, " mm long"),
                         "|buy|", wheel_surface == "strap" ? "Wrap once with about 25 mm of overlap; the clamp leaves room for the double-thick overlap" : "Wraps once around the wheel's tread, ends butted", "|", "|"));
if (WPAD > 0) echo(str("[SPEC] No padding on hand? The bare wheel stops ", fmt(WPAD - preload), " mm short of the wall; a ", WPAD, " mm shim brings back the same ", preload, " mm press. A bare plastic wheel marks drywall and paint, and has no give, so keep that press light."));
if (wheel_surface == "hard") echo("[SPEC] Hard plastic wheel: fine against concrete or block, but on drywall or paint it marks and squeaks. Wrap it with the loop side of hook & loop or use the TPU band there.");
if (SLEEVE) echo(str("[SPEC] TPU sleeve: print it in TPU (95A), warm it in hot water and roll it over the plain wheel so its inner lips hook the wheel's edge chamfers. It's seamless, so nothing catches as it rolls; keep the preload at 0.5 mm. It's ", WPAD, " mm thick — the same size as ", WPAD, " mm of wrapped padding, so a clamp made for that padding fits it."));
if (wheel_surface == "tpu") echo(str("[SPEC] TPU band: print it in TPU (95A) and stretch it onto the rim's channel (warm it in hot water if it's tight). Keep the preload at 0.5–1 mm."));

// ---------------------------------------------------------------------
// Plate: left to right
// ---------------------------------------------------------------------
SP = 8;
show_clamp0 = parts == "all" || parts == "set" || parts == "clamp";
show_lock  = parts == "all" || parts == "set" || parts == "lock";
show_wheel = parts == "all" || parts == "wheel" || parts == "wheel_tire";
show_tire  = (parts == "all" || parts == "wheel_tire" || parts == "tire") && (tire == "tpu" || SLEEVE_PART);
show_shims = (parts == "all" || parts == "shims") && NSH > 0;
show_spc   = (parts == "all" || parts == "wheel" || parts == "wheel_tire") && BEAR;
show_tw    = (parts == "all" || parts == "wheel" || parts == "wheel_tire" || parts == "pin") && !BEAR;
show_pin   = (parts == "all" || parts == "pin") && !BEAR;
// a pick that has nothing to show (tire without a TPU tire, shims set to none) shows the clamp instead
nothing    = !(show_clamp0 || show_lock || show_wheel || show_tire || show_shims || show_spc || show_pin || show_tw);
show_clamp = show_clamp0 || nothing;
if (TPU_ASK && WRAP && !SLEEVE) echo(str("[SPEC] Wheel Surface is set to ", wheel_surface == "strap" ? "a hook & loop strap" : wheel_surface == "loop" ? "loop tape" : "padding", ", so this is a ", WPAD, " mm seamless TPU sleeve to use instead: the same size, so it fits a clamp made for that padding."));
if (parts == "wheel_tire" && tire != "tpu" && !SLEEVE_PART) echo("[SPEC] WARNING: Wheel Surface isn't the TPU band, so there's no band to print — showing the wheel. Set Wheel Surface to Thin TPU Band to get both.");
if (nothing) echo(str("[SPEC] WARNING: ", (parts == "tire" || parts == "wheel_tire") ? "there's no TPU part for a hard wheel — set Wheel Surface to Thin TPU Band or Seamless TPU Sleeve" : parts == "pin" ? "the 608 bearings run on a metal bolt, so there's no printed pin" : "Desk-Edge Shims is set to none", ". Showing the clamp."));

CL_X0 = X_ARM - 1;            // clamp's left edge
CL_W  = JTIP_E - CL_X0 + 1;
CL_Y0 = min(Y_BOT, -RA) - 1;                   // clamp's front edge
LOCK_W = WEDGE ? W_LT + W_TAB : PP_D;
SHIM_L = WC + 4.6;

x_clamp = 0;
x_lock  = x_clamp + (show_clamp ? CL_W + SP : 0);
x_wheel = x_lock + (show_lock ? LOCK_W + SP : 0);
x_tire  = x_wheel + (show_wheel ? wheel_od + SP : 0);
x_spc   = x_tire + (show_tire ? 2 * (SLEEVE_PART ? R_OUT : R) + SP : 0);
x_tw    = x_spc + (show_spc ? 12 + SP : 0);
x_pin   = x_tw + (show_tw ? W_OD + SP : 0);
x_shim  = x_pin + (show_pin ? P_HD + SP + 2 * P_RO + 6.2 + SP : 0);

names = [show_clamp ? "Clamp" : "", show_lock ? (WEDGE ? "Wedge" : "Bolt_Pad") : "", show_wheel ? "Wheel" : "", show_tire ? (SLEEVE_PART ? "Sleeve_TPU" : "Tire_TPU") : "",
         show_spc ? "Bearing_Spacer,Bearing_Spacer" : "", show_tw ? "Thrust_Washer,Thrust_Washer" : "", show_pin ? "Axle_Pin,Pin_Clip" : "", show_shims ? (NSH == 1 ? "Shim" : NSH == 2 ? "Shim,Shim" : NSH == 3 ? "Shim,Shim,Shim" : "Shim,Shim,Shim,Shim") : ""];
function join(v, i = 0) = i >= len(v) ? "" : str(v[i], (v[i] != "" && len([for (j = [i + 1 : 1 : len(v) - 1]) if (v[j] != "") 1]) > 0) ? "," : "", join(v, i + 1));
echo(str("[PARTS] ", join(names)));


// ---------------------------------------------------------------------
// In-use assembly (check mode only: _asm names one piece)
// ---------------------------------------------------------------------
W_D_NOM = W_NOM;   // wedge pushed in to the middle of its travel
module asm_piece() {
    if (_asm == "clamp") clamp();
    if (_asm == "desk") translate([PADE, -T / 2, -100]) cube([300, T, WC + 200]);
    if (_asm == "wall") translate([X_WALL - 20, -200, -100]) cube([20, 400, WC + 200]);
    if (_asm == "wheel") translate([XW, 0, TINE + (SLOT - WW) / 2]) wheel();
    if (_asm == "wheelpad" && WPAD > 0) { bw = SLEEVE ? 0 : 1;   // wrapped padding: worst case bulges 1 mm past each edge; a sleeve is exactly the wheel's width
        translate([XW, 0, TINE + (SLOT - WW) / 2 - bw]) difference() { cylinder(r = R_OUT + SEAM, h = WW + 2 * bw); translate([0, 0, -1]) cylinder(r = R, h = WW + 2 * bw + 2); } }   // worst case: overlap all the way round, edges bulging 1 mm
    if (_asm == "axle") { if (BEAR) translate([XW, 0, -6]) cylinder(d = PIN_D, h = G + 12); else translate([XW, 0, -(P_LAND + P_GW)]) axle_pin(); }
    if (_asm == "washers" && !BEAR) for (z = [TINE + (SLOT - WW) / 2 - TW, TINE + (SLOT + WW) / 2]) translate([XW, 0, z]) thrust_washer();
    if (_asm == "clip" && !BEAR) translate([XW, 0, -(P_GW - 0.15)]) pin_clip_centered();
    if (_asm == "wedge" && WEDGE)   // width → +x, height → down from the desk face, length → z with the thin end at z = −travel
        multmatrix([[0, 1, 0, SHIM_W + 0.3], [0, 0, -1, -T / 2 - PAD], [1, 0, 0, -W_D_NOM]]) wedge();
    if (_asm == "shims" && NSH > 0)
        for (i = [0 : NSH - 1]) translate([i * shim_thickness, Y_LEDGE, -2.3]) cube([shim_thickness, SH_H, WC + 4.6]);
    if (_asm == "nut" && !WEDGE) translate([BOLT_X, Y_BI - NUT_H + 0.15, BOLT_Z]) rotate([-90, 0, 0]) rotate(30) cylinder(d = (NUT_AF - 0.4) / cos(30), h = NUT_H - 0.3, $fn = 6);
    if (_asm == "bolt" && !WEDGE) translate([BOLT_X, -T / 2 - PAD - PP_H + 4, BOLT_Z]) rotate([90, 0, 0]) cylinder(d = BOLT_D, h = 50);
    if (_asm == "pad" && !WEDGE) translate([BOLT_X, -T / 2 - PAD, BOLT_Z]) rotate([90, 0, 0]) pressure_pad();
}

if (_asm != "") asm_piece(); else {
if (show_clamp) translate([x_clamp - CL_X0, -CL_Y0, 0]) clamp();
if (show_lock) {
    if (WEDGE) translate([x_lock, 0, 0]) wedge();
    else translate([x_lock + PP_D / 2, PP_D / 2, 0]) pressure_pad();
}
if (show_wheel) translate([x_wheel + R, R, 0]) wheel();
if (show_tire) translate([x_tire + R_OUT, R_OUT, 0]) { if (SLEEVE_PART) tpu_sleeve(); else tire_ring(); }
if (show_spc) for (i = [0, 1]) translate([x_spc + 6, 6 + i * 16, 0]) spacer();
if (show_tw) for (i = [0, 1]) translate([x_tw + W_OD / 2, W_OD / 2 + i * (W_OD + SP), 0]) thrust_washer();
if (show_pin) {
    translate([x_pin + P_HD / 2, P_HD / 2, 0]) axle_pin();                        // standing on its tip
    translate([x_pin + P_HD + SP + P_RO + 6.2, P_RO, 0]) pin_clip();             // to its right
}
if (show_shims) for (i = [0 : NSH - 1]) translate([x_shim + i * (SH_H + SP), 0, 0]) rotate(90) translate([0, -SH_H, 0]) shim();
}
