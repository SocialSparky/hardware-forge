# Changelog

All notable changes to **Hardware Forge** are documented in this file.

## [v1.16.1] - 2026-12-31

### Fixed
- **Bayonet jar lids: back to the click from v1.15.0.** In test prints, the stiffer one in v1.15.1 wouldn't close at all. The original does need a firm twist, but holds well once it's past the click. **Firm** is now only a little firmer than Normal. Jars and lids printed with v1.15.1 or v1.16.0 need printing again.
- **You can see when a bayonet lid is closed.** Small raised ridges on the jar and lid line up once it's past the click.
- **Snap-on jar lids** have a smaller ridge. By calculation, the old one would have been too stiff to press on; neither has been test-printed.

## [v1.16.0] - 2026-12-30

### Changed
- **More room for the settings.** The slicer choice, theme and model color moved out of the bottom of the sidebar into a **⚙️ Preferences** popover next to Auto-Preview. The settings area is about 25% taller (485 px instead of 394 on a 1440 × 900 screen). On short laptop screens (720 px) it can shrink further, so the buttons at the bottom always stay on screen, where before they were pushed off the bottom.
- **Shorter button labels** that fit on one line: 🔄 Refresh Part, ⬇️ STL, 🚀 Slice in Orca, 📁 To Library, and 🎯 .3MF in the kit cart. The full descriptions are in their tooltips.
- **A friendlier first visit.** With no printer profile yet, a one-line "Calibrate your printer" prompt with **Start** and **Later** shows instead of all six calibration steps filling the sidebar. Later is remembered, and 📏 Calibrate Printer still opens the steps any time.
- **The kit cart stays out of the way while it's empty.** It starts folded up instead of covering the top-right of the 3D view, and opens by itself when you add the first part, unless you've opened or closed it yourself.
- **Light theme:** the calibration panel is now light too, and the Cutaway X-Ray and ⤢ Fit text is dark blue, so it can be read on white.

## [v1.15.1] - 2026-12-23

### Added
- **Jars: Fit Test.** Prints just the jar's neck and the lid, so you can check the fit of any lid before printing the whole jar.

### Fixed
- **Bayonet jar lids** now click firmly. In a test print the lid locked but barely clicked, because the bump was so small that printing rounded most of it off. The bump is now taller and wider, slides in gently and is harder to turn back. Print the jar and lid again together: they don't click properly with ones from v1.15.0.

## [v1.15.0] - 2026-12-23

### Added
- **Jars: seven kinds of lid.** Screw-on (as before), bayonet (push down, short twist, click), snap-on, slip-on, stopper, hinged (a piece of filament is the pin) and magnetic. The category is now called **Jars With Lids**. Saved presets still make the same jar.
- **Jars: five lid tops.** Plain, knob, shaker holes, coin slot, or one hole for a straw, yarn or cable. They work with every kind of lid.
- **Jars: optional TPU gasket** for screw-on and bayonet lids.

### Fixed
- **Recommended print settings:** TPU parts, such as tires, no longer get a brim when your printer profile's material is ABS, ASA, PC or Nylon.

## [v1.14.0] - 2026-12-23

### Added
- **New category: French Cleat Storage.** Wall rails, and hooks, shelves, tool racks, bins and blank plates that hang on them. Lift a part off and move it anywhere. Works with printed rails or wooden 45° cleats from 9.5 to 19 mm (3/8" to 3/4") thick.
- **New category: Pipe & Tube Connectors.** Elbows (90° or any angle), tees, crosses, 3-, 4- and 5-way corners, joiners, feet and end caps for building frames, racks and stands from PVC pipe, EMT conduit, dowel or square tube. The main pipe can run straight through, the second pipe can be a different size, and pipes are held by a screw, a bolt (M5, M6 or 1/4"-20) or glue.
- **New category: Jars With Twist Lids.** Any size, with 15 outside textures: smooth, ribs, flutes, waves, spiral, facets, diamonds, studs, bumps, honeycomb, triangles, bricks, weave, cubes and stone. The lid is flush with the jar and can carry text, an icon or your logo.
- **Raceway fittings are back, redesigned** (new category: Raceway Fittings). Elbows, tees, crosses, inside and outside corners, couplings and end caps, for Wiremold, CordMate or any raceway you measure. The old covers caught by only 0.3 mm on short legs. Now the base is as wide as the raceway needs, the cover's long legs catch 0.8 mm (adjustable) at the bottom, and there's a small test piece for dialing in the fit. For low-voltage cable only.
- **Nozzle size and material in the printer profile** (both optional, for any printer). The recommended print settings in the .3MF then follow them: layer height is half the nozzle, walls keep the same thickness, and materials that warp (ABS, ASA, PC, Nylon) get a brim. Your slicer keeps its own speeds and temperatures.
- **Recommended print settings in the .3MF now cover every category,** and turn supports off, since every part is made to print without them. Raceway corners also get a brim.
- **New category: Small Board Cases.** Snap-shut cases, with no screws, for ESP32 DevKit, DevKitC, S3 and C6 boards, D1 mini, Raspberry Pi Pico, Arduino Nano, XIAO, or any board you measure. Room for soldered pins or jumper wires, a USB opening, a cable hole, and optional text on the lid.
- **New category: Shaft Couplers.** Joins two shafts of the same or different sizes, such as a 5 mm motor to an 8 mm lead screw. Rigid (two bolted halves) or flexible (two hubs with a TPU spider), for round or flatted shafts.
- **Project box:** standoffs and plug openings for the Arduino Uno R3.
- **Tool & Battery Holders:** can now hang on a French cleat.

### Fixed
Every category, and nearly every menu choice at its default size, was checked layer by layer for parts that would need supports. These did, or didn't hold together, and are fixed:
- **Male-female standoffs:** the threaded hole ran right up into the stud, so the stud was barely attached. The hole now stops below it.
- **Cabinet shelf pin:** the pin hung 3 mm above the bed. It now lies on the bed. The size and grip are the same.
- **Desk cable grommet:** "Outer Desk Ring Only" printed with its flange in the air. The ring and cap now print face down on their own, as they do on the full plate.
- **Hex insert bit, drawer knob and drawer label frame:** now slope out at 45° instead of sticking straight out.
- **Shims with snap-off lines:** grip ridges no longer float over the score lines.

## [v1.13.0] - 2026-12-23

Three new categories, and a review of all the others: every style and every setting was rendered.

### Fixed
- **Project box:** the lid now closes. Its lip ran into the four corner posts.
- **Project box:** a Raspberry Pi now fits. The "Pi" sizes were too small, and the standoffs weren't under the board's holes.
- **DIN-rail clip:** redesigned. It came out in loose pieces and couldn't snap onto a rail. It now hooks on, clicks in and has a release tab.
- **Brackets:** *Holes per Arm* and *Hole Shape* now work on T-plates and 3-way corners. T-plates come out at the length you pick, holes no longer run into the ribs or each other, and the shopping list counts the screws right.
- **Gears:** helical and herringbone gears can now be made as a **matching pair** (left- and right-hand). The drawing shows the real outside size and shaft spacing. Keyways use standard key sizes. You get a warning when the hole is too big for the gear.
- **Boxes & Organizers:** lid text and icons shrink to fit the lid. The sample text was cut off at both ends of the default box, and icons landed off the lid.
- **Drawer cabinet:** the wall-hanging slots were upside down. Drawers are slightly shorter when wall slots are on, so they clear the screw heads.
- **Easier printing, no supports:** the drawer cabinet prints on its back, and star knobs, wing knobs, thumbwheels and set-screw wheels print the other way up.
- **Threads that ignored the clearance setting:** round threaded standoffs, and the C-clamp with its one-piece screw.
- **Ball joint:** the hex key no longer prints stuck to the socket.
- **Part names in the slicer:** the two halves of the ball and the QR sign and its stand had each other's names.
- **Settings that disappeared** when you typed your own size (hinge screw holes, V-belt pulleys) now stay.
- **The settings list no longer disappears** while the printer calibration steps are open, or gets squeezed to a few lines on a laptop screen.
- **Desk edge mount:** says so when there is nothing to print, instead of failing.
- **Menus:** entries with a comma in them were split in two, which added choices that did nothing.

### Changed
- **Clearer settings:** about 290 setting descriptions are rewritten in plain words, with units. Settings that don't affect the style you picked are now hidden. Saved presets and share links still work.
- **The project box now starts at 98 × 69 mm inside** (fits a Raspberry Pi 3/4/5). It was 92 × 62.
- **Cutaway view:** the slider now reaches across the whole part, whatever its size.
- **The size of the part is also shown in inches.**

### Added
- **Works on a phone:** the 3D view sits on top with the settings below it.
- **Drawings** for brackets, project boxes and the DIN-rail clip.
- **New category: Bearing & Shaft Mounts.** Pillow blocks and flange mounts for standard ball bearings (metric 623–6004, inch R4–R8, or your own size), and split clamps for smooth rods and LM6UU–LM12UU linear bearings. Slotted holes let you line up the shaft, and an optional screw-on cover locks the bearing in.
- **New category: Hose Adapters.** Joins two hoses, pipes or tool ports of different sizes. Each end goes inside a hose or over a pipe, with a smooth taper or barbs.
- **New category: Tool & Battery Holders.** Stepped bench or wall blocks for drill bit sets with every size labeled (metric or inch), hex bits, sockets, batteries (AAA to D, 9 V, 18650, 21700, CR123A) or anything round.
- **Project box:** standoffs for the Raspberry Pi 3/4/5, Pi Zero or your own board's hole spacing, and optional wall openings for the Pi's plugs.
- The app's own tests now run on every pull request.

## [v1.12.1] - 2026-12-23

### Fixed
- **Save to Library always saves the part you asked for.** If the preview still shows other settings, the part is rendered first. Before, the old preview was saved under the new settings' name. Saved files now also use the readable name (`M8_hex_Nut`), so bolts of different sizes no longer overwrite each other.
- **A failed render is no longer sent to the slicer** or downloaded as a kit. Before, the previous part or kit went out in its place.
- **A damaged presets, printer profiles or preferences file is kept and recovered.** The damaged file is set aside and the last good copy (`.bak`) is used. Before, the next save replaced everything in it.
- **Presets open in their own category** after categories are added or removed.
- **Kits:** a part spread over several plates no longer overlaps the next one, two parts with the same name both make it into the .ZIP, and the piece count in saved file names includes printed hardware.
- **Printed bolts, nuts and pins added to a part follow your printer profile,** like every other clearance.
- **OpenSCAD running out of memory now shows an error** instead of "Rendering…" forever.
- **Fasteners:** the specs card and its buttons to add a matching nut, washer or wrench are back.
- **The 3D view frees its memory** after each render.
- **Ratchet band clamp:** the spec line shows how far it tightens.

### Changed
- **OpenSCAD** is updated to the December 21, 2026 nightly and **BOSL2** to its December 18 version.

### Added
- `tools/test_app.py`: quick tests of the app itself (saving, kits, presets, profiles). They don't need OpenSCAD.

## [v1.12.0] - 2026-12-22

### Added
- **New category: Caster Stem Tube Adapters** (Knobs, Handles & Repair Parts). A plug that presses into the end of a cart or chair leg tube and holds a caster's stem or its bushing sleeve.
  - Fits **oval (squished), round and square tubes**, set by the inside size both ways, and goes as deep into the tube as you choose.
  - The hole fits a 9.4 mm bushing sleeve or a 5/16", 3/8", 10 mm, 7/16" grip-ring, 12 mm or 1/2" stem, with a press, snug or free fit.
  - **Crush ribs** (4, 6 or 8, with how hard they grip) lock it in the tube, and a lead-in at the top starts it in easily.
  - A **collar** under the leg can add height (up to 1") for a stem that's too long.
  - Prints collar-down with no supports, as many as you need on one plate.
  - Warns when the wall around the hole gets thin, when the collar is narrower than the tube, and when the plug is short for a wide tube.
  - Based on a design for a school cart with a 15 × 13.1 mm oval leg and a 9.4 mm bushing sleeve; those are the defaults.

## [v1.11.2] - 2026-12-18

### Removed
- **The Surface Raceway & Fittings category, for now.** The fittings (elbows, tees, crosses, end caps and corners) didn't fit together well enough in test prints. The straight raceway with its snap-on lid is still in Cable Management, as before. The fittings may come back once they're redesigned and test-printed.

## [v1.11.1] - 2026-12-18

### Fixed
- **Surface raceway elbows, tees, crosses and end caps are now a full base and lid,** in the raceway's own profile (walls, snap ridges and a snap-on lid, with a rounded outside corner). Before, the base only filled the gap between the raceway ends, so it came out much smaller and narrower than its cover, with short stubs for walls. Now the base and lid are the same size, and the raceway butts up to the fitting's arms like two straight sections. The spec and drawing say how far each arm reaches. End caps now come with a base too.
- **Lids and covers print turned over instead of mirrored,** so angled fittings (wyes) match their base once flipped back.
- Checked: the lid seats on the base with no overlap, and raceways butt up to every arm without hitting anything at 30°, 45°, 90° and 120°. The joint cover and the inside and outside corners are still covers that slip over the raceway.

## [v1.11.0] - 2026-12-18

### Added
- **Printed hardware comes on the same plate, for every generator.** When a part's shopping list says to print something in another generator (a printed bolt, nut and washer for a clamp, an axle pin…), it's now rendered and put on the plate next to the part, at the right quantity, for single parts and the kit. The STL, 3MF (each piece its own named object), slicer and library buttons all include it, and the shopping list shows it under "Printed with this part". Turn it off with **🔩 Put printed hardware on the same plate** (next to the .3MF settings switch); the choice is remembered. Hardware renders are cached, so changing the part's settings doesn't re-render the bolt every time.
  - With it off, adding a part to the kit cart lists what it needs printed under **🖨️ Printed parts your kit needs**, with **➕ Add** and **➕ Add all**. "Buy or print" items are always offered there, under "Or print instead of buying". Every printable shopping-list line also has a **➕ Kit** button and shows **✓ In kit** once the kit has enough.
- **New category: Desk Edge Mount** (Brackets, Clamps & Mounts). A clamp for the edge of a desk that holds accessories in place of their spring clips or stands:
  - **What it holds:** a swivel plug through a hole (sized to the original clip: plate thickness, hole, and the plug's flange), a camera or accessory bolt sticking up (1/4"-20, 3/8"-16, M5, M6 or M8, clamped by a nut), or a plate with two screw holes (M3, M4, #6 or #8).
  - **Over the desk or out past the edge.** Over the desk (the default) the plate sits on a pocket, so the weight presses straight down instead of prying the clamp, and a hole through the base lets the plug's screw be driven up from below with the clamp off the desk. The mount moves back as needed so the screwdriver always clears the lower jaw, however far the jaw reaches under the desk. Out past the edge warns about the leverage.
  - **Fits tight spaces under the desk:** the lower jaw only reaches as far as you have room before a frame rail or apron (down to about 7 mm), and locks with a self-locking 1:10 sliding wedge in a dovetail track: no hardware, ±1.3 mm of take-up at the default width. Desks with more room can use a printed M10, 3/8"-16, M12 or 1/2"-13 thumb bolt with a captive nut and pressure pad.
  - **Prints a new swivel plug** by default (a copy of the original, sized from a few measurements of it: flange, post, the key pocket for the boss in the device's hub, and the device's screw), so a device can move between clamps. Or reuse the device's own plug. It prints flange down without supports; the screw head's recess has a 45° roof.
  - The thumb bolt has a thumb-screw (knurled) head by default, or a hex or socket head, and comes on the clamp's plate with its nut and washer.
  - Metric and inch. Prints on its side without supports (only short bridges: the pocket wall and the tops of the holes). The 2D drawing shows the clamp cut through the middle with the desk, the rail, the wedge or bolt, and the plug, hub and screwdriver path.

### Fixed
- **The settings panel scrolls as one.** The 2D drawing, reference card, shopping list and settings now scroll together, so a tall drawing no longer squeezes the settings into a small box at the bottom.

## [v1.10.0] - 2026-12-15

### Added
- **New category: QR Code Placards** (Labels, Gauges & Jigs). Two-color QR code signs made right in the app, no website needed:
  - **What it holds:** a link, a Wi-Fi network (phones join it when scanned; special characters in the name or password are handled), plain text, a phone number, a text message or an email.
  - **The code:** sized in mm, error correction L / M / Q / H, a standard or compact quiet zone, and the version picked for you. It warns when the squares are too small to print cleanly (under 1 mm, or under 1.5 mm for best scanning) or the text is too long.
  - **The plate:** inlaid flush, face-down (glossy face, scans best), raised, or engraved for paint. A caption above or below, with an icon or your own logo, an optional border, rounded corners, and screw holes, a hang hole, an adhesive back or a separate desk stand. Holes stay outside the quiet zone.
  - Codes are made by a new QR encoder library in OpenSCAD (generators/lib/hf_qr.scad: byte mode with UTF-8, versions 1–20, best mask by the standard penalty rules). It was checked cell for cell against the qrcode Python library, and printed codes were sliced and scanned back.
- **New category: Surface Raceway & Fittings** (Electrical, Cable & Enclosures). The snap-on-lid raceway now has its own category with the fittings to go with it:
  - **Flat elbow, tee and cross, at any angle:** a screw-down base under the turn and a cover over it. The elbow turns 15° to 135° (quick picks 22.5°, 30°, 45°, 60°, 90°), the tee branches at 30° to 90° (a 45° wye), and the cross can cross at 30° to 90°. The raceway cut length grows on its own for tight angles, so the raceway ends never collide.
  - **Inside and outside corners** (wall to wall, or wall to ceiling): covers that print standing up, open side up, without supports.
  - **Joint cover** to hide a seam, and an **end cap** that's closed or has a cable exit (a notch into the wall, or a hole out the front).
  - **Single-gang device box** for a standard 2-3/4" × 4-1/2" wallplate: 6-32 device screw bosses, raceway entries on any sides (with 45° roofs so they print without supports), the box's volume in in³ and its conductor fill. It warns that a printed box isn't a listed box.
  - **Strap** that holds the raceway to the wall with the lid on.
  - Covers slip over the raceway with the lid on and click under the edge of the lid; the raceway just butts up to them. Each fitting tells you where to cut the raceway. Every part uses the same profile as Cable Management's raceway, so raceway from either one fits, in all five sizes. The 2D drawing shows the cross-section with the cover over it, and the fitting from the front or side.

### Changed
- **No secrets in file names.** Settings whose names say password, passphrase, secret or token are left out of downloaded file names.
- **The view starts at the size of your bed.** With a printer bed set, every part opens framed to the whole bed (all plates for multi-plate layouts), so parts are always seen at the same scale and you can tell their size at a glance. Re-renders keep any zoom you choose; ⤢ Fit or switching categories goes back to the whole bed, and so does changing printer profile.

## [v1.9.0] - 2026-12-14

### Added
- **Printer bed size in the printer profile.** 📏 Calibrate Printer has a new step: pick your printer, or enter a custom width × depth × height. The list has over 30 printers (some entries cover several models) from Bambu Lab, Prusa, Creality, Flashforge, Elegoo, Anycubic, Qidi, Sovol and Voron, with sizes from the makers' spec sheets. A to-scale top view of the bed shows whether the part on screen fits (green) or not (red). The bed is saved with the profile and shown in the profile menu.
- **The bed in the 3D view.** The active profile's bed is drawn under the part, with a faint box for the build height. It turns red, with a warning above the dimensions, when the part is wider, deeper or taller than the bed.
- **Parts are laid out to fit your bed.** When a generator's plate is bigger than your bed (like the desk brace's long row of pieces), the pieces are moved into columns, and onto extra plates if needed (one outline per plate in the view). A piece that's too long is turned 90°, or across the diagonal. Pieces keep their order, so the names in the .3MF still match. Layouts that already fit, and two-color parts, are left as designed.
- **Kits fill your bed.** Arrange & Preview Full Kit on Bed packs rows as wide as your bed and starts another plate when one is full. The spec says how many plates it takes.
- **Fasteners' Print Bed Size** now follows the profile's bed (its shorter side). Generators can use the new `@bed(w|d|h|min)` tag for this (CONTRIBUTING.md).

## [v1.8.1] - 2026-12-12

### Added
- **The version is shown in the page header** (next to the subtitle), linking to the changelog. It reads `app/VERSION`, which ends in `-dev` for code that's newer than the last release. There's also `/api/version`. A check on every pull request and before each release makes sure it matches the changelog.
- **⟳ Check for updates** next to the version: asks GitHub for the newest release and says whether you're up to date, with links to what's new and how to update. It only checks when you click it, and your browser does the asking, so the server needs no internet.
- **README: an Updating section** for the ready-made image and for Git builds.

## [v1.8.0] - 2026-12-12

### Added
- **Fasteners: custom thread sizes, any diameter.** Metric Size and Inch Size now have a Custom Diameter choice, from 1 mm up to 300 mm (try 150 mm). Inch diameters can be typed as decimals or fractions (`7/8`, `1-1/4`, `1.25"`).
  - **Pitch and thread depth scale from the nearest standard size:** ISO coarse for metric, UNC for inch (the scaling tables now run from M1.6 to M64 and from #0-80 to 4"). Print threads scale too. The menu sizes (M3–M24, #4-40 to 3/4"-10) are unchanged.
  - **Optional pitch override,** in mm, or in threads per inch for inch sizes.
  - **Head, nut, washer and tool sizes scale with the diameter,** and Allen keys round to real key sizes (0.5 mm or 1/64"). Big tools grow more slowly, so a 150 mm bolt's wrench isn't a meter long.
  - **Big print threads switch to 45° flanks** (above a 6 mm pitch), so the nut's thread prints without supports at any size. Big parts also get a little extra clearance (they shrink more) and smoother facets.
  - **Links from other generators** that ask for an odd size, such as an M7 axle, now get that size instead of M8.
- **Fasteners: threaded-end rod.** A plain rod at any diameter with a thread on one or both ends, for example a 17.3 mm rod with an M16 end and an acorn nut. Choose Threaded-End Rod Only, or Rod + a Nut on Each Threaded End. A thicker rod steps down to the thread at a shoulder the nut stops against; a thinner one gets a wider (upset) thread end. It prints as a split & fold rod (glue the halves; the nut clamps the threaded end) or flat-sided.
- **Fasteners: upright one-piece bolts.** A new Printing Style stands the bolt on its head (a stud or threaded-end rod on its end) and prints it in one round piece, with no seam and nothing to glue. It's the easy way to print big bolts.
  - **It prints without supports:** the threads get 45° flanks (with a matching nut), a socket head's key hole ends in a 49° point instead of a flat ceiling, and a rod threaded at both ends gets a 45° cone under its lower shoulder.
  - **The spec explains the trade-off:** the layers run across the bolt, so it's weakest when pulled along its length. For small, highly loaded bolts, Split & Fold is still the strongest.
  - **Warnings** for parts that are tall and thin (more than 12× their thickness: use a brim) or taller than 250 mm.
  - **A nut made on its own with this style** gets the same 45° thread, so it fits an upright bolt.
- **Fasteners: "won't fit the bed" warnings.** A new Print Bed Size setting (256 mm by default). The spec warns when a piece only fits corner to corner, when it won't fit at all (and when the flat style would), when the whole plate is too big, and when a part is taller than 250 mm. The 2D drawing shows the same warnings.
- **Fasteners 2D drawing:** custom sizes (with what was scaled from where), a side view of the threaded-end rod with its nuts, and a cross-section of the acorn nut as printed.
- **Thread-fit check** (`tools/check_thread_fit.py`, also run on every pull request): screws each nut onto its bolt in the real OpenSCAD and checks that the threads don't collide and that they engage, at several custom sizes (2 to 150 mm, metric and inch, print and ISO threads, left-hand, acorn nuts, threaded-end rods and upright bolts). A half-pitch-off control proves the check sees collisions.
- **Typing inches into a setting that's in inches** (like the custom inch diameter) now works: the unit menu starts on inches there, and a typed `"` or `in` (or `mm`) overrides the menu in any custom-value box.

### Changed
- **Acorn (cap) nuts work at every size and print without supports.** The blind thread now closes with a 45° cone instead of a flat ceiling, and the dome is always tall enough to leave a solid cap over it. The spec says how deep the thread goes, since the bolt has to stop within it.
- **The optional tool on the plate no longer overlaps big bolts:** it sits below the bolt with room for its full size, and Tool Only places the wrench on the plate.
- **Head Type** only shows for parts that have a head.

### Fixed
- **Fasteners: knurled nuts' grip ribs now start on the bed.** Their undersides used to hang 0.5 mm above it.
- **Fasteners: the printed Allen key lies flat.** Its short arm stood on a corner and dipped below the bed (by about an eighth of the key size), which lifted the whole key off the plate in the slicer. Both arms now lie on a flat.

## [v1.7.5] - 2026-12-12

### Added
- **MIT license** (`LICENSE`), so anyone can use, share and contribute.

### Fixed
- **The generator check** now uses the same library path as the app, so it finds BOSL2 in the Docker image. When a generator fails, it also shows the end of OpenSCAD's output.

## [v1.7.4] - 2026-12-12

### Fixed
- **The generator check on GitHub** was missing a Python package (networkx) and stopped before checking anything.

## [v1.7.3] - 2026-12-12

### Added
- **Ready-made Docker image:** each release now publishes `ghcr.io/socialsparky/hardware-forge` (version tag and `:latest`), with the generators built in, so you can try it with one `docker run`. There are also Unraid and Portainer app templates (`deploy/`).
- **Contributing guide and checks:** `CONTRIBUTING.md` covers writing a generator (settings format, the messages the app reads, 2D drawings, design rules). `tools/check_generators.py` renders generators and fails on errors, empty models or models that aren't closed solids, and reports warnings and overhangs. A GitHub Actions check runs it on every pull request with the pinned OpenSCAD. There are also issue and pull-request templates, and a `CLAUDE.md` for AI-assisted sessions.
- **README:** a demo GIF, quick-start instructions for the ready-made image, and Unraid and Portainer setup.

### Fixed
- The ⤢ Fit button no longer squeezes "Cutaway X-Ray" onto two lines.

## [v1.7.2] - 2026-12-12

### Fixed
- **Restoring a saved part brings back its slider settings again,** in every category. A slider is a range bar plus a number box, and the app reads the number box. Restore only set the bar, so the box kept the old value. On top of that, the restore helper shared its name with a printer-profile function further down the same file, which replaced it. Restore now sets both, and the box gets the exact saved value (the bar rounds to its step, so 57.6 would have become 57.5). Saving also snapshots the settings panel again: it had been looking for the panel under an old name and saved an empty snapshot.
- **Desk Anti-Wobble Wall Brace: the fork's tip no longer prints in mid air.** The tip was rounded and reached past the ends of the walls above and below the wheel, so its edge of the slot-ceiling bridge had nothing under it. The fork now ends square, with those walls running the full length, so every bridge line is anchored at both ends.

### Changed
- **Desk Anti-Wobble Wall Brace: new defaults, proven on a real build:** a seamless 2 mm TPU sleeve over the wheel, 0.6 mm thrust washers (three 0.2 mm layers) and a dab of silicone grease on the pin. Together they make it nearly silent.
- **Desk Anti-Wobble Wall Brace: a new Wheel Surface setting picks what rolls on the wall.**
  - **The soft loop side of hook & loop tape, wrapped around the wheel.**
  - **A thin TPU band:** the rim plus a separate tire, now from 2 mm thick.
  - **Other padding:** felt or rubber tape.
  - **Hard plastic,** marked for concrete or block walls only, since it marks and squeaks on drywall and paint.
  - **A hook & loop strap** (one-wrap / cable-tie style). A strap overlaps its own end, so the wheel pocket leaves room for that double-thick overlap. Wrapped wheels also get a slot 2 mm wider, because the padding bulges past the wheel's edges.
  - **A shim for wheels without padding:** the spec says how short the bare wheel falls and which shim restores the same press against the wall.
  - **Padding Thickness** (1–5 mm, squeezed) replaces the old Pad on the Jaws setting. The clamp is sized so the padded wheel meets the wall, and the shopping list gives the tape width and length. The jaws now bear straight on the desk.
  - The "padded where it touches the desk edge" option is gone, since the desk-edge shims already handle that.
- **Wheel widths now match tape:** 12, 16 (5/8"), 19 (3/4", standard hook & loop, the new default) and 25 mm (1").
- **Slimmer fork:** the plates beside the wheel are now 6 mm (they were at least 8 mm), since the box walls above and below the wheel carry the load. The fork is exactly the wheel slot plus the two plates, because the pin is now printed to match it. With the defaults (19 mm wheel, TPU sleeve, 0.6 mm washers) the fork is 32.8 mm wide, where it used to be 40 mm with 12 mm plates.

### Added
- **Desk Anti-Wobble Wall Brace: seamless TPU sleeve.** A new Wheel Surface choice: a TPU sleeve that stretches over the plain wheel. It's 2% smaller inside so it grips, and its inner lips hook the wheel's edge chamfers. It has no seam to catch the way a wrapped strap's overlap does. It's sized like wrapped padding of the same thickness, so a clamp made for 2 mm of padding takes a 2 mm sleeve, and it's no wider than the wheel. If Wheel Surface is set to wrapped padding (loop tape, strap or other padding) and you pick the TPU-only part, you now get a sleeve of that padding's thickness; it used to fall back to showing the clamp.
- **Desk Anti-Wobble Wall Brace: thrust washer thickness setting** (0.6, 0.8, 1.0 or 1.2 mm; 0.6 is the default). A thinner washer fits a slot that printed a little tight.
- **Desk Anti-Wobble Wall Brace: thrust washers.** With the printed pin, two thin printed washers ride on the pin, one on each side of the wheel. They keep the wheel centered, so its sides can't rub the fork and rumble; only the washers touch it, close to the axle. They print with the wheel and with the pin, and the fork leaves room for them. The 608 bearing option already had spacers on the inner races, so its wheel never touches the fork.
- **Desk Anti-Wobble Wall Brace: the axle pin and its snap clip now print on the plate.** They used to be only a link to Fasteners. The pin is round so the wheel turns freely; flats like the Fasteners pin's could catch it. It prints standing on its tip. The clip groove's bearing wall faces up, and its other wall and the underside of the head are 45° cones. The head seats in a matching 45° countersink in the fork's top plate, and the grip length matches the fork. There's also a new Axle Pin + Snap Clip Only choice in Which Part(s) to Print. With 608 bearings there's no printed pin, because the bearings run on a metal bolt.
- **Fasteners → Axle Pin:** a 35 mm grip length.

## [v1.7.1] - 2026-12-11

### Changed
- **Desk Anti-Wobble Wall Brace: print just the parts you need.** Which Part(s) to Print now has these choices:
  - Everything
  - Clamp + Wedge (or Bolt Pad), following How It Locks On
  - Clamp Only
  - Wedge (or Bolt Pad) Only
  - Shims Only (at least one, even when Desk-Edge Shims is set to none)
  - Wheel Only (a hard wheel, or the rim for a TPU tire)
  - Wheel + TPU Tire
  - TPU Tire Only
- **More shim thicknesses:** 0.5, 1, 1.5, 2, 3 or 4 mm, always shown. The shims are the U-shaped plates whose end tabs hook around the clamp.
- **New Skin Over the Top Axle Hole setting.** This thin layer over the fork's top axle hole lets the wheel slot's ceiling print as one clean bridge. You cut it out with a knife after printing. Choose 0.4 mm (2 layers, the default), 0.2 mm (1 layer) or none (the hole is left open, and its edge may sag a little). The part still prints without supports.
- Reworded option labels.

## [v1.7.0] - 2026-12-11

### Added
- **Desk Anti-Wobble Wall Brace (new category 35, Brackets, Clamps & Mounts).** It clamps on a standing desk's back edge, and a wheel rolls on the wall behind it, so the desk can't rock toward the wall but still goes up and down.
  - **Sized from three measurements:** desk thickness, the gap from the desk edge to the wall (mm or inch) and a preload (0–2 mm) that presses the wheel into the wall. The fork length follows from these. A pad setting adds room for hook & loop, felt or rubber on the jaws and, optionally, on the desk-edge face.
  - **The axle sits on the desk's mid-plane,** so the wall pushes straight into the desk edge. The old designs put it lower, and that lever pried the clamp open.
  - **No adjustable parts. It locks with a tap-in wedge:** a 1:10 taper in a channel in the lower jaw that holds itself and takes up ±1.5 mm. Or use a big printed thumb bolt: M16, 5/8"-11, M20 or 3/4"-10 split & fold bolt with a print-thread nut in a captive pocket, plus a pressure pad.
  - **Jaw depth (20–60 mm)** keeps the lower jaw short of any frame rail under the desktop. Clamp width is either the fork's width or 50, 60 or 75 mm.
  - **Wheel:** 30–75 mm, hard or with a separate TPU tire (the same rim and tire as Wheels & Pulleys). It runs on a chunky printed M16 or M20 axle pin with a snap clip (sized for Fasteners → Axle Pin and linked in the shopping list), or on two 608 bearings on an M8 or 5/16" bolt with printed spacers on the inner races.
  - **Desk-edge shims** (0.5, 1 or 2 mm, up to 4 mm in all) slip in between the desk edge and the clamp to push the wheel harder into the wall. They stand on a ledge, and their end tabs hook around the clamp.
  - **Prints without supports.** The fork is a closed box around the wheel: a plate on each side and walls above and below. The slot ceiling bridges between those walls (45 mm on a 40 mm wheel), and a 0.4 mm skin over the top axle hole keeps that bridge whole. The nut pocket has a 45° peak and the bolt hole is a teardrop.
  - Warnings for a wall gap too small for the wheel (with the smallest gap that works), a fork too close to the wall, bridges over 60 mm, a tire too thick for the wheel, and a long reach.
  - The drawing is a side view cut through the wheel slot, with the desk, wall, wheel, lock and shims to scale. Sliders adjust the wall gap and desk thickness.

## [v1.6.3] - 2026-12-11

### Fixed
- **TPU tires sit flat on the rim.** The rim's channel has 45° ramps up to its side lips, but the tire's inside was square-cornered and wider than the flat part of the channel. Its edges rode up the ramps and curled, and it was very tight to fit. The tire's inside edges are now chamfered at 45° to match the ramps.
- **New Tire Grip setting:** how much smaller the tire is inside than the rim (1%, 2% or 3%). The default drops from 3% to 2%, so it's easier to fit.

## [v1.6.2] - 2026-12-11

### Added
- **Tire wheels show how much tire sits past the rim**: the tire thickness minus the height of the rim's side lips, which is the part that actually touches the ground. It's an orange dimension in the drawing (3.5 mm on the default 50 mm wheel) and is also in the part's spec line.

## [v1.6.1] - 2026-12-11

### Fixed
- **The 3D preview frames the part.** The camera used to stay where it started, so big parts (baseplates, trays, long pulleys) loaded too close and you had to zoom out every time. It now frames the part when you switch categories or load a kit, and again whenever a part stops fitting the view or shrinks to a speck. Small setting changes keep your zoom and angle, and a new **⤢ Fit** button next to Cutaway X-Ray reframes the whole part.
- **The floor grid grows with the part:** 10 mm squares up to 200 mm, then 50 mm squares for anything bigger. It follows the light or dark theme.

## [v1.6.0] - 2026-12-11

### Added
- **Gridfinity (new category 34)**, built to the published spec so it works with Gridfinity parts from anywhere. That means a 42 mm grid, 7 mm height units, and bins 0.5 mm under size with 3.75 mm corners. The foot (0.8 / 1.8 / 2.15 mm), baseplate (0.7 / 1.8 / 2.15 mm) and stacking-lip (0.7 / 1.8 / 1.9 mm, on top of the units) profiles match gridfinity-rebuilt-openscad.
  - **Bins:** 1–8 units each way and 2–12 high, with compartments (up to 8 × 4), a scoop at the front of each one, and a label tab with text, icons or your logo (two-color inlay). Optional stacking lip and 6 × 2 mm magnet pockets.
  - **1/4" hex bit holders:** a solid block with as many bit holes as fit, with an adjustable fit.
  - **Baseplates:** a light open frame, or a solid floor with magnet pockets and optional screw holes. Size them in grid units, or enter a drawer's inside size to get the most grid squares plus a rim that fills the drawer. Big plates split into pieces that fit your bed and butt together.
  - Prints as-is: every face is 45° or steeper. The only bridges are the 0.5 mm gaps between feet and the magnet-pocket ceilings. The drawing shows a top view with compartments or the plate's split lines, plus a wall section with the foot and lip.
  - Boxes & Organizers now points to this category for grid-system bins.
- **Categories are grouped in the menu.** The menu now has seven groups (Fasteners & Shop Hardware, Motion & Mechanisms, Brackets, Clamps & Mounts, Knobs, Handles & Repair Parts, Storage & Organization, Electrical, Cable & Enclosures, and Labels, Gauges & Jigs), alphabetical inside each, with ★ Favorites still on top. Each generator names its group with a `// @group` line, so file names, saved settings codes and library links don't change. Search also matches group names.
- **Pegboard (new category 33)** for 1/4" pegboard (9/32" holes), 1/8" pegboard (3/16" holes) and IKEA SKÅDIS, with no hardware:
  - **Hooks (straight or angled tip) and braced shelf brackets print lying flat**, like classic printed pegboard hooks: no overhangs, and the layers run along the hook. On pegboard, a J-curl at the top goes through the hole and curls up behind the board, and the arm continues past the spine as a stub into the hole below. The pegs are 4 × 4 mm on 1/4" board (about 3/16" steel wire) with a 6 mm curl, and 3 × 2.6 mm with a 3.2 mm curl on 1/8". The size is set by what fits a round hole. Hanging each one on (tip in, feed the curl through, swing down) was checked with a motion search over tilt and position on the actual outline. On SKÅDIS, the tab goes straight into a slot and drops, with its lip hanging down behind the board like IKEA's own hooks.
  - **Tool racks** (round holes, slots, open-front slots or a plain shelf with a lip) and **bins** (with an optional label and icon) print standing up. On pegboard they have diamond-section pegs, with a thinner top peg whose 35° tip can get through the board. On SKÅDIS the item's back has slots like the board. A Z-shaped connector goes in each one, locked by a key pressed in under its bar, so it becomes a permanent hook like on IKEA's containers. The item then hangs straight into the board slots. An optional lock pin (off by default) goes through a window in the back into the next board slot down, so a rack can't be lifted off when you pull a tool out. The connectors, keys and pin print flat.
  - The drawings show each item hanging on the board, cut through the holes.
- **V-Belt Pulleys (new category 32).** Sheaves for 3L, A/4L, B/5L and metric Z, SPZ, SPA, SPB belts, with ISO 4183 groove profiles (34° on small pulleys, 38° on large).
  - **Size by outside diameter** (what a tape measure reads) **or pitch diameter**, inch and metric, with 1–3 grooves.
  - **Prints without supports.** A V-groove's walls are only 17–19° off flat, so the pulley splits at the middle of each groove (where the belt never touches) and every ring prints with its wall facing up. The first ring has a hex sleeve that drives the others, and a hub collar slides on last.
  - **Shafts:** 1/2"–1" and 8–25 mm bores with the standard keyway, and 1–2 set screws (M4–M6 or 1/4-20) through the collar and sleeve with drop-in captive nuts. The set screws also pin the stack, and three through-bolts stiffen it when there's room.
  - **Drive calculator:** motor RPM and the other pulley give the driven speed, belt length and the nearest belt number (4L410 / A39, etc.).
  - Wheels & Pulleys now points to this category for motor V-belts.
- **Cable Management (new category 31).** Nine items, all printing without supports:
  - **Cable straps** (one or two screws) and **push-in clips**, sized to the actual cable: Romex NM-B 14/2 through 10/3 (Southwire's published flat-oval sizes), Cat5e/6/6A, RG6/RG59, USB, 18/3 and 16/3 cords, 12/2 MC, or your own measurement. Flat cable can lie flat or on edge.
  - **Multi-cable clips** (2–8 side by side) and **cable combs** (rows × columns, with slits so cables snap in from the edge) for neat parallel runs into a panel or rack.
  - **Zip-tie mounts** with the screw head flush under crossed tunnels (45° roofs, no bridges). **Low-voltage J-hooks** from 3/4" to 4", with both screws above the lip for a straight driver shot and an estimated Cat6 count.
  - **Under-desk trays** with diamond windows, **surface raceway** with a lid that snaps over ridges on the base, and **snap-on wire markers** with text, icons or your logo (two-color inlay).
  - Straps, clips, J-hooks, trays and markers print standing on their end, so every layer is the same outline. Every screw passed the screwdriver-access check.
  - NM straps warn about NEC 334.30 support spacing and that printed straps aren't listed fittings. The shopping list gives the right screw length (5/8" under desks).
- **Appliance Knobs (new category 30).** Five common replacement-knob shapes, chosen to match the knob you lost:
  - **Grip fin** (washer and dryer dials), **fluted** (round with finger grooves, stove and oven), **chicken-head** (tapered pointer), **skirted grip** (scalloped grip on a wide skirt) and **dome** (a low dome with a raised bar).
  - **The shaft's flat can face any direction.** "Flat angle" (0–359°, clockwise from the pointer) lets the knob point at OFF when the shaft is at OFF. The drawing shows the D-hole turning live as you slide it, along with the side view and the shaft depth.
  - **Shafts:** 1/4" D, 6 mm D, double-D, 1/4" and 6 mm round (with an M3 set screw) or a custom D. Optional crush ribs and a clip slot for spring-clip shafts. Pointer: line, raised, arrow or none. Text and icons on top of the fluted and skirted styles.
  - Every style prints base-down with no supports.
- **The round shaft knob in Knobs & Handles also gets a flat angle**, and its appliance style now points to the new category for more shapes.
- **Icons and logos wherever there's text, with left / right / top / bottom checkboxes** (for example ⚡ HIGH VOLTAGE ⚡): knob tops, enclosure lids, lens caps, card holders and box lids. The text shrinks to make room. "Your Logo" uses an uploaded SVG, and any category with a logo setting now gets a 🖼️ Upload SVG button. (Tags keep their two art slots.)
- **Printed screws are split & fold bolts with a washer.** Cabinet knobs, drawer bar pulls and the G-clamp now default to the split bolt from Fasteners, the strongest printed bolt. The shopping list's 🖨️ Print it opens Fasteners already set to the right size, ISO/UNC thread, knurled thumb head, exact length and one washer. The washer fits snugly and holds the head halves together. The old one-piece screw is still an option.
- **Text on more parts, from a shared text library** (`generators/lib/hf_text.scad`). It uses the per-letter sizing from Tags, multi-line layout and one helper for engraved, raised, inlaid, face-down and engraved-from-the-bed text, including the two-color Base/Text split.
  - **Knobs & Handles:** text on top of cabinet knobs and round shaft knobs ("DRAWER", "VOL"…), inlaid, raised or engraved, in 3 fonts. Cabinet knobs switch to a flat top when there's text, and the shaft knob's pointer becomes a short tick to make room.
  - **Enclosures:** text on the lid's outside face, flush two-color or engraved (the lid prints face-down). The vents move to the lower half to make room.
  - **Camera Mounts:** the lens cap's text can now be flush two-color as well as engraved, and the card holder can have a label on top.
  - Two-color text gets the colored 3D preview and the Base + Text .3MF automatically. Boxes, Tags and Gauges already had text.
- **Hooks & Hangers (new category 29).** Wall hooks, two-arm coat hooks, under-desk headphone hangers, over-the-door hooks (35 or 44.5 mm doors), under-shelf hooks (clip on a shelf edge), closet-rod end flanges (closed + open-top pair, 1"–1-5/16" rods), shelf brackets (open truss, 4"–10" deep) and tool / screwdriver racks.
  - **Printing:** hooks print lying on their side, so every layer is the outline (no supports) and the layers follow the curve of the hook, the strong direction.
  - **Screw holes:** horizontal holes are teardrops, with 45° countersinks on the face you see. Every screw can be reached with a driver; the shelf bracket's middle screw is reached through an access hole in its brace.
  - **Load and mounting:** a load estimate for your material (with a 2× margin) and screws or an adhesive strip.
  - **Drawings:** the 2D drawing traces the same outline that prints.
- **Camera Mounts & Accessories (new category 28).** All eight parts are laid out to print without supports (checked with an overhang test in print orientation):
  - **GoPro 3-prong mount → tripod:** a 1/4"-20 nut is pressed into the base, with one thin printed layer above it that the tripod screw pushes through. The outer finger holds an M5 nut under a 45° peaked roof.
  - **GoPro 2-prong → camera:** a steel 1/4"-20 × 3/8" bolt slides into a side slot, and 5 mm sticks out for the camera.
  - **Cold-shoe foot:** fits a standard 18.6 mm shoe. On top: a 1/4"-20 nut that slides in from the side, or a GoPro 3-prong. A 45° flare above the neck means nothing hangs over air.
  - **Cold-shoe receiver:** prints standing on end. The 1/4"-20 flat-head or 2 × M3 countersunk screws sit flush with the channel floor.
  - **Arca-Swiss quick-release plate:** 38 mm wide with a 45° dovetail and an adjustable or centered camera screw, counterbored from below. It prints camera-face down.
  - **Slip-on lens cap:** sized from the measured barrel, with crush ribs, grip ridges and optional engraved text.
  - **SD / microSD card holder.**
  - **GoPro thumb knob:** for an M5 bolt.
  - Each part has a 2D drawing, its fits follow the printer profile, and the hardware goes on the shopping list.
- **Pivots, Ball Joints & Flexures (new category 27).**
  - **Lockable ball joint:** a ball stud, a threaded socket cup and a clamp nut. The ball tilts about ±29° and turns 360°; screw the nut down and give it about a quarter turn past snug to lock it. The stud end can be a 1/4"-20 screw for cameras, a 1/4"-20 hole or a tapped screw boss. The socket base can be a flat plate with 3 screw holes or a 1/4"-20 tripod hole (both print flat). The nut prints lip-down and the socket bowl-up, so nothing needs supports. I checked the assembly: the threads engage, the nut clears the cup, and tightening clamps the ball.
  - **Split ball for support-free printing,** two ways:
    - **Across the middle:** two hemispheres that print flat side down on a full ball-width footprint. With the **steel 1/4"-20 bolt** end (recommended for cameras), the bolt's head sits across the split and keys the halves together, the shank runs through the whole stem and carries the bending load, and 5 mm sticks out for the camera. The stem length is nudged to the nearest standard bolt length, which goes on the shopping list. Without the bolt, a small printed hex key lines the halves up.
    - **Lengthwise, like the split bolts:** both halves print lying on the cut face, so the layers run along the stem (about twice as strong in bending), with two 1.75 mm filament pins and CA glue.
    - Either way, the socket seat and the clamp nut's lip squeeze the ball halves together.
    - The clamp nut's grip ribs have 45° tapered ends (no mid-air ledges). Tilt is now about ±29°.
  - **Zigzag compression spring:** prints lying on its side, so every layer is the same zigzag outline (no overhangs), and the beams bend along the printed lines.
  - **Flat serpentine spring:** prints flat.
  - Both springs show estimated stiffness (N/mm), travel, force and bending strain for the material you choose (PLA, PETG, ABS/ASA, nylon, TPU, PP), with a warning when the strain is more than the material can take.
  - **Thin-film living hinge,** with a warning for PLA.
  - **Lattice flex panel** (kerf-style slots).
  - **Snap pivot pin:** split, barbed and printed lying on its flat sides, sized from the hole diameter and the thickness it joins.
  - Each type has its own 2D drawing (assembled cross-section, side or top view).
- **Tags: two art slots.** Each slot takes any icon or its own uploaded SVG logo (Logo 1 and Logo 2), placed left, right, on both sides, top center or bottom center. Slot 1 can also be "art only" with no text. Text and auto-width make room for the art, and arrows on the left side point outward. There's an optional fixed art size, a warning when top or bottom art leaves too little room for text, and 🖼️ Logo 1 / Logo 2 upload buttons in the visual that also put the logo in its slot.
- **Tags, Labels & Plates (new category 26).** Keychain and bag tags, label plates (equipment, panels, shelves and doors; tape, 2 countersunk screws or 2 magnet pockets), cable flags that zip-tie onto a wire (slot spacing set by the cable size), and desk signs (plate + leaning stand).
  - **Text styles:** raised, inlaid flush, face-down flush (prints text-first, so the glossy bed side is the front), or engraved. Two lines, five fonts, auto-fit text, and an optional border.
  - **Batch mode:** type `KITCHEN;BATH;GARAGE|20A` to make many different tags at once, plus copies of each.
  - **Icons:** lightning, warning, ground, outlet, power, bulb, arrow, check, home, star and heart.
  - **Your own SVG logo:** upload it with 🖼️ in the visual panel. Logos are stored in `output/logos` by content hash and passed to OpenSCAD by the server.
  - **True two-color .3MF:** each tag is one object with a **Base** part and a **Text** part already on filament 2. This works for single parts, library saves and kits; kits can mix multi-color tags with ordinary parts.
  - The visual shows the plate to scale with your text, icon or logo and border in two preview colors you pick.
- **Colored 3D preview for multi-color parts.** Tags show their Base and Text parts in color in the 3D view, not just in the 2D drawing. The colors you pick in the visual panel update both views at once, and the X-ray cutaway still works. Other parts show in the single model color as before.
- **Multi-color generators.** A generator that echoes `[COLORS] Base,Text` and supports `color_part=<name>` gets that multi-part, multi-filament .3MF automatically.
- **2D visuals for every knob style:** the U-handle (side view with bolts through the panel and finger room), and star knobs, thumbwheels and wing knobs (top view + cross-section with the nut pocket).
- **Knobs & Handles, expanded.** Four new styles, plus inch sizes throughout:
  - **Cabinet / drawer knob** (mushroom shape with a 45° underside, so no supports).
  - **Drawer bar pull** with standard hole spacings from 64 mm to 256 mm (3", 3-3/4", 4", 5"…). It prints front-face-down with the posts up.
  - **Cup / bin pull** that prints standing on its open edge, with no supports, and mounts with two countersunk wood screws.
  - **Shaft knob** for 6 mm and 1/4" D or round shafts (set-screw hole for round). It has an **appliance style** with a skirt, an arrow and a grip fin for washer, dryer and stove knobs, a **custom D-shaft** option (measure the shaft and across the flat), and optional crush ribs that grip without a spring clip.
- **Screws sized to the drawer face.** Cabinet knobs and bar pulls ask for the drawer or door face thickness and work out the screw length. You can choose:
  - A **printed screw** with a tool-free knurled head, cut to the exact length, plus the drill size for the hole.
  - The next standard **store-bought machine screw** length (M3–M5 or #6-32–#10-24). It either cuts its own thread or goes into a brass heat-set insert.

  A new visual shows the cross-section through the drawer face with the screw, the grip length and warnings.
- **Shopping lists.** Generators can list the hardware a part needs (`[BOM] qty|item|kind|note|generator|params`), and the app shows it under the visual:
  - Each item has a 🔎 Find link and a 📋 Copy button.
  - Items you can also print have a **🖨️ Print it** button, which opens the right generator already set up (for example, the matching nut in Fasteners).
  - The kit cart adds up the whole kit's list. The kit ZIP includes `Shopping_List.txt`, and Save to Library saves `<part>_Shopping_List.txt` when there's something to buy.
- **Settings codes (🔗 next to Save Part).** Copy a part or the whole kit cart as a short text code (`HF1.…` / `HFK1.…`) and paste it into any Hardware Forge install, fully offline: email it, text it or keep it in a note. Codes store only the settings you changed. Fit settings that come from the printer profile are left out, so the receiving install applies its own profile.
- **Inch fasteners.** Fasteners has a Metric / Inch (UNC) switch with #4-40 through 3/4"-10. Bolt lengths are in inches. Nuts use standard inch hex sizes, washers are SAE and inch fender, and Standard thread mode fits real UNC nuts and bolts. The 2D bolt visual has inch length sliders.
- **More inch sizes.** Hinge pin bolts now include #6-32, #8-32, #10-24 and 1/4"-20 (with matching nut pockets). Leveling feet now include 1/4"-20, 5/16"-18, 3/8"-16 and 1/2"-13 threads. Knob shopping lists can print inch nuts.
- **Shopping lists in more categories:** wheels (bearings, axle pin, set screw + nut), spacers and shaft collars, brackets, enclosures, fan grills, cable duct, gussets, hinges (wood screws, pin bolt or printable axle pin), feet (screws, magnets, tape, leveling-foot plate screws), extrusion accessories (screws, nuts, inserts, T-nuts) and latches (screws, magnets). A new "Print separately" group shows parts made in another category, with a 🖨️ Print it button.
- **Light theme and model color (🎨 under the buttons).** Dark stays the default. The 2D drawings keep their dark background in either theme. The model color picker changes the 3D preview color (↺ resets it to blue). Both are saved with your other preferences.
- **Slicer choice.** The 🚀 buttons can open **OrcaSlicer** or **Bambu Studio**, or just download the .3MF. The choice is saved on the server. The optional per-part print settings work in both slicers.

### Changed
- **README rewritten:** categories are grouped the way the menu is, the feature list is shorter, troubleshooting covers the slicer buttons, render timeouts and updates, and the release steps moved to `RELEASING.md`.

### Fixed
- **Drawing sliders now change slider settings.** A slider under a drawing moved the main form's slider but not the number box beside it, and the number box is what gets rendered, so the change was dropped.
- **Hooks & Hangers, reworked after a real look.** Every screw on every hanger is now checked with a ray-cast "can a screwdriver reach it" test.
  - **Wall and coat hooks:** the screws sit above the curl and below the fillet (one was hidden behind the hook).
  - **Headphone hanger:** the desk plate runs back from the drop, with the screws there where nothing is below them. The saddle starts at the drop, so the stray tail is gone.
  - **Over-door and under-shelf hooks:** the stray triangle (a fillet with no plate under it) is gone.
  - **Closet-rod brackets:** now proper end flanges that screw to the closet's end walls, sold as a pair: one closed socket and one open-top (with an UP arrow). They print flat.
  - **Shelf bracket:** the top screws into the shelf are reachable (one past the end of the brace, one through an access hole in it), and the brace access holes are long enough for a driver.
  - **Drawings:** updated to match.
- **Fasteners:** "Bolt Only" ignored the washers-per-bolt setting; it now prints the washer, snug on the bolt.
- **Name clashes with BOSL2.** A helper called `arc` shadowed BOSL2's own `arc`, which BOSL2's `stroke()` then called by mistake. This caused library warnings and could distort round ends. It's renamed, along with `nut`, `ring`, `spread` and `snap_pin` in four other generators (their output is unchanged).
- **Ratchet zip clip redesigned (Clamps & Mounts → band clamp, "Tool-Free Spiral Ratchet Band").** The old clip's strap teeth had nothing holding them against the catch, so it couldn't lock.
  - **New shape:** the band winds about 1¼ turns. After one turn the outer layer lies just outside the inner one, and sawtooth teeth on the facing surfaces mesh. It prints flat, already engaged, in one piece.
  - **Locking:** band tension pulls the layers together, so the teeth stay locked under load.
  - **Using it:** squeeze the two tabs to tighten (the ramps let it click tighter); lift the outer tip to release.
- **Drawer bar pull threads were left-handed.** The posts were flipped for printing with a mirror, which turned their thread left-handed, so the printed right-hand screws wouldn't thread in. They now use a 180° rotation. I checked every generator for the same mistake; no others flip a thread.
- The heavy-duty U-handle's legs now end in flat mounting pads, so it sits flat on the panel and the bolt holes go all the way through. Before, the rounded leg ends covered the holes.
- Feet with screw mounting showed the screw as "#3.5 / M3.5"; they now show the proper name ("#6 / M3.5").
- Text in `[SPEC]` lines that contains an inch mark (") is no longer cut off.
- The knurled thumbwheel and wing knob collars now get their chamfers (BOSL2 `cylinder()` ignores them; they now use `cyl()`).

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
