# Changelog

All notable changes to **Hardware Forge** are documented in this file.

## [v1.5.0] - 2026-12-10

### Added
- **Printer Profiles (fit calibration).** A new **Printer Calibration Test Print** in Gauges & Jigs (now the default there) is a plate with nine holes, labelled 0.00–0.50 mm gap per side, plus a 10 mm test peg. You note the tightest hole the peg stays in (snug) and the first one it spins freely in (free), and save them as a named profile from the new 🖨️ bar at the top of the left panel, next to Auto-Preview (📏 Calibrate Printer, ✏️ edit, 🗑️ delete). The active profile is stored on the server in `output/printer_profiles.json`, so it stays set across browsers and restarts.
- Every fit and clearance setting is tagged as a snug fit (bearing pockets, knob hex traps, dowels) or a free fit (fastener threads and sockets, gear backlash, spacer bores, tool fits, box lids and hinges, clamp holes, grommets, cable duct lids, plant pot grids, hinge gaps). When a profile is active, these are shifted from their defaults by how far your printer differs from a typical one (0.10 snug / 0.20 free), and marked with a 🖨️ badge. Changing one by hand still overrides it for that part. Generators mark these settings with `@fit(snug|free[,scale][,signed])` in the parameter comment.
- The calibration test print is engraved "HARDWARE FORGE FIT TEST (mm/side)", and the peg is marked "HF", so you can tell what they are later. An optional **Your Label** box engraves your printer and filament on the plate too; long labels are squeezed to fit.
- The old 0.08–0.25 mm slop gauge stays available as "Quick Slop Gauge".
- **The kit cart follows the printer profile.** Switching profiles updates the fit settings of everything in the cart, and of kit recipes when you load them, so one cart can be printed for each of your printers. Fit settings you changed by hand stay as you set them. The cart shows which profile it follows, and kit files get the profile name added (e.g. `Robot_Kit_P1S_PLA.3mf`).
- **Hinges: rounded corners.** A new Rounded Outer Corners setting (square, 2, 3, 5 or 8 mm, or fully rounded ends) rounds the leaves' outer corners; the corners at the knuckles stay square so the leaves still turn. Screw holes move in from the ends when a corner would cut into a countersink, and a warning shows when they get crowded.
- **Hinges: custom screw hole spacing.** Set Screw Hole Layout to Custom to match an existing hinge or existing holes, using the spacing between holes (center to center along the pin) and the distance from the pin center. Holes are centered on the hinge length. A distance that doesn't fit the leaf is capped with a warning, and holes that would break out of the ends give the hinge length needed. The SPEC line always states the hole spacing and distance.
- **Visual panel for Hinges:** a to-scale top view of the open hinge (both leaves, knuckles, rounded corners, countersunk screw holes, pin line) and an end view showing the knuckle diameter, leaf thickness and pin hole. Sliders with exact-value boxes for length, leaf width, thickness, corner radius, knuckles and screw holes, plus the same warnings as the generator. It also shows the gap and which printer profile set it.
- **Fit-Check Kit.** After you save a printer profile, one click adds a knurled M8 bolt, nut and washer (no tools needed) and a 40 mm print-in-place hinge to the kit cart, made with that profile, so you can confirm it with real parts.
- **Visual panels for 11 more generators,** each to scale with sliders and exact-value boxes:
  - **Gears:** front view with a meshing partner gear, gear ratio and shaft spacing.
  - **Dowels:** side and end views showing the core, crush ribs or flutes against the hole, and the split line.
  - **Shims & Wedges:** a side profile for wedges, leveling pairs and stepped shims, a top view of U-shims, and a lineup of the flat set.
  - **Fan Grill:** front view with louvers, hood side and screw holes, matching the generator's automatic louver sizing.
  - **Desk Grommet:** cross-section installed in the desk, plus a top view of the cap.
  - **Cable Duct:** end view and side view of the fingers and slots.
  - **Plant Pot Grid:** top view with the pattern, center hole, spokes and split lines.
  - **Shelf Pin:** side view in the cabinet hole, with the crush ribs and shelf ledge.
  - **Bottle & Syringe Clip:** top view.
  - **Gusset L-Bracket:** side view, including the size that edge rounding adds.
- **Bottle & Syringe Clip reworked: 1 to 4 items per bottle.** Choose how many items hang beside the bottle (for example one syringe with its plunger in, or a syringe and plunger separately), each with its own diameter. The spacing is worked out from the bottle and item sizes: a Bottle Body Diameter setting (the wider part below the neck that the items hang beside) and a Clearance to the Bottle setting make sure the items hang clear of the body, and Arm Length on Auto uses the shortest arms that clear the body and keep a set gap between neighboring clips, and fans the items out above the bottle with each mouth facing away from it. The SPEC line and the visual give each item's distance from the bottle center. A manual arm length that makes clips overlap, or pushes the items against the bottle body, gives a warning with the length that fits. Note: the old "syringe outer/inner" and per-arm settings are replaced, so saved presets for this generator need re-saving.
- **Gusset L-Bracket now warns** when the gusset blocks a screw hole, giving the base length or wall height that clears it.
- **The app now opens on the calibration test print** instead of Fasteners. If no printer profile exists yet, the Calibrate Printer steps open with it.
- **New generator: 23 Aluminum Extrusion Accessories** for 2020 (incl. V-Slot), 3030 and 4040 profiles:
  - **T-nuts:** slide-in and twist-in. Each holds the screw with a pressed-in metal nut, a heat-set insert, a printed thread or a plain hole. If the chosen method doesn't fit, it picks the next one that does and says so.
  - **Corner bracket** with alignment keys that sit in the slots, end cap, slot cover strip, cable clip and panel clip.
  - **Slot opening and lip overrides,** for brands that differ from the standard sizes.
- **New generator: 24 Feet & Bumpers:**
  - **Dome bumpers and round or square feet.** Stick-on, countersunk screw or magnet-pocket backs.
  - **Leg caps / chair tips** for round or rectangular legs, with grip ribs and an optional felt recess.
  - **Leveling feet:** a threaded foot, a screw-on receiver plate and a knurled lock nut.
- **New generator: 25 Latches & Snap-Fits:**
  - **Snap-fit hook + catch.** Printed on its side, and the spec line computes the arm's bending strain with a warning above what PLA or PETG takes.
  - **Sliding barrel bolt:** housing, bolt, keeper and a press-in knob peg.
  - **Turn button, magnet holder** (1–4 magnets with crush ribs, optional pair) **and friction bump catch.**
- Visual panels for all three new generators. Every generator except Install Tools, which keeps its tool reference card, now has one.
- **Search and favorites.** A search box above the category picker looks through every generator's name, settings and options, so "608" finds Wheels & Pulleys and "M8" finds Fasteners; arrow keys and Enter pick a result. The ☆ button stars a category; starred ones are listed first. Favorites are stored on the server in `output/ui_prefs.json`.
- **Optional recommended print settings in the .3MF** (off by default). A checkbox in the kit panel adds per-object OrcaSlicer settings to every .3MF the app makes (single parts, kits and Send to Orca):
  - 4 walls with 100% aligned-rectilinear infill at 0° for bolts and nuts
  - soft gyroid infill for TPU tires and feet
  - stronger infill for gears, wheels and tools
  OrcaSlicer shows them as per-object overrides that you can change or remove. The choice is remembered on the server.
- Generators can name themselves with a `// @title` line, and all 25 now have proper names (e.g. "Latches & Snap-Fits", "Wheels & Pulleys").

### Fixed
- **Broken (non-manifold) meshes:** every generator was checked with the 2026 engine on its defaults and with the first and last choice of every menu (about 950 combinations). These are all now clean, sealed meshes:
  - **Fan Grill:** 840 broken edges, from the louver hoods meeting the plate.
  - **Clamps:** the split bolt (the same fixes as Fasteners got), the C-clamp screw boss, and the snap clip's screw hole.
  - **Boxes:** slivers along the rim.
  - **Plant Pot Grid:** most pattern and part-count combinations.
  - **Shelf Pin:** the bevel is now built in layers, not with Minkowski.
  - **Install Tools:** the screwdriver handle, which fell apart into pieces.
  - **Fasteners:** a nut without chamfers.
- **Parts that printed loose:**
  - Boxes: the drawer's lip-pull handle sat 0.1 mm off the drawer.
  - Install Tools: the socket grip ribs floated in the bit socket.
  - Clamps: the ratchet clip had a keeper bar joined to nothing. It has been removed, and that design needs a rethink.
- **Settings that failed to render:**
  - Brackets at 3 mm thickness: the rounding was larger than the plate.
  - Desk Grommet: "Retainer Only" with no retainer chosen.
  - Plant Pot Grid: asking for part 4 of a 2-part grid.
- **The C-clamp's screw boss** hung 2 mm below the build plate. It is now flattened at the bed.
- **Gusset L-Bracket:** rounded edges no longer fall back to a slow method. Same shape, about 3× faster.
- **Settings the shape library silently ignored:** chamfers on several round parts now actually appear. The hex nuts on the Spacers' male/female standoff and on the adjustable wrench now use their intended size; they were always coming out at the standard M6 size.

## [v1.4.0] - 2026-12-09
### Added
- **Wheels & Pulleys (`03_wheels_pulleys.scad`):** V-groove wheels, tire wheels with a separate TPU tire (smooth, ribbed or knobby tread), GT2 timing pulleys with flanges, and round-belt / O-ring pulleys. Centers: plain axle hole, press-fit pocket for a printed bushing from Spacers & Standoffs, pockets for one or two metal bearings (608, 625, 623, 688, MR105, 6000, 6001), or a shaft hole with set screw and captive nut. The SPEC line lists matching bolts, axle pins, washers, spacers and bearings, and warns when a center is too big for the wheel.
- **Shims & Wedges (`21_shims_wedges.scad`):** tapered wedges (grip ridges, snap-off score lines), U-shaped slotted shims for M3–M12 bolts, labeled flat shim sets (metric, binary stacking and imperial), stepped shims, and interlocking leveling wedge pairs that lock at the height you slide them to.
- **Hinges (`22_hinges.scad`):** print-in-place butt hinges using 45° cone pivots (prints assembled, folds fully closed), plus separate-leaf versions joined by scrap filament, a bolt with captive nut, or a Fasteners axle pin. Countersunk mounting holes, 3/5/7 knuckles, adjustable clearance.
- **Fasteners (01):** axle pins with a groove and printed snap-on retaining clip, or a cross hole for filament / cotter pin / R-clip; acorn (cap) nut style.
- **Spacers & Standoffs (04):** plain bushing and flanged bushing (running-fit bore, entry chamfers, optional grease grooves) and a shaft collar with set screw and captive nut.

### Changed
- **Bolt length is set as two parts:** "Unthreaded Shank Length" (smooth section next to the head) + "Threaded Length"; the total is their sum. Replaces "Bolt Length Under Head" and the free-number "Threaded Length" (0 = fully threaded). The visual panel draws the bolt to scale with both sections, their lengths and the total, with a slider and exact-value box for each. Headless studs support a smooth section too. The axle pin has its own "Axle Pin Grip Length". Hinge and wheel pairing suggestions now give both lengths (a smooth section makes a better pivot). Note: saved Fasteners presets made before this change fall back to the default lengths.
- **"Washers per Bolt" only shows when it matters** (Bolt + Nut, Bolt Only for the washer allowance, and Washer Only); the 2-washer set no longer asks twice.
- **Washer Hole Fit:** washers printed with a bolt now fit that printed bolt snugly (M8: 7.75 mm hole on a 7.36 mm printed bolt, instead of the standard 8.6 mm, which was loose). "Washer Only" keeps the standard metal-bolt size unless you choose Snug; "Standard" is available for any set.
- **Split bolts keep the smooth shank fully round:** the top-flattening now applies only to the threaded part, so the unthreaded section can spin cleanly in a wheel, bushing or hinge.
- **Knurled thumb nut and knurled acorn thumb nut** (Nut Style) for tool-free installs: the knurled bolt-head grip, a little taller than a hex nut for finger room, same threads as the hex nut.
- **Washer Size:** Standard (ISO 7089), Fender / Large (DIN 9021, about 3× the bolt size and slightly thicker), or a custom outer diameter. The washer allowance on the bolt uses the chosen washer's thickness, and the SPEC line shows the washer size.
- **"Bolt + Nut + 2 Washers (One Each Side)"** added to Which Part(s) to Generate; the existing choice is now labeled "Bolt + Nut (+ Washers per Setting Below)".
- **Washer allowance:** "Add washer thickness to the unthreaded length" (in settings and as a checkbox on the bolt panel) lengthens the smooth section by each washer's thickness, so the threads still start where you set them. The bolt panel also has a washer-count selector, and the drawing shows the added washer thickness as its own band. "Washers per Bolt" now says where each washer goes (2 = one under the head, one under the nut).
- **Visual panels update as soon as a setting changes** (they used to wait for the render to finish).
- **Visual designer panels take typed values:** every slider in the visual panels (Fasteners, Spacers, Clamps, Brackets, Knobs, Enclosures, Gaskets) now has a number box beside it; type an exact value and press Enter, or drag as before.
- **Exact values are easier to enter:** every numeric dropdown now has a ✏️ button beside it that opens the exact-value box (mm or inches, fractions like 2 1/2 allowed), pre-filled with the current value.
- **Separate pieces arrive as separate objects in OrcaSlicer:** "Slice Part in Orca" now sends a .3MF instead of an STL, with each separate piece (a wheel and its tire, a bolt, nut and washers) as its own object, so you can move one to another plate or give it a different filament without splitting it by hand. Pieces that overlap when seen from above (print-in-place hinges) stay together as one object. The Kit .3MF does the same for every kit item, and "Save to Library" also saves a matching .3MF next to the STL when the part has more than one piece. Wheels & Pulleys and Fasteners name their objects (e.g. `Wheel`, `Tire_TPU`, `Bolt`, `Knurled_Nut`, `Washer_1`); other generators number them.
- **Visual panel for Wheels & Pulleys:** a to-scale cross-section that shows the rim, the tire (orange), the groove or teeth, the center (bearings in blue) and the build plate, labelled with the outside Ø, rim Ø and width. Sliders with exact-value boxes for size, width, tire thickness / groove depth / belt size and axle, and the same too-thick / too-big warnings as the generator.
- **Bearings moved to `experimental/`:** print-in-place ball and roller bearings were unreliable on FDM printers in testing. The last version, with all fixes, is kept in `experimental/03_bearings.scad` with notes; the Wheels & Pulleys generator takes the 03 slot and uses metal bearings instead.

### Fixed
- **"Slice in Orca" left files behind:** it opened OrcaSlicer's `orcaslicer://` link *and* started a backup browser download 0.35 s later, which left a copy in Downloads plus a half-finished `Unconfirmed ….crdownload`. It now only sends the link (OrcaSlicer fetches the file itself); the status bar offers "Download the file instead" if OrcaSlicer doesn't open.
- **Readable download / OrcaSlicer file names** (e.g. `M8x30mm_hex_Bolt_Set.stl` instead of `fasteners_split_both_False_print.stl`) for generators that have a naming rule.
- **Spacer visual panel sliders did nothing:** they were wired to settings that don't exist (`body_length`, `outer_diam`). They now drive the real Length and Outer Diameter (switching the diameter to custom when you change it).
- **Non-manifold edges on printed bolts** (e.g. the M8 split bolt) with current OpenSCAD and the Manifold engine. Three cuts lined up exactly with existing edges: the tip chamfer ended exactly on the thread core, thread vertices sat on the split/flat cut planes, and the head-to-shaft step sat exactly on the head's top face. All 48 bolt combinations (split/flat × 4 head types × M3–M24), nuts, acorn nuts, washers, pins and tools now export clean in binary STL. Shape change: about 1% less plastic at the tip chamfer and head edge.
- **Settings whose default isn't in their dropdown** (6 settings in Clamps, Brackets, Knobs and Gaskets — e.g. the clamp band width, 14 mm) silently started at the first choice. They now open in exact-value mode with the intended default.
- **Dropdowns with commas or colons in their labels** were split into extra, broken entries (for example "Angle Track" and "V-Rail)" under Wheels & Pulleys). The settings reader now only splits on commas outside parentheses, and handles values that contain a colon (the lid font list in Boxes & Organizers). Fixed in 03, 06, 07, 12 and 21.
- **A tire thicker than the wheel could hold swallowed the wheel** (e.g. an 8 mm tire on a 20 mm wheel left no rim). Tire thickness, V-groove depth and round-belt size are now capped so a solid wall stays between the center hole (or bushing / bearing pocket) and the tire channel or groove. The wall is a new setting, **Minimum Solid Wall** (2–5 mm, default 3 mm; GT2 pulleys use 2.5 mm). When a size is capped, the SPEC line shows a warning with the size actually used, and every SPEC line now states the wall that's left.
- **Download file names for Fasteners** used setting names that don't exist in the generator, so files were named like `undefined×undefinedmm_Rod.stl`. They now use the real size, part and length.

## [v1.3.2] - 2026-12-08
### Fixed
- **Kit recipes now save their parts:** "Save Kit Recipe" used to keep only the name, so the cart was lost. Kit recipes now store the cart items and part gap, and have their own picker and delete button in the Kit Cart panel.
- **Presets survive rebuilds and app updates:** Presets moved from `/app/presets/presets.json` to `/output/presets.json`. On first start, presets in the old file and in the older `/output/saved_presets.json` are copied over automatically (the old files are left untouched).
- **Stale previews no longer replace newer ones:** Starting a new render cancels the older one still running, and the browser ignores any reply that isn't the newest. Fixes the viewer, download and file name jumping back to a part you had moved away from.
- **Binary STL output turned on:** The OpenSCAD capability check read the wrong output stream, so `--export-format=binstl` (and `--backend=Manifold` on builds that need it) were never passed. Previews are now about 5× smaller. The check runs once at startup instead of on every render.
- **Text with a backslash or quote** (e.g. `C:\` or `6" bin`) no longer breaks the render.
- **Two trash buttons in the preset bar** (one of which did nothing) and a page-load error from the old preset code.

### Removed
- **`/api/export_multicolor_3mf`:** This endpoint never worked (it crashed on a missing import, and `06_boxes_organizers.scad` never had the `inlay_text_only` / `inlay_frame_only` render modes it relies on) and no button used it. Removed for now; multicolor lid export can come back as its own feature.
- **`/api/send_to_moonraker`:** Not connected to the UI, and Moonraker only accepts sliced G-code, not STL/3MF. Removed along with the `HF_PRINTER_IP` setting.

### Changed
- **Short dowels:** `20_dowels.scad` accepts lengths down to 1 mm, with the bevel and taper scaled to fit. The length dropdown now also offers 5, 8, 10 and 12 mm.
- **Render timeout:** OpenSCAD runs are stopped after 300 s by default (`HF_RENDER_TIMEOUT`).
- **Input checks:** Generator names must be plain `*.scad` files in `/generators`; parameter names must be simple identifiers and values must be text, numbers or true/false.
- **Save Kit to Library** reuses the last kit render when the cart hasn't changed instead of rendering every part again.
- **Concurrent-safe output files:** Renders and kit builds write to private temp files and swap them into place.
- **No more personal paths in the repo:** `docker-compose.yml` reads the library path, port and render timeout from a `.env` file. Added `.env.example`; `.env` and `output/presets.json` are git-ignored. `main.py` paths can also be set with `HF_GENERATORS_DIR`, `HF_OUTPUT_DIR`, `HF_LIBRARY_DIR` and `HF_LIBRARY_DISPLAY_PATH`.
- **Dockerfile** pins the OpenSCAD base image to `dev.2026-11-09` (`OPENSCAD_TAG` build arg) and BOSL2 to a specific commit (`BOSL2_REF` build arg), so rebuilds don't silently change geometry.
- **Browser tab icon:** Added `favicon.ico`, a 32 px PNG and an Apple touch icon (made from `icon.webp`) in `app/static/`, linked from the page and served at `/favicon.ico`.
- Kit cart labels are HTML-escaped; removed duplicate imports and unused code in `main.py`.

## [v1.3.1] - 2026-11-19
### Added
- **Parametric Dowel Generator (`20_dowels.scad`):** Flat-printed two-piece split dowels (and one-piece flat-sided option) with metric/imperial presets, tapered crush ribs, fluted glue grooves, and 45° beveled insertion tips.
- **README Troubleshooting Note (`README.md`):** Documented how to clear Chrome's HTTP LAN download confirmation prompt.

### Changed & Fixed
- **Render Performance (`17_cabinet_shelf_pin.scad`):** Relaxed `$fs` from `0.05` to `0.15` for significantly faster `minkowski()` rendering in the web UI.

## [v1.3.0] - 2026-11-16
### Added
- **7 New Parametric Generator Categories (`13`–`19`):**
  - `13_fan_louver_grill.scad`: Parametric louvered fan grill and vent hood (40 mm–140 mm standard fan frames or custom dimensions).
  - `14_desk_cable_grommet.scad`: Flanged desk cable grommet ring, round/slot/comb/solid cap, and optional 4-fin press-fit retainer ring.
  - `15_slotted_cable_duct.scad`: Slotted finger wiring duct, snap-on lid, zip-tie floor arches, and interlocking bowtie splice keys.
  - `16_plant_pot_grid.scad`: Split-sector plant pot soil cover grid with honeycomb, gyroid, hex, round, slot, and radial slit patterns plus optional rim pegs.
  - `17_cabinet_shelf_pin.scad`: Side-printed crush-ribbed cabinet shelf support pin with batch quantity layout.
  - `18_bottle_syringe_clip.scad`: Grip-nub medicine bottle and dual syringe clip holder.
  - `19_gusset_l_bracket.scad`: Minkowski-rounded gusseted L-bracket with countersunk mounting holes.
- **Split & Fold Bolt Engine (`01_fasteners.scad`, `07_clamps_mounts.scad`):** Integrated flat-printed Split & Fold living-hinge bolts and coarse print-thread nuts (M3–M24), restored knurled thumb heads for round clamps, auto-locked square clamps to socket heads for corner clearance, and added optional flat-printed installation tools.

### Changed & Fixed
- **Flag-Free L-Keys with Tactile Metric Notches (`05_install_tools.scad`):** Removed Torx options and side flag tabs on L-keys; added tactile 45° V-notches on metric hex keys (1 notch per mm + half-notch for .5 mm sizes).
- **Preset Save & Restore Engine (`main.py`, `index.html`, `box_designer.js`):** Removed stale inline script overrides in `index.html` and upgraded `/api/presets` to store lossless DOM snapshots and 2D layout states.

## [v1.2.3] - 2026-11-12
### Changed & Improved
- **Recalibrated 5-Level Clasp Tightness (`06_boxes_organizers.scad`):** Removed backing-wall preload and tuned the washboard friction tab beam (`2.8 mm`) with 5 selectable `clasp_bite` settings: `0.15 mm` (Kid-Friendly / Featherlight), `0.25 mm` (Easy Everyday — new default), `0.35 mm` (Medium Snug), `0.45 mm` (Firm Toolbag Grip), and `0.60 mm` (Heavy Duty Lock).
- **Quick Clasp Tightness UI Control (`box_designer.js`):** Added a quick-access `🔒 Clasp Tightness` selector directly inside the 2D Box & Lid Designer card.

## [v1.2.2] - 2026-11-12
### Added & Improved
- **Heavy-Duty Washboard Friction Clasp (`06_boxes_organizers.scad`):** Replaced the thin vertical latch with a 3.4 mm gusseted friction tab and 5 interlocking 45° support-free washboard ridges on the base wall, complete with adjustable `clasp_bite` grip tension (`0.45 mm`, `0.65 mm`, `0.85 mm`) and protective side guide cheeks.
- **Interactive 2D Lid Engraved Cutout Designer (`box_designer.js`, `06_boxes_organizers.scad`):** Added a live 2D Lid Top Designer with ghost cubby divider overlays, mouse drag-to-move wording, drag-to-scale font handles, and draggable border frame margins that engrave cleanly into the Z=0 build-plate face of the slim 8 mm lid.
- **Category-Filtered Full-State Preset Manager (`box_designer.js`):** Preset dropdown now filters automatically by the active generator category and captures/restores all custom numeric inputs, 2D cubby layouts, and 2D lid cutout layouts.
- **Live Frontend Volume Mounts (`docker-compose.yml`):** Added direct volume mounts for `./app/templates` and `./app/static` to keep host and container UI files synchronized.

## [v1.2.1] - 2026-11-12
### Added & Fixed
- **Universal 9-Category 2D Interactive Schematic Suite (`box_designer.js`):** Self-initializing DOM `MutationObserver` hooks providing live 2D blueprints and interactive sliders across Boxes (`06`), Fasteners (`01`), Standoffs (`04`), Clamps (`07`), Brackets (`08`), Knobs (`09`), Enclosures (`10`), Gauges (`11`), and Gaskets (`12`).
- **Slide-On Dovetail Track Cover Box (`06_boxes_organizers.scad`):** Added `slide_box` container style featuring 45° self-supporting dovetail rails, positive detent click-lock bumps, thumb-push grip grooves, and flush anti-mix compartment sealing.
- **Zero-Fulcrum Hinged Case Clearances & Anti-Mix Lid Dividers (`06_boxes_organizers.scad`):** Added Y-mirrored compartment dividers inside the hinged lid (`flush_seal`) and carved opposing knuckle swing-clearance pockets into the rear walls while keeping the inward snap-locking cones 100% intact.
- **Balanced Thread Fit & Clamp Hardware Replacement Modes (`01_fasteners.scad`, `07_clamps_mounts.scad`):** Tuned `standard` thread bite to smooth hand-threading tolerances and added `Bolt & Nut Only` / `Nut Only` render options to band clamps.
- **Shop Calibration Gauge 3-Fit Guide (`11_gauges_jigs.scad`):** Added interactive instructions explaining Press-Fit (`.08`), Daily-Driver Thread/Tool Fit (`.12`), and Free-Sliding Fit (`.16+`).

## [v1.2.0] - 2026-11-11
### Added
- **6 New Hardware Generator Categories (`07` through `12`):**
  - `07_clamps_mounts.scad`: Round pipe and square/rectangular tube tangential band clamps, C-clamps, 2-hole saddle straps, split-ear P-clips, 2-piece split blocks, and auto-widening snap-in clips with unobstructed countersink bores.
  - `08_brackets_joinery.scad`: Heavy-duty gusseted L-brackets, flat L/T plates with selectable `Triangled 45°`, `Rounded Fillet`, or `Squared 90°` interior corners, independent Arm 1 / Arm 2 countersink side controls, 3-way corner brackets, and 2020/4040 extrusion gussets.
  - `09_knobs_handles.scad`: 3-to-8 lobe star knobs, knurled thumbwheels, wing knobs, and U-pull handles with top/bottom hex traps or printed threads.
  - `10_enclosures_plates.scad`: Vented electronics project enclosures with PCB standoffs and 35mm DIN-rail snap-on clips.
  - `11_gauges_jigs.scad`: Printer fit-slop calibration matrix (`0.08mm`–`0.25mm`), bolt/nut sizer card, and self-centering V-block pipe drill jig.
  - `12_gaskets_seals.scad`: Bolt-circle pipe flange gaskets, rectangular enclosure seals, D-profile O-rings, 1-gang/2-gang/4x4 weatherproof electrical box gaskets, and panel knockout grommets.
- **Multi-Object `.3MF` Kit Exporter:** Exports packed build plates as standard `.3mf` archives where every part remains a distinct, selectable object in OrcaSlicer.
- **Zero-Config `/api/export/` Downloads & Native `orcaslicer://` Launch:** Clean filename routes eliminate browser security warnings and launch directly in OrcaSlicer without custom scripts.
- **Interactive 2D Visual Bracket & Enclosure Designers:** Live 2D schematic canvas for brackets and enclosures alongside the 2D cubby designer.
- **3D Cutaway X-Ray Slider & Saved Presets Manager:** Real-time Three.js clipping plane for inspecting internal threads/sockets and JSON preset storage for parts and kit recipes.
- **Horizontal D-Cut Bolt Mode (`01_fasteners.scad`):** Optional flat-sided horizontal printing orientation for 4x–5x higher tensile strength.

## [v1.1.0] - 2026-11-11
### Added
- **Interactive 2D Visual Cubby & Divider Designer (`box_designer.js`):** Click-and-drag 2D canvas and multi-sliders for custom column widths, independent row counts per column, and automatic remainder calculation on the final cubby.
- **3D Stamped Tool Size Markings (`05_install_tools.scad`):** Automatic Metric (`10mm`, `5mm`) and SAE fraction (`7/16"`, `3/16"`, `T30`, `PH2`) engraved or embossed text across all wrenches, hex bits, L-keys, nut drivers, and handles.
- **Exact Unthreaded Shoulder Grip + Positive Nut-Stop (`01_fasteners.scad`):** Added `partial_grip` mode with an integrated thread-stop collar and embedded thread lead-in so nuts stop at the exact specified grip length with zero back-side bolt protrusion.
- **Post-Print Snap-Together Box Hinge & Cantilever Clasp (`06_boxes_organizers.scad`):** Flex-slotted detent knuckle hinge and positive-locking cantilever front hook clasp.

## [v1.0.0] - Initial Release
- Offline FastAPI + Headless `openscad-nightly` (Manifold) + BOSL2 + Three.js Docker stack.
- Parametric Fasteners, Gears, Bearings, Spacers/Standoffs, and Install Tools.
- Build Plate Kit Cart with automated 2D bin-packing and `.stl` / `.zip` export.
- Universal custom decimal and SAE fraction-to-mm input converter.
