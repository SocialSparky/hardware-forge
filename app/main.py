import os
import re
import json
import math
import time
import struct
import shutil
import zipfile
import tempfile
import threading
import subprocess
import urllib.request
import urllib.error
from pathlib import Path
from typing import Dict, Any, List
from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import FileResponse, HTMLResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel

# ---------------------------------------------------------------------------
# Paths & settings (override any of these with environment variables)
# ---------------------------------------------------------------------------
APP_DIR = Path(os.environ.get("HF_APP_DIR", "/app"))
GENERATORS_DIR = Path(os.environ.get("HF_GENERATORS_DIR", "/generators"))
OUTPUT_DIR = Path(os.environ.get("HF_OUTPUT_DIR", "/output"))
LIBRARY_DIR = Path(os.environ.get("HF_LIBRARY_DIR", "/library/Hardware_Forge"))
# Host-side path of LIBRARY_DIR, only used for the "Saved to ..." messages in the UI
LIBRARY_DISPLAY_PATH = os.environ.get("HF_LIBRARY_DISPLAY_PATH", str(LIBRARY_DIR))
RENDER_TIMEOUT = int(os.environ.get("HF_RENDER_TIMEOUT", "300"))  # seconds per OpenSCAD run

# Presets live in /output (a mounted volume) so they survive image rebuilds and app-code updates
PRESETS_FILE = OUTPUT_DIR / "presets.json"
LEGACY_PRESET_FILES = [APP_DIR / "presets" / "presets.json", OUTPUT_DIR / "saved_presets.json"]

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

app = FastAPI(title="Hardware Forge")
app.mount("/static", StaticFiles(directory=str(APP_DIR / "static")), name="static")

SCAD_ENV = os.environ.copy()
SCAD_ENV["OPENSCADPATH"] = "/usr/share/openscad/libraries:/usr/share/openscad-nightly/libraries:/root/.local/share/OpenSCAD/libraries"
SCAD_BIN = "openscad-nightly" if shutil.which("openscad-nightly") else "openscad"


def _detect_scad_flags() -> List[str]:
    """Checked once at startup. OpenSCAD prints --help to stderr, so look at both streams."""
    try:
        p = subprocess.run([SCAD_BIN, "--help"], capture_output=True, text=True, env=SCAD_ENV, timeout=20)
        help_out = (p.stdout or "") + (p.stderr or "")
    except Exception as e:
        print(f"Could not query {SCAD_BIN} --help: {e}")
        return []
    flags = []
    if "--backend" in help_out:
        flags.append("--backend=Manifold")
    if "--export-format" in help_out:
        flags.append("--export-format=binstl")
    print(f"OpenSCAD binary: {SCAD_BIN}  extra flags: {flags or 'none'}")
    return flags


SCAD_EXTRA_FLAGS = _detect_scad_flags()

PARAM_NAME_RE = re.compile(r'^[A-Za-z_][A-Za-z0-9_]*$')
GENERATOR_NAME_RE = re.compile(r'^[A-Za-z0-9_\-]+\.scad$')

class RenderRequest(BaseModel):
    generator: str
    params: Dict[str, Any]
    custom_name: str = ""

class KitItem(BaseModel):
    generator: str
    params: Dict[str, Any]
    qty: int = 1
    label: str = ""

class KitRequest(BaseModel):
    items: List[KitItem]
    spacing: float = 4.0
    kit_name: str = "Hardware_Kit"

class MoonrakerRequest(BaseModel):
    printer_ip: str = os.environ.get("HF_PRINTER_IP", "")
    mode: str = "single" # "single" or "kit"
    filename: str = "Hardware_Forge_Part.stl"


def parse_scad_parameters(filepath: Path):
    params = []
    current_group = "Parameters"
    pending_comments = []

    group_re = re.compile(r'^\s*/\*\s*\[(.*?)\]\s*\*/')
    comment_re = re.compile(r'^\s*//\s*(.*)$')
    var_re = re.compile(r'^\s*([a-zA-Z0-9_]+)\s*=\s*([^;]+);\s*(?://\s*(.*))?$')

    with open(filepath, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            stripped = line.strip()
            if not stripped:
                continue

            g_match = group_re.match(line)
            if g_match:
                grp = g_match.group(1).strip()
                current_group = "Hidden" if grp.lower() in ["hidden", "global"] else grp
                pending_comments = []
                continue

            if current_group == "Hidden":
                continue

            c_match = comment_re.match(line)
            if c_match:
                pending_comments.append(c_match.group(1).strip())
                continue

            v_match = var_re.match(line)
            if v_match:
                name, raw_val, inline_comment = v_match.groups()
                if name.startswith("$"):
                    pending_comments = []
                    continue

                raw_val = raw_val.strip()
                full_comment = " ".join(pending_comments + ([inline_comment.strip()] if inline_comment else [])).strip()
                pending_comments = []

                if raw_val.startswith('"') and raw_val.endswith('"'):
                    val_type = "string"
                    default = raw_val.strip('"')
                elif raw_val.lower() in ["true", "false"]:
                    val_type = "bool"
                    default = raw_val.lower() == "true"
                else:
                    try:
                        default = float(raw_val) if "." in raw_val else int(raw_val)
                        val_type = "number"
                    except ValueError:
                        continue

                show_if = None
                show_match = re.search(r'@show_if\((.*?)\)', full_comment)
                if show_match:
                    show_if = {}
                    for cond in show_match.group(1).split(","):
                        if "=" in cond:
                            k, v = cond.split("=", 1)
                            show_if[k.strip()] = [x.strip() for x in v.split("|")]
                    full_comment = re.sub(r'@show_if\(.*?\)', '', full_comment).strip()

                bracket_match = re.search(r'\[(.*?)\]', full_comment)
                desc = re.sub(r'\[.*?\]', '', full_comment).strip(" -:")
                label = desc if desc else name.replace("_", " ").title()

                control = {
                    "name": name,
                    "label": label,
                    "group": current_group,
                    "type": val_type,
                    "default": default,
                    "ui": "input",
                    "show_if": show_if
                }

                if val_type == "bool":
                    control["ui"] = "select"
                    control["options"] = [
                        {"value": "true", "label": "Yes (Enabled)"},
                        {"value": "false", "label": "No (Disabled)"}
                    ]
                elif bracket_match:
                    inner = bracket_match.group(1).strip()
                    if "," in inner:
                        control["ui"] = "select"
                        options = []
                        for item in inner.split(","):
                            item = item.strip().strip('"').strip("'")
                            if ":" in item:
                                val_part, lbl_part = item.split(":", 1)
                                v_clean = val_part.strip().strip('"').strip("'")
                                if val_type == "number":
                                    try:
                                        v_clean = float(v_clean) if "." in v_clean else int(v_clean)
                                    except ValueError:
                                        pass
                                options.append({"value": v_clean, "label": lbl_part.strip()})
                            else:
                                v_clean = item
                                if val_type == "number":
                                    try:
                                        v_clean = float(v_clean) if "." in v_clean else int(v_clean)
                                    except ValueError:
                                        pass
                                options.append({"value": v_clean, "label": str(v_clean)})
                        control["options"] = options
                    elif ":" in inner and val_type == "number":
                        parts = [float(p) if "." in p else int(p) for p in inner.split(":")]
                        control["ui"] = "slider"
                        if len(parts) == 2:
                            control["min"], control["max"] = parts[0], parts[1]
                            control["step"] = 1 if isinstance(default, int) else 0.1
                        elif len(parts) == 3:
                            control["min"], control["step"], control["max"] = parts[0], parts[1], parts[2]

                params.append(control)
            else:
                pending_comments = []
    return params

def resolve_generator(generator_name: str) -> Path:
    """Only allow plain *.scad file names that live directly in GENERATORS_DIR."""
    if not GENERATOR_NAME_RE.match(generator_name or ""):
        raise HTTPException(status_code=400, detail=f"Invalid generator name: {generator_name!r}")
    scad_path = GENERATORS_DIR / generator_name
    if not scad_path.is_file():
        raise HTTPException(status_code=404, detail=f"Generator {generator_name} not found")
    return scad_path


def scad_string_literal(value: str) -> str:
    # Escape backslashes first, then quotes, so text like  C:\  or  6" ruler  can't break the -D expression
    return '"' + str(value).replace("\\", "\\\\").replace('"', '\\"') + '"'


def build_openscad_cmd(scad_path: Path, params: Dict[str, Any], out_stl: Path) -> List[str]:
    cmd = [SCAD_BIN, "-o", str(out_stl), *SCAD_EXTRA_FLAGS]
    for k, v in params.items():
        if not PARAM_NAME_RE.match(str(k)):
            raise HTTPException(status_code=400, detail=f"Invalid parameter name: {k!r}")
        if isinstance(v, bool):
            cmd.extend(["-D", f"{k}={'true' if v else 'false'}"])
        elif isinstance(v, (int, float)):
            if isinstance(v, float) and not math.isfinite(v):
                raise HTTPException(status_code=400, detail=f"Parameter {k} must be a finite number")
            cmd.extend(["-D", f"{k}={v}"])
        elif isinstance(v, str):
            cmd.extend(["-D", f"{k}={scad_string_literal(v)}"])
        else:
            raise HTTPException(status_code=400, detail=f"Parameter {k} has unsupported type {type(v).__name__}")
    cmd.append(str(scad_path))
    return cmd


# Tracks the in-flight single-part preview render so a newer request can cancel an older, slower one
_render_lock = threading.Lock()
_render_seq = 0
_committed_seq = 0
_active_render_proc = None


class RenderSuperseded(Exception):
    pass


def run_openscad_to_file(generator_name: str, params: Dict[str, Any], out_stl: Path, track_as_preview: bool = False):
    """Renders to a private temp file, then moves it into place, so concurrent renders never share a file."""
    global _active_render_proc, _render_seq, _committed_seq
    scad_path = resolve_generator(generator_name)
    cmd_tmp = out_stl.with_name(f".tmp_{os.getpid()}_{threading.get_ident()}_{time.time_ns()}.stl")
    cmd = build_openscad_cmd(scad_path, params, cmd_tmp)

    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, env=SCAD_ENV)
    my_seq = 0
    if track_as_preview:
        with _render_lock:
            _render_seq += 1
            my_seq = _render_seq
            older = _active_render_proc
            _active_render_proc = proc
        if older is not None and older.poll() is None:
            older.kill()  # the user has moved on; stop burning CPU on the old preview
    try:
        try:
            stdout, stderr = proc.communicate(timeout=RENDER_TIMEOUT)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.communicate()
            raise HTTPException(status_code=504, detail=f"OpenSCAD render timed out after {RENDER_TIMEOUT}s. Try smaller or simpler settings.")
        if track_as_preview and proc.returncode < 0:
            raise RenderSuperseded()
        if proc.returncode != 0 or not cmd_tmp.exists():
            raise HTTPException(status_code=500, detail=f"OpenSCAD Error:\n{stderr}")
        if track_as_preview:
            with _render_lock:
                if my_seq < _committed_seq:
                    raise RenderSuperseded()  # a newer preview already landed; don't overwrite it
                os.replace(cmd_tmp, out_stl)
                _committed_seq = my_seq
        else:
            os.replace(cmd_tmp, out_stl)
        return subprocess.CompletedProcess(cmd, proc.returncode, stdout, stderr)
    finally:
        if track_as_preview:
            with _render_lock:
                if _active_render_proc is proc:
                    _active_render_proc = None
        if cmd_tmp.exists():
            cmd_tmp.unlink()


def read_stl_triangles(stl_path: Path):
    data = stl_path.read_bytes()
    triangles = []
    if len(data) >= 84:
        tri_count = struct.unpack("<I", data[80:84])[0]
        if 84 + (tri_count * 50) == len(data):
            offset = 84
            for _ in range(tri_count):
                vals = struct.unpack("<12fH", data[offset:offset+50])
                n = vals[0:3]
                v1, v2, v3 = vals[3:6], vals[6:9], vals[9:12]
                triangles.append((n, [list(v1), list(v2), list(v3)]))
                offset += 50
            return triangles

    text = data.decode("utf-8", errors="ignore")
    curr_n = (0.0, 0.0, 0.0)
    curr_v = []
    for line in text.splitlines():
        parts = line.strip().split()
        if not parts:
            continue
        if parts[0] == "facet" and len(parts) >= 5:
            curr_n = (float(parts[2]), float(parts[3]), float(parts[4]))
            curr_v = []
        elif parts[0] == "vertex" and len(parts) >= 4:
            curr_v.append([float(parts[1]), float(parts[2]), float(parts[3])])
            if len(curr_v) == 3:
                triangles.append((curr_n, curr_v))
    return triangles

def get_bounds_and_normalize(triangles):
    if not triangles:
        return [], 0, 0, 0
    min_x = min_y = min_z = float("inf")
    max_x = max_y = max_z = float("-inf")
    for _, verts in triangles:
        for vx, vy, vz in verts:
            if vx < min_x: min_x = vx
            if vx > max_x: max_x = vx
            if vy < min_y: min_y = vy
            if vy > max_y: max_y = vy
            if vz < min_z: min_z = vz
            if vz > max_z: max_z = vz

    cx = (min_x + max_x) / 2.0
    cy = (min_y + max_y) / 2.0
    norm_tris = []
    for n, verts in triangles:
        new_v = [[vx - cx, vy - cy, vz - min_z] for vx, vy, vz in verts]
        norm_tris.append((n, new_v))

    return norm_tris, (max_x - min_x), (max_y - min_y), (max_z - min_z)

def write_binary_stl(out_path: Path, triangles):
    with open(out_path, "wb") as f:
        header = b"Hardware Forge Combined Kit STL".ljust(80, b"\x00")
        f.write(header)
        f.write(struct.pack("<I", len(triangles)))
        for n, verts in triangles:
            v1, v2, v3 = verts
            f.write(struct.pack("<12fH",
                n[0], n[1], n[2],
                v1[0], v1[1], v1[2],
                v2[0], v2[1], v2[2],
                v3[0], v3[1], v3[2],
                0
            ))

# Native Multi-Object .3MF Archive Generator (Each Kit Part Remains Separate & Selectable in OrcaSlicer!)
def write_multi_object_3mf(out_3mf_path: Path, placed_objects):
    content_types = """<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>"""
    rels = """<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>"""

    resources_xml = []
    build_xml = []

    for obj_id, obj in enumerate(placed_objects, start=1):
        v_map = {}
        v_list = []
        t_list = []
        for _, verts in obj["tris"]:
            idxs = []
            for vx, vy, vz in verts:
                key = (round(vx, 4), round(vy, 4), round(vz, 4))
                if key not in v_map:
                    v_map[key] = len(v_list)
                    v_list.append(key)
                idxs.append(v_map[key])
            t_list.append(idxs)

        v_str = "\n".join(f'          <vertex x="{x}" y="{y}" z="{z}"/>' for x, y, z in v_list)
        t_str = "\n".join(f'          <triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in t_list)
        safe_name = re.sub(r'[^a-zA-Z0-9_\-]', '_', obj["name"])
        resources_xml.append(f"""    <object id="{obj_id}" name="{safe_name}" type="model">
      <mesh>
        <vertices>
{v_str}
        </vertices>
        <triangles>
{t_str}
        </triangles>
      </mesh>
    </object>""")
        build_xml.append(f'    <item objectid="{obj_id}" transform="1 0 0 0 1 0 0 0 1 {obj["tx"]:.3f} {obj["ty"]:.3f} 0"/>')

    model_xml = f"""<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
{chr(10).join(resources_xml)}
  </resources>
  <build>
{chr(10).join(build_xml)}
  </build>
</model>"""

    with zipfile.ZipFile(out_3mf_path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("[Content_Types].xml", content_types)
        zf.writestr("_rels/.rels", rels)
        zf.writestr("3D/3dmodel.model", model_xml)

_kit_lock = threading.Lock()
_last_kit_signature = None
KIT_STL_PATH = OUTPUT_DIR / "kit_preview.stl"
KIT_3MF_PATH = OUTPUT_DIR / "kit_multi_object.3mf"
KIT_ZIP_PATH = OUTPUT_DIR / "kit_bundle.zip"


def kit_signature(items: List[KitItem], spacing: float) -> str:
    return json.dumps({"items": [i.model_dump() if hasattr(i, "model_dump") else i.dict() for i in items],
                       "spacing": spacing}, sort_keys=True)


def pack_kit_meshes(items: List[KitItem], spacing: float):
    global _last_kit_signature
    # One kit build at a time, with every intermediate file in a private temp folder
    with _kit_lock, tempfile.TemporaryDirectory(dir=OUTPUT_DIR, prefix=".kit_") as tmp:
        tmp_dir = Path(tmp)
        instances = []
        individual_files = []

        for idx, item in enumerate(items):
            tmp_stl = tmp_dir / f"kit_item_{idx}.stl"
            run_openscad_to_file(item.generator, item.params, tmp_stl)
            raw_tris = read_stl_triangles(tmp_stl)
            norm_tris, sx, sy, sz = get_bounds_and_normalize(raw_tris)

            clean_fname = build_filename(item.generator, item.params, item.label)
            individual_files.append((clean_fname, tmp_stl, max(1, item.qty)))

            for q_i in range(max(1, item.qty)):
                instances.append({
                    "name": f"{Path(clean_fname).stem}_{q_i+1}",
                    "tris": norm_tris,
                    "w": sx,
                    "d": sy,
                    "h": sz
                })

        instances.sort(key=lambda x: max(x["w"], x["d"]), reverse=True)
        total_area = sum((inst["w"] + spacing) * (inst["d"] + spacing) for inst in instances)
        target_row_width = max(
            max((inst["w"] for inst in instances), default=40.0),
            math.sqrt(total_area) * 1.15
        )

        placed_tris = []
        placed_objects_3mf = []
        curr_x = 0.0
        curr_y = 0.0
        row_depth = 0.0

        for inst in instances:
            w, d = inst["w"], inst["d"]
            if curr_x > 0 and (curr_x + w) > target_row_width:
                curr_x = 0.0
                curr_y += row_depth + spacing
                row_depth = 0.0

            px = curr_x + (w / 2.0)
            py = curr_y + (d / 2.0)

            for n, verts in inst["tris"]:
                shifted = [[vx + px, vy + py, vz] for vx, vy, vz in verts]
                placed_tris.append((n, shifted))

            placed_objects_3mf.append({
                "name": inst["name"],
                "tris": inst["tris"],
                "tx": px,
                "ty": py
            })

            curr_x += w + spacing
            if d > row_depth:
                row_depth = d

        final_tris, plate_x, plate_y, plate_z = get_bounds_and_normalize(placed_tris)
        tmp_kit_stl = tmp_dir / "kit_preview.stl"
        write_binary_stl(tmp_kit_stl, final_tris)

        tmp_kit_3mf = tmp_dir / "kit_multi_object.3mf"
        write_multi_object_3mf(tmp_kit_3mf, placed_objects_3mf)

        tmp_zip = tmp_dir / "kit_bundle.zip"
        with zipfile.ZipFile(tmp_zip, "w", zipfile.ZIP_DEFLATED) as zf:
            zf.write(tmp_kit_3mf, arcname="00_Multi_Object_Build_Plate_Kit.3mf")
            zf.write(tmp_kit_stl, arcname="00_Combined_Build_Plate_Kit.stl")
            for fname, fpath, qty in individual_files:
                stem = Path(fname).stem
                arc = f"{stem}_x{qty}.stl" if qty > 1 else fname
                zf.write(fpath, arcname=arc)

        os.replace(tmp_kit_stl, KIT_STL_PATH)
        os.replace(tmp_kit_3mf, KIT_3MF_PATH)
        os.replace(tmp_zip, KIT_ZIP_PATH)
        _last_kit_signature = kit_signature(items, spacing)

    return KIT_STL_PATH, KIT_3MF_PATH, KIT_ZIP_PATH, len(instances), (plate_x, plate_y, plate_z)

@app.get("/", response_class=HTMLResponse)
def index():
    with open(APP_DIR / "templates" / "index.html", "r", encoding="utf-8") as f:
        return f.read()

@app.get("/favicon.ico", include_in_schema=False)
def favicon():
    # Browsers ask for /favicon.ico on their own, even without a <link> tag
    return FileResponse(APP_DIR / "static" / "favicon.ico", media_type="image/x-icon")

@app.get("/api/generators")
def list_generators():
    if not GENERATORS_DIR.exists():
        return []
    files = sorted(GENERATORS_DIR.glob("*.scad"))
    result = []
    for f in files:
        try:
            clean_title = re.sub(r'^\d+_', '', f.stem).replace("_", " ").title()
            result.append({
                "filename": f.name,
                "title": clean_title,
                "parameters": parse_scad_parameters(f)
            })
        except Exception as e:
            print(f"Error parsing {f.name}: {e}")
    return result

def build_filename(gen_name: str, params: Dict[str, Any], custom_name: str = "") -> str:
    if custom_name.strip():
        safe = re.sub(r'[^a-zA-Z0-9_\-\.]', '_', custom_name.strip())
        return safe if safe.endswith(".stl") else f"{safe}.stl"
    base = re.sub(r'^\d+_', '', Path(gen_name).stem)
    summary_parts = [base]
    for k, v in list(params.items())[:4]:
        clean_v = str(v).replace("/", "-").replace(" ", "")
        summary_parts.append(f"{clean_v}")
    safe_summary = re.sub(r'[^a-zA-Z0-9_\-\.]', '_', "_".join(summary_parts))
    return f"{safe_summary}.stl"

@app.post("/api/render")
def render_model(req: RenderRequest):
    out_stl = OUTPUT_DIR / "preview.stl"
    try:
        proc = run_openscad_to_file(req.generator, req.params, out_stl, track_as_preview=True)
    except RenderSuperseded:
        # 409 tells the browser a newer render replaced this one; it ignores the response
        raise HTTPException(status_code=409, detail="Superseded by a newer render")

    specs = []
    for line in (proc.stderr + "\n" + proc.stdout).splitlines():
        m = re.search(r'ECHO:\s*"\[SPEC\]\s*(.*?)"', line)
        if m:
            specs.append(m.group(1))

    suggested_name = build_filename(req.generator, req.params, req.custom_name)
    return {
        "status": "ok",
        "preview_url": f"/api/preview.stl?t={os.path.getmtime(out_stl)}",
        "suggested_filename": suggested_name,
        "specs": "  |  ".join(specs),
        "logs": proc.stderr
    }

@app.get("/api/preview.stl")
def get_preview_stl(download_name: str = ""):
    out_stl = OUTPUT_DIR / "preview.stl"
    if not out_stl.exists():
        raise HTTPException(status_code=404, detail="No model rendered yet")
    if download_name:
        return FileResponse(out_stl, media_type="application/octet-stream", filename=download_name)
    return FileResponse(out_stl, media_type="application/octet-stream")

@app.post("/api/save_to_library")
def save_to_library(req: RenderRequest):
    out_stl = OUTPUT_DIR / "preview.stl"
    if not out_stl.exists():
        raise HTTPException(status_code=400, detail="Render a model first before saving.")

    filename = build_filename(req.generator, req.params, req.custom_name)
    try:
        category = re.sub(r'^\d+_', '', Path(req.generator).stem).replace("_", " ").title()
        target_dir = LIBRARY_DIR / category
        target_dir.mkdir(parents=True, exist_ok=True)
        dest = target_dir / filename
        shutil.copy2(out_stl, dest)
        return {"status": "saved", "path": f"{LIBRARY_DISPLAY_PATH}/{category}/{filename}"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/api/render_kit")
def render_kit(req: KitRequest):
    if not req.items:
        raise HTTPException(status_code=400, detail="Kit cart is empty")
    kit_stl, _, _, total_parts, dims = pack_kit_meshes(req.items, req.spacing)
    safe_name = re.sub(r'[^a-zA-Z0-9_\-]', '_', req.kit_name.strip() or "Hardware_Kit") + ".stl"
    return {
        "status": "ok",
        "preview_url": f"/api/kit_preview.stl?t={os.path.getmtime(kit_stl)}",
        "suggested_filename": safe_name,
        "total_parts": total_parts,
        "specs": f"Combined Build Plate Kit: {total_parts} Total Parts ({len(req.items)} Unique Types)  |  Footprint: {dims[0]:.1f} × {dims[1]:.1f} × {dims[2]:.1f} mm"
    }

@app.get("/api/kit_preview.stl")
def get_kit_preview_stl(download_name: str = ""):
    kit_stl = OUTPUT_DIR / "kit_preview.stl"
    if not kit_stl.exists():
        raise HTTPException(status_code=404, detail="No kit rendered yet")
    if download_name:
        return FileResponse(kit_stl, media_type="application/octet-stream", filename=download_name)
    return FileResponse(kit_stl, media_type="application/octet-stream")

@app.get("/api/kit_multi_object.3mf")
def get_kit_3mf(download_name: str = "Hardware_Kit.3mf"):
    kit_3mf = OUTPUT_DIR / "kit_multi_object.3mf"
    if not kit_3mf.exists():
        raise HTTPException(status_code=404, detail="Render the kit first")
    return FileResponse(kit_3mf, media_type="application/vnd.ms-package.3dmanufacturing-3dmodel+xml", filename=download_name)

@app.get("/api/kit_bundle.zip")
def get_kit_zip(download_name: str = "Hardware_Kit_Pack.zip"):
    zip_path = OUTPUT_DIR / "kit_bundle.zip"
    if not zip_path.exists():
        raise HTTPException(status_code=404, detail="Render the kit first")
    return FileResponse(zip_path, media_type="application/zip", filename=download_name)

@app.post("/api/save_kit_to_library")
def save_kit_to_library(req: KitRequest):
    if not req.items:
        raise HTTPException(status_code=400, detail="Kit cart is empty")
    # Reuse the last kit render when the cart hasn't changed, instead of rendering every part again
    with _kit_lock:
        reuse = (_last_kit_signature == kit_signature(req.items, req.spacing)
                 and KIT_STL_PATH.exists() and KIT_3MF_PATH.exists() and KIT_ZIP_PATH.exists())
    if reuse:
        kit_stl, kit_3mf, zip_path = KIT_STL_PATH, KIT_3MF_PATH, KIT_ZIP_PATH
        total_parts = sum(max(1, i.qty) for i in req.items)
    else:
        kit_stl, kit_3mf, zip_path, total_parts, _ = pack_kit_meshes(req.items, req.spacing)
    base_name = re.sub(r'[^a-zA-Z0-9_\-]', '_', req.kit_name.strip() or "Hardware_Kit")
    try:
        target_dir = LIBRARY_DIR / "Kits"
        target_dir.mkdir(parents=True, exist_ok=True)
        stl_dest = target_dir / f"{base_name}_{total_parts}pcs.stl"
        threemf_dest = target_dir / f"{base_name}_{total_parts}pcs.3mf"
        zip_dest = target_dir / f"{base_name}_{total_parts}pcs_Pack.zip"
        shutil.copy2(kit_stl, stl_dest)
        shutil.copy2(kit_3mf, threemf_dest)
        shutil.copy2(zip_path, zip_dest)
        return {
            "status": "saved",
            "path": f"{LIBRARY_DISPLAY_PATH}/Kits/{threemf_dest.name} (+ .STL & .ZIP)"
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# Not currently wired to any button in the UI. Kept for future use.
@app.post("/api/send_to_moonraker")
def send_to_moonraker(req: MoonrakerRequest):
    src_file = (OUTPUT_DIR / "kit_multi_object.3mf") if req.mode == "kit" else (OUTPUT_DIR / "preview.stl")
    if not src_file.exists():
        raise HTTPException(status_code=400, detail="Render the model or kit first before sending.")

    boundary = "----HardwareForgeBoundary7MA4YWxkTrZu0gW"
    file_bytes = src_file.read_bytes()
    fname = re.sub(r'[^a-zA-Z0-9_\-\.]', '_', req.filename)

    body = (
        f"--{boundary}\r\n"
        f'Content-Disposition: form-data; name="root"\r\n\r\ngcodes\r\n'
        f"--{boundary}\r\n"
        f'Content-Disposition: form-data; name="file"; filename="{fname}"\r\n'
        f"Content-Type: application/octet-stream\r\n\r\n"
    ).encode("utf-8") + file_bytes + f"\r\n--{boundary}--\r\n".encode("utf-8")

    url = f"http://{req.printer_ip.strip()}/server/files/upload"
    http_req = urllib.request.Request(url, data=body, method="POST")
    http_req.add_header("Content-Type", f"multipart/form-data; boundary={boundary}")
    try:
        with urllib.request.urlopen(http_req, timeout=8) as resp:
            return {"status": "uploaded", "printer": req.printer_ip, "filename": fname}
    except urllib.error.HTTPError as he:
        err_body = he.read().decode("utf-8", errors="ignore")
        raise HTTPException(
            status_code=502,
            detail=f"Printer rejected {fname} (HTTP {he.code}). Note: Klipper/Moonraker only accepts sliced .gcode files, not raw .stl/.3mf meshes! Slice in OrcaSlicer first. ({err_body[:120]})"
        )
    except Exception as e:
        raise HTTPException(status_code=502, detail=f"Connection to {req.printer_ip} failed: {e}")


@app.get("/api/export/single/{filename}")
def export_single_clean(filename: str):
    out_stl = OUTPUT_DIR / "preview.stl"
    if not out_stl.exists():
        raise HTTPException(status_code=404, detail="No model rendered yet")
    safe_name = re.sub(r'[^a-zA-Z0-9_\-\.]', '_', filename)
    return FileResponse(
        out_stl,
        media_type="application/octet-stream",
        filename=safe_name,
        headers={"Content-Disposition": f'attachment; filename="{safe_name}"'}
    )

@app.get("/api/export/kit/{filename}")
def export_kit_clean(filename: str):
    safe_name = re.sub(r'[^a-zA-Z0-9_\-\.]', '_', filename)
    if safe_name.lower().endswith(".3mf"):
        target = OUTPUT_DIR / "kit_multi_object.3mf"
    elif safe_name.lower().endswith(".zip"):
        target = OUTPUT_DIR / "kit_bundle.zip"
    else:
        target = OUTPUT_DIR / "kit_preview.stl"
    if not target.exists():
        raise HTTPException(status_code=404, detail="Render kit first")
    return FileResponse(
        target,
        media_type="application/octet-stream",
        filename=safe_name,
        headers={"Content-Disposition": f'attachment; filename="{safe_name}"'}
    )


def parse_binary_or_ascii_stl(stl_path):
    """Returns (vertices_list, triangles_list) from an OpenSCAD STL file."""
    v_map = {}
    verts = []
    tris = []
    for _, tri in read_stl_triangles(Path(stl_path)):
        ids = []
        for pt in tri:
            key = (round(pt[0], 4), round(pt[1], 4), round(pt[2], 4))
            if key not in v_map:
                v_map[key] = len(verts)
                verts.append(key)
            ids.append(v_map[key])
        tris.append(tuple(ids))
    return verts, tris


MULTICOLOR_NAME_RE = re.compile(r'^hardware_forge_multicolor_\d+\.3mf$')

# Not currently wired to any button in the UI. Kept for future use.
@app.post("/api/export_multicolor_3mf")
def export_multicolor_3mf(req: dict):
    """Compiles 1_Box_Body, 2_Lid_Frame, and 3_Lid_Text into a single grouped 3-Object .3MF file for OrcaSlicer!"""
    gen_name = req.get("generator", "06_boxes_organizers.scad")
    params = dict(req.get("params", {}))
    colors = req.get("colors", {"box": "#1e293b", "frame": "#f59e0b", "text": "#38bdf8"})

    resolve_generator(gen_name)
    ts = int(time.time() * 1000)
    r_main = params.get("render_part", "both")
    if r_main in ("inlay_text_only", "inlay_frame_only"):
        r_main = "both"
    parts_to_build = [
        ("1_Box_And_Lid_Body", r_main, colors.get("box", "#1e293b"), 1),
    ]
    if params.get("lid_label_mode") == "multicolor_inlay" and params.get("render_part") != "base":
        if params.get("lid_frame_style", "rounded_box") != "none":
            parts_to_build.append(("2_Lid_Border_Frame", "inlay_frame_only", colors.get("frame", "#f59e0b"), 2))
        if str(params.get("lid_text_line1", "")).strip() or str(params.get("lid_text_line2", "")).strip():
            parts_to_build.append(("3_Lid_Wording_Text", "inlay_text_only", colors.get("text", "#38bdf8"), 3))

    mesh_objects = []
    for idx, (obj_label, r_mode, hex_col, extruder) in enumerate(parts_to_build, start=1):
        sub_p = dict(params)
        sub_p["render_part"] = r_mode
        if idx == 1 and sub_p.get("lid_label_mode") == "multicolor_inlay":
            sub_p["lid_label_mode"] = "debossed"
        stl_tmp = OUTPUT_DIR / f"tmp_{ts}_{idx}.stl"
        try:
            try:
                run_openscad_to_file(gen_name, sub_p, stl_tmp)
            except HTTPException as e:
                if "object is empty" in str(e.detail):
                    continue  # this part has no geometry for these settings; leave it out
                raise
            v_list, t_list = parse_binary_or_ascii_stl(stl_tmp)
        finally:
            if stl_tmp.exists():
                stl_tmp.unlink()
        if v_list and t_list:
            mesh_objects.append((idx, obj_label, hex_col, extruder, v_list, t_list))

    if not mesh_objects:
        raise HTTPException(status_code=500, detail="No geometry was produced for the multicolor export")

    # Only keep the newest multicolor export so these don't pile up in /output
    for old in OUTPUT_DIR.glob("hardware_forge_multicolor_*.3mf"):
        old.unlink(missing_ok=True)
    out_3mf_name = f"hardware_forge_multicolor_{ts}.3mf"
    out_3mf_path = OUTPUT_DIR / out_3mf_name

    # Build 3MF XML model with a single Assembly Object containing the pre-aligned sub-objects
    model_xml = ['<?xml version="1.0" encoding="UTF-8"?>']
    model_xml.append('<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" xmlns:BambuStudio="http://schemas.bambulab.com/package/2021">')
    model_xml.append('  <resources>')

    comp_refs = []
    for oid, olabel, hcol, extruder, v_list, t_list in mesh_objects:
        model_xml.append(f'    <object id="{oid}" name="{olabel}" type="model">')
        model_xml.append('      <mesh>')
        model_xml.append('        <vertices>')
        for vx, vy, vz in v_list:
            model_xml.append(f'          <vertex x="{vx}" y="{vy}" z="{vz}" />')
        model_xml.append('        </vertices>')
        model_xml.append('        <triangles>')
        for v1, v2, v3 in t_list:
            model_xml.append(f'          <triangle v1="{v1}" v2="{v2}" v3="{v3}" />')
        model_xml.append('        </triangles>')
        model_xml.append('      </mesh>')
        model_xml.append('    </object>')
        comp_refs.append((oid, olabel, extruder))

    model_xml.append('    <object id="99" name="Hardware_Forge_MultiColor_Box" type="model">')
    model_xml.append('      <components>')
    for oid, _, _ in comp_refs:
        model_xml.append(f'        <component objectid="{oid}" transform="1 0 0 0 1 0 0 0 1 0 0 0" />')
    model_xml.append('      </components>')
    model_xml.append('    </object>')
    model_xml.append('  </resources>')
    model_xml.append('  <build>')
    model_xml.append('    <item objectid="99" />')
    model_xml.append('  </build>')
    model_xml.append('</model>')

    rels_xml = """<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel" />
</Relationships>"""

    ctypes_xml = """<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml" />
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml" />
</Types>"""

    # Bambu/OrcaSlicer model_settings.config: body -> filament 1, frame -> 2, text -> 3
    settings_xml = ['<?xml version="1.0" encoding="UTF-8"?>', '<config>', '  <object id="99">', '    <metadata key="name" value="Hardware_Forge_MultiColor_Box"/>']
    for oid, olabel, extruder in comp_refs:
        settings_xml.append(f'    <part id="{oid}" subtype="normal_part">')
        settings_xml.append(f'      <metadata key="name" value="{olabel}"/>')
        settings_xml.append(f'      <metadata key="extruder" value="{extruder}"/>')
        settings_xml.append('    </part>')
    settings_xml.append('  </object>')
    settings_xml.append('</config>')

    with zipfile.ZipFile(out_3mf_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("[Content_Types].xml", ctypes_xml)
        zf.writestr("_rels/.rels", rels_xml)
        zf.writestr("3D/3dmodel.model", "\n".join(model_xml))
        zf.writestr("Metadata/model_settings.config", "\n".join(settings_xml))

    return {"url": f"/api/multicolor/{out_3mf_name}", "filename": out_3mf_name}


@app.get("/api/multicolor/{filename}")
def get_multicolor_3mf(filename: str):
    if not MULTICOLOR_NAME_RE.match(filename):
        raise HTTPException(status_code=400, detail="Invalid file name")
    path = OUTPUT_DIR / filename
    if not path.exists():
        raise HTTPException(status_code=404, detail="Export not found. Run the multicolor export again.")
    return FileResponse(path, media_type="application/vnd.ms-package.3dmanufacturing-3dmodel+xml", filename=filename)


# ---------------------------------------------------------------------------
# Saved Part & Kit Presets
#   Stored as {name: preset} in /output/presets.json.
#   preset_type is "part" (generator + params + UI state) or "kit" (cart items + spacing).
# ---------------------------------------------------------------------------
_presets_lock = threading.Lock()


def _normalize_preset(p: Dict[str, Any]) -> Dict[str, Any]:
    ptype = "kit" if p.get("preset_type") == "kit" else "part"
    return {
        "name": str(p.get("name", "")).strip(),
        "preset_type": ptype,
        "generator": p.get("generator", "") if ptype == "part" else "",
        "generator_idx": p.get("generator_idx", ""),
        "params": p.get("params", {}) if ptype == "part" else {},
        "dom_snapshot": p.get("dom_snapshot", {}),
        "ui_state": p.get("ui_state", {}),
        "items": p.get("items", []) if ptype == "kit" else [],
        "spacing": p.get("spacing", 4.0),
    }


def _migrate_legacy_presets() -> Dict[str, Any]:
    """First run only: pull presets from the old locations so nothing saved earlier is lost."""
    merged: Dict[str, Any] = {}
    for legacy in LEGACY_PRESET_FILES:
        if not legacy.exists():
            continue
        try:
            data = json.loads(legacy.read_text(encoding="utf-8"))
        except Exception as e:
            print(f"Skipping unreadable legacy presets file {legacy}: {e}")
            continue
        entries = data.values() if isinstance(data, dict) else (data if isinstance(data, list) else [])
        for p in entries:
            if isinstance(p, dict) and str(p.get("name", "")).strip():
                norm = _normalize_preset(p)
                merged.setdefault(norm["name"], norm)  # earlier files win on name clashes
    if merged:
        print(f"Migrated {len(merged)} preset(s) into {PRESETS_FILE}")
    return merged


def _read_presets_disk() -> Dict[str, Any]:
    if not PRESETS_FILE.exists():
        migrated = _migrate_legacy_presets()
        _write_presets_disk(migrated)
        return migrated
    try:
        data = json.loads(PRESETS_FILE.read_text(encoding="utf-8"))
        if not isinstance(data, dict):
            return {}
        return {k: _normalize_preset(v) for k, v in data.items() if isinstance(v, dict)}
    except Exception as e:
        print("Error reading presets file:", e)
        return {}


def _write_presets_disk(data):
    # Write to a temp file and swap it in, so a crash mid-write can't corrupt the presets
    tmp = PRESETS_FILE.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, PRESETS_FILE)


@app.get("/api/presets")
def get_presets_clean():
    with _presets_lock:
        return _read_presets_disk()


@app.post("/api/presets")
async def save_preset_clean(request: Request):
    body = await request.json()
    if not isinstance(body, dict):
        raise HTTPException(status_code=400, detail="Preset must be a JSON object")
    preset = _normalize_preset(body)
    if not preset["name"]:
        raise HTTPException(status_code=400, detail="Missing preset name")
    if preset["preset_type"] == "kit" and not preset["items"]:
        raise HTTPException(status_code=400, detail="Kit cart is empty")
    with _presets_lock:
        existing = _read_presets_disk()
        existing[preset["name"]] = preset
        _write_presets_disk(existing)
    return {"status": "ok", "name": preset["name"], "presets": existing}


@app.delete("/api/presets/{preset_name:path}")
def delete_preset_clean(preset_name: str):
    with _presets_lock:
        existing = _read_presets_disk()
        if preset_name in existing:
            del existing[preset_name]
            _write_presets_disk(existing)
    return {"status": "ok", "presets": existing}
