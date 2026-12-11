// Hardware Forge shared text helpers (not a generator: it lives in generators/lib/ so the app doesn't list it).
// Use:  include <lib/hf_text.scad>
//
//   hf_text_2d(lines, box_w, box_h, font, size)     multi-line text centered at the origin, sized to fit the box
//   hf_text_size(lines, box_w, box_h, size)         the text height that fits (size 0 = auto)
//   hf_apply_text(style, depth, z, color_part)      children(0) = the part, children(1) = 2D art placed in XY
//        style: "engraved" (cut down from z), "raised" (added on top of z), "inlay" (flush at z, two colors),
//               "face_down" (flush at the bed, z = 0, mirrored so it reads right from below; two colors),
//               "engraved_bottom" (cut up from the bed, mirrored)
//        color_part: "all", "Base" or "Text" (the server renders Base and Text separately for two-color prints)

// Per-character advance widths (Liberation / Arial Bold, in em). OpenSCAD's text size is about 0.74 em, so a
// line is about sum(advance) × size × 1.36 wide (measured; leaves a little room).
HF_UPS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
HF_UPW = [.722,.722,.722,.722,.667,.611,.778,.722,.278,.556,.722,.611,.833,.722,.778,.667,.778,.722,.667,.611,.722,.667,.944,.667,.667,.611];
HF_LOS = "abcdefghijklmnopqrstuvwxyz";
HF_LOW = [.556,.611,.556,.611,.556,.333,.611,.611,.278,.278,.556,.278,.889,.611,.611,.611,.611,.389,.556,.333,.611,.556,.778,.556,.556,.5];
function hf_adv(c) = let(u = search(c, HF_UPS), l = search(c, HF_LOS))
    len(u) ? HF_UPW[u[0]] : len(l) ? HF_LOW[l[0]] :
    search(c, "0123456789") != [] ? 0.556 : c == " " ? 0.278 : search(c, ".,:;'|!il") != [] ? 0.3 : search(c, "-/()[]") != [] ? 0.36 : 0.6;
function hf_sum(v, i = 0) = i >= len(v) ? 0 : v[i] + hf_sum(v, i + 1);
function hf_line_em(l, font) = (font == "Liberation Mono:style=Bold") ? len(l) * 0.6 :
    hf_sum([for (i = [0 : 1 : len(l) - 1]) hf_adv(l[i])]) * (font == "Liberation Sans Narrow:style=Bold" ? 0.82 : 1);
function hf_lines(a, b = "") = b == "" ? (a == "" ? [] : [a]) : [a, b];
function hf_text_size(lines, box_w, box_h, size = 0, font = "Liberation Sans:style=Bold") =
    len(lines) == 0 ? 0 :
    let(n = len(lines), hmax = box_h / (n + 0.4 * (n - 1)),
        em = max([for (l = lines) hf_line_em(l, font)]),
        by_w = box_w / max(0.1, em * 1.36),
        s = size > 0 ? min(size, hmax) : hmax * (n == 1 ? 0.7 : 0.9))
    max(1.5, min(s, by_w));
module hf_text_2d(lines, box_w, box_h, font = "Liberation Sans:style=Bold", size = 0) {
    n = len(lines);
    if (n > 0) {
        s = hf_text_size(lines, box_w, box_h, size, font);
        pitch = s * 1.4;
        for (i = [0 : n - 1])
            translate([0, (n - 1) / 2 * pitch - i * pitch]) text(lines[i], size = s, font = font, halign = "center", valign = "center");
    }
}
module hf_apply_text(style, depth, z, color_part = "all") {
    want_base = color_part != "Text";
    want_text = color_part != "Base";
    if (style == "engraved") {
        if (want_base) difference() { children(0); translate([0, 0, z - depth]) linear_extrude(depth + 1) children(1); }
    } else if (style == "engraved_bottom") {
        if (want_base) difference() { children(0); translate([0, 0, -1]) linear_extrude(depth + 1) mirror([1, 0]) children(1); }
    } else if (style == "raised") {
        if (want_base) children(0);
        if (want_text) translate([0, 0, z]) linear_extrude(depth) children(1);
    } else if (style == "inlay") {
        if (want_base) difference() { children(0); translate([0, 0, z - depth]) linear_extrude(depth + 1) children(1); }
        if (want_text) translate([0, 0, z - depth]) linear_extrude(depth) children(1);
    } else if (style == "face_down") {
        if (want_base) difference() { children(0); translate([0, 0, -1]) linear_extrude(depth + 1) mirror([1, 0]) children(1); }
        if (want_text) linear_extrude(depth) mirror([1, 0]) children(1);
    } else if (want_base) children(0);
}
// Styles that make a second-color part (the generator echoes "[COLORS] Base,Text" for these)
function hf_two_color(style, has_text) = has_text && (style == "raised" || style == "inlay" || style == "face_down");

// ---------------------------------------------------------------------------- icons and logos
// Icon names: lightning, warning, ground, outlet, power, bulb, arrow, check, home, star, heart, or "logo"
// (an uploaded SVG; the server passes its path as logo_path). Each fits a 1 × 1 box centered at 0.
module hf_icon_2d(name) {
    if (name == "lightning") polygon([[-0.05, 0.5], [0.32, 0.5], [0.08, 0.1], [0.3, 0.1], [-0.2, -0.5], [-0.02, -0.04], [-0.24, -0.04]]);
    else if (name == "warning") union() {
        difference() {
            polygon([[0, 0.5], [0.52, -0.42], [-0.52, -0.42]]);
            polygon([[0, 0.3], [0.34, -0.31], [-0.34, -0.31]]);
        }
        translate([-0.045, -0.1]) square([0.09, 0.28]);                 // the "!"
        translate([0, -0.2]) circle(d = 0.1, $fn = 16);
    }
    else if (name == "ground") union() {
        translate([-0.05, 0]) square([0.1, 0.5]);
        for (k = [0 : 2]) translate([-0.45 + k * 0.15, -0.05 - k * 0.2]) square([0.9 - k * 0.3, 0.1]);
    }
    else if (name == "outlet") difference() {
        offset(r = 0.1) square([0.7, 0.8], center = true);
        for (s = [-1, 1]) translate([s * 0.17, 0.12]) square([0.07, 0.26], center = true);
        translate([0, -0.22]) circle(d = 0.16, $fn = 20);
    }
    else if (name == "power") union() {
        difference() { circle(d = 0.92, $fn = 40); circle(d = 0.7, $fn = 40); translate([-0.17, 0]) square([0.34, 0.6]); }
        translate([-0.055, -0.02]) square([0.11, 0.54]);
    }
    else if (name == "bulb") union() {
        translate([0, 0.12]) circle(d = 0.7, $fn = 40);
        translate([-0.18, -0.5]) square([0.36, 0.42]);
    }
    else if (name == "arrow") polygon([[-0.5, -0.12], [0.08, -0.12], [0.08, -0.35], [0.5, 0], [0.08, 0.35], [0.08, 0.12], [-0.5, 0.12]]);
    else if (name == "check") polygon([[-0.5, 0.02], [-0.32, 0.2], [-0.12, -0.02], [0.34, 0.46], [0.5, 0.28], [-0.12, -0.38]]);
    else if (name == "home") difference() {
        polygon([[0, 0.5], [0.5, 0.05], [0.38, 0.05], [0.38, -0.45], [-0.38, -0.45], [-0.38, 0.05], [-0.5, 0.05]]);
        translate([-0.1, -0.46]) square([0.2, 0.34]);
    }
    else if (name == "star") polygon([for (k = [0 : 9]) let(r = k % 2 == 0 ? 0.52 : 0.21, a = 90 + k * 36) [r * cos(a), r * sin(a) - 0.04]]);
    else if (name == "heart") translate([0, -0.06]) union() {
        for (s = [-1, 1]) translate([s * 0.2, 0.18]) circle(d = 0.5, $fn = 32);
        polygon([[-0.44, 0.1], [0.44, 0.1], [0, -0.42]]);
    }
}

module hf_art_item(kind, size, logo_path = "", flip = false) {
    if (kind == "logo") { if (logo_path != "") resize([0, size], auto = true) import(logo_path, center = true); }
    else mirror([flip ? 1 : 0, 0]) scale(size) hf_icon_2d(kind);
}
function hf_has_art(lines, icon, logo_path = "") = len(lines) > 0 || (icon != "none" && (icon != "logo" || logo_path != ""));
// Text plus an icon / logo on any of the four sides (left / right / top / bottom checkboxes), all fitted
// inside a box_w × box_h box centered at the origin. With no text and no side picked, the icon fills the box.
module hf_art_2d(lines, box_w, box_h, font = "Liberation Sans:style=Bold", size = 0, icon = "none",
                 left = false, right = false, top = false, bottom = false, art_size = 0, logo_path = "") {
    has_icon = icon != "none" && (icon != "logo" || logo_path != "");
    L = has_icon && left; R = has_icon && right; Tp = has_icon && top; B = has_icon && bottom;
    if (has_icon && len(lines) == 0 && !L && !R && !Tp && !B) {
        hf_art_item(icon, art_size > 0 ? art_size : min(box_w, box_h) * 0.85, logo_path);
    } else {
        band = art_size > 0 ? art_size : box_h * 0.38;
        ty0 = -box_h / 2 + (B ? band + 1.5 : 0);
        ty1 =  box_h / 2 - (Tp ? band + 1.5 : 0);
        th = max(1, ty1 - ty0);
        tyc = (ty0 + ty1) / 2;
        side = art_size > 0 ? art_size : min(th * 0.95, box_w * 0.3);
        lw = L ? side + 2 : 0; rw = R ? side + 2 : 0;
        translate([(lw - rw) / 2, tyc]) hf_text_2d(lines, box_w - lw - rw, th, font, size);
        if (L) translate([-box_w / 2 + side / 2, tyc]) hf_art_item(icon, side, logo_path, icon == "arrow");   // arrows point outward
        if (R) translate([ box_w / 2 - side / 2, tyc]) hf_art_item(icon, side, logo_path);
        if (Tp) translate([0,  box_h / 2 - band / 2]) hf_art_item(icon, band, logo_path);
        if (B) translate([0, -box_h / 2 + band / 2]) hf_art_item(icon, band, logo_path);
    }
}
