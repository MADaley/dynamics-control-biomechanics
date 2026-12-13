/*
 * app/animation.js
 * Animation loop and rendering schedule, drawing of the pendulum, and the
 * phase portrait with the trajectory of the current run on an overlay canvas.
 */
(function (L) {
  'use strict';

  var S = L.S, $ = L.$, fmt = L.fmt, DEG = L.DEG, cssVar = L.cssVar;

  /* ===================== Loop and rendering schedule ===================== */
  function showTime() { $('timeReadout').textContent = 't = ' + fmt(S.t, 2) + ' s'; }

  function tick(ts) {
    if (S.playing) {
      var dt = S.lastTs === null ? 0 : Math.min(0.05, (ts - S.lastTs) / 1000) * S.speed;
      if (dt > 0) {
        if (S.sweep) L.advanceSweep(dt);
        var r = PendSim.advance(S.p, S.x, dt, S.h);
        S.x = r.x; S.h = r.h; S.t += dt;
        L.record();
        S.dirty.time = S.dirty.energy = S.dirty.readouts = true;
      }
      S.lastTs = ts;
      showTime();
    }
    drawAnim();
    drawOverlays();
    if (ts - S.lastSlow > 120) {          // plots and readouts at about 8 Hz
      S.lastSlow = ts;
      renderDirty();
    }
    if (ts - S.lastAria > 1000) {
      S.lastAria = ts;
      $('anim').setAttribute('aria-label', 'Animation of the pendulum. ' + L.stateText());
    }
    requestAnimationFrame(tick);
  }

  function renderDirty() {
    if (S.dirty.controls) { L.syncControls(); S.dirty.controls = false; }
    if (S.dirty.readouts) { L.updateReadouts(); S.dirty.readouts = false; }
    if (S.dirty.portrait) renderPortrait();
    if (S.dirty[S.tab]) L.renderTab(S.tab);
  }
  function renderAll() {
    showTime();
    L.updateReadouts(); S.dirty.readouts = false;
    renderPortrait();
    L.renderTab(S.tab);
    drawAnim();
    drawOverlays();
  }

  /* ===================== Pendulum ===================== */
  // Animation geometry: pivot at the center, 1.35 m from the center to the nearer edge.
  function animGeom() {
    var c = $('anim'), w = c.clientWidth, h = c.clientHeight;
    return { cx: w / 2, cy: h / 2, s: Math.min(w, h) / 2.7 };
  }

  function drawAnim() {
    var c = $('anim');
    var prep = Plot.prepare(c, Math.max(c.clientWidth, 120), Math.max(c.clientHeight, 120));
    var ctx = prep.ctx, g = animGeom(), p = S.p;
    var ink = cssVar('--ink'), line = cssVar('--line'), grey = cssVar('--grey'), font = cssVar('--font');
    var th = S.x[0], bx = g.cx + g.s * p.L * Math.sin(th), by = g.cy + g.s * p.L * Math.cos(th);

    // Horizontal line through the pivot
    ctx.strokeStyle = line; ctx.lineWidth = 3;
    ctx.beginPath(); ctx.moveTo(g.cx - 1.25 * g.s, g.cy); ctx.lineTo(g.cx + 1.25 * g.s, g.cy); ctx.stroke();

    // Spring reference: dashed line, faint when the spring has no stiffness
    var rl = Math.max(p.L, 0.6) * g.s;
    ctx.save();
    ctx.globalAlpha = p.k > 0 ? 1 : 0.35;
    ctx.strokeStyle = grey; ctx.lineWidth = 1.5; ctx.setLineDash([6, 4]);
    ctx.beginPath(); ctx.moveTo(g.cx, g.cy);
    ctx.lineTo(g.cx + rl * Math.sin(p.thetaRef), g.cy + rl * Math.cos(p.thetaRef)); ctx.stroke();
    ctx.setLineDash([]);
    ctx.fillStyle = grey; ctx.font = '12px ' + font; ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
    var lr = Math.max(rl, p.L * g.s + 7 + 6 * Math.cbrt(p.m)) + 16;   // beyond the bob when it hangs at the reference
    ctx.fillText('reference', g.cx + (lr + 14) * Math.sin(p.thetaRef), g.cy + lr * Math.cos(p.thetaRef));
    ctx.restore();

    // Spring: arc from the reference to the rod, a spiral when wound past a full turn
    if (p.k > 0) {
      var d = th - p.thetaRef, n = Math.max(2, Math.ceil(Math.abs(d) / 0.03));
      ctx.strokeStyle = cssVar('--s2'); ctx.lineWidth = 0.8 + 7 * p.k / 100;
      ctx.beginPath();
      for (var i = 0; i <= n; i++) {
        var a = p.thetaRef + d * i / n, r = g.s * (0.3 + 0.04 * Math.abs(d * i / n) / (2 * Math.PI));
        var X = g.cx + r * Math.sin(a), Y = g.cy + r * Math.cos(a);
        if (i === 0) ctx.moveTo(X, Y); else ctx.lineTo(X, Y);
      }
      ctx.stroke();
    }

    // Rod, bob and pivot
    ctx.strokeStyle = ink; ctx.lineWidth = 3; ctx.lineCap = 'round';
    ctx.beginPath(); ctx.moveTo(g.cx, g.cy); ctx.lineTo(bx, by); ctx.stroke();
    ctx.fillStyle = cssVar('--s5'); ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(bx, by, 7 + 6 * Math.cbrt(p.m), 0, 2 * Math.PI); ctx.fill(); ctx.stroke();
    ctx.fillStyle = ink;
    ctx.beginPath(); ctx.arc(g.cx, g.cy, 4, 0, 2 * Math.PI); ctx.fill();

    // Damper label at the pivot
    if (p.b > 0) {
      ctx.fillStyle = grey; ctx.font = '12px ' + font; ctx.textAlign = 'left'; ctx.textBaseline = 'top';
      ctx.fillText('b = ' + fmt(p.b, 2), g.cx + 8, g.cy + 6);
    }

    // Gravity arrow
    var gx = 18, gy = 14;
    ctx.fillStyle = ink; ctx.strokeStyle = ink; ctx.lineWidth = 2;
    ctx.font = 'italic 15px ' + font; ctx.textAlign = 'left'; ctx.textBaseline = 'top';
    if (p.g > 0) {
      ctx.beginPath(); ctx.moveTo(gx, gy); ctx.lineTo(gx, gy + 34); ctx.stroke();
      ctx.beginPath(); ctx.moveTo(gx - 6, gy + 26); ctx.lineTo(gx, gy + 36); ctx.lineTo(gx + 6, gy + 26); ctx.stroke();
      ctx.fillText('g', gx + 10, gy + 8);
    } else {
      ctx.fillText('g = 0', gx, gy + 8);
    }

    // Kick: a short curved arrow around the pivot at the bob, for 0.4 s
    if (S.flash && performance.now() < S.flash.until) {
      var R = g.s * p.L + 22, a0 = th, a1 = th + S.flash.dir * 0.35;
      ctx.strokeStyle = cssVar('--s4'); ctx.lineWidth = 3;
      ctx.beginPath();
      for (var j = 0; j <= 12; j++) {
        var aa = a0 + (a1 - a0) * j / 12, XX = g.cx + R * Math.sin(aa), YY = g.cy + R * Math.cos(aa);
        if (j === 0) ctx.moveTo(XX, YY); else ctx.lineTo(XX, YY);
      }
      ctx.stroke();
      var tip = [g.cx + R * Math.sin(a1), g.cy + R * Math.cos(a1)];
      var tan = [Math.cos(a1) * S.flash.dir, -Math.sin(a1) * S.flash.dir];   // direction of increasing angle on screen
      var nrm = [Math.sin(a1), Math.cos(a1)];
      ctx.beginPath();
      ctx.moveTo(tip[0] + 8 * tan[0], tip[1] + 8 * tan[1]);
      ctx.lineTo(tip[0] + 5 * nrm[0], tip[1] + 5 * nrm[1]);
      ctx.lineTo(tip[0] - 5 * nrm[0], tip[1] - 5 * nrm[1]);
      ctx.closePath();
      ctx.fillStyle = cssVar('--s4'); ctx.fill();
    }

    if (S.refMode) {
      ctx.fillStyle = ink; ctx.font = '13px ' + font; ctx.textAlign = 'right'; ctx.textBaseline = 'top';
      ctx.fillText('Click to set the reference', prep.w - 10, 10);
    }
  }

  /* ===================== Phase portrait ===================== */
  // Axes of the portrait. Without a spring the angle wraps into one turn about
  // 0 deg; with a spring the angle axis is centered on the multiple of 180 deg
  // nearest the reference and widens to hold the trajectory.
  function portraitView() {
    var p = S.p, H = S.hist, wrap = p.k === 0;
    var c = p.k > 0 ? 180 * Math.round(p.thetaRef / DEG / 180) : 0;
    var xl = [c - 210, c + 210];
    var J = PendSim.inertia(p), scale = 2 * Math.sqrt((PendSim.gravityTorque(p) + p.k) / J) || 2;
    var wmax = 0;
    for (var i = 0; i < H.om.length; i++) wmax = Math.max(wmax, Math.abs(H.om[i]));
    if (!wrap) {
      for (var j = 0; j < H.th.length; j++) {
        var d = H.th[j] / DEG;
        if (d < xl[0] + 10) xl[0] = d - 20;
        if (d > xl[1] - 10) xl[1] = d + 20;
      }
    }
    var w = Math.max(1.2 * scale, 1.15 * wmax, 1);
    return { x: xl, y: [-w, w], wrap: wrap, c: c };
  }

  // Angle in degrees as shown on the portrait axis.
  function displayAngle(th, view) {
    var d = th / DEG;
    return view.wrap ? d - 360 * Math.floor((d - view.c + 180) / 360) : d;
  }

  function renderPortrait() {
    var p = S.p, view = portraitView();
    S.view = view;
    var panel = {
      xLabel: 'angle theta (deg)', yLabel: 'angular velocity omega (rad/s)',
      xLim: view.x, yLim: view.y, series: []
    };
    // Direction field
    var A = { x: [], y: [], u: [], v: [] }, nx = 19, ny = 13;
    for (var i = 0; i < nx; i++) {
      for (var j = 0; j < ny; j++) {
        var td = view.x[0] + (i + 0.5) * (view.x[1] - view.x[0]) / nx;
        var w = view.y[0] + (j + 0.5) * (view.y[1] - view.y[0]) / ny;
        A.x.push(td); A.y.push(w); A.u.push(w / DEG); A.v.push(PendSim.accel(p, td * DEG, w));
      }
    }
    panel.arrows = A;
    // Energy levels of the saddles (separatrices when b = 0)
    var eq = PendSim.equilibria(p, view.x[0] * DEG, view.x[1] * DEG);
    var lin = eq.list.map(function (v) { return PendSim.linearize(p, v); });
    var levels = [];
    lin.forEach(function (z) {
      if (z.kappa < 0) {
        var E = PendSim.energy(p, z.thetaStar, 0).total;
        if (!levels.some(function (q) { return Math.abs(q - E) < 1e-9 * Math.max(1, Math.abs(E)); })) levels.push(E);
      }
    });
    var J = PendSim.inertia(p);
    levels.slice(0, 3).forEach(function (E) {
      var xs = [], up = [], dn = [];
      for (var k = 0; k <= 600; k++) {
        var td = view.x[0] + (view.x[1] - view.x[0]) * k / 600;
        var V = PendSim.energy(p, td * DEG, 0).total, q = 2 * (E - V) / J;
        xs.push(td);
        up.push(q >= 0 ? Math.sqrt(q) : null);
        dn.push(q >= 0 ? -Math.sqrt(q) : null);
      }
      panel.series.push({ x: xs, y: up, dotted: true }, { x: xs, y: dn, dotted: true });
    });
    // Equilibria: filled when stable or neutral, open when unstable
    var st = { x: [], y: [] }, un = { x: [], y: [] };
    lin.forEach(function (z) {
      var tgt = z.kappa > 0 ? st : un;
      tgt.x.push(z.thetaStar / DEG); tgt.y.push(0);
    });
    panel.series.push({ x: st.x, y: st.y, points: true, style: 1, radius: 5.5 });
    panel.series.push({ x: un.x, y: un.y, points: true, open: true, style: 1, radius: 5.5 });
    var res = Plot.render($('portrait'), { panels: [panel], panelHeight: portraitHeight(),
      alt: 'Phase portrait: angle against angular velocity, with arrows for the direction of motion, the equilibria and the trajectory of the current run.' });
    S.transforms.portrait = res.transforms[0];
    S.dirty.portrait = false;
  }
  function portraitHeight() { return Math.max(260, Math.min(380, Math.round(($('portrait').clientWidth || 360) * 0.85))); }

  function drawOverlays() {
    drawPortraitTrail();
    if (S.tab === 'equilibria') L.drawEqDot();
  }

  // Trajectory since the last start and the current state, on the overlay canvas.
  function drawPortraitTrail() {
    var T = S.transforms.portrait, view = S.view;
    if (!T || !view) return;
    var ctx = L.overlayCtx($('portrait'), $('portraitDot')), H = S.hist;
    var pl = T.plot;
    ctx.save();
    ctx.beginPath(); ctx.rect(pl.x, pl.y, pl.w, pl.h); ctx.clip();
    ctx.strokeStyle = cssVar('--s1'); ctx.lineWidth = 2; ctx.lineJoin = 'round';
    ctx.beginPath();
    var prev = null, out = false;
    for (var i = 0; i < H.th.length; i++) {
      var d = displayAngle(H.th[i], view), X = T.sx(d), Y = T.sy(H.om[i]);
      if (prev !== null && Math.abs(d - prev) < 180) ctx.lineTo(X, Y); else ctx.moveTo(X, Y);
      prev = d;
      if (d < view.x[0] || d > view.x[1] || Math.abs(H.om[i]) > view.y[1]) out = true;
    }
    ctx.stroke();
    var n = H.th.length - 1, dc = displayAngle(H.th[n], view);
    ctx.fillStyle = cssVar('--s5'); ctx.strokeStyle = cssVar('--ink'); ctx.lineWidth = 1.5;
    ctx.beginPath(); ctx.arc(T.sx(dc), T.sy(H.om[n]), 6, 0, 2 * Math.PI); ctx.fill(); ctx.stroke();
    ctx.restore();
    if (out) S.dirty.portrait = true;      // the trail left the axes: widen them
  }

  L.tick = tick; L.renderAll = renderAll; L.animGeom = animGeom;
}(PendLab));
