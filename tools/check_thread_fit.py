#!/usr/bin/env python3
"""Check that printed nuts actually thread onto printed bolts (Fasteners, 01_fasteners.scad).

For each case it renders, with the generator's hidden fit_test setting:
  * "interference": the bolt (or threaded-end rod) and its nut screwed on, in step with the thread.
    Their overlap must be empty: the nut turns on without the threads colliding.
  * "offset": the same nut half a pitch out of step. This one MUST collide, which proves the
    test above would see a collision if there were one.
  * "bolt" and "nut": the two parts alone, to measure how deep the threads engage (the bolt's
    thread crests must reach past the nut's thread crests), so the nut doesn't just slide off.

Needs the same OpenSCAD as tools/check_generators.py, and  pip install trimesh numpy

Examples:
  python3 tools/check_thread_fit.py
  python3 tools/check_thread_fit.py --only 17.3
"""
import argparse, json, os, re, subprocess, sys, tempfile, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GEN = ROOT / "generators" / "01_fasteners.scad"

# name -> settings. Several custom diameters, metric and inch, print and ISO/UNC threads, both hands,
# hex and acorn nuts, threaded-end rods (the nut on the rod's thread), and upright bolts (45° thread).
CASES = {
    "custom 2 mm, print thread":                {"size": "custom", "custom_diameter": 2, "threaded_length": 12},
    "custom 7 mm, print thread":                {"size": "custom", "custom_diameter": 7},
    "custom 9 mm, left-hand, socket head":      {"size": "custom", "custom_diameter": 9, "thread_hand": "left", "head_type": "socket"},
    "custom 30 mm, ISO-scaled thread":          {"size": "custom", "custom_diameter": 30, "thread_type": "iso", "threaded_length": 40},
    "custom 64 mm, print (45° flanks)":         {"size": "custom", "custom_diameter": 64, "threaded_length": 100},
    "custom 64 mm, acorn nut":                  {"size": "custom", "custom_diameter": 64, "threaded_length": 100, "nut_style": "acorn"},
    "custom 150 mm, print (45° flanks)":        {"size": "custom", "custom_diameter": 150, "threaded_length": 160, "head_type": "none"},
    "inch custom 7/8\", UNC-scaled":            {"unit_system": "imperial", "size_imperial": "custom", "custom_diameter_in": 0.875, "thread_type": "iso", "inch_length": 2},
    "inch custom 1-1/4\", print, acorn":        {"unit_system": "imperial", "size_imperial": "custom", "custom_diameter_in": 1.25, "inch_length": 3, "nut_style": "acorn"},
    "custom 12 mm, pitch override 3 mm":        {"size": "custom", "custom_diameter": 12, "custom_pitch": 3},
    "rod Ø17.3 + M16 end + acorn nut":          {"part": "rod_set", "size": "M16", "rod_diameter": 17.3, "rod_length": 120, "nut_style": "acorn"},
    "rod Ø10, both ends, custom 12 mm thread":  {"part": "rod", "rod_ends": "both", "rod_diameter": 10, "size": "custom", "custom_diameter": 12, "rod_length": 80},
    "upright M8 (45° flanks)":                  {"size": "M8", "bolt_style": "upright"},
    "upright inch 1/4-20, socket head":         {"unit_system": "imperial", "bolt_style": "upright", "head_type": "socket"},
    "upright custom 40 mm, knurled acorn":      {"size": "custom", "custom_diameter": 40, "threaded_length": 60, "bolt_style": "upright", "nut_style": "knurled_acorn"},
    "upright rod Ø20, M16 both ends":           {"part": "rod_set", "size": "M16", "rod_diameter": 20, "rod_ends": "both", "bolt_style": "upright"},
    "M8 menu size (reference)":                 {"size": "M8"},
}


def scad_flags(openscad):
    try:
        p = subprocess.run([openscad, "--help"], capture_output=True, text=True, timeout=30)
        h = (p.stdout or "") + (p.stderr or "")
    except Exception:
        return []
    return ["--backend=Manifold"] if "--backend" in h else []


def render(openscad, flags, defines, out, timeout):
    cmd = [openscad, *flags, "-o", str(out), str(GEN)]
    for k, v in defines.items():
        cmd += ["-D", f"{k}={json.dumps(v) if isinstance(v, str) else str(v).lower() if isinstance(v, bool) else v}"]
    env = dict(os.environ)
    env["OPENSCADPATH"] = os.pathsep.join(filter(None, [env.get("OPENSCADPATH"), "/usr/share/openscad/libraries",
                                                        "/usr/share/openscad-nightly/libraries"]))
    out.unlink(missing_ok=True)
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, env=env)
    log = r.stderr + r.stdout
    err = re.search(r"^ERROR:.*$", log, re.M)
    err = err.group(0) if err else None
    # an empty result (no overlap) is the good outcome for "interference": OpenSCAD then exports nothing
    if err and re.search(r"empty|no top.?level|nothing to export", err, re.I):
        err = None
    return log, err


def load(path):
    import trimesh
    if not path.exists() or path.stat().st_size < 100:
        return None
    m = trimesh.load(path, force="mesh")
    return None if m.is_empty else m


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--openscad", default=os.environ.get("OPENSCAD", "openscad"))
    ap.add_argument("--only", help="run only cases whose name contains this")
    ap.add_argument("--timeout", type=int, default=1800)
    args = ap.parse_args()
    import numpy as np

    flags = scad_flags(args.openscad)
    tmp = Path(tempfile.mkdtemp(prefix="hf-fit-"))
    failures = 0
    print(f"{'case':44} {'result':7} {'overlap':>9} {'offset':>9} {'engage':>7} {'depth':>6} {'time':>5}")
    for name, settings in CASES.items():
        if args.only and args.only not in name:
            continue
        t = time.time()
        res, problems = {}, []
        for mode in ("interference", "offset", "bolt", "nut"):
            out = tmp / f"{mode}.stl"
            log, err = render(args.openscad, flags, {**settings, "fit_test": mode}, out, args.timeout)
            if err:
                problems.append(f"{mode}: {err[:150]}")
            res[mode] = load(out)
            if mode == "interference":
                fit = dict(re.findall(r"(\w+)=([-0-9.e]+)", (re.search(r"\[FIT\][^\"]*", log) or [""])[0]))
        fit = {k: float(v) for k, v in fit.items()}
        overlap = res["interference"].volume if res["interference"] is not None else 0.0
        off = res["offset"].volume if res["offset"] is not None else 0.0
        engage = float("nan")
        if res["bolt"] is not None and res["nut"] is not None and fit:
            # radial reach of the bolt's thread crests vs the nut's, measured on the meshes,
            # in the middle of the nut (away from its entry chamfers and an acorn's closed end)
            z0, h = fit["nut_z"], fit["nut_h"]
            lo, hi = z0 + 0.25 * h, z0 + 0.75 * h
            bv = res["bolt"].vertices
            bsel = bv[(bv[:, 2] > lo) & (bv[:, 2] < hi)]
            nv = res["nut"].vertices
            nr = np.hypot(nv[:, 0], nv[:, 1])
            nsel = nr[(nv[:, 2] > lo) & (nv[:, 2] < hi)]
            if len(bsel) and len(nsel):
                engage = float(np.hypot(bsel[:, 0], bsel[:, 1]).max() - nsel.min())
        depth = fit.get("depth", float("nan"))
        nut_vol = res["nut"].volume if res["nut"] is not None else 1.0
        if overlap > 1e-4 * nut_vol + 0.01:
            problems.append(f"the nut collides with the thread ({overlap:.3f} mm³)")
        if off < 0.01:
            problems.append("the half-pitch control didn't collide, so the test can't see collisions")
        if not (engage > 0.2 * depth):
            problems.append(f"threads engage only {engage:.2f} mm (thread depth {depth:.2f} mm)")
        ok = not problems
        failures += not ok
        print(f"{name[:44]:44} {'ok' if ok else 'FAIL':7} {overlap:9.3f} {off:9.1f} {engage:7.2f} {depth:6.2f} {time.time() - t:4.0f}s")
        for p in problems:
            print(f"    {p}")
    print(f"\n{failures} failure(s)")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
