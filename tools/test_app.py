#!/usr/bin/env python3
"""Quick tests of the app's backend (app/main.py): saving, kits, presets and printer profiles.

A small stand-in replaces OpenSCAD and draws plain boxes, so this takes seconds and needs only the app's
own packages (fastapi, pydantic).

  python3 tools/test_app.py
"""
import json, os, stat, sys, tempfile, unittest, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TMP = tempfile.TemporaryDirectory(prefix="hf-test-")
T = Path(TMP.name)
(T / "gen").mkdir()
(T / "gen" / "01_box.scad").write_text(
    "/* [1. Size] */\n// A\na = 1;\n// B\nb = 1;\n// C\nc = 1;\n// D\nd = 1;\n// Width\nw = 10;\n// Copies\nn = 1;\n// Bolt\nbolt = false;\n// Crash\ncrash = false;\n")
(T / "gen" / "02_bolt.scad").write_text("/* [1. Fit] */\n// Width\nw = 5;\n// Clearance @fit(free,2,signed)\ngap = 0;\n// Bed @bed(min)\nbed = 256;\n")
FAKE = T / "openscad"
FAKE.write_text(f"#!{sys.executable}\n" + r'''
import os, struct, sys
a = sys.argv[1:]
if "--help" in a: sys.exit()
v = dict(x.split("=", 1) for k, x in zip(a, a[1:]) if k == "-D")
with open(os.environ["HF_TEST_LOG"], "a") as f: f.write(os.path.basename(a[-1]) + " " + repr(sorted(v.items())) + "\n")
if v.get("crash") == "true": os.kill(os.getpid(), 9)
w, n = float(v.get("w", 10)), int(v.get("n", 1))
if v.get("bolt") == "true": print('ECHO: "[BOM] 1|Bolt|print||02_bolt.scad|w=7"', file=sys.stderr)
tris = []
for i in range(n):
    x = i * (w + 6)
    p = [(x + w * (k & 1), w * (k >> 1 & 1), 5 * (k >> 2)) for k in range(8)]
    for q in ((0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)):
        tris += [(p[q[0]], p[q[1]], p[q[2]]), (p[q[0]], p[q[2]], p[q[3]])]
with open(a[a.index("-o") + 1], "wb") as f:
    f.write(b" " * 80 + struct.pack("<I", len(tris)))
    for t in tris: f.write(struct.pack("<12fH", 0, 0, 0, *t[0], *t[1], *t[2], 0))
''')
FAKE.chmod(FAKE.stat().st_mode | stat.S_IXUSR)
os.environ.update(HF_APP_DIR=str(ROOT / "app"), HF_GENERATORS_DIR=str(T / "gen"), HF_OUTPUT_DIR=str(T / "out"),
                  HF_LIBRARY_DIR=str(T / "lib"), HF_TEST_LOG=str(T / "log"))
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "app"))
import main as m
m.SCAD_BIN, m.SCAD_EXTRA_FLAGS = str(FAKE), []
from fastapi import HTTPException


def req(**params):
    return m.RenderRequest(generator="01_box.scad", params=params)


def width(stl):
    return round(m.get_bounds_and_normalize(m.read_stl_triangles(stl))[1], 2)


def calls():
    return (T / "log").read_text().splitlines()


class AppTests(unittest.TestCase):
    def setUp(self):
        for f in (m.PRESETS_FILE, m.PROFILES_FILE):
            for p in f.parent.glob(f.stem + ".*"):
                p.unlink()
        (T / "log").write_text("")

    def test_save_renders_when_preview_is_of_something_else(self):
        m.render_model(req(w=10))
        m.save_to_library(m.RenderRequest(generator="01_box.scad", params={"w": 20}, custom_name="twenty"))
        self.assertEqual(width(T / "lib" / "Box" / "twenty.stl"), 20)

    def test_save_reuses_matching_preview(self):
        m.render_model(req(w=11))
        m.save_to_library(req(w=11))
        self.assertEqual(len(calls()), 1)

    def test_killed_openscad_is_an_error_not_superseded(self):
        with self.assertRaises(HTTPException) as e:
            m.render_model(req(crash=True))
        self.assertEqual(e.exception.status_code, 500)
        self.assertIn("memory", e.exception.detail)

    def test_damaged_presets_are_recovered(self):
        m.write_store(m.PRESETS_FILE, {"one": {"name": "one"}})
        m.write_store(m.PRESETS_FILE, {"one": {"name": "one"}, "two": {"name": "two"}})
        m.PRESETS_FILE.write_text('{"one": {')
        self.assertEqual(list(m._read_presets_disk()), ["one"])
        self.assertEqual(len(list(m.OUTPUT_DIR.glob("presets.damaged-*.json"))), 1)
        self.assertEqual(list(json.loads(m.PRESETS_FILE.read_text())), ["one"])

    def test_damaged_file_without_backup_is_kept(self):
        m.PROFILES_FILE.write_text("{bad")
        self.assertEqual(m._read_profiles()["profiles"], {})
        self.assertEqual(next(m.OUTPUT_DIR.glob("printer_profiles.damaged-*.json")).read_text(), "{bad")

    def test_kit_parts_never_overlap(self):
        placed, write = [], m.write_multi_object_3mf
        m.write_multi_object_3mf = lambda p, objs: (placed.extend(objs), write(p, objs))
        try:
            r = m.render_kit(m.KitRequest(bed={"w": 256, "d": 256, "h": 256}, items=[
                m.KitItem(generator="01_box.scad", params={"w": 150, "n": 3}),
                m.KitItem(generator="01_box.scad", params={"w": 190}, qty=2),
                m.KitItem(generator="01_box.scad", params={"w": 30}, qty=5)]))
        finally:
            m.write_multi_object_3mf = write
        boxes = []
        for o in placed:
            xs = [v[0] + o["tx"] for _, t in o["tris"] for v in t]
            ys = [v[1] + o["ty"] for _, t in o["tris"] for v in t]
            boxes.append((min(xs), max(xs), min(ys), max(ys)))
            step = 256 + m.PLATE_GAP
            self.assertEqual(int(min(xs) // step), int((max(xs) - 0.01) // step), "a piece straddles two plates")
        self.assertEqual(len(boxes), 10)
        self.assertEqual(r["plates"], max(int(b[0] // (256 + m.PLATE_GAP)) for b in boxes) + 1)
        for i, a in enumerate(boxes):
            for b in boxes[:i]:
                self.assertFalse(a[0] < b[1] - .01 and b[0] < a[1] - .01 and a[2] < b[3] - .01 and b[2] < a[3] - .01, (a, b))

    def test_zip_keeps_parts_with_the_same_name(self):
        m.render_kit(m.KitRequest(items=[m.KitItem(generator="01_box.scad", params={"w": w}, label=l) for w, l in ((10, "x"), (20, "X"))]))
        with zipfile.ZipFile(m.KIT_ZIP_PATH) as z:
            self.assertEqual(z.namelist()[-2:], ["x.stl", "X_2.stl"])

    def test_print_settings_follow_nozzle_and_material(self):
        rec = lambda prof: (m.write_store(m.PROFILES_FILE, {"active": "P", "profiles": {"P": {"snug": 0.1, "free": 0.2, **prof}}}),
                            m.recommended_settings("44_pipe_connectors.scad", "Tee"))[1]
        plain = rec({})
        self.assertNotIn("layer_height", plain)                     # not set: nothing printer-specific
        self.assertNotIn("brim_type", plain)
        self.assertEqual(rec({"nozzle": 0.4, "material": "PLA"}), {**plain, "layer_height": "0.2"})
        for nozzle, height, walls in ((0.2, "0.1", "10"), (0.25, "0.125", "8"), (0.6, "0.3", "4"), (0.8, "0.4", "3"), (1.0, "0.5", "2")):
            got = rec({"nozzle": nozzle})
            self.assertEqual((got["layer_height"], got["wall_loops"]), (height, walls))
        self.assertEqual(rec({"material": "ABS"})["brim_type"], "outer_only")
        self.assertNotIn("brim_type", m.recommended_settings("03_wheels_pulleys.scad", "Wheel_Tire_TPU"))   # soft parts don't warp
        self.assertEqual(m.recommended_settings("", "x"), {})

    def test_printed_hardware_follows_profile(self):
        kit = m.KitRequest(items=[m.KitItem(generator="01_box.scad", params={"bolt": True})])
        for free, want in ((0.25, 0.1), (0.3, 0.2)):
            m.write_store(m.PROFILES_FILE, {"active": "P", "profiles": {"P": {"snug": 0.1, "free": free, "bed_w": 220, "bed_d": 200, "bed_h": 250}}})
            m.render_model(req(bolt=True))
            hw = [c for c in calls() if c.startswith("02_bolt")]
            self.assertIn(f"('gap', '{want}')", hw[-1])
            self.assertIn("('bed', '200')", hw[-1])
            self.assertIn("('w', '7')", hw[-1])
            n = len(calls())
            saved = m.save_kit_to_library(kit)          # a new profile means a new kit, not the last one
            self.assertGreater(len(calls()), n)
            self.assertIn("_2pcs", saved["path"])       # the box and its bolt
            n = len(calls())
            self.assertIn("_2pcs", m.save_kit_to_library(kit)["path"])
            self.assertEqual(len(calls()), n)           # unchanged: reused

    def test_generator_settings_are_wired_up(self):
        """Menus, defaults and @show_if conditions of the real generators."""
        for g in sorted((Path(__file__).resolve().parent.parent / "generators").glob("*.scad")):
            params = {p["name"]: p for p in m.parse_scad_parameters(g)}
            for p in params.values():
                where = f"{g.name}: {p['name']}"
                opts = p.get("options") or []
                values = [str(o["value"]) for o in opts]
                self.assertEqual(len(values), len(set(values)), where + " lists a value twice")
                if p["type"] == "number":
                    for v in values:
                        self.assertRegex(v, r"^-?[\d.]+$", where + " has a menu entry that isn't a number")
                    if opts:
                        self.assertIn(float(p["default"]), [float(v) for v in values], where + ": the default isn't in the menu")
                for dep, allowed in (p["show_if"] or {}).items():
                    self.assertIn(dep, params, where + " depends on a setting that doesn't exist")
                    if params[dep]["type"] == "string" and params[dep].get("options"):
                        known = [str(o["value"]) for o in params[dep]["options"]]
                        for a in allowed:
                            self.assertIn(a.lstrip("!"), known, where + f" depends on a {dep} that isn't in its menu")

    def test_comma_inside_a_menu_label(self):
        f = Path(tempfile.mkdtemp()) / "x.scad"
        f.write_text('// Profile [a:20 mm, 6 mm slot, b:40 mm (big, wide)]\np = "a";\n// Size [M3, M4]\ns = "M3";\n')
        p, s = m.parse_scad_parameters(f)
        self.assertEqual([(o["value"], o["label"]) for o in p["options"]], [("a", "20 mm, 6 mm slot"), ("b", "40 mm (big, wide)")])
        self.assertEqual([o["value"] for o in s["options"]], ["M3", "M4"])


if __name__ == "__main__":
    unittest.main()
