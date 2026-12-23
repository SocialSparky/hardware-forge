// @title QR Code Placards
// @group Labels, Gauges & Jigs
// A QR code on a plate, in two colors: guest Wi-Fi signs, links to manuals or panel schedules, contact cards,
// shop and equipment tags. The code is made right here (no website needed), with a caption, an icon, a border
// and screw holes, a hang hole or a desk stand. Print the code in a dark color on a light plate.
include <BOSL2/std.scad>
include <lib/hf_text.scad>
include <lib/hf_qr.scad>

/* [1. What the Code Holds] */
// Code Type [url:Website / Link, wifi:Wi-Fi Network (Phones Join It), text:Plain Text, phone:Phone Number (Tap to Call), sms:Text Message, email:Email]
content = "wifi";

// Link @show_if(content=url)
qr_url = "https://github.com/SocialSparky/hardware-forge";

// Network Name (SSID) @show_if(content=wifi)
wifi_ssid = "Shop Guest";

// Password @show_if(content=wifi)
wifi_password = "changeme123";

// Security [WPA:WPA / WPA2 / WPA3 (Most Networks), WEP:WEP (Old), nopass:None (Open Network)] @show_if(content=wifi)
wifi_security = "WPA";

// Hidden Network [no:No, yes:Yes] @show_if(content=wifi)
wifi_hidden = "no";

// Text @show_if(content=text)
qr_text = "Breaker panel B — see schedule inside the door";

// Phone Number @show_if(content=phone|sms)
phone_number = "+1 555 123 4567";

// Message @show_if(content=sms)
sms_message = "";

// Email Address @show_if(content=email)
email_address = "shop@example.com";

// Subject (Optional) @show_if(content=email)
email_subject = "";

/* [2. Code] */
// Code Size — Without the White Border (mm) [30:30 mm (1-3/16"), 40:40 mm (1-9/16"), 50:50 mm (2"), 60:60 mm (2-3/8" — Default), 75:75 mm (3"), 100:100 mm (4"), 125:125 mm (5"), 150:150 mm (6")]
qr_size = 60;

// Error Correction — More = Survives Scuffs, but Smaller Squares [L:Low (7%, Biggest Squares), M:Medium (15% — Default), Q:Quartile (25%, Outdoors / Rough Use), H:High (30%)]
qr_level = "M";

// Quiet Zone — Plain Margin Around the Code [4:4 Squares (Standard — Scans Best), 2:2 Squares (Compact)]
quiet = 4;

/* [3. Caption & Icon] */
// Caption Line 1 (Leave Empty for None)
caption1 = "SCAN FOR WI-FI";

// Caption Line 2
caption2 = "";

// Caption Position [below:Below the Code, above:Above the Code]
caption_pos = "below";

// Font [Liberation Sans:style=Bold:Sans Bold, Liberation Sans:Sans Regular, Liberation Sans Narrow:style=Bold:Narrow Bold (Fits More), Liberation Serif:style=Bold:Serif Bold, Liberation Mono:style=Bold:Mono Bold]
font = "Liberation Sans:style=Bold";

// Icon Beside the Caption [none:None, lightning:⚡ Lightning (Electrical), warning:⚠ Warning, ground:⏚ Ground, outlet:Outlet / Receptacle, power:⏻ Power, bulb:Light Bulb, arrow:➜ Arrow, check:✓ Check, home:⌂ Home, star:★ Star, heart:♥ Heart, logo:🖼️ Uploaded Logo]
icon = "none";

// Icon Side [left:Left, right:Right, both:Both Sides]
icon_place = "left";

// Logo File (Upload an SVG with 🖼️ in the Visual Panel)
logo_file = "";

/* [4. Plate & Colors] */
// Style [inlay:Inlaid Flush (Two Colors — Smooth Top), face_down:Face-Down Flush (Two Colors — Glossy Bed-Side Face, Scans Best), raised:Raised (Two Colors), recessed:Engraved (One Color — Paint the Squares)]
text_style = "inlay";

// Code & Text Thickness (mm) — 3 Layers at 0.2 mm = 0.6 [0.4:0.4 mm, 0.6:0.6 mm (Default), 0.8:0.8 mm, 1.0:1.0 mm]
text_thickness = 0.6;

// Plate Thickness (mm) [2:2 mm, 3:3 mm (Default), 4:4 mm, 5:5 mm]
plate_t = 3;

// Border (Code Color) [none:None, thin:Thin (1.0 mm), bold:Bold (1.8 mm)]
border = "thin";

// Corner Radius (mm) [0:Square, 2:2 mm, 4:4 mm (Default), 8:8 mm]
corner_r = 4;

/* [5. Mounting] */
// Mounting [none:None, adhesive:Adhesive / Command Strip (No Holes), holes2:2 Screw Holes (Top Corners), holes4:4 Screw Holes (Corners), hang:Hang Hole (Top Center), stand:Desk Stand (Separate Part)]
mount = "holes2";

// Screw Size [3.5:#6 / M3.5, 4:#8 / M4 (Default), 5:#10 / M5] @show_if(mount=holes2|holes4|hang)
screw_d = 4;

/* [Hidden] */
$fn = 40;
color_part = "all";        // the server renders "Base" and "Text" separately for the two-color .3MF
logo_path = "";            // set by the server from logo_file
qr_mask = -1;              // -1 = best mask (the standard penalty rules)
eps = 0.01;

// ------------------------------------------------------------------ what goes in the code
function esc_wifi(s) = str_join([for (ch = s) (ch == "\\" || ch == ";" || ch == "," || ch == ":" || ch == "\"") ? str("\\", ch) : ch]);
function digits(s) = str_join([for (ch = s) if (search(ch, "+0123456789") != []) ch]);
function url_esc(s) = str_join([for (ch = s) ch == " " ? "%20" : ch == "&" ? "%26" : ch == "?" ? "%3F" : ch == "#" ? "%23" : ch]);
function with_scheme(u) = (u == "" || len(search(":", u)) > 0) ? u : str("https://", u);
PAYLOAD =
    content == "url"   ? with_scheme(qr_url) :
    content == "wifi"  ? str("WIFI:T:", wifi_security, ";S:", esc_wifi(wifi_ssid), ";",
                             wifi_security == "nopass" ? "" : str("P:", esc_wifi(wifi_password), ";"),
                             wifi_hidden == "yes" ? "H:true;" : "", ";") :
    content == "phone" ? str("tel:", digits(phone_number)) :
    content == "sms"   ? str("SMSTO:", digits(phone_number), ":", sms_message) :
    content == "email" ? str("mailto:", email_address, email_subject == "" ? "" : str("?subject=", url_esc(email_subject))) :
    qr_text;
Q = qr_encode(PAYLOAD, qr_level, 1, qr_mask);
OK = Q[0] > 0 && PAYLOAD != "";
N = OK ? Q[1] : 25;
MS = qr_size / N;                         // module (square) size
QZ = quiet * MS;

// ------------------------------------------------------------------ layout
BW = border == "bold" ? 1.8 : border == "thin" ? 1.0 : 0;
EM = BW > 0 ? BW + 2 : 2;                 // edge margin (border sits outside the quiet zone)
HD = screw_d + 0.4;                       // screw hole
HOLE_TOP = mount == "holes2" || mount == "holes4" || mount == "hang";
HOLE_BOT = mount == "holes4";
HS = HD + 5;                              // strip for the holes, outside the quiet zone
CAPS = [for (l = [caption1, caption2]) if (l != "") l];
HAS_ICON = icon != "none" && (icon != "logo" || logo_path != "");
HAS_CAP = len(CAPS) > 0 || HAS_ICON;
W = qr_size + 2 * QZ + 2 * EM;
CH = !HAS_CAP ? 0 : max(9, min(30, qr_size * (len(CAPS) > 1 ? 0.3 : 0.2)));
CAP_ABOVE = caption_pos == "above";
H = 2 * EM + (HOLE_TOP ? HS : 0) + (HOLE_BOT ? HS : 0) + CH + 2 * QZ + qr_size;
Y0 = -H / 2 + EM + (HOLE_BOT ? HS : 0);   // bottom of the content area
CODE_Y = Y0 + (CAP_ABOVE ? 0 : CH) + QZ + qr_size / 2;
CAP_Y = CAP_ABOVE ? CODE_Y + qr_size / 2 + QZ - 1 + CH / 2 : Y0 + CH / 2 + 1;
HOLES = mount == "hang" ? [[0, H / 2 - EM - HS / 2]] :
        concat(HOLE_TOP ? [for (s = [-1, 1]) [s * (W / 2 - EM - HD / 2 - 2), H / 2 - EM - HS / 2]] : [],
               HOLE_BOT ? [for (s = [-1, 1]) [s * (W / 2 - EM - HD / 2 - 2), -H / 2 + EM + HS / 2]] : []);

module plate_2d() { offset(r = min(corner_r, W / 4)) offset(delta = -min(corner_r, W / 4)) square([W, H], center = true); }
module code_2d() {
    if (OK) translate([-qr_size / 2, CODE_Y - qr_size / 2]) qr_2d(Q, MS);
    else translate([0, CODE_Y]) text(PAYLOAD == "" ? "EMPTY" : "TOO LONG", size = qr_size / 8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}
module art_2d() {
    code_2d();
    if (HAS_CAP) translate([0, CAP_Y])
        hf_art_2d(CAPS, W - 2 * EM - 4, CH - 2, font, 0, icon,
                  left = icon_place == "left" || icon_place == "both", right = icon_place == "right" || icon_place == "both",
                  logo_path = logo_path);
    if (BW > 0) difference() {
        offset(delta = -1.2) plate_2d();
        offset(delta = -1.2 - BW) plate_2d();
    }
}
STYLE = text_style == "recessed" ? "engraved" : text_style;
module placard() {
    hf_apply_text(STYLE, text_thickness, plate_t, color_part) {
        difference() {
            linear_extrude(plate_t) plate_2d();
            for (p = HOLES) translate([p[0], p[1], -1]) cylinder(d = HD, h = plate_t + 2);
        }
        difference() { art_2d(); for (p = HOLES) translate(p) circle(d = HD + 2); }
    }
}

// ------------------------------------------------------------------ desk stand: a wedge with a slot leaning the plate back 15°
SLOT_A = 15;
STAND_L = min(W * 0.7, W - 10); STAND_D = 28; STAND_H = 14;
module stand() {
    difference() {
        // trapezoid side profile, extruded along x (prints on its flat bottom)
        rotate([90, 0, 90]) linear_extrude(STAND_L, center = true)
            polygon([[-STAND_D / 2, 0], [STAND_D / 2, 0], [STAND_D / 2 - 6, STAND_H], [-STAND_D / 2 + 6, STAND_H]]);
        // slot leaning back 15° (its walls are 15° off vertical, so no supports)
        translate([0, -2, 3]) rotate([-SLOT_A, 0, 0]) translate([-STAND_L / 2 - 1, -(plate_t + 0.5) / 2, 0]) cube([STAND_L + 2, plate_t + 0.5, STAND_H + 10]);
    }
}

// ------------------------------------------------------------------ output
if (color_part == "all" || color_part == "Base" || color_part == "Text") placard();
if (mount == "stand" && color_part != "Text") translate([0, -(H / 2 + STAND_D / 2 + 6), 0]) stand();

TWO_COLOR = hf_two_color(STYLE, true);
if (TWO_COLOR) echo("[COLORS] Base,Text");
echo(str("[PARTS] ", mount == "stand" ? "Placard,Stand" : "Placard"));
// what the spec line shows: the Wi-Fi password is masked
SHOWN = content == "wifi" ? str("Wi-Fi \"", wifi_ssid, "\", ", wifi_security == "nopass" ? "open" : str(wifi_security, ", password ", len(wifi_password), " characters"), wifi_hidden == "yes" ? ", hidden" : "") : PAYLOAD;
PREVIEW = len(SHOWN) > 60 ? str(substr(SHOWN, 0, 57), "...") : SHOWN;
if (OK)
    echo(str("[SPEC] QR code, version ", Q[0], " (", N, " × ", N, " squares), error correction ", qr_level, ", ", len(qr_utf8(PAYLOAD)), " of ",
             qr_max_bytes(qr_level, Q[0]), " bytes  |  Squares ", round(MS * 100) / 100, " mm  |  Plate ", round(W * 10) / 10, " × ", round(H * 10) / 10, " × ", plate_t,
             " mm (", round(W / 25.4 * 100) / 100, "\" × ", round(H / 25.4 * 100) / 100, "\")  |  Holds: ", PREVIEW));
if (!OK && PAYLOAD == "") echo("[SPEC] WARNING: There's nothing to put in the code yet.");
if (!OK && PAYLOAD != "") echo(str("[SPEC] WARNING: Too much for a QR code here (", len(qr_utf8(PAYLOAD)), " bytes; the most at level ", qr_level, " is ", qr_max_bytes(qr_level, 20), "). Shorten it or lower the error correction."));
if (OK && MS < 1.0) echo(str("[SPEC] WARNING: The squares are only ", round(MS * 100) / 100, " mm: too small to print cleanly. Make the code bigger, shorten the text or lower the error correction (1.5 mm or more scans best)."));
else if (OK && MS < 1.5) echo(str("[SPEC] WARNING: The squares are ", round(MS * 100) / 100, " mm: it should scan, but 1.5 mm or bigger is more reliable."));
if (text_style == "recessed") echo("[SPEC] WARNING: An engraved code only scans once the squares are filled with dark paint or marker.");
if (content == "wifi" && wifi_security != "nopass" && wifi_password == "") echo("[SPEC] WARNING: Wi-Fi password is empty.");
if (TWO_COLOR) echo("[SPEC] Load a dark filament for Text (the code) and a light one for Base; light squares on dark don't scan on every phone.");
NS = len(HOLES);
if (NS > 0) echo(str("[BOM] ", NS, "|", screw_d == 3.5 ? "#6 (M3.5)" : screw_d == 4 ? "#8 (M4)" : "#10 (M5)", " × 3/4\" (19 mm) pan-head screw|buy|Wall anchors in drywall||"));
if (mount == "adhesive") echo("[BOM] 1|Command strip / double-sided foam tape|buy|Clean the surface with alcohol first||");
