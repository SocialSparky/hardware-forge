import subprocess, json, numpy as np, trimesh
G = "generators/01_fasteners.scad"
cases = {
  "M16 acorn": {"part": "nut", "size": "M16", "nut_style": "acorn"},
  "M8 acorn": {"part": "nut", "size": "M8", "nut_style": "acorn"},
  "M3 acorn": {"part": "nut", "size": "M3", "nut_style": "acorn"},
  "1/4-20 knurled acorn": {"part": "nut", "unit_system": "imperial", "nut_style": "knurled_acorn"},
  "M24 iso acorn": {"part": "nut", "size": "M24", "nut_style": "acorn", "thread_type": "iso"},
  "custom 64 acorn": {"part": "nut", "size": "custom", "custom_diameter": 64, "nut_style": "acorn"},
  "M16 hex nut": {"part": "nut", "size": "M16"},
  "M10 knurled nut": {"part": "nut", "size": "M10", "nut_style": "knurled"},
  "rod_set": {"part": "rod_set", "size": "M16", "rod_diameter": 17.3, "nut_style": "acorn"},
  "rod both split": {"part": "rod", "rod_ends": "both", "size": "custom", "custom_diameter": 12, "rod_diameter": 14},
}
for name, d in cases.items():
    cmd = ["openscad", "--backend=Manifold", "--export-format", "binstl", "-o", "/tmp/p.stl", G]
    for k, v in d.items():
        cmd += ["-D", f"{k}={json.dumps(v) if isinstance(v, str) else v}"]
    r = subprocess.run(cmd, capture_output=True, text=True)
    m = trimesh.load("/tmp/p.stl", force="mesh")
    parts = sorted(m.split(only_watertight=False), key=lambda p: -abs(p.volume))
    tiny = [p for p in parts if abs(p.volume) < 0.01]
    print(f"== {name}: {len(parts)} pieces ({len(tiny)} tiny), watertight {m.is_watertight}")
    for p in tiny[:3]:
        v = p.vertices
        print(f"   tiny faces {len(p.faces)} z {v[:,2].min():.3f}..{v[:,2].max():.3f} x {v[:,0].min():.3f}..{v[:,0].max():.3f} y {v[:,1].min():.3f}..{v[:,1].max():.3f}")
