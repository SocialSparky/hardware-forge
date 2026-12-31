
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

// The settings panel: index.html renders it as #controls-container (older builds called it #params-container)
function getParamsPanel() {
  return document.getElementById("controls-container") || document.getElementById("params-container");
}

function ensureParamInputExists(paramName, defaultVal) {
  var el = document.querySelector('[data-param="' + paramName + '"]');
  if (!el) {
    var cont = getParamsPanel();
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
          if (unitSel) unitSel.value = (typeof hfNativeUnit === "function" ? hfNativeUnit(paramName) : "mm");
        }
      }
    }
  } else {
    el.value = String(val);
    // a slider setting has a number box beside it, and that box is what collectParams reads
    var box = el.nextElementSibling;
    if (el.type === "range" && box && box.tagName === "INPUT" && box.type === "number") box.value = String(val);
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
    if (m && m.material) m.material.color.set(window.modelColor || 0x3b82f6);

    if (fname === "01_fasteners.scad") {
      renderFastener2D(card, vals);
    } else if (fname === "03_wheels_pulleys.scad") {
      renderWheel2D(card, vals);
    } else if (fname === "22_hinges.scad") {
      renderHinge2D(card, vals);
    } else if (fname === "02_gears.scad") {
      renderGear2D(card, vals);
    } else if (fname === "20_dowels.scad") {
      renderDowel2D(card, vals);
    } else if (fname === "21_shims_wedges.scad") {
      renderShim2D(card, vals);
    } else if (fname === "13_fan_louver_grill.scad") {
      renderFanGrill2D(card, vals);
    } else if (fname === "14_desk_cable_grommet.scad") {
      renderGrommet2D(card, vals);
    } else if (fname === "15_slotted_cable_duct.scad") {
      renderDuct2D(card, vals);
    } else if (fname === "16_plant_pot_grid.scad") {
      renderPotGrid2D(card, vals);
    } else if (fname === "17_cabinet_shelf_pin.scad") {
      renderShelfPin2D(card, vals);
    } else if (fname === "18_bottle_syringe_clip.scad") {
      renderBottleClip2D(card, vals);
    } else if (fname === "19_gusset_l_bracket.scad") {
      renderGusset2D(card, vals);
    } else if (fname === "23_extrusion_accessories.scad") {
      renderExtrusion2D(card, vals);
    } else if (fname === "24_feet_bumpers.scad") {
      renderFeet2D(card, vals);
    } else if (fname === "25_latches_snapfits.scad") {
      renderLatch2D(card, vals);
    } else if (fname === "26_tags_plates.scad") {
      renderTag2D(card, vals);
    } else if (fname === "27_pivots_flexures.scad") {
      renderPivot2D(card, vals);
    } else if (fname === "28_camera_mounts.scad") {
      renderCamera2D(card, vals);
    } else if (fname === "29_hooks_hangers.scad") {
      renderHook2D(card, vals);
    } else if (fname === "30_appliance_knobs.scad") {
      renderApplianceKnob2D(card, vals);
    } else if (fname === "31_cable_management.scad") {
      renderCable2D(card, vals);
    } else if (fname === "40_bearing_mounts.scad") {
      renderBearingMount2D(card, vals);
    } else if (fname === "41_hose_adapters.scad") {
      renderHoseAdapter2D(card, vals);
    } else if (fname === "42_tool_holders.scad") {
      renderToolHolder2D(card, vals);
    } else if (fname === "43_french_cleats.scad") {
      renderFrenchCleat2D(card, vals);
    } else if (fname === "44_pipe_connectors.scad") {
      renderPipeConnector2D(card, vals);
    } else if (fname === "45_shaft_couplers.scad") {
      renderShaftCoupler2D(card, vals);
    } else if (fname === "46_board_cases.scad") {
      renderBoardCase2D(card, vals);
    } else if (fname === "47_raceway_fittings.scad") {
      renderRacewayFitting2D(card, vals);
    } else if (fname === "48_jars.scad") {
      renderJar2D(card, vals);
    } else if (fname === "39_caster_stem_adapter.scad") {
      renderCasterAdapter2D(card, vals);
    } else if (fname === "37_qr_placard.scad") {
      renderQRPlacard2D(card, vals);
    } else if (fname === "32_vbelt_pulleys.scad") {
      renderVBelt2D(card, vals);
    } else if (fname === "33_pegboard.scad") {
      renderPegboard2D(card, vals);
    } else if (fname === "34_gridfinity.scad") {
      renderGridfinity2D(card, vals);
    } else if (fname === "35_desk_wall_brace.scad") {
      renderWallBrace2D(card, vals);
    } else if (fname === "38_desk_edge_mount.scad") {
      renderDeskEdgeMount2D(card, vals);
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
// Shared helpers for the visual panels below
// ============================================================================
var VIS = {
  bg: "#0b1220", body: "#64748b", body2: "#94a3b8", hole: "#0b1220",
  num: function(vals, k, d) { var v = parseFloat(vals[k]); return isNaN(v) ? d : v; },
  f1: function(x) { return (Math.round(x * 10 + 1e-9) / 10).toString(); },
  svgOpen: function(w, h, width) { return '<svg viewBox="0 0 ' + w + ' ' + h + '" style="width:' + (width || "100%") + '; height:auto; background:#0b1220; border-radius:4px;">'; },
  text: function(x, y, txt, color, anchor, size) {
    return '<text x="' + x.toFixed(1) + '" y="' + y.toFixed(1) + '" fill="' + (color || "#cbd5e1") + '" font-size="' + (size || 10) + '" text-anchor="' + (anchor || "middle") +
           '" font-family="sans-serif" stroke="#0b1220" stroke-width="3" paint-order="stroke">' + txt + '</text>';
  },
  dimH: function(x0, x1, y, label, color) {
    return '<line x1="' + x0.toFixed(1) + '" y1="' + y.toFixed(1) + '" x2="' + x1.toFixed(1) + '" y2="' + y.toFixed(1) + '" stroke="' + color + '"/>' +
      '<line x1="' + x0.toFixed(1) + '" y1="' + (y - 4).toFixed(1) + '" x2="' + x0.toFixed(1) + '" y2="' + (y + 4).toFixed(1) + '" stroke="' + color + '"/>' +
      '<line x1="' + x1.toFixed(1) + '" y1="' + (y - 4).toFixed(1) + '" x2="' + x1.toFixed(1) + '" y2="' + (y + 4).toFixed(1) + '" stroke="' + color + '"/>' +
      VIS.text((x0 + x1) / 2, y - 5, label, color);
  },
  dimV: function(x, y0, y1, label, color, side) {
    var tx = x + (side === "left" ? -5 : 5);
    return '<line x1="' + x.toFixed(1) + '" y1="' + y0.toFixed(1) + '" x2="' + x.toFixed(1) + '" y2="' + y1.toFixed(1) + '" stroke="' + color + '"/>' +
      '<line x1="' + (x - 4).toFixed(1) + '" y1="' + y0.toFixed(1) + '" x2="' + (x + 4).toFixed(1) + '" y2="' + y0.toFixed(1) + '" stroke="' + color + '"/>' +
      '<line x1="' + (x - 4).toFixed(1) + '" y1="' + y1.toFixed(1) + '" x2="' + (x + 4).toFixed(1) + '" y2="' + y1.toFixed(1) + '" stroke="' + color + '"/>' +
      VIS.text(tx, (y0 + y1) / 2 + 3, label, color, side === "left" ? "end" : "start");
  },
  bed: function(x0, x1, y) { return '<line x1="' + x0.toFixed(1) + '" y1="' + y.toFixed(1) + '" x2="' + x1.toFixed(1) + '" y2="' + y.toFixed(1) + '" stroke="#16a34a" stroke-width="1.5"/>'; },
  poly: function(pts, fill, extra) { return '<polygon points="' + pts.map(function(p) { return p[0].toFixed(2) + "," + p[1].toFixed(2); }).join(" ") + '" fill="' + fill + '"' + (extra || "") + '/>'; },
  slider: function(label, key, min, max, step, val, color) {
    return '<div style="display:flex; align-items:center; gap:6px; margin-bottom:3px;"><span style="font-size:0.72rem; color:' + color + '; width:125px;">' + label + ': <strong>' + val + '</strong></span><input type="range" min="' + min + '" max="' + max + '" step="' + step + '" value="' + val + '" style="flex:1; accent-color:' + color + ';" oninput="setParamFromVisual(\'' + key + '\', this.value)"></div>';
  },
  title: function(t) { return '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 ' + t + '</strong></div>'; },
  info: function(t) { return '<div style="font-size:0.7rem; color:#cbd5e1; margin:4px 0;">' + t + '</div>'; },
  warn: function(list) { return list.length ? '<div style="font-size:0.72rem; color:#f87171; margin-bottom:4px;">⚠️ ' + list.join("<br>⚠️ ") + '</div>' : ""; }
};

// ============================================================================
// EXTRUSION ACCESSORIES: the profile's end view with the accessory in the top slot (to scale)
// ============================================================================
function renderExtrusion2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var prof = vals.profile || "2020", acc = vals.accessory || "t_nut_slide";
  var P = prof === "3030" ? [30, 8.2, 2.2, 16.5, 9.0, 6, 6.8] : prof === "4040" ? [40, 8.2, 4.3, 20.0, 12.2, 8, 6.8] : [20, 6.2, 1.8, 11.0, 6.1, 5, 4.2];
  var SZ = P[0], SLOT = n("slot_override", 0) > 0 ? n("slot_override", 0) : P[1], LIP = n("lip_override", 0) > 0 ? n("lip_override", 0) : P[2], CAVW = P[3], CAVD = P[4], BORE = P[6];
  var CLR = n("slot_clearance", 0.15);
  var NECK_W = SLOT - 2 * CLR, NECK_H = Math.max(0.6, LIP - 0.3), BODY_W = CAVW - 2 * CLR - 0.6, BODY_H = Math.max(1.6, CAVD - LIP - 0.5);
  var SW = 360, SH = 220, extra = acc === "panel_clip" ? n("panel_thickness", 3) + 4 : acc === "cable_clip" ? n("cable_d", 6) + 6 : 4;
  var sc = Math.min((SW - 40) / SZ, (SH - 40) / (SZ + extra * 1.1)), cx = SW / 2, cy = SH - 18 - SZ / 2 * sc;
  var X = function(x) { return cx + x * sc; }, Y = function(y) { return cy - y * sc; };   // y up, origin at the profile centre
  var alu = "#94a3b8", part = "#f59e0b", svg = VIS.svgOpen(SW, SH);
  // profile with four T-slots and the centre bore
  svg += '<rect x="' + X(-SZ / 2) + '" y="' + Y(SZ / 2) + '" width="' + SZ * sc + '" height="' + SZ * sc + '" rx="' + 1.5 * sc + '" fill="' + alu + '"/>';
  for (var r = 0; r < 4; r++) {
    var slotPoly = [[-SLOT / 2, SZ / 2 + 0.01], [SLOT / 2, SZ / 2 + 0.01], [SLOT / 2, SZ / 2 - LIP], [CAVW / 2, SZ / 2 - LIP], [CAVW / 2 * 0.55, SZ / 2 - CAVD], [-CAVW / 2 * 0.55, SZ / 2 - CAVD], [-CAVW / 2, SZ / 2 - LIP], [-SLOT / 2, SZ / 2 - LIP]];
    svg += '<g transform="rotate(' + (r * 90) + ' ' + cx + ' ' + cy + ')">' + VIS.poly(slotPoly.map(function(p) { return [X(p[0]), Y(p[1])]; }), VIS.bg) + '</g>';
  }
  svg += '<circle cx="' + cx + '" cy="' + cy + '" r="' + BORE / 2 * sc + '" fill="' + VIS.bg + '"/>';
  var T = function(pts) { return VIS.poly(pts.map(function(p) { return [X(p[0]), Y(p[1])]; }), part, ' stroke="#fde68a" stroke-width="0.6"'); };
  var top = SZ / 2, info = "";
  if (acc === "t_nut_slide" || acc === "t_nut_twist") {
    var y0 = top - LIP - BODY_H + (acc === "t_nut_twist" ? 0 : 0.3);   // body bottom
    if (acc === "t_nut_slide") {
      var c = Math.min(1.2, BODY_H * 0.4);
      svg += T([[-BODY_W / 2, y0], [BODY_W / 2, y0], [BODY_W / 2, y0 + BODY_H - c], [BODY_W / 2 - c, y0 + BODY_H], [NECK_W / 2, y0 + BODY_H], [NECK_W / 2, y0 + BODY_H + NECK_H], [-NECK_W / 2, y0 + BODY_H + NECK_H], [-NECK_W / 2, y0 + BODY_H], [-BODY_W / 2 + c, y0 + BODY_H], [-BODY_W / 2, y0 + BODY_H - c]]);
      info = 'Slide-in T-nut (orange): ' + VIS.f1(NECK_W) + ' mm neck in the ' + SLOT + ' mm slot, ' + VIS.f1(BODY_W) + ' mm body under the ' + LIP + ' mm lips.';
    } else {
      var th = Math.min(BODY_H, CAVD - LIP - 0.3);
      svg += T([[-BODY_W / 2, top - LIP - th], [BODY_W / 2, top - LIP - th], [BODY_W / 2, top - LIP - 0.01], [-BODY_W / 2, top - LIP - 0.01]]);
      svg += '<rect x="' + X(-NECK_W / 2) + '" y="' + Y(top + th * 0.2) + '" width="' + NECK_W * sc + '" height="' + th * sc + '" fill="none" stroke="#fde68a" stroke-dasharray="3,2"/>';
      info = 'Twist-in T-nut: goes in lengthwise through the ' + SLOT + ' mm slot (dashed), then turns 90° to sit ' + VIS.f1(BODY_W) + ' mm across under the lips (orange).';
    }
    svg += '<line x1="' + cx + '" y1="' + Y(top + 6) + '" x2="' + cx + '" y2="' + Y(y0 - 1) + '" stroke="#e2e8f0" stroke-dasharray="2,2"/>' + VIS.text(cx + 6, Y(top + 4), "screw", "#e2e8f0", "start", 9);
  } else if (acc === "slot_cover" || acc === "cable_clip") {
    var lw = SLOT - 2 * CLR, lt = Math.max(0.9, lw * 0.2), lh = LIP + 1.0, barb = Math.min(0.6, (CAVW - SLOT) / 4), capw = acc === "slot_cover" ? SLOT + 2.4 : Math.max(SLOT + 2.4, n("cable_d", 6) + 2 * Math.max(1.4, n("cable_d", 6) * 0.18) + 0.4);
    var capt = acc === "slot_cover" ? 1.2 : 1.6;
    svg += T([[-capw / 2, top], [capw / 2, top], [capw / 2, top + capt], [-capw / 2, top + capt]]);
    [-1, 1].forEach(function(sd) {
      var x0 = sd > 0 ? lw / 2 - lt : -lw / 2;
      svg += T([[x0, top - lh], [x0 + lt, top - lh], [x0 + lt, top], [x0, top]]);
      svg += T([[sd * lw / 2, top - lh], [sd * (lw / 2 + barb), top - lh + 0.7], [sd * lw / 2, top - lh + 1.4]]);
    });
    if (acc === "cable_clip") {
      var cd = n("cable_d", 6), ri = cd / 2 + 0.2, wl = Math.max(1.4, cd * 0.18), ccy = top + capt + ri - 0.3;
      svg += '<circle cx="' + cx + '" cy="' + Y(ccy) + '" r="' + (ri + wl) * sc + '" fill="' + part + '"/><circle cx="' + cx + '" cy="' + Y(ccy) + '" r="' + ri * sc + '" fill="' + VIS.bg + '"/>';
      svg += '<rect x="' + X(-cd * 0.375) + '" y="' + Y(ccy + ri + wl + 1) + '" width="' + cd * 0.75 * sc + '" height="' + (ri + wl + 1) * sc + '" fill="' + VIS.bg + '"/>';
      svg += '<circle cx="' + cx + '" cy="' + Y(ccy) + '" r="' + cd / 2 * sc + '" fill="none" stroke="#38bdf8" stroke-dasharray="2,2"/>';
      info = 'Cable clip: the legs snap past the ' + LIP + ' mm lips; the Ø' + cd + ' mm cable (blue) presses in through the top.';
    } else info = 'Slot cover: a ' + VIS.f1(capw) + ' mm cap over the slot; the legs snap past the ' + LIP + ' mm lips.';
  } else if (acc === "panel_clip") {
    var pt = n("panel_thickness", 3), ov = n("panel_overlap", 6), H = pt + 2.4, Mm = n("screw_size", 0) || P[5], headD = Mm * 1.9 + 0.6;
    var step = Math.max(headD / 2 + 1, SLOT / 2 + 1.5), back = Math.max(headD / 2 + 2, 6), reach = step + ov;
    svg += '<rect x="' + X(step) + '" y="' + Y(top + pt) + '" width="' + (ov + SZ / 2 + 4) * sc + '" height="' + pt * sc + '" fill="#38bdf8" opacity="0.7"/>' + VIS.text(X(step + ov + 4), Y(top + pt / 2) + 3, "panel", "#e0f2fe", "middle", 9);
    svg += T([[-back, top], [step, top], [step, top + pt], [reach, top + pt], [reach, top + H], [-back, top + H]]);
    info = 'Panel clip: the ' + pt + ' mm panel (blue) rests on the extrusion face; the clip reaches ' + ov + ' mm over its edge and presses it down, with an M' + Mm + ' screw into a T-nut.';
  } else if (acc === "end_cap") {
    svg += '<rect x="' + X(-SZ / 2) + '" y="' + Y(SZ / 2) + '" width="' + SZ * sc + '" height="' + SZ * sc + '" rx="' + 1.5 * sc + '" fill="' + part + '" opacity="0.35"/>';
    info = 'End cap (orange, seen end-on): covers the end, with a tab into each slot and a pin into the Ø' + BORE + ' mm centre bore.';
  } else {
    info = 'Corner bracket: two ' + (SZ * n("bracket_legs", 1)) + ' mm legs, ' + n("bracket_thickness", 4) + ' mm thick, as wide as the profile (' + SZ + ' mm)' + (String(vals.alignment_keys) !== "false" ? ', with keys that sit in the ' + SLOT + ' mm slots to keep the joint square' : '') + '.';
  }
  svg += VIS.dimH(X(-SZ / 2), X(SZ / 2), SH - 6, prof + " profile, " + SLOT + " mm slot, " + LIP + " mm lip", "#cbd5e1");
  svg += '</svg>';
  var html = VIS.title("Extrusion — end view (to scale)") + svg + VIS.info(info + ' If parts are tight or loose in your extrusion, measure the slot and use the Slot Opening / Lip overrides.');
  if (acc === "slot_cover") html += VIS.slider("Length (mm)", "cover_length", 20, 300, 5, n("cover_length", 100), "#cbd5e1");
  if (acc === "cable_clip") html += VIS.slider("Cable Ø (mm)", "cable_d", 2, 16, 0.5, n("cable_d", 6), "#38bdf8");
  if (acc === "panel_clip") html += VIS.slider("Panel thickness (mm)", "panel_thickness", 1, 10, 0.5, n("panel_thickness", 3), "#38bdf8") + VIS.slider("Overlap (mm)", "panel_overlap", 3, 15, 0.5, n("panel_overlap", 6), "#cbd5e1");
  if (acc === "corner_bracket") html += VIS.slider("Thickness (mm)", "bracket_thickness", 2.5, 8, 0.5, n("bracket_thickness", 4), "#cbd5e1");
  html += VIS.slider("Slot clearance /side", "slot_clearance", 0, 0.4, 0.05, CLR, "#cbd5e1");
  card.innerHTML = html;
}

// ============================================================================
// FEET & BUMPERS: cross-section to scale
// ============================================================================
function renderFeet2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.foot_type || "dome_bumper", SW = 360, SH = 170, svg = VIS.svgOpen(SW, SH), info = "", sliders = "", warn = [];
  var tpu = "#f97316";
  if (type === "dome_bumper" || type === "round_pad" || type === "square_pad") {
    var D = n("foot_size", 12), H = n("foot_height", 3), sc = Math.min((SW - 60) / D, (SH - 50) / H, 12), cx = SW / 2, by = SH - 24;
    var X = function(x) { return cx + x * sc; }, Y = function(z) { return by - z * sc; };
    if (type === "dome_bumper") {
      var r = D / 2, R = (r * r + H * H) / (2 * H), pts = [];
      for (var k = 0; k <= 40; k++) { var x = -r + 2 * r * k / 40; pts.push([X(x), Y(H - R + Math.sqrt(Math.max(0, R * R - x * x)))]); }
      svg += VIS.poly(pts.concat([[X(r), Y(0)], [X(-r), Y(0)]]), tpu);
    } else {
      var ch = Math.min(0.8, H * 0.25);
      svg += VIS.poly([[X(-D / 2), Y(0)], [X(D / 2), Y(0)], [X(D / 2), Y(H - (type === "round_pad" ? ch : 0))], [X(D / 2 - (type === "round_pad" ? ch : 0)), Y(H)], [X(-D / 2 + (type === "round_pad" ? ch : 0)), Y(H)], [X(-D / 2), Y(H - (type === "round_pad" ? ch : 0))]], tpu);
    }
    var m = vals.mount || "adhesive";
    if (m === "screw") {
      var ss = n("screw_size", 3.5), hole = ss + 0.3, csd = ss * 2 + 0.6, csh = (csd - hole) / 2;
      svg += '<rect x="' + X(-hole / 2) + '" y="' + Y(H) + '" width="' + hole * sc + '" height="' + H * sc + '" fill="' + VIS.bg + '"/>' + VIS.poly([[X(-hole / 2), Y(H - csh)], [X(hole / 2), Y(H - csh)], [X(csd / 2), Y(H + 0.01)], [X(-csd / 2), Y(H + 0.01)]], VIS.bg);
      if (csd > D - 2 || H < csh + 1) warn.push("The countersink is too big for this foot. Use a bigger or taller foot, or a smaller screw.");
    } else if (m === "magnet") {
      var md = n("magnet_d", 8) + n("magnet_fit", 0.1), mt = n("magnet_t", 2) + 0.2;
      svg += '<rect x="' + X(-md / 2) + '" y="' + Y(mt) + '" width="' + md * sc + '" height="' + mt * sc + '" fill="#64748b"/>' + VIS.text(cx, Y(mt / 2) + 3, "magnet", "#e2e8f0", "middle", 9);
      if (md > D - 2 || mt > H - 0.8) warn.push("The magnet doesn't fit this foot.");
    }
    svg += '<line x1="' + X(-D / 2 - 6) + '" y1="' + Y(0) + '" x2="' + X(D / 2 + 6) + '" y2="' + Y(0) + '" stroke="#d6a46b" stroke-width="2"/>' + VIS.text(X(-D / 2 - 6), Y(0) + 12, "furniture side (back)", "#d6a46b", "start", 9);
    svg += VIS.dimH(X(-D / 2), X(D / 2), 14, "Ø" + D, "#fcd34d") + VIS.dimV(X(D / 2) + 10, Y(0), Y(H), H + " mm", "#93c5fd");
    info = (type === "dome_bumper" ? "Dome bumper" : type === "round_pad" ? "Round foot" : "Square foot") + ", cross-section. Printed back-down; print in TPU for grip.";
    sliders = VIS.slider("Size (mm)", "foot_size", 6, 60, 1, D, "#fcd34d") + VIS.slider("Height (mm)", "foot_height", 1, 25, 0.5, H, "#93c5fd");
  } else if (type === "leg_cap") {
    var A = n("leg_size", 25), cl = n("cap_clearance", 0.15), wall = Math.max(1.6, A * 0.07), dep = n("cap_depth", 15), fl = n("cap_floor", 3), felt = n("felt_recess", 0);
    var W = A + 2 * (cl + wall), Ht = fl + dep, sc2 = Math.min((SW - 80) / (W + 2), (SH - 40) / (Ht + 8)), cx2 = SW / 2, by2 = SH - 18;
    var X2 = function(x) { return cx2 + x * sc2; }, Y2 = function(z) { return by2 - z * sc2; };
    svg += '<rect x="' + X2(-A / 2) + '" y="' + Y2(Ht + 8) + '" width="' + A * sc2 + '" height="' + (dep + 8) * sc2 + '" fill="#a16207" opacity="0.55"/>' + VIS.text(cx2, Y2(Ht + 3), "leg", "#fde68a", "middle", 10);
    [-1, 1].forEach(function(sd) { svg += '<rect x="' + Math.min(X2(sd * (A / 2 + cl)), X2(sd * W / 2)) + '" y="' + Y2(Ht) + '" width="' + wall * sc2 + '" height="' + Ht * sc2 + '" fill="' + tpu + '"/>'; });
    svg += '<rect x="' + X2(-W / 2 - 1) + '" y="' + Y2(fl) + '" width="' + (W + 2) * sc2 + '" height="' + fl * sc2 + '" fill="' + tpu + '"/>';
    if (felt > 0) svg += '<rect x="' + X2(-W / 2 + 1.5) + '" y="' + Y2(felt) + '" width="' + (W - 3) * sc2 + '" height="' + felt * sc2 + '" fill="' + VIS.bg + '"/>';
    svg += VIS.dimH(X2(-A / 2), X2(A / 2), Y2(Ht + 8) - 6, (vals.leg_shape === "square" ? "" : "Ø") + A + " mm leg", "#fcd34d") + VIS.dimV(X2(W / 2) + 12, Y2(fl), Y2(Ht), dep + " up the leg", "#93c5fd");
    info = "Leg cap, cross-section: slides " + dep + " mm up the leg with a " + fl + " mm floor pad" + (felt > 0 ? " and a " + felt + " mm recess for a felt pad" : "") + ". Small ribs inside grip the leg.";
    sliders = VIS.slider("Leg size (mm)", "leg_size", 8, 60, 0.5, A, "#fcd34d") + VIS.slider("Depth (mm)", "cap_depth", 5, 40, 1, dep, "#93c5fd") + VIS.slider("Floor (mm)", "cap_floor", 1, 8, 0.5, fl, "#cbd5e1");
  } else {
    var LT = n("level_thread", 8), tr = n("level_travel", 20), pd = n("level_pad_d", 30), plD = Math.max(LT * 4, 30), plH = Math.max(LT * 0.9, 6), nh = Math.max(LT * 0.6, 4);
    var tot = 6 + 5 + tr + LT, sc3 = Math.min((SW - 60) / Math.max(pd, plD), (SH - 30) / (tot + 4)), cx3 = SW / 2, by3 = SH - 14;
    var X3 = function(x) { return cx3 + x * sc3; }, Y3 = function(z) { return by3 - z * sc3; };
    svg += '<rect x="' + X3(-pd / 2) + '" y="' + Y3(6) + '" width="' + pd * sc3 + '" height="' + 6 * sc3 + '" rx="' + sc3 + '" fill="' + tpu + '"/>';
    svg += '<rect x="' + X3(-LT * 0.92) + '" y="' + Y3(11) + '" width="' + LT * 1.84 * sc3 + '" height="' + 5 * sc3 + '" fill="#64748b"/>';
    svg += '<rect x="' + X3(-LT / 2) + '" y="' + Y3(tot) + '" width="' + LT * sc3 + '" height="' + (tot - 11) * sc3 + '" fill="#94a3b8"/>';
    for (var z = 11.5; z < tot - 1; z += 1.5) svg += '<line x1="' + X3(-LT / 2) + '" y1="' + Y3(z) + '" x2="' + X3(LT / 2) + '" y2="' + Y3(z + 0.75) + '" stroke="#475569"/>';
    var nutZ = 11 + tr * 0.35;
    svg += '<rect x="' + X3(-LT * 1.15) + '" y="' + Y3(nutZ + nh) + '" width="' + LT * 2.3 * sc3 + '" height="' + nh * sc3 + '" fill="#cbd5e1"/>' + VIS.text(X3(LT * 1.15) + 6, Y3(nutZ + nh / 2) + 3, "lock nut", "#cbd5e1", "start", 9);
    var plZ = tot - plH;
    svg += '<rect x="' + X3(-plD / 2) + '" y="' + Y3(plZ + 3) + '" width="' + plD * sc3 + '" height="' + 3 * sc3 + '" fill="#e2e8f0"/><rect x="' + X3(-LT * 0.95) + '" y="' + Y3(tot) + '" width="' + LT * 1.9 * sc3 + '" height="' + plH * sc3 + '" fill="#e2e8f0" opacity="0.8"/>';
    svg += VIS.text(X3(plD / 2) + 6, Y3(plZ + 1.5) + 3, "plate (screws under furniture)", "#e2e8f0", "start", 9);
    svg += VIS.dimV(X3(-plD / 2) - 10, Y3(11), Y3(11 + tr), tr + " mm adjust", "#93c5fd", "left");
    var LTN = { "6.35": '1/4"-20', "7.938": '5/16"-18', "9.525": '3/8"-16', "12.7": '1/2"-13' }[String(LT)] || ("M" + LT);
    info = "Leveling foot " + LTN + ", assembled: the plate screws under the furniture, the foot threads in to set the height, the knurled nut locks it.";
    sliders = VIS.slider("Adjustment (mm)", "level_travel", 5, 50, 1, tr, "#93c5fd") + VIS.slider("Pad Ø (mm)", "level_pad_d", 15, 60, 1, pd, "#f97316");
  }
  svg += '</svg>';
  card.innerHTML = VIS.title("Feet & Bumpers — cross-section (to scale)") + svg + VIS.info(info) + VIS.warn(warn) + sliders;
}

// ============================================================================
// TAGS & PLATES: the plate to scale with its text, icon/logo and border, in two preview colors
// ============================================================================
var TAG_COLORS = (function() { try { return JSON.parse(localStorage.getItem("hf_tag_colors")) || ["#475569", "#fbbf24"]; } catch (e) { return ["#475569", "#fbbf24"]; } })();
function setTagColor(i, v) {
  TAG_COLORS[i] = v;
  try { localStorage.setItem("hf_tag_colors", JSON.stringify(TAG_COLORS)); } catch (e) {}
  updateMaster2DDesigner(false);
  if (typeof recolorPartMeshes === "function") recolorPartMeshes();   // the colored 3D preview too
}
function tagSplit(s, sep) { return String(s).split(sep); }
function renderTag2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.tag_type || "label_plate", style = vals.text_style || "inlay", font = vals.font || "Liberation Sans:style=Bold";
  // same layout arithmetic as 26_tags_plates.scad
  var entries = (vals.batch_text || "").trim() ? tagSplit(vals.batch_text, ";").map(function(e) { return e.trim(); }).filter(Boolean).map(function(e) { return tagSplit(e, "|").map(function(l) { return l.trim(); }); })
                                              : [vals.line2 ? [vals.line1 || "", vals.line2] : [vals.line1 || ""]];
  var copies = Math.max(1, n("copies", 1)), N = entries.length * copies;
  // art slots, same rules as the generator
  var logo = vals.logo_file || "", logo2 = vals.logo2_file || "";
  var art1 = (vals.icon || "none") === "none" && logo ? "logo" : (vals.icon || "none"), art2 = vals.icon2 || "none";
  var artOk = function(k) { return k !== "none" && (k !== "logo" || logo) && (k !== "logo2" || logo2); };
  var arts = [];
  if (artOk(art1)) arts.push([art1, vals.icon_place || "left"]);
  if (artOk(art2)) arts.push([art2, vals.icon2_place === "only" ? "right" : (vals.icon2_place || "right")]);
  var logoOnly = arts.length > 0 && arts[0][0] === art1 && vals.icon_place === "only";
  var sideList = function(sd) { return logoOnly ? [] : arts.filter(function(a) { return a[1] === sd || a[1] === "both"; }).map(function(a) { return a[0]; }); };
  var bandList = function(sd) { return logoOnly ? [] : arts.filter(function(a) { return a[1] === sd; }).map(function(a) { return a[0]; }); };
  var LA = sideList("left"), RA = sideList("right"), TA = bandList("top"), BA = bandList("bottom");
  var BW = vals.border === "bold" ? 1.8 : vals.border === "thin" ? 1.0 : 0, M = Math.max(2, BW + 1.2), H = Math.max(8, n("plate_h", 20)), T = n("plate_t", 2);
  var asz = n("art_size", 0), BAND = asz > 0 ? asz : (H - 2 * M) * 0.4;
  var TY0 = -H / 2 + M + (BA.length ? BAND + 1.5 : 0), TY1 = H / 2 - M - (TA.length ? BAND + 1.5 : 0), TH = Math.max(2, TY1 - TY0), TYC = (TY0 + TY1) / 2;
  var SIDE = asz > 0 ? asz : TH + 1.5, LAW = LA.length * (SIDE + 2), RAW = RA.length * (SIDE + 2), BANDW = Math.max(TA.length, BA.length) * (BAND + 2);
  var sd = n("screw_d", 3.5), rh = n("ring_hole", 5), mount = vals.mount || "none";
  var LZ = type === "keychain" ? rh + 5 : (type === "label_plate" && mount === "screws") ? sd * 2 + 6 : 0, RZ = (type === "label_plate" && mount === "screws") ? sd * 2 + 6 : 0;
  var UPW = [.722,.722,.722,.722,.667,.611,.778,.722,.278,.556,.722,.611,.833,.722,.778,.667,.778,.722,.667,.611,.722,.667,.944,.667,.667,.611];
  var LOW = [.556,.611,.556,.611,.556,.333,.611,.611,.278,.278,.556,.278,.889,.611,.611,.611,.611,.389,.556,.333,.611,.556,.778,.556,.556,.5];
  var mono = font.indexOf("Mono") >= 0, narrow = font.indexOf("Narrow") >= 0;
  var adv = function(c) { var u = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".indexOf(c), l = "abcdefghijklmnopqrstuvwxyz".indexOf(c); return u >= 0 ? UPW[u] : l >= 0 ? LOW[l] : "0123456789".indexOf(c) >= 0 ? 0.556 : c === " " ? 0.278 : ".,:;'|!il".indexOf(c) >= 0 ? 0.3 : "-/()[]".indexOf(c) >= 0 ? 0.36 : 0.6; };
  var lineEm = function(l) { if (mono) return l.length * 0.6; var t = 0; for (var i = 0; i < l.length; i++) t += adv(l[i]); return t * (narrow ? 0.82 : 1); };
  var maxEm = function(e) { return Math.max.apply(null, e.map(lineEm).concat([0.1])); };
  var hMax = function(k) { return TH / (k + 0.4 * (k - 1)); }, ts = n("text_size", 0);
  var sBase = function(e) { return ts > 0 ? Math.min(ts, hMax(e.length)) : hMax(e.length) * (e.length === 1 ? 0.65 : 0.85); };
  var W = n("plate_w", 0) > 0 ? n("plate_w", 0) : Math.min(180, Math.max.apply(null, entries.map(function(e) { return Math.max(H, logoOnly ? H : Math.max(BANDW + 2 * M, LZ + RZ + 2 * M + LAW + RAW + maxEm(e) * 1.36 * sBase(e))); })));
  var TX0 = -W / 2 + LZ + M + LAW, TX1 = W / 2 - RZ - M - RAW;
  var e0 = entries[0] || [""], s0 = Math.max(2, Math.min(sBase(e0), (TX1 - TX0) / Math.max(0.1, maxEm(e0) * 1.36)));
  var tab = type === "cable_flag" ? Math.max(14, n("cable_d", 8) * 0.9 + 10) : 0;
  var SW = 380, SH = 170, sc = Math.min((SW - 70) / (W + tab), (SH - 50) / H), cx = (SW - 30) / 2 + tab * sc / 2, cy = SH / 2 - 6;
  var X = function(x) { return cx + x * sc; }, Y = function(y) { return cy - y * sc; };
  var base = TAG_COLORS[0], ink = style === "recessed" ? "#0b1220" : TAG_COLORS[1], cr = Math.min(n("corner_r", 3), H / 2 - 0.5);
  var svg = VIS.svgOpen(SW, SH), warn = [];
  if (type === "cable_flag") svg += '<rect x="' + X(-W / 2 - tab) + '" y="' + Y(Math.min(H, 14) / 2) + '" width="' + (tab + 2) * sc + '" height="' + Math.min(H, 14) * sc + '" rx="' + 2 * sc + '" fill="' + base + '"/>' +
    [-1, 1].map(function(sd2) { return '<rect x="' + X(-W / 2 - tab / 2 + sd2 * (Math.min(tab, n("cable_d", 8) + 5) / 2 - 1.5) - 1.2) + '" y="' + Y(2.75) + '" width="' + 2.4 * sc + '" height="' + 5.5 * sc + '" fill="' + VIS.bg + '"/>'; }).join("");
  svg += '<rect x="' + X(-W / 2) + '" y="' + Y(H / 2) + '" width="' + W * sc + '" height="' + H * sc + '" rx="' + cr * sc + '" fill="' + base + '"/>';
  if (BW > 0) svg += '<rect x="' + X(-W / 2 + BW / 2) + '" y="' + Y(H / 2 - BW / 2) + '" width="' + (W - BW) * sc + '" height="' + (H - BW) * sc + '" rx="' + Math.max(0, cr - BW / 2) * sc + '" fill="none" stroke="' + ink + '" stroke-width="' + BW * sc + '"/>';
  if (type === "keychain") svg += '<circle cx="' + X(-W / 2 + rh / 2 + 2.5) + '" cy="' + Y(0) + '" r="' + rh / 2 * sc + '" fill="' + VIS.bg + '"/>';
  if (type === "label_plate" && mount === "screws") [-1, 1].forEach(function(sd2) { svg += '<circle cx="' + X(sd2 * (W / 2 - sd - 3)) + '" cy="' + Y(0) + '" r="' + (sd + 0.4) / 2 * sc + '" fill="' + VIS.bg + '" stroke="#94a3b8" stroke-width="' + sd * 0.5 * sc + '"/>'; });
  // draw one art item (icon or logo) centered at plate coords (x, y) with size sz
  var defs = '<defs><filter id="logoInk"><feFlood flood-color="' + ink + '"/><feComposite in2="SourceAlpha" operator="in"/></filter></defs>';
  var artSvg = function(kind, x, y, sz, flip) {
    if (kind === "logo" || kind === "logo2") {
      var f = kind === "logo" ? logo : logo2, px = sz * sc;
      // shown as a solid silhouette in the Text color, the way it prints (every filled shape becomes solid)
      return '<image href="/api/logo/' + f + '" filter="url(#logoInk)" x="' + (X(x) - px / 2) + '" y="' + (Y(y) - px / 2) + '" width="' + px + '" height="' + px + '" preserveAspectRatio="xMidYMid meet"/>';
    }
    var g = tagIconSvg(kind, X(x), Y(y), sz * sc, ink);
    return flip ? '<g transform="translate(' + (2 * X(x)) + ',0) scale(-1,1)">' + g + '</g>' : g;
  };
  svg += defs;
  if (logoOnly) svg += artSvg(arts[0][0], 0, 0, asz > 0 ? asz : Math.min(W, H) - 2 * M);
  LA.forEach(function(k, i) { svg += artSvg(k, -W / 2 + LZ + M + SIDE / 2 + i * (SIDE + 2), TYC, SIDE, k === "arrow"); });
  RA.forEach(function(k, i) { svg += artSvg(k, W / 2 - RZ - M - SIDE / 2 - i * (SIDE + 2), TYC, SIDE); });
  TA.forEach(function(k, i) { svg += artSvg(k, (i - (TA.length - 1) / 2) * (BAND + 2), H / 2 - M - BAND / 2, BAND); });
  BA.forEach(function(k, i) { svg += artSvg(k, (i - (BA.length - 1) / 2) * (BAND + 2), -H / 2 + M + BAND / 2, BAND); });
  if (!logoOnly) {
    var famly = mono ? "Liberation Mono, Courier New, monospace" : font.indexOf("Serif") >= 0 ? "Liberation Serif, Times New Roman, serif" : narrow ? "Liberation Sans Narrow, Arial Narrow, sans-serif" : "Liberation Sans, Arial, sans-serif";
    var bold = font.indexOf("Bold") >= 0 ? "bold" : "normal", pitch = s0 * 1.4;
    e0.forEach(function(l, i) {
      var y = TYC + (e0.length - 1) / 2 * pitch - i * pitch;
      svg += '<text x="' + X((TX0 + TX1) / 2) + '" y="' + (Y(y) + s0 * sc * 0.5) + '" font-size="' + (s0 * sc * 1.36) + '" font-family="' + famly + '" font-weight="' + bold + '" text-anchor="middle" fill="' + ink + '" textLength="' + Math.min(lineEm(l) * 1.32 * s0, TX1 - TX0) * sc + '" lengthAdjust="spacingAndGlyphs">' + escapeHtmlVis(l) + '</text>';
    });
    if ((TA.length || BA.length) && TH < 5) warn.push("Top / bottom art leaves only " + VIS.f1(TH) + " mm for the text. Make the plate taller or the art smaller.");
    if (s0 < 3.5) warn.push("Text " + VIS.f1(s0) + " mm tall is hard to print and read. Use a taller plate, fewer letters, or the Narrow font.");
    if (ts > 0 && s0 < ts - 0.05) warn.push("Text shrunk to " + VIS.f1(s0) + " mm to fit the plate.");
  }
  if (type === "desk_sign") svg += VIS.text(X(0), Y(-H / 2) + 14, "+ stand (leans " + n("sign_angle", 20) + "° back)", "#94a3b8", "middle", 9);
  svg += VIS.dimH(X(-W / 2), X(W / 2), 12, VIS.f1(W) + " mm", "#fcd34d") + VIS.dimV(X(W / 2) + 8, Y(-H / 2), Y(H / 2), H + " mm", "#93c5fd");
  svg += '</svg>';
  var styleTxt = { raised: "Raised text (" + n("text_thickness", 0.6) + " mm)", inlay: "Inlaid flush — smooth top", face_down: "Face-down flush — prints text-first, the glossy bed side is the front (shown as it will read)", recessed: "Engraved (one color)" }[style];
  var info = N + " tag" + (N > 1 ? "s" : "") + (entries.length > 1 ? " (" + entries.length + " different" + (copies > 1 ? ", × " + copies : "") + "; showing the first)" : "") + ". " + styleTxt + ". " +
    (style !== "recessed" ? "The .3MF has a <b>Base</b> and a <b>Text</b> part on each tag: give Text your second filament in the slicer (or pause and swap filament at the text layer)." : "") +
    (logo ? " Logos print as solid shapes: white areas only show if they are real cut-outs in the SVG." : "");
  var tools = '<div style="display:flex; gap:8px; align-items:center; font-size:0.72rem; color:#cbd5e1; margin:5px 0;">' +
    'Colors (2D + 3D preview): <input type="color" value="' + TAG_COLORS[0] + '" onchange="setTagColor(0, this.value)" title="Base" style="width:30px;height:22px;padding:0;border:none;background:none;">' +
    '<input type="color" value="' + TAG_COLORS[1] + '" onchange="setTagColor(1, this.value)" title="Text" style="width:30px;height:22px;padding:0;border:none;background:none;">' +
    [["logo_file", "icon", "logo", logo, "1"], ["logo2_file", "icon2", "logo2", logo2, "2"]].map(function(L, i) {
      return '<label style="' + (i === 0 ? 'margin-left:auto; ' : '') + 'cursor:pointer; color:#93c5fd; text-decoration:underline;">🖼️ Logo ' + L[4] + (L[3] ? " ✓" : "") +
        '<input type="file" accept=".svg,image/svg+xml" style="display:none" onchange="uploadTagLogo(this, \'' + L[0] + '\', \'' + L[1] + '\', \'' + L[2] + '\')"></label>' +
        (L[3] ? '<a href="#" style="color:#f87171;" title="Remove logo ' + L[4] + '" onclick="setParamFromVisual(\'' + L[0] + '\', \'\'); return false;">✕</a>' : '');
    }).join("") + '</div>';
  var sliders = VIS.slider("Plate height (mm)", "plate_h", 8, 100, 1, H, "#93c5fd") + VIS.slider("Plate width (0 = auto)", "plate_w", 0, 250, 1, n("plate_w", 0), "#fcd34d");
  card.innerHTML = VIS.title("Tag — front view (to scale)") + svg + tools + VIS.info(info) + VIS.warn(warn) + sliders;
}
// The same icon shapes as 26_tags_plates.scad (unit box, y up), drawn at (cx, cy) with size s
function tagIconSvg(name, cx, cy, s, ink) {
  var P = function(pts) { return '<polygon points="' + pts.map(function(p) { return (cx + p[0] * s).toFixed(1) + "," + (cy - p[1] * s).toFixed(1); }).join(" ") + '" fill="' + ink + '"/>'; };
  var R = function(x, y, w, h, fill) { return '<rect x="' + (cx + x * s).toFixed(1) + '" y="' + (cy - (y + h) * s).toFixed(1) + '" width="' + (w * s).toFixed(1) + '" height="' + (h * s).toFixed(1) + '" fill="' + (fill || ink) + '"/>'; };
  var C = function(x, y, d, fill) { return '<circle cx="' + (cx + x * s).toFixed(1) + '" cy="' + (cy - y * s).toFixed(1) + '" r="' + (d / 2 * s).toFixed(1) + '" fill="' + (fill || ink) + '"/>'; };
  var bg = "#475569";
  switch (name) {
    case "lightning": return P([[-0.05, 0.5], [0.32, 0.5], [0.08, 0.1], [0.3, 0.1], [-0.2, -0.5], [-0.02, -0.04], [-0.24, -0.04]]);
    case "warning": return P([[0, 0.5], [0.52, -0.42], [-0.52, -0.42]]) + '<polygon points="' + [[0, 0.3], [0.34, -0.31], [-0.34, -0.31]].map(function(p) { return (cx + p[0] * s) + "," + (cy - p[1] * s); }).join(" ") + '" fill="' + TAG_COLORS[0] + '"/>' + R(-0.045, -0.1, 0.09, 0.28) + C(0, -0.2, 0.1);
    case "ground": return R(-0.05, 0, 0.1, 0.5) + R(-0.45, -0.05, 0.9, 0.1) + R(-0.3, -0.25, 0.6, 0.1) + R(-0.15, -0.45, 0.3, 0.1);
    case "outlet": return '<rect x="' + (cx - 0.45 * s) + '" y="' + (cy - 0.5 * s) + '" width="' + 0.9 * s + '" height="' + s + '" rx="' + 0.1 * s + '" fill="' + ink + '"/>' + R(-0.205, -0.01, 0.07, 0.26, TAG_COLORS[0]) + R(0.135, -0.01, 0.07, 0.26, TAG_COLORS[0]) + C(0, -0.22, 0.16, TAG_COLORS[0]);
    case "power": return '<path d="M ' + (cx - 0.2 * s) + ' ' + (cy - 0.33 * s) + ' A ' + 0.4 * s + ' ' + 0.4 * s + ' 0 1 0 ' + (cx + 0.2 * s) + ' ' + (cy - 0.33 * s) + '" fill="none" stroke="' + ink + '" stroke-width="' + 0.11 * s + '"/>' + R(-0.055, -0.02, 0.11, 0.54);
    case "bulb": return C(0, 0.12, 0.7) + R(-0.18, -0.5, 0.36, 0.42);
    case "arrow": return P([[-0.5, -0.12], [0.08, -0.12], [0.08, -0.35], [0.5, 0], [0.08, 0.35], [0.08, 0.12], [-0.5, 0.12]]);
    case "check": return P([[-0.5, 0.02], [-0.32, 0.2], [-0.12, -0.02], [0.34, 0.46], [0.5, 0.28], [-0.12, -0.38]]);
    case "home": return P([[0, 0.5], [0.5, 0.05], [0.38, 0.05], [0.38, -0.45], [-0.38, -0.45], [-0.38, 0.05], [-0.5, 0.05]]) + R(-0.1, -0.46, 0.2, 0.34, TAG_COLORS[0]);
    case "star": var pts = []; for (var k = 0; k < 10; k++) { var r = k % 2 ? 0.21 : 0.52, a = (90 + k * 36) * Math.PI / 180; pts.push([r * Math.cos(a), r * Math.sin(a) - 0.04]); } return P(pts);
    case "heart": return C(-0.2, 0.12, 0.5) + C(0.2, 0.12, 0.5) + P([[-0.44, 0.04], [0.44, 0.04], [0, -0.48]]);
  }
  return "";
}
function escapeHtmlVis(t) { return String(t).replace(/[&<>"]/g, function(c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
async function uploadTagLogo(input, fileParam, slotParam, slotValue) {
  var f = input.files && input.files[0];
  if (!f) return;
  fileParam = fileParam || "logo_file";
  try {
    var r = await fetch("/api/logo", { method: "POST", headers: { "Content-Type": "image/svg+xml" }, body: await f.text() });
    var d = await r.json();
    if (!r.ok) throw new Error(d.detail || "Upload failed");
    // put the logo in its art slot, so it shows up right away
    if (slotParam) { var sel = document.querySelector('[data-param="' + slotParam + '"]'); if (sel) sel.value = slotValue; }
    setParamFromVisual(fileParam, d.logo_file);
    if (typeof setStatus === "function") setStatus("🖼️ Logo uploaded: " + f.name, "#10b981");
  } catch (e) {
    if (typeof setStatus === "function") setStatus("❌ " + e.message, "#ef4444");
  }
}

// ============================================================================
// GRIDFINITY: top view (compartments / pieces) + a side section of the foot and lip
// ============================================================================
function renderGridfinity2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, item = vals.item || "bin", B = function(k) { return vals[k] === true || vals[k] === "true"; };
  var GU = 42, SW = 420, SH = 230, part = "#3b82f6", part2 = "#60a5fa", svg = VIS.svgOpen(SW, SH), info = "", warn = [], sliders = "";
  if (item === "baseplate") {
    var dm = vals.fit_mode === "drawer", nx = dm ? Math.floor((n("drawer_w", 300) - 1) / GU) : n("grid_x", 2), ny = dm ? Math.floor((n("drawer_d", 400) - 1) / GU) : n("grid_y", 1);
    var px = dm ? (n("drawer_w", 300) - 1 - nx * GU) / 2 : 0.5, py = dm ? (n("drawer_d", 400) - 1 - ny * GU) / 2 : 0.5, mp = n("max_piece", 6);
    var chunks = function(k) { var c = Math.ceil(k / mp), b = Math.floor(k / c), e = k - b * c, r = []; for (var i = 0; i < c; i++) r.push(b + (i < e ? 1 : 0)); return r; };
    var cx = chunks(nx), cy = chunks(ny), W = nx * GU + 2 * px, D = ny * GU + 2 * py, sc = Math.min((SW - 40) / W, (SH - 40) / D), ox = (SW - W * sc) / 2, oy = (SH + D * sc) / 2;
    svg += '<rect x="' + ox + '" y="' + (oy - D * sc) + '" width="' + W * sc + '" height="' + D * sc + '" rx="' + 4 * sc + '" fill="' + part + '"/>';
    for (var i = 0; i < nx; i++) for (var j = 0; j < ny; j++) svg += '<rect x="' + (ox + (px + i * GU + 2.85) * sc) + '" y="' + (oy - (py + (j + 1) * GU - 2.85) * sc) + '" width="' + (GU - 5.7) * sc + '" height="' + (GU - 5.7) * sc + '" rx="' + 1.2 * sc + '" fill="' + (vals.bp_style === "frame" || !vals.bp_style ? VIS.bg : "#1e3a8a") + '"/>';
    var acc = 0; cx.slice(0, -1).forEach(function(c) { acc += c; var x = ox + (px + acc * GU) * sc; svg += '<line x1="' + x + '" y1="' + (oy - D * sc - 6) + '" x2="' + x + '" y2="' + (oy + 6) + '" stroke="#fcd34d" stroke-width="2" stroke-dasharray="5,3"/>'; });
    acc = 0; cy.slice(0, -1).forEach(function(c) { acc += c; var y = oy - (py + acc * GU) * sc; svg += '<line x1="' + (ox - 6) + '" y1="' + y + '" x2="' + (ox + W * sc + 6) + '" y2="' + y + '" stroke="#fcd34d" stroke-width="2" stroke-dasharray="5,3"/>'; });
    svg += VIS.dimH(ox, ox + W * sc, oy + 14, Math.round(W) + " mm", "#93c5fd");
    info = nx + " × " + ny + " grid (" + nx * GU + " × " + ny * GU + " mm)" + (dm ? ", with a " + px.toFixed(1) + " / " + py.toFixed(1) + " mm rim to fill the drawer" : "") + ". " +
      (cx.length * cy.length > 1 ? "Yellow lines: splits into " + cx.length * cy.length + " pieces (max " + mp + " units a side) that butt together. " : "") +
      (vals.bp_style === "magnet" ? "Solid floor with 4 magnet pockets per cell." : vals.bp_style === "solid" ? "Solid floor." : "Light frame: open bottom, least plastic.");
    sliders = dm ? "" : VIS.slider("Width (units)", "grid_x", 1, 12, 1, nx, "#93c5fd") + VIS.slider("Depth (units)", "grid_y", 1, 12, 1, ny, "#93c5fd");
  } else {
    var gx = n("grid_x", 2), gy = n("grid_y", 1), hu = n("height_u", 3), BX = gx * GU - 0.5, BY = gy * GU - 0.5, H = hu * 7, lip = vals.lip === undefined ? true : B("lip");
    var dx = item === "bits" ? 1 : n("div_x", 1), dy = item === "bits" ? 1 : n("div_y", 1), IX = BX - 2.4, IY = BY - 2.4, CW = (IX - (dx - 1) * 1.2) / dx, CD = (IY - (dy - 1) * 1.2) / dy;
    // top view (left)
    var tw = 250, sc = Math.min((tw - 20) / BX, (SH - 50) / BY), ox = 10 + (tw - 20 - BX * sc) / 2, oy = SH / 2 + 4 + BY * sc / 2;
    svg += '<rect x="' + ox + '" y="' + (oy - BY * sc) + '" width="' + BX * sc + '" height="' + BY * sc + '" rx="' + 3.75 * sc + '" fill="' + part + '"/>';
    if (item === "bits") { var af = 6.35 + n("bit_fit", 0.3), p = af + 3.2, nbx = Math.floor((BX - 6) / p), nby = Math.floor((BY - 6) / p);
      for (var a = 0; a < nbx; a++) for (var b = 0; b < nby; b++) { var hx = ox + (BX / 2 + (a - (nbx - 1) / 2) * p) * sc, hy = oy - (BY / 2 + (b - (nby - 1) / 2) * p) * sc, r = af / Math.sqrt(3) * sc, pts = [];
        for (var k = 0; k < 6; k++) pts.push([hx + r * Math.cos(k * Math.PI / 3), hy + r * Math.sin(k * Math.PI / 3)]); svg += VIS.poly(pts, VIS.bg); }
      info = nbx * nby + " × 1/4\" hex bits, " + n("bit_depth", 12) + " mm deep. ";
    } else {
      var tab = Math.min(13, CD * 0.4);
      for (var i2 = 0; i2 < dx; i2++) for (var j2 = 0; j2 < dy; j2++) { var x0 = ox + (1.2 + i2 * (CW + 1.2)) * sc, y0 = oy - (1.2 + (j2 + 1) * CD + j2 * 1.2) * sc;
        svg += '<rect x="' + x0 + '" y="' + y0 + '" width="' + CW * sc + '" height="' + CD * sc + '" rx="' + 1.5 * sc + '" fill="#0f2557"/>';
        if (vals.label_tab === undefined || B("label_tab")) { svg += '<rect x="' + x0 + '" y="' + y0 + '" width="' + CW * sc + '" height="' + tab * sc + '" fill="' + part2 + '"/>';
          if (vals.label) svg += VIS.text(x0 + CW * sc / 2, y0 + tab * sc / 2 + 3, vals.label, "#0b1220", "middle", Math.max(7, Math.min(11, tab * sc * 0.6))); }
        if (vals.scoop === undefined || B("scoop")) svg += '<rect x="' + x0 + '" y="' + (y0 + (CD - 8) * sc) + '" width="' + CW * sc + '" height="' + 8 * sc + '" fill="#1e40af" opacity="0.8"/>'; }
      info = dx * dy + " compartment" + (dx * dy > 1 ? "s" : "") + " " + CW.toFixed(1) + " × " + CD.toFixed(1) + " mm. Light blue: label tab (back); darker strip: scoop (front). ";
    }
    svg += VIS.dimH(ox, ox + BX * sc, oy + 12, BX + " mm", "#93c5fd") + VIS.text(ox + BX * sc / 2, oy - BY * sc - 6, "top view (front at the bottom)", "#94a3b8", "middle", 9);
    // side section of one wall: foot, body, lip
    var s2 = Math.min(120 / 12, (SH - 50) / (H + (lip ? 4.4 : 0) + 2)), bx = 300, by = SH - 22, X = function(u) { return bx + u * s2; }, Y = function(z) { return by - z * s2; };
    var prof = [[2.95, 0], [2.15, 0.8], [2.15, 2.6], [0, 4.75], [0, H + (lip ? 4.4 : 0)]];
    if (lip) prof.push([0.3, H + 4.4], [0.3, H + 4.1], [1.9, H + 2.5], [1.9, H + 0.7], [2.6, H], [1.2, H - 1.4]); else prof.push([1.2, H]);
    prof.push([1.2, 5.95], [8, 5.95], [8, 0]);
    svg += VIS.poly(prof.map(function(p) { return [X(p[0]), Y(p[1])]; }), part) + VIS.bed(X(-2), X(10), by) +
           VIS.dimV(X(-1.5), by, Y(H), H + " mm", "#86efac", "left") + (lip ? VIS.text(X(3), Y(H + 2.2), "lip +4.4", "#93c5fd", "start", 9) : "") + VIS.text(X(4), Y(2.4), "foot", "#93c5fd", "start", 9) +
           VIS.text(bx + 30, 16, "wall section", "#94a3b8", "middle", 9);
    info += gx + "×" + gy + "×" + hu + ": " + BX + " × " + BY + " × " + H + " mm" + (lip ? " + 4.4 mm stacking lip" : "") + (B("magnets") ? ", 4 magnet pockets per cell" : "") + ". Built to the Gridfinity spec: fits any Gridfinity baseplate.";
    if (gx * GU > 300 || gy * GU > 300) warn.push("Over 300 mm: check it fits your bed.");
    sliders = VIS.slider("Width (units)", "grid_x", 1, 8, 1, gx, "#93c5fd") + VIS.slider("Depth (units)", "grid_y", 1, 8, 1, gy, "#93c5fd") + VIS.slider("Height (7 mm units)", "height_u", 2, 12, 1, hu, "#86efac");
  }
  svg += '</svg>';
  card.innerHTML = VIS.title("Gridfinity " + (item === "baseplate" ? "baseplate — top view" : item === "bits" ? "bit holder" : "bin")) + svg + VIS.info(info) + VIS.warn(warn) + sliders;
}

// ============================================================================
// PEGBOARD: side view through a peg column, board cut through its holes
// ============================================================================
// flat-printed hooks and brackets: the outline you print, shown hanging on the board
function renderPegboardFlat2D(card, vals) {
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var bd = vals.board || "us14", sk = bd === "skadis", item = vals.item || "hook";
  var hole = bd === "us14" ? 7.14 : 4.76, t = sk ? 5 : bd === "us14" ? 6.35 : 3.2;
  var PT = n("flat_t", 0) > 0 ? n("flat_t", 0) : sk ? 4.4 : bd === "us14" ? 4.0 : 3.0, PW = sk ? 7 : bd === "us14" ? 4.0 : 2.6;
  var OPEN = sk ? 15 : 2 * Math.sqrt(Math.pow(hole / 2, 2) - Math.pow(PT / 2, 2)), CR = sk ? 0 : bd === "us14" ? 6 : 3.2;
  var L = n("arm_len", 75), at = n("arm_t", 6), tip = n("tip_h", 10), rise = n("rise", 1) * (sk ? 40 : 25.4) - (sk ? 0 : (OPEN - PW) / 2);
  var SPW = Math.max(at, PW + 2), za = at / 2, zt = za + rise, zb = item === "bracket" ? za - L * 0.7 : za;
  var top = sk ? zt + 4 : zt + CR + 2 + PW / 2, bot = Math.min(zb, za) - at / 2, right = L + (item === "hook_v" ? 18 : 0) + at;
  var SW = 420, SH = 250, left = -t - (sk ? 9 : CR + PW + 2) - 10, sc = Math.min((SW - 30) / (right - left), (SH - 40) / (top - bot + 16));
  var ox = 15 - left * sc, oy = SH - 25 + bot * sc;
  var X = function(y) { return ox + y * sc; }, Y = function(z) { return oy - z * sc; };
  var part = "#3b82f6", wood = "#a16207", svg = VIS.svgOpen(SW, SH);
  var line = function(pts, w) { return '<polyline points="' + pts.map(function(p) { return X(p[0]).toFixed(1) + "," + Y(p[1]).toFixed(1); }).join(" ") + '" fill="none" stroke="' + part + '" stroke-width="' + (w * sc).toFixed(1) + '" stroke-linecap="round" stroke-linejoin="round"/>'; };
  // board, cut through the holes (the opening shown is what a flat peg of this thickness gets in a round hole)
  var holes = sk ? [[zt - 3.5 - 0.3, 15]] : [[za - OPEN / 2, OPEN], [zt - PW / 2, OPEN]], zc = bot - 10, segs = [];
  holes.forEach(function(h) { segs.push([zc, h[0]]); zc = h[0] + h[1]; }); segs.push([zc, top + 8]);
  segs.forEach(function(sg) { svg += '<rect x="' + X(-t) + '" y="' + Y(sg[1]) + '" width="' + t * sc + '" height="' + (sg[1] - sg[0]) * sc + '" fill="' + wood + '"/>'; });
  svg += VIS.text(X(-t / 2), Y(top + 4), sk ? "SKÅDIS" : "board", "#fde68a", "middle", 9);
  svg += line([[SPW / 2, zb], [SPW / 2, zt]], SPW) + line([[SPW / 2, za], [L, za]], at);
  if (item === "hook_v") svg += line([[L, za], [L + 18 * Math.cos(Math.PI / 6), za + 18 * Math.sin(Math.PI / 6)]], at);
  else if (tip > 0) svg += line([[L, za], [L, za + tip]], at);
  if (item === "bracket") svg += line([[L * 0.92, za], [SPW / 2, zb]], at);
  if (sk) svg += '<rect x="' + X(-5.4) + '" y="' + Y(zt + 3.5) + '" width="' + (5.4 + SPW / 2) * sc + '" height="' + 7 * sc + '" fill="' + part + '"/>' +
                 '<rect x="' + X(-8.2) + '" y="' + Y(zt + 3.5) + '" width="' + 2.8 * sc + '" height="' + 14 * sc + '" fill="' + part + '"/>';
  else { var y0 = -(t + 0.3), pts = [[SPW / 2, zt], [y0, zt]];
    for (var a = 265; a >= 180; a -= 5) pts.push([y0 + CR * Math.cos(a * Math.PI / 180), zt + CR + CR * Math.sin(a * Math.PI / 180)]);
    pts.push([y0 - CR, zt + CR + 2]); svg += line(pts, PW) + line([[SPW / 2, za], [-(t + 1.5), za]], PW); }
  svg += VIS.dimH(X(0), X(L), Y(bot) + 14, L + " mm arm", "#93c5fd") + '</svg>';
  var warn = []; if (!sk) warn.push("The board needs a gap behind it (furring strips or standoffs, 1/2\" or more).");
  if (bd === "us18") warn.push("1/8\" board: the pegs are only 3 mm, so keep loads light.");
  card.innerHTML = VIS.title((item === "bracket" ? "Shelf bracket" : "Hook") + " — the outline you print, shown hanging on the board") + svg +
    VIS.info("Prints lying flat, " + PT + " mm thick: no overhangs, and the layers run along the hook. " + (sk ? "Push the tab straight into a slot and drop it: the lip hangs down behind the board." :
      "Tip the top in, feed the curl through the hole and up behind the board, then swing the bottom down so the stub goes into the hole below. Pegs " + PT + " × " + PW + " mm, curl radius " + CR + " mm (checked by simulating hanging it on)")) +
    VIS.warn(warn) + VIS.slider("Arm length (mm)", "arm_len", 25, 150, 1, L, "#93c5fd");
}

function renderPegboard2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var bd = vals.board || "us14", sk = bd === "skadis", item = vals.item || "hook", span = n("span", 2);
  var hole = bd === "us14" ? 7.14 : 4.76, bt = sk ? 5 : bd === "us14" ? 6.35 : 3.2, dg = hole - 0.5, BT = sk ? 5 : 4, G = sk ? 40 : 25.4;
  var ta = 35 * Math.PI / 180, dt = (hole - 0.3 - bt * Math.tan(ta / 2)) * Math.cos(ta / 2) - 0.15, tipL = bd === "us14" ? 10 : 7;
  var zLow = dg / 2 + 4, zTop = zLow + 25.4 - (hole - dt) / 2, pegTop = sk ? 25 : zTop + dt / 2 + tipL * Math.sin(ta);
  if (item === "hook" || item === "hook_v" || item === "bracket") return renderPegboardFlat2D(card, vals);
  var reach = item === "hook" ? BT + n("arm_len", 50) : item === "rack" ? BT + n("depth", 50) : BT + n("bin_d", 50);
  var minH = item === "hook" ? n("arm_t", 6) + 12 : item === "rack" ? 25 : n("bin_h", 40), H = sk ? Math.max(minH, 30) : Math.max(minH, pegTop + 3);
  var topZ = Math.max(H, item === "hook" ? n("arm_t", 6) + n("tip_h", 10) : 0, sk ? 25 : zTop + hole + 2);
  var SW = 420, SH = 240, x0 = -bt - 22, sc = Math.min((SW - 40) / (reach - x0 + 10), (SH - 40) / (topZ + 14));
  var ox = 20 - x0 * sc, oy = SH - 20;
  var X = function(y) { return ox + y * sc; }, Y = function(z) { return oy - z * sc; };
  var R = function(y, z, w, h, f, extra) { return '<rect x="' + X(y).toFixed(1) + '" y="' + Y(z + h).toFixed(1) + '" width="' + (w * sc).toFixed(1) + '" height="' + (h * sc).toFixed(1) + '" fill="' + f + '"' + (extra || "") + '/>'; };
  var part = "#3b82f6", wood = "#a16207", svg = VIS.svgOpen(SW, SH);
  // wall and board (cut through the peg column)
  svg += R(x0 - 6, -6, 6, topZ + 20, "#334155") + VIS.text(X(x0 - 3), Y(topZ + 8), "wall", "#94a3b8", "middle", 9);
  var holes = sk ? [[H - 13, 15]] : [[zLow - hole / 2, hole], [zTop - dt / 2, hole]];
  var segs = [], zc = -6; holes.forEach(function(h) { segs.push([zc, h[0]]); zc = h[0] + h[1]; }); segs.push([zc, topZ + 14]);
  segs.forEach(function(sg) { svg += R(-bt, sg[0], bt, sg[1] - sg[0], wood); });
  svg += VIS.text(X(-bt / 2), Y(topZ + 8), sk ? "SKÅDIS" : "board", "#fde68a", "middle", 9);
  // item
  var at = n("arm_t", 6), tip = n("tip_h", 10), L = n("arm_len", 50);
  svg += R(0, 0, BT, H, part);
  if (item === "hook") { svg += R(BT, 0, L, at, part); if (tip > 0) svg += R(BT + L - 5, 0, 5, at + tip, part); svg += VIS.poly([[X(BT), Y(at)], [X(BT + Math.min(12, L * 0.4)), Y(at)], [X(BT), Y(at + Math.min(12, L * 0.4))]], part); }
  else if (item === "rack") { var d = n("depth", 50), lp = n("lip", 0); svg += R(BT, 0, d, 5, part) + (lp > 0 ? R(BT + d - 3, 0, 3, 5 + lp, part) : "");
    if (vals.openings !== "none") { var ho = n("hole", 14), hy = BT + (vals.openings === "u_slot" ? d * 0.45 : d * 0.5); svg += R(hy - ho / 2, -0.01, vals.openings === "u_slot" ? d - (hy - BT) + ho / 2 : ho, 5.02, VIS.bg, ' opacity="0.85"'); } }
  else { var bdp = n("bin_d", 50), bh = n("bin_h", 40); svg += R(BT, 0, bdp, 2, part) + R(BT + bdp - 2, 0, 2, bh, part);
    if (vals.label) svg += VIS.text(X(BT + bdp) + 4, Y(bh / 2), "“" + vals.label + "”", "#93c5fd", "start", 9); }
  // pegs
  var pk = "#60a5fa";
  if (sk) { var zb = H - 13;   // the Z connector: bar through the board slot and the item's slot, back lip down, front lip up inside
    svg += R(0, H - 6 - 15.4, BT, 15.4, VIS.bg) + R(-5.4, zb, 5.4 + BT + 0.4, 7, pk) + R(-8.2, zb - 7, 2.8, 14, pk) + R(BT + 0.4, zb, 2.8, 13, pk) +
           VIS.text(X(BT + 5), Y(zb + 15), "connector (prints flat)", "#93c5fd", "start", 9); }
  else { var yb = -(bt + 0.3), ex = yb - tipL * Math.cos(ta), ez = zTop + tipL * Math.sin(ta);
    svg += '<polyline points="' + X(1) + ',' + Y(zTop) + ' ' + X(yb) + ',' + Y(zTop) + ' ' + X(ex) + ',' + Y(ez) + '" fill="none" stroke="' + pk + '" stroke-width="' + (dt * sc * 0.75).toFixed(1) + '" stroke-linejoin="round" stroke-linecap="round"/>' +
           R(-(bt + 1.2), zLow - dg / 2, bt + 1.2, dg, pk) + VIS.text(X(ex) - 2, Y(ez) - 5, "35° tip", "#93c5fd", "middle", 9); }
  svg += VIS.bed(X(x0 - 6), X(reach + 6), oy) + VIS.dimH(X(0), X(reach), oy + 12, Math.round(reach) + " mm out", "#93c5fd") + '</svg>';
  var warn = [];
  if (bd === "us18") warn.push("3/16\" holes only take a thin peg (about 3 mm): light loads only.");
  if (!sk) warn.push("The board needs a gap behind it (furring strips or standoffs, 1/2\" or more) for the pegs to hook in.");
  var W = span * G - (sk ? 4 : 2);
  card.innerHTML = VIS.title("Pegboard " + item + " — side view through a peg column") + svg +
    VIS.info(sk ? "Each Z connector is locked into the item's slot by a key pressed in under its bar, so it becomes a permanent hook, like IKEA's own containers. To hang it, push the back lips straight into the board slots and drop: they hang down behind the board." +
      (!(vals.board_lock === true || vals.board_lock === "true") ? "" : " Then push the lock pin through the window in the back (from inside) into the board slot " + (span === 1 ? "40 mm below" : "20 mm down and over") + ": it fills that slot, so the item can't be lifted off. Pull it out by its grip to take the item down.") :
             "Tilt the top in, slide the angled tips through the holes, and swing the bottom down so the lower pegs go in. The top peg is " + dt.toFixed(1) + " mm, thinner than the hole, so its 35° bend can get through the board (checked by simulating it). The lower peg fills its hole.") +
    VIS.info(Math.round(W) + " mm wide (" + span + " column" + (span > 1 ? "s" : "") + " of the " + (sk ? "40 mm" : "1\"") + " grid). Prints standing up, bottom on the bed, no supports" + (sk ? "; the connectors print flat." : ": the pegs have a diamond cross-section (45° underside).")) +
    VIS.warn(warn) + VIS.slider("Columns", "span", 1, 8, 1, span, "#93c5fd") +
    (item === "hook" ? VIS.slider("Arm length (mm)", "arm_len", 25, 150, 1, L, "#93c5fd") : item === "rack" ? VIS.slider("Depth (mm)", "depth", 25, 100, 1, n("depth", 50), "#93c5fd") : VIS.slider("Bin height (mm)", "bin_h", 20, 100, 1, n("bin_h", 40), "#93c5fd"));
}

// ============================================================================
// V-BELT PULLEYS: assembled section with the belt in the grooves, split lines, and the drive calculator
// ============================================================================
function renderVBelt2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var sec = vals.section || "a";
  // [wd, b, h, e, f, 34°-limit, min pitch, belt top, belt height]
  var T = { "3L": [7.6, 1.9, 6.5, 10.5, 7, 60, 38, 9.5, 5.6], z: [8.5, 2, 7, 12, 8, 80, 50, 10, 6], a: [11, 2.75, 8.7, 15, 10, 118, 56, 12.7, 8],
            b: [14, 3.5, 10.8, 19, 12.5, 190, 90, 16.7, 10.3], spz: [8.5, 2, 9, 12, 8, 80, 63, 9.7, 8], spa: [11, 2.75, 11, 15, 10, 118, 90, 12.7, 10], spb: [14, 3.5, 14, 19, 12.5, 190, 140, 16.3, 13] }[sec];
  var dia = n("dia", 76.2), DD = vals.size_by === "pitch" ? dia : dia - 2 * T[1], OD = DD + 2 * T[1], ng = n("grooves", 1);
  var alpha = DD <= T[5] ? 34 : 38, ta = Math.tan(alpha / 2 * Math.PI / 180), RB = DD / 2 - T[2], W = (ng - 1) * T[3] + 2 * T[4], hub = Math.max(n("hub_len", 16), 13.2);
  var bore = n("bore", 15.875), SW = 420, SH = 250, sc = Math.min(300 / OD, (SH - 60) / (W + hub)), cx = 150, by = SH - 22;
  var X = function(r) { return cx + r * sc; }, Y = function(z) { return by - z * sc; };
  var part = "#3b82f6", part2 = "#60a5fa", svg = VIS.svgOpen(SW, SH);
  var zc = []; for (var k = 0; k < ng; k++) zc.push(T[4] + k * T[3]);
  [-1, 1].forEach(function(sg) {
    var pts = [[0, 0], [OD / 2, 0]];
    zc.forEach(function(z) { var top = T[0] / 2 + T[1] * ta, bot = T[0] / 2 - T[2] * ta; pts.push([OD / 2, z - top], [RB, z - bot], [RB, z + bot], [OD / 2, z + top]); });
    pts.push([OD / 2, W], [0, W]);
    svg += VIS.poly(pts.map(function(p) { return [X(sg * p[0]), Y(p[1])]; }), part);
  });
  var HX = bore + 2 * (2.6 + 2.6), slr = Math.min(HX / Math.sqrt(3), RB - 1.5);
  svg += '<rect x="' + X(-slr) + '" y="' + Y(W + hub) + '" width="' + 2 * slr * sc + '" height="' + (W + hub) * sc + '" fill="' + part2 + '"/>';
  var rc = Math.min(OD / 2 - 2, Math.max(HX / 2 + 10, (slr + RB) / 2 + 6));
  svg += '<rect x="' + X(-rc) + '" y="' + Y(W + hub) + '" width="' + 2 * rc * sc + '" height="' + hub * sc + '" fill="#2563eb"/>';
  svg += '<rect x="' + X(-bore / 2) + '" y="' + Y(W + hub + 1) + '" width="' + bore * sc + '" height="' + (W + hub + 1) * sc + '" fill="' + VIS.bg + '"/>';
  svg += '<line x1="' + X(0) + '" y1="' + (Y(W + hub) - 8) + '" x2="' + X(0) + '" y2="' + (by + 8) + '" stroke="#64748b" stroke-dasharray="6,3,1,3"/>';
  // split lines (where the belt never touches)
  var cuts = []; zc.forEach(function(z, i) { cuts.push(z); if (i < ng - 1) cuts.push(z + T[3] / 2); });
  cuts.forEach(function(z) { svg += '<line x1="' + X(-OD / 2 - 4) + '" y1="' + Y(z) + '" x2="' + X(OD / 2 + 4) + '" y2="' + Y(z) + '" stroke="#fcd34d" stroke-width="1" stroke-dasharray="4,3"/>'; });
  // belts on both sides, datum width on the pitch line
  var bt = T[7], bh = T[8], bta = Math.tan(20 * Math.PI / 180), above = (bt - T[0]) / (2 * bta);
  [-1, 1].forEach(function(sg) { zc.forEach(function(z) {
    var r1 = DD / 2 + above, r0 = r1 - bh, w0 = bt - 2 * bh * bta;
    svg += VIS.poly([[X(sg * r1), Y(z - bt / 2)], [X(sg * r1), Y(z + bt / 2)], [X(sg * r0), Y(z + w0 / 2)], [X(sg * r0), Y(z - w0 / 2)]], "#1f2937", ' stroke="#f97316" stroke-width="1.2"');
  }); });
  svg += '<line x1="' + X(DD / 2) + '" y1="' + (Y(W) - 6) + '" x2="' + X(DD / 2) + '" y2="' + (by + 6) + '" stroke="#86efac" stroke-dasharray="2,2"/>';
  svg += VIS.bed(X(-OD / 2 - 6), X(OD / 2 + 6), by) + VIS.dimH(X(-OD / 2), X(OD / 2), by + 14, "OD " + VIS.f1(OD) + " mm (" + (OD / 25.4).toFixed(2) + "\")", "#93c5fd");
  svg += VIS.text(X(DD / 2) + 4, Y(W) - 8, "pitch Ø" + VIS.f1(DD), "#86efac", "start", 9) + VIS.text(X(-rc), Y(W + hub) - 4, "hub collar", "#93c5fd", "start", 9);
  // drive calculator
  var o2 = n("other_od", 0), rows = "";
  if (o2 > 0) {
    var d2 = o2 - 2 * T[1], C = n("center_dist", 300), rpm = n("motor_rpm", 1725), onMotor = vals.on !== "driven";
    var rOut = onMotor ? rpm * DD / d2 : rpm * d2 / DD, L = 2 * C + Math.PI * (OD + o2) / 2 + Math.pow(OD - o2, 2) / (4 * C), Lin = L / 25.4;
    var trade = sec === "3L" ? "3L" + Math.round(Lin) * 10 : sec === "a" ? "4L" + Math.round(Lin) * 10 + " / A" + (Math.round(Lin) - 2) : sec === "b" ? "5L" + Math.round(Lin) * 10 + " / B" + (Math.round(Lin) - 3) : sec.toUpperCase() + " " + Math.round(L - 2 * Math.PI * T[1]);
    rows = '<div style="font-size:0.74rem; color:#e2e8f0; margin:4px 0; padding:5px 7px; background:#111827; border-radius:4px;">🔧 ' +
      (onMotor ? "Motor " + rpm + " RPM → driven <b>" + Math.round(rOut) + " RPM</b>" : "Motor " + rpm + " RPM → this pulley <b>" + Math.round(rOut) + " RPM</b>") +
      " &nbsp;|&nbsp; Belt ≈ <b>" + Lin.toFixed(1) + "\"</b> (" + Math.round(L) + " mm) outside → about a <b>" + trade + "</b></div>";
  }
  svg += '</svg>';
  var warn = [];
  if (DD < T[6]) warn.push("Pitch Ø" + VIS.f1(DD) + " mm is small for this belt: expect faster wear. Fine for light duty.");
  if (RB - bore / 2 < 7) warn.push("Very little plastic between the bore and the groove bottom.");
  card.innerHTML = VIS.title("V-belt pulley — section through the middle (" + ng + " groove" + (ng > 1 ? "s" : "") + ", " + alpha + "°)") + svg +
    VIS.info("Dashed yellow lines are where it splits into rings, at each groove's middle (the belt rides on the walls, never the bottom), so every ring prints with its groove wall facing up. The rings stack on the first ring's hex sleeve, and the hub collar slides on last and holds the set screws.") +
    rows + VIS.warn(warn) + VIS.slider("Diameter (mm)", "dia", 40, 200, 0.1, dia, "#93c5fd") +
    (o2 > 0 ? VIS.slider("Center distance (mm)", "center_dist", 100, 800, 5, n("center_dist", 300), "#86efac") : "");
}

// ============================================================================
// DESK WALL BRACE: side view cut through the wheel slot, desk and wall to scale (mirrors 35_desk_wall_brace.scad)
// ============================================================================
function renderWallBrace2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, B = function(k) { return vals[k] === true || vals[k] === "true"; };
  var IN = vals.units === "inch", T = IN ? n("desk_thickness_in", 1) * 25.4 : n("desk_thickness", 25), GAP = IN ? n("wall_gap_in", 2.375) * 25.4 : n("wall_gap", 60);
  var PAD = 0, PADE = 0, surf = vals.wheel_surface || "sleeve", WP = (surf === "loop" || surf === "strap" || surf === "pad" || surf === "sleeve") ? n("wheel_pad", 2) : 0, SEAM = surf === "strap" ? WP : 0, pre = n("preload", 0.5), wedge = (vals.clamp_lock || "wedge") === "wedge";
  var ax = vals.axle || "pin16", bear = ax.indexOf("b608") === 0, R = n("wheel_od", 40) / 2, WW = bear ? Math.max(15, n("wheel_width", 19)) : n("wheel_width", 19);
  var tpu = surf === "tpu", AXD = ax === "pin16" ? 16 : ax === "pin20" ? 20 : ax === "b608_m8" ? 8 : 7.94, HOLE = AXD + n("axle_clear", 0.3);
  var bulge = WP > 0 && surf !== "sleeve", SLOT = bear ? WW + 3.4 + (bulge ? 2 : 0) : WW + 2 * n("thrust_washer", 0.6) + 0.6 + (bulge ? 1 : 0), G = SLOT + 12, TINE = (G - SLOT) / 2;
  var BW = 12, TJ = 9, SHW = 4.3, JD = n("jaw_depth", 35), JTIP = PADE + JD, YT = T / 2 + PAD, YLEDGE = -T / 2 - PAD - 2, YTOP = YT + TJ;
  var bolts = { "M16": [16, 24, 14.8], "5/8-11": [15.875, 23.81, 13.89], "M20": [20, 30, 18], "3/4-10": [19.05, 28.58, 16.27] }, bs = vals.bolt_size || "M16", BT = bolts[bs] || bolts.M16;
  var NAF = BT[1] + 0.4, NH = BT[2] + 0.3, NAC = NAF / Math.cos(Math.PI / 6), PPH = 8, PPD = Math.round(BT[0] * 1.7);
  var WCmin = wedge ? G : Math.max(G, NAC / 2 + NAC / 4 + NAF / 2 + NAC / 2 + 9), WC = Math.max(n("clamp_width", 0), WCmin);
  var WS = 0.1, WT0 = 3, WNOM = 15, yfl = function(z) { return -T / 2 - PAD - WT0 - WS * WNOM - WS * z; };
  var YBI = -T / 2 - PAD - PPH - 8, YBOT = wedge ? yfl(WC) - 8 : YBI - NH - 5;
  var BX = wedge ? 0 : Math.max(PADE + JD / 2 + 2, SHW + NAF / 2 + 3), JT = wedge ? JTIP : Math.max(JTIP, BX + NAF / 2 + 4);
  var XWALL = PADE - GAP, XW = XWALL - pre + R + WP, RC = R + WP + SEAM + 2.5, RA = RC + 6, LOBE = HOLE / 2 + 6, XARM = Math.min(XWALL + 10, XW - LOBE);
  var gapMin = (R + WP) + (R + WP + SEAM) + 2.5 + 6 + PADE - pre, tooClose = -(XW + RC) < 6 - 0.01, lobeGap = XARM - XWALL;
  var sc = 1, ox = 0, oy = 0, SW = 440, SH = 270, x0 = XWALL - 14, x1 = JT + 30, y0 = Math.min(YBOT, -RA) - (wedge ? 12 : 34), y1 = Math.max(YTOP, RA) + 22;
  sc = Math.min((SW - 20) / (x1 - x0), (SH - 20) / (y1 - y0)); ox = SW / 2 - (x0 + x1) / 2 * sc; oy = SH / 2 + (y0 + y1) / 2 * sc;
  var X = function(x) { return ox + x * sc; }, Y = function(y) { return oy - y * sc; };
  var Rr = function(xa, ya, xb, yb, fill, rx, extra) { var l = Math.min(xa, xb), t = Math.max(ya, yb); return '<rect x="' + X(l).toFixed(1) + '" y="' + Y(t).toFixed(1) + '" width="' + (Math.abs(xb - xa) * sc).toFixed(1) + '" height="' + (Math.abs(yb - ya) * sc).toFixed(1) + '" rx="' + ((rx || 0) * sc).toFixed(1) + '" fill="' + fill + '"' + (extra || "") + '/>'; };
  var Cc = function(cx, cy, r, fill, extra) { return '<circle cx="' + X(cx).toFixed(1) + '" cy="' + Y(cy).toFixed(1) + '" r="' + (r * sc).toFixed(1) + '" fill="' + fill + '"' + (extra || "") + '/>'; };
  var part = "#3b82f6", svg = VIS.svgOpen(SW, SH);
  // wall and desk
  svg += Rr(XWALL - 14, y0, XWALL, y1, "#475569") + VIS.text(X(XWALL - 7), Y(y1) + 14, "wall", "#cbd5e1", "middle", 9);
  svg += Rr(PADE, -T / 2, x1, T / 2, "#a16207") + VIS.text(X(JT + 18), Y(0) + 3, "desk", "#fde68a", "middle", 9);
  // clamp, cut through the wheel slot: back wall, jaws, the box walls above and below the wheel
  svg += Rr(-BW, YBOT, 0, YTOP, part, 1.5) + Rr(-BW, YT, JT, YTOP, part, 2);
  if (wedge) svg += VIS.poly([[X(-BW), Y(YBOT)], [X(JT), Y(YBOT)], [X(JT), Y(yfl(WC / 2) + 2)], [X(JT - 3), Y(yfl(WC / 2) + 2)], [X(JT - 3), Y(yfl(WC / 2))], [X(SHW), Y(yfl(WC / 2))], [X(SHW), Y(YLEDGE)], [X(-BW), Y(YLEDGE)]], part);
  else svg += Rr(-BW, YBOT, JT, YBI, part, 1.5) + Rr(-BW, YBOT, SHW, YLEDGE, part);
  svg += VIS.poly([[X(XARM), Y(RA)], [X(-BW), Y(RA)], [X(-BW), Y(RC)], [X(XARM), Y(RC)]], part) + VIS.poly([[X(XARM), Y(-RA)], [X(-BW), Y(-RA)], [X(-BW), Y(-RC)], [X(XARM), Y(-RC)]], part);
  svg += VIS.poly([[X(-BW - 14), Y(RA)], [X(-BW), Y(Math.max(RA, YTOP))], [X(-BW), Y(Math.min(-RA, YBOT))], [X(-BW - 14), Y(-RA)]], part);
  svg += Cc(XW, 0, RC, VIS.bg) + Rr(XARM - 1, -RC, XW, RC, VIS.bg);
  // the fork plates beside the slot, ghosted
  svg += Cc(XW, 0, LOBE, "none", ' stroke="#93c5fd" stroke-dasharray="3,2"') + '<line x1="' + X(XARM) + '" y1="' + Y(RA) + '" x2="' + X(XARM) + '" y2="' + Y(-RA) + '" stroke="#93c5fd" stroke-dasharray="3,2"/>';
  // wheel, tire, axle
  if (WP > 0) svg += Cc(XW, 0, R + WP, "#f472b6");
  svg += Cc(XW, 0, R, tpu ? "#111827" : "#334155") + (tpu ? Cc(XW, 0, R - Math.min(n("tire_thickness", 2), R - (bear ? 11.05 : AXD / 2 + 0.25) - 3), "#475569") : "");
  if (bear) svg += Cc(XW, 0, 11, "#94a3b8") + Cc(XW, 0, 6, "#cbd5e1");
  svg += Cc(XW, 0, AXD / 2, "#f59e0b");
  // lock: wedge (at mid travel) or bolt, nut and pad
  if (wedge) svg += VIS.poly([[X(SHW + 0.3), Y(-T / 2 - PAD)], [X(JT - 3.3), Y(-T / 2 - PAD)], [X(JT - 3.3), Y(yfl(WC / 2))], [X(SHW + 0.3), Y(yfl(WC / 2))]], "#f97316");
  else {
    svg += Rr(BX - NAF / 2, YBI - NH, BX + NAF / 2, YBI, "#ef4444") + Rr(BX - BT[0] / 2, YBOT - 22, BX + BT[0] / 2, -T / 2 - PAD - PPH + 4, "#eab308");
    svg += Rr(BX - BT[0] * 1.2, YBOT - 30, BX + BT[0] * 1.2, YBOT - 22, "#eab308", 2) + Rr(BX - PPD / 2, -T / 2 - PAD - PPH, BX + PPD / 2, -T / 2 - PAD, "#a855f7", 1);
  }
  if (PAD > 0) svg += Rr(PADE, T / 2, JT - 1, YT, "#f472b6") + (wedge ? Rr(SHW + 0.3, -T / 2 - PAD, JT - 3.3, -T / 2, "#f472b6") : Rr(BX - PPD / 2, -T / 2 - PAD, BX + PPD / 2, -T / 2, "#f472b6")) + (PADE > 0 ? Rr(0, -T / 2, PADE, T / 2, "#f472b6") : "");
  var nsh = n("shim_count", 2), sht = n("shim_thickness", 1);
  if (nsh > 0) svg += Rr(0, YLEDGE, Math.min(4, nsh * sht), YT - 1.5, "none", 0, ' stroke="#22c55e" stroke-dasharray="2,2"');
  // mid-plane, dimensions
  svg += '<line x1="' + X(XWALL) + '" y1="' + Y(0) + '" x2="' + X(JT + 8) + '" y2="' + Y(0) + '" stroke="#86efac" stroke-dasharray="6,3,1,3"/>';
  var ytop = Math.max(YTOP, RA) + 9;
  svg += VIS.dimH(X(XWALL), X(PADE), Y(ytop), "wall gap " + VIS.f1(GAP) + " mm (" + (GAP / 25.4).toFixed(2) + "\")", "#fcd34d");
  svg += VIS.dimH(X(PADE), X(JT), Y(Math.min(YBOT, -RA)) + 12, "jaw " + VIS.f1(JT - PADE) + " mm", "#93c5fd");
  svg += VIS.dimV(X(x1) - 6, Y(T / 2), Y(-T / 2), VIS.f1(T) + " mm", "#fde68a", "left");
  svg += VIS.text(X(XW), Y(-R) + 12, "Ø" + 2 * R + (tpu ? " TPU band" : surf === "hard" ? " hard" : "") + (WP > 0 ? " + " + WP + (surf === "loop" ? " mm loop" : surf === "strap" ? " mm strap" : surf === "sleeve" ? " mm TPU sleeve" : " mm pad") : ""), "#e2e8f0", "middle", 9);
  svg += '</svg>';
  var warn = [];
  if (tooClose) warn.push("The wall gap is too small for this wheel: it needs at least " + VIS.f1(gapMin) + " mm (" + (gapMin / 25.4).toFixed(2) + "\"). Pick a smaller wheel.");
  if (!bear && lobeGap < 3) warn.push("The fork around the axle comes within " + VIS.f1(Math.max(0, lobeGap)) + " mm of the wall. Use a bigger wheel or the 608 bearings.");
  if (2 * RC > 60) warn.push("The slot ceiling bridges " + VIS.f1(2 * RC) + " mm over the wheel; most printers bridge 50–60 mm cleanly.");
  var lock = wedge ? "A tap-in wedge (orange, shown at mid travel) locks it: 1:10 taper, ±1.5 mm of take-up, and it holds itself." :
                     "A " + bs + " printed " + ({ hex: "hex-head", socket: "socket-head" }[vals.bolt_head] || "thumb-screw") + " bolt threads up through a captive nut (red) and presses a pad (purple) on the desk's underside. The bolt, nut and washer come from Fasteners and go on the same plate (unless 🔩 printed hardware is turned off).";
  card.innerHTML = VIS.title("Desk wall brace — side view, cut through the wheel slot") + svg +
    VIS.info("The axle sits on the desk's mid-plane (green line), so the wall pushes straight into the desk edge instead of prying the jaws open. The fork is a closed box around the wheel: plates either side (dashed) and walls above and below, which the slot ceiling bridges across when printing. " + lock +
             (WP > 0 ? (surf === "loop" ? " Pink: the soft loop side of hook & loop tape wrapped around the wheel;" : surf === "strap" ? " Pink: a hook & loop strap wrapped around the wheel (the pocket leaves room for its double-thick overlap);" : surf === "sleeve" ? " Pink: a seamless TPU sleeve over the plain wheel;" : " Pink: the padding wrapped around the wheel;") + " the clamp is sized so the padded wheel meets the wall. No padding on hand? A " + WP + " mm shim makes up for it." : "") + (nsh > 0 ? " Green dashes: up to 4 mm of shims between the desk edge and the clamp push the wheel harder into the wall." : "")) +
    VIS.warn(warn) +
    (IN ? VIS.slider("Wall gap (in)", "wall_gap_in", 1.25, 10, 0.0625, n("wall_gap_in", 2.375), "#fcd34d") + VIS.slider("Desk thickness (in)", "desk_thickness_in", 0.375, 2.375, 0.0625, n("desk_thickness_in", 1), "#fde68a")
        : VIS.slider("Wall gap (mm)", "wall_gap", 30, 250, 0.5, GAP, "#fcd34d") + VIS.slider("Desk thickness (mm)", "desk_thickness", 10, 60, 0.1, T, "#fde68a"));
}

// ============================================================================
// DESK EDGE MOUNT: side view cut through the middle of the clamp, desk and frame rail to scale (mirrors 38_desk_edge_mount.scad)
// ============================================================================
function renderDeskEdgeMount2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var IN = vals.units === "inch", T = IN ? n("desk_thickness_in", 0.625) * 25.4 : n("desk_thickness", 16.3), ROOM = IN ? n("under_room_in", 0.375) * 25.4 : n("under_room", 9);
  var wedge = (vals.clamp_lock || "wedge") === "wedge", OUT = vals.mount_pos === "out", type = vals.mount_type || "plug";
  var PLUG = type === "plug", MBOLT = type === "bolt", HOLES = type === "holes";
  var MBT = { "1/4-20": [6.35, 5.56, 9.53], "3/8-16": [9.53, 8.33, 14.29], "M5": [5, 4, 8.5], "M6": [6, 5, 10], "M8": [8, 6.5, 13] }, MB = MBT[vals.mount_bolt || "1/4-20"] || MBT["1/4-20"];
  var HST = { "M3": [3.4, 5.5], "M4": [4.5, 7], "6": [3.7, 5.7], "8": [4.4, 7] }, HS = HST[vals.hole_size || "M4"] || HST.M4;
  var SP_T = 7, BASE_T = 5, WALL_W = 5, PT = n("plate_t", 5), hub = n("hub_d", 45);
  var POCKET = PLUG ? n("plug_flange", 38) : MBOLT ? MB[2] + 4 : HS[1] + 4, SPAN = HOLES ? n("hole_spacing", 30) : 0;
  var WC = Math.max(n("clamp_width", 50), 36, POCKET + (OUT ? 4 : 2 * WALL_W + 1), hub, wedge ? 36 : 40), PR = WC / 2;
  // the lower jaw's reach, first: over the desk the mount sits back past it so a screwdriver from below clears it
  var bolts0 = { "M10": 16, "3/8-16": 14.29, "M12": 18, "1/2-13": 19.05 }, NAF0 = (bolts0[vals.bolt_size || "M10"] || 16) + 0.4;
  var REACH_ = Math.max(ROOM - 0.7, wedge ? 6.6 : NAF0 + 3.8);
  var ACC_ = PLUG ? n("access_d", 12) : MBOLT ? Math.max(n("access_d", 12), MB[2] + 1.5) : HS[1] + 1.5;
  var M_IN = Math.max(POCKET / 2 + 2, REACH_ + ACC_ / 2 + 2);
  var MX = OUT ? -(SP_T + POCKET / 2 + 2) - SPAN / 2 : M_IN + SPAN / 2, PEX = OUT ? MX - SPAN / 2 : MX + SPAN / 2;
  var pts = HOLES ? [MX - SPAN / 2, MX + SPAN / 2] : [MX];
  var PH = n("pocket_h", 10), PY0 = OUT ? 0 : BASE_T + PH, PY1 = PY0 + PT, TOP = Math.max(PY1, BASE_T);
  var bd = n("base_depth", 0), BASE_L = bd === 0 ? (OUT ? 30 : PEX + PR + 6) : Math.max(bd, OUT ? 20 : PEX + PR + 2);
  var HOLE = PLUG ? n("plug_hole", 18) : MBOLT ? MB[0] + 0.5 : HS[0], ACC = PLUG ? n("access_d", 12) : MBOLT ? Math.max(n("access_d", 12), MB[2] + 1.5) : HS[1] + 1.5;
  // lower jaw and lock (same numbers as the .scad)
  var WS = 0.1, WL = Math.max(16, Math.round(WC * 0.48)), TRV = WC - WL, NOM = TRV / 2, Y0 = -T - 3 - WS * (WL + NOM), rampMid = Y0 + WS * WC / 2;
  var bolts = { "M10": [10, 16, 8.4], "3/8-16": [9.525, 14.29, 8.33], "M12": [12, 18, 10.8], "1/2-13": [12.7, 19.05, 11.11] }, bs = vals.bolt_size || "M10", BT = bolts[bs] || bolts.M10;
  var NAF = BT[1] + 0.4, NH = BT[2] + 0.3, BX = NAF / 2 + 0.8, PPD = Math.min(Math.round(BT[0] * 1.7), 2 * BX - 1), PPH = 6;
  var REACH0 = ROOM - 0.7, REACH = Math.max(REACH0, wedge ? 6.6 : BX + NAF / 2 + 3), bumped = REACH > REACH0 + 0.01;
  var YBI = -T - PPH - 6, YBOT = wedge ? Y0 - 10 : YBI - NH - 5, JTOP = wedge ? rampMid : YBI;
  // view
  var SW = 440, SH = 280, x0 = Math.min(-SP_T, OUT ? PEX - PR : 0) - 12, x1 = Math.max(BASE_L, ROOM + 20) + 14, y0 = Math.min(YBOT, -T - 20) - 26, y1 = Math.max(TOP, OUT ? PT : PY1) + 22;
  var sc = Math.min((SW - 20) / (x1 - x0), (SH - 20) / (y1 - y0)), ox = SW / 2 - (x0 + x1) / 2 * sc, oy = SH / 2 + (y0 + y1) / 2 * sc;
  var X = function(x) { return ox + x * sc; }, Y = function(y) { return oy - y * sc; };
  var Rr = function(xa, ya, xb, yb, fill, extra) { var l = Math.min(xa, xb), t = Math.max(ya, yb); return '<rect x="' + X(l).toFixed(1) + '" y="' + Y(t).toFixed(1) + '" width="' + (Math.abs(xb - xa) * sc).toFixed(1) + '" height="' + (Math.abs(yb - ya) * sc).toFixed(1) + '" fill="' + fill + '"' + (extra || "") + '/>'; };
  var part = "#3b82f6", bg = "#0b1220", svg = VIS.svgOpen(SW, SH);
  // desk and the frame rail under it
  svg += Rr(0, -T, x1, 0, "#a16207") + VIS.text(X(x1) - 18, Y(-T / 2) + 3, "desk", "#fde68a", "middle", 9);
  svg += Rr(ROOM, -T - 20, ROOM + 20, -T, "#475569") + VIS.text(X(ROOM + 10), Y(-T - 10) + 3, "rail", "#cbd5e1", "middle", 8);
  // clamp: spine, base, lower jaw, plate (cut through the middle, so the pocket is open)
  svg += Rr(-SP_T, YBOT, 0, TOP, part) + Rr(0, 0, BASE_L, BASE_T, part) + Rr(-SP_T, YBOT, REACH, JTOP, part);
  if (OUT) svg += Rr(PEX - PR, 0, -SP_T, PT, part); else svg += Rr(-SP_T, PY0, PEX + PR, PY1, part);
  pts.forEach(function(px) {
    svg += Rr(px - HOLE / 2, PY0 - 0.01, px + HOLE / 2, PY1 + 0.01, bg);
    if (!OUT) svg += Rr(px - ACC / 2, -0.01, px + ACC / 2, BASE_T + 0.01, bg) +
      '<line x1="' + X(px) + '" y1="' + Y(-T - 2) + '" x2="' + X(px) + '" y2="' + Y(PY0 - 1) + '" stroke="#f472b6" stroke-dasharray="3,2"/>';
  });
  // what it holds: the plug's flange and the device's hub, ghosted
  if (PLUG) svg += Rr(MX - POCKET / 2, PY0 - Math.min(4, OUT ? 4 : PH - 1), MX + POCKET / 2, PY0, "none", ' stroke="#fcd34d" stroke-dasharray="3,2"') + Rr(MX - HOLE / 2 + 0.6, PY0, MX + HOLE / 2 - 0.6, PY1 + 3, "none", ' stroke="#fcd34d" stroke-dasharray="3,2"');
  svg += Rr(MX - hub / 2, PY1, MX + hub / 2, PY1 + 9, "none", ' stroke="#94a3b8" stroke-dasharray="4,3"') + VIS.text(X(MX), Y(PY1 + 9) - 3, PLUG ? "device hub" : "device", "#94a3b8", "middle", 8);
  // lock: wedge at mid travel (cut through the middle), or bolt, nut and pad
  if (wedge) svg += Rr(0.4, rampMid, REACH - 0.3, -T, "#f97316");
  else svg += Rr(BX - NAF / 2, YBI - NH, BX + NAF / 2, YBI, "#ef4444") + Rr(BX - BT[0] / 2, YBOT - 16, BX + BT[0] / 2, -T - PPH + 3, "#eab308") +
              Rr(BX - BT[0] * 1.2, YBOT - 22, BX + BT[0] * 1.2, YBOT - 16, "#eab308") + Rr(BX - PPD / 2, -T - PPH, BX + PPD / 2, -T, "#a855f7");
  // dimensions
  svg += VIS.dimV(X(x1) - 6, Y(0), Y(-T), VIS.f1(T) + " mm", "#fde68a", "left");
  svg += VIS.dimH(X(0), X(ROOM), Y(-T - 20) + 12, "room under " + VIS.f1(ROOM) + " mm (" + (ROOM / 25.4).toFixed(2) + "\")", "#cbd5e1");
  svg += VIS.dimH(X(Math.min(0, MX)), X(Math.max(0, MX)), Y(Math.max(TOP, PY1) + 9) - 6, VIS.f1(Math.abs(MX)) + " mm " + (OUT ? "out front" : "back from the edge"), "#93c5fd");
  if (!OUT) svg += VIS.dimV(X(-SP_T) - 8, Y(PY1), Y(0), VIS.f1(PY1) + " mm", "#93c5fd", "right");
  svg += '</svg>';
  var warn = [];
  if (bumped) warn.push((wedge ? "The wedge" : "The " + bs + " bolt and nut") + " needs " + VIS.f1(REACH) + " mm under the desk, but there's only " + VIS.f1(ROOM) + " mm before the rail." + (wedge ? "" : " Use the sliding wedge."));
  if (OUT) warn.push("Out past the edge, the weight pries the clamp off the edge with a lot of leverage. Fine for light things; mount anything heavier, or anything that moves, over the desk.");
  var lock = wedge ? "The wedge (orange, at mid travel) slides along a 1:10 ramp in a dovetail track and holds itself; it fits " + VIS.f1(T - WS * NOM) + "–" + VIS.f1(T + WS * NOM) + " mm desks." :
                     "A " + bs + " printed " + ({ hex: "hex-head", socket: "socket-head" }[vals.bolt_head] || "thumb-screw") + " bolt threads up through a captive nut (red) and presses a pad (purple) on the desk's underside. The bolt, nut and washer come from Fasteners and go on the same plate (unless 🔩 printed hardware is turned off).";
  card.innerHTML = VIS.title("Desk edge mount — side view, cut through the middle") + svg +
    VIS.info("The lower jaw stops short of the frame rail. " + lock + (OUT ? "" : " The plate sits over the desk, so the weight presses straight down; " +
             (PLUG ? "the plug's flange (yellow dashes; " + (vals.plug_print === "original" ? "the device's own plug" : "a printed copy comes with the clamp") + ") sits in the pocket under it, and its screw is driven up through the hole in the base (pink) with the clamp off the desk." : "screws go in from underneath through the hole in the base (pink) with the clamp off the desk."))) +
    VIS.warn(warn) +
    (IN ? VIS.slider("Desk thickness (in)", "desk_thickness_in", 0.375, 2.375, 0.0625, n("desk_thickness_in", 0.625), "#fde68a") + VIS.slider("Room under the desk (in)", "under_room_in", 0.25, 3, 0.03125, n("under_room_in", 0.375), "#cbd5e1")
        : VIS.slider("Desk thickness (mm)", "desk_thickness", 10, 60, 0.1, T, "#fde68a") + VIS.slider("Room under the desk (mm)", "under_room", 6, 80, 0.1, ROOM, "#cbd5e1"));
}

// ============================================================================
// CABLE MANAGEMENT: each item drawn the way it's used, with the real cable in its jacket color
// ============================================================================
var CABLE_SIZES = { nm14_2: [9.45, 4.47, "#f1f5f9"], nm12_2: [10.72, 4.83, "#facc15"], nm10_2: [12.83, 5.54, "#fb923c"],
  nm14_3: [12.14, 4.47, "#f1f5f9"], nm12_3: [13.31, 4.83, "#facc15"], nm10_3: [16.0, 5.59, "#fb923c"], cat5e: [5.3, 5.3, "#22d3ee"],
  cat6: [6.2, 6.2, "#22d3ee"], cat6a: [7.6, 7.6, "#22d3ee"], rg6: [6.9, 6.9, "#334155"], rg59: [6.1, 6.1, "#334155"], usb: [3.5, 3.5, "#e2e8f0"],
  cord18: [7.6, 7.6, "#334155"], cord16: [8.4, 8.4, "#f97316"], mc12: [12.7, 12.7, "#cbd5e1"] };
// ============================================================================
// Caster stem tube adapter: left, looking down the tube (outline, ribs, hole); right, a section through it.
// ============================================================================
function renderCasterAdapter2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var shape = vals.tube_shape || "oval", maj = n("tube_major", 15), mnr = shape === "round" ? maj : n("tube_minor", 13.1);
  var depth = n("insert_depth", 24), bd = n("bore_d", 9.4), fit = vals.bore_fit || "press";
  var BORE = bd + (fit === "press" ? -0.05 : fit === "snug" ? 0.10 : 0.30), clr = n("body_clear", 0.3), ri = n("rib_interference", 0.2), rc = n("rib_count", 6);
  var cd = n("collar_d", 18.5), chh = n("collar_h", 12.5), TOTAL = chh + depth, MAJ = maj - clr, MIN = mnr - clr;
  var wall = Math.min(MAJ, MIN) / 2 - BORE / 2;
  var SW = 440, SH = 250, tube = "#475569", body = "#3b82f6", hole = "#0b1220", dimc = "#fcd34d";
  // --- left: top view, scaled to the collar
  var s1 = 150 / Math.max(cd, maj + 4), cx = 95, cy = 120;
  var ell = function(a, b, fill, extra) {
    if (shape === "square") return '<rect x="' + (cx - a / 2 * s1) + '" y="' + (cy - b / 2 * s1) + '" width="' + a * s1 + '" height="' + b * s1 + '" rx="' + Math.min(n("tube_corner", 1), Math.min(a, b) / 2) * s1 + '" fill="' + fill + '"' + (extra || "") + '/>';
    return '<ellipse cx="' + cx + '" cy="' + cy + '" rx="' + a / 2 * s1 + '" ry="' + b / 2 * s1 + '" fill="' + fill + '"' + (extra || "") + '/>';
  };
  var svg = '<circle cx="' + cx + '" cy="' + cy + '" r="' + cd / 2 * s1 + '" fill="#1e3a8a"/>' + ell(maj + 2.4, mnr + 2.4, tube) + ell(maj, mnr, "#0f172a");
  if (ri > 0) for (var i = 0; i < rc; i++) {
    var ang = (i * 360 / rc + (shape === "square" ? 45 : 0)) * Math.PI / 180, c = Math.cos(ang), sn = Math.sin(ang);
    // rib tip on the rib outline, along this direction
    var a = (maj + ri) / 2, b = (mnr + ri) / 2, r = shape === "square" ? Math.min(a / Math.abs(c || 1e-9), b / Math.abs(sn || 1e-9)) : a * b / Math.sqrt(Math.pow(b * c, 2) + Math.pow(a * sn, 2));
    svg += '<line x1="' + cx + '" y1="' + cy + '" x2="' + (cx + r * c * s1).toFixed(1) + '" y2="' + (cy - r * sn * s1).toFixed(1) + '" stroke="#93c5fd" stroke-width="' + Math.max(2, 1.2 * s1) + '"/>';
  }
  svg += ell(MAJ, MIN, body) + '<circle cx="' + cx + '" cy="' + cy + '" r="' + BORE / 2 * s1 + '" fill="' + hole + '"/>';
  svg += VIS.dimH(cx - maj / 2 * s1, cx + maj / 2 * s1, cy - Math.max(cd, mnr) / 2 * s1 - 10, VIS.f1(maj) + (shape === "round" ? " round" : " × " + VIS.f1(mnr)), dimc);
  svg += VIS.text(cx, 232, "Looking down the tube (grey = tube)", "#94a3b8", "middle", 9);
  // --- right: section
  var s2 = 190 / Math.max(TOTAL, cd * 1.4), bx = 300, by = 224, X = function(x) { return bx + x * s2; }, Y = function(z) { return by - z * s2; };
  var P = function(pts, f) { return VIS.poly(pts.map(function(q) { return [X(q[0]), Y(q[1])]; }), f); };
  [-1, 1].forEach(function(sg) {
    svg += P([[sg * BORE / 2, 0], [sg * cd / 2, 0], [sg * cd / 2, chh - 0.8], [sg * MAJ / 2, chh], [sg * MAJ / 2, TOTAL - 2], [sg * (MAJ / 2 - 0.4), TOTAL], [sg * BORE / 2, TOTAL]], body);
    svg += P([[sg * maj / 2, chh + 0.01], [sg * (maj / 2 + 1.2), chh + 0.01], [sg * (maj / 2 + 1.2), TOTAL + 8], [sg * maj / 2, TOTAL + 8]], tube);
  });
  svg += VIS.dimV(X(cd / 2) + 10, Y(0), Y(chh), VIS.f1(chh) + " collar", dimc) + VIS.dimV(X(cd / 2) + 10, Y(chh), Y(TOTAL), VIS.f1(depth) + " in tube", "#93c5fd");
  svg += VIS.dimH(X(-BORE / 2), X(BORE / 2), Y(TOTAL / 2) + 4, VIS.f1(BORE), "#f1f5f9");
  svg += VIS.dimH(X(-cd / 2), X(cd / 2), Y(0) + 12, VIS.f1(cd), dimc);
  var info = "Hole " + BORE.toFixed(2) + " mm (" + fit + " fit on " + bd + " mm). Body " + MAJ.toFixed(2) + " × " + MIN.toFixed(2) + " mm" + (ri > 0 ? ", " + rc + " ribs out to " + (maj + ri).toFixed(2) + " mm" : "") +
             ". " + TOTAL.toFixed(1) + " mm (" + (TOTAL / 25.4).toFixed(2) + "\") tall; the collar adds " + VIS.f1(chh) + " mm (" + (chh / 25.4).toFixed(2) + "\") under the leg. Prints collar-down.";
  var warn = [];
  if (wall <= 0) warn.push("The stem is bigger than the tube's inside: this tube can't take this stem.");
  else if (wall < 1.2) warn.push("Only " + wall.toFixed(2) + " mm of wall around the hole: the tube is too small for this stem.");
  else if (wall < 1.5) warn.push("Thin wall around the hole (" + wall.toFixed(2) + " mm): use 100% infill.");
  if (cd < Math.max(maj, mnr) + 1.5) warn.push("Make the collar wider than the tube's outside, so the leg sits on it.");
  var sliders = VIS.slider("Tube wide way (mm)", "tube_major", 8, 40, 0.1, maj, dimc) + (shape !== "round" ? VIS.slider("Tube narrow way (mm)", "tube_minor", 8, 40, 0.1, mnr, dimc) : "") +
                VIS.slider("Depth in tube (mm)", "insert_depth", 10, 60, 1, depth, "#93c5fd") + VIS.slider("Collar height (mm)", "collar_h", 1, 40, 0.5, chh, dimc);
  card.innerHTML = VIS.title("Caster stem adapter — top view and section") + VIS.svgOpen(SW, SH) + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) + sliders;
}

// ============================================================================
// QR code placard: the plate to scale, where the code, caption and holes go, and the size of the squares.
// The real code is made in OpenSCAD (lib/hf_qr.scad); this works out its version from the same capacities.
// ============================================================================
var QR_CAP = {L: [17, 32, 53, 78, 106, 134, 154, 192, 230, 271, 321, 367, 425, 458, 520, 586, 644, 718, 792, 858],
              M: [14, 26, 42, 62, 84, 106, 122, 152, 180, 213, 251, 287, 331, 362, 412, 450, 504, 560, 624, 666],
              Q: [11, 20, 32, 46, 60, 74, 86, 108, 130, 151, 177, 203, 241, 258, 292, 322, 364, 394, 442, 482],
              H: [7, 14, 24, 34, 44, 58, 64, 84, 98, 119, 137, 155, 177, 194, 220, 250, 280, 310, 338, 382]};
function qrPlacardPayload(v) {
  var c = v.content || "wifi", esc = function(s) { return String(s || "").replace(/([\;,:"])/g, "\\$1"); };
  var dig = function(s) { return String(s || "").replace(/[^+0-9]/g, ""); };
  if (c === "url") { var u = v.qr_url || ""; return (u === "" || u.indexOf(":") >= 0) ? u : "https://" + u; }
  if (c === "wifi") return "WIFI:T:" + (v.wifi_security || "WPA") + ";S:" + esc(v.wifi_ssid) + ";" +
    ((v.wifi_security || "WPA") === "nopass" ? "" : "P:" + esc(v.wifi_password) + ";") + (v.wifi_hidden === "yes" ? "H:true;" : "") + ";";
  if (c === "phone") return "tel:" + dig(v.phone_number);
  if (c === "sms") return "SMSTO:" + dig(v.phone_number) + ":" + (v.sms_message || "");
  if (c === "email") return "mailto:" + (v.email_address || "") + (v.email_subject ? "?subject=" + String(v.email_subject).replace(/ /g, "%20").replace(/&/g, "%26").replace(/\?/g, "%3F").replace(/#/g, "%23") : "");
  return v.qr_text || "";
}
function renderQRPlacard2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var size = n("qr_size", 60), lvl = vals.qr_level || "M", quiet = n("quiet", 4), pt = n("plate_t", 3), cr = n("corner_r", 4);
  var payload = qrPlacardPayload(vals), bytes = new TextEncoder().encode(payload).length;
  var cap = QR_CAP[lvl] || QR_CAP.M, ver = 0;
  for (var i = 0; i < 20; i++) if (bytes <= cap[i]) { ver = i + 1; break; }
  var N = ver ? 17 + 4 * ver : 25, MS = size / N, QZ = quiet * MS;
  var BW = vals.border === "bold" ? 1.8 : vals.border === "thin" ? 1.0 : 0, EM = BW > 0 ? BW + 2 : 2;
  var mount = vals.mount || "holes2", HD = n("screw_d", 4) + 0.4, HS = HD + 5;
  var top = ["holes2", "holes4", "hang"].indexOf(mount) >= 0, bot = mount === "holes4";
  var caps = [vals.caption1 || "", vals.caption2 || ""].filter(function(x) { return x !== ""; });
  var hasIcon = (vals.icon || "none") !== "none", hasCap = caps.length > 0 || hasIcon;
  var W = size + 2 * QZ + 2 * EM, CH = hasCap ? Math.max(9, Math.min(30, size * (caps.length > 1 ? 0.3 : 0.2))) : 0;
  var above = vals.caption_pos === "above";
  var H = 2 * EM + (top ? HS : 0) + (bot ? HS : 0) + CH + 2 * QZ + size, Y0 = -H / 2 + EM + (bot ? HS : 0);
  var CY = Y0 + (above ? 0 : CH) + QZ + size / 2, CAPY = above ? CY + size / 2 + QZ - 1 + CH / 2 : Y0 + CH / 2 + 1;
  var SW = 420, SH = 300, sc = Math.min(250 / W, 250 / H), ox = 150, oy = 150;
  var X = function(x) { return ox + x * sc; }, Y = function(y) { return oy - y * sc; };
  var dark = "#0f172a", light = "#e2e8f0", svg = "";
  svg += '<rect x="' + X(-W / 2) + '" y="' + Y(H / 2) + '" width="' + W * sc + '" height="' + H * sc + '" rx="' + Math.min(cr, W / 4) * sc + '" fill="' + light + '"/>';
  if (BW > 0) svg += '<rect x="' + X(-W / 2 + 1.2 + BW / 2) + '" y="' + Y(H / 2 - 1.2 - BW / 2) + '" width="' + (W - 2.4 - BW) * sc + '" height="' + (H - 2.4 - BW) * sc +
    '" rx="' + Math.max(0, Math.min(cr, W / 4) - 1.2) * sc + '" fill="none" stroke="' + dark + '" stroke-width="' + Math.max(1, BW * sc) + '"/>';
  // the code: finders drawn for real, the data area as a pseudo-random pattern of squares (the real one is in the 3D view)
  var cx0 = -size / 2, cy0 = CY + size / 2, sq = function(c, r, w, f) { return '<rect x="' + X(cx0 + c * MS).toFixed(1) + '" y="' + Y(cy0 - r * MS).toFixed(1) + '" width="' + (w * MS * sc).toFixed(2) + '" height="' + (w * MS * sc).toFixed(2) + '" fill="' + f + '"/>'; };
  var seed = 7;
  for (var r = 0; r < N; r++) for (var c = 0; c < N; c++) {
    var inF = (r < 8 && c < 8) || (r < 8 && c >= N - 8) || (r >= N - 8 && c < 8);
    seed = (seed * 1103515245 + 12345) % 2147483648;
    if (!inF && (seed >> 16) % 2 === 0) svg += sq(c, r, 1, "#334155");
  }
  [[0, 0], [0, N - 7], [N - 7, 0]].forEach(function(p) { svg += sq(p[1], p[0], 7, dark) + sq(p[1] + 1, p[0] + 1, 5, light) + sq(p[1] + 2, p[0] + 2, 3, dark); });
  if (hasCap) {
    var capTxt = caps.length ? caps.join(" / ") : "(icon)";
    svg += VIS.text(X(0), Y(CAPY) + 4, capTxt.length > 28 ? capTxt.slice(0, 27) + "…" : capTxt, dark, "middle", Math.max(8, Math.min(14, CH * sc * 0.45)));
  }
  var holes = mount === "hang" ? [[0, H / 2 - EM - HS / 2]] : [].concat(top ? [[-(W / 2 - EM - HD / 2 - 2), H / 2 - EM - HS / 2], [W / 2 - EM - HD / 2 - 2, H / 2 - EM - HS / 2]] : [],
              bot ? [[-(W / 2 - EM - HD / 2 - 2), -H / 2 + EM + HS / 2], [W / 2 - EM - HD / 2 - 2, -H / 2 + EM + HS / 2]] : []);
  holes.forEach(function(h) { svg += '<circle cx="' + X(h[0]) + '" cy="' + Y(h[1]) + '" r="' + HD / 2 * sc + '" fill="#0b1220"/>'; });
  svg += VIS.dimH(X(-W / 2), X(W / 2), Y(H / 2) - 10, VIS.f1(W) + " (" + (W / 25.4).toFixed(2) + "\")", "#93c5fd");
  svg += VIS.dimV(X(W / 2) + 10, Y(H / 2), Y(-H / 2), VIS.f1(H) + " (" + (H / 25.4).toFixed(2) + "\")", "#93c5fd");
  svg += VIS.dimH(X(-size / 2), X(size / 2), Y(CY - size / 2) + 12, VIS.f1(size) + " code", "#fcd34d");
  var info = ver ? "Version " + ver + " code, " + N + " × " + N + " squares of " + MS.toFixed(2) + " mm; " + bytes + " of " + cap[ver - 1] + " bytes at level " + lvl +
                   ". Plate " + VIS.f1(W) + " × " + VIS.f1(H) + " × " + pt + " mm. The pattern here is only a stand-in: the real code is in the 3D view."
                 : "Nothing fits yet.";
  var warn = [];
  if (!payload) warn.push("There's nothing to put in the code yet.");
  else if (!ver) warn.push("Too much for a QR code (" + bytes + " bytes; the most at level " + lvl + " is " + cap[19] + "). Shorten it or lower the error correction.");
  else if (MS < 1.0) warn.push("Squares of " + MS.toFixed(2) + " mm are too small to print cleanly: make the code bigger or shorten the text.");
  else if (MS < 1.5) warn.push("Squares of " + MS.toFixed(2) + " mm should scan, but 1.5 mm or bigger is more reliable.");
  var sliders = VIS.slider("Code size (mm)", "qr_size", 25, 200, 5, size, "#fcd34d");
  card.innerHTML = VIS.title("QR placard — front view, to scale") + VIS.svgOpen(SW, SH) + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) + sliders;
}

function renderCable2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var item = vals.item || "strap", cab = vals.cable || "nm14_2";
  var cs = CABLE_SIZES[cab] || [Math.max(n("custom_w", 8), n("custom_h", 8)), Math.min(n("custom_w", 8), n("custom_h", 8)), "#e2e8f0"];
  var round = Math.abs(cs[0] - cs[1]) < 0.3, edge = vals.lay === "edge" && !round, ccol = cs[2];
  var CX = (edge ? cs[1] : cs[0]) + 0.6, CY = (edge ? cs[0] : cs[1]) + 0.4, SD = n("screw_d", 4), WT = 2.2, TT = 3.5, TABL = 2 * SD + 3;
  var adh = vals.mount === "adhesive" && ["snap", "multi", "tie_mount", "raceway"].indexOf(item) >= 0, tabs = n("tabs", 2);
  var part = "#3b82f6", metal = "#94a3b8", wallc = "#475569", SW = 420, SH = 230;
  // world (mm, y up) to the picture, fitted to the item's bounds
  var B = [0, 0, 1, 1], sc = 1, ox = 0, oy = 0;
  function fit(x0, y0, x1, y1, pad) { B = [x0, y0, x1, y1]; sc = Math.min((SW - 2 * pad) / (x1 - x0), (SH - 2 * pad - 14) / (y1 - y0)); ox = SW / 2 - (x0 + x1) / 2 * sc; oy = SH / 2 + 6 + (y0 + y1) / 2 * sc; }
  function X(x) { return ox + x * sc; } function Y(y) { return oy - y * sc; }
  function R(x, y, w, h, fill, rx, extra) { return '<rect x="' + X(x).toFixed(1) + '" y="' + Y(y + h).toFixed(1) + '" width="' + Math.max(0, w * sc).toFixed(1) + '" height="' + Math.max(0, h * sc).toFixed(1) + '" rx="' + ((rx || 0) * sc).toFixed(1) + '" fill="' + fill + '"' + (extra || "") + '/>'; }
  function stad(cx, cy, w, h, fill, extra) { return R(cx - w / 2, cy - h / 2, w, h, fill, Math.min(w, h) / 2, extra); }
  function C(cx, cy, r, fill, extra) { return '<circle cx="' + X(cx).toFixed(1) + '" cy="' + Y(cy).toFixed(1) + '" r="' + (r * sc).toFixed(1) + '" fill="' + fill + '"' + (extra || "") + '/>'; }
  function screwV(x, y0, y1) { return R(x - SD / 2, Math.min(y0, y1), SD, Math.abs(y1 - y0), metal) + R(x - SD, Math.max(y0, y1) - 0.6, 2 * SD, 0.6, metal); }
  var cstroke = ' stroke="#0f172a" stroke-width="1"';
  var svg = "", info = "", warn = [], sliders = "", ttl = "";
  if (item === "strap" || item === "snap" || item === "multi") {
    var cnt = item === "multi" ? n("count", 3) : 1, P = CX + WT, xs = [];
    for (var i = 0; i < cnt; i++) xs.push((i - (cnt - 1) / 2) * P);
    var XS = CX / 2 + WT, xl = xs[0] - XS, xr = xs[cnt - 1] + XS, base = item === "strap" ? 0 : 2, yc = base + CY / 2, top = yc + CY / 2 + WT;
    var tl = (!adh && (item === "strap" ? tabs === 2 : tabs === 2)) ? TABL : 0, tr = adh ? 0 : TABL;
    fit(xl - tl - 3, -4, xr + tr + 3, top + 3, 30);
    svg = R(xl - tl - 3, -4, xr - xl + tl + tr + 6, 4, wallc);
    if (tr) svg += R(xr - 1, 0, tr + 1, TT, part);
    if (tl) svg += R(xl - tl, 0, tl + 1, TT, part);
    if (base) svg += R(xl, 0, xr - xl, yc, part);
    xs.forEach(function(x) { svg += stad(x, yc, CX + 2 * WT, CY + 2 * WT, part); });
    if (item === "strap") svg += R(xl - 1, -4, xr - xl + 2, 4, wallc);
    var M = Math.max(CX * 0.78, CX - 3);
    if (item !== "strap") xs.forEach(function(x) { svg += R(x - M / 2, yc, M, CY / 2 + WT + 1, VIS.bg); });
    xs.forEach(function(x) { svg += stad(x, yc, CX - 0.6, CY - 0.4, ccol, cstroke); });
    if (tr) svg += screwV(xr + TABL / 2, -3, TT);
    if (tl) svg += screwV(xl - TABL / 2, -3, TT);
    svg += VIS.dimH(X(xs[0] - CX / 2), X(xs[0] + CX / 2), Y(top) - 8, VIS.f1(cs[0]) + (round ? " Ø" : " × " + VIS.f1(cs[1])), "#fcd34d");
    ttl = item === "strap" ? "Cable strap — end view, wall at the bottom" : (cnt > 1 ? cnt + "-cable" : "Push-in") + " clip — end view, wall at the bottom";
    info = item === "strap" ? "The saddle pinches the cable a little against the wall. Prints standing on its end, so every layer is this outline." :
           "Push the cable straight in past the lips (mouth " + VIS.f1(M) + " mm). Prints standing on its end.";
    if (!round) sliders += VIS.info(edge ? "Flat cable on edge: narrow side against the wall, so the clips are narrower." : "Flat cable lies flat: wide side against the wall.");
    if (item === "multi") sliders += VIS.slider("Cables", "count", 2, 8, 1, cnt, "#93c5fd");
    if (cab.indexOf("nm") === 0) warn.push("NEC 334.30: secure NM within 12\" of each box and every 4-1/2 ft. Printed straps aren't listed, so use listed staples or straps on inspected work.");
  } else if (item === "comb") {
    var rows = n("rows", 2), cols = n("cols", 6), px = CX + 3.4, py = CY + 4.5, W = cols * px + 6, H = rows * py + 7, sl = Math.max(1.2, Math.min(CX, CY) * 0.55);
    fit(-W / 2 - 4, -H / 2 - 4, W / 2 + 4, H / 2 + 6, 26);
    svg = R(-W / 2, -H / 2, W, H, part, 3);
    for (var c = 0; c < cols; c++) {
      var x = (c - (cols - 1) / 2) * px, y0 = -(rows - 1) / 2 * py - 1.5;
      svg += R(x - sl / 2, y0, sl, H, VIS.bg);
      for (var r = 0; r < rows; r++) svg += stad(x, y0 + r * py, CX, CY, ccol, cstroke);
    }
    svg += VIS.dimH(X(-W / 2), X(W / 2), Y(H / 2) - 8, VIS.f1(W) + " mm", "#93c5fd");
    ttl = "Cable comb — face view";
    info = rows * cols + " cables, snapped in through the slits from the top edge. Slide combs along a bundle so the runs stay parallel into a panel or rack. Prints flat.";
    sliders = VIS.slider("Columns", "cols", 2, 12, 1, cols, "#93c5fd") + VIS.slider("Rows", "rows", 1, 6, 1, rows, "#93c5fd");
  } else if (item === "tie_mount") {
    var tw = n("tie_w", 3.6) + 1, T0 = adh ? 1.6 : 3.8, T1 = T0 + 2, Hm = T1 + tw / 2 + 1.8, S = Math.max(18, tw + 2 * SD + 9, adh ? 22 : 0), cd = 8;
    fit(-S / 2 - 4, -4, S / 2 + 4, Hm + cd + 3, 26);
    svg = R(-S / 2 - 4, -4, S + 8, 4, wallc) + VIS.poly([[X(-S / 2), Y(0)], [X(S / 2), Y(0)], [X(S / 2 - 1.5), Y(Hm)], [X(-S / 2 + 1.5), Y(Hm)]], part);
    svg += VIS.poly([[X(-tw / 2), Y(T0)], [X(tw / 2), Y(T0)], [X(tw / 2), Y(T1)], [X(0), Y(T1 + tw / 2)], [X(-tw / 2), Y(T1)]], VIS.bg);
    if (!adh) svg += R(-SD - 0.5, 3.5, 2 * SD + 1, Hm - 3.5, VIS.bg) + screwV(0, -3, 3.5);
    svg += C(0, Hm + cd / 2, cd / 2, "#22d3ee", cstroke);
    svg += '<path d="M' + X(-tw / 2 + 0.6) + ',' + Y(T0 + 1) + ' L' + X(-cd / 2 - 0.8) + ',' + Y(Hm) + ' A' + ((cd / 2 + 0.8) * sc) + ',' + ((cd / 2 + 0.8) * sc) + ' 0 1,1 ' + X(cd / 2 + 0.8) + ',' + Y(Hm) + ' L' + X(tw / 2 - 0.6) + ',' + Y(T0 + 1) + '" fill="none" stroke="#f1f5f9" stroke-width="2"/>';
    ttl = "Zip-tie mount — section through a tunnel";
    info = "The tie runs through the tunnel" + (vals.tie_dirs === "one" ? "" : "s (both directions)") + ", over the flush screw head. The 45° tunnel roofs print without supports.";
  } else if (item === "j_hook") {
    var C_ = n("bundle", 33.3), JT = C_ < 30 ? 4 : C_ < 60 ? 5 : 6, JPT = Math.max(5, JT), JR = C_ / 2, JXC = JT + JR, JYC = JPT + JR, JLIP = JR * 0.55;
    var JH1 = JXC + JLIP + JT + SD + 4, JH2 = JH1 + 2 * SD + 8, JPH = JH2 + SD + 5;
    fit(-6, -3, JYC + JR + JT + 4, JPH + 2, 22);
    svg = R(-6, -3, 6, JPH + 5, wallc) + C(JYC, JXC, JR + JT, part) + R(JPT, JXC, JR * 2 + JT, JR + JT + 1, VIS.bg);
    svg += R(JYC + JR, JXC - 0.5, JT, JLIP + 0.5, part) + C(JYC + JR + JT / 2, JXC + JLIP, JT / 2, part);
    svg += C(JYC, JXC, JR, VIS.bg) + R(0, 0, JPT, JPH, part);
    var nc = Math.floor(0.55 * Math.pow(C_ / 6.2, 2)), placed = 0;
    for (var yy = JXC - JR + 3.1; yy < JXC + JR * 0.6 && placed < nc; yy += 5.4) for (var xx = JYC - JR + 3.1; xx < JYC + JR - 2.5 && placed < nc; xx += 6.2) {
      if (Math.hypot(xx - JYC, yy - JXC) < JR - 3.1) { svg += C(xx, yy, 3.1, "#22d3ee", ' stroke="#0f172a" stroke-width="0.6"'); placed++; }
    }
    [JH1, JH2].forEach(function(h) { svg += '<g transform="rotate(-90 ' + X(JPT / 2) + ' ' + Y(h) + ')">' + '</g>' + R(-3, h - SD / 2, JPT + 3, SD, metal) + R(JPT - 0.6, h - SD, 0.6, 2 * SD, metal); });
    svg += VIS.dimV(X(JYC + JR + JT) + 6, Y(JXC - JR), Y(JXC + JR), ({19.05: "3/4\"", 25.4: "1\"", 33.3: "1-5/16\"", 50.8: "2\"", 76.2: "3\"", 101.6: "4\""}[C_] || VIS.f1(C_) + " mm"), "#fcd34d");
    ttl = "J-hook — side view, on a joist or stud";
    info = "Holds about " + nc + " Cat6. The bundle drops in between the plate and the lip; both screws are above the lip, so the driver has a straight shot. Space hooks every 4–5 ft (TIA-569: 5 ft max) and vary the spacing a little.";
  } else if (item === "desk_tray") {
    var tw2 = n("tray_w", 80), td = n("tray_d", 50), DFL = 2 * SD + 8;
    fit(-DFL - 4, -td - 4, tw2 + DFL + 4, 20, 22);
    svg = R(-DFL - 4, 0, tw2 + 2 * DFL + 8, 18, "#a16207") + VIS.text(X(tw2 / 2), Y(9) + 4, "desk", "#fde68a", "middle", 10);
    svg += R(-DFL, -4, DFL + 3, 4, part) + R(tw2 - 3, -4, DFL + 3, 4, part) + R(0, -td, 3, td, part) + R(tw2 - 3, -td, 3, td, part) + R(0, -td, tw2, 3, part);
    svg += R(8, -td + 3, Math.min(tw2 - 16, 45), Math.min(td - 10, 38), "#1e293b", 2) + VIS.text(X(8 + Math.min(tw2 - 16, 45) / 2), Y(-td + 3 + Math.min(td - 10, 38) / 2) + 3, "power strip", "#94a3b8", "middle", 9);
    [-DFL / 2, tw2 + DFL / 2].forEach(function(x) { svg += screwV(x, -4.6, 12); });
    svg += VIS.dimH(X(0), X(tw2), Y(-td) + 12, tw2 + " mm", "#93c5fd") + VIS.dimV(X(tw2 + DFL) + 6, Y(0), Y(-td), td + " mm", "#86efac");
    ttl = "Under-desk tray — end view";
    info = "Diamond windows in the bottom and walls let plugs and air through. Prints standing on its end (" + n("tray_len", 150) + " mm tall), and sections butt end to end.";
    warn.push("Use 5/8\" screws so they can't come through a thin desktop.");
    sliders = VIS.slider("Tray width (mm)", "tray_w", 60, 120, 20, tw2, "#93c5fd");
  } else if (item === "raceway") {
    var rw = n("race_w", 16), rh = n("race_h", 10), RO = rw / 2 + 1.6, RT = 1.8 + rh, LO = RO + 0.15, LT = 1.3 + 0.45 + 0.15, gap = 4;
    fit(-LO - LT - 4, -4, LO + LT + 4, RT + 1.6 + gap + 3, 24);
    svg = R(-LO - LT - 4, -4, 2 * (LO + LT + 4), 4, wallc) + R(-RO, 0, 2 * RO, RT, part) + R(-rw / 2, 1.8, rw, rh + 1, VIS.bg);
    [-1, 1].forEach(function(sg) { svg += VIS.poly([[X(sg * RO), Y(RT - 2.6)], [X(sg * (RO + 0.45)), Y(RT - 2.15)], [X(sg * (RO + 0.45)), Y(RT - 1.6)], [X(sg * RO), Y(RT - 1.15)]], part); });
    svg += R(-LO - LT, RT + gap, 2 * (LO + LT), 1.6, "#60a5fa") + R(-LO - LT, RT + gap - 6, LT, 6, "#60a5fa") + R(LO, RT + gap - 6, LT, 6, "#60a5fa");
    var cd2 = Math.min(rh * 0.8, 6.2), k2 = Math.max(1, Math.floor(rw / (cd2 + 0.5)));
    for (var q = 0; q < k2; q++) svg += C(-rw / 2 + cd2 / 2 + 0.3 + q * (cd2 + 0.4), 1.8 + cd2 / 2, cd2 / 2, "#22d3ee", ' stroke="#0f172a" stroke-width="0.6"');
    if (!adh) svg += screwV(0, -3, 1.8);
    svg += VIS.dimH(X(-rw / 2), X(rw / 2), Y(0) + 12, rw + " mm inside", "#93c5fd") + VIS.text(X(LO + LT) + 4, Y(RT + gap), "lid ↓ snaps on", "#93c5fd", "start", 9);
    ttl = "Surface raceway — section (lid lifted to show the snap)";
    info = "The lid's legs flex over the ridges on the base walls. Base prints open side up; the lid prints top-down. Screws every 100 mm.";
  } else {
    var fl = n("flag_len", 30), fh = n("flag_h", 12), t1 = vals.marker_text || "", t2 = vals.marker_text2 || "", mcx = cs[0] + 0.3, mcy = cs[1] + 0.3, tp = mcy / 2 + 1.5;
    fit(-fl / 2 - 12, -mcy / 2 - 4, fl / 2 + 30, tp + fh + 3, 20);
    svg = R(-fl / 2 - 12, -cs[1] / 2, fl + 24, cs[1], ccol, Math.min(2, cs[1] / 2), cstroke) + R(-fl / 2, -tp, fl, 2 * tp, part, 1.5) + R(-fl / 2, tp - 1, fl, fh + 1, part, 0.8);
    var lines = [t1, t2].filter(function(x) { return x; }), fs = Math.min((fh - 3) / Math.max(1, lines.length) * 0.82, (fl - 4) / Math.max(4, Math.max.apply(null, lines.map(function(l) { return l.length; }).concat([1]))) * 1.55) * sc;
    lines.forEach(function(l, i) { svg += '<text x="' + X(0) + '" y="' + (Y(tp + fh / 2) + (i - (lines.length - 1) / 2) * fs * 1.1 + fs * 0.35) + '" fill="#f8fafc" font-size="' + fs.toFixed(1) + '" font-weight="700" text-anchor="middle" font-family="Arial">' + l.replace(/&/g, "&amp;").replace(/</g, "&lt;") + '</text>'; });
    var ex = fl / 2 + 18;
    svg += stad(ex, 0, mcx + 3, mcy + 3, part) + R(ex - 1.1, tp - 1, 2.2, fh * 0.6, part) + stad(ex, 0, mcx, mcy, ccol, cstroke) + R(ex - mcx * 0.36, -mcy / 2 - 2, mcx * 0.72, 2 - 0.01 + mcy * 0.2, VIS.bg) + VIS.text(X(ex), Y(-mcy / 2 - 3) + 6, "end", "#94a3b8", "middle", 9);
    ttl = "Wire marker — side view and end view";
    info = "Snaps onto the cable from the side opposite the flag. Prints standing on its end; inlaid text prints in a second color.";
    if (!lines.length && (vals.icon || "none") === "none") warn.push("The marker has no text or icon.");
    sliders = VIS.slider("Flag length (mm)", "flag_len", 20, 60, 5, fl, "#93c5fd");
  }
  if (cab === "custom" && ["strap", "snap", "multi", "comb", "marker"].indexOf(item) >= 0)
    sliders += VIS.slider("Cable width (mm)", "custom_w", 2, 40, 0.1, n("custom_w", 8), "#fcd34d") + VIS.slider("Cable height (mm)", "custom_h", 2, 40, 0.1, n("custom_h", 8), "#fcd34d");
  card.innerHTML = VIS.title(ttl) + VIS.svgOpen(SW, SH) + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) + sliders;
}

// ============================================================================
// APPLIANCE KNOBS: top view (pointer up) with the D-hole at its real angle, plus a side view
// ============================================================================
function renderApplianceKnob2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var st = vals.style || "fin", D = Math.max(20, n("knob_d", 45)), H = Math.max(12, n("knob_h", 22)), fa = n("flat_angle", 180), sh = vals.shaft || "d635";
  var round = sh === "round635" || sh === "round6", SD = (sh === "custom_d" || sh === "double_d") ? n("shaft_d", 6.35) : (sh === "d635" || sh === "round635") ? 6.35 : 6;
  var SF = (sh === "custom_d" || sh === "double_d") ? Math.min(n("shaft_flat", 4.6), SD - 0.3) : sh === "d635" ? 4.75 : 4.5;
  var SW = 400, SH = 200, svg = VIS.svgOpen(SW, SH), cx = 110, cy = SH / 2 + 4, sc = 160 / D, part = "#3b82f6", part2 = "#60a5fa";
  var P = function(pts) { return VIS.poly(pts.map(function(p) { return [cx + p[0] * sc, cy - p[1] * sc]; }), part); };
  var circ = function(d, f, x, y) { return '<circle cx="' + (cx + (x || 0) * sc) + '" cy="' + (cy - (y || 0) * sc) + '" r="' + d / 2 * sc + '" fill="' + f + '"/>'; };
  // body outline from above
  if (st === "fin") { svg += circ(D, part2) + circ(Math.max(SD + 8, D * 0.42), part); var fw = Math.max(8, D * 0.2); svg += '<rect x="' + (cx - fw / 2 * sc) + '" y="' + (cy - (D - 4) / 2 * sc) + '" width="' + fw * sc + '" height="' + (D - 4) * sc + '" rx="' + 3 * sc + '" fill="' + part + '"/>'; }
  else if (st === "fluted") { svg += circ(D, part); var nf = Math.max(12, Math.round(Math.PI * D / 5)); for (var i = 0; i < nf; i++) { var a = i * 2 * Math.PI / nf; svg += circ(3.6, VIS.bg, (D / 2 + 0.6) * Math.cos(a), (D / 2 + 0.6) * Math.sin(a)); } }
  else if (st === "chicken_head") {
    var rr = Math.max(SD + 8, D * 0.5) / 2, tip = D * 0.52, tr = D * 0.08, pts = [];
    for (var k = 0; k <= 36; k++) { var t = Math.PI * (0.05 + 0.9 * k / 36) + Math.PI; pts.push([rr * Math.cos(t), rr * Math.sin(t)]); }
    pts.push([tr, tip], [0, tip + tr], [-tr, tip]);
    svg += circ(D * 0.62, part2) + P(pts.map(function(p) { return [p[0], p[1]]; }));
  } else if (st === "skirted_grip") { svg += circ(D, part2); var g = D * 0.72; svg += circ(g, part); for (var j = 0; j < 8; j++) { var b = (j * 45 + 22.5) * Math.PI / 180; svg += circ(g * 0.26, part2, (g / 2 + g * 0.06) * Math.cos(b), (g / 2 + g * 0.06) * Math.sin(b)); } }
  else { svg += circ(D, part); svg += '<rect x="' + (cx - Math.max(6, D * 0.14) / 2 * sc) + '" y="' + (cy - D * 0.45 * sc) + '" width="' + Math.max(6, D * 0.14) * sc + '" height="' + D * 0.9 * sc + '" rx="' + 2.5 * sc + '" fill="' + part2 + '"/>'; }
  // the shaft hole, rotated: the flat faces fa° clockwise from the pointer (up)
  var hs = sc * 2.2, hr = SD / 2;
  var hole = '<g transform="translate(' + cx + ',' + cy + ') rotate(' + fa + ')">';
  if (round) hole += '<circle cx="0" cy="0" r="' + hr * hs + '" fill="' + VIS.bg + '"/>';
  else {
    var f1 = SF - hr;   // the flat, measured from the center toward the pointer
    hole += '<clipPath id="dclip"><rect x="' + (-hr * hs) + '" y="' + (sh === "double_d" ? -SF / 2 * hs : -f1 * hs) + '" width="' + 2 * hr * hs + '" height="' + (sh === "double_d" ? SF * hs : (hr + f1) * hs) + '"/></clipPath>';
    hole += '<circle cx="0" cy="0" r="' + hr * hs + '" fill="' + VIS.bg + '" clip-path="url(#dclip)"/>';
    hole += '<line x1="' + (-hr * hs) + '" y1="' + (-f1 * hs) + '" x2="' + (hr * hs) + '" y2="' + (-f1 * hs) + '" stroke="#fcd34d" stroke-width="2"/>';
  }
  hole += '</g>';
  svg += hole + VIS.text(cx, cy + hr * hs + 14, "shaft hole (2× scale)", "#94a3b8", "middle", 9);
  // pointer arrow
  svg += '<polygon points="' + cx + ',' + (cy - D / 2 * sc - 12) + ' ' + (cx - 6) + ',' + (cy - D / 2 * sc - 2) + ' ' + (cx + 6) + ',' + (cy - D / 2 * sc - 2) + '" fill="#ef4444"/>' + VIS.text(cx + 10, cy - D / 2 * sc - 4, "pointer", "#fca5a5", "start", 9);
  // side view
  var bx = 290, by = SH - 22, ss = Math.min(120 / D, (SH - 50) / H), dep = Math.min(n("shaft_depth", 15), H - 2.5);
  svg += '<rect x="' + (bx - D / 2 * ss) + '" y="' + (by - H * ss) + '" width="' + D * ss + '" height="' + H * ss + '" rx="2" fill="' + part + '"/>' +
         '<rect x="' + (bx - SD / 2 * ss) + '" y="' + (by - dep * ss) + '" width="' + SD * ss + '" height="' + dep * ss + '" fill="' + VIS.bg + '"/>' +
         VIS.bed(bx - D / 2 * ss - 6, bx + D / 2 * ss + 6, by) + VIS.dimV(bx + D / 2 * ss + 8, by, by - dep * ss, dep + " mm", "#86efac") + VIS.text(bx, 18, "side view", "#94a3b8", "middle", 9);
  svg += '</svg>';
  var warn = [];
  if (dep < 12) warn.push("Appliance shafts usually need 12–18 mm of grip.");
  var info = (round ? "Round shaft: the M3 set screw goes in on the pointer side. " : "The yellow line is the shaft's flat. Look at your appliance's shaft at the position where the old knob pointed (OFF, say) and set the angle so this flat matches. ") +
             "Prints base-down; the hole opens at the bed.";
  card.innerHTML = VIS.title("Appliance knob — top view (pointer up) and side view") + svg + VIS.info(info) + VIS.warn(warn) +
    (round ? "" : VIS.slider("Flat angle, clockwise from the pointer (°)", "flat_angle", 0, 359, 1, fa, "#fcd34d")) +
    VIS.slider("Knob Ø (mm)", "knob_d", 20, 70, 1, D, "#93c5fd") + VIS.slider("Shaft depth (mm)", "shaft_depth", 6, 25, 1, dep, "#86efac");
}

// ============================================================================
// HOOKS & HANGERS: the outline as printed (it lies on its side), same paths as 29_hooks_hangers.scad
// ============================================================================
function renderHook2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.hanger || "wall_hook", T = n("thick", 6), W = n("width", 20), PT = Math.max(5, T), reach = n("reach", 40), curl = n("curl", 10);
  var adh = vals.mount === "adhesive", mat = vals.material || "petg";
  var SIG = { pla: 22, petg: 18, abs: 18, nylon: 22 }[mat] || 18, MATN = { pla: "PLA", petg: "PETG", abs: "ABS/ASA", nylon: "nylon" }[mat];
  var arc = function(cx, cy, r, a0, a1, st) { var o = [], sgn = a1 > a0 ? 1 : -1; for (var a = a0; sgn * (a1 - a) >= -1e-9; a += sgn * (st || 10)) o.push([cx + r * Math.cos(a * Math.PI / 180), cy + r * Math.sin(a * Math.PI / 180)]); return o; };
  var hook = function(x0, y0, L, r) { return [[x0, y0]].concat(arc(x0 + L - r, y0 + r, r, -90, 80)); };
  var strokes = [], rects = [], holes = [], label = "", armL = reach, extra = "", fillets = [];
  var plate = function(y0, y1) { rects.push([-PT, y0, PT, y1 - y0]); };
  // same helpers as the generator
  var fil = function(L) { return Math.min(10, L * 0.3); }, tipY = function(y0, r) { return y0 + r + r * Math.sin(80 * Math.PI / 180) + T / 2; }, HEAD = n("screw_d", 4) + 1.5;
  if (type === "wall_hook") {
    var top = tipY(0, curl) + HEAD + 3, bot = -(T / 2 + fil(reach)) - HEAD - 2;
    plate(bot - 8, top + 8); strokes.push(hook(0, 0, reach, curl)); holes.push([0, top], [0, bot]); fillets.push([0, 0, fil(reach)]);
  } else if (type === "coat_hook") {
    var uy = tipY(0, curl) + HEAD * 2 + fil(reach * 0.6) + T / 2 + 6, ur = Math.max(6, curl * 0.7);
    var mid = (tipY(0, curl) + (uy - T / 2 - fil(reach * 0.6))) / 2, ctop = tipY(uy, ur) + HEAD + 3;
    plate(-T / 2 - fil(reach) - 4, ctop + 8); strokes.push(hook(0, 0, reach, curl), hook(0, uy, reach * 0.6, ur)); holes.push([0, ctop], [0, mid]);
    fillets.push([0, 0, fil(reach)], [0, uy, fil(reach * 0.6)]);
  } else if (type === "headphone") {
    var drop = 45, sad = 70, R = 60, th = Math.asin(sad / 2 / R) * 180 / Math.PI;
    rects.push([-42, -PT, 42 + T / 2, PT], [-T / 2, -drop, T, drop - PT]);
    strokes.push(arc(sad / 2, -drop + R * Math.cos(th * Math.PI / 180), R, -90 - th, -90 + th, 4), [[sad, -drop], [sad + 2, -drop + 9]]);
    extra = { down: [-22, -36] }; armL = 70;
  } else if (type === "over_door") {
    var g = n("door_t", 35) + 1;
    strokes.push([[-g - T / 2, -25], [-g - T / 2, T / 2], [T / 2, T / 2], [T / 2, -60]], hook(T / 2, -60, reach, curl));
    label = "door " + n("door_t", 35) + " mm";
  } else if (type === "under_shelf") {
    var g2 = n("shelf_t", 19) + 0.4;
    strokes.push([[-30, g2 + T / 2], [T / 2, g2 + T / 2], [T / 2, -30]], [[-30, -T / 2], [T / 2, -T / 2]], hook(T / 2, -30, reach, curl));
    label = "shelf " + n("shelf_t", 19) + " mm";
  } else if (type === "rod_bracket") {
    // closet-rod end flanges, seen from the room (front view): flange, socket, screw holes; the open one has a slot to the top
    var rd = n("rod_d", 31.75), rin = rd + 1, rout = rin + 8, F = Math.max(60, rout + 30), style = vals.rod_style || "set";
    var showOpen = style === "set" ? [false, true] : [style === "open"], SWr = 380, SHr = 190, scr = Math.min((SWr - 40) / (showOpen.length * (F + 10)), (SHr - 40) / F);
    var svgR = VIS.svgOpen(SWr, SHr);
    showOpen.forEach(function(op, i) {
      var cx = 20 + (F / 2 + i * (F + 10)) * scr + (showOpen.length === 1 ? (SWr - 40 - F * scr) / 2 : 0), cy = SHr / 2 + 8;
      svgR += '<circle cx="' + cx + '" cy="' + cy + '" r="' + F / 2 * scr + '" fill="#3b82f6"/><circle cx="' + cx + '" cy="' + cy + '" r="' + rout / 2 * scr + '" fill="#60a5fa"/>';
      svgR += '<circle cx="' + cx + '" cy="' + cy + '" r="' + rin / 2 * scr + '" fill="' + VIS.bg + '"/><circle cx="' + cx + '" cy="' + cy + '" r="' + rd / 2 * scr + '" fill="#94a3b8" opacity="0.7"/>';
      if (op) svgR += '<rect x="' + (cx - rin / 2 * scr) + '" y="' + (cy - rout / 2 * scr - 1) + '" width="' + rin * scr + '" height="' + rout / 2 * scr + '" fill="' + VIS.bg + '" opacity="0.85"/>' + VIS.text(cx, cy + (rout / 2 + (F / 2 - rout / 2) / 2) * scr + 4, "▲ UP", "#fcd34d", "middle", 10);
      [30, 150, 270].forEach(function(a) { var rr2 = (rout / 2 + F / 2) / 2; svgR += '<circle cx="' + (cx + rr2 * Math.cos(a * Math.PI / 180) * scr) + '" cy="' + (cy - rr2 * Math.sin(a * Math.PI / 180) * scr) + '" r="' + 2.2 * scr + '" fill="' + VIS.bg + '"/>'; });
      svgR += VIS.text(cx, 18, op ? "open-top (rod drops in)" : "closed (rod slides in)", "#e2e8f0", "middle", 10);
    });
    svgR += '</svg>';
    card.innerHTML = VIS.title("Closet-rod end flanges — front view (as they go on the wall)") + svgR +
      VIS.info("Screw them to the closet's end walls facing each other. Slide the rod into the closed one, then lower it into the open one (slot up, as the arrow shows). Each prints flat, wall side down: no supports.") +
      VIS.slider("Rod Ø (mm)", "rod_d", 19, 40, 0.05, rd, "#fcd34d");
    return;
  } else if (type === "shelf_bracket") {
    var D = n("shelf_depth", 150), Hb = D * 0.75, b = Math.max(T, 6), ys = -Hb + 8;
    plate(-Hb - 22, 0); rects.push([-PT, -b, D + PT, b]); strokes.push([[b / 2, ys], [D - 15, -b / 2]]); holes.push([0, -Hb - 13], [0, -Hb * 0.45]); armL = D;
    extra = { up: [D * 0.5, D - 7], b: b };
  }
  if (type === "tool_rack") {
    var slots = n("slots", 6), sw = n("slot_w", 7), sp = n("slot_pitch", 25), L = slots * sp + 10, sd = Math.max(25, sw + 16);
    var svgT = VIS.svgOpen(380, 150), sc0 = Math.min(340 / L, 3);
    var x0 = 190 - L / 2 * sc0;
    svgT += '<rect x="' + x0 + '" y="40" width="' + L * sc0 + '" height="' + T * sc0 + '" fill="#3b82f6"/>';
    for (var i = 0; i < slots; i++) svgT += '<rect x="' + (x0 + (5 + sp / 2 + i * sp - sw / 2) * sc0) + '" y="40" width="' + sw * sc0 + '" height="' + (sd - 6) * 0.15 * sc0 + '" fill="' + VIS.bg + '"/>' +
      '<circle cx="' + (x0 + (5 + sp / 2 + i * sp) * sc0) + '" cy="' + (40 + T * sc0 / 2) + '" r="' + sw / 2 * sc0 + '" fill="#94a3b8" opacity="0.6"/>';
    svgT += VIS.dimH(x0, x0 + L * sc0, 26, L + " mm", "#fcd34d") + VIS.text(190, 100, slots + " slots, " + sw + " mm wide, " + sp + " mm apart (top view, wall at the bottom)", "#cbd5e1", "middle", 10) + '</svg>';
    card.innerHTML = VIS.title("Tool rack — top view") + svgT + VIS.info("Prints with the wall plate flat on the bed and the shelf standing up, so the slots are open notches (no supports).") +
      VIS.slider("Slots", "slots", 2, 16, 1, slots, "#93c5fd") + VIS.slider("Slot width (mm)", "slot_w", 3, 25, 0.5, sw, "#fcd34d");
    return;
  }
  // bounds
  var pts = []; strokes.forEach(function(st) { pts = pts.concat(st); }); rects.forEach(function(r) { pts.push([r[0], r[1]], [r[0] + r[2], r[1] + r[3]]); });
  if (extra && extra.ring) { var rg = extra.ring; pts.push([rg[0] + rg[2] + rg[3], rg[1] + rg[2] + rg[3]], [rg[0] - rg[2] - rg[3], rg[1] - rg[2] - rg[3]]); }
  var xs = pts.map(function(p) { return p[0]; }), ys2 = pts.map(function(p) { return p[1]; });
  var mnx = Math.min.apply(null, xs) - T, mxx = Math.max.apply(null, xs) + T, mny = Math.min.apply(null, ys2) - T, mxy = Math.max.apply(null, ys2) + T;
  var SW = 380, SH = 200, sc = Math.min((SW - 120) / (mxx - mnx), (SH - 20) / (mxy - mny)), ox = 30 - mnx * sc, oy = 10 + mxy * sc;
  var X = function(x) { return ox + x * sc; }, Y = function(y) { return oy - y * sc; };
  var svg = VIS.svgOpen(SW, SH), col = "#3b82f6";
  if (type === "over_door" || type === "under_shelf") {
    var gg = type === "over_door" ? n("door_t", 35) + 1 : n("shelf_t", 19) + 0.4;
    svg += type === "over_door" ? '<rect x="' + X(-gg) + '" y="' + Y(0) + '" width="' + gg * sc + '" height="' + 80 * sc + '" fill="#a16207" opacity="0.5"/>' : '<rect x="' + X(-60) + '" y="' + Y(gg) + '" width="' + 60 * sc + '" height="' + gg * sc + '" fill="#a16207" opacity="0.5"/>';
    svg += VIS.text(type === "over_door" ? X(-gg / 2) : X(-40), type === "over_door" ? Y(-30) : Y(gg / 2) + 3, label, "#fde68a", "middle", 9);
  } else if (type === "headphone") svg += '<rect x="0" y="' + (Y(0) - 6) + '" width="' + SW + '" height="6" fill="#a16207" opacity="0.4"/>' + VIS.text(X(20), Y(0) - 9, "desk (underside)", "#fde68a", "start", 9);
  else svg += '<rect x="' + (X(-PT) - 6) + '" y="0" width="6" height="' + SH + '" fill="#a16207" opacity="0.4"/>';
  rects.forEach(function(r) { svg += '<rect x="' + X(r[0]) + '" y="' + Y(r[1] + r[3]) + '" width="' + r[2] * sc + '" height="' + r[3] * sc + '" fill="' + col + '"/>'; });
  strokes.forEach(function(st) { svg += '<polyline points="' + st.map(function(p) { return X(p[0]).toFixed(1) + "," + Y(p[1]).toFixed(1); }).join(" ") + '" fill="none" stroke="' + col + '" stroke-width="' + (T * sc).toFixed(1) + '" stroke-linejoin="round" stroke-linecap="round"/>'; });
  if (extra && extra.ring) {
    var q = extra.ring;
    svg += '<circle cx="' + X(q[0]) + '" cy="' + Y(q[1]) + '" r="' + (q[2] + q[3]) * sc + '" fill="' + col + '"/><rect x="' + X(-0.1) + '" y="' + Y(q[1] + q[2] + q[3]) + '" width="' + q[0] * sc + '" height="' + 2 * (q[2] + q[3]) * sc + '" fill="' + col + '"/>';
    svg += '<circle cx="' + X(q[0]) + '" cy="' + Y(q[1]) + '" r="' + q[2] * sc + '" fill="' + VIS.bg + '"/>';
    if (q[4]) svg += '<rect x="' + X(q[0] - q[2]) + '" y="' + Y(q[1] + 2 * q[2] + q[3]) + '" width="' + (2 * q[2] + q[3] + 1) * sc + '" height="' + (2 * q[2] + q[3]) * sc + '" fill="' + VIS.bg + '"/>';
    svg += '<circle cx="' + X(q[0]) + '" cy="' + Y(q[1]) + '" r="' + (q[2] - 0.5) * sc + '" fill="#94a3b8" opacity="0.5"/>';
  }
  fillets.forEach(function(f) { svg += '<polygon points="' + [[f[0], f[1] - T / 2 - f[2]], [f[0], f[1]], [f[0] + f[2], f[1]]].map(function(p) { return X(p[0]).toFixed(1) + "," + Y(p[1]).toFixed(1); }).join(" ") + '" fill="' + col + '"/>'; });
  if (type === "headphone") svg += '<polygon points="' + [[-T / 2, -PT - 12], [-T / 2, -PT], [-T / 2 - 12, -PT], [T / 2 + 12, -PT], [T / 2, -PT], [T / 2, -PT - 12]].map(function(p) { return X(p[0]).toFixed(1) + "," + Y(p[1]).toFixed(1); }).join(" ") + '" fill="' + col + '"/>';
  if (extra && extra.down && !adh) extra.down.forEach(function(x) { svg += '<rect x="' + (X(x) - n("screw_d", 4) / 2 * sc) + '" y="' + Y(0) + '" width="' + n("screw_d", 4) * sc + '" height="' + PT * sc + '" fill="' + VIS.bg + '"/>'; });
  if (extra && extra.up) extra.up.forEach(function(x) { svg += '<rect x="' + (X(x) - n("screw_d", 4) / 2 * sc) + '" y="' + Y(0) + '" width="' + n("screw_d", 4) * sc + '" height="' + extra.b * sc + '" fill="' + VIS.bg + '"/>'; });
  if (!adh) holes.forEach(function(h) { svg += '<rect x="' + X(-PT) + '" y="' + (Y(h[1]) - n("screw_d", 4) / 2 * sc) + '" width="' + PT * sc + '" height="' + n("screw_d", 4) * sc + '" fill="' + VIS.bg + '"/>'; });
  var kgv = SIG * W * T * T / (6 * Math.max(armL, 1)) / 9.81;
  var isHook = type !== "shelf_bracket" && type !== "rod_bracket";
  if (isHook) svg += VIS.text(SW - 60, 30, "≈ " + kgv.toFixed(1) + " kg", "#86efac", "middle", 14) + VIS.text(SW - 60, 46, "at the tip, " + MATN, "#94a3b8", "middle", 9);
  svg += '</svg>';
  var warn = [];
  if (kgv < 1 && /hook|door|shelf/.test(type) && type !== "shelf_bracket") warn.push("Under 1 kg: make the arm thicker or wider, or the reach shorter.");
  var title = { wall_hook: "Wall hook", coat_hook: "Coat hook", headphone: "Headphone hanger", over_door: "Over-the-door hook", under_shelf: "Under-shelf hook", rod_bracket: "Closet-rod bracket", shelf_bracket: "Shelf bracket" }[type] + " — outline as printed (lying on its side)";
  var info = "Every layer is this outline, " + W + " mm thick: no supports, and the layers follow the hook (the strong way). " + (isHook ? "Load is an estimate with a 2× margin" : "Use two or more per shelf or rod") + (adh ? "; adhesive strips usually give out first." : "; the screws and wall anchors matter as much as the plastic.");
  var sl = (/hook|door|shelf$/.test(type) && type !== "shelf_bracket" ? VIS.slider("Reach (mm)", "reach", 15, 120, 1, reach, "#fcd34d") : "") + VIS.slider("Arm thickness (mm)", "thick", 3, 12, 0.5, T, "#93c5fd") + VIS.slider("Width (mm)", "width", 8, 50, 1, W, "#86efac");
  card.innerHTML = VIS.title(title) + svg + VIS.info(info) + VIS.warn(warn) + sl;
}

// ============================================================================
// CAMERA MOUNTS (same dimensions as 28_camera_mounts.scad)
// ============================================================================
function renderCamera2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.part || "gopro_tripod", SW = 380, SH = 180, svg = VIS.svgOpen(SW, SH), info = "", sliders = "", warn = [], title = "";
  var part = "#3b82f6", part2 = "#60a5fa", metal = "#94a3b8", grey = "#475569";
  var R = function(x, y, w, h, f, extra) { return '<rect x="' + x.toFixed(1) + '" y="' + y.toFixed(1) + '" width="' + Math.max(0, w).toFixed(1) + '" height="' + Math.max(0, h).toFixed(1) + '" fill="' + f + '"' + (extra || "") + '/>'; };
  var fit = n("finger_fit", 0.2), GPG = 3 + fit;
  // GoPro fingers seen from the front: prongs and gaps to scale
  var fingersFront = function(cx, by, sc, prongs) {
    var span = prongs * 3 + (prongs - 1) * GPG, out = "", x0 = cx - span / 2 * sc;
    for (var i = 0; i < prongs; i++) out += R(x0 + i * (3 + GPG) * sc, by - 16 * sc, 3 * sc, 16 * sc, part, ' rx="' + 1.5 * sc + '"');
    if (prongs === 3) out += R(x0 + span * sc, by - 14 * sc, 4 * sc, 14 * sc, part2) + VIS.text(x0 + (span + 2) * sc, by - 15 * sc, "M5 nut", "#e2e8f0", "middle", 9);
    out += '<line x1="' + (x0 - 6) + '" y1="' + (by - 8.5 * sc) + '" x2="' + (x0 + (span + 6) * sc) + '" y2="' + (by - 8.5 * sc) + '" stroke="#fcd34d" stroke-dasharray="3,3"/>';
    return out;
  };
  if (type === "gopro_tripod" || type === "gopro_camera") {
    var tri = type === "gopro_tripod", sc = 4.2, cx = 140, by = SH - 22, bw = tri ? 32 : 26, bh = tri ? 10 : 11.5;
    svg += R(cx - bw / 2 * sc, by - bh * sc, bw * sc, bh * sc, part2);
    if (tri) svg += R(cx - 6.4 * sc, by - 5.9 * sc, 12.8 * sc, 5.9 * sc, metal) + VIS.text(cx, by - 2.5 * sc, '1/4"-20 nut', "#0b1220", "middle", 9);
    else svg += R(cx - 3.2 * sc, by - 4.5 * sc, 6.35 * sc, 9.5 * sc, metal) + R(cx - 5.7 * sc, by - 9.1 * sc, 11.4 * sc, 4.6 * sc, metal) + VIS.text(cx + 7 * sc, by + 12, 'bolt: 5 mm out for the camera', "#cbd5e1", "start", 9);
    svg += fingersFront(cx, by - bh * sc + 1, sc, tri ? 3 : 2) + VIS.bed(cx - bw / 2 * sc - 8, cx + bw / 2 * sc + 8, by);
    svg += VIS.text(300, 40, tri ? "3 prongs (mount side)" : "2 prongs (camera side)", "#e2e8f0", "middle", 11) + VIS.text(300, 58, "prongs 3.0 mm, gaps " + GPG.toFixed(2) + " mm", "#93c5fd", "middle", 10) + VIS.text(300, 74, "Ø5 mm screw, 8.5 mm up", "#93c5fd", "middle", 10);
    title = tri ? "GoPro mount → tripod — front view as printed" : "GoPro 2-prong → camera — front view as printed";
    info = tri ? 'The tripod screw goes into a 1/4"-20 nut pressed into the bottom (it pushes through one thin printed layer above the nut). Fingers print standing up; the screw holes are teardrops.'
               : 'Slide a 1/4"-20 × 3/8" hex bolt into the side slot (head inside, thread down): 5 mm sticks out for the camera. Fingers print standing up.';
    sliders = VIS.slider("Finger gap fit (mm)", "finger_fit", 0, 0.5, 0.05, fit, "#93c5fd");
  } else if (type === "shoe_foot") {
    var sf = n("shoe_fit", 0.2), sc2 = 5.5, cx2 = 150, by2 = SH - 18, gp = vals.shoe_top === "gopro3";
    var X = function(x) { return cx2 + x * sc2; }, Y = function(z) { return by2 - z * sc2; };
    var shW = 18.6 - sf, shT = 2 - sf / 2, neck = 12, nh = 3.2, topW = gp ? 22 : 24, fl = (topW - neck) / 2;
    // camera's shoe (grey) around the foot
    svg += R(X(-14), Y(shT + 1.6), (14 - 6.5) * sc2, 1.6 * sc2, grey) + R(X(6.5), Y(shT + 1.6), (14 - 6.5) * sc2, 1.6 * sc2, grey) + R(X(-14), Y(0) , 28 * sc2, 0.6 * sc2, grey);
    svg += VIS.poly([[X(-shW / 2), Y(0)], [X(shW / 2), Y(0)], [X(shW / 2), Y(shT)], [X(neck / 2), Y(shT)], [X(neck / 2), Y(shT + nh)], [X(topW / 2), Y(shT + nh + fl)], [X(topW / 2), Y(shT + nh + fl + (gp ? 3 : 11))],
                     [X(-topW / 2), Y(shT + nh + fl + (gp ? 3 : 11))], [X(-topW / 2), Y(shT + nh + fl)], [X(-neck / 2), Y(shT + nh)], [X(-neck / 2), Y(shT)], [X(-shW / 2), Y(shT)]], part);
    if (!gp) svg += R(X(-5.7), Y(shT + nh + fl + 2 + 5.9), 11.4 * sc2, 5.9 * sc2, metal) + R(X(-3.3), Y(shT + nh + fl + 11), 6.6 * sc2, 3.2 * sc2, VIS.bg);
    else svg += fingersFront(cx2, Y(shT + nh + fl + 3) + 1, sc2 * 0.6, 3);
    svg += VIS.text(X(14) + 4, Y(shT + 0.8) + 3, "camera shoe", "#94a3b8", "start", 9) + VIS.text(X(topW / 2) + 6, Y(shT + nh + fl / 2) + 3, "45° flare", "#93c5fd", "start", 9);
    title = "Cold-shoe foot — cross-section in the shoe";
    info = 'Slides into the camera\'s hot / cold shoe (18.6 mm rails). ' + (gp ? "GoPro 3-prong mount on top." : 'A 1/4"-20 nut slides into the side slot; screw your mic or light down into it.') + " The 45° flare means nothing hangs over air.";
    sliders = VIS.slider("Shoe fit (mm)", "shoe_fit", 0, 0.5, 0.05, sf, "#93c5fd");
  } else if (type === "shoe_receiver") {
    var sf2 = n("shoe_fit", 0.2), sc3 = 8, cx3 = 170, by3 = SH - 40, ch = 2.2 + sf2, inW = 18.6 + 2 * sf2 + 0.4;
    var X3 = function(x) { return cx3 + x * sc3; }, Y3 = function(z) { return by3 - z * sc3; };
    svg += VIS.poly([[X3(-13), Y3(0)], [X3(13), Y3(0)], [X3(13), Y3(4 + ch + 1.8)], [X3(6.5), Y3(4 + ch + 1.8)], [X3(6.5), Y3(4 + ch)], [X3(inW / 2), Y3(4 + ch)], [X3(inW / 2), Y3(4)],
                     [X3(-inW / 2), Y3(4)], [X3(-inW / 2), Y3(4 + ch)], [X3(-6.5), Y3(4 + ch)], [X3(-6.5), Y3(4 + ch + 1.8)], [X3(-13), Y3(4 + ch + 1.8)]], part);
    svg += R(X3(-9.3), Y3(4 + 2), 18.6 * sc3, 2 * sc3, "#cbd5e1", ' opacity="0.6"') + VIS.text(cx3, Y3(4 + 1) + 4, "shoe foot", "#0b1220", "middle", 9);
    svg += R(X3(-3.3), Y3(4), 6.6 * sc3, 4 * sc3, VIS.bg) + VIS.text(cx3, by3 + 16, vals.receiver_mount === "screws_m3" ? "2 × M3 countersunk" : '1/4"-20 flat-head, flush', "#cbd5e1", "middle", 9);
    title = "Cold-shoe receiver — top view as printed (stands on end)";
    info = "Prints standing on end, so every layer is this profile: no overhangs. The mounting screw's head sits flush with the channel floor.";
  } else if (type === "arca_plate") {
    var L = n("arca_len", 60), sc4 = 4.4, cx4 = 110, by4 = SH - 30;
    var X4 = function(x) { return cx4 + x * sc4; }, Y4 = function(z) { return by4 - z * sc4; };
    svg += VIS.poly([[X4(-14), Y4(0)], [X4(14), Y4(0)], [X4(19), Y4(5)], [X4(19), Y4(10)], [X4(-19), Y4(10)], [X4(-19), Y4(5)]], part);
    svg += VIS.poly([[X4(-24), Y4(-2)], [X4(-17), Y4(-2)], [X4(-12), Y4(3)], [X4(-17), Y4(7)], [X4(-24), Y4(7)]], grey) + VIS.poly([[X4(24), Y4(-2)], [X4(17), Y4(-2)], [X4(12), Y4(3)], [X4(17), Y4(7)], [X4(24), Y4(7)]], grey);
    svg += VIS.text(cx4, by4 + 14, "38 mm, 45° dovetail; grey = tripod clamp", "#cbd5e1", "middle", 9);
    var tx = 250, ts = Math.min(110 / L, 2.6), sl = vals.arca_screw === "hole" ? 0 : Math.max(0, L - 26);
    svg += R(tx, 40, L * ts, 38 * ts, part2, ' rx="2"') + R(tx + (L / 2 - sl / 2 - 3.3) * ts, 40 + (19 - 3.3) * ts, (sl + 6.6) * ts, 6.6 * ts, VIS.bg, ' rx="' + 3.3 * ts + '"') + VIS.text(tx + L * ts / 2, 34, L + " mm", "#fcd34d", "middle", 10);
    title = "Arca-Swiss plate — cross-section in a clamp, and top view";
    info = "Prints camera-face down (flat top on the bed), so the counterbore opens upward and the bevels narrow upward: no supports. " + (sl > 0 ? "The camera screw slides along a " + sl + " mm slot to balance the camera." : "Single centered screw hole.");
    sliders = VIS.slider("Length (mm)", "arca_len", 30, 150, 1, L, "#fcd34d");
  } else if (type === "lens_cap") {
    var od = n("lens_od", 58), cf = n("cap_fit", 0.25), dep = n("cap_depth", 10), id = od + 2 * cf, sc5 = Math.min(250 / (id + 6), 6), cx5 = 170, by5 = SH - 20;
    var X5 = function(x) { return cx5 + x * sc5; }, Y5 = function(z) { return by5 - z * sc5; };
    svg += R(X5(-id / 2 - 2.2), Y5(2 + dep), 2.2 * sc5, (2 + dep) * sc5, part) + R(X5(id / 2), Y5(2 + dep), 2.2 * sc5, (2 + dep) * sc5, part) + R(X5(-id / 2 - 2.2), Y5(2), (id + 4.4) * sc5, 2 * sc5, part);
    svg += R(X5(-od / 2), Y5(2 + dep + 6), od * sc5, (dep + 4) * sc5, grey, ' opacity="0.7"') + VIS.text(cx5, Y5(2 + dep) - 6, "lens barrel Ø" + od, "#e2e8f0", "middle", 10);
    svg += VIS.bed(X5(-id / 2 - 6), X5(id / 2 + 6), by5) + VIS.dimH(X5(-id / 2), X5(id / 2), by5 + 12, "Ø" + id.toFixed(1) + " inside + crush ribs", "#fcd34d");
    title = "Slip-on lens cap — cross-section (prints top-down)";
    info = "Measure the barrel where the cap will sit. Crush ribs inside grip it; set the fit looser if it's hard to push on.";
    sliders = VIS.slider("Barrel Ø (mm)", "lens_od", 30, 100, 0.5, od, "#fcd34d") + VIS.slider("Depth (mm)", "cap_depth", 4, 20, 1, dep, "#93c5fd");
  } else if (type === "card_holder") {
    var sd = n("sd_slots", 4), ms = n("micro_slots", 6), sc6 = 3.2, x6 = 30, y6 = 40;
    var W6 = Math.max(sd > 0 ? 30.6 : 0, ms > 0 ? 32.2 : 0, 30), L6 = 4 + sd * 5.7 + (ms > 0 ? Math.ceil(ms / 2) * 4.5 + 2 : 0);
    svg += R(x6, y6, L6 * sc6, W6 * sc6, part2, ' rx="6"');
    for (var i = 0; i < sd; i++) svg += R(x6 + (3 + i * 5.7 + 1.5) * sc6, y6 + (W6 / 2 - 12.3) * sc6, 2.7 * sc6, 24.6 * sc6, VIS.bg);
    for (var j = 0; j < ms; j++) svg += R(x6 + (3 + sd * 5.7 + 2 + Math.floor(j / 2) * 4.5 + 1.5) * sc6, y6 + (W6 / 2 + (j % 2 ? 1.5 : -13.1)) * sc6, 1.5 * sc6, 11.6 * sc6, VIS.bg);
    title = "Card holder — top view";
    info = sd + " SD + " + ms + " microSD slots, open on top (prints without supports).";
    sliders = VIS.slider("SD slots", "sd_slots", 0, 12, 1, sd, "#93c5fd") + VIS.slider("microSD slots", "micro_slots", 0, 16, 1, ms, "#93c5fd");
  } else {
    var sc7 = 6, cx7 = 120, cy7 = SH / 2;
    svg += '<circle cx="' + cx7 + '" cy="' + cy7 + '" r="' + 10 * sc7 + '" fill="' + part + '"/>';
    for (var a = 0; a < 360; a += 30) svg += '<circle cx="' + (cx7 + 10 * sc7 * Math.cos(a * Math.PI / 180)) + '" cy="' + (cy7 + 10 * sc7 * Math.sin(a * Math.PI / 180)) + '" r="' + 1.5 * sc7 + '" fill="' + part + '"/>';
    svg += VIS.poly([0, 60, 120, 180, 240, 300].map(function(d) { return [cx7 + 4.76 * sc7 * Math.cos(d * Math.PI / 180), cy7 + 4.76 * sc7 * Math.sin(d * Math.PI / 180)]; }), metal) + '<circle cx="' + cx7 + '" cy="' + cy7 + '" r="' + 2.7 * sc7 + '" fill="' + VIS.bg + '"/>';
    svg += VIS.text(270, 70, "Ø20 knurled knob", "#e2e8f0", "middle", 11) + VIS.text(270, 88, "M5 hex bolt head inside", "#93c5fd", "middle", 10);
    title = "GoPro thumb knob — top view";
    info = "Press an M5 × 30 hex bolt's head into the pocket (prints pocket-up). Use it with the M5 nut in the mount's outer finger.";
  }
  svg += '</svg>';
  card.innerHTML = VIS.title(title) + svg + VIS.info(info) + VIS.warn(warn) + sliders;
}

// ============================================================================
// PIVOTS & FLEXURES (same arithmetic as 27_pivots_flexures.scad)
// ============================================================================
function renderPivot2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.part_type || "ball_joint", SW = 380, SH = 190, svg = VIS.svgOpen(SW, SH), info = "", sliders = "", warn = [];
  var part = "#3b82f6", part2 = "#60a5fa", metal = "#cbd5e1";
  var mat = vals.material || "petg";
  var E = { pla: 3500, petg: 2100, abs: 2200, nylon: 1600, tpu: 30, pp: 1300 }[mat] || 2100, SMAX = { pla: 0.02, petg: 0.03, abs: 0.03, nylon: 0.05, tpu: 0.3, pp: 0.08 }[mat] || 0.03;
  var MATN = { pla: "PLA", petg: "PETG", abs: "ABS/ASA", nylon: "nylon", tpu: "TPU", pp: "polypropylene" }[mat];
  if (type === "ball_joint") {
    var bd = n("ball_d", 20), R = bd / 2, fit = n("ball_fit", 0.2), pitch = bd >= 25 ? 2.5 : 2, TD = bd + 4.8 + 1.3 * pitch, TLEN = Math.max(8, R * 0.9);
    var base = vals.socket_base === "female_1420" ? "female_1420" : "plate", BT = base === "plate" ? 4 : 0;
    var FLOOR = Math.max(base === "female_1420" ? 10 : 3, BT + 2 + TLEN - R), ZC = FLOOR + R, CT = ZC - 1, z0 = CT - TLEN, RO = 0.9 * R;
    var LIP = ZC + Math.sqrt(Math.pow(R + fit, 2) - RO * RO), NTOP = LIP + 3, NOD = TD + 6, SR = bd / 4, FR = 0.6 * R;
    var lw = vals.ball_split === "lengthwise", se0 = vals.stud_end || "captive_1420", cap = se0 === "captive_1420" && !lw;
    var stem = n("stem_len", 12);
    if (cap) {   // stem nudged to a standard bolt length, head centered on the split (same as the generator)
      var LS = [12.7, 15.875, 19.05, 22.225, 25.4, 31.75, 38.1, 44.45, 50.8], best = null;
      LS.forEach(function(L) { var st = L + 2.1 - 5 - R; if (st >= 4 && (best === null || Math.abs(st - stem) < Math.abs(best - stem))) best = st; });
      if (best !== null) stem = Math.round(best * 10) / 10;
    }
    var rimD = Math.sqrt(RO * RO + Math.pow(LIP - ZC, 2));
    var tilt = Math.round((Math.atan2(RO, LIP - ZC) - Math.asin(Math.min(1, (SR + 0.6) / rimD))) * 180 / Math.PI);
    var top = NTOP + stem + 10, sc = Math.min((SH - 20) / top, 150 / (TD + 18)), cx = 130, by = SH - 10;
    var X = function(x) { return cx + x * sc; }, Y = function(z) { return by - z * sc; };
    if (base === "plate") svg += '<rect x="' + X(-(TD + 18) / 2) + '" y="' + Y(4) + '" width="' + (TD + 18) * sc + '" height="' + 4 * sc + '" fill="' + part2 + '"/>';
    // socket body (cut in half) with the seat, nut around the threads
    [-1, 1].forEach(function(sd) {
      var outer = TD / 2, inner = R + fit;
      var pts = []; for (var a = -90; a <= -5; a += 5) { var r = a * Math.PI / 180; pts.push([sd * inner * Math.cos(r), ZC + inner * Math.sin(r)]); }
      var poly = [[sd * 0, BT], [sd * outer, BT], [sd * outer, CT], [sd * Math.sqrt(Math.max(0, inner * inner - 1)), CT]].concat(pts.reverse()).concat([[0, FLOOR - fit]]);
      svg += VIS.poly(poly.map(function(p) { return [X(p[0]), Y(p[1])]; }), part2);
      // nut
      var lipR = RO, np = [[sd * (TD / 2 - 1.2), z0], [sd * NOD / 2, z0], [sd * NOD / 2, NTOP], [sd * (lipR + 3), NTOP], [sd * lipR, LIP + 0.8], [sd * lipR, LIP], [sd * Math.sqrt(Math.max(0, Math.pow(R + fit, 2) - Math.pow(CT + 1.5 - ZC, 2))), CT + 1.5], [sd * (TD / 2 - 1.2), CT + 1.5]];
      svg += VIS.poly(np.map(function(p) { return [X(p[0]), Y(p[1])]; }), part, ' opacity="0.9"');
      for (var z = z0 + 0.5; z < CT; z += pitch) svg += '<line x1="' + X(sd * (TD / 2 - 1.3)) + '" y1="' + Y(z) + '" x2="' + X(sd * (TD / 2)) + '" y2="' + Y(z + pitch / 2) + '" stroke="#1e3a8a"/>';
    });
    // ball + stem going up through the nut
    svg += '<circle cx="' + X(0) + '" cy="' + Y(ZC) + '" r="' + R * sc + '" fill="' + metal + '"/>';
    svg += '<rect x="' + X(-SR) + '" y="' + Y(ZC + R + stem) + '" width="' + 2 * SR * sc + '" height="' + (stem + 1) * sc + '" fill="' + metal + '"/>';
    var se = se0;
    // split line: across the middle, or lengthwise through the stem
    if (lw) svg += '<line x1="' + X(0) + '" y1="' + Y(ZC - R - 2) + '" x2="' + X(0) + '" y2="' + Y(ZC + R + stem + 9) + '" stroke="#ef4444" stroke-dasharray="4,3"/>';
    else svg += '<line x1="' + X(-R - 2) + '" y1="' + Y(ZC) + '" x2="' + X(R + 2) + '" y2="' + Y(ZC) + '" stroke="#ef4444" stroke-dasharray="4,3"/>';
    if (cap) svg += '<rect x="' + X(-5.55) + '" y="' + Y(ZC + 2.1) + '" width="' + 11.1 * sc + '" height="' + 4.2 * sc + '" fill="#64748b"/><rect x="' + X(-3.17) + '" y="' + Y(ZC + R + stem + 5) + '" width="' + 6.35 * sc + '" height="' + (R + stem + 5 - 2.1) * sc + '" fill="#64748b"/>';
    if (!cap) svg += '<rect x="' + X(se === "male_1420" || se === "captive_1420" ? -3.2 : -7) + '" y="' + Y(ZC + R + stem + 8) + '" width="' + (se === "male_1420" || se === "captive_1420" ? 6.35 : 14) * sc + '" height="' + 8 * sc + '" fill="' + (se === "male_1420" || se === "captive_1420" ? "#94a3b8" : metal) + '"/>';
    // tilt fan
    var L = R + stem + 6;
    [-1, 1].forEach(function(sd) { var a = sd * tilt * Math.PI / 180; svg += '<line x1="' + X(0) + '" y1="' + Y(ZC) + '" x2="' + X(L * Math.sin(a)) + '" y2="' + Y(ZC + L * Math.cos(a)) + '" stroke="#fcd34d" stroke-dasharray="3,3"/>'; });
    svg += VIS.text(X(0) + 4, Y(ZC + L) - 4, "±" + tilt + "°", "#fcd34d", "start", 11);
    svg += VIS.text(X(NOD / 2) + 6, Y((z0 + NTOP) / 2), "clamp nut", "#bfdbfe", "start", 10) + VIS.text(X(TD / 2) + 6, Y((BT + z0) / 2 + 1), "socket", "#bfdbfe", "start", 10) + VIS.text(X(R) + 6, Y(ZC + R + stem / 2), cap ? 'steel 1/4"-20 bolt' : (se === "male_1420" || se === "captive_1420") ? '1/4"-20 to camera' : "stud", "#e2e8f0", "start", 10) + VIS.text(X(-R) - 6, Y(ZC) + 3, lw ? "split lengthwise" : "split", "#fca5a5", "end", 9);
    svg += VIS.text(300, 30, "Ø" + bd + " ball", "#e2e8f0", "middle", 11) + VIS.text(300, 46, TD.toFixed(1) + " mm × " + pitch + " thread", "#93c5fd", "middle", 10);
    info = "Assembled cross-section (red: where the ball is split for printing). " + (lw ? "Both halves print lying on the cut face (layers run along the stem); pin them with filament and glue. " : cap ? "Both hemispheres print flat side down; the steel bolt's head sits across the split and keys them together. " : "Both hemispheres print flat side down, keyed by a printed hex. ") +
           "Slide the clamp nut over the stem, drop the ball in the socket, screw the nut down: snug, then a quarter turn more locks it.";
    if (se0 === "male_1420" && !lw) warn.push('A printed 1/4"-20 screw standing up is the weak point. Use the steel bolt, or split the ball lengthwise.');
    if (se === "female_1420" && 14 > 2 * RO - 1) warn.push('The 1/4"-20 boss on the stud won\'t fit through the clamp nut. Use a 25 mm+ ball or the 1/4"-20 screw end.');
    if (cap && Math.abs(stem - n("stem_len", 12)) > 0.05) info += " Stem set to " + stem + " mm so a standard bolt sticks out exactly 5 mm.";
    sliders = VIS.slider("Stem length (mm)", "stem_len", 5, 50, 1, n("stem_len", 12), "#cbd5e1");
  } else if (type === "zigzag_spring" || type === "flat_spring") {
    var N = n("spring_n", 6), L2 = n("beam_len", 25), t = n("beam_t", 1.2), g = n("beam_gap", 2), w = n("spring_w", 10);
    var nb = type === "zigzag_spring" ? N : 2 * N, k = E * w * Math.pow(t, 3) / (4 * Math.pow(L2, 3)) / nb;
    var travel = (type === "zigzag_spring" ? N + 1 : 2 * N) * g * 0.8, strain = 1.5 * t * g / (L2 * L2);
    if (type === "zigzag_spring") {
      var pad = Math.max(2.4, t * 2), Ht = 2 * pad + N * t + (N + 1) * g, sc2 = Math.min(200 / L2, (SH - 30) / Ht), x0 = 40, by2 = SH - 12;
      var X2 = function(x) { return x0 + x * sc2; }, Y2 = function(z) { return by2 - z * sc2; }, P = t * 1.6;
      svg += '<rect x="' + X2(0) + '" y="' + Y2(pad) + '" width="' + L2 * sc2 + '" height="' + pad * sc2 + '" fill="' + part + '"/><rect x="' + X2(0) + '" y="' + Y2(Ht) + '" width="' + L2 * sc2 + '" height="' + pad * sc2 + '" fill="' + part + '"/>';
      for (var i = 0; i <= N; i++) {
        var z2 = pad + i * (t + g), px = i % 2 === 0 ? L2 - P : 0;
        svg += '<rect x="' + X2(px) + '" y="' + Y2(z2 + g) + '" width="' + P * sc2 + '" height="' + g * sc2 + '" fill="' + part2 + '"/>';
        if (i < N) svg += '<rect x="' + X2(0) + '" y="' + Y2(z2 + g + t) + '" width="' + L2 * sc2 + '" height="' + t * sc2 + '" fill="' + part + '"/>';
      }
      svg += VIS.dimV(X2(L2) + 10, Y2(0), Y2(Ht), Ht.toFixed(1) + " mm", "#93c5fd");
      info = "Top view as printed: it lies on its side, so every layer is this same zigzag (no overhangs). In use, squeeze the two end pads together: each beam bends like a diving board.";
    } else {
      var tab = 8, B = 2 * N, FL = 2 * tab + g + B * (t + g), sc3 = Math.min((SW - 40) / FL, (SH - 40) / L2), x3 = 20, y3 = SH / 2 + L2 * sc3 / 2;
      var X3 = function(x) { return x3 + x * sc3; }, Y3 = function(y) { return y3 - y * sc3; }, fx = function(i) { return tab + g + i * (t + g); };
      svg += '<rect x="' + X3(0) + '" y="' + Y3(L2) + '" width="' + tab * sc3 + '" height="' + L2 * sc3 + '" fill="' + part + '"/><rect x="' + X3(FL - tab) + '" y="' + Y3(L2) + '" width="' + tab * sc3 + '" height="' + L2 * sc3 + '" fill="' + part + '"/>';
      for (var j = 0; j < B; j++) {
        svg += '<rect x="' + X3(fx(j)) + '" y="' + Y3(L2) + '" width="' + t * sc3 + '" height="' + L2 * sc3 + '" fill="' + part + '"/>';
        if (j < B - 1) svg += '<rect x="' + X3(fx(j)) + '" y="' + Y3(j % 2 === 0 ? L2 : t) + '" width="' + (fx(j + 1) + t - fx(j)) * sc3 + '" height="' + t * sc3 + '" fill="' + part + '"/>';
      }
      svg += '<rect x="' + X3(tab) + '" y="' + Y3(t) + '" width="' + (fx(0) + t - tab) * sc3 + '" height="' + t * sc3 + '" fill="' + part + '"/><rect x="' + X3(fx(B - 1)) + '" y="' + Y3((B - 1) % 2 === 0 ? L2 : t) + '" width="' + (FL - tab - fx(B - 1)) * sc3 + '" height="' + t * sc3 + '" fill="' + part + '"/>';
      svg += VIS.dimH(X3(0), X3(FL), 14, FL.toFixed(1) + " mm", "#fcd34d");
      info = "Top view as printed (flat). Pull or push the end tabs; the beams flex sideways.";
    }
    info = '<span style="color:#86efac; font-weight:bold;">≈ ' + k.toFixed(2) + ' N/mm</span> · travel ≈ ' + travel.toFixed(1) + ' mm · ≈ ' + (k * travel).toFixed(1) + ' N at full travel. ' + info +
           " Estimates for " + MATN + " at 100% infill; real springs vary with print settings.";
    if (strain > SMAX) warn.push("At full travel the beams bend to " + (strain * 100).toFixed(1) + "% strain, more than " + MATN + " takes (" + SMAX * 100 + "%). Use thinner or longer beams or smaller gaps.");
    sliders = VIS.slider("Beams / turns", "spring_n", 2, 16, 1, N, "#cbd5e1") + VIS.slider("Beam thickness (mm)", "beam_t", 0.6, 3, 0.1, t, "#86efac") + VIS.slider("Beam length (mm)", "beam_len", 10, 60, 1, L2, "#fcd34d") + VIS.slider("Gap (mm)", "beam_gap", 0.6, 6, 0.1, g, "#93c5fd");
  } else if (type === "living_hinge") {
    var PL = n("panel_len", 40), T = n("panel_t", 2), ft = Math.min(n("film_t", 0.4), T - 0.4), fl = n("film_len", 2);
    var tot = 2 * PL + fl, sc4 = Math.min((SW - 40) / tot, 30 / T), y4 = SH / 2 + 10, x4 = 20;
    var X4 = function(x) { return x4 + x * sc4; };
    svg += '<rect x="' + X4(0) + '" y="' + (y4 - T * sc4) + '" width="' + PL * sc4 + '" height="' + T * sc4 + '" fill="' + part + '"/><rect x="' + X4(PL + fl) + '" y="' + (y4 - T * sc4) + '" width="' + PL * sc4 + '" height="' + T * sc4 + '" fill="' + part + '"/>';
    svg += '<rect x="' + X4(PL) + '" y="' + (y4 - ft * sc4) + '" width="' + fl * sc4 + '" height="' + ft * sc4 + '" fill="#f59e0b"/>' + VIS.bed(X4(-3), X4(tot + 3), y4);
    svg += VIS.text(X4(PL + fl / 2), y4 - T * sc4 - 12, ft + " mm film", "#fcd34d", "middle", 11);
    info = "Side view as printed: the film lies on the bed. Print at 100% infill with lines running across the hinge.";
    if (mat === "pla" || mat === "abs") warn.push("Thin-film hinges in " + MATN + " break after a few bends. Use PETG, nylon or polypropylene, or the lattice flex panel.");
    sliders = VIS.slider("Film thickness (mm)", "film_t", 0.2, 1, 0.05, ft, "#fcd34d") + VIS.slider("Panel length (mm)", "panel_len", 10, 100, 1, PL, "#93c5fd");
  } else if (type === "lattice_hinge") {
    var PL5 = n("panel_len", 40), PW = n("panel_w", 40), FLX = n("flex_len", 30), sl = n("lattice_slot", 0.8), pitch5 = 2 * sl, slotL = Math.min(14, PW * 0.35), br = 2;
    var tot5 = 2 * PL5 + FLX, sc5 = Math.min((SW - 40) / tot5, (SH - 40) / PW), x5 = 20, y5 = SH / 2 + PW * sc5 / 2;
    svg += '<rect x="' + x5 + '" y="' + (y5 - PW * sc5) + '" width="' + tot5 * sc5 + '" height="' + PW * sc5 + '" fill="' + part + '"/>';
    for (var i5 = 0; i5 < Math.floor(FLX / pitch5); i5++) {
      var xx = PL5 + sl / 2 + i5 * pitch5, off = i5 % 2 === 0 ? 0 : (slotL + br) / 2;
      for (var yy = -slotL + off; yy < PW; yy += slotL + br) {
        var ya = Math.max(0, yy), yb = Math.min(PW, yy + slotL);
        if (yb > ya) svg += '<rect x="' + (x5 + xx * sc5) + '" y="' + (y5 - yb * sc5) + '" width="' + Math.max(0.6, sl * sc5) + '" height="' + (yb - ya) * sc5 + '" fill="' + VIS.bg + '"/>';
      }
    }
    svg += VIS.dimH(x5 + PL5 * sc5, x5 + (PL5 + FLX) * sc5, 14, FLX + " mm flex zone", "#fcd34d");
    info = "Top view. The staggered slots let the panel bend around the flex zone, like kerfed plywood. Works in PLA too.";
    sliders = VIS.slider("Flex zone (mm)", "flex_len", 10, 80, 1, FLX, "#fcd34d") + VIS.slider("Slot width (mm)", "lattice_slot", 0.4, 1.6, 0.1, sl, "#93c5fd");
  } else {
    var hole = n("pin_hole", 6), grip = n("pin_grip", 8), pd = hole - 0.25, hd = hole + 4, ht = Math.max(1.6, hole * 0.3), barb = Math.min(0.8, hole * 0.12), lead = Math.max(3, hole * 0.6);
    var totp = ht + grip + 0.3 + 1.2 + lead, sc6 = Math.min((SW - 60) / totp, (SH - 50) / (hd + 10)), x6 = 30, cy6 = SH / 2;
    var X6 = function(x) { return x6 + x * sc6; }, Y6 = function(y) { return cy6 - y * sc6; };
    svg += '<rect x="' + X6(ht) + '" y="' + Y6(hd / 2 + 5) + '" width="' + (grip / 2) * sc6 + '" height="' + (hd + 10) * sc6 + '" fill="#a16207" opacity="0.6"/><rect x="' + X6(ht + grip / 2) + '" y="' + Y6(hd / 2 + 5) + '" width="' + (grip / 2) * sc6 + '" height="' + (hd + 10) * sc6 + '" fill="#ca8a04" opacity="0.6"/>';
    svg += '<rect x="' + X6(ht) + '" y="' + Y6(hole / 2) + '" width="' + grip * sc6 + '" height="' + hole * sc6 + '" fill="' + VIS.bg + '"/>';
    svg += VIS.poly([[0, hd / 2], [ht, hd / 2], [ht, pd / 2], [ht + grip + 0.3, pd / 2], [ht + grip + 0.3, pd / 2 + barb], [ht + grip + 1.5, pd / 2 + barb], [totp, pd * 0.35], [totp, -pd * 0.35], [ht + grip + 1.5, -pd / 2 - barb], [ht + grip + 0.3, -pd / 2 - barb], [ht + grip + 0.3, -pd / 2], [ht, -pd / 2], [ht, -hd / 2], [0, -hd / 2]].map(function(p) { return [X6(p[0]), Y6(p[1])]; }), part);
    var sl6 = lead + 1.2 + Math.min(grip * 0.6, grip - 1);
    svg += '<rect x="' + X6(totp - sl6) + '" y="' + Y6(pd * 0.11) + '" width="' + sl6 * sc6 + '" height="' + pd * 0.22 * sc6 + '" fill="' + VIS.bg + '"/>';
    svg += VIS.dimH(X6(ht), X6(ht + grip), Y6(hd / 2 + 5) - 6, grip + " mm grip", "#fcd34d");
    info = "Snap pin through two parts with Ø" + hole + " mm holes. Push it in until the barbs click past the back face; the split tip squeezes to go through. Prints lying on its flat side.";
    sliders = VIS.slider("Hole Ø (mm)", "pin_hole", 3, 12, 0.5, hole, "#93c5fd") + VIS.slider("Grip (mm)", "pin_grip", 2, 30, 0.5, grip, "#fcd34d");
  }
  svg += '</svg>';
  var title = { ball_joint: "Ball joint — assembled cross-section", zigzag_spring: "Zigzag spring — top view as printed", flat_spring: "Flat spring — top view", living_hinge: "Living hinge — side view", lattice_hinge: "Lattice flex panel — top view", snap_pin: "Snap pivot pin — in place" }[type];
  card.innerHTML = VIS.title(title) + svg + VIS.info(info) + VIS.warn(warn) + sliders;
}

// ============================================================================
// LATCHES & SNAP-FITS
// ============================================================================
function renderLatch2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.latch_type || "snap_fit", SW = 360, SH = 180, svg = VIS.svgOpen(SW, SH), info = "", sliders = "", warn = [];
  var col = "#64748b", col2 = "#94a3b8";
  if (type === "snap_fit") {
    var T = n("arm_thickness", 1.6), L = n("arm_length", 12), YD = n("hook_depth", 1.0), W = n("arm_width", 8), rel = (vals.hook_style || "releasable") === "releasable";
    var BT = 3, ss = n("screw_size", 3), BL = Math.max(14, ss * 2 + 8.6), HH = YD / Math.tan(Math.PI / 6) + 0.5 + (rel ? YD : 0), strain = 1.5 * T * YD / (L * L) * 100;
    var sc = Math.min((SW * 0.62 - 30) / (BL + 4), (SH - 30) / (BT + L + HH + 2)), ox = 18, by = SH - 12;
    var X = function(x) { return ox + x * sc; }, Y = function(y) { return by - y * sc; };
    svg += VIS.poly([[X(0), Y(0)], [X(BL), Y(0)], [X(BL), Y(BT)], [X(T), Y(BT)], [X(T), Y(BT + L)], [X(T + YD), Y(BT + L + (rel ? YD : 0))], [X(T + YD), Y(BT + L + (rel ? YD : 0) + 0.5)], [X(T), Y(BT + L + HH)], [X(0), Y(BT + L + HH)]], col);
    svg += VIS.dimV(X(0) - 6, Y(BT), Y(BT + L), L + " mm", "#93c5fd", "left");
    svg += VIS.text(X(T + YD) + 6, Y(BT + L + (rel ? YD : 0)) + 3, YD + " mm hook" + (rel ? " (45°)" : " (square)"), "#fcd34d", "start", 9);
    // strain meter
    var mx = SW * 0.66, mw = SW * 0.3, lim = 6;
    svg += VIS.text(mx, 22, "Bending strain", "#cbd5e1", "start", 10);
    svg += '<rect x="' + mx + '" y="30" width="' + mw * 2.5 / lim + '" height="12" fill="#16a34a"/><rect x="' + (mx + mw * 2.5 / lim) + '" y="30" width="' + mw * 1 / lim + '" height="12" fill="#ca8a04"/><rect x="' + (mx + mw * 3.5 / lim) + '" y="30" width="' + mw * 2.5 / lim + '" height="12" fill="#dc2626"/>';
    var px = mx + mw * Math.min(strain, lim) / lim;
    svg += '<polygon points="' + px + ',27 ' + (px - 5) + ',20 ' + (px + 5) + ',20" fill="#f8fafc"/>' + VIS.text(px, 58, VIS.f1(strain) + "%", "#f8fafc", "middle", 11);
    svg += VIS.text(mx, 74, "green: PLA ok   yellow: PETG", "#94a3b8", "start", 9) + VIS.text(mx, 86, "red: likely to crack", "#94a3b8", "start", 9);
    info = "Hook profile as printed (on its side, so the arm bends along its layers). The catch is a " + n("catch_thickness", 2) + " mm plate with a window the hook pushes through.";
    if (strain > 3.5) warn.push(VIS.f1(strain) + "% strain will likely crack PLA or PETG. Try a " + VIS.f1(Math.sqrt(1.5 * T * YD / 0.025)) + " mm arm, a thinner arm, or a shallower hook.");
    else if (strain > 2.5) warn.push(VIS.f1(strain) + "% strain suits PETG but may crack PLA after a few uses.");
    sliders = VIS.slider("Arm length (mm)", "arm_length", 5, 30, 0.5, L, "#93c5fd") + VIS.slider("Arm thickness (mm)", "arm_thickness", 0.8, 3, 0.1, T, "#cbd5e1") + VIS.slider("Hook depth (mm)", "hook_depth", 0.3, 2, 0.1, YD, "#fcd34d");
  } else if (type === "barrel_bolt") {
    var BD = n("bolt_d", 8), tv = n("bolt_travel", 15), cl = n("slide_clearance", 0.25), KD = Math.max(5, BD * 0.75), GL = Math.max(10, BD * 1.4);
    var HL = 2 * GL + tv + KD + 2 * cl, BLn = HL + tv, BW = BD * 2.6 + 2 * (n("screw_size", 3) * 2 + 0.6);
    var sc2 = (SW - 30) / (HL + tv + GL + 8), oy = SH / 2, ox2 = 12;
    var X2 = function(x) { return ox2 + x * sc2; }, Y2 = function(y) { return oy - y * sc2; };
    svg += '<rect x="' + X2(0) + '" y="' + Y2(BW / 2) + '" width="' + HL * sc2 + '" height="' + BW * sc2 + '" fill="' + col + '" opacity="0.6"/>';
    [0, HL - GL].forEach(function(x) { svg += '<rect x="' + X2(x) + '" y="' + Y2(BD / 2 + 2.4) + '" width="' + GL * sc2 + '" height="' + (BD + 4.8) * sc2 + '" fill="' + col + '"/>'; });
    var kx = HL + tv + 4;
    svg += '<rect x="' + X2(kx) + '" y="' + Y2(BW / 2) + '" width="' + GL * sc2 + '" height="' + BW * sc2 + '" fill="' + col + '"/>' + VIS.text(X2(kx + GL / 2), Y2(-BW / 2) + 14, "keeper", "#cbd5e1", "middle", 9);
    svg += '<rect x="' + X2(tv) + '" y="' + Y2(BD / 2) + '" width="' + BLn * sc2 + '" height="' + BD * sc2 + '" fill="#cbd5e1"/>';
    svg += '<circle cx="' + X2(tv + GL + KD / 2 + cl) + '" cy="' + oy + '" r="' + KD / 2 * sc2 + '" fill="#f59e0b"/>';
    svg += VIS.dimH(X2(GL), X2(GL + tv), Y2(BW / 2) - 6, tv + " mm travel", "#93c5fd");
    info = "Top view, locked: the bolt (light) slides " + tv + " mm through the two guides into the keeper. The knob (orange) is a separate peg pressed in after the bolt is in.";
    sliders = VIS.slider("Bolt Ø (mm)", "bolt_d", 4, 14, 1, BD, "#cbd5e1") + VIS.slider("Travel (mm)", "bolt_travel", 5, 40, 1, tv, "#93c5fd");
  } else if (type === "turn_button") {
    var bl = n("button_length", 40), bw = n("button_width", 12), off = n("button_offset", 3), sc3 = (SW - 40) / (bl + 30), cx3 = SW / 2 - 8 * sc3, cy3 = SH / 2;
    svg += '<rect x="' + (cx3 - (bl / 2 + 15) * sc3) + '" y="' + (cy3 + bw * 0.2 * sc3) + '" width="' + (bl / 2 + 8) * sc3 + '" height="' + (SH - cy3 - bw * 0.2 * sc3 - 8) + '" fill="#a16207" opacity="0.5"/>' + VIS.text(cx3 - (bl / 2 + 6) * sc3, SH - 14, "frame", "#fde68a", "middle", 9);
    svg += '<rect x="' + (cx3 + 2 * sc3) + '" y="' + (cy3 - 4 * sc3) + '" width="' + (bl / 2 + 20) * sc3 + '" height="' + (SH - cy3 + 4 * sc3 - 8) + '" fill="#92400e" opacity="0.5"/>' + VIS.text(cx3 + (bl / 2 + 12) * sc3, SH - 14, "door", "#fde68a", "middle", 9);
    svg += '<g transform="rotate(-25 ' + cx3 + ' ' + cy3 + ')"><rect x="' + (cx3 - (bl / 2 - bw / 2) * sc3 - bw / 2 * sc3) + '" y="' + (cy3 - bw / 2 * sc3) + '" width="' + bl * sc3 + '" height="' + bw * sc3 + '" rx="' + bw / 2 * sc3 + '" fill="' + col2 + '"/></g>';
    svg += '<circle cx="' + cx3 + '" cy="' + cy3 + '" r="' + 2 * sc3 + '" fill="' + VIS.bg + '"/>';
    info = "Top view: the button pivots on one screw in the frame and turns over the door edge." + (off > 0 ? " It's raised " + off + " mm so it clears a door that sits proud of the frame." : "");
    sliders = VIS.slider("Length (mm)", "button_length", 20, 80, 1, bl, "#cbd5e1") + VIS.slider("Raise (mm)", "button_offset", 0, 15, 0.5, off, "#93c5fd");
  } else if (type === "magnet_holder") {
    var md = n("magnet_d", 10) + n("magnet_fit", 0.1), cnt = Math.round(n("magnet_count", 1)), pitch = md + 3, csd = n("screw_size", 3) * 2 + 0.6, w = md + 6, l = cnt * pitch + 2 * (csd + 3);
    var sc4 = Math.min((SW - 40) / l, (SH - 40) / w), cx4 = SW / 2, cy4 = SH / 2;
    svg += '<rect x="' + (cx4 - l / 2 * sc4) + '" y="' + (cy4 - w / 2 * sc4) + '" width="' + l * sc4 + '" height="' + w * sc4 + '" rx="' + 2 * sc4 + '" fill="' + col + '"/>';
    for (var k = 0; k < cnt; k++) {
      var mx2 = cx4 + (-(cnt - 1) * pitch / 2 + k * pitch) * sc4;
      svg += '<circle cx="' + mx2 + '" cy="' + cy4 + '" r="' + md / 2 * sc4 + '" fill="' + VIS.bg + '"/>';
      for (var a = 0; a < 3; a++) { var an = a * 2 * Math.PI / 3; svg += '<circle cx="' + (mx2 + (md / 2 - 0.1) * sc4 * Math.cos(an)) + '" cy="' + (cy4 + (md / 2 - 0.1) * sc4 * Math.sin(an)) + '" r="' + 0.45 * sc4 + '" fill="#f59e0b"/>'; }
    }
    [-1, 1].forEach(function(sd) { svg += '<circle cx="' + (cx4 + sd * (cnt * pitch / 2 + csd / 2 + 1) * sc4) + '" cy="' + cy4 + '" r="' + csd / 2 * sc4 + '" fill="' + VIS.bg + '" stroke="#475569"/>'; });
    info = "Top view: " + cnt + " pocket" + (cnt > 1 ? "s" : "") + " for " + n("magnet_d", 10) + " × " + n("magnet_t", 3) + " mm magnets; the orange crush ribs squeeze each one for a press fit." + (String(vals.magnet_pair) !== "false" ? " A matching pair is printed (door + frame): check the magnets attract before pressing them in." : "");
    sliders = VIS.slider("Magnet Ø (mm)", "magnet_d", 3, 25, 0.5, n("magnet_d", 10), "#cbd5e1") + VIS.slider("Magnets", "magnet_count", 1, 4, 1, cnt, "#cbd5e1");
  } else {
    var sc5 = (SW - 60) / 32, ox5 = 20, by5 = SH - 30;
    var X5 = function(x) { return ox5 + x * sc5; }, Y5 = function(y) { return by5 - y * sc5; };
    svg += VIS.poly([[X5(0), Y5(0)], [X5(28), Y5(0)], [X5(28), Y5(3)], [X5(4), Y5(3)], [X5(4), Y5(7.4)], [X5(26), Y5(7.4)], [X5(26), Y5(9)], [X5(0), Y5(9)]], col);
    svg += '<circle cx="' + X5(24) + '" cy="' + Y5(9) + '" r="' + 1.6 * sc5 + '" fill="' + col + '"/>';
    svg += '<rect x="' + X5(18) + '" y="' + Y5(13.5) + '" width="' + 12 * sc5 + '" height="' + 2.5 * sc5 + '" fill="' + col2 + '"/><circle cx="' + X5(21.4) + '" cy="' + Y5(11.6) + '" r="' + 1.4 * sc5 + '" fill="' + col2 + '"/>';
    svg += VIS.text(X5(32), Y5(12), "strike (frame)", "#cbd5e1", "start", 9) + VIS.text(X5(29), Y5(2), "catch (door)", "#cbd5e1", "start", 9);
    info = "Side view: the springy arm's bump rides over the strike's ridge and settles behind it, holding the door shut until pulled.";
  }
  svg += '</svg>';
  var titles = { snap_fit: "Snap-Fit Hook — side profile", barrel_bolt: "Barrel Bolt — top view", turn_button: "Turn Button — top view", magnet_holder: "Magnet Holder — top view", bump_catch: "Friction Bump Catch — side view" };
  card.innerHTML = VIS.title(titles[type] || "Latch") + svg + VIS.info(info) + VIS.warn(warn) + sliders;
}

// ============================================================================
// FAN GRILL: front view (plate, screw holes, louver openings) — mirrors the auto louver sizing
// ============================================================================
function renderFanGrill2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var stdSp = { 40: 32, 50: 40, 60: 50, 70: 60, 80: 71.5, 92: 82.5, 120: 105, 140: 124.5 };
  var size = n("custom_size", 0) > 0 ? n("custom_size", 0) : n("fan_size", 120);
  var sp = n("custom_hole_spacing", 0) > 0 ? n("custom_hole_spacing", 0) : (stdSp[size] || size * 0.875);
  var holes = String(vals.screw_holes) !== "false", hd = n("screw_hole_d", 0) > 0 ? n("screw_hole_d", 0) : (size <= 70 ? 3.4 : 4.4);
  var edge = (size - sp) / 2, cr = Math.min(n("corner_radius", 4), edge);
  var fo = Math.max(n("fillet_size", 2), 0.5), gapL = n("louver_gap", 5);
  var margin = Math.max(n("vent_margin", 0) > 0 ? n("vent_margin", 0) : (holes ? edge + hd / 2 + 3 : 4), 2), vent = size - 2 * margin;
  var depthOf = function(r) { return Math.sqrt(Math.pow(r + fo, 2) - fo * fo); }, rOf = function(d) { return Math.sqrt(d * d + fo * fo) - fo; };
  var fitR = function(k) { var d = Math.min((vent - (k - 1) * gapL) / k, vent / 2); return d <= 0 ? -1 : rOf(d); };
  var want = Math.round(n("louver_count", 4)), k = want;
  while (k > 1 && fitR(k) < 4) k--;
  var auto = String(vals.auto_size) !== "false", R = auto ? Math.min(fitR(k), n("max_hood_r", 30)) : Math.min(n("hood_r", 15), fitR(k));
  var D = depthOf(R), total = k * D + (k - 1) * gapL, rot = n("louver_rotation", 0), ll = n("louver_length", 0);
  var SW = 220, sc = (SW - 24) / size, c = SW / 2;
  var svg = VIS.svgOpen(SW, SW, "60%");
  svg += '<rect x="' + (c - size / 2 * sc) + '" y="' + (c - size / 2 * sc) + '" width="' + size * sc + '" height="' + size * sc + '" rx="' + cr * sc + '" fill="' + VIS.body + '"/>';
  svg += '<clipPath id="fgclip"><rect x="' + (c - vent / 2 * sc) + '" y="' + (c - vent / 2 * sc) + '" width="' + vent * sc + '" height="' + vent * sc + '"/></clipPath>';
  svg += '<rect x="' + (c - vent / 2 * sc) + '" y="' + (c - vent / 2 * sc) + '" width="' + vent * sc + '" height="' + vent * sc + '" fill="none" stroke="#475569" stroke-dasharray="3,3"/>';
  svg += '<g clip-path="url(#fgclip)"><g transform="rotate(' + rot + ' ' + c + ' ' + c + ')">';
  for (var i = 0; i < k; i++) {
    var y0 = -total / 2 + i * (D + gapL), len = ll > 0 ? ll : size * 1.5;
    svg += '<rect x="' + (c - len / 2 * sc) + '" y="' + (c + y0 * sc) + '" width="' + len * sc + '" height="' + D * sc + '" fill="' + VIS.bg + '"/>';
    svg += '<line x1="' + (c - len / 2 * sc) + '" y1="' + (c + (y0 + (String(vals.hood_direction) === "1" ? D : 0)) * sc) + '" x2="' + (c + len / 2 * sc) + '" y2="' + (c + (y0 + (String(vals.hood_direction) === "1" ? D : 0)) * sc) + '" stroke="#38bdf8" stroke-width="2"/>';
  }
  svg += '</g></g>';
  if (holes) [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function(q) { svg += '<circle cx="' + (c + q[0] * sp / 2 * sc) + '" cy="' + (c + q[1] * sp / 2 * sc) + '" r="' + hd / 2 * sc + '" fill="' + VIS.bg + '"/>'; });
  svg += '</svg>';
  var html = VIS.title("Fan Grill — front view (to scale)") + '<div style="display:flex; gap:8px; align-items:center;">' + svg +
    '<div style="flex:1; font-size:0.72rem; color:#cbd5e1;">' + size + ' mm plate' + (holes ? ', holes ' + sp + ' mm apart (Ø' + hd + ')' : '') + '.<br>' +
    '<strong>' + k + ' louver' + (k > 1 ? 's' : '') + '</strong>, each opening ' + VIS.f1(D) + ' mm wide with a ' + VIS.f1(R) + ' mm hood (blue edge = hood side), ' + gapL + ' mm solid strip between.<br>Dashed square = vent area.</div></div>';
  if (k < want) html += VIS.warn(["Only " + k + " of " + want + " louvers fit at a usable hood size; use a smaller gap between louvers or a bigger fan size."]);
  html += VIS.slider("Louvers", "louver_count", 1, 12, 1, want, "#38bdf8") + VIS.slider("Gap between (mm)", "louver_gap", 1, 12, 0.5, gapL, "#cbd5e1") +
          VIS.slider("Rotation (°)", "louver_rotation", 0, 180, 15, rot, "#cbd5e1") + VIS.slider("Corner radius (mm)", "corner_radius", 0, 12, 0.5, n("corner_radius", 4), "#cbd5e1");
  card.innerHTML = html;
}

// ============================================================================
// DESK GROMMET: cross-section installed in the desk + top view of the cap
// ============================================================================
function renderGrommet2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var hole = n("hole_d", 60), desk = n("desk_t", 25), cl = n("clearance", 0.5), wall = n("wall_t", 2.4), fw = n("flange_w", 8), ft = n("flange_t", 3), ct = n("cap_disc_t", 3);
  var OD = hole - cl, ID = OD - 2 * wall, tube = desk + 3, flOD = hole + 2 * fw, cc = n("cap_clearance", 0.3), pe = Math.min(1.6, wall - 0.8), disc = ID + 2 * pe - 2 * cc;
  var ret = vals.retainer_style === "press", rt = n("retainer_t", 3);
  var SW = 250, SH = 170, sc = Math.min((SW - 20) / (flOD + 16), (SH - 40) / (tube + ft + (ret ? rt + 3 : 0) + 6)), cx = SW / 2, top = 26;
  var X = function(x) { return cx + x * sc; }, Y = function(z) { return top + z * sc; };    // z downward from the flange top
  var svg = VIS.svgOpen(SW, SH, "60%");
  // desk (cut through), hole
  svg += '<rect x="4" y="' + Y(ft) + '" width="' + (X(-hole / 2) - 4) + '" height="' + desk * sc + '" fill="#92400e"/><rect x="' + X(hole / 2) + '" y="' + Y(ft) + '" width="' + (SW - 4 - X(hole / 2)) + '" height="' + desk * sc + '" fill="#92400e"/>';
  // ring: flange + tube walls
  [-1, 1].forEach(function(sd) {
    svg += '<rect x="' + Math.min(X(sd * ID / 2), X(sd * flOD / 2)) + '" y="' + Y(0) + '" width="' + Math.abs(flOD - ID) / 2 * sc + '" height="' + ft * sc + '" fill="' + VIS.body + '"/>';
    svg += '<rect x="' + Math.min(X(sd * ID / 2), X(sd * OD / 2)) + '" y="' + Y(0) + '" width="' + wall * sc + '" height="' + (tube + ft) * sc + '" fill="' + VIS.body + '"/>';
  });
  // cap
  svg += '<rect x="' + X(-disc / 2) + '" y="' + Y(0) + '" width="' + disc * sc + '" height="' + ct * sc + '" fill="#cbd5e1"/>';
  if (ret) svg += '<rect x="' + X(-flOD / 2) + '" y="' + Y(ft + desk) + '" width="' + (flOD - OD) / 2 * sc + '" height="' + rt * sc + '" fill="#475569"/><rect x="' + X(OD / 2) + '" y="' + Y(ft + desk) + '" width="' + (flOD - OD) / 2 * sc + '" height="' + rt * sc + '" fill="#475569"/>';
  svg += VIS.dimH(X(-hole / 2), X(hole / 2), Y(ft + desk) + (ret ? rt * sc + 14 : 14), "Ø" + hole + " desk hole", "#fcd34d");
  svg += VIS.dimH(X(-flOD / 2), X(flOD / 2), 14, "Ø" + VIS.f1(flOD) + " flange", "#93c5fd");
  svg += VIS.text(8, Y(ft + desk / 2) + 3, desk + " mm desk", "#fde68a", "start", 9) + '</svg>';
  // cap top view
  var TW = 140, ts = (TW - 20) / flOD, tc = TW / 2, cs = vals.cap_style || "hole";
  var tv = VIS.svgOpen(TW, SH, "38%");
  tv += '<circle cx="' + tc + '" cy="' + SH / 2 + '" r="' + flOD / 2 * ts + '" fill="' + VIS.body + '"/><circle cx="' + tc + '" cy="' + SH / 2 + '" r="' + disc / 2 * ts + '" fill="#cbd5e1"/>';
  var cut = Math.min(n("cable_d", 22), disc - 3);
  if (cs === "hole") tv += '<circle cx="' + tc + '" cy="' + SH / 2 + '" r="' + cut / 2 * ts + '" fill="' + VIS.bg + '"/>';
  else if (cs === "slot") { var sw2 = Math.min(n("slot_w", 20), disc - 3); tv += '<circle cx="' + tc + '" cy="' + SH / 2 + '" r="' + sw2 / 2 * ts + '" fill="' + VIS.bg + '"/><rect x="' + tc + '" y="' + (SH / 2 - sw2 / 2 * ts) + '" width="' + (disc / 2 + 1) * ts + '" height="' + sw2 * ts + '" fill="' + VIS.bg + '"/>'; }
  else if (cs === "comb") { var cn = Math.round(n("comb_count", 8)), cw = n("comb_slot_w", 4); tv += '<circle cx="' + tc + '" cy="' + SH / 2 + '" r="' + 5 * ts + '" fill="' + VIS.bg + '"/>'; for (var i = 0; i < cn; i++) tv += '<rect x="' + tc + '" y="' + (SH / 2 - cw / 2 * ts) + '" width="' + (disc / 2 - 2.5) * ts + '" height="' + cw * ts + '" fill="' + VIS.bg + '" transform="rotate(' + (i * 360 / cn) + ' ' + tc + ' ' + SH / 2 + ')"/>'; }
  tv += VIS.text(tc, 14, "cap, top view", "#94a3b8", "middle", 9) + '</svg>';
  var html = VIS.title("Desk Grommet — cross-section in the desk + cap") + '<div style="display:flex; gap:6px;">' + svg + tv + '</div>' +
    VIS.info('Ring Ø' + VIS.f1(OD) + ' drops into the Ø' + hole + ' hole (' + cl + ' mm play) and sticks out ' + 3 + ' mm below a ' + desk + ' mm desk' + (ret ? ', where the press-on retainer locks it' : '') + '. The cap (light) sits flush in the flange.');
  html += VIS.slider("Desk hole Ø (mm)", "hole_d", 25, 120, 1, hole, "#fcd34d") + VIS.slider("Desk thickness (mm)", "desk_t", 10, 50, 1, desk, "#fde68a") + VIS.slider("Flange width (mm)", "flange_w", 3, 15, 1, fw, "#93c5fd");
  card.innerHTML = html;
}

// ============================================================================
// CABLE DUCT: end cross-section (tray + lid) + side view of the fingers
// ============================================================================
function renderDuct2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var Wi = n("inner_width", 30), Hi = n("inner_height", 30), wt = n("wall_thickness", 2), ft = n("floor_thickness", 3), lt = n("lid_thickness", 2);
  var fw = n("finger_width", 8), gw = n("gap_width", 6), rail = n("base_rail_height", 6), Ld = n("duct_length", 200);
  var Wo = Wi + 2 * wt, Ho = ft + Hi + lt;
  var SH = 160, sc = (SH - 40) / Ho, EW = Math.max(110, Wo * sc + 40), ex = EW / 2, by = SH - 18;
  var X = function(x) { return ex + x * sc; }, Y = function(z) { return by - z * sc; };
  var end = VIS.svgOpen(EW, SH, "34%");
  end += VIS.poly([[X(-Wo / 2), Y(0)], [X(Wo / 2), Y(0)], [X(Wo / 2), Y(ft + Hi)], [X(Wi / 2), Y(ft + Hi)], [X(Wi / 2), Y(ft)], [X(-Wi / 2), Y(ft)], [X(-Wi / 2), Y(ft + Hi)], [X(-Wo / 2), Y(ft + Hi)]], VIS.body);
  end += '<rect x="' + X(-Wo / 2) + '" y="' + Y(ft + Hi + lt) + '" width="' + Wo * sc + '" height="' + lt * sc + '" fill="' + VIS.body2 + '"/>';
  end += VIS.dimH(X(-Wi / 2), X(Wi / 2), Y(ft + Hi / 2), Wi + " in", "#fcd34d") + VIS.bed(X(-Wo / 2) - 4, X(Wo / 2) + 4, by) + VIS.text(ex, 12, "end view", "#94a3b8", "middle", 9) + '</svg>';
  var SW = 260, show = Math.min(Ld, 80), ss = (SW - 20) / show, sy = SH - 18, sscale = Math.min(ss, (SH - 40) / Ho);
  var side = VIS.svgOpen(SW, SH, "64%");
  side += '<rect x="10" y="' + (sy - (ft + rail) * sscale) + '" width="' + show * ss + '" height="' + (ft + rail) * sscale + '" fill="' + VIS.body + '"/>';
  for (var x = 0; x < show; x += fw + gw) side += '<rect x="' + (10 + x * ss) + '" y="' + (sy - (ft + Hi) * sscale) + '" width="' + Math.min(fw, show - x) * ss + '" height="' + (Hi - rail) * sscale + '" fill="' + VIS.body + '"/>';
  side += '<rect x="10" y="' + (sy - (ft + Hi + lt) * sscale) + '" width="' + show * ss + '" height="' + lt * sscale + '" fill="' + VIS.body2 + '"/>';
  side += VIS.dimH(10 + fw * ss, 10 + (fw + gw) * ss, sy - (ft + Hi) * sscale + 22, gw + " slot", "#38bdf8") + VIS.bed(6, SW - 6, sy);
  side += VIS.text(SW / 2, 12, "side view (first " + show + " of " + Ld + " mm)", "#94a3b8", "middle", 9) + '</svg>';
  var slots = Math.floor((Ld + gw) / (fw + gw));
  var html = VIS.title("Cable Duct — end view + side view (to scale)") + '<div style="display:flex; gap:6px;">' + end + side + '</div>' +
    VIS.info(Wi + ' × ' + Hi + ' mm inside, ' + VIS.f1(Wo) + ' × ' + VIS.f1(Ho) + ' mm outside with the lid (light). About ' + slots + ' cable slots per side, ' + gw + ' mm wide, above a ' + rail + ' mm solid rail.');
  html += VIS.slider("Inner width (mm)", "inner_width", 15, 100, 1, Wi, "#fcd34d") + VIS.slider("Inner height (mm)", "inner_height", 15, 80, 1, Hi, "#cbd5e1") +
          VIS.slider("Finger width (mm)", "finger_width", 3, 15, 1, fw, "#cbd5e1") + VIS.slider("Slot width (mm)", "gap_width", 2, 15, 1, gw, "#38bdf8") + VIS.slider("Length (mm)", "duct_length", 50, 300, 5, Ld, "#cbd5e1");
  card.innerHTML = html;
}

// ============================================================================
// PLANT POT GRID: top view (rims, center hole, pattern, split lines, spokes)
// ============================================================================
function renderPotGrid2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var Do = n("outer_d", 150), fc = n("fit_clear", 0.5), Dc = n("center_d", 30), rw = n("rim_w", 3), irw = n("inner_rim_w", 3), parts = Math.round(n("parts", 2));
  var cell = n("cell_size", 10), gw = n("grid_wall", 1.6), pat = vals.pattern || "honeycomb", ang = n("pattern_angle", 0), spokes = Math.round(n("spokes_count", 0)), ratio = n("hole_ratio", 70) / 100;
  var R = Do / 2 - fc, SW = 220, sc = (SW - 20) / (2 * R), c = SW / 2;
  var svg = VIS.svgOpen(SW, SW, "60%");
  svg += '<clipPath id="pgclip"><circle cx="' + c + '" cy="' + c + '" r="' + (R - rw) * sc + '"/></clipPath>';
  svg += '<circle cx="' + c + '" cy="' + c + '" r="' + R * sc + '" fill="' + VIS.body + '"/>';
  svg += '<g clip-path="url(#pgclip)"><g transform="rotate(' + ang + ' ' + c + ' ' + c + ')">';
  var step = cell + gw, span = R + step;
  if (pat === "slots" || pat === "slits") {
    for (var y = -span; y <= span; y += step) svg += '<rect x="' + (c - span * sc) + '" y="' + (c + y * sc) + '" width="' + 2 * span * sc + '" height="' + (pat === "slits" ? Math.max(1, cell * 0.25) : cell * 0.7) * sc + '" fill="' + VIS.bg + '"/>';
  } else {
    var hx = step, hy = step * Math.sqrt(3) / 2;
    for (var j = -Math.ceil(span / hy); j <= Math.ceil(span / hy); j++) for (var i = -Math.ceil(span / hx); i <= Math.ceil(span / hx); i++) {
      var px = i * hx + (j % 2 ? hx / 2 : 0), py = j * hy, r = (pat === "honeycomb" || pat === "gyroid" ? cell / 2 : cell / 2 * ratio);
      if (pat === "round") svg += '<circle cx="' + (c + px * sc) + '" cy="' + (c + py * sc) + '" r="' + r * sc + '" fill="' + VIS.bg + '"/>';
      else { var pts = []; for (var a = 0; a < 6; a++) pts.push([c + (px + r * Math.cos(a * Math.PI / 3 + Math.PI / 6)) * sc, c + (py + r * Math.sin(a * Math.PI / 3 + Math.PI / 6)) * sc]); svg += VIS.poly(pts, VIS.bg); }
    }
  }
  svg += '</g></g>';
  for (var sp2 = 0; sp2 < spokes; sp2++) svg += '<rect x="' + c + '" y="' + (c - 1.5 * sc) + '" width="' + R * sc + '" height="' + 3 * sc + '" fill="' + VIS.body + '" transform="rotate(' + (sp2 * 360 / spokes) + ' ' + c + ' ' + c + ')"/>';
  if (Dc > 0) svg += '<circle cx="' + c + '" cy="' + c + '" r="' + (Dc / 2 + irw) * sc + '" fill="' + VIS.body + '"/><circle cx="' + c + '" cy="' + c + '" r="' + Dc / 2 * sc + '" fill="' + VIS.bg + '"/>';
  if (parts > 1) for (var pp = 0; pp < parts; pp++) { var a2 = pp * 2 * Math.PI / parts - Math.PI / 2; svg += '<line x1="' + (c + Dc / 2 * sc * Math.cos(a2)) + '" y1="' + (c + Dc / 2 * sc * Math.sin(a2)) + '" x2="' + (c + R * sc * Math.cos(a2)) + '" y2="' + (c + R * sc * Math.sin(a2)) + '" stroke="#f472b6" stroke-width="1.5" stroke-dasharray="4,2"/>'; }
  svg += '</svg>';
  var html = VIS.title("Plant Pot Grid — top view (to scale)") + '<div style="display:flex; gap:8px; align-items:center;">' + svg +
    '<div style="flex:1; font-size:0.72rem; color:#cbd5e1;">Ø' + VIS.f1(2 * R) + ' grid for a Ø' + Do + ' pot (' + fc + ' mm play).<br>' + (Dc > 0 ? 'Ø' + Dc + ' center hole for the stem.<br>' : 'Solid center.<br>') +
    (parts > 1 ? 'Splits into <strong>' + parts + ' parts</strong> along the pink lines, so it fits around an existing plant.' : 'One piece.') + '</div></div>';
  html += VIS.slider("Pot Ø (mm)", "outer_d", 60, 260, 5, Do, "#cbd5e1") + VIS.slider("Center hole Ø (mm)", "center_d", 0, 100, 5, Dc, "#cbd5e1") + VIS.slider("Cell size (mm)", "cell_size", 4, 30, 1, cell, "#cbd5e1") + VIS.slider("Parts", "parts", 1, 4, 1, parts, "#f472b6");
  card.innerHTML = html;
}

// ============================================================================
// SHELF PIN: side view with the shank in the cabinet hole
// ============================================================================
function renderShelfPin2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var hd = n("hole_d", 5.5), sl = n("shank_length", 10), inter = n("interference", 0.35), ld = n("ledge_depth", 11);
  var T = 2, PH = 20, SY = 10, TOP = SY + 5.3, BOT = TOP - 2, GT = Math.min(ld - 2, 9), TIP = T + ld;
  var SW = 300, SH = 170, sc = Math.min((SW - 40) / (sl + TIP + 8), (SH - 30) / (PH + 4)), ox = 14 + (sl + 4) * sc, by = SH - 12;
  var X = function(x) { return ox + x * sc; }, Y = function(y) { return by - y * sc; };
  var svg = VIS.svgOpen(SW, SH);
  svg += '<rect x="4" y="6" width="' + (X(0) - 4) + '" height="' + (SH - 12) + '" fill="#92400e"/>';
  svg += '<rect x="' + X(-sl - 2) + '" y="' + Y(SY + hd / 2) + '" width="' + (sl + 2) * sc + '" height="' + hd * sc + '" fill="' + VIS.bg + '"/>';
  svg += '<rect x="' + X(-sl) + '" y="' + Y(SY + (hd - 0.3) / 2) + '" width="' + sl * sc + '" height="' + (hd - 0.3) * sc + '" fill="' + VIS.body + '"/>';
  svg += '<rect x="' + X(-sl + 0.5) + '" y="' + Y(SY + (hd + inter) / 2) + '" width="' + (sl - 3.5) * sc + '" height="' + (inter / 2 + 0.15) * sc + '" fill="#f59e0b"/><rect x="' + X(-sl + 0.5) + '" y="' + Y(SY - (hd - 0.3) / 2) + '" width="' + (sl - 3.5) * sc + '" height="' + (inter / 2 + 0.15) * sc + '" fill="#f59e0b"/>';
  svg += VIS.poly([[X(0), Y(0)], [X(T), Y(0)], [X(T), Y(2)], [X(T + GT), Y(BOT)], [X(TIP), Y(BOT)], [X(TIP), Y(TOP)], [X(T), Y(TOP)], [X(T), Y(PH)], [X(0), Y(PH)]], VIS.body);
  svg += '<rect x="' + X(T + 1) + '" y="' + (Y(TOP) - 10) + '" width="' + (ld - 1) * sc + '" height="10" fill="#d6a46b" opacity="0.6"/>' + VIS.text(X(T + ld / 2), Y(TOP) - 13, "shelf", "#fde68a", "middle", 9);
  svg += VIS.dimH(X(-sl), X(0), Y(SY + hd / 2) - 8, sl + " mm in hole", "#fcd34d") + VIS.dimH(X(T), X(TIP), Y(BOT) + 14, ld + " mm ledge", "#93c5fd");
  svg += VIS.text(10, 18, "cabinet side", "#fde68a", "start", 9) + '</svg>';
  var html = VIS.title("Shelf Pin — side view in the cabinet (to scale)") + svg +
    VIS.info('Ø' + hd + ' hole. The core is a little under the hole; the orange crush ribs stand ' + inter + ' mm proud and squeeze in for a snug, rattle-free fit. The shelf rests on a ' + ld + ' mm ledge.');
  html += VIS.slider("Hole Ø (mm)", "hole_d", 4, 9, 0.05, hd, "#cbd5e1") + VIS.slider("Shank length (mm)", "shank_length", 6, 16, 1, sl, "#fcd34d") + VIS.slider("Ledge depth (mm)", "ledge_depth", 8, 20, 1, ld, "#93c5fd");
  card.innerHTML = html;
}

// ============================================================================
// BOTTLE CLIP: top view with 1–4 item clips. Mirrors the auto spacing in 18_bottle_syringe_clip.scad
// ============================================================================
function renderBottleClip2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var N = Math.max(1, Math.min(4, Math.round(n("item_count", 2))));
  var dias = [n("item1_dia", 16), n("item2_dia", 13.5), n("item3_dia", 12), n("item4_dia", 10)].slice(0, N);
  var nub = n("nub_protrusion", 0.8), WT = n("wall_thickness", 3.4), RB = n("bottle_neck_dia", 23) / 2 + nub;
  var gap = n("item_gap", 3), armSet = n("arm_length", 0), bOpen = n("bottle_open_deg", 115), sOpen = n("syringe_open_deg", 110);
  var rIn = dias.map(function(d) { return d / 2 + nub; }), rOut = rIn.map(function(r) { return r + WT; });
  var thetaMax = 180 - bOpen / 2 - 30, D2R = Math.PI / 180;
  var dist = function(i, a) { return RB + WT + a + rOut[i]; };
  var sep = function(i, j, a) {
    var di = dist(i, a), dj = dist(j, a), s2 = rOut[i] + rOut[j] + gap, c = (di * di + dj * dj - s2 * s2) / (2 * di * dj);
    return c <= -1 ? 999 : c >= 1 ? 0 : Math.acos(c) / D2R;
  };
  var spread = function(a) { var t = 0; for (var i = 0; i < N - 1; i++) t += sep(i, i + 1, a); return t; };
  var neck = n("bottle_neck_dia", 23), BODY = Math.max(n("bottle_body_dia", 0), neck), bclr = n("body_clearance", 2);
  var armBody = BODY / 2 + bclr - neck / 2 - 2 * nub - 2 * WT;
  var armAuto = Math.max(gap, 2, armBody); while (spread(armAuto) > 2 * thetaMax && armAuto < 80) armAuto += 0.5;
  var ARM = armSet > 0 ? armSet : armAuto, SPREAD = spread(ARM), fits = SPREAD <= 2 * thetaMax, clears = ARM >= armBody - 0.01;
  var bodyGap = function(i) { return dist(i, ARM) - BODY / 2 - dias[i] / 2; };
  var angs = [], acc = -SPREAD / 2;
  for (var i = 0; i < N; i++) { angs.push(acc); if (i < N - 1) acc += sep(i, i + 1, ARM); }
  var pos = function(i) { var d = dist(i, ARM); return [d * Math.sin(angs[i] * D2R), d * Math.cos(angs[i] * D2R)]; };
  var aw = function(i) { var w = n("arm_width", 0); return w > 0 ? w : Math.max(5, Math.min(10, 0.35 * 2 * rOut[i])); };

  // bounds
  var minX = -Math.max(RB + WT, BODY / 2), maxX = -minX, minY = minX, maxY = maxX;
  for (var k = 0; k < N; k++) { var p = pos(k); minX = Math.min(minX, p[0] - rOut[k]); maxX = Math.max(maxX, p[0] + rOut[k]); minY = Math.min(minY, p[1] - rOut[k]); maxY = Math.max(maxY, p[1] + rOut[k]); }
  var SW = 300, SH = 210, sc = Math.min((SW - 24) / (maxX - minX), (SH - 24) / (maxY - minY));
  var X = function(x) { return 12 + (x - minX) * sc + ((SW - 24) - (maxX - minX) * sc) / 2; }, Y = function(y) { return SH - 12 - (y - minY) * sc; };
  var svg = VIS.svgOpen(SW, SH, "70%");
  for (var a = 0; a < N; a++) { var q = pos(a); svg += '<line x1="' + X(0) + '" y1="' + Y(0) + '" x2="' + X(q[0]) + '" y2="' + Y(q[1]) + '" stroke="' + VIS.body + '" stroke-width="' + (aw(a) * sc).toFixed(1) + '"/>'; }
  var ring = function(cx, cy, ri, ro, dirDeg, open) {
    var out = '<circle cx="' + cx + '" cy="' + cy + '" r="' + ro * sc + '" fill="' + VIS.body + '"/><circle cx="' + cx + '" cy="' + cy + '" r="' + ri * sc + '" fill="' + VIS.bg + '"/>';
    var a0 = (dirDeg - open / 2) * D2R, a1 = (dirDeg + open / 2) * D2R, R2 = (ro + 3) * sc;
    return out + VIS.poly([[cx, cy], [cx + R2 * Math.cos(a0), cy - R2 * Math.sin(a0)], [cx + R2 * Math.cos((a0 + a1) / 2), cy - R2 * Math.sin((a0 + a1) / 2)], [cx + R2 * Math.cos(a1), cy - R2 * Math.sin(a1)]], VIS.bg);
  };
  svg += ring(X(0), Y(0), RB, RB + WT, -90, bOpen) + VIS.text(X(0), Y(0) + 3, "Ø" + VIS.f1(n("bottle_neck_dia", 23)), "#fcd34d", "middle", 9);
  for (var b = 0; b < N; b++) {
    var c = pos(b);
    svg += ring(X(c[0]), Y(c[1]), rIn[b], rOut[b], 90 - angs[b], sOpen);
    svg += '<circle cx="' + X(c[0]) + '" cy="' + Y(c[1]) + '" r="' + dias[b] / 2 * sc + '" fill="none" stroke="#93c5fd" stroke-dasharray="2,2"/>';
    svg += VIS.text(X(c[0]), Y(c[1]) + 3, (b + 1) + ": Ø" + VIS.f1(dias[b]), "#93c5fd", "middle", 9);
    svg += '<line x1="' + X(0) + '" y1="' + Y(0) + '" x2="' + X(c[0]) + '" y2="' + Y(c[1]) + '" stroke="#f472b6" stroke-dasharray="2,2"/>';
    svg += VIS.text((X(0) + X(c[0])) / 2 + 4, (Y(0) + Y(c[1])) / 2, VIS.f1(dist(b, ARM)), "#f472b6", "start", 9);
  }
  // bottle body outline on top (it's below the clip, so drawn as an outline)
  if (BODY > neck) svg += '<circle cx="' + X(0) + '" cy="' + Y(0) + '" r="' + BODY / 2 * sc + '" fill="none" stroke="#fcd34d" stroke-dasharray="4,3"/>' + VIS.text(X(0), Y(-BODY / 2) + 12, "bottle body Ø" + VIS.f1(BODY), "#fcd34d", "middle", 9);
  svg += '</svg>';
  var rows = dias.map(function(d, m) {
    return '<tr><td style="padding:1px 8px 1px 0;">Item ' + (m + 1) + '</td><td style="padding:1px 8px;">Ø' + d + '</td><td style="padding:1px 8px; color:#f472b6;"><strong>' + VIS.f1(dist(m, ARM)) + ' mm</strong></td>' +
      (N > 1 ? '<td style="padding:1px 8px; color:#94a3b8;">' + (angs[m] >= 0 ? "+" : "") + VIS.f1(angs[m]) + '°</td>' : '') +
      '<td style="padding:1px 8px; color:' + (bodyGap(m) < bclr - 0.01 ? '#f87171' : '#4ade80') + ';">' + VIS.f1(bodyGap(m)) + ' mm</td></tr>';
  }).join("");
  var html = VIS.title("Bottle Clip — top view (to scale)") + svg.replace('width:70%', 'width:100%') +
    '<div style="font-size:0.72rem; color:#cbd5e1; margin:4px 0;"><table style="border-collapse:collapse;"><tr style="color:#94a3b8;"><td style="padding:1px 8px 1px 0;"></td><td style="padding:1px 8px;">size</td><td style="padding:1px 8px;">from bottle center</td>' + (N > 1 ? '<td style="padding:1px 8px;">angle</td>' : '') + '<td style="padding:1px 8px;">clear of ' + (BODY > neck ? 'body' : 'neck') + '</td></tr>' + rows + '</table>' +
    'Arm ' + VIS.f1(ARM) + ' mm' + (armSet > 0 ? '' : ' (auto: shortest that keeps the items ' + bclr + ' mm off the bottle' + (BODY > neck ? ' body' : '') + ' and ' + gap + ' mm apart)') + '. Dashed blue = the items themselves. Mouths face away from the bottle.' +
    (BODY > neck ? '' : ' <span style="color:#fcd34d;">Set Bottle Body Diameter if the bottle is wider below the neck.</span>') + '</div>';
  if (!clears) html += VIS.warn(["With " + VIS.f1(ARM) + " mm arms the items press against the Ø" + VIS.f1(BODY) + " mm bottle body. Set Arm Length to Auto, or at least " + VIS.f1(armBody) + " mm."]);
  if (!fits) html += VIS.warn(["With " + VIS.f1(ARM) + " mm arms the item clips overlap. Set Arm Length to Auto, or at least " + VIS.f1(armAuto) + " mm."]);
  html += VIS.slider("Bottle neck Ø (mm)", "bottle_neck_dia", 12, 45, 0.5, neck, "#fcd34d") + VIS.slider("Bottle body Ø (mm)", "bottle_body_dia", 0, 120, 1, n("bottle_body_dia", 0), "#fcd34d") +
          VIS.slider("Items", "item_count", 1, 4, 1, N, "#93c5fd");
  for (var d2 = 0; d2 < N; d2++) html += VIS.slider("Item " + (d2 + 1) + " Ø (mm)", "item" + (d2 + 1) + "_dia", 5, 30, 0.5, dias[d2], "#93c5fd");
  html += VIS.slider("Arm (mm, 0 = auto)", "arm_length", 0, 30, 0.5, armSet, "#f472b6") + VIS.slider("Gap between items", "item_gap", 1, 10, 0.5, gap, "#cbd5e1");
  card.innerHTML = html;
}

// ============================================================================
// GUSSET L-BRACKET: side view (arms, gusset, holes) incl. the size added by edge rounding
// ============================================================================
function renderGusset2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var t = n("thickness", 3), H = n("wall_height", 40), L = n("protrusion_length", 40), gh = n("gusset_height", 25), gl = n("gusset_length", 25);
  var rnd = String(vals.round_corners) !== "false", r = rnd ? n("corner_radius", 1) : 0, holes = String(vals.include_holes) !== "false";
  var sd = n("screw_diameter", 4.2), csd = String(vals.countersink) !== "false" ? n("countersink_diameter", 8.5) : sd, ho = n("hole_offset", 8);
  var SW = 220, SH = 190, sc = Math.min((SW - 50) / (L + 2 * r), (SH - 40) / (H + 2 * r)), ox = 30, by = SH - 18;
  var X = function(x) { return ox + (x + r) * sc; }, Y = function(z) { return by - (z + r) * sc; };
  var svg = VIS.svgOpen(SW, SH, "58%");
  var shape = [[X(0), Y(0)], [X(L), Y(0)], [X(L), Y(t)], [X(t + gl), Y(t)], [X(t), Y(t + gh)], [X(t), Y(H)], [X(0), Y(H)]];
  if (r > 0) svg += VIS.poly(shape, VIS.body, ' stroke="' + VIS.body + '" stroke-width="' + (2 * r * sc).toFixed(2) + '" stroke-linejoin="round"');
  else svg += VIS.poly(shape, VIS.body);
  var warn = [];
  if (holes) {
    var hx = L - ho, hz = H - ho;
    svg += '<rect x="' + X(hx - sd / 2) + '" y="' + Y(t + r) + '" width="' + sd * sc + '" height="' + (t + 2 * r) * sc + '" fill="' + VIS.bg + '"/>';
    svg += '<rect x="' + X(-r) + '" y="' + Y(hz + sd / 2) + '" width="' + (t + 2 * r) * sc + '" height="' + sd * sc + '" fill="' + VIS.bg + '"/>';
    // Height of the gusset slope over the nearest edge of each screw head
    var gAtBase = gl > 0 ? gh * (1 - (hx - csd / 2 - t) / gl) : 0, gAtWall = gh > 0 ? gl * (1 - (hz - csd / 2 - t) / gh) : 0;
    if (gAtBase > 1) warn.push("The base-arm hole sits under the gusset, so the screw head and driver can't reach it. Shorten the gusset, or make the base at least " + Math.ceil(t + gl + csd / 2 + ho) + " mm long.");
    if (gAtWall > 1) warn.push("The wall-arm hole sits behind the gusset. Shorten the gusset, or make the wall at least " + Math.ceil(t + gh + csd / 2 + ho) + " mm tall.");
  }
  svg += VIS.dimH(X(-r), X(L + r), by + 12, VIS.f1(L + 2 * r) + " mm", "#fcd34d") + VIS.dimV(X(-r) - 10, Y(-r), Y(H + r), VIS.f1(H + 2 * r), "#93c5fd", "left") + '</svg>';
  var html = VIS.title("Gusset L-Bracket — side view (to scale)") + '<div style="display:flex; gap:8px; align-items:center;">' + svg +
    '<div style="flex:1; font-size:0.72rem; color:#cbd5e1;">' + t + ' mm plate, ' + n("width", 20) + ' mm wide. Gusset ' + gh + ' × ' + gl + ' mm.' +
    (r > 0 ? '<br>Rounding adds ' + r + ' mm all round, so the outside is <strong>' + VIS.f1(L + 2 * r) + ' × ' + VIS.f1(H + 2 * r) + ' mm</strong> and the plate ' + VIS.f1(t + 2 * r) + ' mm thick.' : '') +
    (holes ? '<br>Holes Ø' + sd + ', ' + ho + ' mm from the ends.' : '') + '</div></div>';
  html += VIS.warn(warn);
  html += VIS.slider("Wall height (mm)", "wall_height", 15, 100, 1, H, "#93c5fd") + VIS.slider("Base length (mm)", "protrusion_length", 15, 100, 1, L, "#fcd34d") +
          VIS.slider("Gusset height (mm)", "gusset_height", 5, 60, 1, gh, "#cbd5e1") + VIS.slider("Gusset length (mm)", "gusset_length", 5, 60, 1, gl, "#cbd5e1") + VIS.slider("Hole offset (mm)", "hole_offset", 4, 20, 1, ho, "#cbd5e1");
  card.innerHTML = html;
}

// ============================================================================
// GEARS: front view to scale (schematic teeth) + a meshing partner gear
// ============================================================================
var gearPartnerTeeth = 12;
function setGearPartner(v) { gearPartnerTeeth = Math.max(6, Math.round(v)); if (typeof updateMaster2DDesigner === "function") updateMaster2DDesigner(false); }
function renderGear2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var m = n("mod", 1.5), z = Math.round(n("teeth", 24)), z2 = gearPartnerTeeth, bl = n("backlash", 0.15);
  var shaft = n("shaft_diam", 5), bore = shaft + bl * 1.5, style = vals.bore_style || "d_flat";
  var hub = String(vals.add_hub) === "true", hubD = n("hub_diam", 16);
  // Helical teeth widen the gear, and gears with few teeth get their teeth shifted outward so they don't
  // undercut (as BOSL2 does): both change the outside size and how far apart the shafts go.
  var RAD = Math.PI / 180, pa = n("pressure_angle", 20) * RAD, gstyle = vals.gear_style || "spur";
  var beta = gstyle === "spur" ? 0 : n("helix_angle", 25) * RAD, mt = m / Math.cos(beta), at = Math.atan(Math.tan(pa) / Math.cos(beta));
  var minT = 2 / Math.pow(Math.sin(at), 2);
  var shift = function(Z) { return Z > Math.floor(minT) ? 0 : (1 - Z / minT) / Math.cos(beta); };
  var x1 = shift(z), x2 = shift(z2);
  var pd = mt * z, od = pd + 2 * m * (1 + x1), rd = pd - 2 * m * (1.25 - x1), pd2 = mt * z2, od2 = pd2 + 2 * m * (1 + x2), rd2 = pd2 - 2 * m * (1.25 - x2);
  var inv = function(a) { return Math.tan(a) - a; }, wantInv = inv(at) + 2 * (x1 + x2) * Math.tan(pa) / (z + z2), aw = at;
  for (var it = 0; it < 30; it++) aw -= (inv(aw) - wantInv) / Math.max(1e-6, Math.pow(Math.tan(aw), 2));
  var cd = (pd + pd2) / 2 * Math.cos(at) / Math.cos(aw);
  var SW = 380, SH = 190, totalW = od / 2 + cd + od2 / 2, sc = Math.min((SW - 30) / totalW, (SH - 40) / Math.max(od, od2));
  var cx = 15 + od / 2 * sc, cy = SH / 2 + 6, cx2 = cx + cd * sc;
  var gearPts = function(Z, ox, phase) {
    var pts = [], ta = 2 * Math.PI / Z, rT = (Z === z && ox === cx ? od : od2) / 2 * sc, rR = (Z === z && ox === cx ? rd : rd2) / 2 * sc;
    for (var i = 0; i < Z; i++) {
      var a = i * ta + phase;
      [[rR, -0.30], [rT, -0.12], [rT, 0.12], [rR, 0.30]].forEach(function(q) { pts.push([ox + q[0] * Math.cos(a + q[1] * ta), cy + q[0] * Math.sin(a + q[1] * ta)]); });
    }
    return pts;
  };
  var svg = VIS.svgOpen(SW, SH);
  svg += VIS.poly(gearPts(z2, cx2, Math.PI + Math.PI / z2), "#334155");
  svg += '<circle cx="' + cx2.toFixed(1) + '" cy="' + cy + '" r="' + (pd2 / 2 * sc).toFixed(1) + '" fill="none" stroke="#475569" stroke-dasharray="3,3"/>';
  svg += VIS.poly(gearPts(z, cx, 0), VIS.body);
  if (hub) svg += '<circle cx="' + cx.toFixed(1) + '" cy="' + cy + '" r="' + (hubD / 2 * sc).toFixed(1) + '" fill="#7c8ba1"/>';
  svg += '<circle cx="' + cx.toFixed(1) + '" cy="' + cy + '" r="' + (pd / 2 * sc).toFixed(1) + '" fill="none" stroke="#fbbf24" stroke-dasharray="3,3"/>';
  var br = bore / 2 * sc;
  if (style === "d_flat") {
    var fd = n("d_flat_depth", 0.5) * sc, yf = br - fd, xf = Math.sqrt(Math.max(0, br * br - yf * yf));
    svg += '<path d="M' + (cx - xf).toFixed(2) + ',' + (cy - yf).toFixed(2) + ' A' + br.toFixed(2) + ',' + br.toFixed(2) + ' 0 1 0 ' + (cx + xf).toFixed(2) + ',' + (cy - yf).toFixed(2) + ' Z" fill="' + VIS.hole + '"/>';
  } else {
    svg += '<circle cx="' + cx.toFixed(1) + '" cy="' + cy + '" r="' + br.toFixed(2) + '" fill="' + VIS.hole + '"/>';
    if (style === "keyway") {
      // same key table as 02_gears.scad
      var inch = [6.35, 9.525, 12.7].some(function(d) { return Math.abs(shaft - d) < 0.02; });
      var key = inch ? (shaft < 8 ? [1.5875, 0.8] : shaft < 11 ? [2.38125, 1.2] : [3.175, 1.6]) : shaft < 6 ? [shaft * 0.3, shaft * 0.15] :
        shaft <= 8 ? [2, 1] : shaft <= 10 ? [3, 1.4] : shaft <= 12 ? [4, 1.8] : [5, 2.3];
      var kw = (key[0] + bl) * sc, kt = (shaft / 2 + key[1] + bl) * sc;
      svg += '<rect x="' + (cx - kw / 2).toFixed(1) + '" y="' + (cy - kt).toFixed(1) + '" width="' + kw.toFixed(1) + '" height="' + kt.toFixed(1) + '" fill="' + VIS.hole + '"/>';
    }
  }
  svg += VIS.dimH(cx - od / 2 * sc, cx + od / 2 * sc, 12, "Ø" + VIS.f1(od) + " outside", "#fcd34d");
  svg += VIS.dimH(cx, cx2, SH - 8, VIS.f1(cd) + " mm center to center", "#93c5fd");
  svg += VIS.text(cx2, cy + 3, z2 + "T", "#94a3b8");
  svg += '</svg>';
  var ratio = z / z2;
  var html = VIS.title("Gear — front view (to scale) with a meshing partner") + svg +
    VIS.info('Your gear: <strong>' + z + ' teeth</strong>, module ' + m + ' → pitch Ø ' + VIS.f1(pd) + ' (yellow dashes), outside Ø ' + VIS.f1(od) + ', root Ø ' + VIS.f1(rd) +
      ' &nbsp;|&nbsp; Bore Ø' + VIS.f1(bore) + ' (' + shaft + ' shaft + fit) &nbsp;|&nbsp; Partner (gray): ' + z2 + ' teeth, same module' + (gstyle === "spur" ? "" : ' and angle, <strong>' + (vals.helix_hand === "right" ? "left" : "right") + '-hand</strong>') + ' → ratio <strong>' +
      (ratio >= 1 ? VIS.f1(ratio) + ' : 1' : '1 : ' + VIS.f1(1 / ratio)) + '</strong>, mount the shafts <strong>' + VIS.f1(cd) + ' mm</strong> apart.');
  html += VIS.slider("Teeth", "teeth", 8, 100, 1, z, "#cbd5e1");
  html += VIS.slider("Module (tooth size)", "mod", 0.5, 3, 0.05, m, "#cbd5e1");
  html += VIS.slider("Thickness (mm)", "thickness", 3, 25, 1, n("thickness", 8), "#cbd5e1");
  html += VIS.slider("Shaft Ø (mm)", "shaft_diam", 2, 12, 0.5, shaft, "#cbd5e1");
  html += '<div style="display:flex; align-items:center; gap:6px; margin-bottom:3px;"><span style="font-size:0.72rem; color:#94a3b8; width:125px;">Partner teeth: <strong>' + z2 + '</strong></span><input type="range" min="6" max="100" step="1" value="' + z2 + '" style="flex:1; accent-color:#94a3b8;" oninput="setGearPartner(this.value)"></div>';
  if (z < 12) html += VIS.warn(["Gears under 12 teeth have thin roots and wear quickly when printed. 12+ teeth (or a bigger module) runs smoother."]);
  card.innerHTML = html;
}

// ============================================================================
// DOWELS: side view (length, bevels) + end view (core, ribs/flutes vs the hole)
// ============================================================================
function renderDowel2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var D = n("custom_dia", 0) > 0 ? n("custom_dia", 0) : (vals.unit_system === "imperial" ? n("imperial_dia", 6.35) : n("metric_dia", 8));
  var L = Math.max(1, n("dowel_length", 35)), cl = n("fit_clearance", 0.15), Dc = Math.max(2, D - 2 * cl);
  var bev = String(vals.bevel_tips) !== "false" ? Math.min(L * 0.3, Math.min(2.2, Math.max(0.3, D * 0.18))) : 0;
  var surf = vals.surface_style || "crush_ribs", ribs = Math.round(n("rib_count", 8)), inter = n("rib_interference", 0.25);
  var split = (vals.dowel_style || "split_loose") === "split_loose", cut = n("split_top_cut", 8);
  // side view
  var SW = 250, SH = 150, sc = Math.min((SW - 50) / L, (SH - 60) / D), x0 = (SW - L * sc) / 2, yc = SH / 2;
  var r = Dc / 2 * sc, b = bev * sc, br = (Dc / 2 - bev * 0.75) * sc;
  var side = VIS.svgOpen(SW, SH, "62%");
  side += '<rect x="' + x0.toFixed(1) + '" y="' + (yc - D / 2 * sc).toFixed(1) + '" width="' + (L * sc).toFixed(1) + '" height="' + (D * sc).toFixed(1) + '" fill="none" stroke="#475569" stroke-dasharray="3,3"/>';
  side += VIS.poly([[x0, yc - br], [x0 + b, yc - r], [x0 + L * sc - b, yc - r], [x0 + L * sc, yc - br], [x0 + L * sc, yc + br], [x0 + L * sc - b, yc + r], [x0 + b, yc + r], [x0, yc + br]], VIS.body);
  if (surf === "crush_ribs") side += '<rect x="' + (x0 + b).toFixed(1) + '" y="' + (yc - (D + inter) / 2 * sc).toFixed(1) + '" width="' + (L * sc - 2 * b).toFixed(1) + '" height="' + ((D + inter) / 2 * sc - r).toFixed(1) + '" fill="#f59e0b" opacity="0.8"/>';
  if (split) side += '<line x1="' + x0.toFixed(1) + '" y1="' + yc + '" x2="' + (x0 + L * sc).toFixed(1) + '" y2="' + yc + '" stroke="' + VIS.bg + '" stroke-width="1.2"/>';
  side += VIS.dimH(x0, x0 + L * sc, 14, L + " mm long", "#fcd34d");
  side += VIS.text(SW / 2, SH - 8, "dashed = Ø" + VIS.f1(D) + " hole", "#94a3b8");
  side += '</svg>';
  // end view
  var EW = 140, esc = (EW - 36) / (D + inter + 0.6), ecx = EW / 2, ecy = SH / 2;
  var end = VIS.svgOpen(EW, SH, "36%");
  end += '<circle cx="' + ecx + '" cy="' + ecy + '" r="' + (Dc / 2 * esc).toFixed(2) + '" fill="' + VIS.body + '"/>';
  if (surf !== "smooth") for (var i = 0; i < ribs; i++) {
    var a = i * 2 * Math.PI / ribs, w = Math.max(0.7, Math.min(1.4, D * 0.13)) * esc;
    if (surf === "crush_ribs") {
      var ro = (D + inter) / 2 * esc;
      end += '<rect x="' + (-w / 2).toFixed(2) + '" y="' + (-ro).toFixed(2) + '" width="' + w.toFixed(2) + '" height="' + (ro - Dc / 2 * esc + 1).toFixed(2) + '" fill="#f59e0b" transform="translate(' + ecx + ',' + ecy + ') rotate(' + (a * 180 / Math.PI) + ')"/>';
    } else {
      var fr = Math.max(0.4, Math.min(1.0, D * 0.08)) * esc;
      end += '<circle cx="' + (ecx + Dc / 2 * esc * Math.cos(a)).toFixed(2) + '" cy="' + (ecy + Dc / 2 * esc * Math.sin(a)).toFixed(2) + '" r="' + fr.toFixed(2) + '" fill="' + VIS.bg + '"/>';
    }
  }
  end += '<circle cx="' + ecx + '" cy="' + ecy + '" r="' + (D / 2 * esc).toFixed(2) + '" fill="none" stroke="#e2e8f0" stroke-dasharray="3,2"/>';
  if (split) {
    end += '<line x1="' + (ecx - D / 2 * esc - 4) + '" y1="' + ecy + '" x2="' + (ecx + D / 2 * esc + 4) + '" y2="' + ecy + '" stroke="#f472b6" stroke-width="1.2"/>';
    if (cut > 0) { var cy = (D / 2 - D * cut / 100) * esc; end += '<line x1="' + (ecx - D / 2 * esc) + '" y1="' + (ecy - cy).toFixed(1) + '" x2="' + (ecx + D / 2 * esc) + '" y2="' + (ecy - cy).toFixed(1) + '" stroke="#f472b6" stroke-dasharray="2,2"/>'; }
  }
  end += VIS.text(ecx, 14, "end view", "#94a3b8", "middle", 9) + VIS.text(ecx, SH - 8, "core Ø" + VIS.f1(Dc), "#cbd5e1", "middle", 9) + '</svg>';
  var how = surf === "crush_ribs" ? 'Orange ribs stand ' + inter + ' mm proud of the hole and crush in for a tight grip.' :
            surf === "fluted" ? 'Glue flutes let glue and air escape.' : 'Smooth shaft.';
  var html = VIS.title("Dowel — side view + end view (to scale)") + '<div style="display:flex; gap:6px;">' + side + end + '</div>' +
    VIS.info('Core Ø' + VIS.f1(Dc) + ' (hole Ø' + VIS.f1(D) + ' minus ' + cl + ' mm per side for an easy start). ' + how +
      (split ? ' Prints as two flat halves split along the pink line' + (cut > 0 ? ', tops flattened ' + cut + '% (pink dashes)' : '') + '; glue them together.' : ' Prints in one piece, lying flat.'));
  html += VIS.slider("Length (mm)", "dowel_length", 5, 100, 1, L, "#fcd34d");
  html += VIS.slider("Diameter (mm)", vals.unit_system === "imperial" ? "imperial_dia" : "metric_dia", 3, 20, 0.5, D, "#cbd5e1");
  if (surf === "crush_ribs") html += VIS.slider("Rib interference", "rib_interference", 0.1, 0.6, 0.05, inter, "#f59e0b");
  if (L < D * 2) html += VIS.warn(["A dowel shorter than twice its diameter has little grip in each hole."]);
  card.innerHTML = html;
}

// ============================================================================
// SHIMS & WEDGES: side profile (wedge, leveling pair, stepped), top view (U-shim), set lineup
// ============================================================================
function renderShim2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.shim_type || "wedge";
  var SW = 380, SH = 150, svg = VIS.svgOpen(SW, SH), html = "", info = "", sliders = "", warn = [];
  if (type === "wedge" || type === "leveling_pair") {
    var L = n("wedge_length", 75), t0 = n("thin_end", 1), t1 = Math.max(n("thick_end", 8), t0 + 0.5);
    var ang = Math.atan((t1 - t0) / L) * 180 / Math.PI;
    var pair = type === "leveling_pair";
    if (pair) { t0 = Math.max(t0, 1.2); t1 = Math.max(n("thick_end", 8), t0 + 1); }
    var Hs = pair ? t0 + t1 : t1, sc = Math.min((SW - 70) / L, (SH - 50) / Hs), x0 = 30, by = SH - 22;
    var X = function(x) { return x0 + x * sc; }, Y = function(z) { return by - z * sc; };
    if (!pair) {
      svg += VIS.poly([[X(0), Y(0)], [X(L), Y(0)], [X(L), Y(t1)], [X(0), Y(t0)]], VIS.body);
      if (String(vals.grip_ridges) !== "false") for (var x = 6; x <= L - 3; x += 4) { var zz = t0 + (t1 - t0) * x / L; if (zz >= 2) svg += VIS.poly([[X(x - 0.7), Y(zz)], [X(x + 0.7), Y(zz)], [X(x), Y(zz + 0.4)]], VIS.body2); }
      if (String(vals.snap_scores) === "true") for (var xs = 10; xs <= L - 10; xs += 10) { var zs = t0 + (t1 - t0) * xs / L; svg += '<line x1="' + X(xs) + '" y1="' + Y(zs) + '" x2="' + X(xs) + '" y2="' + Y(zs * 0.65) + '" stroke="' + VIS.bg + '" stroke-width="1.5"/>'; }
      info = 'Taper ' + VIS.f1(ang) + '°, rising ' + VIS.f1((t1 - t0) / L * 10) + ' mm every 10 mm. Slide it in until it’s snug.' + (String(vals.snap_scores) === "true" ? ' Score lines every 10 mm let you snap it shorter.' : '');
    } else {
      // bottom wedge (thick end right) and top wedge flipped (thick end left), teeth together, at mid travel
      var tooth = 0.6;
      svg += VIS.poly([[X(0), Y(0)], [X(L), Y(0)], [X(L), Y(t1)], [X(0), Y(t0)]], VIS.body);
      svg += VIS.poly([[X(0), Y(t0 + t1)], [X(L), Y(t0 + t1)], [X(L), Y(t1)], [X(0), Y(t0)]], VIS.body2);
      for (var xt = 0; xt <= L; xt += 2) { var zt = t0 + (t1 - t0) * xt / L; svg += '<line x1="' + X(xt) + '" y1="' + Y(zt) + '" x2="' + X(xt + 1) + '" y2="' + Y(zt - tooth) + '" stroke="' + VIS.bg + '"/>'; }
      info = 'Stack the two wedges teeth-to-teeth. Sliding them apart or together sets the height anywhere from about <strong>' + VIS.f1(t0 + t1 - (t1 - t0) / 2) + '</strong> to <strong>' + VIS.f1(t0 + t1 + (t1 - t0) / 2) + ' mm</strong>; the teeth lock each 2 mm step.';
    }
    svg += VIS.dimH(X(0), X(L), 14, L + " mm long", "#fcd34d");
    svg += VIS.dimV(X(0) - 8, Y(0), Y(t0), VIS.f1(t0), "#93c5fd", "left") + VIS.dimV(X(L) + 8, Y(0), Y(pair ? t0 + t1 : t1), VIS.f1(pair ? t0 + t1 : t1), "#93c5fd");
    svg += VIS.bed(X(0) - 4, X(L) + 4, by);
    sliders = VIS.slider("Length (mm)", "wedge_length", 30, 150, 5, L, "#fcd34d") + VIS.slider("Thin end (mm)", "thin_end", 0.6, 6, 0.2, n("thin_end", 1), "#93c5fd") +
              VIS.slider("Thick end (mm)", "thick_end", 2, 25, 0.5, n("thick_end", 8), "#93c5fd") + VIS.slider("Width (mm)", "wedge_width", 10, 60, 1, n("wedge_width", 25), "#cbd5e1");
    if (n("thick_end", 8) <= n("thin_end", 1)) warn.push("The thick end must be thicker than the thin end; using " + VIS.f1(t1) + " mm.");
  } else if (type === "stepped") {
    var c = Math.round(n("step_count", 5)), h = n("step_height", 1), sl = n("step_length", 12), Ls = c * sl, Hst = c * h;
    var sc2 = Math.min((SW - 70) / Ls, (SH - 50) / Hst), bx = 30, bby = SH - 22;
    var pts = [[bx, bby]];
    for (var i = 0; i < c; i++) { pts.push([bx + i * sl * sc2, bby - (i + 1) * h * sc2]); pts.push([bx + (i + 1) * sl * sc2, bby - (i + 1) * h * sc2]); }
    pts.push([bx + Ls * sc2, bby]);
    svg += VIS.poly(pts, VIS.body);
    for (var j = 0; j < c; j++) svg += VIS.text(bx + (j + 0.5) * sl * sc2, bby - (j + 1) * h * sc2 - 4, VIS.f1(h * (j + 1)), "#93c5fd", "middle", 9);
    svg += VIS.dimH(bx, bx + Ls * sc2, 14, Ls + " mm long", "#fcd34d") + VIS.bed(bx - 4, bx + Ls * sc2 + 4, bby);
    info = c + ' steps, ' + VIS.f1(h) + ' mm each: pick the step that fits the gap.';
    sliders = VIS.slider("Steps", "step_count", 2, 12, 1, c, "#cbd5e1") + VIS.slider("Step height (mm)", "step_height", 0.2, 5, 0.1, h, "#93c5fd") + VIS.slider("Step length (mm)", "step_length", 6, 25, 1, sl, "#fcd34d");
  } else if (type === "horseshoe") {
    var d = n("bolt_size", 6), slot = d + 0.6, sz = vals.horseshoe_size || "standard";
    var Wh = slot + (sz === "small" ? 8 : sz === "large" ? 20 : 12), Lh = Wh * 1.35 + 8, hy = Wh / 2;
    var sc3 = (SH - 30) / Lh, ox = SW / 2 - Wh / 2 * sc3, oy = 15;
    var Xh = function(x) { return ox + x * sc3; }, Yh = function(y) { return oy + (Lh - y) * sc3; };
    svg += '<rect x="' + Xh(0) + '" y="' + Yh(Lh) + '" width="' + (Wh * sc3) + '" height="' + (Lh * sc3) + '" rx="' + (2 * sc3) + '" fill="' + VIS.body + '"/>';
    svg += '<rect x="' + Xh(Wh / 2 - slot / 2) + '" y="' + Yh(Lh + 1) + '" width="' + (slot * sc3) + '" height="' + ((hy + 1) * sc3) + '" fill="' + VIS.bg + '"/>';
    svg += '<circle cx="' + Xh(Wh / 2) + '" cy="' + Yh(Lh - hy) + '" r="' + (slot / 2 * sc3) + '" fill="' + VIS.bg + '"/>';
    svg += '<circle cx="' + Xh(Wh / 2) + '" cy="' + Yh(Lh - hy) + '" r="' + (d / 2 * sc3) + '" fill="none" stroke="#fbbf24" stroke-dasharray="2,2"/>';
    svg += VIS.text(Xh(Wh / 2), Yh((Lh - hy - slot / 2) / 2) + 3, VIS.f1(n("horseshoe_thickness", 1)) + " mm", "#e2e8f0");
    svg += VIS.dimH(Xh(0), Xh(Wh), SH - 4, VIS.f1(Wh) + " wide", "#fcd34d");
    info = 'Slides under a bolt head or nut without removing the bolt (yellow dashes = M' + d + ' bolt). Stack several for thicker gaps.';
    sliders = VIS.slider("Thickness (mm)", "horseshoe_thickness", 0.2, 6, 0.1, n("horseshoe_thickness", 1), "#93c5fd");
  } else {
    var set = vals.shim_set || "half_mm";
    var sv = set === "whole_mm" ? [1, 2, 3, 4, 5, 6] : set === "binary" ? [0.5, 1, 2, 4, 8] : set === "fine" ? [0.4, 0.6, 0.8, 1, 1.2, 1.5] :
             set === "imperial" ? [25.4 / 64, 25.4 / 32, 25.4 / 16, 25.4 / 8, 25.4 * 3 / 16, 25.4 / 4] : [0.5, 1, 1.5, 2, 2.5, 3];
    var lb = set === "imperial" ? ['1/64"', '1/32"', '1/16"', '1/8"', '3/16"', '1/4"'] : sv.map(function(v) { return VIS.f1(v); });
    var maxT = Math.max.apply(null, sv), colW = (SW - 40) / sv.length, hsc = (SH - 50) / maxT, by2 = SH - 22;
    sv.forEach(function(v, k) {
      svg += '<rect x="' + (20 + k * colW + colW * 0.2).toFixed(1) + '" y="' + (by2 - v * hsc).toFixed(1) + '" width="' + (colW * 0.6).toFixed(1) + '" height="' + (v * hsc).toFixed(1) + '" fill="' + VIS.body + '"/>' +
             VIS.text(20 + (k + 0.5) * colW, by2 - v * hsc - 5, lb[k], "#93c5fd", "middle", 9);
    });
    svg += VIS.bed(16, SW - 16, by2) + VIS.text(SW / 2, SH - 6, "thickness of each shim (side view, to scale against each other)", "#94a3b8", "middle", 9);
    info = sv.length + ' shims' + (set === "binary" ? ' — stack them to make any half-millimetre step up to ' + VIS.f1(sv.reduce(function(a, b) { return a + b; }, 0)) + ' mm' : '') + '. Each has a hole for a key ring.';
  }
  svg += '</svg>';
  var titles = { wedge: "Tapered Wedge — side view", leveling_pair: "Leveling Wedge Pair — side view (stacked)", stepped: "Stepped Shim — side view", horseshoe: "U-Shaped Shim — top view", flat_set: "Flat Shim Set" };
  html = VIS.title(titles[type] || "Shim") + svg + VIS.info(info) + VIS.warn(warn) + sliders;
  card.innerHTML = html;
}

// ============================================================================
// HINGES: to-scale top view of the open hinge + end view of the knuckle
// Mirrors the geometry in 22_hinges.scad (knuckle radius, cut-backs, corner cap, screw-hole placement).
// ============================================================================
function renderHinge2D(card, vals) {
  card.style.display = "block";
  var num = function(k, d) { var v = parseFloat(vals[k]); return isNaN(v) ? d : v; };
  var style = vals.pin_style || "print_in_place", PIP = style === "print_in_place";
  var L = num("hinge_length", 50), W = num("leaf_width", 20), t = num("leaf_thickness", 3);
  var kn = Math.round(num("knuckles", 5)), n = Math.max(3, kn % 2 === 1 ? kn : kn + 1);
  var g = num("clearance", 0.35), holes = Math.round(num("screw_holes", 2)), ss = num("screw_size", 3.5);
  var fd = num("filament_d", 1.75), ps = num("pin_size", 4);
  var boreLoose = style === "filament" ? fd + 0.35 : ps + 0.3;
  var nutTab = { 3: [5.5, 2.4], 4: [7, 3.2], 5: [8, 4.7], 6: [10, 5.2], 8: [13, 6.8] };
  var nut = nutTab[ps] || nutTab[8];
  var nutR = style === "bolt" ? (nut[0] + 0.3) / Math.cos(Math.PI / 6) / 2 : 0;
  var zc = PIP ? t : Math.max(t, boreLoose / 2 + 1.2, nutR + 0.8);
  var R = PIP ? t + 0.5 : Math.max(t + 0.5, boreLoose / 2 + 1.6, nutR + 1.2, zc + 0.3);
  var kl = (L - (n - 1) * g) / n;
  var seg = function(i) { return i * (kl + g); };
  var crSet = num("corner_radius", 0);
  var CR = Math.min(crSet, Math.max(0, Math.min(L / 2 - 0.01, W - R - g - 1)));
  if (CR < 0.01) CR = 0;
  // screw holes (same rules as the generator)
  var csM = (ss * 2 + 0.6) / 2 + 1;
  var custom = vals.hole_layout === "custom" && holes > 0;
  var hSpace = num("hole_spacing", 30), hOff = num("hole_offset", 0);
  var yMin = R + g + csM - 0.5, yMax = W - csM + 0.5;
  var holeY = (custom && hOff > 0) ? Math.max(yMin, Math.min(hOff, yMax)) : R + g + (W - R - g) / 2;
  var dy = Math.max(0, holeY - (W - CR));
  var xMin = CR <= 0.01 ? 0 : (CR - csM > dy ? Math.max(csM, CR - Math.sqrt(Math.pow(CR - csM, 2) - dy * dy)) : Math.max(csM, CR));
  var hx0 = Math.max(L / (2 * Math.max(1, holes)), xMin);
  var holeX = function(k) { return custom ? L / 2 + (k - (holes - 1) / 2) * hSpace : holes === 1 ? L / 2 : hx0 + k * (L - 2 * hx0) / (holes - 1); };
  var pitch = holes > 1 ? (custom ? hSpace : (L - 2 * hx0) / (holes - 1)) : 0;
  var endMin = Math.max(csM - 0.5, xMin);
  var warn = [];
  if (custom && hOff > 0 && Math.abs(holeY - hOff) > 0.01) warn.push("Holes " + hOff + " mm from the pin don't fit this leaf (" + yMin.toFixed(1) + "–" + yMax.toFixed(1) + " mm fits): using " + holeY.toFixed(1) + " mm.");
  if (custom && holes > 1 && holeX(0) < endMin - 0.01) warn.push(holes + " holes " + hSpace + " mm apart don't fit: the end holes break out. Make the hinge at least " + Math.ceil((holes - 1) * hSpace + 2 * endMin) + " mm long" + (CR > 0 ? " or use smaller corners" : "") + ".");
  if (holes > 1 && pitch < 2 * csM - 1) warn.push(holes + " screw holes are crowded with these corners. Use fewer holes, smaller corners or a longer hinge.");
  if (crSet > CR + 1e-6 && crSet < 99) warn.push("Corner radius capped at " + CR.toFixed(1) + " mm so it stays clear of the knuckles.");
  if (kl < 2.5) warn.push("Knuckles are only " + kl.toFixed(1) + " mm long. Use fewer knuckles or a longer hinge.");

  // ---- top view ----
  var SW = 300, SH = 200, pad = 28;
  var sc = Math.min((SW - 2 * pad) / L, (SH - 2 * pad) / (2 * W));
  var ox = (SW - L * sc) / 2, oy = SH / 2;
  var X = function(x) { return (ox + x * sc).toFixed(2); }, Y = function(y) { return (oy - y * sc).toFixed(2); };
  var bg = "#0b1220", colA = "#64748b", colB = "#94a3b8";
  var leafPath = function(side) {   // side +1: y from 0 up to W ; -1: down to -W
    var e = side * W, r = CR, d;
    if (r <= 0) return "M" + X(0) + "," + Y(0) + " L" + X(L) + "," + Y(0) + " L" + X(L) + "," + Y(e) + " L" + X(0) + "," + Y(e) + " Z";
    var er = side * (W - r), sweep = side > 0 ? 0 : 1, rs = (r * sc).toFixed(2);
    d = "M" + X(0) + "," + Y(0) + " L" + X(L) + "," + Y(0) + " L" + X(L) + "," + Y(er) +
        " A" + rs + "," + rs + " 0 0 " + sweep + " " + X(L - r) + "," + Y(e) + " L" + X(r) + "," + Y(e) +
        " A" + rs + "," + rs + " 0 0 " + sweep + " " + X(0) + "," + Y(er) + " Z";
    return d;
  };
  var rect = function(x0, y0, x1, y1, fill, extra) {
    return '<rect x="' + X(Math.min(x0, x1)) + '" y="' + Y(Math.max(y0, y1)) + '" width="' + (Math.abs(x1 - x0) * sc).toFixed(2) + '" height="' + (Math.abs(y1 - y0) * sc).toFixed(2) + '" fill="' + fill + '"' + (extra || "") + '/>';
  };
  var svg = '<svg viewBox="0 0 ' + SW + ' ' + SH + '" style="width:72%; height:auto; background:' + bg + '; border-radius:4px;">';
  svg += '<path d="' + leafPath(-1) + '" fill="' + colA + '"/><path d="' + leafPath(1) + '" fill="' + colB + '"/>';
  for (var i = 0; i < n; i++) {
    var ownerA = i % 2 === 0;
    // cut-back in the other leaf around this knuckle, then the knuckle itself
    if (ownerA) svg += rect(seg(i) - g, 0, seg(i) + kl + g, R + g, bg); else svg += rect(seg(i) - g, 0, seg(i) + kl + g, -(R + g), bg);
  }
  for (var j = 0; j < n; j++) svg += rect(seg(j), -R, seg(j) + kl, R, j % 2 === 0 ? colA : colB, ' stroke="' + bg + '" stroke-width="0.6"');
  svg += '<line x1="' + X(-2) + '" y1="' + Y(0) + '" x2="' + X(L + 2) + '" y2="' + Y(0) + '" stroke="#fbbf24" stroke-dasharray="3,2" stroke-width="0.8"/>';
  for (var k = 0; k < holes; k++) {
    var hx = holeX(k);
    [-1, 1].forEach(function(sd) {
      svg += '<circle cx="' + X(hx) + '" cy="' + Y(sd * holeY) + '" r="' + ((ss * 2 + 0.6) / 2 * sc).toFixed(2) + '" fill="none" stroke="#1e293b" stroke-width="1"/>' +
             '<circle cx="' + X(hx) + '" cy="' + Y(sd * holeY) + '" r="' + ((ss + 0.4) / 2 * sc).toFixed(2) + '" fill="' + bg + '"/>';
    });
  }
  // dimensions
  if (holes > 1) {
    var dyy = Number(Y(-W)) + 12, x0h = holeX(0), x1h = holeX(1);
    svg += '<line x1="' + X(x0h) + '" y1="' + dyy + '" x2="' + X(x1h) + '" y2="' + dyy + '" stroke="#f472b6"/>' +
           '<line x1="' + X(x0h) + '" y1="' + (dyy - 4) + '" x2="' + X(x0h) + '" y2="' + (dyy + 4) + '" stroke="#f472b6"/>' +
           '<line x1="' + X(x1h) + '" y1="' + (dyy - 4) + '" x2="' + X(x1h) + '" y2="' + (dyy + 4) + '" stroke="#f472b6"/>' +
           '<text x="' + X((x0h + x1h) / 2) + '" y="' + (dyy + 11) + '" fill="#f472b6" font-size="9.5" text-anchor="middle" font-family="sans-serif">' + pitch.toFixed(1) + ' apart</text>';
  }
  if (holes > 0) {
    var hxx = holeX(holes - 1);
    svg += '<line x1="' + X(hxx) + '" y1="' + Y(0) + '" x2="' + X(hxx) + '" y2="' + Y(holeY) + '" stroke="#f472b6" stroke-dasharray="2,2"/>' +
           '<text x="' + (Number(X(hxx)) + 4) + '" y="' + ((Number(Y(0)) + Number(Y(holeY))) / 2 + 3) + '" fill="#f472b6" font-size="9.5" font-family="sans-serif" stroke="' + bg + '" stroke-width="3" paint-order="stroke">' + holeY.toFixed(1) + '</text>';
  }
  svg += '<text x="' + X(L / 2) + '" y="' + (oy - W * sc - 8) + '" fill="#fcd34d" font-size="10" text-anchor="middle" font-family="sans-serif">' + L + ' mm long</text>';
  svg += '<text x="' + (ox + L * sc + 6) + '" y="' + (oy + 3) + '" fill="#93c5fd" font-size="10" font-family="sans-serif" transform="rotate(90 ' + (ox + L * sc + 6) + ' ' + oy + ')" text-anchor="middle">' + (2 * W) + ' mm open</text>';
  svg += '</svg>';

  // ---- end view (looking along the pin) ----
  var EV = Math.min(W, R * 2.6);                       // show the knuckle plus a stub of each leaf
  var EW = 110, EH = 190, esc = Math.min((EW - 16) / (2 * EV), (EH - 60) / (zc + R)), ecx = EW / 2, eby = EH / 2 + (zc + R) * esc / 2;
  var EX = function(y) { return (ecx + y * esc).toFixed(2); }, EY = function(z) { return (eby - z * esc).toFixed(2); };
  var end = '<svg viewBox="0 0 ' + EW + ' ' + EH + '" style="width:27%; height:auto; background:' + bg + '; border-radius:4px;">';
  end += '<rect x="' + EX(-EV) + '" y="' + EY(t) + '" width="' + (EV * esc).toFixed(2) + '" height="' + (t * esc).toFixed(2) + '" fill="' + colA + '"/>' +
         '<rect x="' + EX(0) + '" y="' + EY(t) + '" width="' + (EV * esc).toFixed(2) + '" height="' + (t * esc).toFixed(2) + '" fill="' + colB + '"/>';
  end += '<clipPath id="hgclip"><rect x="0" y="0" width="' + EW + '" height="' + EY(0) + '"/></clipPath>';
  end += '<circle cx="' + EX(0) + '" cy="' + EY(zc) + '" r="' + (R * esc).toFixed(2) + '" fill="' + colB + '" clip-path="url(#hgclip)"/>';
  if (!PIP) end += '<circle cx="' + EX(0) + '" cy="' + EY(zc) + '" r="' + (boreLoose / 2 * esc).toFixed(2) + '" fill="' + bg + '"/>';
  else end += '<circle cx="' + EX(0) + '" cy="' + EY(zc) + '" r="' + (1.0 * esc).toFixed(2) + '" fill="#fbbf24"/>';
  end += '<line x1="4" y1="' + EY(0) + '" x2="' + (EW - 4) + '" y2="' + EY(0) + '" stroke="#16a34a" stroke-width="1.5"/>';
  end += '<text x="' + ecx + '" y="' + (Number(EY(zc + R)) - 6) + '" fill="#cbd5e1" font-size="9" text-anchor="middle" font-family="sans-serif">knuckle Ø' + (2 * R).toFixed(1) + '</text>';
  end += '<text x="' + ecx + '" y="' + (Number(EY(0)) + 14) + '" fill="#cbd5e1" font-size="9" text-anchor="middle" font-family="sans-serif">leaf ' + t + ' mm</text>';
  end += '<text x="' + ecx + '" y="14" fill="#94a3b8" font-size="9" text-anchor="middle" font-family="sans-serif">end view</text></svg>';

  var prof = (typeof activePrinterProfile === "function") ? activePrinterProfile() : null;
  var PSN = { "3.505": "#6-32", "4.166": "#8-32", "4.826": "#10-24", "6.35": '1/4"-20' }[String(ps)] || ("M" + ps);
  var pinTxt = PIP ? "Print-in-place cone pivots" : style === "filament" ? (fd + " mm filament pin") : style === "bolt" ? (PSN + " bolt + captive nut") : (PSN + " axle pin + clip");
  var slider = function(label, key, min, max, step, val, color) {
    return '<div style="display:flex; align-items:center; gap:6px; margin-bottom:3px;"><span style="font-size:0.72rem; color:' + color + '; width:125px;">' + label + ': <strong>' + val + '</strong></span><input type="range" min="' + min + '" max="' + max + '" step="' + step + '" value="' + val + '" style="flex:1; accent-color:' + color + ';" oninput="setParamFromVisual(\'' + key + '\', this.value)"></div>';
  };
  var html = '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 Hinge — top view (open, to scale) + end view</strong></div>' +
    '<div style="display:flex; gap:6px; align-items:flex-start;">' + svg + end + '</div>' +
    '<div style="font-size:0.7rem; color:#cbd5e1; margin:4px 0;">' + pinTxt + ' &nbsp;|&nbsp; ' + n + ' knuckles, ' + kl.toFixed(1) + ' mm each &nbsp;|&nbsp; gap ' + g + ' mm' +
    (prof ? ' (🖨️ ' + escapeHtml(prof.name) + ')' : '') + ' &nbsp;|&nbsp; dashed line = pin</div>';
  if (warn.length) html += '<div style="font-size:0.72rem; color:#f87171; margin-bottom:4px;">⚠️ ' + warn.join("<br>⚠️ ") + '</div>';
  html += slider("Length (mm)", "hinge_length", 20, 150, 5, L, "#fcd34d");
  html += slider("Leaf width (mm)", "leaf_width", 10, 50, 1, W, "#93c5fd");
  html += slider("Thickness (mm)", "leaf_thickness", 1.5, 6, 0.5, t, "#cbd5e1");
  html += slider("Corner radius (mm)", "corner_radius", 0, 20, 0.5, crSet, "#cbd5e1");
  html += slider("Knuckles", "knuckles", 3, 11, 2, kn, "#cbd5e1");
  html += slider("Screw holes / leaf", "screw_holes", 0, 6, 1, holes, "#cbd5e1");
  if (holes > 0) {
    html += '<div style="display:flex; align-items:center; gap:6px; margin:4px 0 3px;"><span style="font-size:0.72rem; color:#f472b6; width:125px;">Hole layout</span>' +
      '<select style="flex:1; font-size:0.74rem; padding:3px 6px;" onchange="setParamFromVisual(\'hole_layout\', this.value)">' +
      '<option value="auto"' + (custom ? '' : ' selected') + '>Auto (evenly spaced)</option><option value="custom"' + (custom ? ' selected' : '') + '>Custom (match existing holes)</option></select></div>';
    if (custom) {
      if (holes > 1) html += slider("Spacing (mm)", "hole_spacing", 5, 150, 0.5, hSpace, "#f472b6");
      html += slider("From pin (mm, 0 = auto)", "hole_offset", 0, 40, 0.5, hOff, "#f472b6");
    }
  }
  card.innerHTML = html;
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
  var SW = 380, SH = type === "tire_wheel" ? 186 : 170, maxR = Math.max(OD / 2 + (type === "gt2" ? 1.6 : 0), bossD / 2);
  var sc = Math.min((SW - 70) / (2 * maxR), (SH - (type === "tire_wheel" ? 62 : 46)) / Htot);
  var cx = SW / 2 - 18, by = SH - (type === "tire_wheel" ? 38 : 22);   // axis x, bed y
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
  if (type === "tire_wheel") {   // how much tire stands proud of the rim's lips (what actually touches the ground)
    var r0 = rimR + lipH, r1 = OD / 2, ty = by + 30, past = r1 - r0, c2 = "#fb923c";
    svg += '<line x1="' + X(r0) + '" y1="' + Y(z0) + '" x2="' + X(r0) + '" y2="' + (ty + 4) + '" stroke="' + c2 + '" stroke-dasharray="2,2"/>' +
           '<line x1="' + X(r1) + '" y1="' + Y(z0) + '" x2="' + X(r1) + '" y2="' + (ty + 4) + '" stroke="' + c2 + '" stroke-dasharray="2,2"/>' +
           '<line x1="' + X(r0) + '" y1="' + ty + '" x2="' + X(r1) + '" y2="' + ty + '" stroke="' + c2 + '" stroke-width="2"/>' +
           '<text x="' + (X(r0) - 4) + '" y="' + (ty + 4) + '" fill="' + c2 + '" font-size="10" font-weight="bold" text-anchor="end" font-family="sans-serif">' + f1(past) + ' mm of tire past the rim</text>';
  }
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
// Same sizing as 01_fasteners.scad. Rows: [major dia, coarse pitch, hex head height, washer t, fender washer t,
// nut across flats, nut height]. Menu sizes plus the extra reference sizes a custom diameter scales from.
var FASTENER_REF = {
  mm: [[1.6, 0.35, 1.1, 0.3, 0.3, 3.2, 1.3], [2, 0.4, 1.4, 0.3, 0.3, 4, 1.6], [2.5, 0.45, 1.7, 0.5, 0.5, 5, 2.0],
       [3, 0.5, 2, 0.5, 0.8, 5.5, 2.4], [4, 0.7, 2.8, 0.8, 1.0, 7, 3.2], [5, 0.8, 3.5, 1.0, 1.2, 8, 4.7], [6, 1, 4, 1.6, 1.6, 10, 5.2],
       [8, 1.25, 5.3, 1.6, 2.0, 13, 6.8], [10, 1.5, 6.4, 2.0, 2.5, 16, 8.4], [12, 1.75, 7.5, 2.5, 3.0, 18, 10.8], [14, 2, 8.8, 2.5, 3.0, 21, 12.8],
       [16, 2, 10, 3.0, 3.0, 24, 14.8], [20, 2.5, 12.5, 3.0, 4.0, 30, 18], [24, 3, 15, 4.0, 5.0, 36, 21.5],
       [30, 3.5, 18.7, 4, 6, 46, 25.6], [36, 4, 22.5, 5, 8, 55, 31], [42, 4.5, 26, 8, 8, 65, 34], [48, 5, 30, 8, 8, 75, 38],
       [56, 5.5, 35, 10, 10, 85, 45], [64, 6, 40, 10, 10, 95, 51]],
  inch: [[1.524, 0.3175, 1.0, 0.5, 0.5, 3.97, 1.19], [2.184, 0.4536, 1.5, 0.5, 0.8, 4.76, 1.59],
         [2.845, 0.635, 2.0, 0.8, 0.8, 6.35, 2.38], [3.505, 0.794, 2.4, 0.8, 0.8, 7.94, 2.78], [4.166, 0.794, 2.8, 1.2, 0.9, 8.73, 3.18],
         [4.826, 1.058, 3.2, 1.2, 1.0, 9.53, 3.18], [6.35, 1.27, 4.4, 1.6, 1.6, 11.11, 5.56], [7.938, 1.411, 5.6, 1.6, 1.6, 12.7, 6.75],
         [9.525, 1.588, 6.4, 1.6, 1.6, 14.29, 8.33], [11.11, 1.814, 7.5, 1.6, 1.6, 17.46, 9.53], [12.7, 1.954, 8.0, 2.4, 2.0, 19.05, 11.11],
         [15.875, 2.309, 9.9, 2.4, 2.4, 23.81, 13.89], [19.05, 2.54, 11.9, 3.0, 2.4, 28.58, 16.27],
         [22.225, 2.822, 14.3, 3.4, 3.0, 33.34, 19.05], [25.4, 3.175, 17.1, 3.4, 3.0, 38.1, 21.8], [31.75, 3.629, 21.4, 4.2, 3.4, 47.6, 27.0],
         [38.1, 4.233, 25.4, 4.2, 4.0, 57.2, 32.5], [50.8, 5.644, 34.9, 5.5, 5.0, 76.2, 43.7], [76.2, 6.35, 51, 7, 7, 114.3, 65.1],
         [101.6, 6.35, 68, 8, 8, 152.4, 86.5]],
  inchNames: {"#4-40": 2.845, "#6-32": 3.505, "#8-32": 4.166, "#10-24": 4.826, "1/4-20": 6.35, "5/16-18": 7.938, "3/8-16": 9.525,
              "7/16-14": 11.11, "1/2-13": 12.7, "5/8-11": 15.875, "3/4-10": 19.05}
};

// Thread size from the settings, like the generator: the size itself, or a custom diameter scaled from the nearest standard
function fastenerSize(vals) {
  var IMPF = vals.unit_system === "imperial", tab = IMPF ? FASTENER_REF.inch : FASTENER_REF.mm;
  var sel = IMPF ? (vals.size_imperial || "1/4-20") : (vals.size || "M8");
  var custom = sel === "custom", D;
  if (custom) D = IMPF ? (parseFloat(vals.custom_diameter_in) || 1) * 25.4 : (parseFloat(vals.custom_diameter) || 30);
  else D = IMPF ? (FASTENER_REF.inchNames[sel] || 6.35) : (parseFloat(String(sel).replace(/^M/i, "")) || 8);
  if (!IMPF && !custom && [3, 4, 5, 6, 8, 10, 12, 14, 16, 20, 24].indexOf(D) < 0) custom = true;   // e.g. "M7" from a link
  D = Math.max(1, Math.min(300, D));
  var near = tab[0];
  tab.forEach(function(r) { if (Math.abs(r[0] - D) < Math.abs(near[0] - D)) near = r; });
  var ks = custom ? D / near[0] : 1, r2 = function(x, s) { return Math.round(x / s) * s; };
  var pIso = custom ? Math.max(0.2, r2(near[1] * ks, 0.01)) : near[1];
  var pPrint = (custom && D < 3) ? Math.max(0.25, r2(D / 3, 0.05)) : D <= 24 ? Math.max(1, Math.round(D * 0.25 * 4) / 4) : r2(2 * pIso, 0.25);
  var cp = parseFloat(vals.custom_pitch) || 0, tpi = parseFloat(vals.custom_tpi) || 0;
  var pAsk = cp > 0 ? cp : (IMPF && tpi > 0) ? 25.4 / tpi : (vals.thread_type === "iso" ? pIso : pPrint);
  var label = custom ? (IMPF ? (Math.round(D / 25.4 * 10000) / 10000) + '" custom' : "Ø" + (Math.round(D * 100) / 100) + " mm custom") : sel;
  return { IMPF: IMPF, custom: custom, D: D, ks: ks, near: near, label: label, pitch: Math.min(pAsk, 0.45 * D), pitchCapped: pAsk > 0.45 * D + 1e-6,
           K: custom ? r2(near[2] * ks, 0.1) : near[2], wT: Math.max(1, (vals.washer_size === "fender" ? near[4] : near[3]) * ks),
           S: custom ? r2(near[5] * ks, 0.1) : near[5], nutH: (parseFloat(vals.nut_height) || 0) > 0 ? parseFloat(vals.nut_height) : (custom ? r2(near[6] * ks, 0.1) : near[6]) };
}

function renderFastener2D(card, vals) {
  card.style.display = "block";
  var FS = fastenerSize(vals), IMPF = FS.IMPF, D = FS.D, spec = FS.label;
  var hType = vals.head_type || "hex";
  var part = vals.part || "both";
  var isRod = part === "rod" || part === "rod_set";
  var upright = vals.bolt_style === "upright";
  var upInfo = upright ? VIS.info("Upright: prints standing on its " + (isRod || hType === "none" ? "end" : "head") + ", in one round piece with 45° thread flanks, so no supports and no seam. It's weakest pulled along its length (the layers run across it): great for big bolts; for small, highly loaded bolts Split & Fold is stronger.") : "";
  var tweak = parseFloat(vals.clearance_tweak) || 0;
  var bed = parseFloat(vals.bed_size) || 256;
  var incTool = Boolean(vals.include_tool === true || String(vals.include_tool) === "true");
  var toolName = (hType === "socket" && !isRod) ? ("Matching " + spec + " Allen Key") : ("Matching " + spec + " Hex Wrench");
  var pitch = FS.pitch, warn = [];
  if (FS.pitchCapped) warn.push("That pitch is too coarse for this diameter; capped at " + VIS.f1(pitch) + " mm.");
  var acorn = vals.nut_style === "acorn" || vals.nut_style === "knurled_acorn";
  var sizeNote = FS.custom ? '<div style="font-size:0.7rem; color:#a5b4fc; margin-bottom:4px;">Custom size: pitch ' + (Math.round(pitch * 100) / 100) + ' mm' +
      (IMPF ? ' (' + (Math.round(25.4 / pitch * 10) / 10) + ' TPI)' : '') + ', head, nut (' + VIS.f1(FS.S) + ' mm across flats), washer and tool scaled ×' +
      (Math.round(FS.ks * 1000) / 1000) + ' from the nearest standard size (Ø' + FS.near[0] + ' mm).' + (vals.thread_type !== "iso" && pitch > 6 ? ' Print threads this coarse get 45° flanks, so the nut prints without supports.' : '') + '</div>' : "";

  var html = "";
  if (isRod) {
    // threaded-end rod: side view, to scale, with the nut(s) drawn on for "Rod + Nut"
    var RL = Math.max(2, parseFloat(vals.rod_length) || 100), both = vals.rod_ends === "both";
    var Dr = (parseFloat(vals.rod_diameter) || 0) > 0 ? parseFloat(vals.rod_diameter) : D;
    var tlAsk = (parseFloat(vals.rod_thread_length) || 0) > 0 ? parseFloat(vals.rod_thread_length) : Math.round(Math.max(1.5 * D, 3 * pitch) * 2) / 2;
    var TLr = Math.min(tlAsk, (RL - 2) / (both ? 2 : 1));
    if (TLr < tlAsk) warn.push("Threads shortened to " + VIS.f1(TLr) + " mm to leave some plain rod.");
    var W = 380, H = 120, cy = 58, x0 = 14, withNut = part === "rod_set";
    var nutLen = withNut ? FS.nutH + (acorn ? Math.max(0.85 * 0.475 * FS.S, 0.6 * D, D / 2 + 1.7) : 0) : 0;
    var span = RL + (withNut ? (acorn ? (nutLen - FS.nutH) : 0) * (both ? 2 : 1) : 0);
    var sc = (W - 2 * x0) / span, maxD = Math.max(Dr, D, withNut ? FS.S : 0);
    sc = Math.min(sc, (H - 44) / maxD);
    var xl = x0 + (withNut && acorn && both ? (nutLen - FS.nutH) * sc : 0), X = function(z) { return xl + z * sc; };
    var svg = VIS.svgOpen(W, H);
    var thr = function(za, zb) {
      var s = '<rect x="' + X(za) + '" y="' + (cy - D / 2 * sc) + '" width="' + (zb - za) * sc + '" height="' + D * sc + '" fill="#059669"/>';
      var st = Math.max(3, pitch * sc);
      for (var x = X(za) + st / 2; x < X(zb) - 1; x += st)
        s += '<line x1="' + x + '" y1="' + (cy - D / 2 * sc) + '" x2="' + (x + st * 0.6) + '" y2="' + (cy + D / 2 * sc) + '" stroke="#a7f3d0" stroke-width="1"/>';
      return s;
    };
    var zp0 = both ? TLr : 0, zp1 = RL - TLr;
    svg += '<rect x="' + X(zp0) + '" y="' + (cy - Dr / 2 * sc) + '" width="' + (zp1 - zp0) * sc + '" height="' + Dr * sc + '" fill="#3b82f6"/>';
    svg += thr(zp1, RL);
    if (both) svg += thr(0, TLr);
    var nutAt = function(zFace, dir) {   // nut sits against the shoulder / end of the thread, dome pointing outward
      var hh = FS.S / 2 * sc, zA = dir > 0 ? zFace : zFace - FS.nutH, s = '<rect x="' + X(zA) + '" y="' + (cy - hh) + '" width="' + FS.nutH * sc + '" height="' + 2 * hh + '" fill="#f59e0b" fill-opacity="0.75" stroke="#fde68a" stroke-width="0.8"/>';
      if (acorn) {
        var dh = (nutLen - FS.nutH) * sc, xb = dir > 0 ? X(zA + FS.nutH) : X(zA);
        s += '<path d="M' + xb + ',' + (cy - hh * 0.95) + ' A' + dh + ',' + (hh * 0.95) + ' 0 0 ' + (dir > 0 ? 1 : 0) + ' ' + xb + ',' + (cy + hh * 0.95) + ' Z" fill="#f59e0b" fill-opacity="0.75" stroke="#fde68a" stroke-width="0.8"/>';
      }
      return s;
    };
    if (withNut) {
      // the nut sits flush with the rod's end (an acorn nut's dome then covers the tip)
      svg += nutAt(RL - FS.nutH, 1);
      if (both) svg += nutAt(FS.nutH, -1);
    }
    var topY = Math.max(12, cy - maxD / 2 * sc - 6);
    svg += VIS.dimH(X(zp1), X(RL), topY, VIS.f1(TLr) + " mm thread", "#6ee7b7");
    if (both) svg += VIS.dimH(X(0), X(TLr), topY, VIS.f1(TLr) + " mm", "#6ee7b7");
    if ((zp1 - zp0) * sc > 60) svg += VIS.dimH(X(zp0), X(zp1), topY, "Ø" + VIS.f1(Dr) + " plain", "#93c5fd");
    svg += VIS.dimH(X(0), X(RL), Math.min(H - 4, cy + maxD / 2 * sc + 14), "Rod " + VIS.f1(RL) + " mm overall", "#fcd34d") + '</svg>';
    if (Dr < D * 0.75) warn.push("The rod is much thinner than its thread, so the thread end is wider than the rod (an upset end).");
    var rw = ((vals.bolt_style || "split") === "split" ? 2 : 1) * Math.max(Dr, D) + ((vals.bolt_style || "split") === "split" ? (parseFloat(vals.hinge_gap) || 2) : 0);
    if (upright) {
      if (RL > 250) warn.push("Standing up, the rod is " + VIS.f1(RL) + " mm tall: check your printer's height.");
      if (RL / Math.min(Dr, D) > 12) warn.push("Standing up it's " + VIS.f1(RL / Math.min(Dr, D)) + "× taller than it is thick: use a brim, or print it lying (Split & Fold).");
    } else if (Math.max(RL, rw) > bed) warn.push("The rod lies " + VIS.f1(RL) + " × " + VIS.f1(rw) + " mm on the plate: " + ((RL + rw) / Math.SQRT2 <= bed ? "it only fits a " + bed + " mm bed turned 45°." : "too big for a " + bed + " mm bed."));
    html += VIS.title(spec + " threaded-end rod — Ø" + VIS.f1(Dr) + " × " + VIS.f1(RL) + " mm, thread on " + (both ? "both ends" : "one end") + (withNut ? ", + " + (acorn ? "acorn" : vals.nut_style || "hex") + " nut" + (both ? "s" : "") : "")) +
      sizeNote + svg + VIS.warn(warn) +
      VIS.info((Dr > D + 0.05 ? "The nut stops at the shoulder where the rod steps down to the thread. " : "") +
               (upright ? "" : (vals.bolt_style || "split") === "split" ? "Split & fold: glue the two halves together; a nut on the thread clamps that end." : "Flat style: prints in one piece with flats top and bottom.")) + upInfo +
      VIS.slider('Rod length (mm)', 'rod_length', 20, 300, 5, RL, '#fcd34d') + VIS.slider('Thread (0 = auto ' + VIS.f1(TLr) + ')', 'rod_thread_length', 0, 80, 1, parseFloat(vals.rod_thread_length) || 0, '#6ee7b7');
  } else if (part === "both" || part === "full_set" || part === "bolt") {
    var inL = parseFloat(vals.inch_length) || 1, inS = parseFloat(vals.inch_shank) || 0;
    var ULset = IMPF ? Math.round(inS * 25.4 * 100) / 100 : Math.max(0, parseFloat(vals.unthreaded_length) || 0);
    var TL = IMPF ? Math.round(Math.max(inL - inS, 0.125) * 25.4 * 100) / 100 : Math.max(1, parseFloat(vals.threaded_length) || 30);
    var wT = Math.round(FS.wT * 10) / 10;
    var nW = (part === "full_set") ? 2 : (parseInt(vals.washers_per_bolt, 10) || 0);
    var addW = Boolean(vals.add_washer_thickness === true || String(vals.add_washer_thickness) === "true");
    var wAdd = addW ? Math.round(nW * wT * 100) / 100 : 0;
    var UL = Math.round((ULset + wAdd) * 100) / 100;
    var total = Math.round((UL + TL) * 100) / 100;
    // head length, same as 01_fasteners.scad
    var K = FS.K;
    var headL = (hType === "none") ? 0 : (hType === "socket") ? D : (hType === "knurled") ? Math.max(5.5, K * 1.35) : K;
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
    // footprint on the plate, as in 01_fasteners.scad: lying down, and two halves side by side when split
    var halfW = hType === "hex" ? FS.S / 2 : hType === "knurled" ? Math.max(12, 2.2 * D) / 2 + 0.5 : hType === "socket" ? 0.75 * D : D / 2;
    var split = (vals.bolt_style || "split") === "split", gap = parseFloat(vals.hinge_gap) || 2;
    var bl = headL + total, bw = split ? 4 * halfW + gap : 2 * halfW;
    var fitsBed = function(a, b) { return Math.max(a, b) <= bed ? 2 : (a + b) / Math.SQRT2 <= bed ? 1 : 0; };
    var hw = hType === "socket" ? 1.5 * D : hType === "knurled" ? Math.max(12, 2.2 * D) + Math.max(1.5, 0.22 * D) : hType === "none" ? D : FS.S / Math.cos(Math.PI / 6);
    var fb = upright ? (hw <= bed ? 2 : 0) : fitsBed(bl, bw);
    if (upright) {
      if (bl > 250) warn.push("Standing up, the bolt is " + VIS.f1(bl) + " mm tall: check your printer's height.");
      if (bl / D > 12) warn.push("Standing up it's " + VIS.f1(bl / D) + "× taller than it is thick: use a brim, or print it lying (Split & Fold).");
      if (!fb) warn.push("The head (" + VIS.f1(hw) + " mm) is wider than a " + bed + " mm bed.");
    } else if (fb < 2) warn.push("The bolt lies " + VIS.f1(bl) + " × " + VIS.f1(bw) + " mm on the plate: " + (fb ? "it only fits a " + bed + " mm bed turned 45°." : "too big for a " + bed + " mm bed.") +
                          (split && fitsBed(bl, 2 * halfW) === 2 ? " Flat-Sided style is half as wide and fits." : ""));

    var wOpts = [0, 1, 2].map(function(n) { return '<option value="' + n + '"' + (n === nW ? ' selected' : '') + '>' + n + (n === 1 ? ' washer' : ' washers') + '</option>'; }).join("");
    html += '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 ' + spec + ' Bolt — ' + (IMPF ? (inL + '" long (' + total + ' mm)' + (inS > 0 ? ', ' + inS + '" smooth' : '')) : (UL + ' unthreaded + ' + TL + ' threaded = ' + total + ' mm')) + ' (' + hType.toUpperCase() + ' head)</strong></div>' + sizeNote + svg + VIS.warn(warn) + upInfo +
      '<div style="display:flex; align-items:center; gap:8px; margin:6px 0 2px; font-size:0.71rem; color:#93c5fd;">' +
      '<select style="width:auto; padding:2px 4px; font-size:0.71rem;" title="' + (part === "full_set" ? 'This set always has 2 washers' : 'Washers per bolt') + '"' + (part === "full_set" ? ' disabled' : '') + ' onchange="setParamFromVisual(\'washers_per_bolt\', this.value)">' + wOpts + '</select>' +
      '<label style="display:flex; align-items:center; gap:5px; cursor:pointer;"><input type="checkbox" ' + (addW ? 'checked' : '') + (nW === 0 ? ' disabled' : '') +
      ' onchange="setParamFromVisual(\'add_washer_thickness\', this.checked ? \'true\' : \'false\')">Add washer thickness to the unthreaded length' + (nW > 0 ? ' (+' + (Math.round(nW * wT * 100) / 100) + ' mm)' : '') + '</label></div>' +
      (IMPF ? (VIS.slider('Length (inch)', 'inch_length', 0.25, 6, 0.125, inL, '#6ee7b7') + VIS.slider('Smooth shank (inch)', 'inch_shank', 0, 3, 0.125, inS, '#93c5fd')) : ('<div style="display:flex; align-items:center; gap:6px; margin:6px 0 4px;"><span style="font-size:0.72rem; color:#93c5fd; width:125px;">Unthreaded: <strong>' + ULset + ' mm</strong>' + (wAdd > 0 ? ' <span style="color:#bfdbfe;">+' + wAdd + '</span>' : '') + '</span><input type="range" min="0" max="60" step="1" value="' + ULset + '" style="flex:1; accent-color:#3b82f6;" oninput="setParamFromVisual(\'unthreaded_length\', this.value)"></div>' +
      '<div style="display:flex; align-items:center; gap:6px; margin-bottom:4px;"><span style="font-size:0.72rem; color:#6ee7b7; width:125px;">Threaded: <strong>' + TL + ' mm</strong></span><input type="range" min="4" max="' + Math.max(100, Math.ceil(TL / 10) * 10) + '" step="1" value="' + TL + '" style="flex:1; accent-color:#10b981;" oninput="setParamFromVisual(\'threaded_length\', this.value)"></div>'));
  } else if (part === "pin_clip" || part === "pin") {
    var G = parseFloat(vals.pin_grip_length) || 20;
    html += '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 ' + spec + ' Axle Pin — Grip Length ' + G + ' mm (head to retainer)</strong></div>' +
      '<div style="display:flex; align-items:center; gap:6px; margin-bottom:4px;"><span style="font-size:0.72rem; color:#93c5fd; width:125px;">Grip Length: <strong>' + G + ' mm</strong></span><input type="range" min="3" max="100" step="1" value="' + G + '" style="flex:1; accent-color:#3b82f6;" oninput="setParamFromVisual(\'pin_grip_length\', this.value)"></div>';
  } else if (part === "nut" && acorn) {
    // acorn nut cross-section, as printed (dome up): thread through the body, then a 45° cone under the dome
    var Rn = D / 2, re = Rn + 0.5, rd = (vals.nut_style === "knurled_acorn" ? Math.max(12, 2.2 * D) / 2 - 0.6 : 0.475 * FS.S) - 0.15;
    var hN = FS.nutH, dhN = Math.max(rd * 0.85, 0.6 * D, re + Math.max(1.2, 0.12 * D)), Wn = 300, Hn = 150;
    var s2 = Math.min((Wn - 60) / (2 * Math.max(rd, FS.S / Math.sqrt(3))), (Hn - 30) / (hN + dhN)), cx = Wn / 2, by = Hn - 14;
    var Xn = function(r) { return cx + r * s2; }, Yn = function(z) { return by - z * s2; };
    var hw = (vals.nut_style === "knurled_acorn" ? rd + 0.6 : FS.S / Math.sqrt(3));
    var svgN = VIS.svgOpen(Wn, Hn, "75%") + '<rect x="' + Xn(-hw) + '" y="' + Yn(hN) + '" width="' + 2 * hw * s2 + '" height="' + hN * s2 + '" fill="#f59e0b"/>' +
      '<path d="M' + Xn(-rd) + ',' + Yn(hN) + ' A' + rd * s2 + ',' + dhN * s2 + ' 0 0 1 ' + Xn(rd) + ',' + Yn(hN) + ' Z" fill="#f59e0b"/>' +
      VIS.poly([[Xn(-Rn), Yn(0)], [Xn(Rn), Yn(0)], [Xn(Rn), Yn(hN)], [Xn(0), Yn(hN + Rn)], [Xn(-Rn), Yn(hN)]], VIS.bg) +
      VIS.bed(Xn(-hw) - 8, Xn(hw) + 8, by) + VIS.dimV(Xn(hw) + 10, Yn(0), Yn(hN), VIS.f1(hN) + " mm thread", "#6ee7b7") +
      VIS.dimV(Xn(-hw) - 10, Yn(0), Yn(hN + dhN), VIS.f1(hN + dhN) + " mm", "#fcd34d", "left") + '</svg>';
    html += VIS.title(spec + " acorn nut — cross-section as printed") + sizeNote + svgN +
      VIS.info("Prints dome-up. The thread runs through the body and a 45° cone closes it under the dome, so nothing inside needs supports. The bolt end has to stop within the " + VIS.f1(hN) + " mm of thread.");
  } else {
    html += '<div style="margin-bottom:5px; color:#60a5fa;"><strong>📐 ' + spec + ' Fastener Parts</strong></div>' + sizeNote;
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
  if (cType === "worm_band" && vals.worm_fastener_type === "ratchet_zip") {
    extraControls += '<div style="margin-top:6px; padding:5px 8px; background:rgba(30,41,59,0.9); border-left:3px solid #10b981; border-radius:4px; font-size:0.7rem; color:#d1fae5;">' +
      '🔁 <strong>Spiral ratchet band:</strong> the band winds about 1¼ turns; the outer layer\'s teeth mesh with the inner layer\'s (printed already engaged). ' +
      'Spring it open around the part, <strong>squeeze the two tabs</strong> to tighten (it clicks), <strong>lift the outer tip</strong> to release. Band tension keeps the teeth locked. Best in PETG or nylon.</div>';
  }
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
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.bracket_type || "l_ribbed", L1 = Math.max(15, n("arm_x", 50)), L2 = Math.max(15, n("arm_y", 50)), W = Math.max(10, n("width", 25)), T = Math.max(2, n("thick", 4));
  var HD = n("hole_diam", 5.2), per = Math.round(n("holes_per_arm", 2)), slot = vals.hole_shape === "slotted" ? HD * 1.8 : 0, csk = HD * 1.95;
  var ribs = type === "l_ribbed" ? (vals.gusset_style || "both") : "none", RT = Math.max(2.8, T * 0.75);
  // hole centers along one arm [distance, sideways], the same rule as arm_holes() in 08_brackets_joinery.scad
  var holes = function(from, to) {
    var us = Math.max(8, to - from - 6), fs = per === 1 ? [0.55] : per === 2 ? [0.30, 0.75] : per === 3 ? [0.22, 0.52, 0.82] : [0.32, 0.76], out = [];
    var pair = Math.min(W * 0.24, Math.max(0, W / 2 - (ribs === "both" ? RT : 0) - csk / 2 - 0.3)), ry = (W / 2 + RT / 2) / 2;
    fs.forEach(function(f, i) {
      (ribs === "center" ? (per === 4 ? [-ry, ry] : [i % 2 ? ry : -ry]) : per === 4 ? [-pair, pair] : [0]).forEach(function(y) { out.push([from + us * f, y]); });
    });
    return out;
  };
  var SW = 380, SH = 190, svg = VIS.svgOpen(SW, SH), title, sc, ox, oy;
  var hole = function(x, y, alongY) {      // screen position of the hole center
    var w = (HD + (alongY ? 0 : slot)) * sc, h = (HD + (alongY ? slot : 0)) * sc, W2 = w + (csk - HD) * sc, H2 = h + (csk - HD) * sc;
    var rr = function(ww, hh, fill) { return '<rect x="' + (x - ww / 2).toFixed(1) + '" y="' + (y - hh / 2).toFixed(1) + '" width="' + ww.toFixed(1) + '" height="' + hh.toFixed(1) + '" rx="' + (Math.min(ww, hh) / 2).toFixed(1) + '" fill="' + fill + '"/>'; };
    return rr(W2, H2, "#475569") + rr(w, h, VIS.hole);
  };
  var rect = function(x, y, w, h, fill) { return '<rect x="' + x.toFixed(1) + '" y="' + y.toFixed(1) + '" width="' + w.toFixed(1) + '" height="' + h.toFixed(1) + '" rx="2" fill="' + fill + '"/>'; };
  if (type === "l_ribbed" || type === "extrusion_gusset") {
    // left: from the side. right: looking straight at arm 1.
    title = type === "l_ribbed" ? "L-bracket — side view, and arm 1 from above" : "Extrusion gusset — side view, and the face against profile 1";
    sc = Math.min((SW - 115) / (2 * L1), (SH - 45) / Math.max(L2, W)); ox = 45; oy = SH - 22;
    if (type === "extrusion_gusset") svg += VIS.poly([[ox, oy], [ox + L1 * sc, oy], [ox + L1 * sc, oy - T * sc], [ox + T * sc, oy - L2 * sc], [ox, oy - L2 * sc]], VIS.body);
    else {
      if (ribs !== "none") svg += VIS.poly([[ox + T * sc, oy - T * sc], [ox + (L1 - 2) * sc, oy - T * sc], [ox + T * sc, oy - (L2 - 2) * sc]], "#475569");
      svg += rect(ox, oy - T * sc, L1 * sc, T * sc, VIS.body) + rect(ox, oy - L2 * sc, T * sc, L2 * sc, VIS.body);
    }
    var bx = ox + L1 * sc + 35, by = oy - W / 2 * sc;
    svg += rect(bx, oy - W * sc, L1 * sc, W * sc, VIS.body);
    if (type === "extrusion_gusset") { svg += rect(bx + L1 * 0.2 * sc, by - (W >= 35 ? 3.9 : 2.9) * sc, L1 * 0.6 * sc, (W >= 35 ? 7.8 : 5.8) * sc, VIS.body2); per = 1; slot = 0; csk = HD; svg += hole(bx + L1 * 0.55 * sc, by); }
    else {
      svg += rect(bx, oy - W * sc, T * sc, W * sc, VIS.body2);
      (ribs === "both" ? [-W / 2 + RT / 2, W / 2 - RT / 2] : ribs === "center" ? [0] : []).forEach(function(y) { svg += rect(bx, by - (y + RT / 2) * sc, (L1 - 2) * sc, RT * sc, VIS.body2); });
      holes(T, L1).forEach(function(h) { svg += hole(bx + h[0] * sc, by - h[1] * sc); });
    }
    svg += VIS.dimH(ox, ox + L1 * sc, SH - 9, VIS.f1(L1) + " mm", "#93c5fd") + VIS.dimV(ox - 10, oy - L2 * sc, oy, VIS.f1(L2), "#6ee7b7", "left") + VIS.dimV(bx + L1 * sc + 8, oy - W * sc, oy, VIS.f1(W), "#fcd34d");
  } else {
    var isT = type === "t_plate", x0 = isT ? -L1 : 0, y0 = isT ? -W / 2 : 0, y1 = isT ? W / 2 + L2 : (type === "corner_3way" ? L1 : L2);
    title = isT ? "T-plate — from above" : type === "corner_3way" ? "3-way corner — floor plate from above" : "Flat L-bracket — from above";
    sc = Math.min((SW - 90) / (L1 - x0), (SH - 45) / (y1 - y0)); ox = (SW - (L1 - x0) * sc) / 2 - x0 * sc; oy = SH - 24 + y0 * sc;
    var P = function(x, y, w, h, f) { return rect(ox + x * sc, oy - (y + h) * sc, w * sc, h * sc, f); };
    if (isT) {
      svg += P(-L1, -W / 2, 2 * L1, W, VIS.body) + P(-W / 2, 0, W, W / 2 + L2, VIS.body);
      holes(W / 2, L1).forEach(function(h) { svg += hole(ox + h[0] * sc, oy - h[1] * sc) + hole(ox - h[0] * sc, oy - h[1] * sc); });
      holes(W / 2, W / 2 + L2).forEach(function(h) { svg += hole(ox + h[1] * sc, oy - h[0] * sc, true); });
    } else {
      svg += P(0, 0, L1, W, VIS.body) + P(0, 0, W, y1, VIS.body);
      if (type === "corner_3way") svg += P(0, 0, T, W, VIS.body2) + P(0, 0, W, T, VIS.body2);
      var f1 = Math.min(W, L1 * 0.4), f2 = type === "corner_3way" ? f1 : Math.min(W, L2 * 0.4);
      holes(f1, L1).forEach(function(h) { svg += hole(ox + h[0] * sc, oy - (W / 2 + h[1]) * sc); });
      holes(f2, y1).forEach(function(h) { svg += hole(ox + (W / 2 + h[1]) * sc, oy - h[0] * sc, true); });
    }
    var style = vals.inside_corner_style || "triangled", web = Math.min(n("corner_web_size", 10), Math.min(L1, L2) - W * 0.6);
    if (type !== "corner_3way" && style !== "squared" && web > 0) (isT ? [-1, 1] : [1]).forEach(function(sd) {
      var cx = isT ? sd * W / 2 : W, cy = isT ? W / 2 : W;
      svg += '<path d="M' + (ox + cx * sc).toFixed(1) + ',' + (oy - cy * sc).toFixed(1) + ' L' + (ox + (cx + sd * web) * sc).toFixed(1) + ',' + (oy - cy * sc).toFixed(1) +
        (style === "rounded" ? ' A' + (web * sc).toFixed(1) + ',' + (web * sc).toFixed(1) + ' 0 0 ' + (sd > 0 ? 1 : 0) + ' ' : ' L') + (ox + cx * sc).toFixed(1) + ',' + (oy - (cy + web) * sc).toFixed(1) + ' Z" fill="' + VIS.body + '"/>';
    });
    svg += VIS.dimH(ox + x0 * sc, ox + L1 * sc, SH - 9, VIS.f1(L1 - x0) + " mm", "#93c5fd") + VIS.dimV(ox + x0 * sc - 10, oy - y1 * sc, oy - y0 * sc, VIS.f1(y1 - y0), "#6ee7b7", "left") +
      VIS.dimV(ox + L1 * sc + 8, oy - (y0 + W) * sc, oy - y0 * sc, VIS.f1(W), "#fcd34d");
  }
  svg += '</svg>';
  var arms = type === "t_plate" ? 3 : type === "corner_3way" ? 4 : 2;
  card.innerHTML = VIS.title(title) + svg +
    VIS.info(type === "extrusion_gusset" ? "One bolt per side. The raised strips sit in the profile's slots and keep the joint square." :
      arms * per + (slot ? " slots" : " screw holes") + ", Ø" + VIS.f1(HD) + " mm: " + per + " on each of " + arms + (type === "corner_3way" ? " faces (two on the floor, two up the post, " + VIS.f1(L2) + " mm tall)." : " arms.")) +
    VIS.slider(type === "t_plate" ? "Each side (mm)" : "Arm 1 (mm)", "arm_x", 20, 140, 1, L1, "#93c5fd") + VIS.slider(type === "t_plate" ? "Stem (mm)" : type === "corner_3way" ? "Post height (mm)" : "Arm 2 (mm)", "arm_y", 20, 140, 1, L2, "#6ee7b7") + VIS.slider("Width (mm)", "width", 12, 70, 1, W, "#fcd34d");
}

function renderKnob2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var type = vals.knob_type || "cabinet_knob", IMP = vals.unit_system === "imperial";
  var SW = 380, SH = 190, svg = VIS.svgOpen(SW, SH), info = "", sliders = "", warn = [];
  var wood = "#a16207", part = "#3b82f6", metal = "#cbd5e1";
  if (type === "cabinet_knob" || type === "bar_pull") {
    // Same arithmetic as the generator, so the numbers match the [SPEC] line.
    var MACH = { "M3": [3, 2.6, 4.0, 5.7], "M4": [4, 3.4, 5.6, 8.1], "M5": [5, 4.3, 6.4, 9.5], "#6-32": [3.51, 2.9, 4.4, 6.4], "#8-32": [4.17, 3.5, 5.3, 6.4], "#10-24": [4.83, 4.0, 6.0, 7.9] };
    var PRN = { "M6": [6, "6.5 mm"], "M8": [8, "8.5 mm"], "M10": [10, "10.5 mm"], "1/4-20": [6.35, "17/64\""], "5/16-18": [7.94, "11/32\""], "3/8-16": [9.53, "13/32\""] };
    var printed = vals.mount_style !== "machine_screw", heat = vals.screw_anchor === "heat_set";
    var spec = printed ? (IMP ? (vals.printed_imperial || "5/16-18") : (vals.printed_metric || "M8")) : (IMP ? (vals.cab_imperial || "#8-32") : (vals.cab_metric || "M4"));
    var row = printed ? (PRN[spec] || PRN.M8) : (MACH[spec] || MACH.M4), SD = row[0];
    var T = Math.max(3, n("face_thickness", 19)), knob = type === "cabinet_knob";
    var CKD = Math.max(n("knob_dia", 32), 16), CKH = Math.max(n("knob_height", 28), 14);
    var GAP = Math.max(n("pull_gap", 25), 12), BT = Math.max(n("pull_thick", 6), 6), BW = Math.max(n("pull_width", 14), Math.max(SD + 7, 11));
    var avail = knob ? CKH - 3 : GAP + BT - 2.5;
    var eMin = printed ? Math.max(1.5 * SD, 10) : heat ? row[3] + 1 : Math.max(2 * SD, 7);
    var need = T + Math.min(eMin, avail - 1), L, Ltxt;
    if (printed) { L = Math.ceil(need * 2) / 2; Ltxt = L + " mm"; }
    else if (IMP) {
      var IL = [[9.525, "3/8\""], [12.7, "1/2\""], [15.875, "5/8\""], [19.05, "3/4\""], [22.225, "7/8\""], [25.4, "1\""], [31.75, "1-1/4\""], [38.1, "1-1/2\""], [44.45, "1-3/4\""], [50.8, "2\""], [57.15, "2-1/4\""], [63.5, "2-1/2\""], [76.2, "3\""]];
      var hit = IL.find(function(r) { return r[0] >= need - 0.01; }) || IL[IL.length - 1]; L = hit[0]; Ltxt = hit[1];
    } else {
      var ML = [6, 8, 10, 12, 14, 16, 20, 25, 30, 35, 40, 45, 50, 55, 60, 70, 80];
      L = ML.find(function(l) { return l >= need - 0.01; }) || 80; Ltxt = L + " mm";
    }
    var eng = L - T, depth = knob ? CKH : GAP + BT, headW = printed ? 4 : 2.5, headD = printed ? SD * 2.2 + 5 : SD * 1.9;
    var span = headW + T + depth + 6, tall = knob ? Math.max(CKD, headD) : Math.max(BW + 6, headD);
    var sc = Math.min((SW - 50) / span, (SH - 60) / tall), x0 = 25 + headW * sc, cy = SH / 2 + 8;
    var X = function(x) { return x0 + x * sc; }, Y = function(y) { return cy - y * sc; };
    // drawer face
    svg += '<rect x="' + X(0) + '" y="12" width="' + T * sc + '" height="' + (SH - 24) + '" fill="' + wood + '" opacity="0.75"/>' + VIS.text(X(T / 2), 24, "drawer face", "#fde68a", "middle", 9);
    if (knob) {
      var RC = CKD / 2, RB = Math.max(SD / 2 + 4.5, CKD * 0.3), RN = Math.max(SD / 2 + 3.2, RB * 0.82), band = Math.max(3, CKH * 0.16), zf = CKH - band, zn = Math.max(2.5, zf - (RC - RN));
      var pr = [[0, RB], [zn, RN], [zf, RC], [CKH, RC], [CKH, -RC], [zf, -RC], [zn, -RN], [0, -RB]];
      svg += VIS.poly(pr.map(function(p) { return [X(T + p[0]), Y(p[1])]; }), part);
    } else {
      svg += '<rect x="' + X(T) + '" y="' + Y(Math.max(SD + 7, 11) / 2) + '" width="' + GAP * sc + '" height="' + Math.max(SD + 7, 11) * sc + '" fill="' + part + '"/>';
      svg += '<rect x="' + X(T + GAP) + '" y="' + Y(BW / 2 + 3) + '" width="' + BT * sc + '" height="' + (BW + 6) * sc + '" rx="' + 2 * sc + '" fill="' + part + '"/>';
      svg += VIS.text(X(T + GAP + BT / 2), Y(BW / 2 + 3) - 4, "bar", "#bfdbfe", "middle", 9);
    }
    // hole in the knob / post, then the screw
    var hd = Math.min(eng + 1.5, avail);
    svg += '<rect x="' + X(T) + '" y="' + Y(SD / 2 + 0.4) + '" width="' + hd * sc + '" height="' + (SD + 0.8) * sc + '" fill="' + VIS.bg + '" opacity="0.7"/>';
    if (heat) svg += '<rect x="' + X(T) + '" y="' + Y(row[2] / 2) + '" width="' + row[3] * sc + '" height="' + row[2] * sc + '" fill="#b45309"/>';
    svg += '<rect x="' + X(-headW) + '" y="' + Y(headD / 2) + '" width="' + headW * sc + '" height="' + headD * sc + '" fill="' + (printed ? "#22c55e" : metal) + '"/>';
    svg += '<rect x="' + X(0) + '" y="' + Y(SD / 2) + '" width="' + L * sc + '" height="' + SD * sc + '" fill="' + (printed ? "#22c55e" : metal) + '" opacity="0.9"/>';
    for (var z = 1; z < L - 0.5; z += 1.6) svg += '<line x1="' + X(z) + '" y1="' + Y(SD / 2) + '" x2="' + X(z + 0.8) + '" y2="' + Y(-SD / 2) + '" stroke="#475569" stroke-width="0.6"/>';
    svg += VIS.dimH(X(-headW), X(L), SH - 10, "screw " + Ltxt, "#fcd34d");
    svg += VIS.dimH(X(T), X(L), Y(headD / 2) - 4 > 30 ? 36 : 44, Math.round(eng * 10) / 10 + " mm grip", "#86efac");
    info = (printed ? "Printed " + spec + " screw, " + Ltxt + ", knurled head: hand-tighten from inside the drawer. Drill " + row[1] + "." :
            "Buy " + spec + " × " + Ltxt + " pan-head machine screws" + (heat ? " and " + spec + " heat-set inserts." : "; the screw cuts its own thread in the plastic.")) +
           " " + T + " mm face + " + Math.round(eng * 10) / 10 + " mm into the " + (knob ? "knob." : "posts.");
    if (eMin > avail - 1) warn.push("Only " + Math.round(eng * 10) / 10 + " mm of thread engages (want " + Math.round(eMin) + "). Make the " + (knob ? "knob taller." : "finger gap bigger."));
    if (!printed && eng + 0.5 > avail) warn.push("The next standard length (" + Ltxt + ") is too long here. Add a washer under the head, or make it taller.");
    sliders = VIS.slider("Face thickness (mm)", "face_thickness", 6, 40, 0.1, T, "#fde68a") +
      (knob ? VIS.slider("Knob height (mm)", "knob_height", 14, 50, 1, CKH, "#93c5fd") + VIS.slider("Knob Ø (mm)", "knob_dia", 16, 60, 1, CKD, "#93c5fd")
            : VIS.slider("Finger gap (mm)", "pull_gap", 12, 45, 1, GAP, "#93c5fd") + VIS.slider("Hole spacing (mm)", "pull_cc", 32, 320, 0.1, n("pull_cc", 96), "#93c5fd"));
    card.innerHTML = VIS.title((knob ? "Cabinet knob" : "Bar pull") + " — side cross-section through the drawer face") + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) + sliders;
    return;
  }
  if (type === "shaft_knob") {
    var st = vals.shaft_type || "d6", round = st === "round6" || st === "round635";
    var sd = st === "custom_d" ? n("custom_shaft_d", 6.35) : (st === "d635" || st === "round635") ? 6.35 : 6;
    var fl = st === "custom_d" ? Math.min(n("custom_shaft_flat", 4.6), sd - 0.3) : st === "d635" ? 4.8 : 4.5;
    var scs = 9, cx = 95, cyy = SH / 2;
    var sfa = round ? 0 : n("shaft_flat_angle", 0);   // the flat turns clockwise from the pointer (pointer = right)
    svg += '<g transform="rotate(' + sfa + ' ' + cx + ' ' + cyy + ')"><circle cx="' + cx + '" cy="' + cyy + '" r="' + (sd / 2 * scs) + '" fill="' + metal + '"/>';
    if (!round) svg += '<rect x="' + (cx + (fl - sd / 2) * scs) + '" y="' + (cyy - sd / 2 * scs - 1) + '" width="' + (sd * scs) + '" height="' + (sd * scs + 2) + '" fill="' + VIS.bg + '"/>';
    svg += '</g><polygon points="' + (cx + sd / 2 * scs + 22) + ',' + cyy + ' ' + (cx + sd / 2 * scs + 12) + ',' + (cyy - 5) + ' ' + (cx + sd / 2 * scs + 12) + ',' + (cyy + 5) + '" fill="#ef4444"/>';
    svg += VIS.dimH(cx - sd / 2 * scs, cx + sd / 2 * scs, cyy - sd / 2 * scs - 10, "Ø" + sd, "#fcd34d");
    if (!round) svg += VIS.dimH(cx - sd / 2 * scs, cx + (fl - sd / 2) * scs, cyy + sd / 2 * scs + 18, fl + " across flat", "#86efac");
    svg += VIS.text(cx, SH - 8, "shaft end view (measure these)", "#94a3b8", "middle", 9);
    var app = vals.shaft_knob_style === "appliance", D = Math.max(n("shaft_knob_dia", 20), app ? 25 : 12), H = Math.max(n("shaft_knob_h", 15), app ? 12 : 8), dep = Math.min(n("shaft_depth", 10), H - 2);
    var s2 = Math.min(150 / D, (SH - 40) / H), bx = 270, by = SH - 20;
    if (app) {
      var hub = Math.max(sd + 6, D * 0.42);
      svg += '<rect x="' + (bx - D / 2 * s2) + '" y="' + (by - 4 * s2) + '" width="' + D * s2 + '" height="' + 4 * s2 + '" fill="' + part + '"/>';
      svg += '<rect x="' + (bx - (D - 4) / 2 * s2) + '" y="' + (by - H * s2) + '" width="' + (D - 4) * s2 + '" height="' + (H - 4) * s2 + '" rx="' + 3 * s2 + '" fill="' + part + '" opacity="0.85"/>';
    } else svg += '<rect x="' + (bx - D / 2 * s2) + '" y="' + (by - H * s2) + '" width="' + D * s2 + '" height="' + H * s2 + '" rx="' + 0.8 * s2 + '" fill="' + part + '"/>';
    svg += '<rect x="' + (bx - sd / 2 * s2) + '" y="' + (by - dep * s2) + '" width="' + sd * s2 + '" height="' + dep * s2 + '" fill="' + VIS.bg + '"/>';
    svg += VIS.dimV(bx + D / 2 * s2 + 8, by, by - dep * s2, dep + " deep", "#86efac") + VIS.bed(bx - D / 2 * s2 - 6, bx + D / 2 * s2 + 6, by);
    info = (app ? "Appliance knob" : "Shaft knob") + " for a " + sd + " mm " + (round ? "round shaft (set screw holds it)." : "D-shaft. Measure the round side and across the flat with calipers; choose \"Custom D-Shaft\" if yours doesn't match.");
    if (app && dep < 12) warn.push("Appliance shafts usually need 12–18 mm of grip.");
    sliders = (round ? "" : VIS.slider("Flat angle, clockwise from the pointer (°)", "shaft_flat_angle", 0, 359, 1, n("shaft_flat_angle", 0), "#fcd34d")) +
      (st === "custom_d" ? VIS.slider("Shaft Ø (mm)", "custom_shaft_d", 3, 12, 0.05, sd, "#fcd34d") + VIS.slider("Across flat (mm)", "custom_shaft_flat", 2, 12, 0.05, fl, "#86efac") : "") +
      VIS.slider("Shaft depth (mm)", "shaft_depth", 6, 25, 1, dep, "#86efac") + VIS.slider("Knob Ø (mm)", "shaft_knob_dia", 12, 60, 1, D, "#93c5fd");
    card.innerHTML = VIS.title("Shaft knob — shaft end view and side cross-section") + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) + sliders;
    return;
  }
  if (type === "cup_pull") {
    var cw = n("cup_width", 76), cd = n("cup_depth", 18), co = n("cup_open", 20), wl = 2.4, A = cw / 2 + wl, Dd = cd + wl, top = co + Dd, W = 2 * A + 24, Hh = top + 5;
    var s3 = Math.min((SW - 40) / W, (SH - 40) / Hh), cx3 = SW / 2, by3 = SH - 18;
    svg += '<rect x="' + (cx3 - W / 2 * s3) + '" y="' + (by3 - Hh * s3) + '" width="' + W * s3 + '" height="' + Hh * s3 + '" rx="' + 4 * s3 + '" fill="' + part + '" opacity="0.6"/>';
    svg += '<rect x="' + (cx3 - A * s3) + '" y="' + (by3 - top * s3) + '" width="' + 2 * A * s3 + '" height="' + top * s3 + '" fill="' + part + '"/>';
    svg += '<rect x="' + (cx3 - cw / 2 * s3) + '" y="' + (by3 - co * s3) + '" width="' + cw * s3 + '" height="' + co * s3 + '" fill="' + VIS.bg + '"/>';
    [-1, 1].forEach(function(sx) { svg += '<circle cx="' + (cx3 + sx * (A + 6) * s3) + '" cy="' + (by3 - Hh / 2 * s3) + '" r="' + 2.2 * s3 + '" fill="' + VIS.bg + '"/>'; });
    svg += VIS.dimH(cx3 - cw / 2 * s3, cx3 + cw / 2 * s3, by3 - co * s3 - 6, cw + " mm opening", "#fcd34d") + VIS.bed(cx3 - W / 2 * s3 - 6, cx3 + W / 2 * s3 + 6, by3);
    info = "Cup pull, front view as it prints (standing on its open edge, no supports). Two countersunk wood screws go in from the front.";
    sliders = VIS.slider("Opening width (mm)", "cup_width", 40, 140, 1, cw, "#fcd34d");
    card.innerHTML = VIS.title("Cup pull — front view") + svg + '</svg>' + VIS.info(info) + sliders;
    return;
  }
  // ---- clamping knobs and the U-handle
  var NUTS = { "M3": [3, 5.5, 2.4], "M4": [4, 7, 3.2], "M5": [5, 8, 4.7], "M6": [6, 10, 5.2], "M8": [8, 13, 6.8], "M10": [10, 16, 8.4], "M12": [12, 18, 10.8],
    "#6-32": [3.5, 7.94, 2.78], "#8-32": [4.17, 8.73, 3.18], "#10-24": [4.83, 9.53, 3.18], "1/4-20": [6.35, 11.11, 5.56], "5/16-18": [7.94, 12.7, 6.75], "3/8-16": [9.53, 14.29, 8.33], "1/2-13": [12.7, 19.05, 11.11] };
  var spec2 = IMP ? (vals.imperial_spec || "1/4-20") : (vals.metric_spec || "M6"), NR = NUTS[spec2] || NUTS.M6;
  var nd = NR[0], naf = NR[1] + 0.2, nh = NR[2] + 0.6;
  var OD = Math.max(20, n("outer_size", 40)), gh = n("grip_h", 14);
  if (type === "u_handle") {
    var span = Math.max(50, OD), bd = Math.max(12, gh), ch = Math.max(28, span * 0.35), pt = n("panel_thickness", 6), padW = bd * 1.5;
    var tot = span + padW, sc = Math.min((SW - 70) / tot, (SH - 50) / (ch + bd / 2 + pt + 6)), cx = SW / 2, py = SH - 24 - pt * sc;
    var X = function(x) { return cx + x * sc; }, Y = function(y) { return py - y * sc; };
    // panel the handle mounts to
    svg += '<rect x="' + X(-tot / 2 - 8) + '" y="' + Y(0) + '" width="' + (tot + 16) * sc + '" height="' + pt * sc + '" fill="' + wood + '" opacity="0.7"/>' + VIS.text(X(-tot / 2 - 6), Y(0) + pt * sc / 2 + 3, "panel " + pt + " mm", "#fde68a", "start", 9);
    // handle (top view as printed = side view in use): bar, legs, flat pads
    svg += '<rect x="' + X(-span / 2 - bd / 2) + '" y="' + Y(ch + bd / 2) + '" width="' + (span + bd) * sc + '" height="' + bd * sc + '" rx="' + bd / 2 * sc + '" fill="' + part + '"/>';
    [-1, 1].forEach(function(sd) {
      svg += '<rect x="' + X(sd * span / 2 - bd * 0.62) + '" y="' + Y(ch) + '" width="' + bd * 1.25 * sc + '" height="' + ch * sc + '" fill="' + part + '"/>';
      svg += '<rect x="' + X(sd * span / 2 - padW / 2) + '" y="' + Y(5) + '" width="' + padW * sc + '" height="' + 5 * sc + '" rx="2" fill="#60a5fa"/>';
      // bolt bore and the counterbore for the head (head sits 12 mm up the leg)
      svg += '<rect x="' + X(sd * span / 2 - (nd + 0.4) / 2) + '" y="' + Y(12) + '" width="' + (nd + 0.4) * sc + '" height="' + 12 * sc + '" fill="' + VIS.bg + '"/>';
      svg += '<rect x="' + X(sd * span / 2 - naf * 0.62) + '" y="' + Y(ch) + '" width="' + naf * 1.25 * sc + '" height="' + (ch - 12) * sc + '" fill="' + VIS.bg + '" opacity="0.85"/>';
      // the bolt
      svg += '<rect x="' + X(sd * span / 2 - nd / 2) + '" y="' + Y(12) + '" width="' + nd * sc + '" height="' + (12 + pt + nh + 2) * sc + '" fill="' + metal + '" opacity="0.9"/>';
      svg += '<rect x="' + X(sd * span / 2 - naf / 2) + '" y="' + Y(-pt) + '" width="' + naf * sc + '" height="' + nh * sc + '" fill="#94a3b8"/>';
    });
    svg += VIS.dimH(X(-span / 2), X(span / 2), Y(ch + bd / 2) - 8, span + " mm hole spacing", "#fcd34d");
    var room = ch - bd / 2, gapX = span - bd * 1.25;
    svg += VIS.dimV(X(0), Y(0), Y(room), Math.round(room) + " mm finger room", "#86efac");
    info = "Heavy-duty U-handle, side view in use (prints lying flat). Flat pads sit on the panel; " + spec2 + " bolts go in from the top of each leg, through the " + pt + " mm panel, into a nut behind it.";
    if (gapX < 35) warn.push("Only " + Math.round(gapX) + " mm between the legs: room for one or two fingers. Make the hole spacing bigger for a full hand (about 90 mm, more with gloves).");
    if (room < 20) warn.push("Only " + Math.round(room) + " mm of finger room. Use a bigger hole spacing (the handle gets taller with it).");
    sliders = VIS.slider("Hole spacing (mm)", "outer_size", 50, 200, 1, span, "#fcd34d") + VIS.slider("Bar thickness (mm)", "grip_h", 10, 30, 1, gh, "#93c5fd") + VIS.slider("Panel (mm)", "panel_thickness", 1, 40, 0.5, pt, "#fde68a");
    card.innerHTML = VIS.title("U-handle — side view with bolts through the panel") + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) + sliders;
    return;
  }
  // star / thumbwheel / wing: top view (left) and side cross-section (right)
  var lobes = parseInt(vals.lobes) || 5, colH = n("collar_h", 8), mode = vals.insert_mode || "hex_trap_top", H = colH + gh;
  var tcx = 95, tcy = SH / 2, ts = Math.min(150 / OD, 140 / OD);
  if (type === "star_knob") {
    var lr = OD * 0.16, rr = OD / 2 - lr, pts2 = [];
    for (var a = 0; a < 360; a += 3) {
      var best = rr * 0.82;
      for (var i = 0; i < lobes; i++) { var la = i * 360 / lobes, d = (a - la) * Math.PI / 180; var px = rr * Math.cos(d), py2 = rr * Math.sin(d), disc = lr * lr - py2 * py2; if (disc >= 0) best = Math.max(best, px + Math.sqrt(disc)); }
      pts2.push([tcx + best * ts * Math.cos(a * Math.PI / 180), tcy - best * ts * Math.sin(a * Math.PI / 180)]);
    }
    svg += VIS.poly(pts2, part);
  } else if (type === "knurled_wheel") {
    svg += '<circle cx="' + tcx + '" cy="' + tcy + '" r="' + OD / 2 * ts + '" fill="' + part + '"/>';
    for (var k = 0; k < 360; k += 12) svg += '<circle cx="' + (tcx + OD / 2 * ts * Math.cos(k * Math.PI / 180)) + '" cy="' + (tcy + OD / 2 * ts * Math.sin(k * Math.PI / 180)) + '" r="' + ts + '" fill="' + part + '"/>';
  } else {
    var ww = Math.max(12, naf * 1.25);
    svg += '<rect x="' + (tcx - OD / 2 * ts) + '" y="' + (tcy - ww / 2 * ts) + '" width="' + OD * ts + '" height="' + ww * ts + '" rx="' + 4 * ts + '" fill="' + part + '"/><circle cx="' + tcx + '" cy="' + tcy + '" r="' + Math.max(naf * 0.75, 8) * ts + '" fill="' + part + '"/>';
  }
  if (mode === "printed_threads") svg += '<circle cx="' + tcx + '" cy="' + tcy + '" r="' + nd / 2 * ts + '" fill="' + VIS.bg + '"/>';
  else svg += VIS.poly([0, 60, 120, 180, 240, 300].map(function(a) { return [tcx + naf / Math.sqrt(3) * ts * Math.cos(a * Math.PI / 180), tcy + naf / Math.sqrt(3) * ts * Math.sin(a * Math.PI / 180)]; }), VIS.bg);
  svg += VIS.text(tcx, SH - 6, "top view", "#94a3b8", "middle", 9) + VIS.dimH(tcx - OD / 2 * ts, tcx + OD / 2 * ts, 12, "Ø" + OD, "#fcd34d");
  // side cross-section
  var ss = Math.min(150 / OD, (SH - 40) / H), bx = 285, by = SH - 18, colW = type === "t_wing_knob" ? Math.max(naf * 1.5, 16) : Math.max(naf * 1.45, OD * 0.45);
  if (colH > 0) svg += '<rect x="' + (bx - colW / 2 * ss) + '" y="' + (by - colH * ss) + '" width="' + colW * ss + '" height="' + colH * ss + '" fill="' + part + '" opacity="0.85"/>';
  svg += '<rect x="' + (bx - OD / 2 * ss) + '" y="' + (by - H * ss) + '" width="' + OD * ss + '" height="' + gh * ss + '" fill="' + part + '"/>';
  svg += '<rect x="' + (bx - (nd + 0.4) / 2 * ss) + '" y="' + (by - H * ss) + '" width="' + (nd + 0.4) * ss + '" height="' + H * ss + '" fill="' + VIS.bg + '"/>';
  if (mode !== "printed_threads") {
    var top = mode === "hex_trap_top";
    svg += '<rect x="' + (bx - naf / 2 * ss) + '" y="' + (top ? by - H * ss : by - nh * ss) + '" width="' + naf * ss + '" height="' + nh * ss + '" fill="#94a3b8"/>' + VIS.text(bx + naf / 2 * ss + 4, (top ? by - H * ss + nh * ss / 2 : by - nh * ss / 2) + 3, "nut", "#cbd5e1", "start", 9);
  }
  svg += VIS.bed(bx - OD / 2 * ss - 6, bx + OD / 2 * ss + 6, by) + VIS.dimV(bx - OD / 2 * ss - 8, by, by - H * ss, H + " mm", "#93c5fd", "left") + VIS.text(bx, SH - 4, "side cross-section", "#94a3b8", "middle", 9);
  info = (type === "star_knob" ? lobes + "-lobe star knob" : type === "knurled_wheel" ? "Knurled thumbwheel" : "Wing knob") + " for " + spec2 + ": " +
    (mode === "printed_threads" ? "threads printed inside the knob." : "press a " + spec2 + " nut (or a hex bolt head) into the " + (mode === "hex_trap_top" ? "top" : "bottom") + " pocket.");
  sliders = VIS.slider("Diameter (mm)", "outer_size", 20, 120, 1, OD, "#fcd34d") + VIS.slider("Grip height (mm)", "grip_h", 8, 30, 1, gh, "#93c5fd") + VIS.slider("Collar (mm)", "collar_h", 0, 20, 1, colH, "#93c5fd") +
    (type === "star_knob" ? VIS.slider("Lobes", "lobes", 3, 8, 1, lobes, "#6ee7b7") : "");
  card.innerHTML = VIS.title((type === "star_knob" ? "Star knob" : type === "knurled_wheel" ? "Thumbwheel" : "Wing knob") + " — top view and cross-section") + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) + sliders;
}

function renderEnclosure2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var SW = 380, SH = 200, svg = VIS.svgOpen(SW, SH), sc;
  var rect = function(x, y, w, h, fill, extra) { return '<rect x="' + x.toFixed(1) + '" y="' + y.toFixed(1) + '" width="' + w.toFixed(1) + '" height="' + h.toFixed(1) + '" fill="' + fill + '"' + (extra || "") + '/>'; };
  var circ = function(x, y, r, fill) { return '<circle cx="' + x.toFixed(1) + '" cy="' + y.toFixed(1) + '" r="' + r.toFixed(1) + '" fill="' + fill + '"/>'; };
  if (vals.enclosure_type === "din_clip") {
    // the clip from the side, on its rail (same numbers as 10_enclosures_plates.scad)
    var span = n("din_hole_span", 25), w = n("din_width", 18), end = Math.max(22, span + 0.5); sc = (SW - 40) / (end + 26); SH = 200;
    var X = function(x) { return 20 + (x + 25) * sc; }, Y = function(y) { return 150 - y * sc; };
    var pg = function(pts, f) { return VIS.poly(pts.map(function(p) { return [X(p[0]), Y(p[1])]; }), f); };
    svg += rect(X(-25), Y(0), (end + 26) * sc, 14, "#334155") + VIS.text(X(0), Y(0) + 11, "your device", "#cbd5e1", "middle", 9);
    svg += pg([[-8, 0], [end, 0], [end, 8], [-17, 8], [-17, 5], [-8, 5]], VIS.body) + pg([[17.8, 7], [22, 7], [22, 12], [17, 12], [15.2, 9.6], [17.8, 9.6]], VIS.body);
    svg += pg([[-8, 1.2], [-20.2, 1.2], [-20.2, 11], [-24, 11], [-24, 13], [-18.4, 13], [-16, 9.6], [-18, 9.6], [-18, 3.2], [-8, 3.2]], "#7c8ba1");
    svg += pg([[-17.5, 8.1], [-12.5, 8.1], [-12.5, 14.6], [12.5, 14.6], [12.5, 8.1], [17.5, 8.1], [17.5, 9.1], [13.5, 9.1], [13.5, 15.6], [-13.5, 15.6], [-13.5, 9.1], [-17.5, 9.1]], "#fbbf24");
    [-4.5, -4.5 + span].forEach(function(hx) { svg += rect(X(hx - 1.35), Y(7), 2.7 * sc, 7 * sc, VIS.hole); });
    svg += VIS.text(X(0), Y(16.5), "35 mm DIN rail", "#fcd34d") + VIS.text(X(-24), Y(14.5), "pull to release", "#93c5fd", "start", 9) + VIS.dimH(X(-4.5), X(-4.5 + span), SH - 14, VIS.f1(span) + " mm between screws", "#93c5fd") + '</svg>';
    card.innerHTML = VIS.title("DIN rail clip — from the side") + svg + VIS.info("Hook the right end on the rail, then push the left end on until it clicks. Two M3 screws go through your device into the clip.") + VIS.slider("Clip width (mm)", "din_width", 12, 50, 1, w, "#fcd34d");
    return;
  }
  var IX = Math.max(30, n("inner_x", 98)), IY = Math.max(25, n("inner_y", 69)), IZ = Math.max(15, n("inner_z", 30)), T = Math.max(1.6, n("wall_t", 2.4));
  var ears = String(vals.mounting_ears) !== "false", cab = n("cable_hole_d", 10), stand = String(vals.pcb_standoffs) !== "false", pat = vals.pcb_pattern || "auto";
  if (pat === "auto") pat = IX === 98 && IY === 69 ? "pi" : IX === 78 && IY === 43 ? "pi_zero" : "corners";
  var pcb = pat === "pi" ? [58, 49, -10] : pat === "pi_zero" ? [58, 23, 0] : pat === "uno" ? [52.07, 48.26, 0] : pat === "custom" ? [n("pcb_span_x", 50), n("pcb_span_y", 30), 0] : [IX - 24, IY - 16, 0];
  var uno = pat === "uno", board = pat === "pi" ? [85, 56] : pat === "pi_zero" ? [65, 30] : uno ? [68.58, 53.34] : null, bx = uno ? IX / 2 - 7.2 - 34.29 : 0;   // bx: board center
  var holes = uno ? [[15.24, 50.8], [66.04, 35.56], [66.04, 7.62], [13.97, 2.54]].map(function(h) { return [bx + 34.29 - h[0], 26.67 - h[1]]; }) : [[-1, -1], [-1, 1], [1, -1], [1, 1]].map(function(h) { return [pcb[2] + h[0] * pcb[0] / 2, h[1] * pcb[1] / 2]; });
  var OX = IX + 2 * T, OY = IY + 2 * T, full = OX + (ears ? 22 : 0);
  sc = Math.min((SW - 70) / full, (SH - 45) / OY);
  var cx = SW / 2 + 10, cy = 16 + OY * sc / 2;
  if (ears) { svg += rect(cx - full / 2 * sc, cy - 8 * sc, full * sc, 16 * sc, VIS.body, ' rx="4"'); [-1, 1].forEach(function(s) { svg += circ(cx + s * (OX / 2 + 6) * sc, cy, 2.1 * sc, VIS.hole); }); }
  svg += rect(cx - OX / 2 * sc, cy - OY / 2 * sc, OX * sc, OY * sc, VIS.body2, ' rx="' + (4 * sc).toFixed(1) + '"') + rect(cx - IX / 2 * sc, cy - IY / 2 * sc, IX * sc, IY * sc, "#1e293b", ' rx="' + (2 * sc).toFixed(1) + '"');
  // openings for the Pi's plugs: [side, center along the board, width], as in 10_enclosures_plates.scad
  var pi = vals.pi_ports || "none", ports = !stand || !board || (pi === "zero") !== (pat === "pi_zero") || (pi === "uno") !== uno ? [] : {
    uno: [["x", 15.56, 17], ["x", 45.72, 13.5]], zero: [["y", 12.4, 17], ["y", 47.7, 25.5]], pi3: [["y", 10.6, 13.5], ["y", 32, 24], ["y", 53.5, 11], ["x", 10.25, 16.5], ["x", 29, 16], ["x", 47, 16]],
    pi4: [["y", 11.2, 13.5], ["y", 32.75, 26.5], ["y", 54, 11], ["x", 9, 16], ["x", 27, 16], ["x", 45.75, 16.5]],
    pi5: [["y", 11.2, 13.5], ["y", 32.5, 26.5], ["x", 10.25, 16.5], ["x", 29.1, 16], ["x", 47, 16]] }[pi] || [];
  ports.forEach(function(q) {
    if (q[0] === "y") svg += rect(cx + (q[1] - board[0] / 2 - q[2] / 2) * sc, cy + IY / 2 * sc - 1, q[2] * sc, T * sc + 2, "#1e293b");
    else svg += rect(cx + IX / 2 * sc - 1, cy - (q[1] - board[1] / 2 + q[2] / 2) * sc, T * sc + 2, q[2] * sc, "#1e293b");
  });
  if (cab > 0) svg += rect(cx - OX / 2 * sc - 1, cy - cab / 2 * sc, T * sc + 2, cab * sc, "#1e293b");
  if (stand && board) svg += rect(cx + (bx - board[0] / 2) * sc, cy - board[1] / 2 * sc, board[0] * sc, board[1] * sc, "rgba(16,185,129,0.25)", ' rx="3" stroke="#10b981" stroke-dasharray="4,3"') + VIS.text(cx + bx * sc, cy + 3, uno ? "Arduino Uno R3" : pat === "pi" ? "Raspberry Pi 3 / 4 / 5" : "Raspberry Pi Zero", "#6ee7b7");
  [-1, 1].forEach(function(a) { [-1, 1].forEach(function(b) {
    var px = cx + a * (IX / 2 - 3.5) * sc, py = cy + b * (IY / 2 - 3.5) * sc; svg += circ(px, py, 3.75 * sc, VIS.body2) + circ(px, py, 1.35 * sc, VIS.hole);
  }); });
  if (stand) holes.forEach(function(h) { var px = cx + h[0] * sc, py = cy - h[1] * sc; svg += circ(px, py, 3.1 * sc, "#fbbf24") + circ(px, py, 1.25 * sc, VIS.hole); });
  svg += VIS.dimH(cx - IX / 2 * sc, cx + IX / 2 * sc, SH - 9, VIS.f1(IX) + " mm inside", "#93c5fd") + VIS.dimV(cx - full / 2 * sc - 10, cy - IY / 2 * sc, cy + IY / 2 * sc, VIS.f1(IY), "#6ee7b7", "left") + '</svg>';
  var warn = [];
  if (uno && stand && (IX < 84 || IY < 68.5)) warn.push("The Arduino Uno needs a box at least 84 × 68.5 mm inside.");
  if (board && stand && !uno && Math.min(IX - board[0], IY - board[1]) < 12) warn.push("The board hits the corner posts. Make the box at least " + (board[0] + 12) + " × " + (board[1] + 12) + " mm inside.");
  if (ports.length && IZ < (pi === "zero" ? 17.5 : 28)) warn.push("The box is too low for the plugs.");
  if (cab > IZ - 4) warn.push("The cable hole is too big for this box height.");
  card.innerHTML = VIS.title("Project box — from above, lid off") + svg +
    VIS.info("Outside " + VIS.f1(full) + " × " + VIS.f1(OY) + " × " + VIS.f1(IZ + 2 * T) + " mm with the lid. Gray posts: lid screws." + (stand ? (uno ? " Yellow: board standoffs." : " Yellow: board standoffs, " + VIS.f1(pcb[0]) + " × " + VIS.f1(pcb[1]) + " mm apart.") : "")) + VIS.warn(warn) +
    VIS.slider("Inside length (mm)", "inner_x", 35, 180, 1, IX, "#93c5fd") + VIS.slider("Inside width (mm)", "inner_y", 25, 140, 1, IY, "#6ee7b7") + VIS.slider("Inside height (mm)", "inner_z", 15, 80, 1, IZ, "#fcd34d");
}

function renderGauge2D(card, vals) {
  var t = vals.gauge_type || "fit_calibration";
  if (t === "fit_calibration") {
    card.style.display = "block";
    card.innerHTML = '<div style="color:#6ee7b7;"><strong>🖨️ Calibration test print:</strong> print the plate and peg, then click ' +
      '<a href="#" style="color:#6ee7b7;" onclick="openFitCalibration(false); return false;">📏 Calibrate Printer</a> to enter what you find.</div>';
  } else if (t === "tolerance_test") {
    card.style.display = "block";
    card.innerHTML = '<div style="color:#60a5fa;"><strong>📏 Quick Slop Gauge: .08 = Press Fit | .12 = Threads/Tools | .16+ = Free Slide</strong></div>';
  } else {
    card.style.display = "none";
  }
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
  (getParamsPanel() || document).querySelectorAll("[data-param]").forEach(function(el) {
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
  (getParamsPanel() || document).querySelectorAll("[data-custom-for]").forEach(function(el) {
    snap.customs[el.getAttribute("data-custom-for")] = el.value;
  });
  (getParamsPanel() || document).querySelectorAll("[data-unit-for]").forEach(function(el) {
    snap.units[el.getAttribute("data-unit-for")] = el.value;
  });
  return snap;
}

// A slider setting is a range bar plus a number box beside it, and collectParams reads the box.
// Set both, and give the box the exact saved value (the bar rounds to its step: 57.6 would become 57.5).
function setRestoredControl(el, val) {
  el.value = String(val);
  var box = el.nextElementSibling;
  if (el.type === "range" && box && box.tagName === "INPUT" && box.type === "number") box.value = String(val);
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
      if (tEl && tEl.tagName !== "SELECT" && tEl.type !== "checkbox")
        setRestoredControl(tEl, (savedParams && savedParams[k] !== undefined) ? savedParams[k] : snap.texts[k]);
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
          if (unitSel) unitSel.value = (typeof hfNativeUnit === "function" ? hfNativeUnit(k) : "mm");
        }
      }
    } else if (el.type === "checkbox") {
      el.checked = Boolean(val);
    } else {
      setRestoredControl(el, val);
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

// The generator file a preset belongs to. Menu positions shift when categories are added or removed, so
// they're only used for very old presets that didn't store a file name.
function presetGenerator(p) {
  if (/\.scad$/.test(String(p.generator || ""))) return p.generator;
  var idx = String(p.generator || "") !== "" ? p.generator : p.generator_idx;
  var g = (typeof generators !== "undefined" && String(idx === undefined ? "" : idx) !== "") ? generators[Number(idx)] : null;
  return g ? g.filename : "";
}

function refreshPresetDropdownForCurrentCategory(selectedName) {
  var sel = document.getElementById("preset-select");
  if (!sel) return;
  var prevVal = (selectedName !== undefined) ? selectedName : (sel.value || "");
  var curGen = getActiveGeneratorFilename();
  var catLabel = curGen ? curGen.replace(/^\d+_/, "").replace(".scad", "").replace(/_/g, " ") : "current category";

  var matchingKeys = Object.keys(allPresetsCache).filter(function(name) {
    var p = allPresetsCache[name];
    if (!p || p.preset_type === "kit") return false; // kit recipes live in the Kit Cart panel
    return presetGenerator(p) === curGen;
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
    var targetGen = presetGenerator(p);

    if (genSel && targetGen && curGen !== targetGen) {
      var gIdx = generators.findIndex(function(g) { return g.filename === targetGen; });
      if (gIdx < 0) {
        setStatus('❌ "' + presetName + '" is for ' + targetGen + ", which this install doesn't have", "#ef4444");
        return;
      }
      var targetOpt = Array.from(genSel.options).find(function(o) { return o.value === String(gIdx); });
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


// ============================================================================
// PRINTER PROFILES (fit calibration)
// A profile stores two per-side gaps read off the calibration test print (Gauges & Jigs):
//   snug = tightest hole the 10 mm peg goes into and stays put
//   free = first hole the peg drops into and spins freely
// Every generator setting tagged @fit(snug|free[,scale][,signed]) is then shifted from its
// default by (measured − baseline) × scale. The defaults were tuned for a typical printer that
// reads about 0.10 snug / 0.20 free on the test print.
// ============================================================================
var FIT_STEPS = [0.00, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30, 0.40, 0.50];   // keep in sync with 11_gauges_jigs.scad
var FIT_BASELINE = { snug: 0.10, free: 0.20 };
var printerProfiles = { active: null, profiles: {} };

// ---- Build volume -------------------------------------------------------------
// Printable width x depth x height in mm, from each maker's spec sheet (checked Dec 2026). Pick
// "Custom" for anything not listed. Parts that don't fit are spread across the bed (and extra plates).
var PRINTER_BEDS = [
  ["Bambu Lab", [["A1 mini", 180, 180, 180], ["A1", 256, 256, 256], ["P1P / P1S", 256, 256, 256], ["P2S", 256, 256, 256],
                 ["X1 Carbon / X1E", 256, 256, 256], ["H2D", 350, 320, 325], ["H2S", 340, 320, 340]]],
  ["Prusa", [["MINI+", 180, 180, 180], ["MK4 / MK4S", 250, 210, 220], ["CORE One / One+", 250, 220, 270], ["XL", 360, 360, 360]]],
  ["Creality", [["K1 / K1C", 220, 220, 250], ["K1 Max", 300, 300, 300], ["K2 Pro", 300, 300, 300], ["K2 Plus", 350, 350, 350],
                ["Ender-3 V3 Plus", 300, 300, 330], ["Ender-5 Max", 400, 400, 400]]],
  ["Flashforge", [["Adventurer 5M / 5M Pro", 220, 220, 220], ["Creator 5 / Creator 5 Pro", 256, 256, 256]]],
  ["Elegoo", [["Centauri Carbon / Carbon 2", 256, 256, 256], ["Neptune 4 Max", 420, 420, 480]]],
  ["Anycubic", [["Kobra S1", 250, 250, 250], ["Kobra S1 Max", 350, 350, 350], ["Kobra 3 Max", 420, 420, 500]]],
  ["Qidi", [["Q2", 270, 270, 256], ["Plus4", 305, 305, 280], ["Plus5", 320, 320, 300]]],
  ["Sovol", [["SV08", 350, 350, 345], ["SV08 Max", 500, 500, 500]]],
  ["Voron", [["2.4 (250)", 250, 250, 250], ["2.4 (300)", 300, 300, 300], ["2.4 (350)", 350, 350, 350]]]
];

function printerBedLookup(name) {
  for (var i = 0; i < PRINTER_BEDS.length; i++)
    for (var j = 0; j < PRINTER_BEDS[i][1].length; j++) {
      var m = PRINTER_BEDS[i][1][j];
      if (PRINTER_BEDS[i][0] + " " + m[0] === name) return { w: m[1], d: m[2], h: m[3] };
    }
  return null;
}

// The active profile's build volume, sent with every render and kit ({} = not set: layouts stay as designed)
function activeBed() {
  var p = activePrinterProfile();
  return (p && p.bed_w) ? { w: p.bed_w, d: p.bed_d, h: p.bed_h } : {};
}

function bedStepHtml(prof) {
  var cur = prof && prof.bed_w ? prof.printer || "Custom" : "";
  var opts = '<option value=""' + (cur ? "" : " selected") + '>— not set (layouts stay as designed) —</option>';
  PRINTER_BEDS.forEach(function(g) {
    opts += '<optgroup label="' + g[0] + '">';
    g[1].forEach(function(m) {
      var key = g[0] + " " + m[0];
      opts += '<option value="' + escapeHtml(key) + '"' + (key === cur ? " selected" : "") + '>' + escapeHtml(m[0]) + ' — ' + m[1] + '×' + m[2] + '×' + m[3] + '</option>';
    });
    opts += '</optgroup>';
  });
  opts += '<option value="Custom"' + (cur === "Custom" || (cur && !printerBedLookup(cur)) ? " selected" : "") + '>Custom size…</option>';
  var v = function(k, d) { return prof && prof[k] ? prof[k] : d; };
  var inp = function(id, val, lbl) {
    return '<label style="flex:1; display:flex; flex-direction:column; font-size:0.68rem; color:#a7f3d0;">' + lbl +
      '<input id="' + id + '" type="number" min="40" max="2000" step="1" value="' + val + '" oninput="onBedCustomInput()"></label>';
  };
  return 'Pick your printer, so you can see how big a part is on its bed and long parts get spread out to fit.' +
    '<div class="cal-row"><select id="fit-cal-printer" style="flex:1;" onchange="onBedPrinterChange()">' + opts + '</select></div>' +
    '<div id="fit-cal-bed-dims" class="cal-row">' + inp("fit-cal-bed-w", v("bed_w", 256), "Width X (mm)") + inp("fit-cal-bed-d", v("bed_d", 256), "Depth Y (mm)") +
      inp("fit-cal-bed-h", v("bed_h", 256), "Height Z (mm)") + '</div>' +
    '<div id="fit-cal-bed-preview" style="margin-top:4px;"></div>';
}

// Nozzle and material (both optional): they fit the recommended print settings in the .3MF to the printer
function nozzleStepHtml(prof) {
  var pick = function(id, list, cur, unit) {
    return '<select id="' + id + '" style="flex:1; min-width:0;" onchange="onNozzleChange()"><option value="">— not set —</option>' + list.map(function(v) {
      return '<option value="' + v + '"' + (String(v) === String(cur || "") ? " selected" : "") + '>' + v + unit + '</option>'; }).join("") + '</select>';
  };
  return 'Pick your nozzle and the material you mostly print with (optional). They set the layer height, walls and brim when <em>Include recommended print settings in the .3MF</em> is on. Your slicer keeps its own speeds and temperatures.' +
    '<div class="cal-row"><span>Nozzle</span>' + pick("fit-cal-nozzle", [0.2, 0.25, 0.3, 0.4, 0.5, 0.6, 0.8, 1], prof && prof.nozzle, " mm") + '</div>' +
    '<div class="cal-row"><span>Material</span>' + pick("fit-cal-material", ["PLA", "PETG", "ABS", "ASA", "PC", "Nylon", "TPU"], prof && prof.material, "") + '</div>' +
    '<div id="fit-cal-nozzle-note" style="font-size:0.7rem; color:#fcd34d;"></div>';
}

function onNozzleChange() {
  var n = parseFloat(document.getElementById("fit-cal-nozzle").value) || 0, note = document.getElementById("fit-cal-nozzle-note");
  note.textContent = n >= 0.6 ? "Small threads, snap-fits and small text may not come out with a nozzle this big. They're designed for 0.4 mm or smaller." : "";
}

function readBedInputs() {
  var g = function(id) { return parseFloat((document.getElementById(id) || {}).value) || 0; };
  return { w: g("fit-cal-bed-w"), d: g("fit-cal-bed-d"), h: g("fit-cal-bed-h") };
}

function onBedPrinterChange() {
  var sel = document.getElementById("fit-cal-printer");
  var b = printerBedLookup(sel.value);
  if (b) {
    document.getElementById("fit-cal-bed-w").value = b.w;
    document.getElementById("fit-cal-bed-d").value = b.d;
    document.getElementById("fit-cal-bed-h").value = b.h;
  }
  drawBedPreview();
}

function onBedCustomInput() {
  var sel = document.getElementById("fit-cal-printer"), b = readBedInputs(), m = printerBedLookup(sel.value);
  if (m && (m.w !== b.w || m.d !== b.d || m.h !== b.h)) sel.value = "Custom";   // typed sizes = custom printer
  drawBedPreview();
}

// To-scale top view of the bed, with the part on screen drawn on it (red if it doesn't fit)
function drawBedPreview() {
  var out = document.getElementById("fit-cal-bed-preview"), sel = document.getElementById("fit-cal-printer");
  var dims = document.getElementById("fit-cal-bed-dims");
  if (!out || !sel) return;
  if (!sel.value) { out.innerHTML = ""; dims.style.display = "none"; return; }
  dims.style.display = "flex";
  var b = readBedInputs();
  if (b.w < 40 || b.d < 40 || b.h < 20) { out.innerHTML = '<span style="color:#f87171;">⚠️ Width and depth must be at least 40 mm.</span>'; return; }
  var S = 150 / Math.max(b.w, b.d), W = b.w * S, D = b.d * S;
  var svg = '<svg width="' + (W + 2) + '" height="' + (D + 2) + '" style="display:block; margin:0 auto;">' +
    '<rect x="1" y="1" width="' + W + '" height="' + D + '" rx="3" fill="rgba(59,130,246,0.08)" stroke="#3b82f6"/>';
  for (var gx = 50; gx < b.w; gx += 50) svg += '<line x1="' + (1 + gx * S) + '" y1="1" x2="' + (1 + gx * S) + '" y2="' + (1 + D) + '" stroke="rgba(59,130,246,0.25)"/>';
  for (var gy = 50; gy < b.d; gy += 50) svg += '<line x1="1" y1="' + (1 + gy * S) + '" x2="' + (1 + W) + '" y2="' + (1 + gy * S) + '" stroke="rgba(59,130,246,0.25)"/>';
  var note = "Grid squares are 50 mm.";
  var m = window.hfModelSize;
  if (m && m.x > 0) {
    var fits = m.x <= b.w && m.y <= b.d && m.z <= b.h;
    var pw = Math.min(m.x, b.w * 1.5) * S, pd = Math.min(m.y, b.d * 1.5) * S;
    svg += '<rect x="' + (1 + (W - pw) / 2) + '" y="' + (1 + (D - pd) / 2) + '" width="' + pw + '" height="' + pd + '" fill="' + (fits ? "rgba(16,185,129,0.35)" : "rgba(239,68,68,0.35)") + '" stroke="' + (fits ? "#10b981" : "#ef4444") + '"/>';
    note = (fits ? "✅ The part on screen fits" : "⚠️ The part on screen is bigger than this bed; separate pieces are spread out to fit when you render") +
      " (" + m.x.toFixed(0) + "×" + m.y.toFixed(0) + "×" + m.z.toFixed(0) + " mm). " + note;
  }
  svg += '</svg>';
  out.innerHTML = svg + '<div style="font-size:0.68rem; color:#94a3b8; text-align:center; margin-top:2px;">' + b.w + ' × ' + b.d + ' mm bed, ' + b.h + ' mm tall (' +
    (b.w / 25.4).toFixed(1) + '″ × ' + (b.d / 25.4).toFixed(1) + '″ × ' + (b.h / 25.4).toFixed(1) + '″). ' + note + '</div>';
}

function activePrinterProfile() {
  return printerProfiles.active ? printerProfiles.profiles[printerProfiles.active] || null : null;
}

async function loadPrinterProfiles() {
  try {
    var res = await fetch("/api/printer_profiles");
    if (res.ok) printerProfiles = await res.json();
  } catch (e) { console.warn("Printer profiles unavailable", e); }
  refreshPrinterProfileSelect();
}

function refreshPrinterProfileSelect() {
  var sel = document.getElementById("printer-profile-select");
  if (!sel) return;
  var html = '<option value="">🖨️ No printer profile</option>';
  Object.keys(printerProfiles.profiles).sort().forEach(function(n) {
    var p = printerProfiles.profiles[n];
    html += '<option value="' + escapeHtml(n) + '">🖨️ ' + escapeHtml(n) + ' — snug ' + p.snug.toFixed(2) + ' / free ' + p.free.toFixed(2) + (p.bed_w ? ' — bed ' + p.bed_w + '×' + p.bed_d + '×' + p.bed_h : '') + (p.nozzle ? ' — ' + p.nozzle + ' mm nozzle' : '') + (p.material ? ' — ' + p.material : '') + '</option>';
  });
  sel.innerHTML = html;
  sel.value = printerProfiles.active || "";
}

function fitValueFor(p) {
  var prof = activePrinterProfile();
  if (!prof || !p.fit || typeof p.default !== "number") return null;
  var adj = (prof[p.fit.class] - FIT_BASELINE[p.fit.class]) * (p.fit.scale || 1);
  var v = Math.round((p.default + adj) * 100) / 100;
  if (!p.fit.signed) v = Math.max(0, v);
  return v;
}

// Puts a value into a generator control: picks a matching dropdown choice, or switches to the exact-value box
function setControlValue(name, val) {
  var el = document.querySelector('[data-param="' + name + '"]');
  if (!el) return;
  if (el.tagName === "SELECT") {
    var match = Array.prototype.find.call(el.options, function(o) { return o.value !== "__custom__" && !isNaN(Number(o.value)) && Math.abs(Number(o.value) - Number(val)) < 1e-6; });
    var customWrap = document.getElementById("custom-wrap-" + name);
    if (match) {
      el.value = match.value;
      if (customWrap) customWrap.style.display = "none";
    } else if (Array.prototype.some.call(el.options, function(o) { return o.value === "__custom__"; })) {
      el.value = "__custom__";
      var inp = document.querySelector('[data-custom-for="' + name + '"]');
      var unit = document.querySelector('[data-unit-for="' + name + '"]');
      if (inp) inp.value = String(val);
      if (unit) unit.value = (typeof hfNativeUnit === "function" ? hfNativeUnit(name) : "mm");
      if (customWrap) customWrap.style.display = "flex";
    }
  } else {
    el.value = String(val);
    if (el.type === "range" && el.nextElementSibling) el.nextElementSibling.value = String(val);
  }
}

// Fills every @fit setting from the active profile (or back to defaults) and marks it with a badge
function applyPrinterProfileToControls(rerender) {
  if (typeof currentGenerator === "undefined" || !currentGenerator) return;
  var prof = activePrinterProfile();
  var changed = false;
  currentGenerator.parameters.forEach(function(p) {
    if (p.bed) {                                  // @bed(...) settings follow the profile's build volume
      var bw = prof && prof.bed_w ? { w: prof.bed_w, d: prof.bed_d, h: prof.bed_h, min: Math.min(prof.bed_w, prof.bed_d) }[p.bed] : null;
      setControlValue(p.name, bw || p.default);
      var bwrap = document.getElementById("wrap-" + p.name), blabel = bwrap && bwrap.querySelector("label");
      var bold = bwrap && bwrap.querySelector(".fit-badge");
      if (bold) bold.remove();
      if (bw && blabel) {
        var bb = document.createElement("span");
        bb.className = "fit-badge"; bb.textContent = "🖨️ " + prof.name;
        bb.title = "Set from printer profile \"" + prof.name + "\" (" + (prof.printer || "custom bed") + "). Change it here to override for this part.";
        blabel.appendChild(bb);
      }
      return;
    }
    if (!p.fit) return;
    var wrap = document.getElementById("wrap-" + p.name);
    if (!wrap) return;
    var v = fitValueFor(p);
    setControlValue(p.name, v === null ? p.default : v);
    changed = true;
    var label = wrap.querySelector("label");
    var old = wrap.querySelector(".fit-badge");
    if (old) old.remove();
    if (prof && label) {
      var b = document.createElement("span");
      b.className = "fit-badge";
      b.textContent = "🖨️ " + prof.name;
      b.title = "Set by printer profile \"" + prof.name + "\": " + v + " mm (generator default " + p.default + " mm). " +
                "This is a " + p.fit.class + "-fit setting. Change it here to override for this part.";
      label.appendChild(b);
    }
  });
  // re-render even with no fit settings: the profile's bed size changes the layout and the bed drawn in the view
  if (rerender) window.hfFitNext = true;        // a new bed: frame it
  if (rerender && typeof onControlUpdated === "function") onControlUpdated();
}

async function setActivePrinterProfile(name) {
  try {
    var res = await fetch("/api/printer_profiles/active", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ name: name || null }) });
    if (res.ok) printerProfiles = await res.json();
  } catch (e) { console.warn(e); }
  refreshPrinterProfileSelect();
  applyPrinterProfileToControls(true);
  var nKit = syncKitCartToProfile();
  var prof = activePrinterProfile();
  if (typeof setStatus === "function") setStatus(prof ? "🖨️ Printer profile \"" + prof.name + "\" applied to fit settings" + (nKit ? " and the kit cart" : "") : "🖨️ Printer profile off: fit settings back to generator defaults", "#10b981");
}

async function deletePrinterProfile() {
  var name = printerProfiles.active;
  if (!name) { if (typeof setStatus === "function") setStatus("⚠️ Select a printer profile to delete first", "#f59e0b"); return; }
  if (!confirm("Delete printer profile \"" + name + "\"?")) return;
  var res = await fetch("/api/printer_profiles/" + encodeURIComponent(name), { method: "DELETE" });
  if (res.ok) printerProfiles = await res.json();
  refreshPrinterProfileSelect();
  applyPrinterProfileToControls(true);
  syncKitCartToProfile();
  closeFitCalibration();
}

function openCalibrationTestPrint() {
  var sel = document.getElementById("generator-select");
  var idx = generators.findIndex(function(g) { return String(g.filename || "").indexOf("11_") === 0; });
  if (idx < 0) return;
  sel.value = String(idx);
  onGeneratorChange();
  setControlValue("gauge_type", "fit_calibration");
  onControlUpdated();
}

function fitStepOptions(selected) {
  return FIT_STEPS.map(function(v) {
    return '<option value="' + v + '"' + (Math.abs(v - selected) < 1e-6 ? " selected" : "") + '>' + v.toFixed(2) + ' mm</option>';
  }).join("");
}

function updateFitCalPreview() {
  var snug = parseFloat(document.getElementById("fit-cal-snug").value);
  var free = parseFloat(document.getElementById("fit-cal-free").value);
  var out = document.getElementById("fit-cal-preview");
  if (free <= snug) { out.innerHTML = '<span style="color:#f87171;">⚠️ The free hole has to be looser than the snug hole.</span>'; return; }
  var say = function(x) { return Math.abs(x) < 1e-6 ? "same as the defaults" : (Math.abs(x).toFixed(2) + " mm " + (x < 0 ? "tighter" : "looser") + " than the defaults"); };
  var ds = snug - FIT_BASELINE.snug, df = free - FIT_BASELINE.free;
  out.innerHTML = (Math.abs(ds) < 1e-6 && Math.abs(df) < 1e-6) ? "Result: your printer matches the defaults." :
    "Result: snug fits " + say(ds) + "; moving fits " + say(df) + ".";
}

function openFitCalibration(editing) {
  var panel = document.getElementById("fit-cal-panel");
  panel.classList.remove("is-prompt");             // the first-visit prompt turns into the full steps
  var prof = editing ? activePrinterProfile() : null;
  if (editing && !prof) { if (typeof setStatus === "function") setStatus("⚠️ Select a printer profile to edit, or click 📏 Calibrate Printer to make one", "#f59e0b"); return; }
  var snug = prof ? prof.snug : FIT_BASELINE.snug, free = prof ? prof.free : FIT_BASELINE.free;
  var step = function(n, html) { return '<div style="display:flex; gap:8px; margin:6px 0;"><div style="flex:none; width:20px; height:20px; border-radius:50%; background:#10b981; color:#052e16; font-weight:700; text-align:center; line-height:20px;">' + n + '</div><div style="flex:1;">' + html + '</div></div>'; };
  panel.innerHTML =
    '<div style="font-weight:700; color:#6ee7b7;">📏 ' + (prof ? 'Edit printer profile' : 'Calibrate your printer') + '</div>' +
    step(1, 'Print the calibration test: a plate with numbered holes and a peg. Type your printer and filament in its <em>Your Label</em> box so you can tell test prints apart later.<br>' +
      '<button class="btn-secondary" style="width:auto; margin-top:4px; padding:4px 10px; font-size:0.74rem;" onclick="openCalibrationTestPrint()">🖨️ Open Calibration Test Print</button>') +
    step(2, 'Try the peg in each hole and pick two numbers:' +
      '<div class="cal-row"><span>Snug</span><select id="fit-cal-snug" style="flex:1;" onchange="updateFitCalPreview()">' + fitStepOptions(snug) + '</select></div>' +
      '<div style="font-size:0.7rem; color:#94a3b8; margin:-2px 0 4px;">the tightest hole the peg stays in</div>' +
      '<div class="cal-row"><span>Free</span><select id="fit-cal-free" style="flex:1;" onchange="updateFitCalPreview()">' + fitStepOptions(free) + '</select></div>' +
      '<div style="font-size:0.7rem; color:#94a3b8; margin:-2px 0 0;">the first hole the peg spins freely in</div>' +
      '<div style="font-size:0.7rem; color:#94a3b8; margin:4px 0 0;">No time to test? Leave these two as they are. You can calibrate later.</div>') +
    step(3, bedStepHtml(prof)) +
    step(4, nozzleStepHtml(prof)) +
    step(5, 'Name it and save.' +
      '<div class="cal-row"><input id="fit-cal-name" type="text" style="flex:1;" maxlength="60" placeholder="e.g. P1S PLA" value="' + (prof ? escapeHtml(prof.name) : "") + '"></div>') +
    step(6, 'Check it with real parts (optional): after saving, print the <strong>Fit-Check Kit</strong> — a knurled M8 bolt, nut and washer (tightened by hand, no tools) and a small print-in-place hinge, all made with this profile.') +
    '<div id="fit-cal-preview" style="margin:4px 0 8px; font-size:0.72rem; color:#cbd5e1;"></div>' +
    '<div style="display:flex; gap:6px;"><button class="btn-success" style="flex:1; padding:6px;" onclick="saveFitCalibration(' + (prof ? "'" + escapeHtml(prof.name).replace(/'/g, "\\'") + "'" : "''") + ')">💾 Save Printer Profile</button>' +
    '<button class="btn-secondary" style="width:auto; padding:6px 10px;" onclick="closeFitCalibration()">Cancel</button></div>' +
    '<div style="font-size:0.68rem; color:#94a3b8; margin-top:6px;">Every clearance setting then follows this profile automatically (marked 🖨️). You can still change any of them for one part.</div>';
  panel.style.display = "block";
  updateFitCalPreview();
  onNozzleChange();
  drawBedPreview();
}

function closeFitCalibration() {
  var panel = document.getElementById("fit-cal-panel");
  if (panel) { panel.style.display = "none"; panel.innerHTML = ""; }
}

async function saveFitCalibration(oldName) {
  var name = document.getElementById("fit-cal-name").value.trim();
  var snug = parseFloat(document.getElementById("fit-cal-snug").value);
  var free = parseFloat(document.getElementById("fit-cal-free").value);
  if (!name) { setStatus("⚠️ Give the profile a name (e.g. P1S PLA)", "#f59e0b"); document.getElementById("fit-cal-name").focus(); return; }
  if (free <= snug) { setStatus("⚠️ The free hole has to be looser than the snug hole", "#f59e0b"); return; }
  var printer = document.getElementById("fit-cal-printer").value, bed = printer ? readBedInputs() : { w: 0, d: 0, h: 0 };
  var res = await fetch("/api/printer_profiles", { method: "POST", headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ name: name, snug: snug, free: free, old_name: oldName || "", make_active: true,
                           printer: printer, bed_w: bed.w, bed_d: bed.d, bed_h: bed.h,
                           nozzle: document.getElementById("fit-cal-nozzle").value, material: document.getElementById("fit-cal-material").value }) });
  if (!res.ok) { var e = await res.json().catch(function() { return {}; }); setStatus("⚠️ " + (e.detail || "Couldn't save the profile"), "#f87171"); return; }
  printerProfiles = await res.json();
  refreshPrinterProfileSelect();
  applyPrinterProfileToControls(true);
  syncKitCartToProfile();
  setStatus("🖨️ Saved printer profile \"" + name + "\" and applied it to fit settings", "#10b981");
  var panel = document.getElementById("fit-cal-panel");
  panel.innerHTML = '<div style="font-weight:700; color:#6ee7b7; margin-bottom:6px;">✅ Saved printer profile "' + escapeHtml(name) + '"</div>' +
    '<div style="margin-bottom:8px;">Every fit setting now follows it. To check it with real parts, print the Fit-Check Kit: a knurled M8 bolt, nut and washer (no tools needed) and a small print-in-place hinge.</div>' +
    '<div style="display:flex; gap:6px;"><button class="btn-success" style="flex:1; padding:6px;" onclick="addFitCheckKit()">🧪 Add Fit-Check Kit to Cart</button>' +
    '<button class="btn-secondary" style="width:auto; padding:6px 10px;" onclick="closeFitCalibration()">Done</button></div>';
}


// ---- Kit cart follows the printer profile -----------------------------------
// The fit value a setting gets right now: from the active profile, or the generator default
function expectedFitValue(p) {
  var v = fitValueFor(p);
  return v === null ? p.default : v;
}

// Names of the @fit settings in params that currently match the profile (i.e. not changed by hand)
function profileDrivenFitParams(gen, params) {
  var out = [];
  (gen.parameters || []).forEach(function(p) {
    if (p.fit && Math.abs(Number(params[p.name]) - Number(expectedFitValue(p))) < 1e-6) out.push(p.name);
  });
  return out;
}

// After a profile switch (or loading a kit recipe), move every cart item's profile-driven fit settings
// to the active profile. Settings changed by hand stay as they are.
function syncKitCartToProfile() {
  if (typeof kitCart === "undefined" || !kitCart.length || typeof generators === "undefined") return 0;
  var profValues = Object.keys(printerProfiles.profiles || {}).map(function(n) { return printerProfiles.profiles[n]; });
  var changed = 0;
  kitCart.forEach(function(item) {
    var gen = generators.find(function(g) { return g.filename === item.generator; });
    if (!gen) return;
    var fitPs = gen.parameters.filter(function(p) { return p.fit; });
    if (!fitPs.length) return;
    if (!Array.isArray(item.fitAuto)) {
      // Items saved before profiles existed: a setting counts as profile-driven if it's at the default
      // or at the value any saved profile would give it
      item.fitAuto = fitPs.filter(function(p) {
        var v = Number(item.params[p.name]);
        if (isNaN(v) || Math.abs(v - p.default) < 1e-6) return true;
        return profValues.some(function(pr) {
          var adj = (pr[p.fit.class] - FIT_BASELINE[p.fit.class]) * (p.fit.scale || 1);
          var pv = Math.round((p.default + adj) * 100) / 100;
          if (!p.fit.signed) pv = Math.max(0, pv);
          return Math.abs(v - pv) < 1e-6;
        });
      }).map(function(p) { return p.name; });
    }
    fitPs.forEach(function(p) {
      if (item.fitAuto.indexOf(p.name) < 0 || !(p.name in item.params)) return;
      var v = expectedFitValue(p);
      if (Number(item.params[p.name]) !== Number(v)) { item.params[p.name] = v; changed++; }
    });
    item.key = JSON.stringify({ generator: item.generator, params: item.params });
  });
  if (typeof renderKitCartList === "function") renderKitCartList();
  return changed;
}


// ---- Fit-Check Kit: real parts to confirm a printer profile ------------------
// Every setting at the generator default, fit settings from the active profile, then the overrides
function buildGeneratorParams(prefix, overrides) {
  var gen = generators.find(function(g) { return String(g.filename || "").indexOf(prefix) === 0; });
  if (!gen) return null;
  var params = {};
  gen.parameters.forEach(function(p) { params[p.name] = p.fit ? expectedFitValue(p) : p.default; });
  Object.keys(overrides).forEach(function(k) { params[k] = overrides[k]; });
  return { gen: gen, params: params };
}

function addFitCheckKit() {
  var items = [
    buildGeneratorParams("01_", { part: "both", size: "M8", head_type: "knurled", nut_style: "knurled", washers_per_bolt: 1,
                                  unthreaded_length: 10, threaded_length: 20, quantity: 1, include_tool: false }),
    buildGeneratorParams("22_", { pin_style: "print_in_place", hinge_length: 40, leaf_width: 20, leaf_thickness: 3, knuckles: 5,
                                  screw_holes: 0, corner_radius: 3 })
  ].filter(Boolean);
  items.forEach(function(it) {
    var label = (typeof summarizeCurrentItem === "function") ? summarizeCurrentItem(it.gen.filename, it.params) : it.gen.title;
    pushToKitCart(it.gen.filename, it.params, 1, "Fit check: " + label, profileDrivenFitParams(it.gen, it.params));
  });
  var kn = document.getElementById("kit-name");
  if (kn && !kn.value.trim()) kn.value = "Fit_Check";
  var body = document.getElementById("kit-body");
  if (body && body.style.display === "none" && typeof toggleKitBody === "function") toggleKitBody();
  closeFitCalibration();
  var prof = activePrinterProfile();
  setStatus("🧪 Fit-Check Kit added" + (prof ? " for \"" + prof.name + "\"" : "") + ": preview it, then Slice in OrcaSlicer. Bolt should thread on by hand; hinge should swing after a few flexes.", "#10b981");
  if (typeof renderKitPlate === "function") renderKitPlate();
}

// ============================================================================
// BEARING & SHAFT MOUNTS: same numbers as 40_bearing_mounts.scad
// ============================================================================
function renderBearingMount2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var B = { "623": [3, 10, 4], "624": [4, 13, 5], "625": [5, 16, 5], "626": [6, 19, 6], "688": [8, 16, 5], "608": [8, 22, 7], "6000": [10, 26, 8], "6200": [10, 30, 9],
    "6001": [12, 28, 8], "6201": [12, 32, 10], "6002": [15, 32, 9], "6202": [15, 35, 11], "6003": [17, 35, 10], "6004": [20, 42, 12],
    R4: [6.35, 15.875, 4.978], R6: [9.525, 22.225, 7.142], R8: [12.7, 28.575, 7.938] }[vals.bearing] || [n("custom_bore", 12), n("custom_od", 28), n("custom_w", 8)];
  var type = vals.mount_type || "pillow", clamp = type === "clamp", flange = type === "flange", cover = !clamp && vals.retain === "cover";
  var LM = { lm6: [12, 19], lm8: [15, 24], lm10: [19, 29], lm12: [21, 30] }[vals.clamp_for], D = clamp ? (LM ? LM[0] : n("rod_d", 8)) : B[1];
  var H = D + n("bearing_fit", 0.1), SC = { m4: [4.5, 9, "M4"], m5: [5.5, 10, "M5"], m6: [6.6, 12, "M6"], m8: [9, 16, "M8"], n10: [5.3, 12.7, "#10"], q1420: [6.9, 16, "1/4-20"], f516: [8.5, 17.5, "5/16"] }[vals.screw] || [5.5, 10, "M5"];
  var lip = D - 2 * Math.max(0.9, (D - B[0]) * 0.12), WL = cover ? Math.max(n("wall", 5), 8) : n("wall", 5), R = H / 2 + WL, bt = n("base_t", 6);
  var CS = D <= 8 ? [3.4, 5.5, 2.4, 6, "M3"] : D <= 16 ? [4.5, 7, 3.2, 7.5, "M4"] : [5.5, 8, 4.7, 9, "M5"];
  var chMin = Math.ceil(H / 2 + Math.max(3, Math.min(bt, WL))), CH = Math.max(n("shaft_h", 0), chMin), SL = String(vals.slotted) !== "false" && !flange ? 6 : 0;
  var BX = R + SC[1] / 2 + 2.5 + SL / 2, HALF = BX + SL / 2 + SC[1] / 2 + 1, csY = CH + H / 2 + 1.5 + CS[0] / 2, top = clamp ? csY + CS[3] / 2 + 1.5 : CH + R;
  var SW = 380, SH = 200, svg = VIS.svgOpen(SW, SH), warn = [], info, X, Y, sc;
  var circ = function(x, y, rr, f, extra) { return '<circle cx="' + X(x).toFixed(1) + '" cy="' + Y(y).toFixed(1) + '" r="' + (rr * sc).toFixed(1) + '" fill="' + f + '"' + (extra || "") + '/>'; };
  var rect = function(x, y, w, h, f, rx) { return '<rect x="' + X(x).toFixed(1) + '" y="' + Y(y + h).toFixed(1) + '" width="' + (w * sc).toFixed(1) + '" height="' + (h * sc).toFixed(1) + '" rx="' + (rx || 0) + '" fill="' + f + '"/>'; };
  var held = function(y) {
    if (clamp) return circ(0, y, H / 2, VIS.hole) + circ(0, y, D / 2, "#cbd5e1") + (LM ? circ(0, y, { lm6: 3, lm8: 4, lm10: 5, lm12: 6 }[vals.clamp_for], VIS.hole) : "");
    return circ(0, y, H / 2, VIS.hole) + circ(0, y, D / 2, "#cbd5e1") + circ(0, y, lip / 2, "#64748b") + circ(0, y, B[0] / 2 + (lip / 2 - B[0] / 2) * 0.35, "#e2e8f0") + circ(0, y, B[0] / 2, VIS.hole);
  };
  var covers = function(y) { return cover ? [90, 210, 330].map(function(a) { a *= Math.PI / 180; return circ((H / 2 + 4) * Math.cos(a), y + (H / 2 + 4) * Math.sin(a), 1.7, VIS.hole); }).join("") : ""; };
  if (flange) {
    var four = n("flange_screws", 4) === 4, FR = R + SC[1] / 2 + 1.5, F = four ? FR / Math.SQRT2 + SC[1] / 2 + 1 : FR + SC[1] / 2 + 1;
    sc = Math.min((SW - 60) / (2 * F), (SH - 40) / (2 * Math.max(R, four ? F : 0))); X = function(x) { return SW / 2 + x * sc; }; Y = function(y) { return SH / 2 - 8 - y * sc; };
    if (four) svg += rect(-F, -F, 2 * F, 2 * F, VIS.body, (SC[1] / 2 + 1) * sc);
    else {   // hull of the hub and the two ends
      var re = SC[1] / 2 + 1, ca = (R - re) / FR, sa = Math.sqrt(1 - ca * ca);
      svg += VIS.poly([[FR + re * ca, re * sa], [R * ca, R * sa], [-R * ca, R * sa], [-FR - re * ca, re * sa], [-FR - re * ca, -re * sa], [-R * ca, -R * sa], [R * ca, -R * sa], [FR + re * ca, -re * sa]].map(function(p) { return [X(p[0]), Y(p[1])]; }), VIS.body) + circ(FR, 0, re, VIS.body) + circ(-FR, 0, re, VIS.body);
    }
    svg += circ(0, 0, R, VIS.body2) + held(0) + covers(0);
    (four ? [45, 135, 225, 315] : [0, 180]).forEach(function(a) { a *= Math.PI / 180; svg += circ(FR * Math.cos(a), FR * Math.sin(a), SC[1] / 2, "#475569") + circ(FR * Math.cos(a), FR * Math.sin(a), SC[0] / 2, VIS.hole); });
    var span = four ? FR * Math.SQRT2 : 2 * FR;
    svg += VIS.dimH(X(-span / 2), X(span / 2), SH - 9, VIS.f1(span) + " mm between screws", "#93c5fd");
    info = (four ? "4" : "2") + " × " + SC[2] + " screws. The hub stands " + VIS.f1(Math.max(B[2] - (cover ? 0.2 : 0) + 1.8, bt + 2)) + " mm off the surface.";
  } else {
    sc = Math.min((SW - 80) / (2 * HALF), (SH - 45) / top); X = function(x) { return SW / 2 + 12 + x * sc; }; Y = function(y) { return SH - 24 - y * sc; };
    svg += rect(-HALF, 0, 2 * HALF, bt, VIS.body, 2);
    svg += clamp ? rect(-R, 0, 2 * R, top, VIS.body, 3) : rect(-R, 0, 2 * R, CH, VIS.body) + circ(0, CH, R, VIS.body);
    if (clamp) svg += rect(-1, CH, 2, top - CH + 1, VIS.hole) + rect(-R - 1, csY - CS[0] / 2, 2 * R + 2, CS[0], "#fbbf24") + rect(-R, csY - CS[1] / 2, CS[2] + 0.3, CS[1], "#b45309");
    svg += held(CH) + covers(CH);
    [-1, 1].forEach(function(s) { svg += rect(s * BX - (SC[0] + SL) / 2, 0, SC[0] + SL, bt, VIS.hole) + rect(s * BX - SC[0] / 2, 0, SC[0], bt, "#fbbf24") + rect(s * BX - SC[1] / 2, bt, SC[1], Math.min(3, bt / 2), "#fbbf24", 1); });
    svg += VIS.dimH(X(-BX), X(BX), SH - 9, VIS.f1(2 * BX) + " mm between screws", "#93c5fd") + VIS.dimV(X(-HALF) - 8, Y(CH), Y(0), VIS.f1(CH), "#6ee7b7", "left");
    info = (clamp ? "The " + CS[4] + " screw on top closes the slit; its nut sits in the pocket on the left. " : "") + "2 × " + SC[2] + " screws" + (SL ? ", in slots that slide ± 3 mm" : "") + ". Shaft center " + VIS.f1(CH) + " mm above the surface.";
    if (n("shaft_h", 0) > 0 && n("shaft_h", 0) < chMin) warn.push("The shaft can't sit that low with this size: using " + chMin + " mm.");
  }
  if (!clamp && B[1] <= B[0] + 3) warn.push("The bearing's outside diameter must be bigger than its bore.");
  card.innerHTML = VIS.title(flange ? "Flange mount — from the front" : clamp ? "Split clamp — from the end of the rod" : "Pillow block — from the end of the shaft") + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) +
    (flange ? "" : VIS.slider("Shaft height (mm)", "shaft_h", 0, 80, 1, n("shaft_h", 0), "#6ee7b7")) + VIS.slider("Wall (mm)", "wall", 3, 10, 0.5, n("wall", 5), "#93c5fd") + VIS.slider("Base thickness (mm)", "base_t", 4, 12, 0.5, bt, "#fcd34d");
}

// ============================================================================
// HOSE ADAPTERS: section, same numbers as 41_hose_adapters.scad
// ============================================================================
function renderHoseAdapter2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, wall = n("wall", 2.4), taper = n("taper", 0.8), fit = n("fit", 0.2), barbs = vals.grip === "barbs";
  var end = function(type, d, len) {
    var inside = type === "inside", b = inside && barbs, t = b ? 0 : taper, w = Math.min(wall, inside ? d / 2 - 1 : 99), s = inside ? 1 : -1, tip = (d - s * fit - s * t / 2) / 2, root = (d - s * fit + s * t / 2) / 2;
    return { inside: inside, d: d, len: len, h: b ? Math.min(1.5, Math.max(0.5, d * 0.04)) : 0, ot: inside ? tip : tip + w, it: inside ? tip - w : tip, or: inside ? root : root + w, ir: inside ? root - w : root };
  };
  var A = end(vals.a_type || "outside", n("a_d", 35), n("a_len", 30)), B = end(vals.b_type || "inside", n("b_d", 57.2), n("b_len", 35)), down = A.or >= B.or, P = down ? A : B, Q = down ? B : A;
  var st = Math.min(2, Math.max(1, Math.min(A.d, B.d) * 0.06)), ro = Math.abs(P.or - Q.or) < st && (A.inside || B.inside) ? Math.max(P.or, Q.or) + st : (P.or + Q.or) / 2;
  var ri = Math.abs(P.ir - Q.ir) < st && (!A.inside || !B.inside) ? Math.min(P.ir, Q.ir) - st : (P.ir + Q.ir) / 2;
  var mid = Math.max(3, 2.1 * Math.max(Math.abs(ro - P.or), Math.abs(ro - Q.or), Math.abs(ri - P.ir), Math.abs(ri - Q.ir))), tot = P.len + mid + Q.len;
  // outside of an end, from tip to root: [radius, distance from the tip]
  var outer = function(e) {
    if (!e.h) return [[e.ot - 0.5, 0], [e.ot, 0.6], [e.or, e.len]];
    var c = Math.max(2, Math.round(e.len / Math.max(4, e.h * 5))), p = (e.len - 1) / c, o = [];
    for (var k = 0; k < c; k++) o.push([e.ot - 0.15, k * p], [e.ot + e.h, (k + 1) * p - e.h - 0.2], [e.ot - 0.15, (k + 1) * p]);
    return o.concat([[e.or, e.len]]);
  };
  var prof = outer(P).concat([[ro, P.len + mid / 2]], outer(Q).reverse().map(function(q) { return [q[0], tot - q[1]]; }), [[Q.it, tot], [Q.ir, tot - Q.len], [ri, P.len + mid / 2], [P.ir, P.len], [P.it, 0]]);
  var SW = 380, SH = 230, wide = Math.max.apply(null, prof.map(function(q) { return q[0]; })), sc = Math.min((SH - 50) / tot, 150 / (2 * wide)), cx = 150, X = function(x) { return cx + x * sc; }, Y = function(z) { return SH - 26 - z * sc; };
  var svg = VIS.svgOpen(SW, SH);
  svg += VIS.poly([[P.it, 0], [P.ir, P.len], [ri, P.len + mid / 2], [Q.ir, tot - Q.len], [Q.it, tot], [-Q.it, tot], [-Q.ir, tot - Q.len], [-ri, P.len + mid / 2], [-P.ir, P.len], [-P.it, 0]].map(function(q) { return [X(q[0]), Y(q[1])]; }), "#1e293b");
  [-1, 1].forEach(function(s) { svg += VIS.poly(prof.map(function(q) { return [X(s * q[0]), Y(q[1])]; }), VIS.body2); });
  var lab = function(e, z0, z1, name) { return VIS.dimV(X(wide) + 12, Y(z1), Y(z0), name + ": " + (e.inside ? "inside a " : "over a ") + VIS.f1(e.d) + " mm " + (e.inside ? "hose" : "pipe"), e === A ? "#93c5fd" : "#6ee7b7"); };
  svg += lab(P, 0, P.len, down ? "1st" : "2nd") + lab(Q, tot - Q.len, tot, down ? "2nd" : "1st") + VIS.dimH(X(-wide), X(wide), SH - 9, VIS.f1(2 * wide) + " mm", "#fcd34d") + '</svg>';
  var bore = 2 * Math.min(P.it, P.ir, Q.it, Q.ir, ri), warn = [];
  if (bore < 2) warn.push("The opening is under 2 mm wide. Use a thinner wall.");
  if (barbs && !A.inside && !B.inside) warn.push("Barbs only go on an end that fits inside a hose. Neither end does.");
  card.innerHTML = VIS.title("Hose adapter — cut in half") + svg + VIS.info("Narrowest opening " + VIS.f1(bore) + " mm, " + VIS.f1(tot) + " mm tall. Measure the outside of a pipe, or the inside of a hose.") + VIS.warn(warn) +
    VIS.slider("First end (mm)", "a_d", 5, 130, 0.5, A.d, "#93c5fd") + VIS.slider("Second end (mm)", "b_d", 5, 130, 0.5, B.d, "#6ee7b7") + VIS.slider("Taper (mm)", "taper", 0, 3, 0.1, taper, "#fcd34d");
}

// ============================================================================
// TOOL & BATTERY HOLDERS: from above, same layout as 42_tool_holders.scad
// ============================================================================
function renderToolHolder2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, type = vals.holder || "drill", rows = Math.max(1, Math.round(n("rows", 2))), across = Math.round(n("across", 6)), clr = n("clearance", 0.4);
  var range = function(a, b, s) { var o = []; for (var i = a; i <= b + 1e-9; i += s) o.push(i); return o; }, frac = function(a, b) { while (a % 2 === 0 && b > 1) { a /= 2; b /= 2; } return a + "/" + b; };
  var set = { mm10: range(1, 10, 0.5), mm13: range(1, 13, 0.5), mm10w: range(1, 10, 1), in4: range(4, 16, 1), in8: range(4, 32, 2), in29: range(4, 32, 1) }[vals.drill_set || "mm10"], inch = /^in/.test(vals.drill_set || "");
  var bat = { aaa: [10.5, 0], aa: [14.5, 0], c: [26.2, 0], d: [34.2, 0], "9v": [26.5, 17.5], "18650": [18.6, 0], "21700": [21.7, 0], cr123: [17, 0] }[vals.battery || "aa"];
  var sock = type === "socket", drill = type === "drill", G = sock ? 0 : n("gap", 3), extra = sock ? 0 : clr, one = type === "bits" ? 7.33 : sock ? n("socket_pitch", 24) : type === "battery" ? bat[0] : n("item_d", 10), dep = type === "battery" ? bat[1] : 0;
  var items = drill ? set.map(function(x) { return inch ? [x / 64 * 25.4, frac(x, 64)] : [x, String(x)]; }) : range(1, across * rows, 1).map(function() { return [one, ""]; });
  var per = Math.ceil(items.length / rows), R = [], y = 3;
  for (var i = 0; i < items.length; i += per) R.push(items.slice(i, i + per));
  var cell = function(it) { var em = it[1].split("").reduce(function(a, c) { return a + (c === "/" ? 0.36 : c === "." ? 0.3 : 0.556); }, 0); return Math.max(it[0] + extra + G, drill ? em * 4.62 + 1.6 : 0); };
  var widths = R.map(function(r) { return r.reduce(function(a, it) { return a + cell(it); }, 0); }), W = Math.max.apply(null, widths) + 6;
  var dy = R.map(function(r) { return (dep || Math.max.apply(null, r.map(function(it) { return it[0]; }))) + extra + G + (drill ? 5 : 0); }), DY = dy.reduce(function(a, b) { return a + b; }, 0) + 6 - G / 2, wall = vals.mount === "wall" ? 5 : vals.mount === "cleat" ? 4 : 0;
  var SW = 380, sc = Math.min((SW - 50) / W, 170 / (DY + wall)), SH = (DY + wall) * sc + 40, X = function(x) { return SW / 2 + 12 + x * sc; }, Y = function(v) { return 10 + (DY + wall - v) * sc; };
  var box = function(x, v, w, h, f, rx) { return '<rect x="' + X(x).toFixed(1) + '" y="' + Y(v + h).toFixed(1) + '" width="' + (w * sc).toFixed(1) + '" height="' + (h * sc).toFixed(1) + '" rx="' + (rx || 0) + '" fill="' + f + '"/>'; };
  var svg = VIS.svgOpen(SW, SH.toFixed(0)), shades = ["#475569", "#566378", "#64748b", "#7c8ba1"];
  if (vals.mount === "cleat") (W < 90 ? [0] : [20 - W / 2, W / 2 - 20]).forEach(function(x) { svg += VIS.poly([[x - 6, DY], [x - 9, DY + 4], [x + 9, DY + 4], [x + 6, DY]].map(function(q) { return [X(q[0]), Y(q[1])]; }), "#fbbf24"); });
  else if (wall) svg += box(-W / 2, DY, W, wall, "#94a3b8");
  R.forEach(function(r, k) {
    var y0 = k ? y - G / 2 : 0; svg += box(-W / 2, y0, W, DY - y0, shades[Math.min(3, k + 4 - R.length)]);
    var x = -widths[k] / 2, yc = y + dy[k] - G - (dy[k] - G - (drill ? 5 : 0)) / 2;
    r.forEach(function(it) {
      var c = cell(it), d = it[0] + extra; x += c / 2;
      if (sock) { var s = n("drive", 9.525); svg += '<circle cx="' + X(x).toFixed(1) + '" cy="' + Y(yc).toFixed(1) + '" r="' + (one / 2 * sc - 1).toFixed(1) + '" fill="none" stroke="#cbd5e1" stroke-dasharray="3,3"/>' + box(x - s / 2, yc - s / 2, s, s, "#fbbf24", 1); }
      else if (dep) svg += box(x - d / 2, yc - (dep + clr) / 2, d, dep + clr, VIS.hole, 2);
      else if (type === "bits") svg += VIS.poly([0, 60, 120, 180, 240, 300].map(function(a) { a *= Math.PI / 180; return [X(x + d / 2 * Math.cos(a)), Y(yc + d / 2 * Math.sin(a))]; }), VIS.hole);
      else svg += '<circle cx="' + X(x).toFixed(1) + '" cy="' + Y(yc).toFixed(1) + '" r="' + (d / 2 * sc).toFixed(1) + '" fill="' + VIS.hole + '"/>';
      if (drill) svg += '<text x="' + X(x).toFixed(1) + '" y="' + (Y(yc - d / 2 - 2.9) + 1.3 * sc).toFixed(1) + '" font-size="' + Math.max(5, 3.4 * 1.25 * sc).toFixed(1) + '" fill="#f8fafc" text-anchor="middle" font-family="sans-serif">' + it[1] + '</text>';
      x += c / 2;
    });
    y += dy[k];
  });
  svg += VIS.dimH(X(-W / 2), X(W / 2), SH - 10, VIS.f1(W) + " mm", "#93c5fd") + VIS.dimV(X(-W / 2) - 8, Y(DY + wall), Y(0), VIS.f1(DY + wall), "#6ee7b7", "left") + '</svg>';
  card.innerHTML = VIS.title("Tool holder — from above, front at the bottom") + svg + VIS.info(items.length + (sock ? " square posts; dashed circles show the room for each socket." : " holes in " + R.length + (R.length === 1 ? " row." : " rows, each " + VIS.f1(n("row_step", 10)) + " mm higher than the one in front.")) + (vals.mount === "cleat" ? " Yellow: ridges that slide into the cleat hangers." : "")) +
    VIS.slider("Rows", "rows", 1, 6, 1, rows, "#6ee7b7") + (drill ? "" : VIS.slider("How many across", "across", 1, 14, 1, across, "#93c5fd")) + VIS.slider("Row step (mm)", "row_step", 0, 30, 1, n("row_step", 10), "#fcd34d");
}

// ============================================================================
// FRENCH CLEATS: side view on the wall, same numbers as 43_french_cleats.scad
// ============================================================================
function renderFrenchCleat2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, part = vals.part || "rail", T = n("cleat_t", 12), N = 12, warn = [], info = "", ctl = "";
  var RH = part === "rail" ? Math.max(n("rail_h", 40), T + 18) : Math.max(40, T + 18), W = n("width", 120), D = n("depth", 80), arm = n("arm_len", 60), tip = n("tip_h", 15), BH = n("bin_h", 60);
  var reach = part === "rail" ? T + 10 : part === "hook" ? T + 10 + arm : part === "shelf" ? T + D : part === "bin" ? T + 8 + D : T + 6;
  var top = part === "bin" ? Math.max(N, N - 56 + BH) : N, low = part === "rail" ? -RH : Math.min(-RH, part === "shelf" ? N - 58 : N - 60) - (part === "hook" ? 0 : 0);
  var SW = 380, SH = 220, sc = Math.min(3, (SW - 120) / (reach + 8), (SH - 50) / (top - low + 8)), x0 = 60, X = function(y) { return x0 + y * sc; }, Y = function(z) { return 14 + (top + 2 - z) * sc; };
  var pg = function(p, f) { return VIS.poly(p.map(function(q) { return [X(q[0]), Y(q[1])]; }), f); }, bx = function(y, z, w, h, f) { return pg([[y, z], [y + w, z], [y + w, z + h], [y, z + h]], f); };
  var svg = VIS.svgOpen(SW, SH), G = 1.5, item = VIS.body2;
  svg += '<rect x="' + (x0 - 14) + '" y="6" width="14" height="' + (SH - 32) + '" fill="#334155"/>';
  svg += pg([[0, -RH], [T, -RH], [T, -1.5], [T - 1.5, -1.5], [0, -T]], part === "rail" ? VIS.body2 : "#92703f");
  var hook = function(to) { return pg([[to, N], [to, 0], [T, 0], [G + 1.5, G + 1.5 - T], [G, G + 1.5 - T], [G, N]], item); };
  if (part === "rail") {
    var z = -T - (RH - T) / 2, L = n("rail_len", 200), cnt = L < 45 ? 1 : Math.max(2, Math.ceil((L - 30) / Math.max(20, n("screw_gap", 100))) + 1);
    svg += bx(-12 / sc, z - 2.2, T + 12 / sc, 4.4, "#fbbf24") + pg([[T, z - 4.7], [T, z + 4.7], [T - 2.5, z + 2.2], [T - 2.5, z - 2.2]], "#fbbf24");
    svg += VIS.dimV(X(T) + 14, Y(0), Y(-RH), VIS.f1(RH) + " mm", "#6ee7b7") + VIS.dimH(X(0), X(T), SH - 9, VIS.f1(T) + " mm", "#93c5fd");
    // the rail from the front
    var fx = 200, fw = 165, fs = fw / L, fh = Math.min(60, RH * fs); svg += '<rect x="' + fx + '" y="80" width="' + fw + '" height="' + fh.toFixed(1) + '" rx="1" fill="' + VIS.body2 + '"/>';
    for (var i = 0; i < cnt; i++) svg += '<circle cx="' + (fx + (cnt === 1 ? L / 2 : 15 + i * (L - 30) / (cnt - 1)) * fs).toFixed(1) + '" cy="' + (80 + fh * (T + (RH - T) / 2) / RH).toFixed(1) + '" r="3" fill="#fbbf24"/>';
    svg += VIS.dimH(fx, fx + fw, 80 + fh + 22, VIS.f1(L) + " mm, from the front", "#93c5fd");
    info = "Sloped edge up, groove against the wall. " + cnt + " wall screws. Leave " + VIS.f1(T + N + 3) + " mm free above the rail so parts can lift off.";
    if (n("rail_h", 40) < RH) warn.push("That rail is too low for this cleat thickness: using " + VIS.f1(RH) + " mm.");
    ctl = VIS.slider("Rail length (mm)", "rail_len", 50, 350, 10, L, "#93c5fd") + VIS.slider("Rail height (mm)", "rail_h", 30, 80, 1, n("rail_h", 40), "#6ee7b7");
  } else {
    if (part === "hook") {
      var AR = Math.max(12, Math.min(26, 8 + arm * 0.12)), e = T + 10 + arm;
      svg += hook(T + 1) + bx(T, -52, 10, 64, item) + pg([[T + 5, -52], [e - 4, AR - 62], [e, AR - 58], [e, AR - 52], [T + 5, AR - 52]], item) + (tip > 0 ? bx(e - 8, AR - 58, 8, tip + 6, item) : "");
      svg += VIS.dimH(X(T + 10), X(e), SH - 9, VIS.f1(arm) + " mm", "#93c5fd"); info = "Prints lying on its side, so the layers run along the arm.";
      ctl = VIS.slider("Arm length (mm)", "arm_len", 20, 200, 5, arm, "#93c5fd") + VIS.slider("Tip height (mm)", "tip_h", 0, 40, 1, tip, "#fcd34d") + VIS.slider("Hook width (mm)", "hook_w", 8, 50, 1, n("hook_w", 20), "#6ee7b7");
      if (arm > 100) warn.push("A long arm pulls hard on the rail. Keep the load light, or screw the rail into studs.");
    } else if (part === "shelf") {
      svg += pg([[T + 5, N - 58], [T + 7, N - 58], [T + D - 5, N - 9], [T + D - 5, N - 6], [T + 5, N - 6]], VIS.body) + hook(T + 1) + bx(T, N - 58, 5, 58, item) + bx(T, N - 6, D, 6, item);
      if (vals.openings && vals.openings !== "none") { var H = Math.min(n("hole", 14), D - 13, W - 16), c = T + 5 + (D - 5) / 2, h = vals.openings === "round" ? H / 2 : (D - 17) / 2, u = vals.openings === "u_slot"; svg += bx(u ? T + 10 : c - h, N - 6, u ? D - 10 : 2 * h, 6, "#475569"); }
      svg += VIS.dimH(X(T), X(T + D), SH - 9, VIS.f1(D) + " mm deep, " + VIS.f1(W) + " mm wide", "#93c5fd"); info = "Prints upside down, with the smooth top on the bed." + (vals.openings && vals.openings !== "none" ? " The dark part of the shelf is where the openings are." : "");
    } else if (part === "bin") {
      var b = N - 56, w = n("bin_wall", 2), y0 = T + 8;
      svg += hook(T + 1) + bx(T, N - 60, 8, 60, item) + bx(y0 - 4, b, 4, Math.max(BH, 30), "#fbbf24") + bx(y0, b, D, BH, VIS.body) + bx(y0 + 3, b + 2.4, D - 3 - w, BH - 2.4, VIS.hole);
      svg += VIS.dimH(X(y0), X(y0 + D), SH - 9, VIS.f1(D) + " mm deep, " + VIS.f1(W) + " mm wide", "#93c5fd") + VIS.dimV(X(y0 + D) + 12, Y(b + BH), Y(b), VIS.f1(BH), "#6ee7b7");
      info = "Yellow: the ridge on the bin that slides down into " + (W < 90 ? "its hanger." : "two hangers."); ctl = VIS.slider("Bin height (mm)", "bin_h", 20, 150, 5, BH, "#6ee7b7");
    } else {
      svg += hook(T + 1) + bx(T, N - 60, 6, 60, item);
      [-T - 6, N - 51].forEach(function(z) { svg += bx(T, z - 2.2, 6 + 16 / sc * 1.5, 4.4, "#fbbf24") + pg([[T, z - 4.7], [T, z + 4.7], [T + 2.5, z + 2.2], [T + 2.5, z - 2.2]], "#fbbf24"); });
      svg += VIS.dimV(X(T + 6) + 40, Y(N), Y(N - 60), "60 mm", "#6ee7b7"); info = "Screws go in from behind, with their heads flush, into whatever you want to hang. Plate: " + VIS.f1(W) + " mm wide.";
    }
    if (part !== "hook") ctl = VIS.slider("Width (mm)", "width", 40, 300, 5, W, "#93c5fd") + (part === "plate" ? "" : VIS.slider("Depth (mm)", "depth", 30, 180, 5, D, "#fcd34d")) + ctl;
    if ((part === "shelf" || part === "bin") && D > 120) warn.push("Weight this far out pulls hard on the rail. Keep the load light, or screw the rail into studs.");
  }
  card.innerHTML = VIS.title(part === "rail" ? "Wall rail — from the side and front" : "On the wall rail — from the side") + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) + ctl;
}

// ============================================================================
// PIPE CONNECTORS: cut open, from above, same numbers as 44_pipe_connectors.scad
// ============================================================================
function renderPipeConnector2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, on = function(k, d) { return vals[k] === undefined ? d : String(vals[k]) !== "false"; };
  var type = vals.fitting_type || "elbow", single = type === "foot" || type === "cap", od = n("od", 21.34), DB = single || n("od_b", 0) <= 0 ? od : n("od_b", 0), big = Math.max(od, DB), c = n("clearance", 0.3), wall = n("wall", 4);
  var OW = big + c + 2 * wall, L = n("depth", 0) > 0 ? n("depth", 0) : Math.max(20, Math.round(big * 1.1)), ang = type === "angle" ? Math.min(170, Math.max(45, n("angle", 135))) : 90;
  var up = type === "corner" || type === "tee_up" || type === "cross_up", thru = on("through", false) && /^(tee|cross)/.test(type), hold = vals.hold || "screw", hs = { none: 0, screw: 4.5, m5: 5.5, q1420: 6.9, m6: 6.6 }[hold] || 0;
  var arms = { elbow: [[0, od], [90, DB]], angle: [[0, od], [ang, DB]], tee: [[0, od], [180, od], [90, DB]], cross: [[0, od], [180, od], [90, DB], [270, DB]], corner: [[0, od], [90, od]], tee_up: [[0, od], [180, od], [90, od]],
    cross_up: [[0, od], [180, od], [90, DB], [270, DB]], joiner: [[0, od], [180, DB]], foot: [[90, od]], cap: [[90, od]] }[type] || [];
  var base = type === "foot" ? 6 : 3, stop = single ? base : type === "joiner" ? 1.5 : ((big + c) / 2 + 1.5) / Math.tan(ang / 2 * Math.PI / 180), RL = stop + L, out = L * 0.6, warn = [];
  // [x, y] at distance t along direction a, s to its left
  var at = function(a, t, s) { a *= Math.PI / 180; return [t * Math.cos(a) - s * Math.sin(a), t * Math.sin(a) + s * Math.cos(a)]; };
  var FSc = { s8: 9.4, s10: 11, q14: 13.4 }[vals.foot_screw] || 11, FSh = { s8: 4.5, s10: 5.5, q14: 6.8 }[vals.foot_screw] || 5.5, FR = OW / 2 + FSc / 2 + 3, FW = (FR * Math.SQRT2 + FSc + 5) / 2;
  var ext = [[-OW / 2, single ? 0 : -OW / 2], [OW / 2, single ? 0 : OW / 2]]; if (type === "foot") ext.push([-FW, 0], [FW, 0]);
  arms.forEach(function(a) { [-1, 1].forEach(function(k) { ext.push(at(a[0], RL + out, k * OW / 2)); }); });
  var xs = ext.map(function(p) { return p[0]; }), ys = ext.map(function(p) { return p[1]; }), x0 = Math.min.apply(null, xs), x1 = Math.max.apply(null, xs), y0 = Math.min.apply(null, ys), y1 = Math.max.apply(null, ys);
  var SW = 380, SH = 230, sc = Math.min((SW - 110) / (x1 - x0), (SH - 46) / (y1 - y0), 4), X = function(x) { return SW / 2 + (x - (x0 + x1) / 2) * sc; }, Y = function(y) { return (SH - 26) / 2 - (y - (y0 + y1) / 2) * sc; };
  var strip = function(a, s, e, w, f) { return VIS.poly([at(a, s, -w / 2), at(a, e, -w / 2), at(a, e, w / 2), at(a, s, w / 2)].map(function(p) { return [X(p[0]), Y(p[1])]; }), f); };
  var svg = VIS.svgOpen(SW, SH);
  if (type === "foot") {
    svg += VIS.poly([[-FW, 0], [FW, 0], [FW, 6], [-FW, 6]].map(function(p) { return [X(p[0]), Y(p[1])]; }), VIS.body2);
    [-1, 1].forEach(function(k) { var q = k * FR / Math.SQRT2, h = FSh / 2, H = FSc / 2; svg += VIS.poly([[q - h, 0], [q + h, 0], [q + h, 6 - (H - h)], [q + H, 6], [q - H, 6], [q - h, 6 - (H - h)]].map(function(p) { return [X(p[0]), Y(p[1])]; }), VIS.hole); });
  }
  if (!single && on("brace", true) && type !== "joiner") arms.forEach(function(a) { arms.forEach(function(b) {
    var d = b[0] - a[0], p = a[0], q = b[0]; if (d === 270) { p = -90; q = 0; } else if (d <= 0 || d >= 171) return;
    var f = Math.min(RL * 0.99, OW / 2 / Math.tan((q - p) / 2 * Math.PI / 180) + L * 0.55), k = OW / 2 - 1;
    svg += VIS.poly([[0, 0], at(p, f, 0), at(p, f, k), at(q, f, -k), at(q, f, 0)].map(function(v) { return [X(v[0]), Y(v[1])]; }), VIS.body);
  }); });
  arms.forEach(function(a) { svg += strip(a[0], single ? 0 : -OW / 2 * (type === "joiner" || type === "angle" ? 0 : 1), RL, OW, VIS.body2); });
  if (type === "angle") svg += '<circle cx="' + X(0).toFixed(1) + '" cy="' + Y(0).toFixed(1) + '" r="' + (OW / 2 * sc).toFixed(1) + '" fill="' + VIS.body2 + '"/>';
  arms.forEach(function(a) { svg += strip(a[0], stop, RL, a[1] + c, VIS.hole); });
  arms.forEach(function(a) { svg += strip(a[0], stop + 0.3, RL + out, a[1], "#92703f"); });
  if (thru) svg += strip(0, -RL - out, RL + out, od + c, VIS.hole) + strip(0, -RL - out, RL + out, od, "#92703f");
  if (hs) arms.forEach(function(a) {
    if (single) { var z = base + L * 0.7; var p = [[(hold === "screw" ? od / 2 - 4 : -OW / 2 - 3), z - hs / 2], [OW / 2 + 3, z - hs / 2], [OW / 2 + 3, z + hs / 2], [(hold === "screw" ? od / 2 - 4 : -OW / 2 - 3), z + hs / 2]]; svg += VIS.poly(p.map(function(q) { return [X(q[0]), Y(q[1])]; }), "#fbbf24"); }
    else { var p2 = at(a[0], stop + L * 0.65, 0); svg += '<circle cx="' + X(p2[0]).toFixed(1) + '" cy="' + Y(p2[1]).toFixed(1) + '" r="' + (hs / 2 * sc).toFixed(1) + '" fill="#fbbf24"/>'; }
  });
  if (up) { var rr = (DB / 2 * sc).toFixed(1), C = 'cx="' + X(0).toFixed(1) + '" cy="' + Y(0).toFixed(1) + '"'; svg += vals.shape === "square" ? strip(0, -DB / 2, DB / 2, DB, "#c49a5e") : '<circle ' + C + ' r="' + rr + '" fill="#c49a5e"/>'; svg += '<text x="' + X(0).toFixed(1) + '" y="' + (Y(0) + 4).toFixed(1) + '" font-size="11" fill="#0b1220" text-anchor="middle" font-family="sans-serif">up</text>'; }
  if (single) svg += VIS.dimV(X(x1) + 14, Y(RL), Y(base), VIS.f1(L) + " mm", "#6ee7b7") + VIS.dimH(X(type === "foot" ? -FW : -OW / 2), X(type === "foot" ? FW : OW / 2), SH - 9, VIS.f1(type === "foot" ? 2 * FW : OW) + " mm", "#93c5fd");
  else svg += VIS.dimH(X(stop), X(RL), SH - 9, VIS.f1(L) + " mm in", "#93c5fd");
  if (type === "angle" && ang !== n("angle", 135)) warn.push("The angle has to be between 45° and 170°.");
  if (thru && hold === "none") warn.push("Nothing stops the through pipe from sliding. Glue it, or choose screws or bolts.");
  var info = (single ? "" : type === "joiner" ? "The two pipes end 3 mm apart. " : "Each pipe ends " + VIS.f1(stop) + " mm from the center" + (thru ? ", except the main pipe, which runs through. " : ". ")) + "Brown: your pipe" + (hs ? "; yellow: the " + (hold === "screw" ? "screws" : "bolts") : "") + ". For frames, not for water, gas or air.";
  card.innerHTML = VIS.title(single ? "Pipe " + (type === "foot" ? "foot" : "end cap") + " — cut in half" : "Pipe connector — cut open, from above") + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) +
    VIS.slider("Pipe size (mm)", "od", 8, 50, 0.1, od, "#fcd34d") + VIS.slider("Depth (mm, 0 = automatic)", "depth", 0, 80, 1, n("depth", 0), "#93c5fd") + VIS.slider("Wall (mm)", "wall", 2, 8, 0.5, wall, "#6ee7b7") + (type === "angle" ? VIS.slider("Angle (°)", "angle", 45, 170, 1, ang, "#c4b5fd") : "");
}

// ============================================================================
// SHAFT COUPLERS: same numbers as 45_shaft_couplers.scad
// ============================================================================
function renderShaftCoupler2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, A = n("shaft_a", 5), B = n("shaft_b", 8), c = n("clearance", 0.1), ex = n("extra_wall", 0), big = Math.max(A, B), rigid = (vals.coupler || "rigid") === "rigid";
  var SC = { m3: [3.4, 6, 3, 5.5, 2.4, "M3"], m4: [4.5, 7.4, 4, 7, 3.2, "M4"], m5: [5.5, 9, 5, 8, 4.7, "M5"], n8: [4.5, 7.3, 4.2, 8.75, 3.3, "#8-32"], n10: [5.2, 8.4, 4.9, 9.6, 3.3, "#10-24"], q1420: [6.8, 10, 6.4, 11.2, 5.6, '1/4"-20'] }[vals.screw] || [3.4, 6, 3, 5.5, 2.4, "M3"];
  var NC = (SC[3] + 0.3) / Math.cos(Math.PI / 6), PK = Math.max(SC[1] + 0.6, NC), DM = big + c, SW = 380, SH = 210, svg = VIS.svgOpen(SW, SH), warn = [], info, gl;
  var rect = function(x, y, w, h, f, rx) { return '<rect x="' + x.toFixed(1) + '" y="' + y.toFixed(1) + '" width="' + w.toFixed(1) + '" height="' + h.toFixed(1) + '" rx="' + (rx || 0) + '" fill="' + f + '"/>'; };
  var circ = function(x, y, q, f, e) { return '<circle cx="' + x.toFixed(1) + '" cy="' + y.toFixed(1) + '" r="' + q.toFixed(1) + '" fill="' + f + '"' + (e || "") + '/>'; };
  if (rigid) {
    var SX = DM / 2 + 1.2 + SC[0] / 2, W = 2 * (SX + PK / 2 + 2 + ex), HH = Math.max(DM / 2 + 3 + ex, SC[2] + 5.5, SC[4] + 5.5), PX = PK + 2; gl = Math.max(n("grip", 0), Math.ceil(Math.max(2 * PK + 5, 1.5 * big)));
    // one half from above with both shafts lying in it, and the end view
    var sc = Math.min(200 / (2.7 * gl), (SH - 45) / W, 5), x0 = 28 + 0.35 * gl * sc, cy = (SH - 24) / 2, xc = x0 + gl * sc;
    svg += rect(x0, cy - W / 2 * sc, 2 * gl * sc, W * sc, VIS.body2, 2) + rect(x0 - 0.35 * gl * sc, cy - A / 2 * sc, (1.35 * gl - 1) * sc, A * sc, "#c49a5e") + rect(xc + sc, cy - B / 2 * sc, (1.35 * gl - 1) * sc, B * sc, "#cbd5e1");
    [-1, 1].forEach(function(s) { [-1, 1].forEach(function(t) { [-1, 1].forEach(function(k) { svg += circ(xc + (t * (gl / 2 + 0.5) + k * PX / 2) * sc, cy + s * SX * sc, SC[0] / 2 * sc, "#fbbf24"); }); }); });
    svg += VIS.dimH(x0, xc, SH - 9, VIS.f1(gl) + " mm grip", "#93c5fd");
    var s2 = Math.min(105 / W, (SH - 70) / (2 * HH), 5), ex0 = 310, H2 = HH * s2, ey = cy;
    svg += rect(ex0 - W / 2 * s2, ey - H2, W * s2, H2 - 0.4 * s2, VIS.body2, 2) + rect(ex0 - W / 2 * s2, ey + 0.4 * s2, W * s2, H2 - 0.4 * s2, VIS.body, 2) + circ(ex0, ey, big / 2 * s2, "#cbd5e1");
    [-1, 1].forEach(function(s) { var x = ex0 + s * SX * s2; svg += rect(x - SC[0] / 2 * s2, ey - H2, SC[0] * s2, 2 * H2, "#fbbf24") + rect(x - SC[1] / 2 * s2, ey - H2 + 0.4 * s2, SC[1] * s2, SC[2] * s2, "#fbbf24") + rect(x - SC[3] / 2 * s2, ey + H2 - (SC[4] + 0.6) * s2, SC[3] * s2, SC[4] * s2, "#b45309"); });
    svg += VIS.dimH(ex0 - W / 2 * s2, ex0 + W / 2 * s2, SH - 9, VIS.f1(W) + " mm", "#6ee7b7");
    info = "Left: one half with both shafts in it. Right: the end, bolted together with 8 " + SC[5] + " screws and nuts. The small gap lets the halves squeeze the shafts.";
  } else {
    var hs = function(d) { return (d + c) / 2 + 1 + SC[0] / 2; }, HC = 4 + SC[0] * 0.4;
    var JR = Math.max.apply(null, [A, B].map(function(d) { return Math.max(hs(d) + PK / 2 + 1.6, Math.hypot(hs(d) + SC[0] / 2, HC + 1.5) + 0.5, d / 2 + 5); })) + ex, JH = Math.max(7, JR * 0.55), ARM = Math.max(3, JR * 0.3), RIN = Math.max(big / 2 + 1.5, JR * 0.42);
    gl = Math.max(n("grip", 0), PK + 5, 1.4 * big);
    var S = Math.min(185 / (2 * gl + JH + 14), (SH - 50) / (2 * JR), 5), xa = 22 + 7 * S, my = (SH - 24) / 2, xb = xa + (gl + JH + 0.5) * S;
    svg += rect(xa - 7 * S, my - A / 2 * S, (gl + 6) * S, A * S, "#c49a5e") + rect(xa, my - JR * S, gl * S, 2 * JR * S, VIS.body2, 2) + rect(xb, my - JR * S, gl * S, 2 * JR * S, VIS.body, 2) + rect(xb + S, my - B / 2 * S, (gl + 6) * S, B * S, "#cbd5e1");
    svg += rect(xa + gl * S, my - JR * S, JH * S, (JR - ARM / 2) * S, VIS.body2) + rect(xa + (gl + 0.5) * S, my + ARM / 2 * S, JH * S, (JR - ARM / 2) * S, VIS.body) + rect(xa + (gl + 0.25) * S, my - ARM / 2 * S, JH * S, ARM * S, "#f472b6");
    svg += rect(xa + S, my - A / 2 * S, (gl - S / S) * S, A * S, "#c49a5e") + [xa, xb].map(function(x, i) { return circ(x + gl / 2 * S, my - hs(i ? B : A) * S, SC[0] / 2 * S, "#fbbf24"); }).join("");
    svg += VIS.dimH(xa, xa + gl * S, SH - 9, VIS.f1(gl) + " mm grip", "#93c5fd");
    // jaws and spider from the end
    var k = Math.min((SH - 50) / 2, 60) / JR, ox = 305, pt = function(r0, a) { a *= Math.PI / 180; return [ox + r0 * k * Math.cos(a), my - r0 * k * Math.sin(a)]; };
    for (var j = 0; j < 6; j++) { var a0 = j * 60, o = [], da = function(r0) { return Math.asin(ARM / 2 / r0) * 180 / Math.PI; }, d1 = da(JR), d0 = Math.min(29, da(RIN)); for (var t = -30 + d1; t <= 30 - d1 + 0.01; t += (60 - 2 * d1) / 6) o.push(pt(JR, a0 + t)); svg += VIS.poly(o.concat([pt(RIN, a0 + 30 - d0), pt(RIN, a0 - 30 + d0)]), j % 2 ? VIS.body : VIS.body2); 
      var b = (a0 + 30) * Math.PI / 180, nx = -Math.sin(b) * ARM / 2, ny = Math.cos(b) * ARM / 2, q = function(r0, s) { return [ox + (r0 * Math.cos(b) + s * nx) * k, my - (r0 * Math.sin(b) + s * ny) * k]; }; svg += VIS.poly([q(0, 1), q(JR, 1), q(JR, -1), q(0, -1)], "#f472b6"); }
    svg += circ(ox, my, (RIN - 0.3) * k, "#f472b6") + circ(ox, my, big * 0.3 * k, VIS.hole) + VIS.dimH(ox - JR * k, ox + JR * k, SH - 9, VIS.f1(2 * JR) + " mm", "#6ee7b7");
    info = "Pink: the TPU spider between the jaws. It takes up small errors in how the shafts line up. One " + SC[5] + " screw clamps each hub.";
  }
  if (n("flat_a", 0) >= A / 2 || n("flat_b", 0) >= B / 2) warn.push("That flat cuts away half the shaft or more. Measure how much is missing, not how much is left.");
  warn.push("For hand cranks and slow, light drives. Not for power tools or fast motors.");
  card.innerHTML = VIS.title(rigid ? "Rigid coupler" : "Flexible coupler — from the side and the end") + svg + '</svg>' + VIS.info(info) + VIS.warn(warn) +
    VIS.slider("First shaft (mm)", "shaft_a", 3, 20, 0.1, A, "#c49a5e") + VIS.slider("Second shaft (mm)", "shaft_b", 3, 20, 0.1, B, "#cbd5e1") + VIS.slider("Grip length (mm, 0 = automatic)", "grip", 0, 50, 1, n("grip", 0), "#93c5fd");
}

// ============================================================================
// SMALL BOARD CASES: cut along the middle, same numbers as 46_board_cases.scad
// ============================================================================
function renderBoardCase2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); };
  var B = { devkit30: [51.5, 28.3, "ESP32 DevKit V1"], devkitc: [54.4, 27.9, "ESP32-DevKitC"], s3: [69.2, 25.4, "ESP32-S3-DevKitC-1"], c6: [57.9, 25.4, "ESP32-C6-DevKitC-1"], d1mini: [34.3, 25.6, "D1 mini"], pico: [51, 21, "Pico"], nano: [43.2, 17.8, "Nano"], xiao: [21, 17.8, "XIAO"] }[vals.board || "devkit30"] || [Math.max(12, n("board_l", 48)), Math.max(12, n("board_w", 26)), "your board"];
  var c = n("clearance", 0.4), T = n("wall", 2), un = n("under", 10), ov = n("over", 8), IL = B[0] + 2 * c + Math.max(0, n("extra_l", 0)), OL = IL + 2 * T, OW = B[1] + 2 * c + 2 * T, zb = 2 + un, H = zb + 1.6 + ov;
  var hole = n("cable_hole", 6), CD = Math.min(hole, H - 7), CZ = Math.max(3 + CD / 2, Math.min(2 + un / 2, H - 4 - CD / 2)), ears = String(vals.ears) === "true";
  var SW = 380, SH = 200, sc = Math.min((SW - 120) / (OL + (ears ? 22 : 0)), (SH - 50) / (H + 2), 5), x0 = 62 + (ears ? 11 * sc : 0), X = function(x) { return x0 + x * sc; }, Y = function(z) { return SH - 28 - z * sc; };
  var bx = function(x, z, w, h, f) { return '<rect x="' + X(x).toFixed(1) + '" y="' + Y(z + h).toFixed(1) + '" width="' + (w * sc).toFixed(1) + '" height="' + (h * sc).toFixed(1) + '" fill="' + f + '"/>'; };
  var svg = VIS.svgOpen(SW, SH), p = T + c;
  if (ears) svg += bx(-11, 0, OL + 22, 3, VIS.body);
  svg += bx(0, 0, OL, H, VIS.body2) + bx(T, 2, IL, H - 2, VIS.hole) + bx(0, H, OL, 2, "#93c5fd") + bx(T + 0.15, H - 3, 1.2, 3, "#93c5fd") + bx(OL - T - 1.35, H - 3, 1.2, 3, "#93c5fd");
  var uz = zb + 1.6 + 1.6 - 4.5; svg += bx(-0.2, Math.max(uz, 2.6), T + 1.5, Math.min(H, uz + 9) - Math.max(uz, 2.6), VIS.hole);
  if (hole > 0 && CD >= 2) svg += bx(OL - T - 0.2, CZ - CD / 2, T + 0.4, CD, VIS.hole);
  svg += bx(p + 4.5, 2, Math.max(6, B[0] - 9), un, VIS.body);
  if (un >= 8) for (var i = 7; i < B[0] - 7; i += 2.54) svg += bx(p + i, zb - 8.5, 0.64, 8.5, "#fbbf24");
  svg += bx(p, zb, B[0], 1.6, "#10b981") + bx(p - 1.3, zb + 1.6, 8, 3.2, "#cbd5e1");
  [0.25, 0.75].forEach(function(f) { svg += bx(p + B[0] * f - 2.5, zb + 2, 5, ov - 0.4, "rgba(147,197,253,0.7)"); });
  svg += VIS.dimH(X(0), X(OL), SH - 9, VIS.f1(OL) + " mm long, " + VIS.f1(OW) + " mm wide", "#93c5fd") + VIS.dimV(X(OL + (ears ? 11 : 0)) + 12, Y(H + 2), Y(0), VIS.f1(H + 2), "#6ee7b7") + VIS.text(X(0) - 6, Y(zb + 2), "USB", "#cbd5e1", "end", 10) + '</svg>';
  var warn = []; if (ov < 6) warn.push("With so little room above the board, the lid may press on the chip or the USB plug."); if (hole > 0 && CD < hole) warn.push("The cable hole is too big for this case: using " + VIS.f1(CD) + " mm.");
  card.innerHTML = VIS.title("Case for " + B[2] + " — cut along the middle") + svg + VIS.info("Green: the board, resting on two rails between its pins. Blue: the snap-on lid, with fingers that keep the board down. Copies of these boards vary, so measure yours.") + VIS.warn(warn) +
    VIS.slider("Room under the board (mm)", "under", 2, 30, 1, un, "#fbbf24") + VIS.slider("Room above the board (mm)", "over", 5, 30, 1, ov, "#93c5fd") + VIS.slider("Extra length (mm)", "extra_l", 0, 60, 1, n("extra_l", 0), "#6ee7b7");
}

// ============================================================================
// RACEWAY FITTINGS: same numbers as 47_raceway_fittings.scad
// ============================================================================
function renderRacewayFitting2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, f = vals.fitting || "test", rw = vals.raceway || "custom";
  var R = { wm700: [19.05, 16.7], wm500: [19.05, 13.5], cm1: [14.3, 11.1], cm2: [25.4, 12.7], hf16: [23.3, 13.4] }[rw] || [Math.max(8, n("race_w", 19.05)), Math.max(8, n("race_h", 16.7))];
  var c = n("clearance", 0.35), E = n("click", 0.8), G = n("cover_gap", 0.2), ZT = R[1] + 0.4, WI = R[0] + 2 * c, WB = WI + 4, RP = E + 0.15, CI = WB + 2 * (RP + G), CO = CI + 3.2, HP = E + G, HZ = 0.4 + HP + 0.3, RZ = HZ - 0.12;
  var SW = 380, SH = 215, svg = VIS.svgOpen(SW, SH), k = Math.min(195 / CO, (SH - 62) / (ZT + 2), 8), ox = 22 + CO * k / 2, oy = SH - 34;
  var pg = function(pts, col, m) { return VIS.poly(pts.map(function(p) { return [ox + (m || 1) * p[0] * k, oy - p[1] * k]; }), col); };
  var box = function(x, z, w, h, col) { return pg([[x, z], [x + w, z], [x + w, z + h], [x, z + h]], col); };
  // left: cut across the raceway, cover clicked on
  svg += '<rect x="8" y="' + oy + '" width="' + (CO * k + 28).toFixed(1) + '" height="6" fill="#475569"/>' + box(-WB / 2, 0, WB, 2.6, VIS.body);
  svg += box(-R[0] / 2, 0.05, R[0], R[1], "#cbd5e1") + box(-R[0] / 2 + 1, 1, R[0] - 2, R[1] - 2, VIS.hole);
  [1, -1].forEach(function(m) {
    svg += pg([[WI / 2, 0], [WB / 2, 0], [WB / 2, ZT], [WI / 2, ZT]], VIS.body, m) + pg([[WB / 2, RZ], [WB / 2 + RP, RZ + RP], [WB / 2 + RP, RZ + RP + 0.3], [WB / 2, RZ + 2 * RP + 0.3]], "#fbbf24", m);
    svg += pg([[CI / 2, 0.4], [CO / 2, 0.4], [CO / 2, ZT], [CI / 2, ZT]], "#93c5fd", m) + pg([[CI / 2, 0.4], [CI / 2 - HP, 0.4 + HP], [CI / 2 - HP, HZ], [CI / 2, HZ + HP]], "#f472b6", m);
  });
  svg += box(-CO / 2, ZT, CO, 2, "#93c5fd") + VIS.text(ox, oy - R[1] * k / 2 + 4, "raceway", "#cbd5e1", "middle", 10) + VIS.dimH(ox - CO / 2 * k, ox + CO / 2 * k, SH - 9, VIS.f1(CO) + " mm", "#93c5fd");
  // right: the fitting's shape
  var qx = 312, qy = 92, t = Math.min(n("turn_angle", 90), 120), arms = { elbow: [0, 180 - t], tee: [0, 90, 180], cross: [0, 90, 180, 270], end_cap: [0], inside: [0, 90], outside: [180, 270] }[f] || [0, 180];
  var corner = f === "inside" || f === "outside", w = corner ? 14 : 26, bar = function(a, l0, l, h, col) { return '<rect x="' + l0 + '" y="' + (-h / 2) + '" width="' + (l - l0) + '" height="' + h + '" fill="' + col + '" transform="translate(' + qx + ',' + qy + ') rotate(' + (-a) + ')"/>'; };
  if (corner) {
    svg += f === "inside" ? '<path d="M' + (qx - 13) + ',' + (qy - 58) + ' V' + (qy + 13) + ' H' + (qx + 60) + '" fill="none" stroke="#475569" stroke-width="6"/>' : '<rect x="' + (qx - 60) + '" y="' + (qy + 10) + '" width="50" height="50" fill="#475569"/>';
  }
  arms.forEach(function(a) { svg += bar(a, 20, 60, w - 8, "#cbd5e1"); });
  arms.forEach(function(a) { svg += bar(a, 0, 40, w, "#93c5fd"); });
  svg += corner ? '<rect x="' + (qx - 7) + '" y="' + (qy - 7) + '" width="14" height="14" fill="#93c5fd"/>' : '<circle cx="' + qx + '" cy="' + qy + '" r="13" fill="#93c5fd"/>';
  svg += VIS.text(qx, SH - 22, corner ? "from the side" : "from the front", "#94a3b8", "middle", 10) + '</svg>';
  var warn = ["For low-voltage cable only. House wiring needs listed fittings."];
  if (rw !== "custom") warn.unshift("Measure your raceway to be sure. If it isn't " + VIS.f1(R[0]) + " × " + VIS.f1(R[1]) + " mm outside, choose “Any Other”.");
  var NM = { test: "Test piece", elbow: "Flat elbow, " + t + "°", tee: "Tee", cross: "Cross", inside: "Inside corner", outside: "Outside corner", coupling: "Coupling", end_cap: "End cap" };
  card.innerHTML = VIS.title(NM[f] + " — cut across the raceway") + svg + VIS.info((f === "test" ? "Print this first, then use the same fit settings for every fitting. " : "") + "Gray: the base on the wall, with the raceway between its sides. Blue: the cover. Its hooks (pink) catch under the ridges (yellow) by " + E + " mm.") + VIS.warn(warn) +
    (rw === "custom" ? VIS.slider("Raceway width (mm)", "race_w", 10, 45, 0.1, R[0], "#cbd5e1") + VIS.slider("Raceway height (mm)", "race_h", 8, 30, 0.1, R[1], "#cbd5e1") : "") + VIS.slider("Click (mm)", "click", 0.4, 1.3, 0.1, E, "#f472b6");
}

// ============================================================================
// JARS: left half cut open, right half from outside; same numbers as 48_jars.scad
// ============================================================================
function renderJar2D(card, vals) {
  card.style.display = "block";
  var n = function(k, d) { return VIS.num(vals, k, d); }, ID = Math.max(25, n("inner_d", 65)), IH = Math.max(20, n("inner_h", 70)), wall = n("wall", 2), c = n("clearance", 0.3), tx = vals.texture || "diamonds", ts = n("tex_size", 7);
  var ls = vals.lid_style || "screw", lt = vals.lid_top || "plain", MD = { "5x2": 5, "8x3": 8 }[vals.magnet] || 6, MH = /x3$/.test(vals.magnet || "") ? 3 : 2, gas = String(vals.gasket) === "true" && (ls === "screw" || ls === "bayonet") ? 1.3 : 0;
  var TD = { screw: 1.3, bayonet: 1.5, snap: 0.7 }[ls] || 0, NK = { screw: 10, bayonet: 10, snap: 7, slip: 12, hinged: 4.5 }[ls] || 0, pf = n("push_fit", 0.1), CO = ls === "magnet" ? MH + 1.8 : 1;
  var R = ID / 2 + wall, RN = R - 1.8 - c, RO = ls === "plug" ? ID / 2 : ls === "magnet" ? Math.min(ID / 2, R - MD - 2.6) : RN - TD - 1.8, SHO = ID / 2 - RO, HB = Math.max(2 + IH - NK, 2 + SHO + ({ plug: 14, hinged: 12, magnet: 8 }[ls] || 4)), HJ = HB + NK, cap = ts * (tx === "bricks" || tx === "triangles" ? 0.2 : tx === "honeycomb" || tx === "weave" || tx === "pyramids" ? 0.28 : 0.4);
  var DP = tx === "smooth" ? 0 : Math.min(n("tex_depth", 1), cap), RX = R + DP, tall = HJ + (ls === "plug" ? 8 : ls === "magnet" ? 3 + MH : 2.4 + gas), LB = NK ? HB + 0.4 : HB, KD = Math.min(30, Math.max(16, R * 0.65)), topH = tall + (lt === "knob" ? KD / 2 + 1 : 0), SW = 380, SH = 230, k = Math.min(200 / (2 * RX), (SH - 48) / topH, 5), ox = 170, oy = SH - 28, X = function(x) { return ox + x * k; }, Y = function(z) { return oy - z * k; };
  var pg = function(p, col) { return VIS.poly(p.map(function(q) { return [X(q[0]), Y(q[1])]; }), col); }, svg = VIS.svgOpen(SW, SH);
  // jar and lid, cut open
  svg += pg([[0, 0], [-R, 0], [-R, HB]].concat(NK ? [[-RN + TD, HB], [-RN + TD, HJ]] : [], [[-RO, HJ], [-RO, HB - CO], [-ID / 2, HB - SHO - CO], [-ID / 2, 2], [0, 2]]), VIS.body);
  if (ls === "screw") for (var z = HB + 1.5; z < HJ - 1.5; z += 4) svg += pg([[-RN + 1.3, z - 1], [-RN, z + 0.3], [-RN, z + 0.9], [-RN + 1.3, z + 2.2]], VIS.body);
  if (ls === "bayonet") svg += pg([[-RN + 1.5, HB], [-RN, HB], [-RN, HB + 1.6], [-RN + 1.5, HB + 3.1]], VIS.body) + pg([[-RN + 1.5, HB + 5.3], [-RN, HB + 6.8], [-RN, HJ], [-RN + 1.5, HJ]], VIS.body);
  if (ls === "snap") svg += pg([[-RN + 0.7, HB + 2], [-RN, HB + 2.8], [-RN, HB + 3.2], [-RN + 0.7, HB + 4]], "#fcd34d");
  if (ls === "plug") svg += pg([[0, tall], [-R, tall], [-R, HB], [-RO + pf, HB], [-RO + pf, HB - 9], [-RO + pf + 2.6, HB - 9], [-RO + pf + 2.6, tall - 2.4], [0, tall - 2.4]], "#93c5fd");
  else if (ls === "magnet") svg += pg([[0, tall], [-R, tall], [-R, HB], [-RO + 0.4, HB], [-RO + 0.7, HB - 3], [-RO + 2.5, HB - 3], [-RO + 2.5, tall - 2.4], [0, tall - 2.4]], "#93c5fd");
  else svg += pg([[0, tall], [-R, tall], [-R, LB], [-RN - c, LB], [-RN - c, tall - 2.4], [0, tall - 2.4]], "#93c5fd");
  if (ls === "bayonet") svg += pg([[-RN - c, HB + 1.8], [-RN + 1.5 - c, HB + 3.6], [-RN + 1.5 - c, HB + 5.2], [-RN - c, HB + 7]], "#f472b6");
  if (ls === "snap") svg += pg([[-RN - c, HB + 1.2], [-RN + 0.45, HB + 2], [-RN + 0.45, HB + 2.4], [-RN - c, HB + 3.2]], "#f472b6");
  if (ls === "slip") svg += pg([[-RN - c, HB + 1.5], [-RN - pf, HB + 2.2], [-RN - pf, HJ], [-RN - c, HJ]], "#f472b6");
  if (ls === "magnet") [HB - MH - 0.2, HB + 0.2].forEach(function(q) { svg += pg([[-R + 1.3, q], [-R + 1.3 + MD, q], [-R + 1.3 + MD, q + MH], [-R + 1.3, q + MH]], "#f472b6"); });
  if (gas) svg += pg([[-RN + TD - c, tall - 2.4], [-RO + 0.6, tall - 2.4], [-RO + 0.6, HJ], [-RN + TD - c, HJ]], "#fcd34d");
  // outside, with the pattern
  svg += '<defs><clipPath id="jarclip"><rect x="' + X(0).toFixed(1) + '" y="' + Y(HB).toFixed(1) + '" width="' + (RX * k).toFixed(1) + '" height="' + (HB * k).toFixed(1) + '"/></clipPath></defs>';
  svg += pg([[0, 0], [RX, 0], [RX, HB], [0, HB]], VIS.body2) + '<g clip-path="url(#jarclip)" stroke="#334155" stroke-width="1" fill="none">';
  var L = function(a, b, d, e) { return '<path d="M' + X(a).toFixed(1) + ',' + Y(b).toFixed(1) + ' L' + X(d).toFixed(1) + ',' + Y(e).toFixed(1) + '"/>'; }, i, j, st = Math.max(3, ts), xs = [];
  for (i = 0; i * st / R < Math.PI / 2; i++) xs.push(R * Math.sin(i * st / R)); xs.push(RX);
  var sq = tx === "pyramids" || tx === "weave", rows = tx === "bricks" ? st * 0.6 : st;
  if (["ribs", "flutes", "waves", "pyramids", "weave"].indexOf(tx) >= 0) xs.forEach(function(x) { svg += L(x, 0, x, HB); });
  if (sq || tx === "bricks" || tx === "triangles" || tx === "cubes") for (var z = rows; z < HB; z += rows) svg += L(0, z, RX, z);
  if (tx === "bricks") for (j = 0; j * rows < HB; j++) for (i = j % 2; i < xs.length; i += 2) svg += L(xs[i], j * rows, xs[i], (j + 1) * rows);
  if (["spiral", "diamonds", "facets", "triangles", "cubes"].indexOf(tx) >= 0) for (i = -Math.ceil(HB / st) - 1; i * st < R * Math.PI / 2 + HB; i++) {
    var p1 = [], p2 = [], at = function(u) { return Math.max(0, Math.min(Math.PI / 2, u / R)); };
    for (j = 0; j <= 14; j++) { z = HB * j / 14; var u = i * st + z * (tx === "spiral" ? 0.7 : 1), v = i * st + HB - z; if (u >= 0 && u <= R * 1.571) p1.push(X(R * Math.sin(at(u))).toFixed(1) + "," + Y(z).toFixed(1)); if (v >= 0 && v <= R * 1.571) p2.push(X(R * Math.sin(at(v))).toFixed(1) + "," + Y(z).toFixed(1)); }
    if (p1.length > 1) svg += '<polyline points="' + p1.join(" ") + '"/>'; if (tx !== "spiral" && p2.length > 1) svg += '<polyline points="' + p2.join(" ") + '"/>';
  }
  if (tx === "dots" || tx === "stone") for (z = st / 2; z < HB; z += st) xs.slice(0, -1).forEach(function(x, q) { var h = tx === "stone" ? ((q * 7 + Math.round(z) * 3) % 5) / 5 : 0.5; svg += '<circle cx="' + X(x + st * 0.3).toFixed(1) + '" cy="' + Y(z + (h - 0.5) * st).toFixed(1) + '" r="' + (st * (tx === "stone" ? 0.12 + h * 0.15 : 0.36) * k).toFixed(1) + '"/>'; });
  if (tx === "honeycomb") for (j = 0; j * st * 0.866 < HB + st; j++) for (i = 0; (i - 0.5) * st < R * 1.57; i++) {
    var hp = []; for (var q6 = 0; q6 < 6; q6++) { var ha = (q6 * 60 + 30) * Math.PI / 180, hu = (i + (j % 2) / 2) * st + 0.52 * st * Math.cos(ha); hp.push(X(R * Math.sin(Math.max(-1.57, Math.min(1.57, hu / R)))).toFixed(1) + "," + Y(j * st * 0.866 + 0.52 * st * Math.sin(ha)).toFixed(1)); }
    svg += '<polygon points="' + hp.join(" ") + '"/>';
  }
  svg += '</g>'; var band = tx === "smooth" ? 0 : Math.min(n("label_band", 0), HB - 8);
  if (band > 0) svg += pg([[0, HB / 2 - band / 2], [R, HB / 2 - band / 2], [R, HB / 2 + band / 2], [0, HB / 2 + band / 2]], VIS.body) + VIS.text(X(R / 2), Y(HB / 2) + 4, "label", "#e2e8f0", "middle", 10);
  svg += pg([[0, LB], [RX, LB], [RX, tall], [0, tall]], "#93c5fd"); if (vals.lid_side !== "smooth") xs.forEach(function(x) { svg += pg([[x, LB], [x + 0.25, LB], [x + 0.25, tall], [x, tall]], "#3b6ea5"); });
  // what's on top, and the hinge or the bayonet's path
  var hd = Math.min(n("lid_hole_d", 3.5), RO - 1.5), gap = function(x, w) { svg += pg([[x - w / 2, tall - 2.4], [x + w / 2, tall - 2.4], [x + w / 2, tall + 0.1], [x - w / 2, tall + 0.1]], "#0f172a"); };
  if (lt === "shaker") for (i = 1; i * (hd + 2.2) < RO - 1.5 - hd / 2; i++) gap(-i * (hd + 2.2), hd);
  if (lt === "hole") gap(-hd / 4, hd / 2); if (lt === "coin") gap(-7.25, 14.5);
  if (lt === "knob") svg += pg([[-6, tall], [6, tall], [6, tall + 2], [KD / 2, tall + KD / 2 - 4], [KD / 2, tall + KD / 2 + 1], [-KD / 2, tall + KD / 2 + 1], [-KD / 2, tall + KD / 2 - 4], [-6, tall + 2]], "#fcd34d");
  if (ls === "hinged") svg += pg([[RX, HB - 9], [RX + 6, HB - 2], [RX, HB - 0.3]], VIS.body2) + '<circle cx="' + X(RX + 3.8).toFixed(1) + '" cy="' + Y(HB).toFixed(1) + '" r="' + (3.2 * k).toFixed(1) + '" fill="#93c5fd" stroke="#334155"/><circle cx="' + X(RX + 3.8).toFixed(1) + '" cy="' + Y(HB).toFixed(1) + '" r="' + k.toFixed(1) + '" fill="#f472b6"/>';
  if (ls === "bayonet") svg += '<polyline points="' + [[R * 0.75, HJ], [R * 0.75, HB + 4.4], [R * 0.2, HB + 4.4]].map(function(q) { return X(q[0]).toFixed(1) + "," + Y(q[1]).toFixed(1); }).join(" ") + '" fill="none" stroke="#be185d" stroke-width="3" stroke-dasharray="5 3"/>';
  svg += VIS.dimH(X(-ID / 2), X(ID / 2), SH - 9, "Ø" + VIS.f1(ID) + " inside", "#6ee7b7") + VIS.dimV(X(RX + (ls === "hinged" ? 7 : 0)) + 16, Y(tall), Y(0), VIS.f1(tall) + " mm", "#93c5fd") + '</svg>';
  var ml = Math.round((Math.PI * ID * ID / 4 * (HB - SHO - 2) + Math.PI * RO * RO * (NK + SHO - (ls === "plug" ? 1 : 0))) / 5000) * 5, warn = [];
  if (tx !== "smooth" && DP < n("tex_depth", 1)) warn.push("That's too deep for this pattern to print cleanly: using " + VIS.f1(DP) + " mm.");
  if (tx !== "smooth" && band < n("label_band", 0)) warn.push("The jar is too short for that label band: using " + VIS.f1(band) + " mm.");
  if (ls === "magnet" && RO < ID * 0.35) warn.push("The magnets leave an opening of only " + VIS.f1(2 * RO) + " mm. Make the jar wider, or use smaller magnets.");
  if (lt === "coin" && (ls === "plug" ? RO - 3 : ls === "magnet" ? RO - 2.5 : RO) - 1.5 <= 15.5) warn.push("The lid is too small for a coin slot. Make the jar wider.");
  var how = { screw: "Screw-on: a bit over one turn.", bayonet: "Bayonet: push down, then a short, firm twist clockwise, past the click, until the ridges on the jar and lid line up (dashed pink).", snap: "Snap-on: the lid's short ridges (pink) click under the ridge on the neck (yellow).", slip: "Slip-on: small pads inside the lid (pink) hold by friction.", plug: "Stopper: pushes into the opening and holds by friction.", hinged: "Hinged: a piece of 1.75 mm filament is the pin (pink).", magnet: "Magnetic: glue the magnets (pink) into the jar and the lid." }[ls];
  card.innerHTML = VIS.title("Jar — left half cut open") + svg + VIS.info(how + (gas ? " Yellow: the TPU gasket." : "") + " Holds about " + ml + " ml. The opening is " + VIS.f1(2 * RO) + " mm. The pattern is a sketch; see the 3D view for the real one. Not watertight or food-safe as printed.") + VIS.warn(warn) +
    VIS.slider("Inside diameter (mm)", "inner_d", 30, 150, 1, ID, "#6ee7b7") + VIS.slider("Inside height (mm)", "inner_h", 25, 200, 1, IH, "#93c5fd") + (tx === "smooth" ? "" : VIS.slider("Pattern size (mm)", "tex_size", 3, 20, 0.5, ts, "#fcd34d"));
}
