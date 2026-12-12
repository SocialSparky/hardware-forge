import subprocess, json, numpy as np, trimesh
G = "generators/01_fasteners.scad"
cases = {}
for sz in ["M3", "M4", "M5", "M6", "M8", "M10", "M12", "M14", "M16", "M20", "M24"]:
    for st in ["acorn", "knurled_acorn"]:
        for tt in ["print", "iso"]:
            cases[f"{sz} {st} {tt}"] = {"part": "nut", "size": sz, "nut_style": st, "thread_type": tt}
for sz in ["#4-40", "#6-32", "#8-32", "#10-24", "1/4-20", "5/16-18", "3/8-16", "7/16-14", "1/2-13", "5/8-11", "3/4-10"]:
    cases[f"{sz} acorn print"] = {"part": "nut", "unit_system": "imperial", "size_imperial": sz, "nut_style": "acorn"}
for cd in [1.6, 2, 2.5, 7, 9, 17.3, 30, 42, 100, 150]:
    cases[f"custom {cd} acorn"] = {"part": "nut", "size": "custom", "custom_diameter": cd, "nut_style": "acorn"}
for name, d in cases.items():
    cmd = ["openscad", "--backend=Manifold", "--export-format", "binstl", "-o", "/tmp/p.stl", G]
    for k, v in d.items():
        cmd += ["-D", f"{k}={json.dumps(v) if isinstance(v, str) else v}"]
    r = subprocess.run(cmd, capture_output=True, text=True)
    m = trimesh.load("/tmp/p.stl", force="mesh")
    parts = sorted(m.split(only_watertight=False), key=lambda p: -abs(p.volume))
    tiny = [p for p in parts if abs(p.volume) < 0.01]
    print(f"== {name}: {len(parts)} pieces ({len(tiny)} tiny), watertight {m.is_watertight}" + ("  <<<" if len(parts) > 1 else ""))
    for p in tiny[:3]:
        v = p.vertices
        print(f"   tiny faces {len(p.faces)} z {v[:,2].min():.3f}..{v[:,2].max():.3f} x {v[:,0].min():.3f}..{v[:,0].max():.3f} y {v[:,1].min():.3f}..{v[:,1].max():.3f}")
