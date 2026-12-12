#!/usr/bin/env python3
"""Render Hardware Forge generators and check the results.

For each generator (default settings, plus any extra cases in tools/check_cases.json) it:
  * renders with OpenSCAD and fails on an OpenSCAD ERROR, a timeout, or an empty model
  * fails if the model isn't watertight (a closed solid), since slicers can choke on those
  * reports the piece count, the [SPEC] WARNING lines, and (with --overhangs) the area of faces
    steeper than 45° that aren't on the build plate, so you can spot parts that need supports

Needs: OpenSCAD (the same nightly as the Dockerfile), BOSL2 on OpenSCAD's library path, and
  pip install trimesh numpy scipy networkx

Examples:
  python3 tools/check_generators.py                       # every generator, default settings
  python3 tools/check_generators.py --only 34_gridfinity  # one generator (+ its extra cases)
  python3 tools/check_generators.py --overhangs
  python3 tools/check_generators.py --openscad ./squashfs-root/AppRun
"""
import argparse, json, math, os, re, subprocess, sys, tempfile, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GEN_DIR = ROOT / "generators"
CASES = Path(__file__).resolve().parent / "check_cases.json"


def render(openscad, scad, defines, out, timeout):
    cmd = [openscad, "-o", str(out), "--export-format", "binstl", str(scad)]
    for k, v in defines.items():
        cmd += ["-D", f"{k}={json.dumps(v) if isinstance(v, str) else str(v).lower() if isinstance(v, bool) else v}"]
    t = time.time()
    # same library search path as the app (app/main.py), so BOSL2 is found in the Docker image
    env = dict(os.environ)
    env["OPENSCADPATH"] = os.pathsep.join(filter(None, [env.get("OPENSCADPATH"), "/usr/share/openscad/libraries",
                                                        "/usr/share/openscad-nightly/libraries", os.path.expanduser("~/.local/share/OpenSCAD/libraries")]))
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, env=env)
    except subprocess.TimeoutExpired:
        return None, f"timed out after {timeout} s", time.time() - t
    return r, None, time.time() - t


def overhang_area(mesh, limit_deg=45.0, bed_tol=0.3):
    """Area (mm²) of downward faces steeper than limit_deg from vertical, ignoring faces on the bed."""
    import numpy as np
    n = mesh.face_normals
    down = n[:, 2] < -math.sin(math.radians(90 - limit_deg)) - 1e-6
    zmin = mesh.bounds[0][2]
    off_bed = mesh.triangles[:, :, 2].min(axis=1) > zmin + bed_tol
    return float(mesh.area_faces[down & off_bed].sum())


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--openscad", default=os.environ.get("OPENSCAD", "openscad"))
    ap.add_argument("--only", help="check only generators whose file name contains this")
    ap.add_argument("--overhangs", action="store_true", help="report overhang area (doesn't fail)")
    ap.add_argument("--timeout", type=int, default=900)
    args = ap.parse_args()

    import trimesh
    cases = json.loads(CASES.read_text()) if CASES.exists() else {}
    gens = sorted(p for p in GEN_DIR.glob("*.scad"))
    if args.only:
        gens = [g for g in gens if args.only in g.name]
    if not gens:
        print("No generators matched."); return 1

    failures = 0
    tmp = Path(tempfile.mkdtemp(prefix="hf-check-"))
    print(f"{'generator / case':58} {'result':10} {'pieces':>6} {'time':>6}" + ("  overhang" if args.overhangs else ""))
    for g in gens:
        for label, defines in [("defaults", {})] + list(cases.get(g.stem, {}).items()):
            name = f"{g.stem} [{label}]"
            out = tmp / "part.stl"
            out.unlink(missing_ok=True)
            r, err, dt = render(args.openscad, g, defines, out, args.timeout)
            log = (r.stderr + r.stdout) if r else ""
            if err is None and (r.returncode != 0 or re.search(r"^ERROR:", log, re.M)):
                m = re.search(r"^ERROR:.*$", log, re.M)
                err = m.group(0)[:160] if m else f"OpenSCAD exited with {r.returncode}"
            mesh = None
            if err is None:
                if not out.exists() or out.stat().st_size < 100:
                    err = "empty model"
                else:
                    mesh = trimesh.load(out, force="mesh")
                    if mesh.is_empty:
                        err = "empty model"
                    else:
                        # OpenSCAD's manifold engine reports whether the solid is valid; trust that when it's
                        # there (STL rounding can make a valid solid look open to trimesh), otherwise check the STL.
                        m = re.search(r"Status:\s*(\w+)", log)
                        if m and m.group(1) != "NoError":
                            err = f"OpenSCAD reports an invalid solid ({m.group(1)})"
                        elif not m and not mesh.is_watertight:
                            err = "not watertight"
            pieces = len(mesh.split(only_watertight=False)) if mesh is not None and not mesh.is_empty else 0
            extra = f"  {overhang_area(mesh):8.1f} mm²" if args.overhangs and mesh is not None and not mesh.is_empty else ""
            print(f"{name[:58]:58} {'FAIL' if err else 'ok':10} {pieces:6d} {dt:5.0f}s{extra}" + (f"\n    {err}" if err else ""))
            if err and log:   # show the end of OpenSCAD's output, so the cause is visible in CI logs
                for line in [l for l in log.strip().splitlines() if l.strip()][-6:]:
                    print(f"    | {line[:200]}")
            for w in re.findall(r'\[SPEC\] WARNING:(.*?)"?\s*$', log, re.M):
                print(f"    note: {w.replace(chr(92) + chr(34), chr(34)).strip()[:150]}")
            failures += bool(err)
    print(f"\n{failures} failure(s)")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
