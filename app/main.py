import hashlib
import html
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
PROFILES_FILE = OUTPUT_DIR / "printer_profiles.json"
UI_PREFS_FILE = OUTPUT_DIR / "ui_prefs.json"
LEGACY_PRESET_FILES = [APP_DIR / "presets" / "presets.json", OUTPUT_DIR / "saved_presets.json"]

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)


def read_store(path: Path):
    """A saved JSON object (presets, printer profiles, preferences), or None if there isn't one yet.
    A damaged file is never overwritten: it's set aside as <name>.damaged-<time>.json and the previous
    good copy (.bak) is used. A file that can't be read at all (permissions, disk) raises instead."""
    def load(p):
        data = json.loads(p.read_text(encoding="utf-8"))
        if not isinstance(data, dict):
            raise ValueError("not a JSON object")
        return data
    try:
        return load(path)
    except FileNotFoundError:
        return None
    except ValueError as e:                      # bad JSON or bad text encoding
        aside = path.with_name(f"{path.stem}.damaged-{time.strftime('%Y%m%d-%H%M%S')}{path.suffix}")
        print(f"{path.name} is damaged ({e}); kept as {aside.name}")
        bak = path.with_name(path.name + ".bak")
        try:
            data = load(bak)
        except (FileNotFoundError, ValueError):
            data = None
        os.replace(path, aside)
        if data is not None:
            print(f"Restored {path.name} from {bak.name}")
            write_store(path, data)
        return data


def write_store(path: Path, data: Dict[str, Any]):
    """Swaps the new file in whole, so a crash mid-write can't damage it, and keeps the last one as .bak."""
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")
    if path.exists():
        shutil.copyfile(path, path.with_name(path.name + ".bak"))
    os.replace(tmp, path)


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
    bed: Dict[str, float] = {}      # active printer profile's bed, mm (empty = unknown)
    generator: str
    params: Dict[str, Any]
    custom_name: str = ""
    include_printed: bool = True    # put the printed hardware its shopping list names (bolts, nuts...) on the same plate

class KitItem(BaseModel):
    generator: str
    params: Dict[str, Any]
    qty: int = 1
    label: str = ""

class KitRequest(BaseModel):
    items: List[KitItem]
    bed: Dict[str, float] = {}      # {"w", "d", "h"} from the active printer profile, mm (empty = unknown)
    spacing: float = 4.0
    kit_name: str = "Hardware_Kit"
    print_settings: bool = False    # embed recommended per-object OrcaSlicer settings in the .3MF
    include_printed: bool = True    # each part's printed hardware (from its shopping list) goes on the plate too

def split_options(inner: str) -> List[str]:
    """Split a [a:Label, b:Label (x, y)] option list on commas that are not inside parentheses."""
    items, depth, cur = [], 0, ""
    for ch in inner:
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth = max(0, depth - 1)
        if ch == "," and depth == 0:
            items.append(cur)
            cur = ""
        else:
            cur += ch
    items.append(cur)
    return items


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

                # @fit(free|snug[,scale][,signed]): a printer-fit setting that a Printer Profile adjusts
                fit = None
                fit_match = re.search(r'@fit\((.*?)\)', full_comment)
                if fit_match:
                    bits = [b.strip() for b in fit_match.group(1).split(",") if b.strip()]
                    if bits and bits[0] in ("free", "snug"):
                        fit = {"class": bits[0], "scale": 1.0, "signed": "signed" in bits[1:]}
                        for b in bits[1:]:
                            try:
                                fit["scale"] = float(b)
                            except ValueError:
                                pass
                    full_comment = re.sub(r'@fit\(.*?\)', '', full_comment).strip()

                # @bed(w|d|h|min): follows the printer profile's build volume (min = the bed's shorter side)
                bed_tag = None
                bed_match = re.search(r'@bed\((w|d|h|min)\)', full_comment)
                if bed_match:
                    bed_tag = bed_match.group(1)
                    full_comment = re.sub(r'@bed\(.*?\)', '', full_comment).strip()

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
                    "show_if": show_if,
                    "fit": fit,
                    "bed": bed_tag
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
                        for item in split_options(inner):
                            item = item.strip().strip('"').strip("'")
                            if ":" in item:
                                val_part, lbl_part = item.split(":", 1)
                                if " " in val_part.strip() and item.count(":") >= 2:
                                    # value itself contains a colon, e.g. "Liberation Sans:style=Bold:Bold Sans"
                                    val_part, lbl_part = item.rsplit(":", 1)
                                v_clean = val_part.strip().strip('"').strip("'")
                                if val_type == "number":
                                    try:
                                        v_clean = float(v_clean) if "." in v_clean else int(v_clean)
                                    except ValueError:
                                        pass
                                options.append({"value": v_clean, "label": lbl_part.strip()})
                            elif options and " " in item and ":" in inner:
                                # a comma inside a label ("2020 — 20 × 20 mm, 6 mm Slot"): still the same option
                                options[-1]["label"] += ", " + item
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


LOGO_DIR = OUTPUT_DIR / "logos"
LOGO_NAME_RE = re.compile(r'^[0-9a-f]{16}\.svg$')


def build_openscad_cmd(scad_path: Path, params: Dict[str, Any], out_stl: Path) -> List[str]:
    cmd = [SCAD_BIN, "-o", str(out_stl), *SCAD_EXTRA_FLAGS]
    params = dict(params)
    # An uploaded logo is passed by its file name only; the server turns it into the real path
    for slot in ("logo", "logo2"):
        logo = str(params.pop(f"{slot}_file", "") or "")
        params.pop(f"{slot}_path", None)
        if LOGO_NAME_RE.match(logo) and (LOGO_DIR / logo).is_file():
            params[f"{slot}_path"] = str(LOGO_DIR / logo)
            params[f"{slot}_file"] = logo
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


def run_openscad_to_file(generator_name: str, params: Dict[str, Any], out_stl: Path, track_as_preview: bool = False,
                         bed: Dict[str, float] = None):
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
            older.hf_superseded = True
            older.kill()  # the user has moved on; stop burning CPU on the old preview
    try:
        try:
            stdout, stderr = proc.communicate(timeout=RENDER_TIMEOUT)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.communicate()
            raise HTTPException(status_code=504, detail=f"OpenSCAD render timed out after {RENDER_TIMEOUT}s. Try smaller or simpler settings.")
        if proc.returncode < 0:
            if getattr(proc, "hf_superseded", False):
                raise RenderSuperseded()
            # nobody here stopped it: the system did, nearly always because memory ran out
            raise HTTPException(status_code=500, detail=f"OpenSCAD was stopped by the system (signal {-proc.returncode}), "
                                                        "most likely because it ran out of memory. Try smaller or simpler settings.")
        if proc.returncode != 0 or not cmd_tmp.exists():
            raise HTTPException(status_code=500, detail=f"OpenSCAD Error:\n{stderr}")
        bed_info, landed = None, None
        bed = parse_bed(bed)
        # two-color parts are left as designed, so their per-color renders keep lining up
        if bed and str(params.get("color_part", "all")) == "all" and "[COLORS]" not in (stdout + stderr):
            new_tris, bed_info = arrange_on_bed(read_stl_triangles(cmd_tmp), *bed)
            if new_tris is not None:
                write_binary_stl(cmd_tmp, new_tris)
        if track_as_preview:
            with _render_lock:
                if my_seq < _committed_seq:
                    raise RenderSuperseded()  # a newer preview already landed; don't overwrite it
                os.replace(cmd_tmp, out_stl)
                _committed_seq = my_seq
                landed = os.stat(out_stl).st_mtime_ns     # identifies this render's preview.stl
        else:
            os.replace(cmd_tmp, out_stl)
        done = subprocess.CompletedProcess(cmd, proc.returncode, stdout, stderr)
        done.bed_info = bed_info
        done.landed = landed
        return done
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

# ---------------------------------------------------------------------------
# Recommended print settings (optional, off by default). When turned on, each object in the .3MF carries
# these as per-object overrides that OrcaSlicer shows in its object list (and that can be removed there).
# Keys and values are OrcaSlicer's own setting names. Picked by generator, then refined by object name.
# ---------------------------------------------------------------------------
_STRONG_SOLID = {"wall_loops": "4", "sparse_infill_density": "100%", "sparse_infill_pattern": "alignedrectilinear",
                 "infill_direction": "0", "seam_position": "aligned"}
_TPU_SOFT = {"wall_loops": "2", "sparse_infill_density": "15%", "sparse_infill_pattern": "gyroid"}
PRINT_RECIPES = {
    "01": dict(_STRONG_SOLID),                                                        # bolts, nuts, washers, pins
    "02": {"wall_loops": "4", "sparse_infill_density": "50%", "sparse_infill_pattern": "gyroid", "top_shell_layers": "5", "bottom_shell_layers": "5"},
    "03": {"wall_loops": "4", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "04": {"wall_loops": "4", "sparse_infill_density": "60%", "sparse_infill_pattern": "gyroid"},
    "05": {"wall_loops": "5", "sparse_infill_density": "60%", "sparse_infill_pattern": "gyroid"},
    "07": {"wall_loops": "4", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "08": {"wall_loops": "4", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "17": {"wall_loops": "4", "sparse_infill_density": "100%", "sparse_infill_pattern": "alignedrectilinear"},
    "19": {"wall_loops": "4", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "20": dict(_STRONG_SOLID),
    "22": {"wall_loops": "3", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid", "seam_position": "back"},
    "23": {"wall_loops": "4", "sparse_infill_density": "60%", "sparse_infill_pattern": "gyroid"},
    "24": dict(_TPU_SOFT),
    "25": {"wall_loops": "4", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "35": {"wall_loops": "5", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "28": {"wall_loops": "4", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "29": {"wall_loops": "5", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "32": {"wall_loops": "4", "sparse_infill_density": "50%", "sparse_infill_pattern": "gyroid"},
    "33": {"wall_loops": "4", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "38": {"wall_loops": "5", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "39": {"wall_loops": "5", "sparse_infill_density": "60%", "sparse_infill_pattern": "gyroid"},
    "40": {"wall_loops": "5", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "41": {"wall_loops": "4", "sparse_infill_density": "30%", "sparse_infill_pattern": "gyroid"},
    "42": {"wall_loops": "4", "sparse_infill_density": "25%", "sparse_infill_pattern": "gyroid"},
    "43": {"wall_loops": "4", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "44": {"wall_loops": "5", "sparse_infill_density": "40%", "sparse_infill_pattern": "gyroid"},
    "45": {"wall_loops": "5", "sparse_infill_density": "60%", "sparse_infill_pattern": "gyroid"},
    "47": {"wall_loops": "3", "sparse_infill_density": "30%", "sparse_infill_pattern": "gyroid"},
}
# every other category: ordinary strength is fine
DEFAULT_RECIPE = {"wall_loops": "3", "sparse_infill_density": "20%", "sparse_infill_pattern": "gyroid"}
# standing on a narrow edge: raceway corners need a brim (matched on the object's name, for that generator only)
BRIM_PARTS = {"47": ("Raceway_inside", "Raceway_outside")}
SOFT_PARTS = ("Tire_TPU", "Gasket_TPU", "Spider")
PART_RECIPES = {                          # by object name (from the generator's [PARTS] names)
    "Tire_TPU": dict(_TPU_SOFT),
    "Gasket_TPU": dict(_TPU_SOFT, sparse_infill_density="40%"),
    "Spider": dict(_TPU_SOFT, sparse_infill_density="40%"),
    "Leveling_Foot": {"wall_loops": "4", "sparse_infill_density": "50%", "sparse_infill_pattern": "gyroid"},
    "Receiver_Plate": {"wall_loops": "4", "sparse_infill_density": "50%", "sparse_infill_pattern": "gyroid"},
    "Lock_Nut": dict(_STRONG_SOLID),
}


def recommended_settings(generator: str, object_name: str) -> Dict[str, str]:
    gen = Path(generator or "").name[:2]
    rec = next((r for part, r in PART_RECIPES.items() if object_name.endswith(part) or f"_{part}_" in object_name), None)
    if rec is None:
        rec = PRINT_RECIPES.get(gen, DEFAULT_RECIPE if gen else {})
    out = dict(rec)
    if gen:
        out["enable_support"] = "0"      # every generator is made to print without supports
    if any(p in object_name for p in BRIM_PARTS.get(gen, ())):
        out.update(brim_type="outer_only", brim_width="6")
    if not gen:
        return out
    prof = active_profile()
    if any(object_name.endswith(p) or f"_{p}_" in object_name for p in SOFT_PARTS):
        prof = {**prof, "material": "TPU"}      # always printed in TPU, whatever the rest is made of
    return tune_for_printer(out, prof)


NOZZLES = (0.2, 0.25, 0.3, 0.4, 0.5, 0.6, 0.8, 1.0)
MATERIALS = ("PLA", "PETG", "ABS", "ASA", "PC", "Nylon", "TPU")
WARPING = ("ABS", "ASA", "PC", "Nylon")


def tune_for_printer(rec: Dict[str, str], prof: Dict[str, Any]) -> Dict[str, str]:
    """Fits a recipe (written for a 0.4 mm nozzle) to the nozzle and material in the printer profile. Either one
    that isn't set changes nothing. Speeds, temperatures and cooling stay with the slicer's own presets."""
    out, nozzle = dict(rec), prof.get("nozzle")
    if nozzle:
        out["layer_height"] = f"{nozzle / 2:.3f}".rstrip("0")
        for k in ("wall_loops", "top_shell_layers", "bottom_shell_layers"):     # the same thickness in mm
            if k in out:
                out[k] = str(max(2, math.ceil(int(out[k]) * 0.4 / nozzle - 1e-6)))
    if prof.get("material") in WARPING and "brim_type" not in out:
        out.update(brim_type="outer_only", brim_width="5")
    return out


def write_orca_3mf(out_3mf_path: Path, placed_objects):
    """Like write_multi_object_3mf, plus per-object settings in Metadata/model_settings.config, laid out the way
    OrcaSlicer's importer reads them (each object is a <components> object wrapping its mesh, and the settings
    file refers to both ids). The Application name is deliberately generic: one starting with "OrcaSlicer-" or
    "BambuStudio-" makes OrcaSlicer load geometry only and ignore the settings.
    An object with "parts" (multi-color) gets one mesh per part, each on its own filament ("extruder")."""
    from xml.sax.saxutils import quoteattr
    res, build, cfg = [], [], ['<?xml version="1.0" encoding="UTF-8"?>', "<config>"]
    next_id = [1]

    def mesh_object(tris):
        oid = next_id[0]
        next_id[0] += 1
        v_map, v_list, t_list = {}, [], []
        for _, verts in tris:
            idxs = []
            for vx, vy, vz in verts:
                key = (round(vx, 4), round(vy, 4), round(vz, 4))
                if key not in v_map:
                    v_map[key] = len(v_list)
                    v_list.append(key)
                idxs.append(v_map[key])
            t_list.append(idxs)
        res.append(f'  <object id="{oid}" type="model">\n   <mesh>\n    <vertices>\n' +
                   "\n".join(f'     <vertex x="{x}" y="{y}" z="{z}"/>' for x, y, z in v_list) +
                   '\n    </vertices>\n    <triangles>\n' +
                   "\n".join(f'     <triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in t_list) +
                   '\n    </triangles>\n   </mesh>\n  </object>')
        return oid

    for obj in placed_objects:
        safe_name = re.sub(r'[^a-zA-Z0-9_\-]', '_', obj["name"])
        parts = obj.get("parts") or [("", obj["tris"], 1)]
        part_ids = [(mesh_object(pt), pname, ext) for pname, pt, ext in parts]
        comp_id = next_id[0]
        next_id[0] += 1
        res.append(f'  <object id="{comp_id}" type="model">\n   <components>\n' +
                   "\n".join(f'    <component objectid="{pid}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>' for pid, _, _ in part_ids) +
                   '\n   </components>\n  </object>')
        build.append(f'  <item objectid="{comp_id}" transform="1 0 0 0 1 0 0 0 1 {obj["tx"]:.3f} {obj["ty"]:.3f} 0" printable="1"/>')
        cfg.append(f'  <object id="{comp_id}">')
        cfg.append(f'    <metadata key="name" value={quoteattr(safe_name)}/>')
        cfg.append('    <metadata key="extruder" value="1"/>')
        for k, v in (obj.get("settings") or {}).items():
            cfg.append(f'    <metadata key={quoteattr(k)} value={quoteattr(str(v))}/>')
        for pid, pname, ext in part_ids:
            cfg.append(f'    <part id="{pid}" subtype="normal_part">')
            cfg.append(f'      <metadata key="name" value={quoteattr(safe_name + ("_" + pname if pname else ""))}/>')
            if obj.get("parts"):
                cfg.append(f'      <metadata key="extruder" value="{ext}"/>')
            cfg.append('    </part>')
        cfg.append('  </object>')
    cfg.append("</config>")
    model_xml = ('<?xml version="1.0" encoding="UTF-8"?>\n'
                 '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
                 'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021">\n'
                 ' <metadata name="Application">HardwareForge</metadata>\n'
                 ' <metadata name="BambuStudio:3mfVersion">1</metadata>\n'
                 ' <resources>\n' + "\n".join(res) + '\n </resources>\n <build>\n' + "\n".join(build) + '\n </build>\n</model>\n')
    content_types = """<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>"""
    rels = """<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>"""
    with zipfile.ZipFile(out_3mf_path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("[Content_Types].xml", content_types)
        zf.writestr("_rels/.rels", rels)
        zf.writestr("3D/3dmodel.model", model_xml)
        zf.writestr("Metadata/model_settings.config", "\n".join(cfg) + "\n")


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

def split_into_bodies(triangles):
    """Splits a mesh into separate printable bodies (e.g. a wheel and its tire) so slicers get them as
    separate objects. Pieces that overlap when seen from above (print-in-place hinges, a part with a
    sealed inner cavity) stay together as one object. Returns a list of (triangles, cx, cy), where each
    body's triangles are centered on (cx, cy) and dropped onto the bed."""
    if not triangles:
        return []
    parent = {}

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    tri_keys = []
    for _, verts in triangles:
        keys = [(round(v[0], 4), round(v[1], 4), round(v[2], 4)) for v in verts]
        for k in keys:
            parent.setdefault(k, k)
        r0 = find(keys[0])
        for k in keys[1:]:
            rk = find(k)
            if rk != r0:
                parent[rk] = r0
        tri_keys.append(keys[0])

    comps = {}
    for tri, k in zip(triangles, tri_keys):
        comps.setdefault(find(k), []).append(tri)
    groups = []
    for tris in comps.values():
        xs = [v[0] for _, vs in tris for v in vs]
        ys = [v[1] for _, vs in tris for v in vs]
        groups.append([min(xs), max(xs), min(ys), max(ys), tris])

    # Merge pieces whose footprints overlap, until nothing changes
    merged = True
    while merged and len(groups) > 1:
        merged = False
        for i in range(len(groups)):
            for j in range(i + 1, len(groups)):
                a, b = groups[i], groups[j]
                if a[0] < b[1] - 0.01 and b[0] < a[1] - 0.01 and a[2] < b[3] - 0.01 and b[2] < a[3] - 0.01:
                    groups[i] = [min(a[0], b[0]), max(a[1], b[1]), min(a[2], b[2]), max(a[3], b[3]), a[4] + b[4]]
                    del groups[j]
                    merged = True
                    break
            if merged:
                break

    groups.sort(key=lambda g: (round(g[0], 1), g[2]))   # left to right, then front to back
    bodies = []
    for x0, x1, y0, y1, tris in groups:
        cx, cy = (x0 + x1) / 2.0, (y0 + y1) / 2.0
        z0 = min(v[2] for _, vs in tris for v in vs)
        bodies.append(([(n, [[v[0] - cx, v[1] - cy, v[2] - z0] for v in vs]) for n, vs in tris], cx, cy))
    return bodies


# ---------------------------------------------------------------------------
# Fitting a render onto the printer's bed
#   The browser sends the active profile's bed ({"w","d","h"} in mm) alongside the params. When a
#   render's layout is bigger than the bed, its separate pieces (as split_into_bodies sees them: nested or
#   overlapping pieces stay together) are packed into columns, left to right, then onto further "plates"
#   to the right. Pieces keep their left-to-right, front-to-back order, so [PARTS] names still match. A
#   piece that doesn't fit is turned 90°, or to whatever angle fits (long parts across the diagonal).
# ---------------------------------------------------------------------------
BED_MARGIN = 4.0    # kept clear around the edge of the bed
BED_GAP = 6.0       # between pieces
PLATE_GAP = 30.0    # between extra plates


def _hull_2d(points):
    pts = sorted(set((round(x, 3), round(y, 3)) for x, y in points))
    if len(pts) <= 2:
        return pts
    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]


def _rot_dims(hull, deg):
    c, s_ = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    xs = [x * c - y * s_ for x, y in hull]
    ys = [x * s_ + y * c for x, y in hull]
    return max(xs) - min(xs), max(ys) - min(ys)


def _best_angle(hull, W, D):
    """Angle (degrees) that fits the footprint inside W x D: 0 if it already fits, then 90, then the
    smallest turn that fits. Returns (angle, fits)."""
    for a in (0, 90):
        w, d = _rot_dims(hull, a)
        if w <= W and d <= D:
            return a, True
    best = None
    for a in range(1, 180):
        w, d = _rot_dims(hull, a)
        if w <= W and d <= D:
            return a, True
        score = max(w / W, d / D)
        if best is None or score < best[1]:
            best = (a, score)
    return best[0], False


def _rotate_tris(tris, deg):
    if deg % 360 == 0:
        return tris
    c, s_ = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    out = []
    for n, vs in tris:
        out.append(((n[0] * c - n[1] * s_, n[0] * s_ + n[1] * c, n[2]),
                    [[x * c - y * s_, x * s_ + y * c, z] for x, y, z in vs]))
    return out


def arrange_on_bed(triangles, bed_w: float, bed_d: float, bed_h: float = 0.0):
    """Returns (triangles, info). triangles is None when nothing had to change."""
    info = {"bed": [bed_w, bed_d, bed_h], "arranged": False, "plates": 1, "too_big": 0, "too_tall": False}
    if not triangles or bed_w < 40 or bed_d < 40:
        return None, info
    W, D = bed_w - 2 * BED_MARGIN, bed_d - 2 * BED_MARGIN
    xs = [v[0] for _, vs in triangles for v in vs]
    ys = [v[1] for _, vs in triangles for v in vs]
    zs = [v[2] for _, vs in triangles for v in vs]
    info["too_tall"] = bool(bed_h) and (max(zs) - min(zs)) > bed_h
    if max(xs) - min(xs) <= W and max(ys) - min(ys) <= D:
        return None, info                                   # already fits: leave the designed layout alone

    pieces = []
    for tris, _, _ in split_into_bodies(triangles):
        hull = _hull_2d([(v[0], v[1]) for _, vs in tris for v in vs])
        ang, fits = _best_angle(hull, W, D)
        if not fits:
            info["too_big"] += 1
        t = _rotate_tris(tris, ang)
        px = [v[0] for _, vs in t for v in vs]
        py = [v[1] for _, vs in t for v in vs]
        pieces.append((t, min(px), min(py), max(px) - min(px), max(py) - min(py)))

    out, plate, col_x, y, col_w = [], 0, 0.0, 0.0, 0.0
    for t, x0, y0, w, d in pieces:
        if y > 0 and y + d > D:                              # column full: next column
            col_x += col_w + BED_GAP
            y, col_w = 0.0, 0.0
        if col_x > 0 and col_x + w > W:                      # plate full: next plate, to the right
            plate += 1
            col_x, y, col_w = 0.0, 0.0, 0.0
        ox = plate * (bed_w + PLATE_GAP) + col_x - x0        # left edges line up in a column
        oy = y - y0
        out.extend((n, [[vx + ox, vy + oy, vz] for vx, vy, vz in vs]) for n, vs in t)
        y += d + BED_GAP
        col_w = max(col_w, w)
    info.update(arranged=True, plates=plate + 1)
    return out, info


def parse_bed(bed):
    """{"w","d","h"} in mm from the browser -> (w, d, h), or None when no usable bed is set."""
    if not bed:
        return None
    try:
        w, d, h = float(bed.get("w") or 0), float(bed.get("d") or 0), float(bed.get("h") or 0)
    except (TypeError, ValueError):
        return None
    return (w, d, h) if w >= 40 and d >= 40 else None


def _echo_payload(line: str, tag: str):
    """The text of an  ECHO: "[TAG] ..."  line. Reads to the last quote, so inch marks (\\") inside survive."""
    m = re.search(r'ECHO:\s*"\[' + tag + r'\]\s*(.*)"\s*$', line.strip())
    return m.group(1).replace('\\"', '"') if m else None


def parse_bom(openscad_output: str):
    """Shopping-list lines:  [BOM] qty|item|kind|note|generator|params
    kind: buy, included (prints with the part), or buy_or_print (can also be printed in another generator;
    params are k=v;k=v settings for that generator)."""
    out = []
    for line in (openscad_output or "").splitlines():
        body = _echo_payload(line, "BOM")
        if body is None:
            continue
        f = (body.split("|") + [""] * 6)[:6]
        try:
            qty = int(float(f[0]))
        except ValueError:
            continue
        params = {}
        for kv in filter(None, f[5].split(";")):
            if "=" in kv:
                k, v = kv.split("=", 1)
                params[k.strip()] = v.strip()
        out.append({"qty": qty, "item": f[1].strip(), "kind": f[2].strip() or "buy", "note": f[3].strip(),
                    "generator": f[4].strip(), "params": params})
    return out


def merge_bom(entries):
    """Adds up identical items (same item text and kind)."""
    merged = {}
    for e in entries:
        key = (e["item"], e["kind"])
        if key in merged:
            merged[key]["qty"] += e["qty"]
        else:
            merged[key] = dict(e)
    return list(merged.values())


def bom_text(entries, title="Shopping list"):
    lines = [title, "=" * len(title), ""]
    buy = [e for e in entries if e["kind"] in ("buy", "buy_or_print")]
    prt = [e for e in entries if e["kind"] == "print"]
    inc = [e for e in entries if e["kind"] == "included"]
    if buy:
        lines.append("To buy:")
        for e in buy:
            lines.append(f"  [ ] {e['qty']} x {e['item']}" + (f"  ({e['note']})" if e['note'] else "") +
                         ("  (or print it with Hardware Forge)" if e['kind'] == "buy_or_print" else ""))
        lines.append("")
    if prt:
        lines.append("Print separately (Hardware Forge):")
        for e in prt:
            lines.append(f"  [ ] {e['qty']} x {e['item']}" + (f"  ({e['note']})" if e['note'] else ""))
        lines.append("")
    if inc:
        lines.append("Printed with the parts:")
        for e in inc:
            lines.append(f"  {e['qty']} x {e['item']}")
    return "\n".join(lines) + "\n"


def parse_colors(openscad_output: str):
    """A generator may echo "[COLORS] Base,Text": it can render each color separately (color_part=<name>),
    and the .3MF gets one object per piece with a part per color, each on its own filament."""
    m = re.search(r'ECHO:\s*"\[COLORS\]\s*(.*?)"', openscad_output or "")
    if not m:
        return []
    return [c.strip() for c in m.group(1).split(",") if re.fullmatch(r"[A-Za-z0-9_]+", c.strip())]


def render_color_bodies(generator: str, params: Dict[str, Any], colors, tmp_dir: Path):
    """Renders each color on its own, then groups the triangles by the piece (plate) they belong to.
    Returns (all triangles normalized, sx, sy, sz, bodies) where each body is
    (triangles, cx, cy, [(color, triangles, filament number), ...]) like split_into_bodies plus its parts."""
    raw = {}
    for c in colors:
        f = tmp_dir / f".color_{c}_{time.time_ns()}.stl"
        run_openscad_to_file(generator, {**params, "color_part": c}, f)
        raw[c] = read_stl_triangles(f)
        try:
            f.unlink()
        except OSError:
            pass
    every = [t for c in colors for t in raw[c]]
    if not every:
        return [], 0, 0, 0, []
    xs = [v[0] for _, vs in every for v in vs]
    ys = [v[1] for _, vs in every for v in vs]
    zs = [v[2] for _, vs in every for v in vs]
    ox, oy, oz = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)
    norm = {c: [(n, [[v[0] - ox, v[1] - oy, v[2] - oz] for v in vs]) for n, vs in raw[c]] for c in colors}
    # The pieces of the first color (the base) decide the objects
    groups = []
    for bt, bcx, bcy in split_into_bodies(norm[colors[0]]):
        bx = [v[0] + bcx for _, vs in bt for v in vs]
        by = [v[1] + bcy for _, vs in bt for v in vs]
        groups.append({"cx": bcx, "cy": bcy, "box": (min(bx), max(bx), min(by), max(by)), "parts": {}})
    if not groups:
        groups.append({"cx": 0.0, "cy": 0.0, "box": (-1e9, 1e9, -1e9, 1e9), "parts": {}})
    for c in colors:
        for n, vs in norm[c]:
            mx = sum(v[0] for v in vs) / 3
            my = sum(v[1] for v in vs) / 3
            g = next((g for g in groups if g["box"][0] - 0.05 <= mx <= g["box"][1] + 0.05 and g["box"][2] - 0.05 <= my <= g["box"][3] + 0.05), None)
            if g is None:
                g = min(groups, key=lambda g: (g["cx"] - mx) ** 2 + (g["cy"] - my) ** 2)
            g["parts"].setdefault(c, []).append((n, [[v[0] - g["cx"], v[1] - g["cy"], v[2]] for v in vs]))
    bodies = []
    for g in groups:
        parts = [(c, g["parts"][c], i + 1) for i, c in enumerate(colors) if g["parts"].get(c)]
        bodies.append(([t for _, tl, _ in parts for t in tl], g["cx"], g["cy"], parts))
    all_tris = [t for c in colors for t in norm[c]]
    return all_tris, max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs), bodies


def parse_part_names(openscad_output: str):
    """A generator may echo "[PARTS] Wheel,Tire_TPU,..." naming its separate bodies left to right."""
    m = re.search(r'ECHO:\s*"\[PARTS\]\s*(.*?)"', openscad_output or "")
    if not m:
        return []
    return [n for n in (re.sub(r'[^a-zA-Z0-9_\-]', '', x) for x in m.group(1).split(",")) if n]


def body_names(base_name: str, count: int, part_names=None):
    """Names for the objects: the generator's own names when they match the bodies found, else numbered."""
    if count <= 1:
        return [base_name]
    if part_names and len(part_names) == count:
        seen = {}
        out = []
        for n in part_names:
            seen[n] = seen.get(n, 0) + 1
            total = part_names.count(n)
            out.append(f"{base_name}_{n}" + (f"_{seen[n]}" if total > 1 else ""))
        return out
    return [f"{base_name}_{i + 1}" for i in range(count)]


def write_split_3mf(out_3mf_path: Path, stl_path: Path, base_name: str, part_names=None, generator: str = "", print_settings: bool = False,
                    colors_meta=None):
    """Writes one model as a .3MF with each separate body as its own object (same layout as the preview).
    With print_settings, each object also carries the recommended OrcaSlicer settings.
    If the last preview was a multi-color part, each piece gets a part per color instead."""
    meta = read_preview_colors() if colors_meta is None else colors_meta
    if len(meta.get("colors", [])) > 1 and (colors_meta is not None or meta.get("stl_mtime") == os.path.getmtime(stl_path)):
        with tempfile.TemporaryDirectory(dir=OUTPUT_DIR, prefix=".color_") as tmp:
            _, _, _, _, cbodies = render_color_bodies(meta["generator"], meta["params"], meta["colors"], Path(tmp))
        names = body_names(base_name, len(cbodies), part_names)
        objs = [{"name": names[i], "tris": b[0], "tx": b[1], "ty": b[2], "parts": b[3],
                 "settings": recommended_settings(generator or meta["generator"], names[i]) if print_settings else None}
                for i, b in enumerate(cbodies)]
        write_orca_3mf(out_3mf_path, objs)
        return len(cbodies) * len(meta["colors"])
    tris, _, _, _ = get_bounds_and_normalize(read_stl_triangles(stl_path))
    bodies = split_into_bodies(tris)
    names = body_names(base_name, len(bodies), part_names)
    objs = [{"name": names[i], "tris": t, "tx": cx, "ty": cy} for i, (t, cx, cy) in enumerate(bodies)]
    if print_settings:
        for o in objs:
            o["settings"] = recommended_settings(generator, o["name"])
        write_orca_3mf(out_3mf_path, objs)
    else:
        write_multi_object_3mf(out_3mf_path, objs)
    return len(bodies)


PREVIEW_PARTS_PATH = OUTPUT_DIR / "preview_parts.json"
PREVIEW_BOM_PATH = OUTPUT_DIR / "preview_bom.json"
PREVIEW_COLORS_PATH = OUTPUT_DIR / "preview_colors.json"


def read_preview_colors():
    try:
        return json.loads(PREVIEW_COLORS_PATH.read_text())
    except Exception:
        return {}


def read_preview_part_names():
    try:
        return json.loads(PREVIEW_PARTS_PATH.read_text())
    except Exception:
        return []


_kit_lock = threading.Lock()
_last_kit_signature = None
KIT_STL_PATH = OUTPUT_DIR / "kit_preview.stl"
KIT_3MF_PATH = OUTPUT_DIR / "kit_multi_object.3mf"
KIT_ZIP_PATH = OUTPUT_DIR / "kit_bundle.zip"


# ---------------------------------------------------------------------------
# Printed hardware: a shopping-list line of kind "print" that names a generator (a printed bolt and nut for a
# clamp, an axle pin...) is rendered with those settings and put on the same plate as the part, unless the
# user turns it off. Renders are cached by generator, settings and generator file date.
# ---------------------------------------------------------------------------
HW_CACHE_DIR = OUTPUT_DIR / ".hardware_cache"
HW_CACHE_KEEP = 64
HW_GAP = 6.0
FIT_BASELINE = {"snug": 0.10, "free": 0.20}     # keep in sync with FIT_BASELINE in box_designer.js


def printed_hardware_lines(bom):
    return [e for e in bom if e.get("kind") == "print" and e.get("generator")]


def typed_bom_params(generator: str, raw: Dict[str, Any]) -> Dict[str, Any]:
    """A shopping list's k=v settings are text: give each its type from the target generator's settings."""
    types = {p["name"]: p.get("type") for p in parse_scad_parameters(resolve_generator(generator))}
    out = {}
    for k, v in (raw or {}).items():
        t = types.get(k)
        if t == "bool":
            out[k] = v is True or str(v).strip().lower() == "true"
        elif t == "number":
            try:
                f = float(v)
                out[k] = int(f) if f.is_integer() else f
            except (TypeError, ValueError):
                continue        # not a number: leave that setting at the generator's default
        else:
            out[k] = str(v)
    return out


def active_profile() -> Dict[str, Any]:
    with _profiles_lock:
        data = _read_profiles()
    return data["profiles"].get(data.get("active")) or {}


def profile_params(generator: str) -> Dict[str, Any]:
    """What the active printer profile sets in a generator: its @fit clearances and @bed sizes. The same sums
    as fitValueFor() and applyPrinterProfileToControls() in box_designer.js."""
    prof, out = active_profile(), {}
    if not prof:
        return out
    for p in parse_scad_parameters(resolve_generator(generator)):
        fit = p.get("fit")
        if p.get("bed") and prof.get("bed_w"):
            out[p["name"]] = {"w": prof["bed_w"], "d": prof["bed_d"], "h": prof["bed_h"],
                              "min": min(prof["bed_w"], prof["bed_d"])}[p["bed"]]
        elif fit and p["type"] == "number":
            v = p["default"] + (prof[fit["class"]] - FIT_BASELINE[fit["class"]]) * (fit["scale"] or 1)
            v = math.floor(v * 100 + 0.5) / 100
            out[p["name"]] = v if fit["signed"] else max(0, v)
    return out


def profile_key():
    """The parts of the active profile that change what gets rendered."""
    prof = active_profile()
    return [prof.get(k) for k in ("snug", "free", "bed_w", "bed_d", "bed_h")]


def render_printed_hardware(entry):
    """(triangles, [PARTS] names, shopping list) of one printed-hardware line, rendered once and cached.
    Clearances the shopping list doesn't set follow the active printer profile."""
    gen = entry["generator"]
    params = {**profile_params(gen), **typed_bom_params(gen, entry.get("params", {}))}
    scad = resolve_generator(gen)
    key = hashlib.sha1(json.dumps([gen, params, os.path.getmtime(scad)], sort_keys=True).encode()).hexdigest()[:20]
    HW_CACHE_DIR.mkdir(parents=True, exist_ok=True)
    stl, meta = HW_CACHE_DIR / f"{key}.stl", HW_CACHE_DIR / f"{key}.json"
    if not (stl.exists() and meta.exists()):
        proc = run_openscad_to_file(gen, params, stl)
        out = proc.stderr + "\n" + proc.stdout
        meta.write_text(json.dumps({"parts": parse_part_names(out), "bom": parse_bom(out)}))
        cached = sorted(HW_CACHE_DIR.glob("*.stl"), key=os.path.getmtime)
        for old in cached[:-HW_CACHE_KEEP]:
            for f in (old, old.with_suffix(".json")):
                try:
                    f.unlink()
                except OSError:
                    pass
    m = json.loads(meta.read_text())
    return read_stl_triangles(stl), m.get("parts", []), m.get("bom", [])


def included_line(e):
    return {**e, "kind": "included", "note": ((e.get("note") or "") + " — printed on this plate").strip(" —")}


def add_printed_hardware(main_tris, main_parts, bom):
    """Puts each printed-hardware line on the plate to the right of the part (qty copies).
    Returns (triangles, part names, shopping list); triangles is None when there's nothing to add."""
    lines = printed_hardware_lines(bom)
    if not lines or not main_tris:
        return None, main_parts, bom
    xs = [v[0] for _, vs in main_tris for v in vs]
    ys = [v[1] for _, vs in main_tris for v in vs]
    cursor, y0 = max(xs) + HW_GAP, min(ys)
    tris, names, out_bom, names_ok = list(main_tris), list(main_parts or []), [], bool(main_parts)
    for e in bom:
        if e not in lines:
            out_bom.append(e)
            continue
        try:
            hw_tris, hw_parts, hw_bom = render_printed_hardware(e)
        except HTTPException:
            out_bom.append(e)           # couldn't render it: it stays on the list to print separately
            continue
        norm, sx, sy, _ = get_bounds_and_normalize(hw_tris)
        for _ in range(max(1, e["qty"])):
            dx, dy = cursor + sx / 2.0, y0 + sy / 2.0
            tris.extend((n, [[vx + dx, vy + dy, vz] for vx, vy, vz in vs]) for n, vs in norm)
            cursor += sx + HW_GAP
            if hw_parts:
                names.extend(hw_parts)
            else:
                names_ok = False
        out_bom.append(included_line(e))
        for sub in hw_bom:                   # what the hardware itself needs (a washer prints with it, etc.)
            if sub.get("kind") != "included":
                out_bom.append({**sub, "qty": sub["qty"] * max(1, e["qty"])})
    return tris, (names if names_ok else []), out_bom


def kit_signature(items: List[KitItem], spacing: float, print_settings: bool = False, bed=None, include_printed: bool = True) -> str:
    return json.dumps({"items": [i.model_dump() if hasattr(i, "model_dump") else i.dict() for i in items],
                       "spacing": spacing, "print_settings": bool(print_settings), "bed": bed or {}, "printer": [active_profile().get(k) for k in ("nozzle", "material")],
                       "include_printed": bool(include_printed), "profile": profile_key() if include_printed else None}, sort_keys=True)


_last_kit_bom = []
_last_kit_plates = 1
_last_kit_parts = 0


def unique_name(name: str, used: set) -> str:
    """name, or name_2, name_3... if it's taken (ignoring case, as Windows and macOS do). Adds it to used."""
    p, n, out = Path(name), 1, name
    while out.lower() in used:
        n += 1
        out = f"{p.stem}_{n}{p.suffix}"
    used.add(out.lower())
    return out


def pack_kit_meshes(items: List[KitItem], spacing: float, print_settings: bool = False, bed=None, include_printed: bool = True):
    global _last_kit_signature, _last_kit_bom, _last_kit_plates, _last_kit_parts
    signature = kit_signature(items, spacing, print_settings, bed, include_printed)
    # One kit build at a time, with every intermediate file in a private temp folder
    with _kit_lock, tempfile.TemporaryDirectory(dir=OUTPUT_DIR, prefix=".kit_") as tmp:
        tmp_dir = Path(tmp)
        instances = []
        individual_files = []
        kit_bom = []

        for idx, item in enumerate(items):
            tmp_stl = tmp_dir / f"kit_item_{idx}.stl"
            item_proc = run_openscad_to_file(item.generator, item.params, tmp_stl, bed=bed)
            raw_tris = read_stl_triangles(tmp_stl)
            item_colors = parse_colors(item_proc.stderr + "\n" + item_proc.stdout)
            if len(item_colors) > 1:
                # multi-color part: each piece becomes one object with a part per color
                norm_tris, sx, sy, sz, bodies = render_color_bodies(item.generator, item.params, item_colors, tmp_dir)
            else:
                norm_tris, sx, sy, sz = get_bounds_and_normalize(raw_tris)
                bodies = split_into_bodies(norm_tris)   # e.g. wheel + tire become separate objects in the 3MF
            item_part_names = parse_part_names(item_proc.stderr + "\n" + item_proc.stdout)
            item_bom = parse_bom(item_proc.stderr + "\n" + item_proc.stdout)
            hw_lines = printed_hardware_lines(item_bom) if include_printed else []
            for e in item_bom:
                q = e["qty"] * max(1, item.qty)
                if e in hw_lines:
                    # printed hardware goes on the plate as its own pieces
                    try:
                        hw_tris, hw_parts, hw_bom = render_printed_hardware(e)
                    except HTTPException:
                        kit_bom.append({**e, "qty": q})
                        continue
                    hw_norm, hsx, hsy, hsz = get_bounds_and_normalize(hw_tris)
                    hw_bodies = split_into_bodies(hw_norm)
                    hw_name = Path(build_filename(e["generator"], typed_bom_params(e["generator"], e.get("params", {})), e["item"])).stem
                    for q_i in range(q):
                        instances.append({"name": f"{hw_name}_{q_i+1}", "generator": e["generator"], "tris": hw_norm,
                                          "bodies": hw_bodies, "part_names": hw_parts, "w": hsx, "d": hsy, "h": hsz})
                    kit_bom.append({**included_line(e), "qty": q})
                    for sub in hw_bom:
                        if sub.get("kind") != "included":
                            kit_bom.append({**sub, "qty": sub["qty"] * q})
                    continue
                e["qty"] = q
                kit_bom.append(e)

            clean_fname = build_filename(item.generator, item.params, item.label)
            individual_files.append((clean_fname, tmp_stl, max(1, item.qty)))

            for q_i in range(max(1, item.qty)):
                instances.append({
                    "name": f"{Path(clean_fname).stem}_{q_i+1}",
                    "generator": item.generator,
                    "tris": norm_tris,
                    "bodies": bodies,
                    "part_names": item_part_names,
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

        bed_dims = parse_bed(bed)
        if bed_dims:
            # rows as wide as the bed; a full bed continues on another plate to the right
            target_row_width = bed_dims[0] - 2 * BED_MARGIN
        placed_tris = []
        placed_objects_3mf = []
        curr_x = 0.0
        curr_y = 0.0
        row_depth = 0.0
        plate = 0
        last_plate = 0

        for inst in instances:
            w, d = inst["w"], inst["d"]
            # an item already spread over several plates (or wider than one) gets those plates to itself
            span = max(1, math.ceil((w + PLATE_GAP) / (bed_dims[0] + PLATE_GAP))) if bed_dims else 1
            if span > 1 and (curr_x > 0 or curr_y > 0):
                plate += 1
                curr_x = curr_y = row_depth = 0.0
            if curr_x > 0 and (curr_x + w) > target_row_width:
                curr_x = 0.0
                curr_y += row_depth + spacing
                row_depth = 0.0
            if bed_dims and curr_y > 0 and curr_y + d > bed_dims[1] - 2 * BED_MARGIN:
                plate += 1
                curr_x = curr_y = row_depth = 0.0

            px = curr_x + (w / 2.0) + (plate * (bed_dims[0] + PLATE_GAP) if bed_dims else 0.0)
            py = curr_y + (d / 2.0)

            for n, verts in inst["tris"]:
                shifted = [[vx + px, vy + py, vz] for vx, vy, vz in verts]
                placed_tris.append((n, shifted))

            bodies = inst["bodies"]
            b_names = body_names(inst["name"], len(bodies), inst["part_names"])
            for b_i, body in enumerate(bodies):
                b_tris, bcx, bcy = body[0], body[1], body[2]
                placed_objects_3mf.append({
                    "name": b_names[b_i],
                    "tris": b_tris,
                    "tx": px + bcx,
                    "ty": py + bcy,
                    "parts": body[3] if len(body) > 3 else None,
                    "settings": recommended_settings(inst["generator"], b_names[b_i]) if print_settings else None
                })

            last_plate = plate + span - 1
            if span > 1:
                plate += span
                curr_x = curr_y = row_depth = 0.0
                continue
            curr_x += w + spacing
            if d > row_depth:
                row_depth = d

        final_tris, plate_x, plate_y, plate_z = get_bounds_and_normalize(placed_tris)
        tmp_kit_stl = tmp_dir / "kit_preview.stl"
        write_binary_stl(tmp_kit_stl, final_tris)

        tmp_kit_3mf = tmp_dir / "kit_multi_object.3mf"
        if print_settings or any(o.get("parts") for o in placed_objects_3mf):
            write_orca_3mf(tmp_kit_3mf, placed_objects_3mf)
        else:
            write_multi_object_3mf(tmp_kit_3mf, placed_objects_3mf)

        tmp_zip = tmp_dir / "kit_bundle.zip"
        with zipfile.ZipFile(tmp_zip, "w", zipfile.ZIP_DEFLATED) as zf:
            zf.write(tmp_kit_3mf, arcname="00_Multi_Object_Build_Plate_Kit.3mf")
            zf.write(tmp_kit_stl, arcname="00_Combined_Build_Plate_Kit.stl")
            kit_bom = merge_bom(kit_bom)
            if kit_bom:
                zf.writestr("Shopping_List.txt", bom_text(kit_bom, "Hardware Forge kit: shopping list"))
            used = {n.lower() for n in zf.namelist()}
            for fname, fpath, qty in individual_files:
                stem = Path(fname).stem
                arc = f"{stem}_x{qty}.stl" if qty > 1 else fname
                zf.write(fpath, arcname=unique_name(arc, used))

        os.replace(tmp_kit_stl, KIT_STL_PATH)
        os.replace(tmp_kit_3mf, KIT_3MF_PATH)
        os.replace(tmp_zip, KIT_ZIP_PATH)
        _last_kit_signature = signature
        _last_kit_plates = last_plate + 1
        _last_kit_parts = len(instances)
        _last_kit_bom = kit_bom

    return KIT_STL_PATH, KIT_3MF_PATH, KIT_ZIP_PATH, len(instances), (plate_x, plate_y, plate_z)

def app_version() -> str:
    """The version in app/VERSION (matches the top of CHANGELOG.md; "-dev" while that is still Unreleased).
    Read on each request, so updating the files without a restart still shows the right number."""
    try:
        return (APP_DIR / "VERSION").read_text(encoding="utf-8").strip() or "unknown"
    except OSError:
        return "unknown"


@app.get("/", response_class=HTMLResponse)
def index():
    with open(APP_DIR / "templates" / "index.html", "r", encoding="utf-8") as f:
        return f.read().replace("{{HF_VERSION}}", html.escape(app_version()))


@app.get("/api/version")
def get_version():
    return {"version": app_version()}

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
            group = "Other"
            # a generator can name itself with "// @title ..." and file itself with "// @group ..." near the top
            with open(f, "r", encoding="utf-8", errors="ignore") as fh:
                for _ in range(15):
                    line = fh.readline()
                    m = re.match(r'\s*//\s*@title\s+(.+?)\s*$', line)
                    if m:
                        clean_title = m.group(1)
                    m = re.match(r'\s*//\s*@group\s+(.+?)\s*$', line)
                    if m:
                        group = m.group(1)
            result.append({
                "filename": f.name,
                "title": clean_title,
                "group": group,
                "parameters": parse_scad_parameters(f)
            })
        except Exception as e:
            print(f"Error parsing {f.name}: {e}")
    return result

SECRET_PARAM_RE = re.compile(r"password|passphrase|secret|token", re.I)


def build_filename(gen_name: str, params: Dict[str, Any], custom_name: str = "") -> str:
    if custom_name.strip():
        safe = re.sub(r'[^a-zA-Z0-9_\-\.]', '_', custom_name.strip())
        return safe if safe.endswith(".stl") else f"{safe}.stl"
    base = re.sub(r'^\d+_', '', Path(gen_name).stem)
    summary_parts = [base]
    # never put secrets (a Wi-Fi password, say) in a file name: names end up in libraries, slicers and shares
    shown = [(k, v) for k, v in params.items() if not SECRET_PARAM_RE.search(str(k))]
    for k, v in shown[:4]:
        clean_v = str(v).replace("/", "-").replace(" ", "")
        summary_parts.append(f"{clean_v}")
    safe_summary = re.sub(r'[^a-zA-Z0-9_\-\.]', '_', "_".join(summary_parts))
    return f"{safe_summary}.stl"

@app.post("/api/logo")
async def upload_logo(request: Request):
    """Upload an SVG logo (raw request body). Stored by content hash; generators get it as logo_file."""
    import hashlib
    data = await request.body()
    if len(data) > 2_000_000:
        raise HTTPException(status_code=413, detail="Logo too big (2 MB max)")
    head = data[:4096].decode("utf-8", "ignore").lower()
    if "<svg" not in head:
        raise HTTPException(status_code=400, detail="That doesn't look like an SVG file")
    name = hashlib.sha256(data).hexdigest()[:16] + ".svg"
    LOGO_DIR.mkdir(parents=True, exist_ok=True)
    (LOGO_DIR / name).write_bytes(data)
    return {"logo_file": name}


@app.get("/api/logo/{name}")
def get_logo(name: str):
    if not LOGO_NAME_RE.match(name) or not (LOGO_DIR / name).is_file():
        raise HTTPException(status_code=404, detail="No such logo")
    return FileResponse(LOGO_DIR / name, media_type="image/svg+xml")


def preview_source(req: RenderRequest) -> Dict[str, Any]:
    """Everything that decides what a preview looks like (as it reads back from JSON)."""
    return json.loads(json.dumps({"generator": req.generator, "params": req.params, "bed": req.bed,
                                  "include_printed": req.include_printed, "profile": profile_key(),
                                  "scad_mtime": os.path.getmtime(resolve_generator(req.generator))}))


def snapshot_preview(req: RenderRequest, dest: Path):
    """Copies the current preview to dest if it was made from exactly these settings.
    Returns (color info, part names, shopping list), or None when the preview is of something else."""
    out_stl, source = OUTPUT_DIR / "preview.stl", preview_source(req)
    with _render_lock:
        meta = read_preview_colors()
        if (not out_stl.exists() or meta.get("stl_mtime") != os.path.getmtime(out_stl)
                or any(meta.get(k) != v for k, v in source.items())):
            return None
        shutil.copyfile(out_stl, dest)
        try:
            bom = json.loads(PREVIEW_BOM_PATH.read_text())
        except (OSError, ValueError):
            bom = []
        return meta, read_preview_part_names(), bom


@app.post("/api/render")
def render_model(req: RenderRequest):
    out_stl = OUTPUT_DIR / "preview.stl"
    source = preview_source(req)
    try:
        proc = run_openscad_to_file(req.generator, req.params, out_stl, track_as_preview=True, bed=req.bed)
    except RenderSuperseded:
        # 409 tells the browser a newer render replaced this one; it ignores the response
        raise HTTPException(status_code=409, detail="Superseded by a newer render")

    bom = parse_bom(proc.stderr + "\n" + proc.stdout)
    colors = parse_colors(proc.stderr + "\n" + proc.stdout)
    part_names = parse_part_names(proc.stderr + "\n" + proc.stdout)
    bed_info = getattr(proc, "bed_info", None)
    # printed hardware (a printed bolt and nut...) goes on the same plate, unless turned off; not for multi-color
    # parts, whose per-color renders have to line up with the preview
    tmp = None
    if req.include_printed and len(colors) <= 1 and printed_hardware_lines(bom):
        tris, part_names, bom = add_printed_hardware(read_stl_triangles(out_stl), part_names, bom)
        if tris is not None:
            bed_dims = parse_bed(req.bed)
            if bed_dims:
                new_tris, bed_info = arrange_on_bed(tris, *bed_dims)
                if new_tris is not None:
                    tris = new_tris
            tmp = out_stl.with_name(f".tmp_hw_{time.time_ns()}.stl")
            write_binary_stl(tmp, tris)
    with _render_lock:
        if os.stat(out_stl).st_mtime_ns != proc.landed:      # a newer preview landed meanwhile: it wins
            if tmp is not None:
                tmp.unlink()
            raise HTTPException(status_code=409, detail="Superseded by a newer render")
        if tmp is not None:
            os.replace(tmp, out_stl)
        # what this preview was made from, so Save to Library can tell whether it's still the part being asked for
        PREVIEW_COLORS_PATH.write_text(json.dumps({**source, "colors": colors, "stl_mtime": os.path.getmtime(out_stl)}))
        PREVIEW_PARTS_PATH.write_text(json.dumps(part_names))
        PREVIEW_BOM_PATH.write_text(json.dumps(bom))
    specs = []
    for line in (proc.stderr + "\n" + proc.stdout).splitlines():
        body = _echo_payload(line, "SPEC")
        if body is not None:
            specs.append(body)

    suggested_name = build_filename(req.generator, req.params, req.custom_name)
    return {
        "status": "ok",
        "preview_url": f"/api/preview.stl?t={os.path.getmtime(out_stl)}",
        "suggested_filename": suggested_name,
        "specs": "  |  ".join(specs),
        "bom": bom,
        "colors": colors,
        "bed": bed_info,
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

@app.get("/api/preview_color.stl")
def get_preview_color_stl(part: str):
    """One color of the current multi-color preview (e.g. the Text part of a tag), for the colored 3D view.
    Rendered on first request and cached until the next preview render."""
    meta = read_preview_colors()
    if part not in meta.get("colors", []):
        raise HTTPException(status_code=404, detail="The current preview has no such color part")
    stamp = str(int(meta.get("stl_mtime", 0) * 1000))
    out = OUTPUT_DIR / f"preview_color_{part}_{stamp}.stl"
    if not out.exists():
        for old in OUTPUT_DIR.glob(f"preview_color_{part}_*.stl"):
            try:
                old.unlink()
            except OSError:
                pass
        run_openscad_to_file(meta["generator"], {**meta["params"], "color_part": part}, out)
    return FileResponse(out, media_type="application/octet-stream")


@app.get("/api/preview.3mf")
def get_preview_3mf(download_name: str = "part.3mf", generator: str = "", settings: int = 0):
    """The current preview as a .3MF, with each separate body (e.g. wheel and tire) as its own object."""
    out_stl = OUTPUT_DIR / "preview.stl"
    if not out_stl.exists():
        raise HTTPException(status_code=404, detail="No model rendered yet")
    safe_name = re.sub(r'[^a-zA-Z0-9_\-\.]', '_', download_name) or "part.3mf"
    if not safe_name.lower().endswith(".3mf"):
        safe_name += ".3mf"
    out_3mf = OUTPUT_DIR / "preview.3mf"
    tmp = OUTPUT_DIR / f".tmp_{time.time_ns()}.3mf"
    try:
        write_split_3mf(tmp, out_stl, Path(safe_name).stem, read_preview_part_names(), generator=generator, print_settings=bool(settings))
        os.replace(tmp, out_3mf)
    finally:
        if tmp.exists():
            tmp.unlink()
    return FileResponse(out_3mf, media_type="application/vnd.ms-package.3dmanufacturing-3dmodel+xml", filename=safe_name)

@app.post("/api/save_to_library")
def save_to_library(req: RenderRequest):
    filename = build_filename(req.generator, req.params, req.custom_name)
    try:
        with tempfile.TemporaryDirectory(dir=OUTPUT_DIR, prefix=".save_") as tmp:
            # Save the part that was asked for: if the preview shows other settings, render these first
            stl = Path(tmp) / "part.stl"
            snap = snapshot_preview(req, stl)
            if snap is None:
                render_model(req)
                snap = snapshot_preview(req, stl)
            if snap is None:
                raise HTTPException(status_code=409, detail="Another render finished first. Try saving again.")
            colors_meta, part_names, bom = snap
            category = re.sub(r'^\d+_', '', Path(req.generator).stem).replace("_", " ").title()
            target_dir = LIBRARY_DIR / category
            target_dir.mkdir(parents=True, exist_ok=True)
            dest = target_dir / filename
            shutil.copyfile(stl, dest)
            # Hardware to buy? Save the shopping list next to the part.
            if any(e.get("kind") != "included" for e in bom):
                dest.with_name(dest.stem + "_Shopping_List.txt").write_text(bom_text(bom, f"{dest.stem}: shopping list"))
            # Several separate bodies (e.g. wheel + tire)? Also save a .3MF that keeps them as separate objects.
            dest_3mf = dest.with_suffix(".3mf")
            if write_split_3mf(dest_3mf, stl, dest.stem, part_names, colors_meta=colors_meta) > 1:
                return {"status": "saved", "path": f"{LIBRARY_DISPLAY_PATH}/{category}/{filename} (+ {dest_3mf.name} with separate objects)"}
            dest_3mf.unlink()
            return {"status": "saved", "path": f"{LIBRARY_DISPLAY_PATH}/{category}/{filename}"}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/api/render_kit")
def render_kit(req: KitRequest):
    if not req.items:
        raise HTTPException(status_code=400, detail="Kit cart is empty")
    kit_stl, _, _, total_parts, dims = pack_kit_meshes(req.items, req.spacing, req.print_settings, req.bed, req.include_printed)
    safe_name = re.sub(r'[^a-zA-Z0-9_\-]', '_', req.kit_name.strip() or "Hardware_Kit") + ".stl"
    return {
        "status": "ok",
        "preview_url": f"/api/kit_preview.stl?t={os.path.getmtime(kit_stl)}",
        "suggested_filename": safe_name,
        "total_parts": total_parts,
        "bom": _last_kit_bom,
        "plates": _last_kit_plates,
        "specs": f"Combined Build Plate Kit: {total_parts} Total Parts ({len(req.items)} Unique Types)  |  Footprint: {dims[0]:.1f} × {dims[1]:.1f} × {dims[2]:.1f} mm"
                 + (f"  |  {_last_kit_plates} plates" if _last_kit_plates > 1 else "")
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
        reuse = (_last_kit_signature == kit_signature(req.items, req.spacing, req.print_settings, req.bed, req.include_printed)
                 and KIT_STL_PATH.exists() and KIT_3MF_PATH.exists() and KIT_ZIP_PATH.exists())
    if reuse:
        kit_stl, kit_3mf, zip_path = KIT_STL_PATH, KIT_3MF_PATH, KIT_ZIP_PATH
        total_parts = _last_kit_parts
    else:
        kit_stl, kit_3mf, zip_path, total_parts, _ = pack_kit_meshes(req.items, req.spacing, req.print_settings, req.bed, req.include_printed)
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
    data = read_store(PRESETS_FILE)
    if data is None:
        data = _migrate_legacy_presets()
        write_store(PRESETS_FILE, data)
    return {k: _normalize_preset(v) for k, v in data.items() if isinstance(v, dict)}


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
        write_store(PRESETS_FILE, existing)
    return {"status": "ok", "name": preset["name"], "presets": existing}


@app.delete("/api/presets/{preset_name:path}")
def delete_preset_clean(preset_name: str):
    with _presets_lock:
        existing = _read_presets_disk()
        if preset_name in existing:
            del existing[preset_name]
            write_store(PRESETS_FILE, existing)
    return {"status": "ok", "presets": existing}



# ---------------------------------------------------------------------------
# Printer Profiles (fit calibration)
#   Stored in /output/printer_profiles.json as {"active": name, "profiles": {name: profile}}.
#   A profile holds the per-side gaps (mm) read off the calibration test print in Gauges & Jigs:
#   snug = tightest hole the peg stays in, free = first hole it spins freely in.
#   The browser applies them to every setting tagged @fit(...) in the generators.
# ---------------------------------------------------------------------------
_profiles_lock = threading.Lock()


def _read_profiles() -> Dict[str, Any]:
    data = read_store(PROFILES_FILE)
    if data is None or not isinstance(data.get("profiles"), dict):
        return {"active": None, "profiles": {}}
    if data.get("active") not in data["profiles"]:
        data["active"] = None
    return data


@app.get("/api/printer_profiles")
def get_printer_profiles():
    with _profiles_lock:
        return _read_profiles()


@app.post("/api/printer_profiles")
async def save_printer_profile(request: Request):
    body = await request.json()
    if not isinstance(body, dict):
        raise HTTPException(status_code=400, detail="Profile must be a JSON object")
    name = str(body.get("name", "")).strip()[:60]
    if not name:
        raise HTTPException(status_code=400, detail="Give the profile a name (e.g. P1S PLA)")
    try:
        snug = round(float(body.get("snug")), 3)
        free = round(float(body.get("free")), 3)
    except (TypeError, ValueError):
        raise HTTPException(status_code=400, detail="Pick the snug and free holes")
    if not (0 <= snug <= 1 and 0 <= free <= 1):
        raise HTTPException(status_code=400, detail="Gaps must be between 0 and 1 mm")
    if free <= snug:
        raise HTTPException(status_code=400, detail="The free hole must be looser than the snug hole")
    profile = {"name": name, "snug": snug, "free": free,
               "notes": str(body.get("notes", "")).strip()[:200],
               "updated": time.strftime("%Y-%m-%d")}
    # build volume (optional): printer model + bed width / depth / height in mm
    try:
        bw, bd, bh = (float(body.get(k) or 0) for k in ("bed_w", "bed_d", "bed_h"))
    except (TypeError, ValueError):
        raise HTTPException(status_code=400, detail="Bed size must be numbers in mm")
    if bw or bd or bh:
        if not (40 <= bw <= 2000 and 40 <= bd <= 2000 and 20 <= bh <= 2000):
            raise HTTPException(status_code=400, detail="Bed size must be 40-2000 mm wide and deep, 20-2000 mm tall")
        profile.update(bed_w=round(bw, 1), bed_d=round(bd, 1), bed_h=round(bh, 1),
                       printer=str(body.get("printer", "")).strip()[:80])
    # nozzle and material (optional): only used for the recommended print settings in the .3MF
    try:
        nozzle = float(body.get("nozzle") or 0)
    except (TypeError, ValueError):
        raise HTTPException(status_code=400, detail="Pick a nozzle size from the list")
    material = str(body.get("material") or "")
    if nozzle and nozzle not in NOZZLES:
        raise HTTPException(status_code=400, detail="Pick a nozzle size from the list")
    if material and material not in MATERIALS:
        raise HTTPException(status_code=400, detail="Pick a material from the list")
    if nozzle:
        profile["nozzle"] = nozzle
    if material:
        profile["material"] = material
    old_name = str(body.get("old_name", "")).strip()
    with _profiles_lock:
        data = _read_profiles()
        if old_name and old_name != name and old_name in data["profiles"]:
            del data["profiles"][old_name]
            if data["active"] == old_name:
                data["active"] = name
        data["profiles"][name] = profile
        if body.get("make_active", True):
            data["active"] = name
        write_store(PROFILES_FILE, data)
    return data


@app.post("/api/printer_profiles/active")
async def set_active_printer_profile(request: Request):
    body = await request.json()
    name = (body or {}).get("name") or None
    with _profiles_lock:
        data = _read_profiles()
        if name is not None and name not in data["profiles"]:
            raise HTTPException(status_code=404, detail="No such profile")
        data["active"] = name
        write_store(PROFILES_FILE, data)
    return data


@app.delete("/api/printer_profiles/{name:path}")
def delete_printer_profile(name: str):
    with _profiles_lock:
        data = _read_profiles()
        data["profiles"].pop(name, None)
        if data["active"] == name:
            data["active"] = None
        write_store(PROFILES_FILE, data)
    return data



# ---------------------------------------------------------------------------
# Favorite (starred) generators, stored in /output/ui_prefs.json so they follow you to any browser
# ---------------------------------------------------------------------------
_prefs_lock = threading.Lock()


def _read_prefs() -> Dict[str, Any]:
    return read_store(UI_PREFS_FILE) or {}


@app.get("/api/favorites")
def get_favorites():
    with _prefs_lock:
        fav = _read_prefs().get("favorites", [])
    return {"favorites": [f for f in fav if isinstance(f, str)]}


@app.post("/api/favorites")
async def set_favorites(request: Request):
    body = await request.json()
    fav = body.get("favorites", []) if isinstance(body, dict) else []
    fav = [f for f in fav if isinstance(f, str) and re.fullmatch(r"[A-Za-z0-9_\-]+\.scad", f)][:100]
    with _prefs_lock:
        data = _read_prefs()
        data["favorites"] = fav
        write_store(UI_PREFS_FILE, data)
    return {"favorites": fav}



# A few simple UI preferences kept on the server (shared across browsers), e.g. the print-settings checkbox
@app.get("/api/prefs")
def get_prefs():
    with _prefs_lock:
        d = _read_prefs()
    return _prefs_out(d)


SLICERS = ("orca", "bambu", "download")

def _prefs_out(d):
    color = d.get("model_color", "")
    return {"print_settings_in_3mf": bool(d.get("print_settings_in_3mf", False)),
            "include_printed_hardware": bool(d.get("include_printed_hardware", True)),
            "slicer": d.get("slicer") if d.get("slicer") in SLICERS else "orca",
            "theme": "light" if d.get("theme") == "light" else "dark",
            "model_color": color if re.fullmatch(r"#[0-9a-fA-F]{6}", color or "") else "#3b82f6"}


@app.post("/api/prefs")
async def set_prefs(request: Request):
    body = await request.json()
    with _prefs_lock:
        d = _read_prefs()
        if isinstance(body, dict) and "print_settings_in_3mf" in body:
            d["print_settings_in_3mf"] = bool(body["print_settings_in_3mf"])
        if isinstance(body, dict) and "include_printed_hardware" in body:
            d["include_printed_hardware"] = bool(body["include_printed_hardware"])
        if isinstance(body, dict) and body.get("slicer") in SLICERS:
            d["slicer"] = body["slicer"]
        if isinstance(body, dict) and body.get("theme") in ("dark", "light"):
            d["theme"] = body["theme"]
        if isinstance(body, dict) and re.fullmatch(r"#[0-9a-fA-F]{6}", str(body.get("model_color", ""))):
            d["model_color"] = body["model_color"]
        write_store(UI_PREFS_FILE, d)
    return _prefs_out(d)
