// @title Cable Management
// @group Electrical, Cable & Enclosures
// Cable straps and push-in clips sized to the actual cable (Romex NM-B, Cat5e/6/6A, coax, cords), multi-cable
// clips, cable combs for neat parallel runs, screw-down zip-tie mounts, low-voltage J-hooks, under-desk trays,
// surface raceway with a snap-on lid, and snap-on wire markers with text. Clips, J-hooks, trays and markers
// print standing on their end: every layer is the same outline, so there are no overhangs.
include <BOSL2/std.scad>
include <lib/hf_text.scad>

/* [1. What to Make] */
// Item [strap:Cable Strap — Screw-Down Saddle, snap:Push-In Clip (One Cable), multi:Multi-Cable Clip (Side by Side), comb:Cable Comb (Neat Parallel Runs), tie_mount:Zip-Tie Mount (Screw-Down), j_hook:J-Hook (Low-Voltage Bundles), desk_tray:Under-Desk Cable Tray, raceway:Surface Raceway + Snap-On Lid, marker:Snap-On Wire Marker (Flag Label)]
item = "strap";

// Cable [nm14_2:14/2 NM-B Romex (9.4 × 4.5 mm), nm12_2:12/2 NM-B Romex (10.7 × 4.8 mm), nm10_2:10/2 NM-B Romex (12.8 × 5.5 mm), nm14_3:14/3 NM-B Romex (12.1 × 4.5 mm), nm12_3:12/3 NM-B Romex (13.3 × 4.8 mm), nm10_3:10/3 NM-B Romex (16.0 × 5.6 mm), cat5e:Cat5e (Ø5.3 mm), cat6:Cat6 (Ø6.2 mm), cat6a:Cat6A (Ø7.6 mm), rg6:RG6 Coax (Ø6.9 mm), rg59:RG59 Coax (Ø6.1 mm), usb:USB / Phone Charging Cable (Ø3.5 mm), cord18:18/3 SJT Appliance Cord (Ø7.6 mm), cord16:16/3 SJTW Extension Cord (Ø8.4 mm), mc12:12/2 MC Armored (Ø12.7 mm), custom:Custom — Measure Yours] @show_if(item=strap|snap|multi|comb|marker)
cable = "nm14_2";

// Cable Width — the Wide Side (mm) [2:0.1:40] @show_if(cable=custom)
custom_w = 8;

// Cable Height — the Thin Side, Same as Width for Round (mm) [2:0.1:40] @show_if(cable=custom)
custom_h = 8;

// Flat Cable Lies [flat:Flat — Wide Side Against the Wall, edge:On Edge — Narrow Side Against the Wall] @show_if(item=strap|snap|multi|comb, cable=nm14_2|nm12_2|nm10_2|nm14_3|nm12_3|nm10_3|custom)
lay = "flat";

// Number of Cables [2:2, 3:3, 4:4, 5:5, 6:6, 8:8] @show_if(item=multi)
count = 3;

/* [2. Size & Mounting] */
// Clip Width — Along the Cable (mm) [8:8 mm, 10:10 mm, 12:12 mm (Default), 15:15 mm, 20:20 mm, 25:25 mm] @show_if(item=strap|snap|multi)
width = 12;

// How It Mounts [screws:Screws, adhesive:Adhesive Strip / Pad (No Holes)] @show_if(item=snap|multi|tie_mount|raceway)
mount = "screws";

// Screw Tabs [1:One Side, 2:Both Sides (Default)] @show_if(item=strap|snap|multi)
tabs = 2;

// Screw Size [3.5:#6 / M3.5, 4:#8 / M4 (Default), 5:#10 / M5] @show_if(item=strap|snap|multi|tie_mount|j_hook|desk_tray|raceway)
screw_d = 4;

/* [3. Comb] */
// Rows @show_if(item=comb) [1:1, 2:2, 3:3, 4:4, 6:6]
rows = 2;

// Columns @show_if(item=comb) [2:2, 3:3, 4:4, 5:5, 6:6, 8:8, 10:10, 12:12]
cols = 6;

/* [4. Zip-Tie Mount] */
// Zip-Tie Width [2.5:Small (2.5 mm), 3.6:Standard (3.6 mm), 4.8:Heavy (4.8 mm), 7.6:Extra Heavy (7.6 mm)] @show_if(item=tie_mount)
tie_w = 3.6;

// Tie Directions [cross:Both Ways (Cross Tunnels), one:One Way] @show_if(item=tie_mount)
tie_dirs = "cross";

/* [5. J-Hook] */
// Bundle Size [19.05:3/4" (19 mm), 25.4:1" (25 mm), 33.3:1-5/16" (33 mm — Default), 50.8:2" (51 mm), 76.2:3" (76 mm), 101.6:4" (102 mm)] @show_if(item=j_hook)
bundle = 33.3;

// J-Hook Width (mm) [15:15 mm, 20:20 mm, 25:25 mm (Default), 30:30 mm, 40:40 mm] @show_if(item=j_hook)
hook_w = 25;

/* [6. Desk Tray] */
// Tray Width — Front to Back (mm) [60:60 mm, 80:80 mm (Default), 100:100 mm, 120:120 mm] @show_if(item=desk_tray)
tray_w = 80;

// Tray Depth — How Far It Hangs (mm) [40:40 mm, 50:50 mm (Default), 60:60 mm, 80:80 mm] @show_if(item=desk_tray)
tray_d = 50;

// Section Length — Printed Standing Up (mm) [100:100 mm, 150:150 mm (Default), 200:200 mm, 250:250 mm] @show_if(item=desk_tray)
tray_len = 150;

/* [7. Raceway] */
// Inside Width (mm) [10:10 mm, 16:16 mm (Default), 22:22 mm, 30:30 mm, 40:40 mm] @show_if(item=raceway)
race_w = 16;

// Inside Height (mm) [8:8 mm, 10:10 mm (Default), 12:12 mm, 16:16 mm, 20:20 mm] @show_if(item=raceway)
race_h = 10;

// Section Length (mm) [100:100 mm, 150:150 mm, 200:200 mm (Default), 250:250 mm, 300:300 mm] @show_if(item=raceway)
race_len = 200;

/* [8. Wire Marker] */
// Marker Text @show_if(item=marker)
marker_text = "CKT 12";

// Second Line (Optional) @show_if(item=marker)
marker_text2 = "";

// Flag Length — Along the Cable (mm) [20:20 mm, 25:25 mm, 30:30 mm (Default), 40:40 mm, 50:50 mm, 60:60 mm] @show_if(item=marker)
flag_len = 30;

// Flag Height (mm) [8:8 mm, 10:10 mm, 12:12 mm (Default), 15:15 mm, 20:20 mm] @show_if(item=marker)
flag_h = 12;

// Text Style [inlay:Inlaid Flush (Two Colors), raised:Raised (Two Colors, or One), engraved:Engraved (One Color)] @show_if(item=marker)
text_style = "inlay";

// Icon / Logo With the Text [none:None, lightning:⚡ Lightning, warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Your Logo (Upload Below)] @show_if(item=marker)
icon = "none";

// Icon on the Left @show_if(item=marker, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_left = true;

// Icon on the Right @show_if(item=marker, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_right = false;

// Icon on Top @show_if(item=marker, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_top = false;

// Icon on the Bottom @show_if(item=marker, icon=lightning|warning|ground|outlet|power|bulb|arrow|check|home|star|heart|logo)
icon_bottom = false;

// Your Logo (SVG) — Use the 🖼️ Upload Button @show_if(item=marker, icon=logo)
logo_file = "";

/* [Hidden] */
logo_path = "";         // set by the server from logo_file
color_part = "all";     // the server renders "Base" and "Text" separately for two-color prints
$fn = 48;
eps = 0.01;

// nominal outside sizes [wide, thin] in mm (Southwire Romex SIMpull NM-B spec sheet; the others are typical)
function cable_size(c) =
    c == "nm14_2" ? [9.45, 4.47] : c == "nm12_2" ? [10.72, 4.83] : c == "nm10_2" ? [12.83, 5.54] :
    c == "nm14_3" ? [12.14, 4.47] : c == "nm12_3" ? [13.31, 4.83] : c == "nm10_3" ? [16.0, 5.59] :
    c == "cat5e" ? [5.3, 5.3] : c == "cat6" ? [6.2, 6.2] : c == "cat6a" ? [7.6, 7.6] :
    c == "rg6" ? [6.9, 6.9] : c == "rg59" ? [6.1, 6.1] : c == "usb" ? [3.5, 3.5] :
    c == "cord18" ? [7.6, 7.6] : c == "cord16" ? [8.4, 8.4] : c == "mc12" ? [12.7, 12.7] :
    [max(custom_w, custom_h), min(custom_w, custom_h)];
CS = cable_size(cable);
ROUND = abs(CS[0] - CS[1]) < 0.3;
CNAME = cable == "custom" ? (ROUND ? str("Ø", CS[0], " mm cable") : str(CS[0], " × ", CS[1], " mm cable")) :
        cable == "nm14_2" ? "14/2 NM-B" : cable == "nm12_2" ? "12/2 NM-B" : cable == "nm10_2" ? "10/2 NM-B" :
        cable == "nm14_3" ? "14/3 NM-B" : cable == "nm12_3" ? "12/3 NM-B" : cable == "nm10_3" ? "10/3 NM-B" :
        cable == "cat5e" ? "Cat5e" : cable == "cat6" ? "Cat6" : cable == "cat6a" ? "Cat6A" : cable == "rg6" ? "RG6" :
        cable == "rg59" ? "RG59" : cable == "usb" ? "USB cable" : cable == "cord18" ? "18/3 cord" : cable == "cord16" ? "16/3 cord" : "12/2 MC";
NM = cable[0] == "n" && cable[1] == "m";
EDGE = lay == "edge" && !ROUND;
CLR = item == "strap" ? [0.5, 0.0] : item == "marker" ? [0.3, 0.3] : [0.6, 0.4];   // straps pinch a little in thickness
CX = (EDGE ? CS[1] : CS[0]) + (EDGE ? CLR[1] : CLR[0]);                             // across, along the wall
CY = (EDGE ? CS[0] : CS[1]) + (EDGE ? CLR[0] : CLR[1]);                             // away from the wall
ADH = mount == "adhesive" && (item == "snap" || item == "multi" || item == "tie_mount" || item == "raceway");
SD = screw_d;
WT = 2.2;                               // clip wall
TT = 3.5;                               // screw tab thickness
TABL = 2 * SD + 3;                      // screw tab length (hole in the middle)
CW = max(width, 2 * SD + 3);            // clip width: room for the countersink
WOOD = SD < 3.8 ? "#6 / M3.5" : SD < 4.6 ? "#8 / M4" : "#10 / M5";

// stadium (rounded slot) w × h centered at the origin; a circle when w == h
module cable_2d(w, h) {
    d = min(w, h);
    if (abs(w - h) < 0.05) circle(d = w);
    else hull() for (s = [-1, 1]) translate(w > h ? [s * (w - h) / 2, 0] : [0, s * (h - w) / 2]) circle(d = d);
}

// Countersunk screw hole along Y (into the wall) for parts printed on their end: teardrop shank, point up (+Z,
// the print direction), cone on the face at y = face.
module tab_hole(x, face, z) {
    translate([x, face / 2, z]) teardrop(d = SD + 0.4, h = face + 2, $fn = 24);
    translate([x, face + eps, z]) rotate([90, 0, 0]) cylinder(d1 = 2 * SD + 0.6, d2 = SD + 0.4, h = SD * 0.5 + 0.3 + eps, $fn = 32);
    echo(str("[ACCESS] ", x, ",", face, ",", z, ",0,1,0"));
}

// ------------------------------------------------------------------ strap: saddle over the cable, cable against the wall
XS = CX / 2 + WT;                       // half width of the saddle
module strap_2d() {
    x0 = tabs == 2 ? -(XS + TABL) : -XS;
    difference() {
        offset(r = -1.2) offset(r = 1.2) union() {
            intersection() { translate([0, CY / 2]) offset(r = WT) cable_2d(CX, CY); translate([-500, 0]) square([1000, 500]); }
            translate([x0, 0]) square([XS + TABL - x0, TT]);
        }
        translate([0, CY / 2]) cable_2d(CX, CY);
        translate([-500, -500]) square([1000, 500]);
    }
}
module strap() {
    difference() {
        linear_extrude(CW) strap_2d();
        tab_hole(XS + TABL / 2, TT, CW / 2);
        if (tabs == 2) tab_hole(-(XS + TABL / 2), TT, CW / 2);
    }
}

// ------------------------------------------------------------------ push-in clips: a back, the cable, and lips to push it past
BASE = 2.0;
MOUTH = max(CX * 0.78, CX - 3);
function snap_xs(n) = [for (i = [0 : 1 : n - 1]) (i - (n - 1) / 2) * (CX + WT)];
module snap_2d(n) {
    xs = snap_xs(n);
    yc = BASE + CY / 2;
    top = yc + CY / 2 + WT;
    xl = xs[0] - XS; xr = xs[n - 1] + XS;
    difference() {
        offset(r = -1) offset(r = 1) union() {
            for (x = xs) translate([x, yc]) offset(r = WT) cable_2d(CX, CY);
            translate([xl, 0]) square([xr - xl, yc]);
            if (!ADH) {
                translate([xr - 1, 0]) square([TABL + 1, TT]);
                if (tabs == 2) translate([xl - TABL, 0]) square([TABL + 1, TT]);
            }
        }
        for (x = xs) {
            translate([x, yc]) cable_2d(CX, CY);
            translate([x - MOUTH / 2, yc]) square([MOUTH, CY + WT + 5]);
            polygon([[x - MOUTH / 2, top - 1.2], [x + MOUTH / 2, top - 1.2], [x + MOUTH / 2 + 1.4, top + 0.2], [x - MOUTH / 2 - 1.4, top + 0.2]]);   // lead-in
        }
    }
}
module snap_clip(n) {
    xs = snap_xs(n);
    difference() {
        linear_extrude(CW) snap_2d(n);
        if (!ADH) {
            tab_hole(xs[n - 1] + XS + TABL / 2, TT, CW / 2);
            if (tabs == 2) tab_hole(xs[0] - XS - TABL / 2, TT, CW / 2);
        }
    }
}

// ------------------------------------------------------------------ cable comb: holes with slits to the top edge (fingers flex)
CT = 6;
CPX = CX + 3.4; CPY = CY + 4.5;
SLIT = max(1.2, min(CX, CY) * 0.55);
COMB_W = cols * CPX + 6; COMB_H = rows * CPY + 7;
module comb_2d() {
    xs = [for (i = [0 : 1 : cols - 1]) (i - (cols - 1) / 2) * CPX];
    ys = [for (j = [0 : 1 : rows - 1]) (j - (rows - 1) / 2) * CPY - 1.5];
    difference() {
        offset(r = 3) offset(r = -3) translate([-COMB_W / 2, -COMB_H / 2]) square([COMB_W, COMB_H]);
        for (x = xs) {
            for (y = ys) translate([x, y]) cable_2d(CX, CY);
            translate([x - SLIT / 2, ys[0]]) square([SLIT, COMB_H]);
            translate([x, COMB_H / 2]) polygon([[-SLIT / 2 - 1.3, 0.1], [SLIT / 2 + 1.3, 0.1], [SLIT / 2, -1.6], [-SLIT / 2, -1.6]]);
        }
    }
}
module comb() { linear_extrude(CT) comb_2d(); }

// ------------------------------------------------------------------ zip-tie mount: countersunk screw under gable-roofed tie tunnels
TW_ = tie_w + 1;                        // tunnel width
TFLOOR = 3.5;                           // plastic under the screw head
T0 = ADH ? 1.6 : TFLOOR + 0.3;          // tunnel floor (just above the flush screw head)
T1 = T0 + 2.0;                          // tunnel side height (ties are 1–1.6 mm thick)
TM_H = T1 + TW_ / 2 + 1.8;
TM_S = max(18, TW_ + 2 * SD + 9, ADH ? 22 : 0);
module tunnel(rot) {
    rotate([0, 0, rot]) rotate([90, 0, 0]) linear_extrude(TM_S + 2, center = true)
        polygon([[-TW_ / 2, T0], [TW_ / 2, T0], [TW_ / 2, T1], [0, T1 + TW_ / 2], [-TW_ / 2, T1]]);   // 45° roof, no bridge
}
module tie_mount() {
    difference() {
        hull() {
            linear_extrude(1) offset(r = 3) square(TM_S - 6, center = true);
            translate([0, 0, TM_H - 1]) linear_extrude(1) offset(r = 2) square(TM_S - 9, center = true);
        }
        tunnel(0);
        if (tie_dirs == "cross") tunnel(90);
        if (!ADH) {
            translate([0, 0, -1]) cylinder(d = SD + 0.4, h = TFLOOR + 2, $fn = 24);
            translate([0, 0, TFLOOR - SD * 0.5 - 0.3]) cylinder(d1 = SD + 0.4, d2 = 2 * SD + 0.6, h = SD * 0.5 + 0.3 + eps, $fn = 32);
            translate([0, 0, TFLOOR]) cylinder(d = 2 * SD + 1, h = TM_H, $fn = 32);       // driver access from the top
            echo(str("[ACCESS] 0,0,", TFLOOR, ",0,0,1"));
        }
    }
}

// ------------------------------------------------------------------ J-hook: plate on the joist, arm out, lip up (profile: x = up, y = out)
JT = bundle < 30 ? 4 : bundle < 60 ? 5 : 6;      // hook thickness
JPT = max(5, JT);                                 // plate thickness
JR = bundle / 2;
JXC = JT + JR; JYC = JPT + JR;                    // bundle center
JLIP = JR * 0.55;                                 // how far the far lip rises past the center
JH1 = JXC + JLIP + JT + SD + 4;                   // screw 1: above the lip, clear shot for the driver
JH2 = JH1 + 2 * SD + 8;
JPH = JH2 + SD + 5;                               // plate height
module j_hook_2d() {
    difference() {
        union() {
            square([JPH, JPT]);
            intersection() {
                translate([JXC, JYC]) circle(r = JR + JT, $fn = 96);
                union() {
                    translate([-500, -500]) square([500 + JXC, 1000]);                   // the U below the center
                    translate([JXC - eps, JYC]) square([JLIP, 500]);                     // the far lip
                }
            }
            translate([JXC + JLIP, JYC + JR + JT / 2]) circle(d = JT, $fn = 32);       // round the lip's top
        }
        translate([JXC, JYC]) circle(r = JR, $fn = 96);
        translate([JXC, JYC]) square([500, JR]);                                       // open above the center (near side)
    }
}
module j_hook() {
    difference() {
        linear_extrude(hook_w) offset(r = -1) offset(r = 1) j_hook_2d();
        tab_hole_x(JH1); tab_hole_x(JH2);
    }
}
module tab_hole_x(x) { tab_hole(x, JPT, hook_w / 2); }
J_CAT6 = floor(0.55 * pow(bundle / 6.2, 2));

// ------------------------------------------------------------------ under-desk tray (profile: x = front to back, y = down from the desk)
DWT = 3; DFT = 4; DFL = 2 * SD + 8;
module tray_2d() {
    offset(r = -1.5) offset(r = 1.5) union() {
        translate([-DFL, 0]) square([DFL + DWT, DFT]);
        translate([tray_w - DWT, 0]) square([DFL + DWT, DFT]);
        square([DWT, tray_d]);
        translate([tray_w - DWT, 0]) square([DWT, tray_d]);
        translate([0, tray_d - DWT]) square([tray_w, DWT]);
    }
}
TRAY_ZS = tray_len <= 120 ? [20, tray_len - 20] : [20, tray_len / 2, tray_len - 20];
module desk_tray() {
    win = 12; pitch = 19;
    nx = floor((tray_w - 2 * DWT - 10) / pitch); nz = floor((tray_len - 24) / pitch);
    ny = floor((tray_d - DFT - DWT - 14) / pitch);
    difference() {
        linear_extrude(tray_len) tray_2d();
        for (z = TRAY_ZS) { tab_hole(-DFL / 2, DFT, z); tab_hole(tray_w + DFL / 2, DFT, z); }
        // diamond windows (45° sides, so they print standing up): bottom and both walls
        for (i = [0 : 1 : nx - 1], k = [0 : 1 : nz - 1])
            translate([tray_w / 2 + (i - (nx - 1) / 2) * pitch, tray_d - DWT / 2, tray_len / 2 + (k - (nz - 1) / 2) * pitch]) rotate([0, 45, 0]) cube([win / sqrt(2), DWT + 2, win / sqrt(2)], center = true);
        if (ny > 0) for (x = [DWT / 2, tray_w - DWT / 2], j = [0 : 1 : ny - 1], k = [0 : 1 : nz - 1])
            translate([x, DFT + 10 + j * pitch + win / 2, tray_len / 2 + (k - (nz - 1) / 2) * pitch]) rotate([45, 0, 0]) cube([DWT + 2, win / sqrt(2), win / sqrt(2)], center = true);
    }
}

// ------------------------------------------------------------------ raceway: base channel + lid that snaps over ridges on the walls
RW = 1.6; RF = 1.8; RL = 1.6;           // wall, floor, lid thickness
RO = race_w / 2 + RW;                   // outside half-width of the base
RT = RF + race_h;                       // top of the base walls
RRG = 0.45;                             // ridge height
LEG = 6;                                // lid leg length
RC = 0.15;                              // clearance
module ridge(o, t) { polygon([[o - eps, t - 2.6], [o + RRG, t - 2.6 + RRG], [o + RRG, t - 1.6], [o - eps, t - 1.6 + RRG]]); }   // 45° faces
module race_base_2d() {
    difference() {
        union() { translate([-RO, 0]) square([2 * RO, RT]); for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) ridge(RO, RT); }
        translate([-race_w / 2, RF]) square([race_w, race_h + 1]);
    }
}
// in use: lid top sits on the walls, legs hang down outside them with a groove that takes the ridge
LO = RO + RC;                           // inside face of the legs
LT_ = 1.3 + RRG + RC;                   // leg thickness
module race_lid_2d_use() {
    difference() {
        union() {
            translate([-LO - LT_, RT]) square([2 * (LO + LT_), RL]);
            for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) translate([LO, RT - LEG]) square([LT_, LEG + eps]);
        }
        for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) offset(delta = RC) ridge(RO, RT);
        for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) polygon([[LO - eps, RT - LEG - eps], [LO + 0.7, RT - LEG - eps], [LO - eps, RT - LEG + 0.7]]);   // lead-in
    }
}
RACE_ZS = [for (z = [25 : 100 : race_len - 20]) z];
module raceway(which) {
    if (which != "Lid") difference() {
        rotate([90, 0, 0]) translate([0, 0, -race_len]) linear_extrude(race_len) race_base_2d();
        if (!ADH) for (y = RACE_ZS) {
            translate([0, y, -1]) cylinder(d = SD + 0.4, h = RF + 2, $fn = 24);
            translate([0, y, RF - SD * 0.5 - 0.3]) cylinder(d1 = SD + 0.4, d2 = 2 * SD + 0.6, h = SD * 0.5 + 0.3 + eps, $fn = 32);
            echo(str("[ACCESS] 0,", y, ",", RF, ",0,0,1"));
        }
    }
    // lid prints top-down beside the base
    if (which != "Base") translate([2 * (LO + LT_) + 2 * RO + 6, 0, RT + RL])
        mirror([0, 0, 1]) rotate([90, 0, 0]) translate([0, 0, -race_len]) linear_extrude(race_len) race_lid_2d_use();
}

// ------------------------------------------------------------------ wire marker: C-sleeve around the cable + a flag with text
MW = 1.5;                               // sleeve wall
MFT = 2.2;                              // flag thickness
MCX = CS[0] + CLR[0]; MCY = CS[1] + CLR[1];
MTOP = MCY / 2 + MW;
module marker_2d() {
    difference() {
        union() {
            offset(r = MW) cable_2d(MCX, MCY);
            translate([-MFT / 2, MTOP - 1]) square([MFT, flag_h + 1]);
            translate([-MFT / 2 - 1.2, MTOP - 1.5]) square([MFT + 2.4, 2]);           // root
        }
        cable_2d(MCX, MCY);
        translate([-MCX * 0.36, -50]) square([MCX * 0.72, 50]);                         // mouth opposite the flag
    }
}
module marker() { linear_extrude(flag_len) marker_2d(); }
LINES = hf_lines(marker_text, marker_text2);
M_ART = item == "marker" && hf_has_art(LINES, icon, logo_path);
// author frame: the flag face (x = MFT/2 in print) becomes z = MFT/2 facing up; text runs along the cable
module marker_with_art() {
    rotate([0, 90, 0]) hf_apply_text(text_style, 0.6, MFT / 2, color_part) {
        rotate([0, -90, 0]) marker();
        translate([-flag_len / 2, MTOP + flag_h / 2]) hf_art_2d(LINES, flag_len - 4, flag_h - 3, "Liberation Sans:style=Bold", 0, icon, icon_left, icon_right, icon_top, icon_bottom, 0, logo_path);
    }
}

// ------------------------------------------------------------------ output
if (item == "strap") strap();
else if (item == "snap") snap_clip(1);
else if (item == "multi") snap_clip(count);
else if (item == "comb") comb();
else if (item == "tie_mount") tie_mount();
else if (item == "j_hook") j_hook();
else if (item == "desk_tray") desk_tray();
else if (item == "raceway") raceway("all");
else if (item == "marker") { if (M_ART) marker_with_art(); else if (color_part != "Text") marker(); }

if (item == "raceway") echo("[PARTS] Base,Lid");
if (item == "marker" && hf_two_color(text_style, M_ART)) echo("[COLORS] Base,Text");

// ------------------------------------------------------------------ spec, warnings, shopping list
SIZE = ROUND ? str("Ø", CS[0], " mm") : str(CS[0], " × ", CS[1], " mm");
if (item == "strap") echo(str("[SPEC] Strap for ", CNAME, " (", SIZE, EDGE ? ", on edge" : "", ")  |  ", tabs, " screw", tabs == 2 ? "s" : "", ", ", CW, " mm wide  |  Prints standing on its end, no supports"));
if (item == "snap") echo(str("[SPEC] Push-in clip for ", CNAME, " (", SIZE, ")  |  Mouth ", round(MOUTH * 10) / 10, " mm: the cable snaps past the lips  |  Prints standing on its end"));
if (item == "multi") echo(str("[SPEC] ", count, "-cable clip for ", CNAME, " (", SIZE, "), ", round((CX + WT) * 10) / 10, " mm apart  |  ", round((snap_xs(count)[count - 1] - snap_xs(count)[0] + 2 * XS) * 10) / 10, " mm wide plus tabs  |  Prints standing on its end"));
if (item == "comb") echo(str("[SPEC] Cable comb: ", rows * cols, " ", CNAME, " (", rows, " × ", cols, "), ", round(COMB_W), " × ", round(COMB_H), " × ", CT, " mm  |  Snap each cable in through the slit from the top edge  |  Prints flat"));
if (item == "tie_mount") echo(str("[SPEC] Zip-tie mount ", round(TM_S), " × ", round(TM_S), " × ", round(TM_H * 10) / 10, " mm for ", tie_w, " mm ties", tie_dirs == "cross" ? ", either direction" : "", "  |  The screw head sits flush under the tunnels  |  Prints flat, no supports (45° tunnel roofs)"));
if (item == "j_hook") echo(str("[SPEC] ", bundle == 19.05 ? "3/4\"" : bundle == 25.4 ? "1\"" : bundle == 33.3 ? "1-5/16\"" : bundle == 50.8 ? "2\"" : bundle == 76.2 ? "3\"" : "4\"",
                               " J-hook: holds about ", J_CAT6, " Cat6  |  Space them about every 4–5 ft (TIA-569: 5 ft max) and vary the spacing a little to avoid repeating sags  |  Prints standing on its end"));
if (item == "desk_tray") echo(str("[SPEC] Under-desk tray ", tray_w, " × ", tray_d, " mm, ", tray_len, " mm section  |  Butt sections end to end  |  Prints standing up (", tray_len, " mm tall), no supports"));
if (item == "raceway") echo(str("[SPEC] Raceway ", race_w, " × ", race_h, " mm inside, ", race_len, " mm long, ", 2 * (RO + RC + 1.3 + RRG + RC), " × ", RT + RL, " mm outside  |  Elbows, tees and corners: see Raceway Fittings  |  Base prints open side up, lid prints top-down; the lid snaps over the wall ridges"));
if (item == "marker") echo(str("[SPEC] Wire marker for ", CNAME, " (", SIZE, "), flag ", flag_len, " × ", flag_h, " mm  |  Snaps on from the side opposite the flag  |  Prints standing on its end"));
if (NM && (item == "strap" || item == "snap" || item == "multi"))
    echo("[SPEC] WARNING: NEC 334.30: secure NM cable within 12\" of every box and at least every 4-1/2 ft. Printed straps aren't listed fittings, so use listed staples or straps where the work will be inspected.");
if (item == "marker" && !M_ART) echo("[SPEC] WARNING: The marker has no text or icon.");
if (item == "desk_tray") echo("[SPEC] WARNING: Use 5/8\" screws so they can't come through a thin desktop; check the desk's thickness first.");

NSCREWS = ADH ? 0 : item == "strap" || item == "snap" || item == "multi" ? tabs : item == "tie_mount" ? 1 : item == "j_hook" ? 2 :
          item == "desk_tray" ? 2 * len(TRAY_ZS) : item == "raceway" ? len(RACE_ZS) : 0;
SLEN = item == "j_hook" ? "1-1/4\" (30 mm)" : item == "desk_tray" ? "5/8\" (16 mm)" : "3/4\" (19 mm)";
if (NSCREWS > 0) echo(str("[BOM] ", NSCREWS, "|", WOOD, " × ", SLEN, " countersunk wood screw|buy|", item == "raceway" ? "Use wall anchors in drywall" : "", "||"));
if (ADH) echo(str("[BOM] 1|Double-sided foam tape / adhesive pad|buy|Clean the surface with alcohol first||"));
if (item == "tie_mount") echo(str("[BOM] 1|Zip tie, ", tie_w, " mm wide|buy|||"));
