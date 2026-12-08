# Changelog

All notable changes to **Hardware Forge** are documented in this file.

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
