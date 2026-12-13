/*
 * plot.js
 * Small canvas plotting library of the Pendulum Lab, adapted from the
 * Spring-Mass Running Lab (HybridDynamics). Daley lab figure style: left and
 * bottom axes only, ticks out, no gridlines, no box, one y axis per panel
 * (panels stacked in one column), series told apart by color and line width,
 * solid lines, one marker shape (circle), legends without frames, and dotted
 * grey reference lines only where a crossing carries physical meaning.
 *
 * Plot.render(canvas, spec) draws the panels and returns {transforms}, one
 * {sx, sy, plot, xLim, yLim} per panel, so a caller can draw on an overlay
 * canvas in data units.
 *   spec.panels      array of panels (below), stacked top to bottom
 *   spec.panelHeight height of each panel in CSS pixels (default 190)
 *   spec.alt         text alternative, written to the canvas aria-label
 * Panel
 *   xLabel, yLabel, xLim [a, b], yLim [a, b] (limits fit the data when absent)
 *   series : [{x, y, label, style (0-3), color (CSS), points, open, radius, dotted}]
 *            style sets the color and line width; a null value breaks the line.
 *            points: circles instead of a line (open: open circles).
 *            dotted: a thin dotted grey annotation line, never a data series.
 *   refs   : [{x: v} | {y: v}] dotted grey reference lines, with an optional
 *            label at the top of a vertical line or the right end of a horizontal one
 *   legend : 'outside' (right of the axes) or absent
 *   heat   : {x0, x1, y0, y1, nx, ny, values (row-major, ny rows), vmin, vmax, label}
 *   marks  : [{x, y}] open circles for a current setting
 *   arrows : {x, y, u, v} direction field: at each point (x[i], y[i]) a short
 *            grey arrow along (u[i], v[i]) in data units, of fixed length
 */
var Plot = (function () {
  'use strict';

  var WIDTHS = [3, 2, 1.3, 0.8];        // line width ladder (CSS px)
  var RADII = [5.5, 4.5, 3.5, 2.8];     // marker radius ladder (CSS px)
  var MARGIN = { left: 60, right: 14, top: 18, bottom: 44 };
  var YLABEL_X = 14;                    // center of the rotated y-axis label (CSS px from the left)
  var YLABEL_ROOM = 33;                 // from the left edge to the tick labels: y-axis label, gap and tick

  function cssVar(name) {
    return getComputedStyle(document.documentElement).getPropertyValue(name).trim();
  }

  function colors() {
    return {
      ink: cssVar('--ink'),
      text: cssVar('--text'),
      grey: cssVar('--grey'),
      panel: cssVar('--panel-bg'),
      heatLow: cssVar('--heat-low'),
      heatHigh: cssVar('--heat-high'),
      series: [cssVar('--s1'), cssVar('--s2'), cssVar('--s3'), cssVar('--s4'), cssVar('--s5')]
    };
  }

  function fontFamily() {
    return cssVar('--font') || 'Roboto, Helvetica, Arial, sans-serif';
  }

  function finite(v) { return v !== null && isFinite(v); }

  /* ---------- Canvas sizing for sharp lines on high-density screens ---------- */
  // Sizes the canvas buffer to w x h CSS pixels and clears it; returns {ctx, w, h}.
  function prepare(canvas, w, h) {
    var dpr = window.devicePixelRatio || 1;
    if (canvas.width !== Math.round(w * dpr) || canvas.height !== Math.round(h * dpr)) {
      canvas.width = Math.round(w * dpr);
      canvas.height = Math.round(h * dpr);
    }
    var ctx = canvas.getContext('2d');
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, w, h);
    return { ctx: ctx, w: w, h: h };
  }

  /* ---------- Limits and ticks ---------- */
  function niceStep(span, n) {
    var raw = span / Math.max(n, 1);
    var mag = Math.pow(10, Math.floor(Math.log10(raw)));
    var f = raw / mag;
    var nice = f < 1.5 ? 1 : f < 3 ? 2 : f < 7 ? 5 : 10;
    return nice * mag;
  }

  function ticks(lo, hi, n) {
    if (!(hi > lo)) return { values: [lo], step: 1 };
    var out, step;
    for (var tries = 0; tries < 6; tries++) {
      step = niceStep(hi - lo, n + 2 * tries);
      out = [];
      var start = Math.ceil(lo / step - 1e-9) * step;
      for (var v = start; v <= hi + step * 1e-9; v += step) out.push(Math.abs(v) < step * 1e-9 ? 0 : v);
      if (out.length >= 3) break;
    }
    return { values: out, step: step };
  }

  function fmtTick(v, step) {
    var d = Math.max(0, -Math.floor(Math.log10(step) + 1e-9));
    return v.toFixed(Math.min(d, 6));
  }

  // Limits that hold the finite values, padded by pad times the span. A nearly
  // constant series gets a span of 2 percent of its mean, so solver noise does
  // not fill the axis, and a series that is zero throughout gets [-1, 1].
  function extent(values, pad) {
    var lo = Infinity, hi = -Infinity;
    values.forEach(function (v) {
      if (finite(v)) { if (v < lo) lo = v; if (v > hi) hi = v; }
    });
    if (!isFinite(lo)) return [0, 1];
    if (lo === 0 && hi === 0) return [-1, 1];
    var mid = 0.5 * (lo + hi);
    var minSpan = Math.max(0.02 * Math.abs(mid), 1e-3);
    if (hi - lo < minSpan) return [mid - minSpan / 2, mid + minSpan / 2];
    var p = (hi - lo) * (pad === undefined ? 0.06 : pad);
    return [lo - p, hi + p];
  }

  // Axis limits of a panel: given, from the heat map, or fitted to the series
  // (and, for y, to the horizontal reference lines).
  function limits(panel) {
    var xs = [], ys = [], H = panel.heat;
    (panel.series || []).forEach(function (s) {
      for (var i = 0; i < s.x.length; i++) {
        if (finite(s.x[i]) && finite(s.y[i])) { xs.push(s.x[i]); ys.push(s.y[i]); }
      }
    });
    (panel.refs || []).forEach(function (r) { if (r.y !== undefined) ys.push(r.y); });
    return {
      x: panel.xLim || (H ? [H.x0, H.x1] : extent(xs, 0.02)),
      y: panel.yLim || (H ? [H.y0, H.y1] : extent(ys, 0.08))
    };
  }

  /* ---------- Series ---------- */
  function seriesColor(s, k, C) {
    var st = s.style === undefined ? k : s.style;
    return { style: st, color: s.color || C.series[st % C.series.length] };
  }

  // Polyline through the finite points of a series; a missing value lifts the pen.
  function strokeLine(ctx, s, sx, sy) {
    ctx.beginPath();
    var pen = false;
    for (var i = 0; i < s.x.length; i++) {
      if (!finite(s.x[i]) || !finite(s.y[i])) { pen = false; continue; }
      if (pen) ctx.lineTo(sx(s.x[i]), sy(s.y[i])); else ctx.moveTo(sx(s.x[i]), sy(s.y[i]));
      pen = true;
    }
    ctx.stroke();
  }

  // A filled circle, or an open one (panel color inside).
  function marker(ctx, x, y, r, open, color, C) {
    ctx.fillStyle = open ? C.panel : color;
    ctx.strokeStyle = color;
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.arc(x, y, r, 0, 2 * Math.PI);
    ctx.fill();
    if (open) ctx.stroke();
  }

  // Text with a thin outline in the panel color, so labels stay legible over lines.
  function haloText(ctx, text, x, y, C) {
    ctx.save();
    ctx.lineWidth = 3;
    ctx.lineJoin = 'round';
    ctx.strokeStyle = C.panel;
    ctx.strokeText(text, x, y);
    ctx.restore();
    ctx.fillText(text, x, y);
  }

  /* ---------- One panel ---------- */
  function legendWidth(ctx, panel, font) {
    if (panel.legend !== 'outside') return 0;
    ctx.font = '12px ' + font;
    var w = 0;
    (panel.series || []).forEach(function (s) {
      if (s.label) w = Math.max(w, ctx.measureText(s.label).width);
    });
    return w + 22 + 6 + 16;
  }

  // Draws one panel in box with the given axis limits and y ticks (ax), left
  // margin and legend width, so that stacked panels share one plot width.
  function drawPanel(ctx, box, panel, ax, left, legendW, C, font) {
    var xl = ax.x, yl = ax.y;
    var plot = {
      x: box.x + left, y: box.y + MARGIN.top,
      w: box.w - left - MARGIN.right - (panel.heat ? 56 : 0) - legendW,
      h: box.h - MARGIN.top - MARGIN.bottom
    };
    var sx = function (v) { return plot.x + (v - xl[0]) / (xl[1] - xl[0]) * plot.w; };
    var sy = function (v) { return plot.y + plot.h - (v - yl[0]) / (yl[1] - yl[0]) * plot.h; };

    ctx.save();
    if (panel.heat) drawHeat(ctx, panel.heat, sx, sy, C, plot, font);
    if (panel.arrows) drawArrows(ctx, panel.arrows, sx, sy, xl, yl, plot, C);

    // Reference lines, series and marks, clipped to the axes
    ctx.save();
    ctx.beginPath();
    ctx.rect(plot.x, plot.y, plot.w, plot.h);
    ctx.clip();
    ctx.strokeStyle = C.grey;
    ctx.lineWidth = 1;
    ctx.setLineDash([2, 3]);
    (panel.refs || []).forEach(function (r) {
      ctx.beginPath();
      if (r.y !== undefined) {
        ctx.moveTo(plot.x, sy(r.y)); ctx.lineTo(plot.x + plot.w, sy(r.y));
      } else if (r.x !== undefined) {
        ctx.moveTo(sx(r.x), plot.y); ctx.lineTo(sx(r.x), plot.y + plot.h);
      }
      ctx.stroke();
    });
    ctx.setLineDash([]);

    (panel.series || []).forEach(function (s, k) {
      var look = seriesColor(s, k, C);
      if (s.dotted) {
        ctx.save();
        ctx.strokeStyle = C.grey;
        ctx.lineWidth = 1;
        ctx.setLineDash([2, 3]);
        strokeLine(ctx, s, sx, sy);
        ctx.restore();
      } else if (s.points) {
        var r = s.radius || RADII[look.style % 4];
        for (var j = 0; j < s.x.length; j++) {
          if (finite(s.x[j]) && finite(s.y[j])) marker(ctx, sx(s.x[j]), sy(s.y[j]), r, s.open, look.color, C);
        }
      } else {
        ctx.strokeStyle = look.color;
        ctx.lineWidth = WIDTHS[look.style % 4];
        ctx.lineJoin = 'round';
        strokeLine(ctx, s, sx, sy);
      }
    });

    // Marks for the current setting: open circle in ink
    (panel.marks || []).forEach(function (m) {
      ctx.strokeStyle = C.ink;
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.arc(sx(m.x), sy(m.y), 7, 0, 2 * Math.PI);
      ctx.stroke();
      ctx.strokeStyle = C.panel;
      ctx.lineWidth = 1;
      ctx.beginPath();
      ctx.arc(sx(m.x), sy(m.y), 9, 0, 2 * Math.PI);
      ctx.stroke();
    });
    ctx.restore();

    // Reference labels, outside the clip so that text near an edge stays readable
    (panel.refs || []).forEach(function (r) {
      if (!r.label) return;
      ctx.fillStyle = C.grey;
      ctx.font = '11px ' + font;
      if (r.x !== undefined) {
        ctx.textAlign = 'left';
        ctx.textBaseline = 'top';
        haloText(ctx, r.label, sx(r.x) + 4, plot.y + 2, C);
      } else if (r.y !== undefined) {
        ctx.textAlign = 'right';
        ctx.textBaseline = 'bottom';
        haloText(ctx, r.label, plot.x + plot.w, sy(r.y) - 2, C);
      }
    });

    // Axes: left and bottom rulers, ticks out
    ctx.strokeStyle = C.ink;
    ctx.fillStyle = C.ink;
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(plot.x, plot.y);
    ctx.lineTo(plot.x, plot.y + plot.h);
    ctx.lineTo(plot.x + plot.w, plot.y + plot.h);
    ctx.stroke();
    ctx.font = '12px ' + font;
    var tx = ticks(xl[0], xl[1], Math.max(3, Math.floor(plot.w / 70)));
    ctx.textAlign = 'center';
    ctx.textBaseline = 'top';
    tx.values.forEach(function (v) {
      var X = sx(v);
      ctx.beginPath(); ctx.moveTo(X, plot.y + plot.h); ctx.lineTo(X, plot.y + plot.h + 5); ctx.stroke();
      ctx.fillText(fmtTick(v, tx.step), X, plot.y + plot.h + 7);
    });
    ctx.textAlign = 'right';
    ctx.textBaseline = 'middle';
    ax.yTicks.values.forEach(function (v) {
      var Y = sy(v);
      ctx.beginPath(); ctx.moveTo(plot.x, Y); ctx.lineTo(plot.x - 5, Y); ctx.stroke();
      ctx.fillText(fmtTick(v, ax.yTicks.step), plot.x - 7, Y);
    });
    // Axis labels
    ctx.font = '13px ' + font;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'bottom';
    if (panel.xLabel) ctx.fillText(panel.xLabel, plot.x + plot.w / 2, box.y + box.h - 4);
    if (panel.yLabel) {
      ctx.save();
      ctx.translate(box.x + YLABEL_X, plot.y + plot.h / 2);
      ctx.rotate(-Math.PI / 2);
      ctx.textBaseline = 'middle';
      ctx.fillText(panel.yLabel, 0, 0);
      ctx.restore();
    }
    if (panel.legend) drawLegend(ctx, panel, plot, C, font);
    ctx.restore();
    return { sx: sx, sy: sy, plot: plot, xLim: xl, yLim: yl };
  }

  // Legend right of the axes, centered vertically, without a frame.
  function drawLegend(ctx, panel, plot, C, font) {
    var items = (panel.series || []).filter(function (s) { return s.label; });
    if (!items.length) return;
    ctx.font = '12px ' + font;
    var lineH = 17, sample = 22;
    var x0 = plot.x + plot.w + 14;
    var y0 = plot.y + Math.max(0, (plot.h - items.length * lineH) / 2);
    items.forEach(function (s, i) {
      var look = seriesColor(s, panel.series.indexOf(s), C);
      var yy = y0 + i * lineH + lineH / 2;
      if (s.points) {
        marker(ctx, x0 + sample / 2, yy, s.radius || RADII[look.style % 4], s.open, look.color, C);
      } else {
        ctx.strokeStyle = look.color;
        ctx.lineWidth = WIDTHS[look.style % 4];
        ctx.beginPath(); ctx.moveTo(x0, yy); ctx.lineTo(x0 + sample, yy); ctx.stroke();
      }
      ctx.fillStyle = C.text;
      ctx.textAlign = 'left';
      ctx.textBaseline = 'middle';
      ctx.fillText(s.label, x0 + sample + 6, yy);
    });
  }

  /* ---------- Direction field: thin grey arrows of fixed length ---------- */
  function drawArrows(ctx, A, sx, sy, xl, yl, plot, C) {
    var len = Math.max(7, Math.min(14, Math.min(plot.w, plot.h) / 26));
    var kx = plot.w / (xl[1] - xl[0]), ky = plot.h / (yl[1] - yl[0]);
    ctx.save();
    ctx.strokeStyle = C.grey;
    ctx.globalAlpha = 0.75;
    ctx.lineWidth = 1;
    for (var i = 0; i < A.x.length; i++) {
      var dx = A.u[i] * kx, dy = -A.v[i] * ky, n = Math.hypot(dx, dy);
      if (!(n > 0)) continue;
      dx *= len / n; dy *= len / n;
      var X = sx(A.x[i]) - dx / 2, Y = sy(A.y[i]) - dy / 2;
      ctx.beginPath();
      ctx.moveTo(X, Y); ctx.lineTo(X + dx, Y + dy);
      var a = Math.atan2(dy, dx), hd = 3.5;
      ctx.moveTo(X + dx, Y + dy); ctx.lineTo(X + dx - hd * Math.cos(a - 0.5), Y + dy - hd * Math.sin(a - 0.5));
      ctx.moveTo(X + dx, Y + dy); ctx.lineTo(X + dx - hd * Math.cos(a + 0.5), Y + dy - hd * Math.sin(a + 0.5));
      ctx.stroke();
    }
    ctx.restore();
  }

  /* ---------- Heat map with a single-hue sequential scale ---------- */
  function parseColor(c) {
    var m = /^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(c.trim());
    if (m) return [parseInt(m[1], 16), parseInt(m[2], 16), parseInt(m[3], 16)];
    m = /rgba?\(([^)]+)\)/.exec(c);
    if (m) return m[1].split(',').slice(0, 3).map(function (v) { return parseFloat(v); });
    return [128, 128, 128];
  }

  function mix(a, b, t) {
    return 'rgb(' + [0, 1, 2].map(function (i) { return Math.round(a[i] + (b[i] - a[i]) * t); }).join(',') + ')';
  }

  function drawHeat(ctx, H, sx, sy, C, plot, font) {
    var lo = parseColor(C.heatLow), hi = parseColor(C.heatHigh);
    var dx = (H.x1 - H.x0) / H.nx, dy = (H.y1 - H.y0) / H.ny;
    var vmin = H.vmin || 0, vmax = H.vmax || 1;
    for (var j = 0; j < H.ny; j++) {
      for (var i = 0; i < H.nx; i++) {
        var v = H.values[j * H.nx + i];
        if (!finite(v)) continue;
        var t = Math.max(0, Math.min(1, (v - vmin) / (vmax - vmin)));
        ctx.fillStyle = mix(lo, hi, t);
        var X0 = sx(H.x0 + i * dx), X1 = sx(H.x0 + (i + 1) * dx);
        var Y0 = sy(H.y0 + (j + 1) * dy), Y1 = sy(H.y0 + j * dy);
        ctx.fillRect(X0, Y0, X1 - X0 + 0.6, Y1 - Y0 + 0.6);
      }
    }
    // Color bar
    var bx = plot.x + plot.w + 18, bw = 12, by = plot.y, bh = plot.h;
    for (var k = 0; k < bh; k++) {
      ctx.fillStyle = mix(lo, hi, 1 - k / bh);
      ctx.fillRect(bx, by + k, bw, 1.2);
    }
    ctx.strokeStyle = C.ink;
    ctx.lineWidth = 1;
    ctx.fillStyle = C.ink;
    ctx.font = '11px ' + font;
    ctx.textAlign = 'left';
    ctx.textBaseline = 'middle';
    [vmin, (vmin + vmax) / 2, vmax].forEach(function (v) {
      var Y = by + bh - (v - vmin) / (vmax - vmin) * bh;
      ctx.beginPath(); ctx.moveTo(bx + bw, Y); ctx.lineTo(bx + bw + 4, Y); ctx.stroke();
      ctx.fillText(vmax - vmin < 20 ? v.toFixed(1) : String(Math.round(v)), bx + bw + 6, Y);
    });
    if (H.label) {
      ctx.save();
      ctx.translate(bx + bw + 30, by + bh / 2);
      ctx.rotate(-Math.PI / 2);
      ctx.textAlign = 'center';
      ctx.fillText(H.label, 0, 0);
      ctx.restore();
    }
  }

  /* ---------- Stacked panels ---------- */
  function render(canvas, spec) {
    var ph = spec.panelHeight || 190, n = spec.panels.length;
    var w = Math.max(canvas.clientWidth || canvas.parentNode.clientWidth || 300, 120);
    canvas.style.height = n * ph + 'px';
    var ctx = prepare(canvas, w, n * ph).ctx, C = colors(), font = fontFamily();
    // All panels share one left margin and one legend width, so that their
    // plot areas line up; the margin widens for long y tick labels.
    var plotH = ph - MARGIN.top - MARGIN.bottom, left = MARGIN.left, legendW = 0;
    var axes = spec.panels.map(function (panel) {
      var lim = limits(panel);
      var yt = ticks(lim.y[0], lim.y[1], Math.max(3, Math.floor(plotH / 40)));
      ctx.font = '12px ' + font;
      yt.values.forEach(function (v) {
        left = Math.max(left, Math.ceil(ctx.measureText(fmtTick(v, yt.step)).width) + YLABEL_ROOM);
      });
      legendW = Math.max(legendW, legendWidth(ctx, panel, font));
      return { x: lim.x, y: lim.y, yTicks: yt };
    });
    var transforms = spec.panels.map(function (panel, i) {
      return drawPanel(ctx, { x: 0, y: i * ph, w: w, h: ph }, panel, axes[i], left, legendW, C, font);
    });
    if (spec.alt) {
      canvas.setAttribute('role', 'img');
      canvas.setAttribute('aria-label', spec.alt);
    }
    return { transforms: transforms };
  }

  return { render: render, extent: extent, prepare: prepare, cssVar: cssVar };
}());
