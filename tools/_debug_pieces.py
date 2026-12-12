import subprocess, json, numpy as np, trimesh
G = "generators/01_fasteners.scad"
cases = {}
for cd in [1.6, 2, 3.3, 7, 9, 13, 17.3, 27, 42, 80, 150]:
    c = {"size": "custom", "custom_diameter": cd, "threaded_length": max(10, round(cd * 1.2))}
    cases[f"{cd} split hex bolt+nut+washer"] = {**c, "part": "both"}
    cases[f"{cd} flat socket bolt + key"] = {**c, "part": "bolt", "bolt_style": "flat", "head_type": "socket", "include_tool": True}
    cases[f"{cd} split knurled, shank"] = {**c, "part": "bolt", "head_type": "knurled", "unthreaded_length": 10}
    cases[f"{cd} split stud"] = {**c, "part": "bolt", "head_type": "none"}
    cases[f"{cd} rod split one, thicker"] = {"size": "custom", "custom_diameter": cd, "part": "rod_set", "rod_diameter": round(cd * 1.1, 2), "rod_length": max(30, round(cd * 4))}
    cases[f"{cd} rod split both, thinner"] = {"size": "custom", "custom_diameter": cd, "part": "rod", "rod_ends": "both", "rod_diameter": round(cd * 0.7, 2), "rod_length": max(30, round(cd * 5))}
    cases[f"{cd} rod flat both, same"] = {"size": "custom", "custom_diameter": cd, "part": "rod", "rod_ends": "both", "bolt_style": "flat", "rod_length": max(30, round(cd * 5))}
for name, d in cases.items():
    cmd = ["openscad", "-D", "bed_size=2000", "--backend=Manifold", "--export-format", "binstl", "-o", "/tmp/p.stl", G]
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
