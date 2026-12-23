// @title Aluminum Extrusion Accessories
// @group Brackets, Clamps & Mounts
// =====================================================================
//  23_EXTRUSION_ACCESSORIES.SCAD — Accessories for Aluminum T-Slot / V-Slot Extrusion
//  T-nuts, corner brackets, end caps, slot covers, cable clips and panel clips
//  for 2020 (incl. V-Slot), 3030 and 4040 profiles.
// =====================================================================

include <BOSL2/std.scad>
include <BOSL2/screws.scad>

/* [1. Extrusion & Accessory] */
// Extrusion Profile [2020:2020 — 20 × 20 mm, 6 mm Slot (incl. V-Slot), 3030:3030 — 30 × 30 mm, 8 mm Slot, 4040:4040 — 40 × 40 mm, 8 mm Slot]
profile = "2020";

// Accessory [t_nut_slide:Slide-In T-Nut (Slides In From the End), t_nut_twist:Twist-In T-Nut (Drops In Anywhere, Turn 90°), corner_bracket:Corner Bracket (90° Joint), end_cap:End Cap, slot_cover:Slot Cover Strip (Hides Cables / Keeps Dirt Out), cable_clip:Cable Clip (Snaps Into the Slot), panel_clip:Panel Clip (Holds a Panel Against the Face)]
accessory = "t_nut_slide";

// How Many to Print [1:1, 2:2, 4:4, 6:6, 8:8, 10:10, 12:12, 20:20]
quantity = 4;

/* [2. Screw & T-Nut] */
// Screw Size [0:Auto (M5 for 2020, M6 for 3030, M8 for 4040), 3:M3, 4:M4, 5:M5, 6:M6, 8:M8] @show_if(accessory=t_nut_slide|t_nut_twist|corner_bracket|panel_clip)
screw_size = 0;

// How the T-Nut Holds the Screw [nut:Metal Nut Pressed In (Strongest), insert:Heat-Set Insert, thread:Printed Thread, clearance:Plain Hole (Screw + Nut Behind)] @show_if(accessory=t_nut_slide|t_nut_twist)
tnut_hold = "nut";

// T-Nut Length Along the Slot (mm) [0:Auto (Just Long Enough for the Nut), 8:8 mm, 10:10 mm, 12:12 mm, 15:15 mm, 20:20 mm] @show_if(accessory=t_nut_slide)
tnut_length = 0;

/* [3. Corner Bracket] */
// Leg Length [1:1 × Profile Width, 2:2 × Profile Width (Two Screws per Leg)] @show_if(accessory=corner_bracket)
bracket_legs = 1;

// Bracket Thickness (mm) [3:3 mm, 4:4 mm (Default), 5:5 mm, 6:6 mm] @show_if(accessory=corner_bracket)
bracket_thickness = 4;

// Alignment Keys That Sit in the Slots (Keeps the Joint Square) @show_if(accessory=corner_bracket|panel_clip)
alignment_keys = true;

// Screw Head Recess [counterbore:Counterbore (Socket / Button Head), countersink:Countersink (Flat Head), none:None] @show_if(accessory=corner_bracket|panel_clip)
head_recess = "counterbore";

/* [4. Slot Cover, Cable Clip & Panel Clip] */
// Slot Cover Length (mm) [50:50 mm, 100:100 mm, 150:150 mm, 200:200 mm, 250:250 mm] @show_if(accessory=slot_cover)
cover_length = 100;

// Cable Diameter (mm) [3:3 mm, 4:4 mm, 5:5 mm, 6:6 mm, 8:8 mm, 10:10 mm, 12:12 mm] @show_if(accessory=cable_clip)
cable_d = 6;

// Panel Thickness (mm) [2:2 mm, 3:3 mm (Acrylic), 4:4 mm, 5:5 mm, 6:6 mm (Plywood)] @show_if(accessory=panel_clip)
panel_thickness = 3;

// How Far the Clip Reaches Over the Panel (mm) [4:4 mm, 6:6 mm, 8:8 mm, 10:10 mm] @show_if(accessory=panel_clip)
panel_overlap = 6;

/* [5. Fit & Custom Profile] */
// Clearance in the Slot, per Side (mm) [0.1:0.10 mm (Tight), 0.15:0.15 mm (Standard), 0.2:0.20 mm, 0.3:0.30 mm (Loose)] @fit(free)
slot_clearance = 0.15;

// Metal Nut Pocket Fit (Added to the Nut Size, mm) [0:0.00 mm (Press Fit), 0.1:0.10 mm (Standard), 0.2:0.20 mm (Easy)] @fit(snug,2) @show_if(accessory=t_nut_slide|t_nut_twist, tnut_hold=nut)
nut_pocket_fit = 0.1;

// Slot Opening Override in mm (0 = Standard for the Profile; Measure Yours if Parts Don't Fit)
slot_override = 0;

// Lip Thickness Override in mm (0 = Standard; the Metal Lip Either Side of the Slot)
lip_override = 0;

/* [Hidden] */
$fn = 48;
eps = 0.01;

// [profile size, slot opening, lip thickness, cavity width under the lips, cavity depth from the face, default screw, center bore]
PROF = profile == "3030" ? [30, 8.2, 2.2, 16.5, 9.0, 6, 6.8] :
       profile == "4040" ? [40, 8.2, 4.3, 20.0, 12.2, 8, 6.8] :
                           [20, 6.2, 1.8, 11.0, 6.1, 5, 4.2];
SZ    = PROF[0];
SLOT  = slot_override > 0 ? slot_override : PROF[1];
LIP   = lip_override > 0 ? lip_override : PROF[2];
CAV_W = PROF[3];
CAV_D = PROF[4];
BORE  = PROF[6];
M_REQ = screw_size > 0 ? screw_size : (accessory == "t_nut_twist" ? (profile == "2020" ? 3 : 5) : PROF[5]);
CLR   = slot_clearance;

// metric nut across-flats / thickness, and heat-set insert hole diameter, by screw size
function nut_af(m) = m == 3 ? 5.5 : m == 4 ? 7 : m == 5 ? 8 : m == 6 ? 10 : 13;
function nut_t(m)  = m == 3 ? 2.4 : m == 4 ? 3.2 : m == 5 ? 4.0 : m == 6 ? 5.0 : 6.5;
function ins_d(m)  = m == 3 ? 4.0 : m == 4 ? 5.6 : m == 5 ? 6.4 : m == 6 ? 8.0 : 9.6;

// T-nut sizes (needed to decide what fits). Auto length: long enough for the requested nut's corners.
TN_L = tnut_length > 0 ? tnut_length : max(10, ceil(nut_af(M_REQ) / cos(30) + 1.4));
NECK_W = SLOT - 2 * CLR;                         // part that sits in the slot opening
NECK_H = max(0.6, LIP - 0.3);                    // a little thinner than the lip, so the screw pulls the nut up tight
BODY_W = CAV_W - 2 * CLR - 0.6;                  // part under the lips
BODY_H = max(1.6, CAV_D - LIP - 0.5);
TN_H   = NECK_H + BODY_H;
TW_LONG  = BODY_W;                               // twist-in: across the slot once turned
TW_SHORT = NECK_W;                               // twist-in: fits through the slot opening
TW_H     = min(BODY_H, CAV_D - LIP - 0.3);

// Does a screw-holding method fit?
// Slide-in: the load goes through the wide body under the lips, so the screw may pass straight through the
// narrow neck; the nut pocket sits in the body with its flats facing the sides (about 1 mm of wall).
// Twist-in: everything has to fit inside the slot-wide block.
IS_TNUT = accessory == "t_nut_slide" || accessory == "t_nut_twist";
W_NARROW = accessory == "t_nut_twist" ? TW_SHORT : NECK_W;
function fits(hold, m) =
    accessory == "t_nut_twist" ?
        (hold == "nut"    ? nut_af(m) + 1.6 <= TW_SHORT :
         hold == "insert" ? ins_d(m) + 1.2 <= TW_SHORT :
         hold == "thread" ? m + 1.6 <= TW_SHORT :
                            m + 0.4 + 1.2 <= TW_SHORT)
    :
        (hold == "nut"    ? nut_af(m) + nut_pocket_fit + 1.6 <= BODY_W && nut_af(m) / cos(30) <= TN_L - 0.6 && m + 0.4 <= BODY_W - 2 :
         hold == "insert" ? ins_d(m) + 1.2 <= NECK_W :
         hold == "thread" ? m + 1.6 <= NECK_W :
                            m + 0.4 <= BODY_W - 2);
function first_fit(list, m) = len(list) == 0 ? undef : fits(list[0], m) ? list[0] : first_fit([for (i = [1 : 1 : len(list) - 1]) list[i]], m);
SIZES = [8, 6, 5, 4, 3];
function largest_m(hold, upto) = let (c = [for (m = SIZES) if (m <= upto && fits(hold, m)) m]) len(c) ? c[0] : 3;
HOLD_TRY = IS_TNUT ? first_fit(concat([tnut_hold], [for (h = ["insert", "thread", "clearance"]) if (h != tnut_hold) h]), M_REQ) : tnut_hold;
HOLD     = IS_TNUT ? (is_undef(HOLD_TRY) ? "clearance" : HOLD_TRY) : tnut_hold;
M        = IS_TNUT && is_undef(HOLD_TRY) ? largest_m("clearance", M_REQ) : M_REQ;
HOLD_CHANGED = IS_TNUT && (HOLD != tnut_hold || M != M_REQ);

NUT_AF = nut_af(M);
NUT_T  = nut_t(M);
INS_D  = ins_d(M);
HOLE_D = M + 0.4;
HEAD_D = M * 1.9 + 0.6;          // socket / button head counterbore
// counterbore depth: up to a button head's height, but always leaving at least 2 mm under the head
CB_DEPTH = max(0, min(M * 0.65, (accessory == "corner_bracket" ? bracket_thickness : panel_thickness + 2.4) - 2));

function fmt(v) = round(v * 100) / 100;

// ---------------------------------------------------------------------
// T-nuts
// ---------------------------------------------------------------------
// screw-holding feature, cut from the body side (the side that faces into the extrusion)
module tnut_hold_cut(h_total) {
    if (HOLD == "nut") {
        // metal nut pocket from the bottom, plus the screw hole
        translate([0, 0, -eps]) cylinder(d = (NUT_AF + nut_pocket_fit) / cos(30), h = min(NUT_T, BODY_H - 0.4) + eps, $fn = 6);
        translate([0, 0, -1]) cylinder(d = HOLE_D, h = h_total + 2);
    } else if (HOLD == "insert") {
        translate([0, 0, -1]) cylinder(d = INS_D, h = h_total + 2);
    } else if (HOLD == "thread") {
        translate([0, 0, -eps]) screw_hole(str("M", M), length = h_total + 2 * eps, thread = true, anchor = BOTTOM, $slop = 0.1 + CLR * 0.5);
    } else {
        translate([0, 0, -1]) cylinder(d = HOLE_D, h = h_total + 2);
    }
}

// Slide-in: a T in cross-section (body under the lips, neck in the opening), printed body-down
module t_nut_slide() {
    L = TN_L;
    difference() {
        rotate([90, 0, 90]) linear_extrude(height = L, center = true)
            polygon([[-BODY_W / 2, 0], [BODY_W / 2, 0],
                      [BODY_W / 2, BODY_H - min(1.2, BODY_H * 0.4)], [BODY_W / 2 - min(1.2, BODY_H * 0.4), BODY_H],   // chamfered to fit the sloped cavity
                      [NECK_W / 2, BODY_H], [NECK_W / 2, TN_H], [-NECK_W / 2, TN_H], [-NECK_W / 2, BODY_H],
                      [-BODY_W / 2 + min(1.2, BODY_H * 0.4), BODY_H], [-BODY_W / 2, BODY_H - min(1.2, BODY_H * 0.4)]]);
        tnut_hold_cut(TN_H);
    }
}

// Twist-in: a block that passes through the slot lengthwise, then turns 90° to sit under the lips.
// Two opposite corners are rounded so it only turns one way and stops square.
module t_nut_twist() {
    difference() {
        linear_extrude(height = TW_H)
            intersection() {
                square([TW_SHORT, TW_LONG], center = true);
                union() {
                    circle(d = CAV_W - 2 * CLR - 0.2, $fn = 64);
                    // keep two opposite square corners as stops
                    polygon([[0, 0], [TW_SHORT, 0], [TW_SHORT, TW_LONG], [0, TW_LONG]]);
                    rotate(180) polygon([[0, 0], [TW_SHORT, 0], [TW_SHORT, TW_LONG], [0, TW_LONG]]);
                }
            }
        tnut_hold_cut(TW_H);
    }
}

// ---------------------------------------------------------------------
// Corner bracket (printed on its side so the layers run around the corner)
// ---------------------------------------------------------------------
BT = bracket_thickness;
LEG = SZ * bracket_legs;
KEY_W = SLOT - 2 * CLR;
KEY_H = min(LIP, 1.6);
module recess(depth_from) {
    if (head_recess == "counterbore") translate([0, 0, depth_from - CB_DEPTH]) cylinder(d = HEAD_D, h = CB_DEPTH + 1);
    else if (head_recess == "countersink") translate([0, 0, depth_from - (M * 2 - HOLE_D) / 2]) cylinder(d1 = HOLE_D, d2 = M * 2 + 0.4, h = (M * 2 - HOLE_D) / 2 + eps);
}
module corner_bracket() {
    gus = min(LEG, SZ) * 0.8;
    difference() {
        union() {
            // the L, lying on its side: X = leg A (on extrusion A), Y = leg B, Z = width (= profile size)
            linear_extrude(height = SZ)
                polygon([[0, 0], [LEG, 0], [LEG, BT], [BT + gus * 0.2, BT], [BT, BT + gus * 0.2], [BT, LEG], [0, LEG]]);
            // gussets on both edges, so the middle stays clear for the screw heads
            for (z = [0, SZ - BT * 0.8]) translate([0, 0, z])
                linear_extrude(height = BT * 0.8) polygon([[BT - eps, BT - eps], [BT + gus, BT - eps], [BT - eps, BT + gus]]);
            // alignment keys on the outside faces, in the slots (chamfered underneath so they print without support)
            if (alignment_keys) {
                translate([BT + 1, 0, SZ / 2]) rotate([0, 90, 0]) linear_extrude(height = LEG - BT - 1.5)
                    polygon([[-KEY_W / 2, 0], [KEY_W / 2, 0], [KEY_W / 2 - KEY_H * 0.4, -KEY_H], [-KEY_W / 2 + KEY_H * 0.4, -KEY_H]]);
                translate([0, BT + 1, SZ / 2]) rotate([-90, 0, 0]) rotate([0, 0, 90]) linear_extrude(height = LEG - BT - 1.5)
                    polygon([[-KEY_W / 2, 0], [KEY_W / 2, 0], [KEY_W / 2 - KEY_H * 0.4, -KEY_H], [-KEY_W / 2 + KEY_H * 0.4, -KEY_H]]);
            }
        }
        // screw holes through each leg at the slot centre line, with head recesses on the inside
        for (k = [0 : bracket_legs - 1]) {
            p = BT + (LEG - BT) * (k + 0.5) / bracket_legs + (bracket_legs == 1 ? 1 : 0);
            translate([p, -KEY_H - 1, SZ / 2]) rotate([-90, 0, 0]) { cylinder(d = HOLE_D, h = BT + KEY_H + 3); recess(BT + KEY_H + 1); }
            translate([-KEY_H - 1, p, SZ / 2]) rotate([0, 90, 0]) { cylinder(d = HOLE_D, h = BT + KEY_H + 3); recess(BT + KEY_H + 1); }
        }
    }
}

// ---------------------------------------------------------------------
// End cap: a plate with a tab into each slot and a pin into the centre bore
// ---------------------------------------------------------------------
CAP_T = 2.5;
module end_cap() {
    tab_l = min(6, SZ * 0.3);
    tab_h = LIP + 1.2;
    union() {
        linear_extrude(height = CAP_T) offset(r = 1.5) square(SZ - 3, center = true);
        for (a = [0 : 90 : 270]) rotate(a)
            translate([SZ / 2 - LIP - 0.3, 0, CAP_T - eps]) {
                // tab in the slot opening, with a small barb that snaps under the lip
                translate([-tab_l / 2, -(SLOT - 2 * CLR) / 2, 0]) cube([tab_l / 2 + 0.3, SLOT - 2 * CLR, tab_h]);
                translate([0.3 - 0.01, -(SLOT - 2 * CLR) / 2, tab_h - 0.8]) rotate([-90, 0, 0])
                    linear_extrude(height = SLOT - 2 * CLR) polygon([[0, 0], [0.5, 0.4], [0, 0.8]]);
            }
        translate([0, 0, CAP_T - eps]) cylinder(d = BORE - 2 * CLR, h = min(6, SZ * 0.3), $fn = 32);
    }
}

// ---------------------------------------------------------------------
// Slot cover and cable clip share the snap-in legs
// ---------------------------------------------------------------------
LEG_W   = SLOT - 2 * CLR;              // both legs together
LEG_T   = max(0.9, LEG_W * 0.2);       // each leg's thickness (flexes inward to snap in)
LEG_H   = LIP + 1.0;
BARB    = min(0.6, (CAV_W - SLOT) / 4);
module snap_legs_2d() {
    for (s = [-1, 1]) {
        translate([s > 0 ? LEG_W / 2 - LEG_T : -LEG_W / 2, -LEG_H]) square([LEG_T, LEG_H + eps]);
        // barb that catches under the lip
        translate([s * LEG_W / 2, -LEG_H]) polygon(s > 0 ? [[0, 0], [BARB, 0.7], [0, 1.4]] : [[0, 0], [-BARB, 0.7], [0, 1.4]]);
    }
}
module slot_cover() {
    cap_w = SLOT + 2.4;
    // printed cap-down along the bed with the legs pointing up: the profile is drawn in X/Y (cap at the
    // top, legs below), flipped, then laid along X
    translate([0, 0, 1.2]) rotate([90, 0, 90]) linear_extrude(height = cover_length)
        mirror([0, 1, 0]) union() {
            translate([-cap_w / 2, 0]) offset(r = 0.4) offset(delta = -0.4) square([cap_w, 1.2]);
            snap_legs_2d();
        }
}
module cable_clip() {
    r_in  = cable_d / 2 + 0.2;
    wall  = max(1.4, cable_d * 0.18);
    base_t = 1.6;
    open_w = cable_d * 0.75;
    linear_extrude(height = 8)
        union() {
            translate([-max(SLOT + 2.4, 2 * (r_in + wall)) / 2, 0]) square([max(SLOT + 2.4, 2 * (r_in + wall)), base_t]);
            snap_legs_2d();
            translate([0, base_t + r_in - 0.3])
                difference() {
                    circle(r = r_in + wall);
                    circle(r = r_in);
                    translate([-open_w / 2, 0]) square([open_w, r_in + wall + 1]);       // snap-in opening at the top
                    translate([-(r_in + wall + 1), -(r_in + wall + 1)]) square([2 * (r_in + wall + 1), r_in * 0.4]);   // flat under the ring
                }
        }
}

// ---------------------------------------------------------------------
// Panel clip: a block whose underside steps down past the panel; printed top-down
// ---------------------------------------------------------------------
PC_W = 12;
// The panel's edge rests on the extrusion's face, butted against a step just past the screw head;
// the clip reaches panel_overlap mm over it and presses it down onto the face
PC_STEP = max(HEAD_D / 2 + 1, SLOT / 2 + 1.5);      // from the slot centre to where the panel edge sits
module panel_clip() {
    lip_t = 2.4;
    reach = PC_STEP + panel_overlap;
    back  = max(HEAD_D / 2 + 2, 6);         // behind the screw
    H     = panel_thickness + lip_t;
    // drawn upside down (top face on the bed): x across the extrusion face, z = depth
    difference() {
        union() {
            translate([-back, -PC_W / 2, 0]) cube([back + reach, PC_W, H]);
            if (alignment_keys)          // key into the slot, now on top (it's the underside in use)
                translate([-KEY_W / 2, -PC_W / 2, H - eps]) cube([KEY_W, PC_W, KEY_H]);
        }
        // the panel sits in this step (open on top while printing, so no support is needed)
        translate([PC_STEP, -PC_W / 2 - 1, lip_t]) cube([reach, PC_W + 2, panel_thickness + 1]);
        // screw hole with the head recess on the face that's up in use (on the bed while printing)
        translate([0, 0, -1]) cylinder(d = HOLE_D, h = H + KEY_H + 2);
        if (head_recess == "counterbore") translate([0, 0, -eps]) cylinder(d = HEAD_D, h = CB_DEPTH + eps);
        else if (head_recess == "countersink") translate([0, 0, -eps]) cylinder(d1 = M * 2 + 0.4, d2 = HOLE_D, h = (M * 2 + 0.4 - HOLE_D) / 2 + eps);
    }
}

// ---------------------------------------------------------------------
// Output
// ---------------------------------------------------------------------
function cell() =
    accessory == "corner_bracket" ? [LEG + 6, LEG + 6] :
    accessory == "end_cap" ? [SZ + 4, SZ + 4] :
    accessory == "slot_cover" ? [cover_length + 4, SLOT + 8] :
    accessory == "cable_clip" ? [max(SLOT + 2.4, cable_d * 1.6 + 4) + 4, 12] :
    accessory == "panel_clip" ? [PC_STEP + panel_overlap + 14, PC_W + 4] :
    accessory == "t_nut_twist" ? [TW_SHORT + 4, TW_LONG + 4] : [TN_L + 4, BODY_W + 4];
cols = max(1, ceil(sqrt(quantity)));

function hold_text() =
    HOLD == "nut" ? str("press an M", M, " nut into the pocket") :
    HOLD == "insert" ? str("heat-set an M", M, " insert (hole Ø", INS_D, ")") :
    HOLD == "thread" ? str("printed M", M, " thread") : str("plain Ø", fmt(HOLE_D), " hole for an M", M, " screw and nut");

name = profile;
desc = accessory == "t_nut_slide" ? str("Slide-in T-nut ", TN_L, " mm long, ", hold_text(), " | Slide in from the end of the extrusion")
     : accessory == "t_nut_twist" ? str("Twist-in T-nut, ", hold_text(), " | Push in lengthwise, then turn 90° clockwise until it stops")
     : accessory == "corner_bracket" ? str("Corner bracket ", LEG, " × ", LEG, " × ", SZ, " mm, ", bracket_legs, " M", M, " screw", bracket_legs > 1 ? "s" : "", " per leg", alignment_keys ? ", keys in the slots" : "")
     : accessory == "end_cap" ? "End cap: tabs snap into the slots, pin fits the centre bore"
     : accessory == "slot_cover" ? str("Slot cover ", cover_length, " mm: press into the slot")
     : accessory == "cable_clip" ? str("Cable clip for Ø", cable_d, " mm: snap into the slot, press the cable in")
     : str("Panel clip for ", panel_thickness, " mm panels: the panel edge rests on the extrusion face ", fmt(PC_STEP), " mm from the slot centre, the clip reaches ", panel_overlap, " mm over it | M", M, " screw into a T-nut");
echo(str("[SPEC] ", name, " extrusion (slot ", SLOT, " mm, lip ", LIP, " mm) | ", desc, " | Qty: ", quantity));
if (HOLD_CHANGED)
    echo(str("[SPEC] WARNING: ", tnut_hold == "nut" ? str("An M", M_REQ, " nut") : tnut_hold == "insert" ? str("An M", M_REQ, " heat-set insert") : tnut_hold == "thread" ? str("An M", M_REQ, " printed thread") : str("An M", M_REQ, " hole"),
             " doesn't fit this ", accessory == "t_nut_twist" ? str("twist-in T-nut (it has to pass through the ", fmt(TW_SHORT), " mm slot)")
                                 : (tnut_hold == "nut" && nut_af(M_REQ) / cos(30) > TN_L - 0.6) ? str(TN_L, " mm long T-nut (set the length to Auto)")
                                 : str("T-nut (", fmt(NECK_W), " mm wide in the slot)"),
             ", so it uses: ", hold_text(), "."));

for (i = [0 : quantity - 1]) translate([(i % cols) * cell()[0], floor(i / cols) * cell()[1], 0])
    if (accessory == "t_nut_slide") t_nut_slide();
    else if (accessory == "t_nut_twist") t_nut_twist();
    else if (accessory == "corner_bracket") corner_bracket();
    else if (accessory == "end_cap") end_cap();
    else if (accessory == "slot_cover") slot_cover();
    else if (accessory == "cable_clip") cable_clip();
    else panel_clip();

// ---- shopping list
NUT_P = str("part=nut;unit_system=metric;thread_type=iso;size=M", M);
if (IS_TNUT) {
    echo(str("[BOM] ", quantity, "|M", M, " socket or button-head screw (your part + ", ceil(SZ * 0.3), " mm)|buy||", "|"));
    if (HOLD == "nut") echo(str("[BOM] ", quantity, "|M", M, " hex nut|buy_or_print|Presses into the T-nut|01_fasteners.scad|", NUT_P));
    if (HOLD == "insert") echo(str("[BOM] ", quantity, "|M", M, " brass heat-set insert|buy||", "|"));
    if (HOLD == "clearance") echo(str("[BOM] ", quantity, "|M", M, " hex nut (behind the T-nut)|buy||", "|"));
} else if (accessory == "corner_bracket" || accessory == "panel_clip") {
    per = accessory == "corner_bracket" ? 2 : 1;
    echo(str("[BOM] ", per * quantity, "|M", M, " socket or button-head screw, ", ceil(SZ * 0.4) + 4, " mm|buy||", "|"));
    echo(str("[BOM] ", per * quantity, "|", profile, " T-nut for M", M, "|buy_or_print|Slide-in T-nuts from this category|23_extrusion_accessories.scad|accessory=t_nut_slide;profile=", profile));
}
