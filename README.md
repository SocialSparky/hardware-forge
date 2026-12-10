# ⚙️ Hardware Forge

A 100% offline, self-hosted Docker web application for generating parametric 3D-printable mechanical hardware, fasteners, gears, bearings, standoffs, installation tools, storage organizers, clamps, brackets, knobs, enclosures, shop gauges, and gaskets.

## 🚀 Key Platform Features
- **Zero Cloud Dependencies:** Bundles headless `openscad-nightly` (with multi-core `Manifold` engine), the **BOSL2** library, FastAPI, and local `Three.js` WebGL preview.
- **25 Parametric Hardware Categories:**
  1. `01_fasteners.scad` — Metric & Imperial bolts, hex/jam/thick nuts, washers, acorn (cap) nuts, threaded rods, positive-stop flush-nut shoulder bolts, horizontal D-cut high-strength mode, and axle pins with snap-on retaining clips or cross holes.
  2. `02_gears.scad` — Spur, helical, herringbone, internal ring gears, and linear racks.
  3. `03_wheels_pulleys.scad` — V-groove wheels, tire wheels with separate TPU tires, GT2 timing pulleys, and round-belt pulleys; centers for a plain axle, a printed bushing, metal bearings (608, 625, 623, 688, MR105, 6000, 6001), or a set screw. Lists matching bolts, pins, washers and spacers.
  4. `04_spacers_standoffs.scad` — Round/hex unthreaded spacers, female threaded standoffs, male-female hex standoffs, plain and flanged bushings, and set-screw shaft collars.
  5. `05_install_tools.scad` — Stamped combination wrenches, adjustable spanners, 1/4" hex insert bits, fluted screwdrivers, T-handles, L-keys, and nut drivers.
  6. `06_boxes_organizers.scad` — Snap-hinge utility cases, modular multi-drawer cabinets, parts organizer trays, and fluted gift boxes.
  7. `07_clamps_mounts.scad` — Round & square/rectangular tube worm/band clamps, C-clamps, 2-hole saddle straps, split-ear P-clips, split pillow blocks, and snap-in conduit clips.
  8. `08_brackets_joinery.scad` — Ribbed L-brackets, flat L/T joining plates (with squared, filleted, or triangled 90° corners), 3-way box corners, and 2020/4040 extrusion gussets.
  9. `09_knobs_handles.scad` — Star clamping knobs, knurled thumbwheels, wing nuts, and U-pull equipment handles.
  10. `10_enclosures_plates.scad` — Vented electronics project boxes (with PCB standoffs & cable glands) and 35mm DIN-rail snap clips.
  11. `11_gauges_jigs.scad` — Printer calibration test print (for Printer Profiles), quick 5-slot slop gauge, Metric/SAE bolt & nut gauge card, and 90° V-block center-drilling jig.
  12. `12_gaskets_seals.scad` — Bolt-circle flange gaskets, rectangular enclosure seals, O-rings, NEMA electrical box gaskets, and panel knockout grommets.
  13. `13_fan_louver_grill.scad` — Louvered fan grills and vent hoods for 40–140 mm fans or custom sizes.
  14. `14_desk_cable_grommet.scad` — Desk cable grommet ring, cap and press-fit retainer.
  15. `15_slotted_cable_duct.scad` — Slotted finger wiring duct with snap lid and splice keys.
  16. `16_plant_pot_grid.scad` — Plant pot soil guard / cat-proof grid in several patterns.
  17. `17_cabinet_shelf_pin.scad` — Crush-ribbed cabinet shelf support pins.
  18. `18_bottle_syringe_clip.scad` — Grip-nub bottle clip holding 1–4 syringes, plungers or tubes, spaced automatically to clear the bottle body.
  19. `19_gusset_l_bracket.scad` — Rounded L-brackets with gusset.
  20. `20_dowels.scad` — Flat-printed split-half dowels.
  21. `21_shims_wedges.scad` — Tapered wedges, U-shaped slotted shims, labeled flat shim sets, stepped shims, and interlocking leveling wedge pairs.
  22. `22_hinges.scad` — Butt hinges: print-in-place (45° cone pivots), or separate leaves joined by scrap filament, a bolt with captive nut, or an axle pin; rounded corners and custom screw hole spacing.
  23. `23_extrusion_accessories.scad` — For 2020 / V-Slot, 3030 and 4040 aluminum extrusion: slide-in and twist-in T-nuts, corner brackets, end caps, slot covers, cable clips and panel clips.
  24. `24_feet_bumpers.scad` — Dome bumpers, round and square feet (stick-on, screw or magnet), leg caps / chair tips, and leveling feet with a receiver plate and lock nut.
  25. `25_latches_snapfits.scad` — Snap-fit hooks with catches (with a bending-strain check), sliding barrel bolts, turn buttons, magnet holders and friction bump catches.
- **Interactive 2D Visual Schematic Designers:** Drag-and-slide 2D layout canvases for variable box/drawer cubbies, structural brackets, and electronics enclosures.
- **Build Plate Kit Cart & Multi-Object `.3MF` Export:** Queue multiple parts and quantities onto an auto-arranged build plate and export as a **Multi-Object `.3MF`** (keeping every part individually selectable in OrcaSlicer), combined `.STL`, or `.ZIP` bundle.
- **Printer Profiles (Fit Calibration):** Click 📏 Calibrate Printer at the top of the left panel, print the calibration test print (a plate with numbered holes and a peg), try the peg in each hole, and save which hole is snug and which is free as a named printer profile. Every clearance setting across the generators (threads, bores, hinge gaps, nut traps, bearing pockets, dowels, lids, tools) then fills in from the active profile, marked with a 🖨️ badge, and you can still override any of them per part.
- **Search & Favorites:** Find any part by name, setting or option ("608", "M8", "TPU", "hinge"), and star the categories you use most so they're listed first.
- **Optional Print Settings in the .3MF:** Tick one box to have every .3MF carry recommended per-object OrcaSlicer settings (strong solid infill for bolts, soft gyroid for TPU tires and feet, and so on). Off by default, so your own OrcaSlicer settings apply.
- **One-Click Slicer Launch & 3D Cutaway X-Ray:** Launch kits or single parts straight into OrcaSlicer via native `orcaslicer://` links, save reusable part/kit presets, and inspect internal thread clearances with the live 3D cross-section slider.

## Setup

```bash
git clone https://github.com/SocialSparky/hardware-forge.git
cd hardware-forge
cp .env.example .env     # then edit .env for your machine
docker compose up -d --build
```

Open `http://localhost:8095` (or the port you set in `.env`).

## Configuration

Settings live in `.env` (see `.env.example`). `.env` is git-ignored, so your paths stay private.

| Variable | Default | Purpose |
|---|---|---|
| `HF_PORT` | `8095` | Port the web UI is served on |
| `HF_LIBRARY_PATH` | `./library` | Host folder that "Save to Library" writes into (under `Hardware_Forge/`) |
| `HF_RENDER_TIMEOUT` | `300` | Seconds before a single OpenSCAD render is stopped |

Saved part presets and kit recipes are stored in `output/presets.json`, and printer profiles in `output/printer_profiles.json`, so they survive image rebuilds and app updates.

**Portainer:** paste `docker-compose.yml` into a stack and add the same variables under *Environment variables* (or use *Load variables from .env file*).

## Releasing

Releases are published automatically from `CHANGELOG.md` by `.github/workflows/release.yml`:

1. Keep adding to the top section while you work. While its heading says `## [vX.Y.Z] - Unreleased`, pushes don't create a release.
2. When you're ready, change the heading to a date, e.g. `## [v1.5.0] - 2026-12-10`, commit and push.
3. GitHub tags that commit `v1.5.0` and publishes it as the **Latest** release, with that section of the changelog as the notes. You can watch it under the repo's **Actions** tab.
4. For the next round of work, add a new `## [v1.5.1] - Unreleased` (or `v1.6.0`) heading above it.

A version that already has a release is never published twice.

## Troubleshooting

### Chrome Asks to "Keep" Before Downloading Files
When accessing Hardware Forge over plain `http://` on a local network IP (e.g., `http://192.168.x.x`), Chrome flags downloads as insecure by default.
* **Local Machine:** Access the app via `http://localhost:<port>` instead of your LAN IP (Chrome treats `localhost` as secure).
* **LAN / Server Access:** Click the **Site Settings** icon in the Chrome address bar, set **Insecure content** to **Allow**, and reload the page—or serve the container over `https://` using a reverse proxy.
