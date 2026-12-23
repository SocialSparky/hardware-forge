# Contributing to Hardware Forge

Thanks for helping! The easiest and most useful contribution is a **new generator**: one `.scad` file in `generators/`, which becomes a new category in the app with its own settings form, previews, shopping list and slicer export. You don't need to touch the Python or the web page to add one.

Bug reports, part ideas, better defaults, drawings and docs are all welcome too. Open an [issue](../../issues) or a pull request.

## Run it locally

```bash
git clone https://github.com/SocialSparky/hardware-forge.git
cd hardware-forge
cp .env.example .env
docker compose up -d --build        # http://localhost:8095
```

`docker-compose.yml` mounts `./generators` into the container, so edits to a `.scad` file show up on the next render, without a rebuild.

Use the OpenSCAD version pinned in the `Dockerfile` (`OPENSCAD_TAG`, a dated nightly) and the pinned BOSL2 commit (`BOSL2_REF`). The Docker image already has both. Older OpenSCAD releases (2021.01) render some parts differently.

## Writing a generator

Look at an existing generator first: `30_appliance_knobs.scad` is small and uses most features, and `33_pegboard.scad` is a bigger one. A generator is a plain OpenSCAD file with structured comments.

### File basics

```openscad
// @title Appliance Knobs                  <- name in the menu (otherwise taken from the file name)
// @group Knobs, Handles & Repair Parts    <- menu group (see "Menu groups" below)
// One or two lines on what it makes and how it prints.
include <BOSL2/std.scad>
include <lib/hf_text.scad>                 // only if you use text, icons or logos
```

Name the file `NN_short_name.scad` with the next free number. Files in `generators/lib/` are shared libraries and don't show up as categories.

### Settings

Each setting is a variable with a comment line right above it. Section headers group them in the form:

```openscad
/* [1. Size] */
// Knob Diameter (mm) [30:30 mm, 40:40 mm (Default), 50:50 mm]
knob_d = 40;

// Width (mm) [5:0.5:40]                               <- a slider: [min:step:max]
width = 12;

// Style [fin:Grip Fin, fluted:Fluted, dome:Dome]      <- a dropdown: [value:Label, ...]
style = "fin";

// Pointer Line on Top                                 <- true/false becomes a checkbox
pointer = true;

// Shaft Fit (mm per side) [0.05:Snug, 0.10:Standard] @fit(snug)
shaft_fit = 0.10;

// Lip Height (mm) [1:1 mm, 2:2 mm] @show_if(style=fin|dome, pointer=true)
lip_h = 1;

/* [Hidden] */
color_part = "all";                                    // not shown in the form
```

- **Dropdowns:** `[value:Label, ...]`. Number dropdowns also accept a typed custom value, and you can type inches (`1/4"`, `1-1/2 in`) into them.
- **Sliders:** `[min:step:max]`.
- **`@show_if(key=a|b, other=c)`** shows the setting only when every condition matches.
  `key=!0` means "anything but 0"; use it for numbers, since people can type sizes that aren't in the menu.
- **`@fit(snug)` or `@fit(free)`** makes a clearance follow the user's printer profile (from the calibration print).
- **`@bed(w)`, `@bed(d)`, `@bed(h)` or `@bed(min)`** sets a number from the profile's build volume (width, depth, height, or the bed's shorter side).
- Anything after `/* [Hidden] */` is internal.

### Messages back to the app

The app reads `echo()` lines that start with a tag:

| Echo | What it does |
|---|---|
| `[SPEC] text` | A line in the spec box under the preview. Use `  \|  ` between items. |
| `[SPEC] WARNING: text` | Shown as a warning, for example when a size was capped or needs a check. |
| `[PARTS] Base,Lid` | Names the separate bodies, ordered left to right, then front to back on the plate. Each becomes its own object in the .3MF. When the plate is bigger than the user's bed, the app moves these bodies into columns (and extra plates) without changing that order, so you don't need to lay parts out for every bed size. Keep separate pieces from touching, and keep a lid and its base overlapping if they must stay together. |
| `[BOM] qty\|item\|kind\|note\|generator\|k=v;k=v` | A shopping-list line. `kind` is `buy`, `included`, `buy_or_print` or `print`. The last two fields (optional) give a 🖨️ "Print it" link to another generator with those settings, and a ➕ Kit button. A `print` line is rendered and put on the same plate as the part (unless the user turns off "🔩 Put printed hardware on the same plate"), so write its settings to make exactly the piece(s) needed, with its own `[PARTS]` names. `buy_or_print` lines are offered in the kit cart instead. |
| `[COLORS] Base,Text` | Two-color part: the app renders with `color_part="Base"` and `"Text"` and assigns them to filaments 1 and 2. |

### Text, icons and logos

`generators/lib/hf_text.scad` handles labels: `hf_lines()`, `hf_art_2d()` (text plus icons on the left, right, top or bottom, or the user's logo), and `hf_apply_text(style, depth, z, color_part) { part(); art2d(); }` for the engraved, raised, inlaid and face-down styles. Add `logo_file = "";` as a setting and `logo_path = "";` under Hidden, and the app fills in an uploaded SVG. Copy the setting block from `30_appliance_knobs.scad` or `33_pegboard.scad`.

### Design rules

The whole point is parts that print well and work:

- **No supports.** Keep overhangs at 45° or less. Horizontal holes are teardrops (BOSL2 `teardrop()`, point up). Small bridges such as nut-pocket ceilings are fine. If a shape can't print one way, split it or print it on its side, like the flat pegboard hooks or the split V-belt pulleys.
- **Check that it works, not just that it renders.** Can a screwdriver reach every screw? Does it fit, hang, snap or thread the way it should? Several generators echo `[ACCESS] x,y,z,dx,dy,dz` for screw heads so a tool can test driver access.
- **Metric first, with inch sizes too:** for example 1/4-20 alongside M6, or 1/2" bores alongside 12 mm.
- **Never reuse BOSL2's names** for your own variables, functions or modules. For example `arc`, `nut`, `ring`, `spread`, `snap_pin`, `oct`, `TOP`, `INCH`, `LEFT` and `UP` are all taken. Shadowing them breaks BOSL2 in ways that are hard to spot. Prefix your own (`hf_arc`, `TOP_Z`).
- **Mirroring a threaded part makes it left-handed:** rotate it instead. Also, OpenSCAD doesn't allow function definitions inside `if` blocks.
- **Add useful warnings** (`[SPEC] WARNING:`) when a setting gets capped or something needs a second look.

### The 2D drawing (optional but loved)

Most categories show a live drawing with sliders, in `app/static/js/box_designer.js`:

1. Write `renderYourThing2D(card, vals)`. `vals` holds the current settings, and the `VIS` helpers draw dimensions, beds, sliders, info and warnings. Copy a nearby one, such as `renderApplianceKnob2D`.
2. Register it in `updateMaster2DDesigner()` with `else if (fname === "NN_your_file.scad") renderYourThing2D(card, vals);`.
3. Bump the `?v=` number on `box_designer.js` in `app/templates/index.html` so browsers fetch the new file.
4. Optionally, add a readable download name in `summarizeCurrentItem()` in `index.html`.

### Menu groups

Fasteners & Shop Hardware · Motion & Mechanisms · Brackets, Clamps & Mounts · Knobs, Handles & Repair Parts · Storage & Organization · Electrical, Cable & Enclosures · Labels, Gauges & Jigs. Anything else lands in "Other".

## Check your work

```bash
pip install trimesh numpy scipy networkx
python3 tools/check_generators.py --only 35_your_file --overhangs
```

This renders the defaults (plus any cases you add to `tools/check_cases.json`). It fails on OpenSCAD errors, empty models and models that aren't closed solids, and reports warnings and overhang area. The same check runs on every pull request in the pinned Docker image (`.github/workflows/check.yml`).

Before opening a pull request:
- [ ] `tools/check_generators.py` passes for your generator.
- [ ] You opened it in the app, tried the main settings, and the preview and drawing look right.
- [ ] Ideally, you printed it once.
- [ ] You added a line under the top (`Unreleased`) heading in `CHANGELOG.md`.

## Releases

Maintainers release by dating the top heading in `CHANGELOG.md`. See [RELEASING.md](RELEASING.md). Each release also publishes the Docker image to `ghcr.io/socialsparky/hardware-forge`.
