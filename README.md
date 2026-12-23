# ⚙️ Hardware Forge

A self-hosted web app for designing 3D-printable hardware: bolts and nuts, gears, pulleys, brackets, hinges, knobs, enclosures, cable management, pegboard and Gridfinity storage, and more. Pick a part, set its size and fit, check the 2D drawing and 3D preview, and send it straight to your slicer.

It runs entirely offline in Docker. OpenSCAD (with the BOSL2 library) builds the models on your own machine.

![Hardware Forge: a Gridfinity bin growing from 1 to 3 units, with its 2D drawing and 3D preview](docs/images/demo.gif)

## Highlights

- **47 part categories, grouped in the menu** (listed below). Nearly all have a live 2D drawing with sliders, and the parts are designed to print without supports.
- **Fits your printer:** print the calibration test print once (📏 Calibrate Printer) and every clearance in the app follows your printer's snug and free fits. You can still override any of them. Pick your printer (or enter a custom bed size) and the 3D view shows the bed, warns when a part won't fit, and spreads long layouts and kits across the bed and extra plates.
- **Metric and inch:** ISO metric (M3–M24) and UNC fasteners (#4-40 to 3/4"-10), plus any custom thread diameter from 1 to 300 mm (typed in mm, or in inches as decimals or fractions). Inch sizes throughout, and inches can be typed into any custom-size box.
- **Text, icons and logos** on tags, knobs, lids, bins and labels: engraved, raised, or inlaid in a second color. Upload your own SVG logo.
- **Two-color prints:** two-color parts export as .3MF files with Base and Text already assigned to filaments 1 and 2.
- **Straight to the slicer:** 🚀 sends a part or a whole kit to OrcaSlicer or Bambu Studio, or downloads it as .3MF, .STL or a .ZIP.
- **Kit cart:** queue several parts and quantities onto one auto-arranged plate, exported as one multi-object .3MF.
- **Shopping lists:** parts that need hardware list it, with screw lengths worked out, 🔎 Find links, and 🖨️ Print it for anything Hardware Forge can print instead. Printed hardware a part needs (bolts, nuts, washers, pins) comes on the same plate automatically, or, if you turn that off, the kit cart offers it in one click.
- **Search, favorites, presets and settings codes:** find a part by name or setting ("M8", "608", "TPU"), star the categories you use, save presets and kit recipes, and share any part or kit as a short code that loads on another install.
- **Optional print settings in the .3MF:** recommended per-part slicer settings (solid infill for bolts, soft infill for TPU, and so on). Add your nozzle size and material to your printer profile and the layer height, walls and brim follow them, on any printer. Off by default.
- **Dark or light theme** and a choice of preview color.

## Categories

**Fasteners & Shop Hardware**
- **Fasteners:** metric and inch bolts (split & fold, flat, or upright in one piece), nuts, acorn (cap) nuts, washers, threaded rod, threaded-end rods (a plain rod of any diameter with a thread on one or both ends), shoulder bolts, and axle pins with clips. Any custom diameter, from tiny up to 150 mm and beyond: pitch, thread depth, head, nut, washer and tool all scale from the nearest standard size, and it warns when a part won't fit your bed.
- **Spacers, Standoffs & Bushings:** spacers, threaded standoffs, bushings and shaft collars.
- **Install Tools:** wrenches, adjustable spanners, hex bits, screwdrivers, T-handles, L-keys and nut drivers.
- **Dowels**, **Cabinet Shelf Pins**, **Shims & Wedges**, and **Feet & Bumpers** (including leveling feet).

**Motion & Mechanisms**
- **Gears:** spur, helical, herringbone, ring gears and racks.
- **Wheels & Pulleys:** V-groove and tire wheels, GT2 and round-belt pulleys, with bearing, bushing or set-screw centers.
- **V-Belt Pulleys:** 3L, A/4L, B/5L, Z and SP sections, 1–3 grooves, and keyed bores, with a speed and belt-size calculator. They split at the groove so they print without supports.
- **Shaft Couplers:** join two shafts of the same or different sizes, rigid (two bolted halves) or flexible (two hubs and a TPU spider).
- **Bearing & Shaft Mounts:** pillow blocks and flange mounts for standard ball bearings (623–6004, R4–R8 or your own size), and split clamps for smooth rods and LM6UU–LM12UU linear bearings.
- **Hinges:** print-in-place, or separate leaves joined by a pin or bolt.
- **Latches & Snap-Fits:** snap hooks, barrel bolts, turn buttons and magnet catches.
- **Pivots, Ball Joints & Flexures:** lockable ball joints, printed springs and living hinges.

**Brackets, Clamps & Mounts**
- **Pipe & Tube Connectors:** elbows (any angle), tees, crosses, corners, joiners, feet and end caps for building frames from PVC pipe, EMT conduit, dowel or square tube.
- **Brackets & Joinery** and **Gusset L-Brackets.**
- **Clamps & Mounts:** hose and tube clamps, C-clamps, P-clips, split tube blocks and conduit clips.
- **Desk Anti-Wobble Wall Brace:** a clamp-on wheel that rolls on the wall behind a standing desk, sized to your desk and wall gap, with a tap-in wedge or a big printed thumb bolt.
- **Desk Edge Mount:** clamps onto the edge of a desk to hold anything that mounts by a swivel plug (clip-on fans, lamps, lights…), a camera or gadget on a 1/4"-20 (or metric) bolt, or anything on a two-hole plate. The plate sits over the desk or out past the edge, and a short lower jaw reaches only as far as the frame rail allows, locked by a self-locking sliding wedge (no hardware) or a printed thumb bolt.
- **Aluminum Extrusion Accessories:** for 2020, 3030 and 4040.
- **Camera Mounts:** GoPro-style, cold shoe, Arca-Swiss, lens caps and card holders.

**Knobs, Handles & Repair Parts**
- **Knobs & Handles:** cabinet knobs, bar and cup pulls, clamping and shaft knobs.
- **Appliance Knobs:** five common shapes for washers, dryers, stoves and ovens, with the shaft's flat set to any angle so the pointer reads correctly.
- **Caster Stem Tube Adapters:** plugs that press into round, oval or square cart and chair leg tubes and hold a caster stem or bushing sleeve, with crush ribs and a collar that can add height.
- **Hose Adapters:** join two hoses, pipes or tool ports of different sizes, for shop vacs, dust collection and small tubing, with a smooth taper or barbs.
- **Gaskets & Seals:** flange and box gaskets, O-rings and knockout grommets.

**Storage & Organization**
- **Boxes & Organizers:** hinged and sliding cases, drawer cabinets and divided trays.
- **Gridfinity:** bins, bit holders and baseplates built to the published spec, including drawer-fitting plates split to fit your bed.
- **French Cleat Storage:** wall rails, and hooks, shelves, tool racks, bins and blank plates that hang on them. Also fits wooden 45° cleats.
- **Tool & Battery Holders:** bench, wall or French cleat blocks for labeled drill bit sets (metric or inch), hex bits, sockets and batteries.
- **Pegboard:** flat-printed J-curl hooks and braced shelf brackets, tool racks and labeled bins, for 1/4" and 1/8" pegboard and IKEA SKÅDIS.
- **Hooks & Hangers:** wall, coat, door, shelf and headphone hooks, closet-rod flanges and shelf brackets.
- **Bottle & Syringe Clips** and **Plant Pot Grids.**

**Electrical, Cable & Enclosures**
- **Cable Management:** straps and clips sized to the actual cable (Romex 14/2–10/3, Cat5e/6/6A, coax, cords, MC), cable combs, zip-tie mounts, J-hooks, under-desk trays, raceway and wire markers.
- **Raceway Fittings:** elbows, tees, crosses, inside and outside corners, couplings and end caps for Wiremold, CordMate or any raceway you measure. The covers click onto the bases; a test piece sets the fit. For low-voltage cable only.
- **Jars With Lids:** any size, with 15 outside textures (diamonds, ribs, honeycomb, bricks, facets and more) and seven kinds of lid: screw-on, bayonet, snap-on, slip-on, stopper, hinged and magnetic. The top can have text or a logo, a knob, shaker holes, a coin slot or a hole for a straw or yarn. Optional TPU gasket, and an optional smooth band for a label.
- **Small Board Cases:** snap-shut cases for ESP32 boards, D1 mini, Raspberry Pi Pico, Arduino Nano, XIAO or any board you measure. No screws.
- **Enclosures & Plates:** vented project boxes (with standoffs and plug openings for the Raspberry Pi 3/4/5 and Zero, and the Arduino Uno) and DIN-rail clips.
- **Slotted Cable Duct**, **Desk Cable Grommets** and **Fan Louver Grills.**

**Labels, Gauges & Jigs**
- **Tags, Labels & Plates:** keychain tags, label plates, cable flags and desk signs, in two colors.
- **QR Code Placards:** two-color QR code signs for a link, guest Wi-Fi, text, a phone number or an email, with a caption, icon, border and holes, a hang hole or a desk stand. The code is made in the app; no website needed.
- **Gauges, Jigs & Calibration:** the printer calibration print, a slop gauge, a bolt & nut gauge card and a V-block jig.

## Setup

### Quick start (ready-made image)

```bash
docker run -d --name hardware-forge -p 8095:8095 \
  -v ./hf-data:/output -v ./hf-library:/library \
  --restart unless-stopped ghcr.io/socialsparky/hardware-forge:latest
```

Open `http://localhost:8095`. `/output` keeps your presets, printer profiles and preferences, and `/library` is where **Save to Library** puts files. Use `:latest`, or pin a version such as `:v1.7.3`.

**Unraid:** add `https://github.com/SocialSparky/hardware-forge/tree/main/deploy/unraid` under *Docker → Template Repositories*, then pick **hardware-forge** in *Add Container*.
**Portainer:** under *Settings → App Templates*, set the URL to `https://raw.githubusercontent.com/SocialSparky/hardware-forge/main/deploy/portainer/templates.json`. Hardware Forge then shows up under *App Templates*.

### Build it yourself

```bash
git clone https://github.com/SocialSparky/hardware-forge.git
cd hardware-forge
cp .env.example .env     # then edit .env for your machine
docker compose up -d --build
```

Open `http://localhost:8095` (or the port you set in `.env`). This setup mounts `./generators`, so edits to the `.scad` files show up without a rebuild.

**Portainer stack:** paste `docker-compose.yml` into a stack and add the same variables under *Environment variables* (or use *Load variables from .env file*).

### Updating

The version you're running is shown next to the title, with a **⟳ Check for updates** button. It asks GitHub for the newest release only when you click it.

- **Ready-made image** (docker run, Unraid, Portainer App Template): pull `ghcr.io/socialsparky/hardware-forge:latest` again and recreate the container. In Portainer, that's *Recreate* with *Re-pull image* on.
- **Built from Git:** run `git pull` in your checkout, then restart the container (`docker compose up -d --build`, or *Update the stack* in Portainer). Rebuild the image only if the `Dockerfile` changed.

Your presets, profiles and library live in `/output` and `/library`, so updating never touches them. Hard-refresh the page (Ctrl+Shift+R) afterwards.

## Configuration

Settings live in `.env` (see `.env.example`). `.env` is git-ignored, so your paths stay private.

| Variable | Default | Purpose |
|---|---|---|
| `HF_PORT` | `8095` | Port the web UI is served on |
| `HF_LIBRARY_PATH` | `./library` | Host folder that "Save to Library" writes into (under `Hardware_Forge/`) |
| `HF_RENDER_TIMEOUT` | `300` | Seconds before a single OpenSCAD render is stopped |

Presets, kit recipes, printer profiles and preferences are stored in `output/`, so they survive image rebuilds and updates.

## Troubleshooting

### Chrome asks to "Keep" a downloaded file
On plain `http://` at a network address (for example `http://192.168.1.20:8095`), Chrome can flag downloads as insecure.
* **Use the 🚀 slicer buttons.** OrcaSlicer or Bambu Studio fetches the file itself, so the browser never downloads anything and never asks.
* **On the server itself,** open `http://localhost:<port>`. Chrome treats `localhost` as secure.
* **From another computer,** click the site icon left of the address, open **Site settings**, set **Insecure content** to **Allow**, and reload. Or serve Hardware Forge over `https://` with a reverse proxy.

### The slicer doesn't open
The 🚀 buttons use the slicer's `orcaslicer://` or `bambustudio://` link, so the slicer must be installed on the computer you're browsing from. If nothing opens, use **Download the file instead** in the status bar, or pick plain download under the buttons.

### A part says the render timed out
Large or very detailed parts (big baseplates, long threaded rods, fine text) can take a while. Raise `HF_RENDER_TIMEOUT` in `.env` and restart the container, or use smaller settings.

### Changes don't show up after an update
Restart the container and hard-refresh the page (Ctrl+F5) so the browser loads the new version.

## Contributing

New part categories are single `.scad` files, so they're a great first contribution. [CONTRIBUTING.md](CONTRIBUTING.md) covers the settings format, the messages the app reads, the 2D drawings, the design rules, and `tools/check_generators.py`, which also runs on every pull request. Ideas and bug reports are welcome in [Issues](../../issues).

## Releases

See [CHANGELOG.md](CHANGELOG.md) for what's new in each version. Each release also publishes the Docker image to `ghcr.io/socialsparky/hardware-forge`. How releases are published is described in [RELEASING.md](RELEASING.md).

## License

[MIT](LICENSE): free to use, change and share, including in your own projects, as long as the copyright notice stays with it. The app uses [OpenSCAD](https://openscad.org) (GPL-2.0) and [BOSL2](https://github.com/BelfrySCAD/BOSL2) (BSD-2-Clause), which keep their own licenses. Parts you design and print with it are yours.
