
function getActiveGeneratorFilename() {
  if (typeof currentGenerator !== "undefined" && currentGenerator && currentGenerator.filename) {
    return currentGenerator.filename;
  }
  var sel = document.getElementById("generator-select");
  if (!sel) return "";
  var v = String(sel.value || "");
  if (v.indexOf(".scad") !== -1) return v;
  if (typeof generators !== "undefined" && Array.isArray(generators)) {
    var idx = parseInt(v, 10);
    if (!isNaN(idx) && generators[idx] && generators[idx].filename) {
      return generators[idx].filename;
    }
  }
  var opt = sel.options[sel.selectedIndex];
  var txt = opt ? (opt.textContent || "").toLowerCase() : "";
  if (txt.indexOf("box") !== -1 || txt.indexOf("organizer") !== -1) return "06_boxes_organizers.scad";
  if (txt.indexOf("fastener") !== -1) return "01_fasteners.scad";
  if (txt.indexOf("spacer") !== -1 || txt.indexOf("standoff") !== -1) return "04_spacers_standoffs.scad";
  if (txt.indexOf("clamp") !== -1) return "07_clamps_mounts.scad";
  if (txt.indexOf("bracket") !== -1) return "08_brackets_joinery.scad";
  if (txt.indexOf("knob") !== -1) return "09_knobs_handles.scad";
  if (txt.indexOf("enclosure") !== -1) return "10_enclosures_plates.scad";
  if (txt.indexOf("gauge") !== -1 || txt.indexOf("jig") !== -1) return "11_gauges_jigs.scad";
  if (txt.indexOf("gasket") !== -1 || txt.indexOf("seal") !== -1) return "12_gaskets_seals.scad";
  return v;
}

// ============================================================================
// HARDWARE FORGE — 9-CATEGORY 2D VISUAL DESIGNER & 3D MULTI-COLOR LID SUITE
// ============================================================================

var lidPreviewColors = {
  box: "#1e293b",
  frame: "#f59e0b",
  text: "#38bdf8"
};

var boxLayoutState = {
  innerW: 95.2,
  innerD: 65.2,
  divT: 1.6,
  colWidths: [30, 30, 32],
  colRows: [[31.8, 31.8], [31.8, 31.8], [31.8, 31.8]],
  selectedCol: 0,
  dragging: null,
  lastColsParam: -1,
  lastRowsParam: -1
};

var lidState = {
  mode: "debossed",
  line1: "M5 HARDWARE",
  line2: "",
  font: "Liberation Sans:style=Bold",
  size: 10.0,
  frame: "rounded_box",
  depth: 0.6,
  textX: 0.0,
  textY: 0.0,
  marginX: 8.0,
  marginY: 8.0
};

var lidDragState = null;
var lidHitBoxes = {
  scale: 1, ox: 0, oy: 0, drawW: 100, drawD: 70, boxW: 100, boxD: 70,
  textRect: null, textHandle: null, frameRightHandle: null, frameBottomHandle: null
};

function ensureDesignerCard() {
  var card = document.getElementById("box-designer-card");
  if (!card) {
    var paramsCont = document.getElementById("params-container");
    if (paramsCont && paramsCont.parentNode) {
      card = document.createElement("div");
      card.id = "box-designer-card";
      card.style.cssText = "margin:10px 18px 4px 18px; padding:10px 12px; background:rgba(15, 23, 42, 0.94); border:1px solid #3b82f6; border-radius:6px; font-size:0.75rem; color:#dbeafe; display:none; box-shadow:0 4px 12px rgba(0,0,0,0.35);";
      paramsCont.parentNode.insertBefore(card, paramsCont);
    }
  }
  return card;
}

function ensureParamInputExists(paramName, defaultVal) {
  var el = document.querySelector('[data-param="' + paramName + '"]');
  if (!el) {
    var cont = document.getElementById("params-container");
    if (cont) {
      el = document.createElement("input");
      el.type = "hidden";
      el.setAttribute("data-param", paramName);
      el.value = String(defaultVal);
      cont.appendChild(el);
    }
  }
  return el;
}

function setParamFromVisual(paramName, val) {
  var el = ensureParamInputExists(paramName, val);
  if (!el) return;
  if (el.tagName === "SELECT") {
    var matchOpt = Array.from(el.options).find(function(o) { return String(o.value) === String(val); });
    if (matchOpt) {
      el.value = String(val);
      var custWrap = document.getElementById("custom-wrap-" + paramName);
      if (custWrap) custWrap.style.display = "none";
    } else {
      var custOpt = Array.from(el.options).find(function(o) { return o.value === "__custom__"; });
      if (custOpt) {
        el.value = "__custom__";
        var custWrap2 = document.getElementById("custom-wrap-" + paramName);
        if (custWrap2) custWrap2.style.display = "flex";
        var custInp = document.querySelector('[data-custom-for="' + paramName + '"]');
        if (custInp) {
          custInp.value = String(val);
          var unitSel = document.querySelector('[data-unit-for="' + paramName + '"]');
          if (unitSel) unitSel.value = "mm";
        }
      }
    }
  } else {
    el.value = String(val);
  }
  if (typeof updateVisibility === "function") updateVisibility();
  updateMaster2DDesigner(false);
  var autoChk = document.getElementById("auto-render");
  if (autoChk && autoChk.checked && typeof renderPart === "function") {
    clearTimeout(window.renderTimeout);
    window.renderTimeout = setTimeout(function() { renderPart(); }, 220);
  }
}

// Called by index.html whenever any setting changes: keep the visual panel in step right away
// (previously it only refreshed after a render finished).
function initOrSyncVisualHelpers() {
  updateMaster2DDesigner(false);
}

function updateMaster2DDesigner(forceReset) {
  if (forceReset && typeof refreshPresetDropdownForCurrentCategory === "function") {
    refreshPresetDropdownForCurrentCategory();
  }
  var card = ensureDesignerCard();
  var fname = getActiveGeneratorFilename();
  if (!card || !fname) return;
  var vals = (typeof collectParams === "function") ? collectParams() : {};

  if (fname === "06_boxes_organizers.scad") {
    initOrSyncBoxDesigner(Boolean(forceReset));
  } else {
    clearMultiColor3DOverlays();
    var m = findMainStlMeshInScene();
    if (m && m.material) m.material.color.set(0x3b82f6);

    if (fname === "01_fasteners.scad") {
      renderFastener2D(card, vals);
    } else if (fname === "03_wheels_pulleys.scad") {
      renderWheel2D(card, vals);
    } else if (fname === "04_spacers_standoffs.scad") {
      renderSpacer2D(card, vals);
    } else if (fname === "07_clamps_mounts.scad") {
      renderClamp2D(card, vals);
    } else if (fname === "08_brackets_joinery.scad") {
      renderBracket2D(card, vals);
    } else if (fname === "09_knobs_handles.scad") {
      renderKnob2D(card, vals);
    } else if (fname === "10_enclosures_plates.scad") {
      renderEnclosure2D(card, vals);
    } else if (fname === "11_gauges_jigs.scad") {
      renderGauge2D(card, vals);
    } else if (fname === "12_gaskets_seals.scad") {
      renderGasket2D(card, vals);
    } else {
      card.style.display = "none";
    }
    addExactBoxesToVisualSliders(card);
  }
}

// Put a small number box beside every slider in a visual designer panel, so a value can be typed
// exactly as well as dragged. The box applies on Enter / leaving the box (the panel redraws on change).
function addExactBoxesToVisualSliders(card) {
  if (!card) return;
  card.querySelectorAll('input[type="range"]').forEach(function(rng) {
    if (rng.dataset.exactBox === "1") return;
    var handler = rng.getAttribute("oninput") || "";
    if (handler.indexOf("this.value") < 0) return;
    rng.dataset.exactBox = "1";
    var box = document.createElement("input");
    box.type = "number";
    box.step = "any";
    box.value = rng.value;
    box.title = "Type an exact value (mm), then press Enter";
    box.className = "visual-exact-box";
    box.style.cssText = "width:58px; padding:2px 4px; font-size:0.73rem; text-align:right; margin-left:4px;";
    var apply = new Function("value", handler.replace(/this\.value/g, "value"));
    box.addEventListener("change", function() { if (box.value !== "" && !isNaN(Number(box.value))) apply(box.value); });
    box.addEventListener("keydown", function(e) { if (e.key === "Enter") box.blur(); });
    var row = document.createElement("div");
    row.style.cssText = "display:flex; align-items:center;";
    rng.parentNode.insertBefore(row, rng);
    rng.style.flex = "1";
    rng.style.width = "auto";
    row.appendChild(rng);
    row.appendChild(box);
  });
}


// ============================================================================
// WHEELS, TIRES & PULLEYS: to-scale cross-section (cut through the center)
// Mirrors the sizing rules in 03_wheels_pulleys.scad, including the caps that keep a solid ring.
// ============================================================================
function renderWheel2D(card, vals) {
  card.style.display = "block";
  var type = vals.wheel_type || "tire_wheel";
  var hub = vals.hub_type || "plain";
  var f1 = function(x) { return (Math.round(x * 10 + 1e-9) / 10).toFixed(1); };
  var num = function(k, d) { var v = parseFloat(vals[k]); return isNaN(v) ? d : v; };
  var axle = num("axle_d", 8);
  var bt = {"608": [8, 22, 7], "625": [5, 16, 5], "623": [3, 10, 4], "688": [8, 16, 5], "MR105": [5, 10, 4], "6000": [10, 26, 8], "6001": [12, 28, 8]};
  var B = bt[vals.bearing] || bt["608"];
  var teeth = num("gt2_teeth", 20);
  var gt2OD = teeth * 2 / Math.PI - 0.508;
  var OD = (type === "gt2") ? gt2OD : num("wheel_od", 50);
  var W = (type === "gt2") ? num("gt2_belt_width", 6) + 1.5 : num("wheel_width", 15);
  var bushOD = axle * 2 + 1.5;
  var holeR = (hub === "bearing") ? (B[1] + num("bearing_fit", 0.1)) / 2 : (hub === "bushing") ? (bushOD - 0.1) / 2 : (axle + 0.3) / 2;
  var WALL = (type === "gt2") ? 2.5 : num("min_wall", 3);
  var hubMin = 2 * (holeR + WALL);
  var nBear = (hub === "bearing") ? ((String(vals.bearing_count) === "2" && W >= 2 * B[2] + 1) ? 2 : 1) : 0;
  var warn = [];
  var tireSet = num("tire_thickness", 5), tireMax = OD / 2 - holeR - WALL;
  var TT = Math.max(1.5, Math.min(tireSet, tireMax));
  if (type === "tire_wheel" && tireSet > TT + 1e-6) warn.push("A " + tireSet + " mm tire is too thick for this wheel and center: using " + f1(TT) + " mm so a " + WALL + " mm solid wall stays around the center.");
  var vSet = num("v_depth", 3);
  var VD = Math.max(0.8, Math.min(vSet, W / 2 - 0.8, OD / 2 - holeR - WALL));
  if (type === "v_groove" && vSet > VD + 1e-6) warn.push("A " + vSet + " mm groove doesn't fit: using " + f1(VD) + " mm.");
  var belt = num("belt_d", 4), beltRoot = OD / 2 - belt * 0.7 - 0.2;
  if (type === "round_belt" && (beltRoot - holeR < WALL || W < belt + 1.6)) warn.push("A " + belt + " mm belt is too big for this pulley and center.");
  var floorR = (type === "gt2") ? gt2OD / 2 - 0.8 : (type === "v_groove") ? OD / 2 - VD : (type === "round_belt") ? beltRoot : OD / 2 - TT;
  if (hubMin > 2 * floorR + 1e-6) warn.push("The center (needs Ø" + f1(hubMin) + " mm with a " + WALL + " mm wall) is too big for this wheel (room for Ø" + f1(2 * floorR) + " mm).");
  var wallLeft = floorR - holeR;

  var rimR = OD / 2 - TT, lipW = 1.5, lipH = Math.min(1.5, TT * 0.4);
  var bossH = (hub === "set_screw") ? Math.max(6, (String(vals.set_screw) === "4" ? 7 : 5.5) + 2) : 0;
  var bossD = axle + 2 * ((String(vals.set_screw) === "4" ? 3.2 : 2.4) + 0.6 + 2.2);
  var flH = (type === "gt2") ? 1.2 : 0;                       // GT2 flanges
  var Htot = bossH + (type === "gt2" ? 1.2 + W - 1.5 + 0.5 + 2.4 : W);

  // drawing
  var SW = 380, SH = 170, maxR = Math.max(OD / 2 + (type === "gt2" ? 1.6 : 0), bossD / 2);
  var sc = Math.min((SW - 70) / (2 * maxR), (SH - 46) / Htot);
  var cx = SW / 2 - 18, by = SH - 22;                         // axis x, bed y
  var X = function(r) { return cx + r * sc; }, Y = function(z) { return by - z * sc; };
  var rect = function(r0, r1, z0, z1, fill) { return '<rect x="' + X(r0) + '" y="' + Y(z1) + '" width="' + ((r1 - r0) * sc) + '" height="' + ((z1 - z0) * sc) + '" fill="' + fill + '"/>'; };
  var both = function(r0, r1, z0, z1, fill) { return rect(r0, r1, z0, z1, fill) + rect(-r1, -r0, z0, z1, fill); };
  var body = "#64748b", hole = "#0b1220", svg = '<svg viewBox="0 0 ' + SW + ' ' + SH + '" style="width:100%; height:auto; background:#0b1220; border-radius:4px;">';
  var z0 = bossH;
  if (bossH > 0) svg += rect(-bossD / 2, bossD / 2, 0, bossH, body);
  if (type === "tire_wheel") {
    svg += rect(-rimR, rimR, z0, z0 + W, body);
    svg += both(rimR, rimR + lipH, z0, z0 + lipW, body) + both(rimR, rimR + lipH, z0 + W - lipW, z0 + W, body);
    svg += both(rimR, OD / 2, z0 + lipW + 0.15, z0 + W - lipW - 0.15, "#f59e0b");
  } else if (type === "gt2") {
    var fo = OD / 2 + 1.6;
    svg += rect(-fo, fo, z0, z0 + 1.2, body);
    svg += rect(-OD / 2, OD / 2, z0 + 1.2, z0 + 1.2 + W - 1.5 + 0.5, body);
    svg += '<polygon points="' + X(-OD / 2 + 0.8) + ',' + Y(z0 + 1.2 + W - 1) + ' ' + X(OD / 2 - 0.8) + ',' + Y(z0 + 1.2 + W - 1) + ' ' + X(fo) + ',' + Y(z0 + Htot - bossH) + ' ' + X(-fo) + ',' + Y(z0 + Htot - bossH) + '" fill="' + body + '"/>';
    for (var t = -1; t <= 1; t += 2) svg += '<rect x="' + Math.min(X(t * OD / 2), X(t * (OD / 2 - 0.76))) + '" y="' + Y(z0 + 1.2 + W - 1) + '" width="' + (0.76 * sc) + '" height="' + ((W - 1) * sc) + '" fill="#94a3b8" opacity="0.6"/>';
  } else {
    svg += rect(-OD / 2, OD / 2, z0, z0 + W, body);
    if (type === "v_groove") {
      for (var sgn = -1; sgn <= 1; sgn += 2)
        svg += '<polygon points="' + X(sgn * OD / 2) + ',' + Y(z0 + W / 2 - VD) + ' ' + X(sgn * (OD / 2 - VD)) + ',' + Y(z0 + W / 2) + ' ' + X(sgn * OD / 2) + ',' + Y(z0 + W / 2 + VD) + '" fill="' + hole + '"/>';
    } else {
      for (var sg = -1; sg <= 1; sg += 2) svg += '<circle cx="' + X(sg * (OD / 2 - belt * 0.2)) + '" cy="' + Y(z0 + W / 2) + '" r="' + ((belt / 2 + 0.2) * sc) + '" fill="' + hole + '"/>';
    }
  }
  // center
  var Hb = Htot;
  var centerTxt;
  if (hub === "bearing") {
    var po = (B[1] + num("bearing_fit", 0.1)) / 2;
    svg += rect(-po, po, z0, z0 + B[2], hole) + rect(-(B[0] + 1) / 2, (B[0] + 1) / 2, 0, Hb, hole);
    svg += rect(-po + 0.4, po - 0.4, z0 + 0.2, z0 + B[2] - 0.2, "#38bdf8");
    if (nBear === 2) svg += rect(-po, po, z0 + W - B[2], z0 + W, hole) + rect(-po + 0.4, po - 0.4, z0 + W - B[2] + 0.2, z0 + W - 0.2, "#38bdf8");
    centerTxt = nBear + "× " + (vals.bearing || "608") + " bearing (blue)";
  } else if (hub === "bushing") {
    svg += rect(-(bushOD - 0.1) / 2, (bushOD - 0.1) / 2, 0, Hb, hole);
    centerTxt = "Bushing pocket Ø" + (bushOD - 0.1).toFixed(1) + " mm";
  } else {
    svg += rect(-(axle + 0.3) / 2, (axle + 0.3) / 2, 0, Hb, hole);
    centerTxt = "Ø" + (axle + 0.3).toFixed(1) + " mm axle hole" + (hub === "set_screw" ? " + set screw boss" : "");
  }
  // dimensions
  var dimH = function(r0, r1, y, label, color) {
    return '<line x1="' + X(r0) + '" y1="' + y + '" x2="' + X(r1) + '" y2="' + y + '" stroke="' + color + '"/>' +
      '<line x1="' + X(r0) + '" y1="' + (y - 4) + '" x2="' + X(r0) + '" y2="' + (y + 4) + '" stroke="' + color + '"/>' +
      '<line x1="' + X(r1) + '" y1="' + (y - 4) + '" x2="' + X(r1) + '" y2="' + (y + 4) + '" stroke="' + color + '"/>' +
      '<text x="' + X((r0 + r1) / 2) + '" y="' + (y - 4) + '" fill="' + color + '" font-size="10" text-anchor="middle" font-family="sans-serif">' + label + '</text>';
  };
  svg += dimH(-OD / 2, OD / 2, Y(Htot) - 8, (type === "tire_wheel" ? "Outside of tire Ø" : "Outside Ø") + OD.toFixed(1) + " mm", "#fcd34d");
  if (type === "tire_wheel") svg += dimH(-rimR, rimR, by + 16, "Rim Ø" + (2 * rimR).toFixed(1) + " mm  •  tire " + f1(TT) + " mm (orange)", "#fdba74");
  if (wallLeft > 0) {
    var wy = Y(z0 + W * 0.5);
    var wc = (wallLeft < WALL - 1e-6) ? "#f87171" : "#4ade80";
    svg += '<line x1="' + X(holeR) + '" y1="' + wy + '" x2="' + X(floorR) + '" y2="' + wy + '" stroke="' + wc + '" stroke-width="1.5"/>' +
           '<line x1="' + X(holeR) + '" y1="' + (wy - 4) + '" x2="' + X(holeR) + '" y2="' + (wy + 4) + '" stroke="' + wc + '"/>' +
           '<line x1="' + X(floorR) + '" y1="' + (wy - 4) + '" x2="' + X(floorR) + '" y2="' + (wy + 4) + '" stroke="' + wc + '"/>' +
           '<text x="' + X((holeR + floorR) / 2) + '" y="' + (wy - 5) + '" fill="' + wc + '" font-size="10" font-weight="bold" text-anchor="middle" font-family="sans-serif" stroke="#0b1220" stroke-width="3" paint-order="stroke">wall ' + f1(wallLeft) + '</text>';
  }
  var xr = X(maxR) + 10;
  svg += '<line x1="' + xr + '" y1="' + Y(z0) + '" x2="' + xr + '" y2="' + Y(z0 + W) + '" stroke="#93c5fd"/>' +
         '<text x="' + (xr + 4) + '" y="' + (Y(z0 + W / 2) + 3) + '" fill="#93c5fd" font-size="10" font-family="sans-serif">' + W.toFixed(1) + ' mm</text>';
  svg += '<line x1="' + X(-maxR) + '" y1="' + by + '" x2="' + X(maxR) + '" y2="' + by + '" stroke="#16a34a" stroke-width="1.5"/>';
  svg += '</svg>';

  var title = (type === "gt2") ? ("GT2 Pulley " + teeth + "T") : (type === "v_groove") ? "V-Groove Wheel" : (type === "round_belt") ? "Round-Belt Pulley" : "Tire Wheel";
  var slider = function(label, key, min, max, step, val, color) {
    return '<div style="display:flex; align-items:center; gap:6px; margin-bottom:3px;"><span style="font-size:0.72rem; color:' + color + '; width:125px;">' + label + ': <strong>' + val + '</strong></span><input type="range" min="' + min + '" max="' + max + '" step="' + step + '" value="' + val + '" style="flex:1; accent-color:' + color + ';" oninput="setParamFromVisual(\'' + key + '\', this.value)"></div>';
  };
  var html = '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 ' + title + ' — cross-section through the center</strong></div>' + svg +
    '<div style="font-size:0.7rem; color:#cbd5e1; margin:4px 0;">Center: ' + centerTxt + ' &nbsp;|&nbsp; <span style="color:#4ade80;">wall</span> = solid plastic from the hole to the ' + (type === "tire_wheel" ? "tire" : type === "gt2" ? "teeth" : "groove") + ' (minimum ' + WALL + ' mm' + (type === "gt2" ? "" : ", set under Center / Hub") + ') &nbsp;|&nbsp; green line = build plate' +
    (type === "tire_wheel" ? ' &nbsp;|&nbsp; thickest tire that fits: <strong>' + f1(Math.max(1.5, tireMax)) + ' mm</strong>' : '') + '</div>';
  if (warn.length) html += '<div style="font-size:0.72rem; color:#f87171; margin-bottom:4px;">⚠️ ' + warn.join("<br>⚠️ ") + '</div>';
  if (type === "gt2") {
    html += slider("Teeth", "gt2_teeth", 12, 80, 1, teeth, "#93c5fd");
  } else {
    html += slider("Outside Ø (mm)", "wheel_od", 15, 120, 1, num("wheel_od", 50), "#fcd34d");
    html += slider("Width (mm)", "wheel_width", 4, 40, 1, num("wheel_width", 15), "#93c5fd");
  }
  if (type === "tire_wheel") html += slider("Tire thickness (mm)", "tire_thickness", 1.5, 12, 0.5, tireSet, "#fdba74");
  if (type === "v_groove") html += slider("Groove depth (mm)", "v_depth", 0.8, 8, 0.1, vSet, "#cbd5e1");
  if (type === "round_belt") html += slider("Belt Ø (mm)", "belt_d", 1.5, 8, 0.5, belt, "#cbd5e1");
  if (hub !== "bearing") html += slider("Axle / shaft Ø (mm)", "axle_d", 2, 16, 0.5, axle, "#cbd5e1");
  card.innerHTML = html;
}

// ============================================================================
// 1. BOXES & ORGANIZERS: 2D CUBBY + 2D/3D MULTI-COLOR LID DESIGNER
// ============================================================================
function hideRedundantLidSidebarControls() {
  var lidParams = [
    "lid_label_mode", "lid_text_line1", "lid_text_line2",
    "lid_font", "lid_text_size", "lid_frame_style", "inlay_depth",
    "lid_text_x", "lid_text_y", "lid_frame_margin_x", "lid_frame_margin_y",
    "layout_spec", "drawer_slot_spec"
  ];
  lidParams.forEach(function(k) {
    var w = document.getElementById("wrap-" + k);
    if (w) {
      w.style.display = "none";
      var grp = w.closest(".param-group");
      if (grp && grp.textContent.indexOf("Multi-Color Lid Text") !== -1) {
        grp.style.display = "none";
      }
    }
  });
}

function initOrSyncBoxDesigner(forceReset) {
  var card = ensureDesignerCard();
  if (!card) return;
  card.style.display = "block";
  hideRedundantLidSidebarControls();

  var vals = collectParams();
  var W = parseFloat(vals.outer_width) || 100;
  var D = parseFloat(vals.outer_depth) || 70;
  var T = parseFloat(vals.wall_thick) || 2.4;
  var divT = parseFloat(vals.divider_thick) || 1.6;
  var targetCols = Math.max(1, Math.round(parseFloat(vals.cols) || 3));
  var defaultRows = Math.max(1, Math.round(parseFloat(vals.rows) || 2));

  boxLayoutState.innerW = Math.max(10, W - 2 * T);
  boxLayoutState.innerD = Math.max(10, D - 2 * T);
  boxLayoutState.divT = divT;

  var colsChanged = (targetCols !== boxLayoutState.lastColsParam);
  var rowsChanged = (defaultRows !== boxLayoutState.lastRowsParam);

  if (!window.isRestoringPreset && (forceReset || boxLayoutState.colWidths.length !== targetCols || colsChanged || rowsChanged)) {
    boxLayoutState.lastColsParam = targetCols;
    boxLayoutState.lastRowsParam = defaultRows;
    var availW = Math.max(targetCols * 4, boxLayoutState.innerW - (targetCols - 1) * divT);
    var eqW = +(availW / targetCols).toFixed(1);
    boxLayoutState.colWidths = Array(targetCols).fill(eqW);
    boxLayoutState.colRows = [];
    for (var c = 0; c < targetCols; c++) {
      var availD = Math.max(defaultRows * 4, boxLayoutState.innerD - (defaultRows - 1) * divT);
      var eqD = +(availD / defaultRows).toFixed(1);
      boxLayoutState.colRows.push(Array(defaultRows).fill(eqD));
    }
    if (boxLayoutState.selectedCol >= targetCols) boxLayoutState.selectedCol = 0;
  }

  rebalanceBoxRemainders();
  renderBoxDesignerUI();
  syncLayoutSpecToInput(false);
  pushLidStateToDOM();
}

function rebalanceBoxRemainders() {
  var cNum = boxLayoutState.colWidths.length;
  var divT = boxLayoutState.divT;
  var availW = Math.max(cNum * 4, boxLayoutState.innerW - (cNum - 1) * divT);
  var minCell = 4.0;

  if (cNum === 1) {
    boxLayoutState.colWidths[0] = +availW.toFixed(1);
  } else {
    var sumFirst = 0;
    for (var i = 0; i < cNum - 1; i++) {
      boxLayoutState.colWidths[i] = Math.max(minCell, +boxLayoutState.colWidths[i] || minCell);
      sumFirst += boxLayoutState.colWidths[i];
    }
    var maxFirst = availW - minCell;
    if (sumFirst > maxFirst && sumFirst > 0) {
      var scale = maxFirst / sumFirst;
      sumFirst = 0;
      for (var j = 0; j < cNum - 1; j++) {
        boxLayoutState.colWidths[j] = +(boxLayoutState.colWidths[j] * scale).toFixed(1);
        sumFirst += boxLayoutState.colWidths[j];
      }
    }
    boxLayoutState.colWidths[cNum - 1] = +(availW - sumFirst).toFixed(1);
  }

  for (var c = 0; c < cNum; c++) {
    var rList = boxLayoutState.colRows[c];
    var rNum = rList.length;
    var availD = Math.max(rNum * 4, boxLayoutState.innerD - (rNum - 1) * divT);
    if (rNum === 1) {
      rList[0] = +availD.toFixed(1);
    } else {
      var sumR = 0;
      for (var r = 0; r < rNum - 1; r++) {
        rList[r] = Math.max(minCell, +rList[r] || minCell);
        sumR += rList[r];
      }
      var maxR = availD - minCell;
      if (sumR > maxR && sumR > 0) {
        var scaleR = maxR / sumR;
        sumR = 0;
        for (var r2 = 0; r2 < rNum - 1; r2++) {
          rList[r2] = +(rList[r2] * scaleR).toFixed(1);
          sumR += rList[r2];
        }
      }
      rList[rNum - 1] = +(availD - sumR).toFixed(1);
    }
  }
}

function syncLayoutSpecToInput(triggerRender) {
  var inp = ensureParamInputExists("layout_spec", "");
  if (!inp) return;
  var parts = [];
  for (var c = 0; c < boxLayoutState.colWidths.length; c++) {
    var w = boxLayoutState.colWidths[c].toFixed(1);
    var rStr = boxLayoutState.colRows[c].map(function(v) { return v.toFixed(1); }).join(",");
    parts.push(w + ":" + rStr);
  }
  inp.value = parts.join("|");
  if (triggerRender && document.getElementById("auto-render") && document.getElementById("auto-render").checked) {
    clearTimeout(window.renderTimeout);
    window.renderTimeout = setTimeout(function() { renderPart(); }, 200);
  }
}

function setColWidthFromSlider(colIdx, newVal) {
  var cNum = boxLayoutState.colWidths.length;
  if (colIdx >= cNum - 1) return;
  var availW = Math.max(cNum * 4, boxLayoutState.innerW - (cNum - 1) * boxLayoutState.divT);
  var otherSum = 0;
  for (var i = 0; i < cNum - 1; i++) if (i !== colIdx) otherSum += boxLayoutState.colWidths[i];
  var maxAllowed = Math.max(4.0, availW - otherSum - 4.0);
  boxLayoutState.colWidths[colIdx] = Math.min(maxAllowed, Math.max(4.0, parseFloat(newVal) || 4.0));
  rebalanceBoxRemainders();
  renderBoxDesignerUI();
  syncLayoutSpecToInput(true);
}

function setRowDepthFromSlider(colIdx, rowIdx, newVal) {
  var rList = boxLayoutState.colRows[colIdx];
  var rNum = rList.length;
  if (rowIdx >= rNum - 1) return;
  var availD = Math.max(rNum * 4, boxLayoutState.innerD - (rNum - 1) * boxLayoutState.divT);
  var otherSum = 0;
  for (var i = 0; i < rNum - 1; i++) if (i !== rowIdx) otherSum += rList[i];
  var maxAllowed = Math.max(4.0, availD - otherSum - 4.0);
  rList[rowIdx] = Math.min(maxAllowed, Math.max(4.0, parseFloat(newVal) || 4.0));
  rebalanceBoxRemainders();
  renderBoxDesignerUI();
  syncLayoutSpecToInput(true);
}

function changeColRowCount(colIdx, delta) {
  var rList = boxLayoutState.colRows[colIdx];
  var newCount = Math.min(8, Math.max(1, rList.length + delta));
  var availD = Math.max(newCount * 4, boxLayoutState.innerD - (newCount - 1) * boxLayoutState.divT);
  var eqD = +(availD / newCount).toFixed(1);
  boxLayoutState.colRows[colIdx] = Array(newCount).fill(eqD);
  rebalanceBoxRemainders();
  renderBoxDesignerUI();
  syncLayoutSpecToInput(true);
}

function changeTotalColsCount(delta) {
  var vals = collectParams();
  var cur = Math.max(1, Math.round(parseFloat(vals.cols) || 3));
  var next = Math.min(8, Math.max(1, cur + delta));
  setParamFromVisual("cols", next);
}

function resetAllCubbiesEqual() {
  initOrSyncBoxDesigner(true);
  syncLayoutSpecToInput(true);
}

function renderBoxDesignerUI() {
  var card = ensureDesignerCard();
  if (!card) return;
  hideRedundantLidSidebarControls();

  var activeId = document.activeElement ? document.activeElement.id : null;
  if (activeId === "lid-input-line1" || activeId === "lid-input-line2") {
    drawCubbyCanvas();
    drawLidLabelPreviewCanvas();
    return;
  }

  var vals = collectParams();
  var boxStyle = vals.box_style || "hinged_box";
  var showCubbies = (boxStyle !== "gift_box");
  var showLidDesigner = (boxStyle === "hinged_box" || boxStyle === "slide_box" || boxStyle === "gift_box");

  var cNum = boxLayoutState.colWidths.length;
  var selCol = Math.min(cNum - 1, boxLayoutState.selectedCol);
  var availW = Math.max(cNum * 4, boxLayoutState.innerW - (cNum - 1) * boxLayoutState.divT);
  var rList = boxLayoutState.colRows[selCol];
  var rNum = rList.length;
  var availD = Math.max(rNum * 4, boxLayoutState.innerD - (rNum - 1) * boxLayoutState.divT);

  var colSlidersHTML = "";
  for (var c = 0; c < cNum; c++) {
    var isLast = (c === cNum - 1);
    var val = boxLayoutState.colWidths[c].toFixed(1);
    colSlidersHTML += '<div style="display:flex; align-items:center; gap:6px; margin-bottom:4px; font-size:0.73rem;">' +
      '<span style="width:48px; color:' + (c === selCol ? '#60a5fa' : '#9ca3af') + '; font-weight:' + (c === selCol ? '700' : '500') + '; cursor:pointer;" onclick="boxLayoutState.selectedCol=' + c + '; renderBoxDesignerUI();">Col ' + (c+1) + ':</span>' +
      (isLast ?
        '<div style="flex:1; background:#121418; padding:2px 8px; border-radius:4px; border:1px dashed #3b82f6; color:#93c5fd;">Auto Remainder: <strong>' + val + ' mm</strong></div>' :
        '<input type="range" min="4" max="' + (availW - 4).toFixed(1) + '" step="0.5" value="' + val + '" style="flex:1; accent-color:#3b82f6;" oninput="setColWidthFromSlider(' + c + ', this.value)">' +
        '<input type="number" step="0.5" value="' + val + '" style="width:54px; padding:2px 4px; font-size:0.73rem; text-align:right;" onchange="setColWidthFromSlider(' + c + ', this.value)">'
      ) + '</div>';
  }

  var rowSlidersHTML = "";
  for (var r = 0; r < rNum; r++) {
    var isLastR = (r === rNum - 1);
    var valR = rList[r].toFixed(1);
    rowSlidersHTML += '<div style="display:flex; align-items:center; gap:6px; margin-bottom:4px; font-size:0.73rem;">' +
      '<span style="width:48px; color:#cbd5e1;">Row ' + (r+1) + ':</span>' +
      (isLastR ?
        '<div style="flex:1; background:#121418; padding:2px 8px; border-radius:4px; border:1px dashed #10b981; color:#6ee7b7;">Auto Remainder: <strong>' + valR + ' mm</strong></div>' :
        '<input type="range" min="4" max="' + (availD - 4).toFixed(1) + '" step="0.5" value="' + valR + '" style="flex:1; accent-color:#10b981;" oninput="setRowDepthFromSlider(' + selCol + ', ' + r + ', this.value)">' +
        '<input type="number" step="0.5" value="' + valR + '" style="width:54px; padding:2px 4px; font-size:0.73rem; text-align:right;" onchange="setRowDepthFromSlider(' + selCol + ', ' + r + ', this.value)">'
      ) + '</div>';
  }

  var colTabs = "";
  for (var ct = 0; ct < cNum; ct++) {
    var active = (ct === selCol);
    colTabs += '<button onclick="boxLayoutState.selectedCol=' + ct + '; renderBoxDesignerUI();" ' +
      'style="flex:1; padding:3px 5px; font-size:0.71rem; border-radius:4px; background:' + (active ? '#2563eb' : '#1f2937') + '; color:' + (active ? '#fff' : '#9ca3af') + '; border:1px solid ' + (active ? '#60a5fa' : '#374151') + ';">' +
      'Col ' + (ct+1) + ' (' + boxLayoutState.colRows[ct].length + 'R)</button>';
  }

  var safeL1 = String(lidState.line1 || "").replace(/"/g, "&quot;");
  var safeL2 = String(lidState.line2 || "").replace(/"/g, "&quot;");

  var html = "";
  if (showCubbies) {
    html += '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">' +
      '<strong style="color:#60a5fa;">📐 1. 2D Cubby & Divider Layout (Drag Lines or Slide)</strong>' +
      '<button onclick="resetAllCubbiesEqual()" style="width:auto; padding:2px 8px; font-size:0.68rem; background:#374151; color:#e5e7eb;">Reset Equal</button>' +
      '</div>' +
      '<canvas id="cubby-canvas" width="376" height="145" style="width:100%; height:145px; background:#0f172a; border:1px solid #3b82f6; border-radius:6px; cursor:move; display:block; margin-bottom:8px;"></canvas>' +
      '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px;">' +
      '<span style="font-size:0.72rem; color:#93c5fd; font-weight:700;">↔️ Columns (Usable X: ' + availW.toFixed(1) + ' mm)</span>' +
      '<div style="display:flex; align-items:center; gap:4px;">' +
      '<span style="font-size:0.69rem; color:#9ca3af;">Cols:</span>' +
      '<button onclick="changeTotalColsCount(-1)" style="width:22px; padding:1px 0; font-size:0.74rem; background:#1f2937;">-</button>' +
      '<strong style="font-size:0.74rem; width:14px; text-align:center;">' + cNum + '</strong>' +
      '<button onclick="changeTotalColsCount(1)" style="width:22px; padding:1px 0; font-size:0.74rem; background:#1f2937;">+</button>' +
      '</div></div>' + colSlidersHTML +
      '<div style="margin-top:7px; padding-top:6px; border-top:1px solid rgba(59,130,246,0.3);">' +
      '<div style="display:flex; gap:4px; margin-bottom:6px;">' + colTabs + '</div>' +
      '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px;">' +
      '<span style="font-size:0.72rem; color:#6ee7b7; font-weight:700;">↕️ Col ' + (selCol+1) + ' Rows (Usable Y: ' + availD.toFixed(1) + ' mm)</span>' +
      '<div style="display:flex; align-items:center; gap:4px;">' +
      '<span style="font-size:0.69rem; color:#9ca3af;">Rows in Col ' + (selCol+1) + ':</span>' +
      '<button onclick="changeColRowCount(' + selCol + ', -1)" style="width:22px; padding:1px 0; font-size:0.74rem; background:#1f2937;">-</button>' +
      '<strong style="font-size:0.74rem; width:14px; text-align:center;">' + rNum + '</strong>' +
      '<button onclick="changeColRowCount(' + selCol + ', 1)" style="width:22px; padding:1px 0; font-size:0.74rem; background:#1f2937;">+</button>' +
      '</div></div>' + rowSlidersHTML + '</div>';
  }

  if (showLidDesigner) {
    html += '<div id="lid-label-preview-wrap" style="margin-top:' + (showCubbies ? '10px' : '0') + '; padding-top:' + (showCubbies ? '8px' : '0') + '; border-top:' + (showCubbies ? '2px solid rgba(245,158,11,0.45)' : 'none') + ';">' +
      (boxStyle === "hinged_box" ?
        '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px; padding:5px 8px; background:#0f172a; border:1px solid #10b981; border-radius:5px;">' +
        '<span style="font-size:0.73rem; color:#6ee7b7; font-weight:700;">🔒 Clasp Tightness:</span>' +
        '<select style="width:auto; flex:1; margin-left:8px; padding:3px 6px; font-size:0.72rem; background:#1e293b; color:#f8fafc; border:1px solid #10b981; border-radius:4px;" onchange="setParamFromVisual(\'clasp_bite\', this.value)">' +
        '<option value="0.15"' + (String(vals.clasp_bite)==="0.15"?" selected":"") + '>🧸 0.15 mm — Kid-Friendly (Featherlight)</option>' +
        '<option value="0.25"' + ((!vals.clasp_bite || String(vals.clasp_bite)==="0.25")?" selected":"") + '>👍 0.25 mm — Easy Everyday (Default)</option>' +
        '<option value="0.35"' + (String(vals.clasp_bite)==="0.35"?" selected":"") + '>🧰 0.35 mm — Medium Snug</option>' +
        '<option value="0.45"' + (String(vals.clasp_bite)==="0.45"?" selected":"") + '>🔒 0.45 mm — Firm Toolbag Grip</option>' +
        '<option value="0.60"' + (String(vals.clasp_bite)==="0.60" || String(vals.clasp_bite)==="0.65"?" selected":"") + '>🏋️ 0.60 mm — Heavy Duty Lock</option>' +
        '</select></div>' : ''
      ) +
      '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">' +
      '<span style="font-size:0.74rem; color:#60a5fa; font-weight:700;">🔪 2. 2D Lid Engraved Cutout Designer (Wording & Frame)</span>' +
      '</div>' +

      '<div style="display:flex; gap:4px; margin-bottom:5px;">' +
      '<select id="lid-quick-mode" style="flex:1.1; padding:3px 4px; font-size:0.7rem; background:#0f172a; color:#60a5fa; border:1px solid #3b82f6; border-radius:4px;" onchange="setLidControlFromPreview(\'mode\', this.value)">' +
      '<option value="debossed"' + (lidState.mode!=='none'?' selected':'') + '>🔪 Engraved Cutout (On)</option>' +
      '<option value="none"' + (lidState.mode==='none'?' selected':'') + '>🚫 Plain Lid (Off)</option>' +
      '</select>' +
      '<select id="lid-quick-frame" style="flex:1.1; padding:3px 4px; font-size:0.7rem; background:#0f172a; color:#fcd34d; border:1px solid #475569; border-radius:4px;" onchange="setLidControlFromPreview(\'frame\', this.value)">' +
      '<option value="rounded_box"' + (lidState.frame==='rounded_box'?' selected':'') + '>⬜ Rounded Frame</option>' +
      '<option value="chamfer_tag"' + (lidState.frame==='chamfer_tag'?' selected':'') + '>🛑 Octagon Frame</option>' +
      '<option value="double_line"' + (lidState.frame==='double_line'?' selected':'') + '>♊ Double Pinstripe</option>' +
      '<option value="corner_brackets"' + (lidState.frame==='corner_brackets'?' selected':'') + '>🎯 Corner Brackets</option>' +
      '<option value="none"' + (lidState.frame==='none'?' selected':'') + '>🔤 No Frame</option>' +
      '</select>' +
      '<select id="lid-quick-font" style="flex:1; padding:3px 4px; font-size:0.7rem; background:#0f172a; color:#e2e8f0; border:1px solid #475569; border-radius:4px;" onchange="setLidControlFromPreview(\'font\', this.value)">' +
      '<option value="Liberation Sans:style=Bold"' + (lidState.font.indexOf('Liberation Sans')!==-1?' selected':'') + '>Bold Sans</option>' +
      '<option value="Liberation Mono:style=Bold"' + (lidState.font.indexOf('Mono')!==-1?' selected':'') + '>Tech Mono</option>' +
      '<option value="DejaVu Sans:style=Bold"' + (lidState.font.indexOf('DejaVu')!==-1?' selected':'') + '>Wide Heavy</option>' +
      '<option value="Liberation Serif:style=Bold"' + (lidState.font.indexOf('Serif')!==-1?' selected':'') + '>Bold Serif</option>' +
      '</select></div>' +

      '<div style="display:flex; gap:5px; margin-bottom:6px;">' +
      '<input id="lid-input-line1" type="text" placeholder="Line 1 (e.g. M5 HARDWARE)" value="' + safeL1 + '" style="flex:1.2; padding:4px 7px; font-size:0.73rem; background:#0f172a; color:#f8fafc; border:1px solid #38bdf8; border-radius:4px; font-weight:600;" oninput="onLidTextInput(\'line1\', this.value)">' +
      '<input id="lid-input-line2" type="text" placeholder="Line 2 (Optional Subtitle)" value="' + safeL2 + '" style="flex:1; padding:4px 7px; font-size:0.73rem; background:#0f172a; color:#93c5fd; border:1px solid #475569; border-radius:4px;" oninput="onLidTextInput(\'line2\', this.value)">' +
      '</div>' +

      '<canvas id="lid-label-canvas" width="376" height="145" style="width:100%; height:145px; background:#090d16; border:1px solid #f59e0b; border-radius:6px; display:block; margin-bottom:6px;"></canvas>' +

      '<div style="display:flex; align-items:center; gap:6px; margin-bottom:3px; font-size:0.71rem;">' +
      '<span style="color:#93c5fd; width:92px;">Font Size: <strong id="lid-font-size-lbl">' + lidState.size.toFixed(1) + 'mm</strong></span>' +
      '<input id="lid-font-size-slider" type="range" min="4" max="26" step="0.5" value="' + lidState.size + '" style="flex:1; accent-color:#38bdf8;" oninput="lidState.size=parseFloat(this.value)||10; document.getElementById(\'lid-font-size-lbl\').textContent=lidState.size.toFixed(1)+\'mm\'; drawLidLabelPreviewCanvas(); triggerDebouncedLidRender();">' +
      '<button onclick="resetLidLabelLayout()" style="width:auto; padding:2px 7px; font-size:0.67rem; background:#334155; color:#f8fafc; border-radius:4px;">Center Reset</button>' +
      '</div>' +
      '<div style="font-size:0.66rem; color:#94a3b8;">🖱️ <strong>Drag wording</strong> to move • <strong>Drag 🔵</strong> to scale text • <strong>Drag 🟧</strong> to resize frame</div>' +
      '</div>';
  }

  card.innerHTML = html;

  if (showCubbies) {
    drawCubbyCanvas();
    bindCanvasDragEvents();
  }
  if (showLidDesigner) {
    drawLidLabelPreviewCanvas();
  }
}

function drawCubbyCanvas() {
  var cvs = document.getElementById("cubby-canvas");
  if (!cvs) return;
  var ctx = cvs.getContext("2d");
  var W = cvs.width, H = cvs.height;
  ctx.clearRect(0, 0, W, H);
  var pad = 10, drawW = W - pad * 2, drawH = H - pad * 2;
  var totalX = boxLayoutState.colWidths.reduce(function(a, b) { return a + b; }, 0) || 1;
  var curX = pad;

  for (var c = 0; c < boxLayoutState.colWidths.length; c++) {
    var cw = boxLayoutState.colWidths[c];
    var pixW = (cw / totalX) * drawW;
    var rList = boxLayoutState.colRows[c] || [1];
    var totalY = rList.reduce(function(a, b) { return a + b; }, 0) || 1;
    var curY = pad;

    for (var r = 0; r < rList.length; r++) {
      var rd = rList[r];
      var pixH = (rd / totalY) * drawH;
      ctx.fillStyle = (c === boxLayoutState.selectedCol) ? "rgba(37, 99, 235, 0.28)" : "rgba(30, 41, 59, 0.85)";
      ctx.fillRect(curX + 1, curY + 1, pixW - 2, pixH - 2);
      ctx.strokeStyle = (c === boxLayoutState.selectedCol) ? "#60a5fa" : "#475569";
      ctx.lineWidth = 1.5;
      ctx.strokeRect(curX + 1, curY + 1, pixW - 2, pixH - 2);

      ctx.fillStyle = "#e2e8f0";
      ctx.font = "600 10px system-ui, sans-serif";
      ctx.textAlign = "center";
      ctx.textBaseline = "middle";
      if (pixW > 30 && pixH > 15) {
        ctx.fillText(cw.toFixed(0) + "×" + rd.toFixed(0), curX + pixW / 2, curY + pixH / 2);
      }
      if (r < rList.length - 1) {
        ctx.strokeStyle = "#10b981";
        ctx.lineWidth = 2.5;
        ctx.beginPath();
        ctx.moveTo(curX + 3, curY + pixH);
        ctx.lineTo(curX + pixW - 3, curY + pixH);
        ctx.stroke();
      }
      curY += pixH;
    }
    if (c < boxLayoutState.colWidths.length - 1) {
      ctx.strokeStyle = "#f59e0b";
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.moveTo(curX + pixW, pad);
      ctx.lineTo(curX + pixW, pad + drawH);
      ctx.stroke();
    }
    curX += pixW;
  }
}

function bindCanvasDragEvents() {
  var cvs = document.getElementById("cubby-canvas");
  if (!cvs) return;
  var pad = 10;
  cvs.onmousedown = function(e) {
    var rect = cvs.getBoundingClientRect();
    var mx = (e.clientX - rect.left) * (cvs.width / rect.width);
    var my = (e.clientY - rect.top) * (cvs.height / rect.height);
    var drawW = cvs.width - pad * 2, drawH = cvs.height - pad * 2;
    var totalX = boxLayoutState.colWidths.reduce(function(a, b) { return a + b; }, 0) || 1;
    var curX = pad;
    for (var c = 0; c < boxLayoutState.colWidths.length - 1; c++) {
      curX += (boxLayoutState.colWidths[c] / totalX) * drawW;
      if (Math.abs(mx - curX) <= 7) {
        boxLayoutState.dragging = { type: "col", idx: c, startX: mx, startW: boxLayoutState.colWidths[c] };
        return;
      }
    }
    curX = pad;
    for (var c2 = 0; c2 < boxLayoutState.colWidths.length; c2++) {
      var pixW = (boxLayoutState.colWidths[c2] / totalX) * drawW;
      if (mx >= curX && mx <= curX + pixW) {
        boxLayoutState.selectedCol = c2;
        var rList = boxLayoutState.colRows[c2];
        var totalY = rList.reduce(function(a, b) { return a + b; }, 0) || 1;
        var curY = pad;
        for (var r = 0; r < rList.length - 1; r++) {
          curY += (rList[r] / totalY) * drawH;
          if (Math.abs(my - curY) <= 7) {
            boxLayoutState.dragging = { type: "row", colIdx: c2, idx: r, startY: my, startD: rList[r] };
            return;
          }
        }
        renderBoxDesignerUI();
        return;
      }
      curX += pixW;
    }
  };
}

window.addEventListener("mousemove", function(e) {
  if (boxLayoutState.dragging) {
    var cvsEl = document.getElementById("cubby-canvas");
    if (!cvsEl) return;
    var pad = 10;
    var rect = cvsEl.getBoundingClientRect();
    var mx = (e.clientX - rect.left) * (cvsEl.width / rect.width);
    var my = (e.clientY - rect.top) * (cvsEl.height / rect.height);
    var drawW = cvsEl.width - pad * 2, drawH = cvsEl.height - pad * 2;
    if (boxLayoutState.dragging.type === "col") {
      var totalX = boxLayoutState.colWidths.reduce(function(a, b) { return a + b; }, 0) || 1;
      var dmm = ((mx - boxLayoutState.dragging.startX) / drawW) * totalX;
      setColWidthFromSlider(boxLayoutState.dragging.idx, +(boxLayoutState.dragging.startW + dmm).toFixed(1));
    } else if (boxLayoutState.dragging.type === "row") {
      var c = boxLayoutState.dragging.colIdx;
      var totalY = boxLayoutState.colRows[c].reduce(function(a, b) { return a + b; }, 0) || 1;
      var dmmY = ((my - boxLayoutState.dragging.startY) / drawH) * totalY;
      setRowDepthFromSlider(c, boxLayoutState.dragging.idx, +(boxLayoutState.dragging.startD + dmmY).toFixed(1));
    }
  }
});

window.addEventListener("mouseup", function() {
  boxLayoutState.dragging = null;
});

function drawSafeRoundRect(ctx, x, y, w, h, r) {
  var rad = Math.max(0, Math.min(r, Math.min(w, h) / 2));
  ctx.beginPath();
  ctx.moveTo(x + rad, y);
  ctx.lineTo(x + w - rad, y);
  ctx.quadraticCurveTo(x + w, y, x + w, y + rad);
  ctx.lineTo(x + w, y + h - rad);
  ctx.quadraticCurveTo(x + w, y + h, x + w - rad, y + h);
  ctx.lineTo(x + rad, y + h);
  ctx.quadraticCurveTo(x, y + h, x, y + h - rad);
  ctx.lineTo(x, y + rad);
  ctx.quadraticCurveTo(x, y, x + rad, y);
  ctx.closePath();
}

function pushLidStateToDOM() {
  var pairs = {
    lid_label_mode: lidState.mode,
    lid_text_line1: lidState.line1,
    lid_text_line2: lidState.line2,
    lid_font: lidState.font,
    lid_text_size: lidState.size,
    lid_frame_style: lidState.frame,
    inlay_depth: lidState.depth,
    lid_text_x: lidState.textX,
    lid_text_y: lidState.textY,
    lid_frame_margin_x: lidState.marginX,
    lid_frame_margin_y: lidState.marginY
  };
  Object.keys(pairs).forEach(function(k) {
    var v = pairs[k];
    var el = ensureParamInputExists(k, v);
    if (!el) return;
    if (el.tagName === "SELECT") {
      var hasOpt = Array.from(el.options).some(function(o) { return String(o.value) === String(v); });
      if (hasOpt) {
        el.value = String(v);
      } else {
        var custOpt = Array.from(el.options).find(function(o) { return o.value === "__custom__"; });
        if (custOpt) {
          el.value = "__custom__";
          var cInp = document.querySelector('[data-custom-for="' + k + '"]');
          if (cInp) cInp.value = String(v);
        }
      }
    } else {
      el.value = String(v);
    }
  });
}

function onLidTextInput(field, val) {
  lidState[field] = val;
  if (lidState.mode === "none" && val.trim().length > 0) {
    lidState.mode = "debossed";
    var mSel = document.getElementById("lid-quick-mode");
    if (mSel) mSel.value = "debossed";
  }
  pushLidStateToDOM();
  drawLidLabelPreviewCanvas();
  // Debounce 3D OpenSCAD compilation to 650ms after typing stops so we NEVER spam /api/render!
  var autoChk = document.getElementById("auto-render");
  if (autoChk && autoChk.checked && typeof renderPart === "function") {
    clearTimeout(window.renderTimeout);
    window.renderTimeout = setTimeout(function() { renderPart(); }, 650);
  }
}

function updateLidColor(which, hexVal) {
  lidPreviewColors[which] = hexVal;
  drawLidLabelPreviewCanvas();
  applyLiveColorsTo3DScene();
}

function setLidControlFromPreview(key, val) {
  lidState[key] = val;
  pushLidStateToDOM();
  drawLidLabelPreviewCanvas();
  renderMultiColor3DOverlays();
  triggerDebouncedLidRender();
}

function resetLidLabelLayout() {
  lidState.textX = 0.0;
  lidState.textY = 0.0;
  lidState.marginX = 8.0;
  lidState.marginY = 8.0;
  lidState.size = 10.0;
  if (lidState.mode === "none") lidState.mode = "debossed";
  var sl = document.getElementById("lid-font-size-slider");
  var lbl = document.getElementById("lid-font-size-lbl");
  if (sl) sl.value = "10";
  if (lbl) lbl.textContent = "10.0mm";
  pushLidStateToDOM();
  drawLidLabelPreviewCanvas();
  renderMultiColor3DOverlays();
  triggerDebouncedLidRender();
}

function triggerDebouncedLidRender() {
  pushLidStateToDOM();
  var autoChk = document.getElementById("auto-render");
  if (autoChk && autoChk.checked && typeof renderPart === "function") {
    clearTimeout(window.renderTimeout);
    window.renderTimeout = setTimeout(function() { renderPart(); }, 340);
  }
}

function drawLidLabelPreviewCanvas() {
  var cvs = document.getElementById("lid-label-canvas");
  if (!cvs) return;
  var ctx = cvs.getContext("2d");
  var W = cvs.width, H = cvs.height;
  ctx.clearRect(0, 0, W, H);

  var vals = (typeof collectParams === "function") ? collectParams() : {};
  var boxW = Math.max(30, parseFloat(vals.outer_width) || 100);
  var boxD = Math.max(30, parseFloat(vals.outer_depth) || 70);
  var cornerR = Math.max(1, parseFloat(vals.corner_radius) || 4);

  var mode = lidState.mode || "multicolor_inlay";
  var t1 = String(lidState.line1 !== undefined ? lidState.line1 : "M5 HARDWARE").trim();
  var t2 = String(lidState.line2 !== undefined ? lidState.line2 : "").trim();
  var fontRaw = lidState.font || "Liberation Sans:style=Bold";
  var textMM = Math.max(4, Math.min(28, parseFloat(lidState.size) || 10));
  var frameStyle = lidState.frame || "rounded_box";
  var textX = parseFloat(lidState.textX) || 0;
  var textY = parseFloat(lidState.textY) || 0;
  var marginX = Math.max(3, parseFloat(lidState.marginX) || 8.0);
  var marginY = Math.max(3, parseFloat(lidState.marginY) || 8.0);

  var scale = Math.min((W - 28) / boxW, (H - 22) / boxD);
  var drawW = boxW * scale;
  var drawD = boxD * scale;
  var ox = (W - drawW) / 2;
  var oy = (H - drawD) / 2 - 2;
  var radPx = Math.min(drawW * 0.25, cornerR * scale);

  lidHitBoxes.scale = scale;
  lidHitBoxes.ox = ox;
  lidHitBoxes.oy = oy;
  lidHitBoxes.drawW = drawW;
  lidHitBoxes.drawD = drawD;
  lidHitBoxes.boxW = boxW;
  lidHitBoxes.boxD = boxD;

  ctx.save();
  drawSafeRoundRect(ctx, ox, oy, drawW, drawD, radPx);
  ctx.fillStyle = lidPreviewColors.box || "#1e293b";
  ctx.fill();
  ctx.lineWidth = 2;
  ctx.strokeStyle = "#64748b";
  ctx.stroke();
  ctx.clip();

  // Ghost Cubby Grid
  var totalCubbyX = boxLayoutState.colWidths.reduce(function(a, b) { return a + b; }, 0) || 1;
  var wallPx = (parseFloat(vals.wall_thick) || 2.4) * scale;
  var inOx = ox + wallPx;
  var inOy = oy + wallPx;
  var inW  = Math.max(10, drawW - wallPx * 2);
  var inD  = Math.max(10, drawD - wallPx * 2);

  ctx.save();
  ctx.strokeStyle = "rgba(255, 255, 255, 0.16)";
  ctx.setLineDash([3, 3]);
  ctx.lineWidth = 1.2;
  var curX = inOx;
  for (var c = 0; c < boxLayoutState.colWidths.length; c++) {
    var cw = boxLayoutState.colWidths[c];
    var pixW = (cw / totalCubbyX) * inW;
    var rList = boxLayoutState.colRows[c] || [1];
    var totalCubbyY = rList.reduce(function(a, b) { return a + b; }, 0) || 1;
    var curY = inOy;
    for (var r = 0; r < rList.length - 1; r++) {
      curY += (rList[r] / totalCubbyY) * inD;
      ctx.beginPath();
      ctx.moveTo(curX + 2, curY);
      ctx.lineTo(curX + pixW - 2, curY);
      ctx.stroke();
    }
    curX += pixW;
    if (c < boxLayoutState.colWidths.length - 1) {
      ctx.beginPath();
      ctx.moveTo(curX, inOy + 2);
      ctx.lineTo(curX, inOy + inD - 2);
      ctx.stroke();
    }
  }
  ctx.restore();

  if (mode === "none") {
    ctx.restore();
    ctx.fillStyle = "rgba(226, 232, 240, 0.9)";
    ctx.font = "600 11px system-ui, sans-serif";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText("Plain Lid (Click to Enable Multi-Color Wording & Frame)", W / 2, H / 2 - 2);
    cvs.onclick = function() { setLidControlFromPreview("mode", "debossed"); };
    return;
  }
  cvs.onclick = null;

  var fColor = "#f59e0b";
  var tColor = "#38bdf8";

  var fwMM = Math.max(14, boxW - marginX * 2);
  var fdMM = Math.max(12, boxD - marginY * 2);
  var fw = fwMM * scale;
  var fd = fdMM * scale;
  var fx = ox + (drawW - fw) / 2;
  var fy = oy + (drawD - fd) / 2;
  var fThick = Math.max(1.8, 2.0 * scale);

  if (frameStyle !== "none") {
    ctx.strokeStyle = fColor;
    ctx.lineWidth = fThick;

    if (frameStyle === "rounded_box") {
      drawSafeRoundRect(ctx, fx, fy, fw, fd, Math.max(3, 3.5 * scale));
      ctx.stroke();
    } else if (frameStyle === "chamfer_tag") {
      var ch = Math.min(fw * 0.2, 6 * scale);
      ctx.beginPath();
      ctx.moveTo(fx + ch, fy);
      ctx.lineTo(fx + fw - ch, fy);
      ctx.lineTo(fx + fw, fy + ch);
      ctx.lineTo(fx + fw, fy + fd - ch);
      ctx.lineTo(fx + fw - ch, fy + fd);
      ctx.lineTo(fx + ch, fy + fd);
      ctx.lineTo(fx, fy + fd - ch);
      ctx.lineTo(fx, fy + ch);
      ctx.closePath();
      ctx.stroke();
    } else if (frameStyle === "double_line") {
      ctx.lineWidth = Math.max(1.4, 1.2 * scale);
      drawSafeRoundRect(ctx, fx, fy, fw, fd, Math.max(2, 3.0 * scale));
      ctx.stroke();
      var inOff = 3.2 * scale;
      if (fw > inOff * 2 + 4 && fd > inOff * 2 + 4) {
        drawSafeRoundRect(ctx, fx + inOff, fy + inOff, fw - inOff * 2, fd - inOff * 2, Math.max(1.5, 1.5 * scale));
        ctx.stroke();
      }
    } else if (frameStyle === "corner_brackets") {
      var cLenX = fw * 0.22;
      var cLenY = fd * 0.26;
      [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(function(pair) {
        var sx = pair[0], sy = pair[1];
        var cx = ox + drawW / 2 + sx * (fw / 2);
        var cy = oy + drawD / 2 + sy * (fd / 2);
        ctx.beginPath();
        ctx.moveTo(cx - sx * cLenX, cy);
        ctx.lineTo(cx, cy);
        ctx.lineTo(cx, cy - sy * cLenY);
        ctx.stroke();
      });
    }

    var rHx = fx + fw, rHy = oy + drawD / 2;
    var bHx = ox + drawW / 2, bHy = fy + fd;
    lidHitBoxes.frameRightHandle = { x: rHx, y: rHy, r: 8 };
    lidHitBoxes.frameBottomHandle = { x: bHx, y: bHy, r: 8 };
  } else {
    lidHitBoxes.frameRightHandle = null;
    lidHitBoxes.frameBottomHandle = null;
  }

  var cssFont = "system-ui, -apple-system, sans-serif";
  if (fontRaw.indexOf("Mono") !== -1) cssFont = "'Liberation Mono', 'Courier New', monospace";
  else if (fontRaw.indexOf("Serif") !== -1) cssFont = "'Liberation Serif', Georgia, serif";
  else if (fontRaw.indexOf("DejaVu") !== -1) cssFont = "'DejaVu Sans', Arial Black, sans-serif";

  var pxSize1 = Math.max(8, Math.min(48, textMM * scale * 1.0));
  var pxSize2 = Math.max(6, pxSize1 * 0.68);

  var txCenter = (ox + drawW / 2) + (textX * scale);
  var tyCenter = (oy + drawD / 2) - (textY * scale);

  ctx.fillStyle = tColor;
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";

  var boxHalfW = 28, boxHalfH = pxSize1 * 0.65;

  if (t1 && t2) {
    ctx.font = "800 " + pxSize1.toFixed(1) + "px " + cssFont;
    var w1 = ctx.measureText(t1).width;
    ctx.fillText(t1, txCenter, tyCenter - pxSize1 * 0.52);

    ctx.font = "700 " + pxSize2.toFixed(1) + "px " + cssFont;
    var w2 = ctx.measureText(t2).width;
    ctx.fillText(t2, txCenter, tyCenter + pxSize1 * 0.62);

    boxHalfW = Math.max(18, Math.max(w1, w2) / 2 + 6);
    boxHalfH = pxSize1 * 1.15;
  } else if (t1) {
    ctx.font = "800 " + pxSize1.toFixed(1) + "px " + cssFont;
    var w1s = ctx.measureText(t1).width;
    ctx.fillText(t1, txCenter, tyCenter);
    boxHalfW = Math.max(18, w1s / 2 + 6);
    boxHalfH = pxSize1 * 0.68;
  } else if (t2) {
    ctx.font = "700 " + (pxSize1 * 0.75).toFixed(1) + "px " + cssFont;
    var w2s = ctx.measureText(t2).width;
    ctx.fillText(t2, txCenter, tyCenter);
    boxHalfW = Math.max(18, w2s / 2 + 6);
    boxHalfH = pxSize1 * 0.55;
  }

  ctx.restore();

  if (frameStyle !== "none" && lidHitBoxes.frameRightHandle && lidHitBoxes.frameBottomHandle) {
    var rH = lidHitBoxes.frameRightHandle;
    var bH = lidHitBoxes.frameBottomHandle;
    ctx.fillStyle = "#f59e0b";
    ctx.strokeStyle = "#0f172a";
    ctx.lineWidth = 1.5;
    ctx.fillRect(rH.x - 4, rH.y - 4, 8, 8);
    ctx.strokeRect(rH.x - 4, rH.y - 4, 8, 8);
    ctx.fillRect(bH.x - 4, bH.y - 4, 8, 8);
    ctx.strokeRect(bH.x - 4, bH.y - 4, 8, 8);
  }

  if (t1 || t2) {
    var bx = txCenter - boxHalfW;
    var by = tyCenter - boxHalfH;
    var bw = boxHalfW * 2;
    var bh = boxHalfH * 2;

    ctx.save();
    ctx.strokeStyle = "rgba(56, 189, 248, 0.7)";
    ctx.setLineDash([2, 2]);
    ctx.lineWidth = 1.2;
    ctx.strokeRect(bx, by, bw, bh);
    ctx.restore();

    var hx = bx + bw;
    var hy = by + bh;
    ctx.fillStyle = "#38bdf8";
    ctx.strokeStyle = "#0f172a";
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.arc(hx, hy, 5, 0, Math.PI * 2);
    ctx.fill();
    ctx.stroke();

    lidHitBoxes.textRect = { x: bx, y: by, w: bw, h: bh };
    lidHitBoxes.textHandle = { x: hx, y: hy, r: 10 };
  }

  ctx.fillStyle = "rgba(148, 163, 184, 0.9)";
  ctx.font = "600 9px system-ui, sans-serif";
  ctx.textAlign = "left";
  ctx.fillText("Size: " + textMM.toFixed(1) + "mm | Pos: (" + textX.toFixed(1) + ", " + textY.toFixed(1) + ")mm | Margin: " + marginX.toFixed(1) + "×" + marginY.toFixed(1) + "mm", 8, H - 5);

  pushLidStateToDOM();
  bindLidCanvasDragEvents();
}

function bindLidCanvasDragEvents() {
  var cvs = document.getElementById("lid-label-canvas");
  if (!cvs || cvs.dataset.dragBound === "1") return;
  cvs.dataset.dragBound = "1";

  cvs.addEventListener("mousedown", function(e) {
    if (lidState.mode === "none") return;
    var rect = cvs.getBoundingClientRect();
    var mx = (e.clientX - rect.left) * (cvs.width / rect.width);
    var my = (e.clientY - rect.top) * (cvs.height / rect.height);

    if (lidHitBoxes.textHandle && Math.hypot(mx - lidHitBoxes.textHandle.x, my - lidHitBoxes.textHandle.y) <= 10) {
      lidDragState = { type: "scale_text", startY: my, startX: mx, startSize: lidState.size };
      e.preventDefault();
      return;
    }
    if (lidHitBoxes.frameRightHandle && Math.hypot(mx - lidHitBoxes.frameRightHandle.x, my - lidHitBoxes.frameRightHandle.y) <= 10) {
      lidDragState = { type: "frame_x", startX: mx, startMarginX: lidState.marginX };
      e.preventDefault();
      return;
    }
    if (lidHitBoxes.frameBottomHandle && Math.hypot(mx - lidHitBoxes.frameBottomHandle.x, my - lidHitBoxes.frameBottomHandle.y) <= 10) {
      lidDragState = { type: "frame_y", startY: my, startMarginY: lidState.marginY };
      e.preventDefault();
      return;
    }
    var tr = lidHitBoxes.textRect;
    if (tr && mx >= tr.x && mx <= tr.x + tr.w && my >= tr.y && my <= tr.y + tr.h) {
      lidDragState = { type: "move_text", startX: mx, startY: my, origX: lidState.textX, origY: lidState.textY };
      e.preventDefault();
      return;
    }
  });
}

window.addEventListener("mousemove", function(e) {
  var cvsEl = document.getElementById("lid-label-canvas");
  if (!cvsEl) return;
  var rect = cvsEl.getBoundingClientRect();
  var mx = (e.clientX - rect.left) * (cvsEl.width / rect.width);
  var my = (e.clientY - rect.top) * (cvsEl.height / rect.height);

  if (!lidDragState) {
    if (lidHitBoxes.textHandle && Math.hypot(mx - lidHitBoxes.textHandle.x, my - lidHitBoxes.textHandle.y) <= 10) {
      cvsEl.style.cursor = "nwse-resize";
    } else if (lidHitBoxes.frameRightHandle && Math.hypot(mx - lidHitBoxes.frameRightHandle.x, my - lidHitBoxes.frameRightHandle.y) <= 10) {
      cvsEl.style.cursor = "ew-resize";
    } else if (lidHitBoxes.frameBottomHandle && Math.hypot(mx - lidHitBoxes.frameBottomHandle.x, my - lidHitBoxes.frameBottomHandle.y) <= 10) {
      cvsEl.style.cursor = "ns-resize";
    } else if (lidHitBoxes.textRect && mx >= lidHitBoxes.textRect.x && mx <= lidHitBoxes.textRect.x + lidHitBoxes.textRect.w && my >= lidHitBoxes.textRect.y && my <= lidHitBoxes.textRect.y + lidHitBoxes.textRect.h) {
      cvsEl.style.cursor = "move";
    } else {
      cvsEl.style.cursor = "default";
    }
    return;
  }

  var sc = lidHitBoxes.scale || 1;
  if (lidDragState.type === "move_text") {
    var dxMM = (mx - lidDragState.startX) / sc;
    var dyMM = -(my - lidDragState.startY) / sc;
    var maxX = lidHitBoxes.boxW * 0.42;
    var maxY = lidHitBoxes.boxD * 0.42;
    lidState.textX = Math.max(-maxX, Math.min(maxX, +(lidDragState.origX + dxMM).toFixed(1)));
    lidState.textY = Math.max(-maxY, Math.min(maxY, +(lidDragState.origY + dyMM).toFixed(1)));
    drawLidLabelPreviewCanvas();
  } else if (lidDragState.type === "scale_text") {
    var deltaPx = (mx - lidDragState.startX) + (my - lidDragState.startY);
    lidState.size = Math.max(4.0, Math.min(26.0, +(lidDragState.startSize + deltaPx / (sc * 2.2)).toFixed(1)));
    var sl = document.getElementById("lid-font-size-slider");
    var lbl = document.getElementById("lid-font-size-lbl");
    if (sl) sl.value = String(lidState.size);
    if (lbl) lbl.textContent = lidState.size.toFixed(1) + "mm";
    drawLidLabelPreviewCanvas();
  } else if (lidDragState.type === "frame_x") {
    var dxMM2 = (mx - lidDragState.startX) / sc;
    lidState.marginX = Math.max(3.0, Math.min(lidHitBoxes.boxW * 0.38, +(lidDragState.startMarginX - dxMM2).toFixed(1)));
    drawLidLabelPreviewCanvas();
  } else if (lidDragState.type === "frame_y") {
    var dyMM2 = (my - lidDragState.startY) / sc;
    lidState.marginY = Math.max(3.0, Math.min(lidHitBoxes.boxD * 0.38, +(lidDragState.startMarginY - dyMM2).toFixed(1)));
    drawLidLabelPreviewCanvas();
  }
});

window.addEventListener("mouseup", function() {
  if (lidDragState) {
    lidDragState = null;
    triggerDebouncedLidRender();
  }
});

// ============================================================================
// OTHER 8 CATEGORY 2D SCHEMATICS
// ============================================================================
function renderFastener2D(card, vals) {
  card.style.display = "block";
  var spec = vals.size || "M8";
  var hType = vals.head_type || "hex";
  var part = vals.part || "both";
  var tweak = parseFloat(vals.clearance_tweak) || 0;
  var incTool = Boolean(vals.include_tool === true || String(vals.include_tool) === "true");
  var toolName = (hType === "socket") ? ("Matching " + spec + " Allen Key") : ("Matching " + spec + " Hex Wrench");
  var D = parseFloat(String(spec).replace("M", "")) || 8;

  var html = "";
  if (part === "both" || part === "full_set" || part === "bolt") {
    var ULset = Math.max(0, parseFloat(vals.unthreaded_length) || 0);
    var TL = Math.max(1, parseFloat(vals.threaded_length) || 30);
    // washer thickness per size, same table as 01_fasteners.scad (minimum 1 mm)
    var wIdx = [3, 4, 5, 6, 8, 10, 12, 14, 16, 20, 24].indexOf(D);
    var wTable = (vals.washer_size === "fender") ? [0.8, 1.0, 1.2, 1.6, 2.0, 2.5, 3.0, 3.0, 3.0, 4.0, 5.0]   // DIN 9021 fender
                                                 : [0.5, 0.8, 1.0, 1.6, 1.6, 2.0, 2.5, 2.5, 3.0, 3.0, 4.0];  // ISO 7089 standard
    var wT = Math.max(1.0, wTable[wIdx < 0 ? 4 : wIdx]);
    var nW = (part === "full_set") ? 2 : (parseInt(vals.washers_per_bolt, 10) || 0);
    var addW = Boolean(vals.add_washer_thickness === true || String(vals.add_washer_thickness) === "true");
    var wAdd = addW ? Math.round(nW * wT * 100) / 100 : 0;
    var UL = Math.round((ULset + wAdd) * 100) / 100;
    var total = Math.round((UL + TL) * 100) / 100;
    // head length, same as 01_fasteners.scad
    var K = {3: 2, 4: 2.8, 5: 3.5, 6: 4, 8: 5.3, 10: 6.4, 12: 7.5, 14: 8.8, 16: 10, 20: 12.5, 24: 15}[D] || D * 0.66;
    var headL = (hType === "none") ? 0 : (hType === "socket") ? D : (hType === "knurled") ? Math.max(5.5, K * 1.35) : K;
    var pitch = (vals.thread_type === "iso") ? ({3: 0.5, 4: 0.7, 5: 0.8, 6: 1, 8: 1.25, 10: 1.5, 12: 1.75, 14: 2, 16: 2, 20: 2.5, 24: 3}[D] || 1)
                                            : Math.max(1, Math.round(D * 0.25 * 4) / 4);
    // side-view drawing, scaled to fit
    var W = 380, H = 104, x0 = 14, cy = 52;
    var sc = (W - 2 * x0) / (headL + UL + TL);
    var sh = Math.min(30, D * sc * 0.5) || 12;          // half shank height in px
    var hh = Math.min(42, sh * 1.75);                    // half head height in px
    var xh = x0, xu = x0 + headL * sc, xw = xu + ULset * sc, xt = xu + UL * sc, xe = xt + TL * sc;
    var svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" style="width:100%; height:auto; background:#0b1220; border-radius:4px;">';
    if (headL > 0) svg += '<rect x="' + xh + '" y="' + (cy - hh) + '" width="' + (xu - xh) + '" height="' + (2 * hh) + '" rx="2" fill="#64748b"/>';
    if (ULset > 0) svg += '<rect x="' + xu + '" y="' + (cy - sh) + '" width="' + (xw - xu) + '" height="' + (2 * sh) + '" fill="#3b82f6"/>';
    if (wAdd > 0) svg += '<rect x="' + xw + '" y="' + (cy - sh) + '" width="' + (xt - xw) + '" height="' + (2 * sh) + '" fill="#93c5fd"/>' +
                         '<text x="' + ((xw + xt) / 2) + '" y="' + (cy + 4) + '" fill="#1e3a8a" font-size="9" text-anchor="middle" font-family="sans-serif">' + (xt - xw > 34 ? "+washers" : "+W") + '</text>';
    svg += '<rect x="' + xt + '" y="' + (cy - sh) + '" width="' + (xe - xt) + '" height="' + (2 * sh) + '" fill="#059669"/>';
    var step = Math.max(3, pitch * sc);
    for (var x = xt + step / 2; x < xe - 1; x += step)
      svg += '<line x1="' + x + '" y1="' + (cy - sh) + '" x2="' + (x + step * 0.6) + '" y2="' + (cy + sh) + '" stroke="#a7f3d0" stroke-width="1"/>';
    function dim(xa, xb, y, label, color) {
      if (xb - xa < 2) return "";
      var mid = (xa + xb) / 2;
      return '<line x1="' + xa + '" y1="' + y + '" x2="' + xb + '" y2="' + y + '" stroke="' + color + '" stroke-width="1"/>' +
             '<line x1="' + xa + '" y1="' + (y - 4) + '" x2="' + xa + '" y2="' + (y + 4) + '" stroke="' + color + '"/>' +
             '<line x1="' + xb + '" y1="' + (y - 4) + '" x2="' + xb + '" y2="' + (y + 4) + '" stroke="' + color + '"/>' +
             '<text x="' + mid + '" y="' + (y - 4) + '" fill="' + color + '" font-size="10" text-anchor="middle" font-family="sans-serif">' + label + '</text>';
    }
    var topY = Math.max(12, cy - hh - 3);
    svg += dim(xu, xt, topY, UL > 0 ? ("Unthreaded " + UL + " mm" + (wAdd > 0 ? " (" + ULset + " + " + wAdd + " washers)" : "")) : "", "#93c5fd");
    svg += dim(xt, xe, topY, "Threaded " + TL + " mm", "#6ee7b7");
    svg += dim(xu, xe, Math.min(H - 4, cy + hh + 12), "Total under head " + total + " mm", "#fcd34d");
    svg += '</svg>';

    var wOpts = [0, 1, 2].map(function(n) { return '<option value="' + n + '"' + (n === nW ? ' selected' : '') + '>' + n + (n === 1 ? ' washer' : ' washers') + '</option>'; }).join("");
    html += '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 ' + spec + ' Bolt — ' + UL + ' unthreaded + ' + TL + ' threaded = ' + total + ' mm (' + hType.toUpperCase() + ' head)</strong></div>' + svg +
      '<div style="display:flex; align-items:center; gap:8px; margin:6px 0 2px; font-size:0.71rem; color:#93c5fd;">' +
      '<select style="width:auto; padding:2px 4px; font-size:0.71rem;" title="' + (part === "full_set" ? 'This set always has 2 washers' : 'Washers per bolt') + '"' + (part === "full_set" ? ' disabled' : '') + ' onchange="setParamFromVisual(\'washers_per_bolt\', this.value)">' + wOpts + '</select>' +
      '<label style="display:flex; align-items:center; gap:5px; cursor:pointer;"><input type="checkbox" ' + (addW ? 'checked' : '') + (nW === 0 ? ' disabled' : '') +
      ' onchange="setParamFromVisual(\'add_washer_thickness\', this.checked ? \'true\' : \'false\')">Add washer thickness to the unthreaded length' + (nW > 0 ? ' (+' + (Math.round(nW * wT * 100) / 100) + ' mm)' : '') + '</label></div>' +
      '<div style="display:flex; align-items:center; gap:6px; margin:6px 0 4px;"><span style="font-size:0.72rem; color:#93c5fd; width:125px;">Unthreaded: <strong>' + ULset + ' mm</strong>' + (wAdd > 0 ? ' <span style="color:#bfdbfe;">+' + wAdd + '</span>' : '') + '</span><input type="range" min="0" max="60" step="1" value="' + ULset + '" style="flex:1; accent-color:#3b82f6;" oninput="setParamFromVisual(\'unthreaded_length\', this.value)"></div>' +
      '<div style="display:flex; align-items:center; gap:6px; margin-bottom:4px;"><span style="font-size:0.72rem; color:#6ee7b7; width:125px;">Threaded: <strong>' + TL + ' mm</strong></span><input type="range" min="4" max="100" step="1" value="' + TL + '" style="flex:1; accent-color:#10b981;" oninput="setParamFromVisual(\'threaded_length\', this.value)"></div>';
  } else if (part === "pin_clip" || part === "pin") {
    var G = parseFloat(vals.pin_grip_length) || 20;
    html += '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 ' + spec + ' Axle Pin — Grip Length ' + G + ' mm (head to retainer)</strong></div>' +
      '<div style="display:flex; align-items:center; gap:6px; margin-bottom:4px;"><span style="font-size:0.72rem; color:#93c5fd; width:125px;">Grip Length: <strong>' + G + ' mm</strong></span><input type="range" min="3" max="100" step="1" value="' + G + '" style="flex:1; accent-color:#3b82f6;" oninput="setParamFromVisual(\'pin_grip_length\', this.value)"></div>';
  } else {
    html += '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 ' + spec + ' Fastener Parts</strong></div>';
  }
  html += '<div style="display:flex; align-items:center; gap:6px; margin-bottom:5px;"><span style="font-size:0.72rem; color:#6ee7b7; width:125px;">Fit Tweak: <strong>' + (tweak >= 0 ? "+" : "") + tweak + 'mm</strong></span><input type="range" min="-0.15" max="0.20" step="0.05" value="' + tweak + '" style="flex:1; accent-color:#10b981;" oninput="setParamFromVisual(\'clearance_tweak\', this.value)"></div>' +
    '<label style="display:flex; align-items:center; gap:6px; padding:4px 8px; background:#0f172a; border:1px solid #3b82f6; border-radius:4px; cursor:pointer; font-size:0.71rem; color:#93c5fd;">' +
    '<input type="checkbox" ' + (incTool ? 'checked' : '') + ' onchange="var el=ensureParamInputExists(\'include_tool\', false); if(el.type===\'checkbox\'){el.checked=this.checked;}else{el.value=String(this.checked);} updateMaster2DDesigner(false); if(document.getElementById(\'auto-render\')&&document.getElementById(\'auto-render\').checked) renderPart();">' +
    '<span>🛠️ <strong>Print ' + toolName + ' on Plate</strong> (Optional Installation Tool)</span>' +
    '</label>';
  card.innerHTML = html;
}

function renderSpacer2D(card, vals) {
  card.style.display = "block";
  // Same sizing as 04_spacers_standoffs.scad (height, od_mode, custom_od)
  var inch = {"#4-40": 2.84, "#6-32": 3.51, "#8-32": 4.17, "#10-24": 4.83, "#10-32": 4.83, "1/4-20": 6.35,
              "5/16-18": 7.94, "3/8-16": 9.53, "1/2-13": 12.7, "5/8-11": 15.88, "3/4-10": 19.05};
  var nom = (vals.unit_system === "imperial") ? (inch[vals.imperial_spec] || 6.35)
                                              : (parseFloat(String(vals.metric_spec || "M6").replace("M", "")) || 6);
  var mode = vals.od_mode || "auto_std";
  var calc = (mode === "auto_thin") ? nom * 1.55 + 1.2 : (mode === "auto_std") ? nom * 2.0 + 1.5 :
             (mode === "auto_heavy") ? nom * 2.8 + 2.0 : (parseFloat(vals.custom_od) || 15);
  var L = parseFloat(vals.height) || 15;
  var od = Math.round(Math.max(calc, nom + 0.4) * 10) / 10;
  card.innerHTML = '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 2D Spacer / Standoff (' + L + 'mm Long × ' + od + 'mm OD)</strong></div>' +
    '<div style="display:flex; gap:8px;">' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#93c5fd;">Length: <strong>' + L + ' mm</strong></span><input type="range" min="2" max="100" step="0.5" value="' + L + '" style="width:100%; accent-color:#3b82f6;" oninput="setParamFromVisual(\'height\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#6ee7b7;">Outer OD: <strong>' + od + ' mm</strong></span><input type="range" min="4" max="60" step="0.5" value="' + od + '" style="width:100%; accent-color:#10b981;" oninput="setSpacerOuterDiameter(this.value)"></div>' +
    '</div>';
}

// Dragging or typing the OD switches the generator to a custom outer diameter
function setSpacerOuterDiameter(val) {
  var modeEl = ensureParamInputExists("od_mode", "custom");
  if (modeEl) modeEl.value = "custom";
  setParamFromVisual("custom_od", val);
}

function renderClamp2D(card, vals) {
  card.style.display = "block";
  var shape = vals.profile_shape || "round";
  var cType = vals.clamp_type || "worm_band";
  var D = (shape === "square") ? (parseFloat(vals.square_width) || 25.4) : (parseFloat(vals.round_od) || 25.4);
  var W = parseFloat(vals.band_width) || 14;
  var paramKey = (shape === "square") ? "square_width" : "round_od";
  var incTool = Boolean(vals.include_tool === true || String(vals.include_tool) === "true");
  var hType = (shape === "square") ? "socket" : (vals.head_type || "knurled");
  var toolLabel = (hType === "socket") ? "Allen Hex Key" : "Hex Wrench";

  // If Square Clamp is active, hide head_type in the sidebar and ensure socket head is used
  var headWrap = document.getElementById("wrap-head_type");
  if (headWrap) {
    headWrap.style.display = (shape === "square" || cType !== "worm_band") ? "none" : "block";
  }

  var extraControls = "";
  if (cType === "worm_band" && vals.worm_fastener_type !== "ratchet_zip") {
    if (shape === "square") {
      extraControls += '<div style="margin-top:6px; padding:4px 8px; background:rgba(30,41,59,0.9); border-left:3px solid #f59e0b; border-radius:4px; font-size:0.69rem; color:#fcd34d;">' +
        '🔒 <strong>Square Corner Clearance:</strong> Bolt head auto-locked to <strong>Low-Profile Socket Head (Allen Key)</strong> so it clears the flat square tube shoulder.' +
        '</div>';
    }
    extraControls += '<label style="display:flex; align-items:center; gap:6px; margin-top:6px; padding:4px 8px; background:#0f172a; border:1px solid #3b82f6; border-radius:4px; cursor:pointer; font-size:0.71rem; color:#93c5fd;">' +
      '<input type="checkbox" ' + (incTool ? 'checked' : '') + ' onchange="var el=ensureParamInputExists(\'include_tool\', false); if(el.type===\'checkbox\'){el.checked=this.checked;}else{el.value=String(this.checked);} updateMaster2DDesigner(false); if(document.getElementById(\'auto-render\')&&document.getElementById(\'auto-render\').checked) renderPart();">' +
      '<span>🛠️ <strong>Print Matching ' + toolLabel + ' on Plate</strong> (Optional Installation Tool)</span>' +
      '</label>';
  }

  card.innerHTML = '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:5px;"><strong style="color:#60a5fa;">📐 2D Clamp Profile (' + shape.toUpperCase() + ': ' + D + ' mm)</strong></div>' +
    '<div style="display:flex; gap:8px;">' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#93c5fd;">Size: <strong>' + D + ' mm</strong></span><input type="range" min="6" max="75" step="0.5" value="' + D + '" style="width:100%; accent-color:#3b82f6;" oninput="setParamFromVisual(\'' + paramKey + '\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#6ee7b7;">Band Width: <strong>' + W + ' mm</strong></span><input type="range" min="8" max="35" step="1" value="' + W + '" style="width:100%; accent-color:#10b981;" oninput="setParamFromVisual(\'band_width\', this.value)"></div>' +
    '</div>' + extraControls;
}

function renderBracket2D(card, vals) {
  card.style.display = "block";
  var L1 = parseFloat(vals.arm_x) || 50;
  var L2 = parseFloat(vals.arm_y) || 50;
  var W  = parseFloat(vals.width) || 25;
  card.innerHTML = '<div style="margin-bottom:6px;"><strong style="color:#60a5fa;">📐 2D Bracket Schematic (' + L1 + '×' + L2 + '×' + W + ' mm)</strong></div>' +
    '<div style="display:flex; gap:6px;">' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#93c5fd;">Arm 1: <strong>' + L1 + 'mm</strong></span><input type="range" min="20" max="140" step="1" value="' + L1 + '" style="width:100%; accent-color:#3b82f6;" oninput="setParamFromVisual(\'arm_x\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#6ee7b7;">Arm 2: <strong>' + L2 + 'mm</strong></span><input type="range" min="20" max="140" step="1" value="' + L2 + '" style="width:100%; accent-color:#10b981;" oninput="setParamFromVisual(\'arm_y\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#fcd34d;">Width: <strong>' + W + 'mm</strong></span><input type="range" min="12" max="70" step="1" value="' + W + '" style="width:100%; accent-color:#f59e0b;" oninput="setParamFromVisual(\'width\', this.value)"></div>' +
    '</div>';
}

function renderKnob2D(card, vals) {
  card.style.display = "block";
  var OD = parseFloat(vals.outer_size) || 40;
  var lobes = parseInt(vals.lobes) || 5;
  card.innerHTML = '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 2D Knob Blueprint (' + OD + ' mm OD)</strong></div>' +
    '<div style="display:flex; gap:8px;">' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#93c5fd;">Diameter: <strong>' + OD + ' mm</strong></span><input type="range" min="20" max="100" step="1" value="' + OD + '" style="width:100%; accent-color:#3b82f6;" oninput="setParamFromVisual(\'outer_size\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#6ee7b7;">Lobes: <strong>' + lobes + '</strong></span><input type="range" min="3" max="8" step="1" value="' + lobes + '" style="width:100%; accent-color:#10b981;" oninput="setParamFromVisual(\'lobes\', this.value)"></div>' +
    '</div>';
}

function renderEnclosure2D(card, vals) {
  card.style.display = "block";
  var IX = parseFloat(vals.inner_x) || 92;
  var IY = parseFloat(vals.inner_y) || 62;
  var IZ = parseFloat(vals.inner_z) || 30;
  card.innerHTML = '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 2D Enclosure Floorplan (' + IX + ' × ' + IY + ' × ' + IZ + ' mm)</strong></div>' +
    '<div style="display:flex; gap:6px;">' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#93c5fd;">Inner X: <strong>' + IX + 'mm</strong></span><input type="range" min="35" max="180" step="1" value="' + IX + '" style="width:100%; accent-color:#3b82f6;" oninput="setParamFromVisual(\'inner_x\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#6ee7b7;">Inner Y: <strong>' + IY + 'mm</strong></span><input type="range" min="25" max="140" step="1" value="' + IY + '" style="width:100%; accent-color:#10b981;" oninput="setParamFromVisual(\'inner_y\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#fcd34d;">Height Z: <strong>' + IZ + 'mm</strong></span><input type="range" min="15" max="80" step="1" value="' + IZ + '" style="width:100%; accent-color:#f59e0b;" oninput="setParamFromVisual(\'inner_z\', this.value)"></div>' +
    '</div>';
}

function renderGauge2D(card, vals) {
  card.style.display = "block";
  card.innerHTML = '<div style="color:#60a5fa;"><strong>📏 Fit Slop Calibration Guide: .08 = Press Fit | .12 = Threads/Tools | .16+ = Free Slide</strong></div>';
}

function renderGasket2D(card, vals) {
  card.style.display = "block";
  var ID = parseFloat(vals.inner_x) || 38.1;
  var RW = parseFloat(vals.rim_width) || 15;
  var T  = parseFloat(vals.thickness) || 2.0;
  card.innerHTML = '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 2D Gasket Blueprint (ID: ' + ID + 'mm | Rim: ' + RW + 'mm | Thick: ' + T + 'mm)</strong></div>' +
    '<div style="display:flex; gap:6px;">' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#93c5fd;">Inner ID: <strong>' + ID + 'mm</strong></span><input type="range" min="8" max="120" step="0.5" value="' + ID + '" style="width:100%; accent-color:#3b82f6;" oninput="setParamFromVisual(\'inner_x\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#6ee7b7;">Rim: <strong>' + RW + 'mm</strong></span><input type="range" min="3" max="30" step="0.5" value="' + RW + '" style="width:100%; accent-color:#10b981;" oninput="setParamFromVisual(\'rim_width\', this.value)"></div>' +
    '<div style="flex:1;"><span style="font-size:0.7rem; color:#fcd34d;">Thick: <strong>' + T + 'mm</strong></span><input type="range" min="0.8" max="6" step="0.2" value="' + T + '" style="width:100%; accent-color:#f59e0b;" oninput="setParamFromVisual(\'thickness\', this.value)"></div>' +
    '</div>';
}

// ============================================================================
// 3D OVERLAY DISABLED (PURE ENGRAVED CUTOUT IN OPENSCAD MESH)
function findMainStlMeshInScene() { return null; }
function clearMultiColor3DOverlays() {}
function applyLiveColorsTo3DScene() {}
function renderMultiColor3DOverlays() {}
// CATEGORY-FILTERED FULL-STATE PRESET SAVE & RESTORE ENGINE
// ============================================================================
var allPresetsCache = {};
window.isRestoringPreset = false;

function captureDomSnapshot() {
  var snap = { selects: {}, customs: {}, units: {}, checks: {}, texts: {} };
  document.querySelectorAll("#params-container [data-param]").forEach(function(el) {
    var k = el.getAttribute("data-param");
    if (!k) return;
    if (el.tagName === "SELECT") {
      snap.selects[k] = el.value;
    } else if (el.type === "checkbox") {
      snap.checks[k] = el.checked;
    } else {
      snap.texts[k] = el.value;
    }
  });
  document.querySelectorAll("#params-container [data-custom-for]").forEach(function(el) {
    snap.customs[el.getAttribute("data-custom-for")] = el.value;
  });
  document.querySelectorAll("#params-container [data-unit-for]").forEach(function(el) {
    snap.units[el.getAttribute("data-unit-for")] = el.value;
  });
  return snap;
}

function restoreDomSnapshot(snap, savedParams) {
  if (snap && snap.selects && Object.keys(snap.selects).length > 0) {
    Object.keys(snap.selects).forEach(function(k) {
      var el = document.querySelector('[data-param="' + k + '"]');
      if (el && el.tagName === "SELECT") {
        el.value = snap.selects[k];
        var cw = document.getElementById("custom-wrap-" + k);
        if (cw) cw.style.display = (el.value === "__custom__") ? "flex" : "none";
      }
    });
    Object.keys(snap.customs || {}).forEach(function(k) {
      var cInp = document.querySelector('[data-custom-for="' + k + '"]');
      if (cInp) cInp.value = snap.customs[k];
    });
    Object.keys(snap.units || {}).forEach(function(k) {
      var uSel = document.querySelector('[data-unit-for="' + k + '"]');
      if (uSel) uSel.value = snap.units[k];
    });
    Object.keys(snap.checks || {}).forEach(function(k) {
      var chk = document.querySelector('[data-param="' + k + '"]');
      if (chk && chk.type === "checkbox") chk.checked = Boolean(snap.checks[k]);
    });
    Object.keys(snap.texts || {}).forEach(function(k) {
      var tEl = ensureParamInputExists(k, snap.texts[k]);
      if (tEl && tEl.tagName !== "SELECT" && tEl.type !== "checkbox") tEl.value = snap.texts[k];
    });
  }

  Object.keys(savedParams || {}).forEach(function(k) {
    var val = savedParams[k];
    var el = document.querySelector('[data-param="' + k + '"]');
    if (!el) el = ensureParamInputExists(k, val);
    if (!el) return;
    if (el.tagName === "SELECT") {
      if (snap && snap.selects && snap.selects[k] !== undefined) return;
      var matchOpt = Array.from(el.options).find(function(o) { return String(o.value) === String(val); });
      if (matchOpt) {
        el.value = String(val);
        var custWrap = document.getElementById("custom-wrap-" + k);
        if (custWrap) custWrap.style.display = "none";
      } else {
        var custOpt = Array.from(el.options).find(function(o) { return o.value === "__custom__"; });
        if (custOpt) {
          el.value = "__custom__";
          var custWrap2 = document.getElementById("custom-wrap-" + k);
          if (custWrap2) custWrap2.style.display = "flex";
          var custInp = document.querySelector('[data-custom-for="' + k + '"]');
          if (custInp) custInp.value = String(val);
          var unitSel = document.querySelector('[data-unit-for="' + k + '"]');
          if (unitSel) unitSel.value = "mm";
        }
      }
    } else if (el.type === "checkbox") {
      el.checked = Boolean(val);
    } else {
      el.value = String(val);
    }
  });
}

window.loadPresets = async function(keepSelectedName) {
  try {
    var res = await fetch("/api/presets?t=" + Date.now());
    allPresetsCache = await res.json();
    refreshPresetDropdownForCurrentCategory(keepSelectedName);
  } catch (e) {
    console.error("Failed to load presets:", e);
  }
};
var loadPresets = window.loadPresets;

function refreshPresetDropdownForCurrentCategory(selectedName) {
  var sel = document.getElementById("preset-select");
  if (!sel) return;
  var prevVal = (selectedName !== undefined) ? selectedName : (sel.value || "");
  var curGen = getActiveGeneratorFilename();
  var genSel = document.getElementById("generator-select");
  var curIdx = genSel ? String(genSel.value) : "";
  var catLabel = curGen ? curGen.replace(/^\d+_/, "").replace(".scad", "").replace(/_/g, " ") : "current category";

  var matchingKeys = Object.keys(allPresetsCache).filter(function(name) {
    var p = allPresetsCache[name];
    if (!p || p.preset_type === "kit") return false; // kit recipes live in the Kit Cart panel
    return (p.generator === curGen) ||
           (curIdx !== "" && String(p.generator) === curIdx) ||
           (curIdx !== "" && String(p.generator_idx) === curIdx);
  });

  sel.innerHTML = '<option value="">-- Saved in ' + catLabel.toUpperCase() + ' (' + matchingKeys.length + ') --</option>';
  matchingKeys.sort().forEach(function(name) {
    var opt = document.createElement("option");
    opt.value = name;
    opt.textContent = "⭐ " + name;
    if (name === prevVal) opt.selected = true;
    sel.appendChild(opt);
  });
}

window.savePreset = async function() {
  try {
    var curGen = getActiveGeneratorFilename();
    if (!curGen) return;
    if (curGen === "06_boxes_organizers.scad") {
      syncLayoutSpecToInput(false);
      pushLidStateToDOM();
    }
    var genSel = document.getElementById("generator-select");
    var genIdx = genSel ? String(genSel.value) : "";
    var optText = (genSel && genSel.options[genSel.selectedIndex]) ? genSel.options[genSel.selectedIndex].textContent.trim() : curGen.replace(".scad", "");

    var name = prompt("Enter a name to save this " + optText + " preset:", optText + " - Custom");
    if (!name || !name.trim()) return;
    var cleanName = name.trim();

    var fullParams = (typeof collectParams === "function") ? collectParams() : {};
    var domSnap = captureDomSnapshot();
    var uiState = {
      boxLayoutState: JSON.parse(JSON.stringify(boxLayoutState)),
      lidState: JSON.parse(JSON.stringify(lidState)),
      lidPreviewColors: JSON.parse(JSON.stringify(lidPreviewColors))
    };

    var res = await fetch("/api/presets", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        name: cleanName,
        preset_type: "part",
        generator: curGen,
        generator_idx: genIdx,
        params: fullParams,
        dom_snapshot: domSnap,
        ui_state: uiState
      })
    });

    var data = await res.json();
    if (res.ok && data.status === "ok") {
      allPresetsCache = data.presets || allPresetsCache;
      refreshPresetDropdownForCurrentCategory(cleanName);
    } else {
      alert("Failed to save preset: " + JSON.stringify(data));
    }
  } catch (err) {
    console.error("savePreset error:", err);
    alert("Save error: " + err.message);
  }
};
var savePreset = window.savePreset;

window.applyPreset = async function(explicitName) {
  var sel = document.getElementById("preset-select");
  var presetName = explicitName || (sel ? sel.value : "");
  if (!presetName) return;
  var p = allPresetsCache[presetName];
  if (!p) return;

  window.isRestoringPreset = true;
  try {
    // 1. Ensure the correct generator is active in index.html
    var genSel = document.getElementById("generator-select");
    var curGen = getActiveGeneratorFilename();
    var targetGen = p.generator;

    if (genSel && targetGen && curGen !== targetGen) {
      var targetOpt = Array.from(genSel.options).find(function(o) {
        return o.value === targetGen || (p.generator_idx !== undefined && p.generator_idx !== "" && o.value === String(p.generator_idx));
      });
      if (!targetOpt && typeof generators !== "undefined" && Array.isArray(generators)) {
        var gIdx = generators.findIndex(function(g) { return g.filename === targetGen; });
        if (gIdx !== -1) {
          targetOpt = Array.from(genSel.options).find(function(o) { return o.value === String(gIdx) || o.value === generators[gIdx].filename; });
        }
      }
      if (targetOpt && genSel.value !== targetOpt.value) {
        genSel.value = targetOpt.value;
        // Trigger index.html's native generator change logic so its lexical `currentGenerator` updates!
        if (typeof onGeneratorChange === "function") {
          await onGeneratorChange();
        } else {
          genSel.dispatchEvent(new Event("change"));
        }
      }
    }

    // 2. Restore 2D Box Cubby Layout and 2D Lid State
    if (p.ui_state) {
      if (p.ui_state.boxLayoutState) {
        Object.assign(boxLayoutState, JSON.parse(JSON.stringify(p.ui_state.boxLayoutState)));
      }
      if (p.ui_state.lidState) {
        Object.assign(lidState, JSON.parse(JSON.stringify(p.ui_state.lidState)));
      }
      if (p.ui_state.lidPreviewColors) {
        Object.assign(lidPreviewColors, JSON.parse(JSON.stringify(p.ui_state.lidPreviewColors)));
      }
    } else if (p.params && p.params.layout_spec) {
      var tokens = String(p.params.layout_spec).split("|").filter(Boolean);
      if (tokens.length > 0) {
        boxLayoutState.colWidths = [];
        boxLayoutState.colRows = [];
        tokens.forEach(function(tok) {
          var parts = tok.split(":");
          boxLayoutState.colWidths.push(parseFloat(parts[0]) || 25);
          boxLayoutState.colRows.push((parts[1] || "").split(",").map(function(n) { return parseFloat(n) || 25; }));
        });
        boxLayoutState.lastColsParam = tokens.length;
      }
    }

    // 3. Restore all DOM controls & custom values
    restoreDomSnapshot(p.dom_snapshot, p.params);

    if (typeof updateVisibility === "function") updateVisibility();

    var curVals = (typeof collectParams === "function") ? collectParams() : {};
    boxLayoutState.lastColsParam = Math.max(1, Math.round(parseFloat(curVals.cols) || boxLayoutState.colWidths.length));
    boxLayoutState.lastRowsParam = Math.max(1, Math.round(parseFloat(curVals.rows) || 2));

    updateMaster2DDesigner(false);
    if (getActiveGeneratorFilename() === "06_boxes_organizers.scad") {
      syncLayoutSpecToInput(false);
      pushLidStateToDOM();
    }
    refreshPresetDropdownForCurrentCategory(presetName);
    if (typeof renderPart === "function") {
      await renderPart();
    }
  } finally {
    setTimeout(function() { window.isRestoringPreset = false; }, 400);
  }
};
var applyPreset = window.applyPreset;

window.deleteSelectedPreset = async function() {
  var sel = document.getElementById("preset-select");
  if (!sel || !sel.value) return;
  var name = sel.value;
  if (!confirm('Delete saved preset "' + name + '"?')) return;
  await fetch("/api/presets/" + encodeURIComponent(name), { method: "DELETE" });
  await window.loadPresets("");
};

// FAILSAFE AUTO-INITIALIZER
// ============================================================================
(function attachVisualSuiteHooks() {
  function boot() {
    ensureDesignerCard();
    var genSel = document.getElementById("generator-select");
    var paramsCont = document.getElementById("params-container");
    if (genSel && !genSel.dataset.visualHooked) {
      genSel.dataset.visualHooked = "1";
      genSel.addEventListener("change", function() { setTimeout(function() { updateMaster2DDesigner(true); }, 40); });
    }
    if (paramsCont && !paramsCont.dataset.visualHooked) {
      paramsCont.dataset.visualHooked = "1";
      paramsCont.addEventListener("change", function() { setTimeout(function() { updateMaster2DDesigner(false); }, 20); });
      paramsCont.addEventListener("input", function() { setTimeout(function() { updateMaster2DDesigner(false); }, 20); });
      var obs = new MutationObserver(function(mutations) {
        var hasGroupChange = mutations.some(function(m) {
          return Array.from(m.addedNodes).some(function(n) { return n.classList && n.classList.contains("param-group"); });
        });
        if (hasGroupChange) setTimeout(function() { updateMaster2DDesigner(false); }, 40);
      });
      obs.observe(paramsCont, { childList: true });
    }

    if (typeof window.origRenderPart === "undefined" && typeof window.renderPart === "function") {
      window.origRenderPart = window.renderPart;
      window.renderPart = async function() {
        clearMultiColor3DOverlays();
        if (getActiveGeneratorFilename() === "06_boxes_organizers.scad") {
          hideRedundantLidSidebarControls();
          syncLayoutSpecToInput(false);
          pushLidStateToDOM();
        }
        var res = await window.origRenderPart();
        if (getActiveGeneratorFilename() === "06_boxes_organizers.scad") {
          setTimeout(function() { renderMultiColor3DOverlays(); }, 250);
        }
        return res;
      };
    }

    var pSel = document.getElementById("preset-select");
    if (pSel) {
      pSel.onchange = function() { window.applyPreset(this.value); };
      // Also bind the Save button next to #preset-select directly to window.savePreset
      var parentBtns = pSel.parentNode ? pSel.parentNode.querySelectorAll("button") : [];
      parentBtns.forEach(function(btn) {
        if (btn.id !== "delete-preset-btn" && (btn.textContent.indexOf("Save") !== -1 || btn.getAttribute("onclick") && btn.getAttribute("onclick").indexOf("savePreset") !== -1)) {
          btn.removeAttribute("onclick");
          btn.onclick = function(e) { e.preventDefault(); window.savePreset(); };
        }
      });
    }
    if (pSel && pSel.parentNode && !document.getElementById("delete-preset-btn")) {
      var delBtn = document.createElement("button");
      delBtn.id = "delete-preset-btn";
      delBtn.title = "Delete selected preset";
      delBtn.textContent = "🗑️";
      delBtn.style.cssText = "width:auto; padding:6px 8px; background:#374151; color:#fca5a5; font-size:0.75rem;";
      delBtn.onclick = function() { window.deleteSelectedPreset(); };
      pSel.parentNode.appendChild(delBtn);
    }

    loadPresets();
    updateMaster2DDesigner(false);
  }
  if (document.readyState === "loading") {
    window.addEventListener("DOMContentLoaded", function() { setTimeout(boot, 180); });
  } else {
    setTimeout(boot, 180);
  }
})();


var lastPolledGen = "";
setInterval(function() {
  var fg = getActiveGeneratorFilename();
  if (!fg) return;
  var card = ensureDesignerCard();
  if (!card) return;
  if (fg !== lastPolledGen) {
    lastPolledGen = fg;
    updateMaster2DDesigner(true);
  } else if (card.style.display === "none" || card.innerHTML.trim() === "") {
    var supported = [
      "06_boxes_organizers.scad", "01_fasteners.scad", "04_spacers_standoffs.scad",
      "07_clamps_mounts.scad", "08_brackets_joinery.scad", "09_knobs_handles.scad",
      "10_enclosures_plates.scad", "11_gauges_jigs.scad", "12_gaskets_seals.scad"
    ];
    if (supported.indexOf(fg) !== -1) {
      updateMaster2DDesigner(false);
    }
  }
}, 300);
