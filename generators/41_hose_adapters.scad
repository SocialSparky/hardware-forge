// @title Hose Adapters
// @group Knobs, Handles & Repair Parts
// Joins two hoses, pipes or tool ports of different sizes: shop vacs, dust collection, drains and small tubing.
// Each end can go inside a hose or over a pipe. Prints standing up, widest end down, with no supports.
include <BOSL2/std.scad>

/* [1. First End] */
// First End [outside:Goes Over a Pipe or Tool Port, inside:Goes Inside a Hose]
a_type = "outside";

// Size of That Pipe or Hose (mm) — Measure the Outside of a Pipe, or the Inside of a Hose [6:6 mm, 8:8 mm, 10:10 mm (3/8"), 12.7:12.7 mm (1/2"), 16:16 mm (5/8"), 19:19 mm (3/4"), 25.4:25.4 mm (1"), 27:27 mm, 32:32 mm (1-1/4"), 35:35 mm, 38:38 mm (1-1/2"), 44.5:44.5 mm (1-3/4"), 47.6:47.6 mm (1-7/8"), 50.8:50.8 mm (2"), 57.2:57.2 mm (2-1/4"), 63.5:63.5 mm (2-1/2"), 76.2:76.2 mm (3"), 100:100 mm, 101.6:101.6 mm (4")]
a_d = 35;

// Length of the First End (mm) [15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm (Default), 40:40 mm, 50:50 mm]
a_len = 30;

/* [2. Second End] */
// Second End [inside:Goes Inside a Hose, outside:Goes Over a Pipe or Tool Port]
b_type = "inside";

// Size of That Pipe or Hose (mm) — Measure the Outside of a Pipe, or the Inside of a Hose [6:6 mm, 8:8 mm, 10:10 mm (3/8"), 12.7:12.7 mm (1/2"), 16:16 mm (5/8"), 19:19 mm (3/4"), 25.4:25.4 mm (1"), 27:27 mm, 32:32 mm (1-1/4"), 35:35 mm, 38:38 mm (1-1/2"), 44.5:44.5 mm (1-3/4"), 47.6:47.6 mm (1-7/8"), 50.8:50.8 mm (2"), 57.2:57.2 mm (2-1/4"), 63.5:63.5 mm (2-1/2"), 76.2:76.2 mm (3"), 100:100 mm, 101.6:101.6 mm (4")]
b_d = 57.2;

// Length of the Second End (mm) [15:15 mm, 20:20 mm, 25:25 mm, 30:30 mm, 35:35 mm (Default), 40:40 mm, 50:50 mm]
b_len = 35;

/* [3. Grip and Wall] */
// Grip on Ends That Go Inside a Hose [taper:Smooth Taper (Vacuum Hoses), barbs:Barbs (Soft Tubing — Add a Hose Clamp)]
grip = "taper";

// Taper — How Much Each End Narrows Along Its Length (mm) [0:None, 0.4:0.4 mm, 0.6:0.6 mm, 0.8:0.8 mm (Default), 1.2:1.2 mm, 2:2 mm]
taper = 0.8;

// Wall Thickness (mm) [1.2:1.2 mm (Small Tubing), 1.6:1.6 mm, 2:2 mm, 2.4:2.4 mm (Default), 3.2:3.2 mm (Tough)]
wall = 2.4;

// Fit (mm Clearance on the Diameter, Halfway Along the Taper) [0:0 mm (Tight), 0.1:0.1 mm, 0.2:0.2 mm (Default), 0.4:0.4 mm, 0.6:0.6 mm (Loose)] @fit(free)
fit = 0.2;

// How Many to Print [1:1, 2:2, 4:4]
quantity = 1;

/* [Hidden] */
$fn = 128;
function r2(x) = round(x * 100) / 100;
// An end, as radii: [outside at the tip, inside at the tip, outside at the root, inside at the root, length, barb height]
function end_of(type, d, len) =
    let(barbed = type == "inside" && grip == "barbs", t = barbed ? 0 : taper, w = min(wall, type == "inside" ? d / 2 - 1 : 99))
    type == "inside" ? [(d - fit - t / 2) / 2, (d - fit - t / 2) / 2 - w, (d - fit + t / 2) / 2, (d - fit + t / 2) / 2 - w, len, barbed ? min(1.5, max(0.5, d * 0.04)) : 0]
                     : [(d + fit + t / 2) / 2 + w, (d + fit + t / 2) / 2, (d + fit - t / 2) / 2 + w, (d + fit - t / 2) / 2, len, 0];
EA = end_of(a_type, a_d, a_len);
EB = end_of(b_type, b_d, b_len);
A_DOWN = EA[2] >= EB[2];                       // the wider end sits on the bed
E1 = A_DOWN ? EA : EB;
E2 = A_DOWN ? EB : EA;
T1 = A_DOWN ? a_type : b_type;
T2 = A_DOWN ? b_type : a_type;
STEP = min(2, max(1, min(a_d, b_d) * 0.06));   // stop ring where both ends are about the same size
RING_OUT = abs(E1[2] - E2[2]) < STEP && (a_type == "inside" || b_type == "inside");
RING_IN  = abs(E1[3] - E2[3]) < STEP && (a_type == "outside" || b_type == "outside");
RO = RING_OUT ? max(E1[2], E2[2]) + STEP : (E1[2] + E2[2]) / 2;
RI = RING_IN ? min(E1[3], E2[3]) - STEP : (E1[3] + E2[3]) / 2;
// the cone between the ends is never flatter than 45°
MID = max(3, 1.05 * 2 * max(abs(RO - E1[2]), abs(RO - E2[2]), abs(RI - E1[3]), abs(RI - E2[3])));
TOTAL = E1[4] + MID + E2[4];

// barb profile from tip to root as [radius, distance from the tip]
function barb_pts(e) = let(n = max(2, round(e[4] / max(4, e[5] * 5))), p = (e[4] - 1) / n)
    [for (k = [0 : n - 1]) each [[e[0] - 0.15, k * p + 0.01], [e[0] + e[5], (k + 1) * p - e[5] - 0.2], [e[0] - 0.15, (k + 1) * p]]];
function outer_pts(e) = e[5] > 0 ? concat(barb_pts(e), [[e[2], e[4]]]) : [[e[0] - 0.5, 0], [e[0] - (e[0] - e[2]) * 0.03, 0.6], [e[2], e[4]]];
O1 = outer_pts(E1);
O2 = [for (q = reverse(outer_pts(E2))) [q[0], TOTAL - q[1]]];
PROFILE = concat([[E1[1] + (T1 == "outside" ? 0.6 : 0), 0]], [for (q = O1) [q[0], q[1]]], [[RO, E1[4] + MID / 2]], O2,
                 [[E2[1] + (T2 == "outside" ? 0.6 : 0), TOTAL], [E2[1], TOTAL - 0.8], [E2[3], TOTAL - E2[4]], [RI, E1[4] + MID / 2], [E1[3], E1[4]], [E1[1], 0.8]]);
PITCH = 2 * max([for (q = PROFILE) q[0]]) + 5;
BORE_MIN = 2 * min([for (q = PROFILE) q[0]]);
for (i = [0 : quantity - 1]) translate([(i % 2) * PITCH, floor(i / 2) * PITCH, 0]) rotate_extrude() polygon(PROFILE);

// ------------------------------------------------------------------ messages
function end_name(type, d) = type == "inside" ? str("inside a ", d, " mm (", r2(d / 25.4), "\") hose") : str("over a ", d, " mm (", r2(d / 25.4), "\") pipe or port");
echo(str("[PARTS] ", str_join([for (i = [1 : quantity]) str("Hose_Adapter", quantity > 1 ? str("_", i) : "")], ",")));
echo(str("[SPEC] Hose adapter: one end goes ", end_name(a_type, a_d), ", the other ", end_name(b_type, b_d), "  |  ", r2(TOTAL), " mm tall, ", r2(PITCH - 5), " mm wide  |  Narrowest opening ", r2(BORE_MIN), " mm"));
echo("[SPEC] Hose sizes sold by name are rarely the real size: measure yours. Not for gas, drinking water or high pressure.");
if (BORE_MIN < 2) echo("[SPEC] WARNING: The opening is under 2 mm wide. Use a thinner wall.");
if (min(a_d, b_d) < 8 && wall > 1.6) echo("[SPEC] A thinner wall leaves more room for flow in small tubing.");
if (grip == "barbs" && a_type != "inside" && b_type != "inside") echo("[SPEC] WARNING: Barbs only go on an end that fits inside a hose. Neither end does.");
if (grip == "barbs" && (a_type == "inside" || b_type == "inside")) echo(str("[BOM] ", quantity * ((a_type == "inside" ? 1 : 0) + (b_type == "inside" ? 1 : 0)), "|Hose clamp to fit over the hose|buy|||"));
