import subprocess, sys, json, numpy as np, trimesh
G = "generators/01_fasteners.scad"
cases = {
  "M16 acorn": {"part": "nut", "size": "M16", "nut_style": "acorn"},
  "M16 hex nut": {"part": "nut", "size": "M16"},
  "M8 acorn": {"part": "nut", "size": "M8", "nut_style": "acorn"},
  "M8 hex nut": {"part": "nut", "size": "M8"},
  "M24 hex nut": {"part": "nut", "size": "M24"},
  "M16 acorn no chamfer": {"part": "nut", "size": "M16", "nut_style": "acorn", "chamfer_nut": False},
}
for name, d in cases.items():
    cmd = ["openscad", "--backend=Manifold", "-o", "/tmp/p.stl", G]
    for k, v in d.items():
        cmd += ["-D", f"{k}={json.dumps(v) if isinstance(v, str) else str(v).lower()}"]
    r = subprocess.run(cmd, capture_output=True, text=True)
    m = trimesh.load("/tmp/p.stl", force="mesh")
    parts = m.split(only_watertight=False)
    parts = sorted(parts, key=lambda p: -abs(p.volume))
    print(f"== {name}: {len(parts)} pieces, total vol {m.volume:.1f}")
    for p in parts[:6]:
        v = p.vertices; r_ = np.hypot(v[:, 0], v[:, 1])
        print(f"   vol {p.volume:10.4f} faces {len(p.faces):6d} z {v[:,2].min():7.3f}..{v[:,2].max():7.3f} r {r_.min():7.3f}..{r_.max():7.3f}")
