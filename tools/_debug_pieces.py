import subprocess, json, numpy as np, trimesh, re
G = "generators/01_fasteners.scad"
d = {"part": "nut", "size": "M16", "nut_style": "acorn"}
for flags in ([], ["--backend=Manifold"], ["--export-format", "binstl"], ["--backend=Manifold", "--export-format", "binstl"]):
    cmd = ["openscad", *flags, "-o", "/tmp/p.stl", G]
    for k, v in d.items():
        cmd += ["-D", f"{k}={json.dumps(v)}"]
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = r.stderr + r.stdout
    m = trimesh.load("/tmp/p.stl", force="mesh")
    parts = sorted(m.split(only_watertight=False), key=lambda p: -abs(p.volume))
    st = re.findall(r"(Status:.*|backend.*|Manifold.*|CGAL.*)", log)[:4]
    print(f"== flags {flags}: {len(parts)} pieces, vol {m.volume:.1f}, watertight {m.is_watertight}, log {st}")
    for p in parts[1:4]:
        v = p.vertices
        print(f"   vol {p.volume:.5f} faces {len(p.faces)} z {v[:,2].min():.3f}..{v[:,2].max():.3f} x {v[:,0].min():.3f}..{v[:,0].max():.3f}")
print(subprocess.run(["openscad", "--version"], capture_output=True, text=True).stderr)
