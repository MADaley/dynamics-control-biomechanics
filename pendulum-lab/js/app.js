/*
 * app.js
 * Pendulum Lab page: settings sidebar (from the MATLAB settings table in
 * js/reference.js), live animation with mouse, touch and keyboard control,
 * phase portrait, analysis tabs and the guided lessons (js/lessons.js).
 * The model and all computations are in js/pendsim.js.
 */
(function () {
  'use strict';

  var REF = PEND_REF;
  var DEG = Math.PI / 180;
  var G_ON = REF.defaults.p.g;          // gravity when switched on (m/s^2)
  var HIST_MAX = 8000;                  // samples kept for the plots
  var WINDOW = 20;                      // time shown in the time plots (s)
  var SWEEP_RATE = 20;                  // reference sweep rate (deg per simulated second)
  var reducedMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ===================== Helpers ===================== */
  function asArray(v) { return v === null || v === undefined ? [] : (Array.isArray(v) ? v : [v]); }
  function $(id) { return document.getElementById(id); }
  function fmt(v, d) {
    if (v === Infinity) return 'no limit';
    if (v === null || v === undefined || !isFinite(v)) return 'not defined';
    var t = Number(v).toFixed(d === undefined ? 2 : d);
    return /^-0\.?0*$/.test(t) ? t.slice(1) : t;
  }
  function fmtC(z, d) {
    if (z.im === 0) return fmt(z.re, d);
    return fmt(z.re, d) + (z.im < 0 ? ' - ' : ' + ') + fmt(Math.abs(z.im), d) + 'i';
  }
  function clamp(v, a, b) { return Math.min(b, Math.max(a, v)); }
  function copy(o) { var r = {}; Object.keys(o).forEach(function (k) { r[k] = o[k]; }); return r; }
  function el(tag, attrs, text) {
    var e = document.createElement(tag);
    if (attrs) Object.keys(attrs).forEach(function (k) { e.setAttribute(k, attrs[k]); });
    if (text !== undefined) e.textContent = text;
    return e;
  }
  function cssVar(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }
  function pause() { return new Promise(function (res) { setTimeout(res, 0); }); }
  // a + 2 pi n, the copy of angle a nearest th
  function nearestCopy(a, th) { return a + 2 * Math.PI * Math.round((th - a) / (2 * Math.PI)); }

  /* ===================== State ===================== */
  var SPEC = asArray(REF.spec);
  function specRow(name) { return SPEC.filter(function (r) { return r.name === name; })[0]; }

  var S = {
    p: copy(REF.defaults.p),
    start: { theta0: REF.defaults.x0[0], omega0: REF.defaults.x0[1] },
    kick: specRow('kick').value,
    x: [0, 0, 0], t: 0, h: 1e-3, kickWork: 0,
    playing: false, speed: 1, lastTs: null,
    hist: null, changedMidRun: false,
    refMode: false, tab: 'time', eqParam: 'k',
    sweep: null, flash: null, kickMap: null, kickNow: null,
    view: null, transforms: {}, dirty: {}, lastSlow: 0, lastAria: 0
  };

  function markDirty() { S.dirty = { portrait: true, time: true, energy: true, eigen: true, equilibria: true, kick: true, readouts: true }; }

  /* ===================== History ===================== */
  function newHist() { return { t: [], th: [], om: [], ke: [], vg: [], vs: [], tot: [], wd: [], wk: [] }; }
  function record() {
    var H = S.hist, E = PendSim.energy(S.p, S.x[0], S.x[1]);
    H.t.push(S.t); H.th.push(S.x[0]); H.om.push(S.x[1]);
    H.ke.push(E.kinetic); H.vg.push(E.gravity); H.vs.push(E.spring); H.tot.push(E.total);
    H.wd.push(S.x[2]); H.wk.push(S.kickWork);
    if (H.t.length > HIST_MAX) Object.keys(H).forEach(function (k) { H[k].splice(0, 1000); });
  }

  function restart() {
    S.x = [S.start.theta0, S.start.omega0, 0];
    S.t = 0; S.h = 1e-3; S.kickWork = 0; S.changedMidRun = false;
    S.hist = newHist();
    record();
    S.view = null;
    markDirty();
    renderAll();
  }

  /* ===================== Settings sidebar ===================== */
  var controlInputs = {};
  function getValue(name) {
    var r = specRow(name);
    if (name === 'theta0') return S.start.theta0 * r.scale;
    if (name === 'omega0') return S.start.omega0 * r.scale;
    if (name === 'kick') return S.kick;
    return S.p[name] * r.scale;
  }
  function setValue(name, v) {
    var r = specRow(name);
    if (name === 'theta0') S.start.theta0 = v / r.scale;
    else if (name === 'omega0') S.start.omega0 = v / r.scale;
    else if (name === 'kick') S.kick = v;
    else S.p[name] = v / r.scale;
  }
  function cleanNumber(v, step) {
    var d = Math.max(0, Math.min(6, Math.ceil(-Math.log10(step)) + 1));
    var t = Number(v).toFixed(d);
    return t.indexOf('.') >= 0 ? t.replace(/0+$/, '').replace(/\.$/, '') : t;
  }
  function makeControl(row) {
    var id = 'ctl-' + row.name;
    var wrap = el('div', { 'class': 'control' });
    var head = el('div', { 'class': 'control-head' });
    head.appendChild(el('label', { 'for': id + '-num' }, row.label + ' (' + row.units + ')'));
    var num = el('input', { type: 'number', id: id + '-num', step: 'any', min: row.min, max: row.max, 'aria-describedby': id + '-desc' });
    head.appendChild(num);
    var rng = el('input', { type: 'range', id: id, min: row.min, max: row.max, step: row.step,
      'aria-label': row.label + ' slider', 'aria-describedby': id + '-desc' });
    wrap.appendChild(head);
    wrap.appendChild(rng);
    wrap.appendChild(el('p', { 'class': 'desc', id: id + '-desc' }, row.description));
    rng.addEventListener('input', function () {
      var x = parseFloat(rng.value);
      num.value = cleanNumber(x, row.step);
      setValue(row.name, x);
      settingChanged(row.name);
    });
    num.addEventListener('change', function () {
      var x = parseFloat(num.value);
      if (!isFinite(x)) { num.value = cleanNumber(getValue(row.name), row.step); return; }
      x = clamp(x, row.min, row.max);
      num.value = cleanNumber(x, row.step);
      rng.value = x;
      setValue(row.name, x);
      settingChanged(row.name);
    });
    controlInputs[row.name] = { range: rng, number: num, step: row.step };
    return wrap;
  }
  function buildSidebar() {
    var box = $('controls');
    var groups = [
      { legend: 'Pendulum', names: ['m', 'L'] },
      { legend: 'Spring and damper at the pivot', names: ['k', 'b', 'thetaRef'] },
      { legend: 'Start of a run', names: ['theta0', 'omega0'] },
      { legend: 'Kicks', names: ['kick'] }
    ];
    groups.forEach(function (g) {
      var fs = el('fieldset');
      fs.appendChild(el('legend', null, g.legend));
      g.names.forEach(function (n) { fs.appendChild(makeControl(specRow(n))); });
      box.appendChild(fs);
    });
    syncControls();
  }
  function syncControls() {
    Object.keys(controlInputs).forEach(function (name) {
      var c = controlInputs[name], v = getValue(name);
      c.range.value = v;
      c.number.value = cleanNumber(v, c.step);
    });
    var gOn = S.p.g > 0;
    $('gravityBtn').textContent = gOn ? 'Gravity on (G)' : 'Gravity off (G)';
    $('gravityBtn').setAttribute('aria-pressed', gOn ? 'true' : 'false');
  }

  function settingChanged(name) {
    if (name === 'theta0' || name === 'omega0') { restart(); return; }
    if (name === 'k' && S.p.k === 0) S.kickMap = null;
    paramsChanged();
  }
  function paramsChanged() {
    if (S.t > 0) S.changedMidRun = true;
    markDirty();
    scheduleKickTolerance();
    if (!S.playing) renderAll();
  }

  /* ===================== Readouts ===================== */
  function updateReadouts() {
    var p = S.p, ne = PendSim.nearestEquilibrium(p, S.x[0]);
    var rows = [
      ['Moment of inertia J', fmt(PendSim.inertia(p), 3) + ' kg m^2'],
      ['Gravity torque scale m g L', fmt(PendSim.gravityTorque(p), 2) + ' N m']
    ];
    if (!ne) {
      rows.push(['Nearest equilibrium', p.g === 0 && p.k === 0 ? 'every angle (no torque)' : 'none']);
    } else {
      rows.push(['Nearest equilibrium', fmt(ne.thetaStar / DEG, 1) + ' deg']);
      rows.push(['Net stiffness kappa', fmt(ne.kappa, 2) + ' N m/rad']);
      rows.push(['Eigenvalues', fmtC(ne.lambda[0], 2) + ', ' + fmtC(ne.lambda[1], 2) + ' 1/s']);
      rows.push(['Natural frequency', fmt(ne.omegaN, 2) + ' rad/s']);
      rows.push(['Damping ratio', fmt(ne.zeta, 3)]);
      rows.push(['Small-swing period', fmt(ne.periodSmall, 3) + ' s']);
      rows.push(['Type', ne.cls]);
    }
    var dl = $('readouts');
    dl.innerHTML = '';
    rows.forEach(function (r) { dl.appendChild(el('dt', null, r[0])); dl.appendChild(el('dd', null, r[1])); });
    return ne;
  }

  function setStatus(text) { $('status').textContent = text; }
  function stateText() {
    return 'Angle ' + fmt(S.x[0] / DEG, 1) + ' deg, angular velocity ' + fmt(S.x[1], 2) + ' rad/s, ' + (S.playing ? 'playing.' : 'paused.');
  }

  /* ===================== Playback and actions ===================== */
  function setPlaying(on) {
    S.playing = on;
    S.lastTs = null;
    $('playBtn').textContent = on ? 'Pause' : 'Play';
    $('playBtn').setAttribute('aria-pressed', on ? 'true' : 'false');
    setStatus(on ? 'Playing at ' + S.speed + 'x real time.' : stateText());
    if (!on) renderAll();
  }

  function kick(dir) {
    var J = PendSim.inertia(S.p), w0 = S.x[1], w1 = w0 + dir * S.kick;
    S.kickWork += 0.5 * J * (w1 * w1 - w0 * w0);
    S.x[1] = w1;
    record();
    S.flash = { dir: dir, until: performance.now() + 400 };
    setStatus('Kick: angular velocity changed by ' + (dir > 0 ? '+' : '-') + fmt(S.kick, 2) + ' rad/s' + (dir > 0 ? ' (counterclockwise).' : ' (clockwise).') + (S.playing ? '' : ' Press Play to see the motion.'));
    S.dirty.readouts = true;
    if (!S.playing) renderAll();
  }

  function toggleGravity() {
    S.p.g = S.p.g > 0 ? 0 : G_ON;
    syncControls();
    setStatus(S.p.g > 0 ? 'Gravity on.' : 'Gravity off: only the spring and the damper act.');
    paramsChanged();
  }

  // Start at rest at th + 2 pi n, the copy nearest the spring reference.
  function startAt(th, name) {
    setPlaying(false);
    stopSweep();
    S.start.theta0 = th + 2 * Math.PI * Math.floor((S.p.thetaRef - th) / (2 * Math.PI) + 0.5);
    S.start.omega0 = 0;
    syncControls();
    restart();
    setStatus('Start ' + name + ', at rest. Press Play.');
  }

  function placeBob(th, L) {
    setPlaying(false);
    stopSweep();
    S.p.L = clamp(L, specRow('L').min, specRow('L').max);
    S.start.theta0 = th;
    S.start.omega0 = 0;
    S.p.thetaRef = nearestCopy(S.p.thetaRef, th);   // keep the spring unwound
    syncControls();
    restart();
    setStatus('Pendulum placed at ' + fmt(th / DEG, 1) + ' deg with length ' + fmt(S.p.L, 2) + ' m. Press Play.');
  }

  function setReferenceAt(phi) {
    S.p.thetaRef = nearestCopy(phi, S.x[0]);
    syncControls();
    setStatus('Spring reference set to ' + fmt(S.p.thetaRef / DEG, 1) + ' deg.' + (S.p.k === 0 ? ' The spring has no stiffness (k = 0), so the reference has no effect.' : ''));
    paramsChanged();
  }

  function setRefMode(on) {
    S.refMode = on;
    $('refModeBtn').setAttribute('aria-pressed', on ? 'true' : 'false');
    $('anim').classList.toggle('ref-mode', on);
    if (on) setStatus('Click or tap in the animation to set the spring reference angle.');
  }

  /* ----- Reference sweep (lesson 7) ----- */
  function startSweep() {
    var lo = S.p.thetaRef / DEG;
    S.sweep = { lo: lo, hi: lo + 360, dir: 1 };
    $('sweepBtn').textContent = 'Stop the sweep';
    $('sweepBtn').setAttribute('aria-pressed', 'true');
    if (!S.playing) setPlaying(true);
    setStatus('Sweeping the reference up from ' + fmt(lo, 0) + ' to ' + fmt(lo + 360, 0) + ' deg and back, at ' + SWEEP_RATE + ' deg/s.');
  }
  function stopSweep() {
    S.sweep = null;
    $('sweepBtn').textContent = 'Sweep the reference up and down';
    $('sweepBtn').setAttribute('aria-pressed', 'false');
  }
  function advanceSweep(dt) {
    var sw = S.sweep, r = S.p.thetaRef / DEG + sw.dir * SWEEP_RATE * dt;
    if (sw.dir > 0 && r >= sw.hi) { r = sw.hi; sw.dir = -1; setStatus('Sweeping the reference back down.'); }
    if (sw.dir < 0 && r <= sw.lo) { r = sw.lo; stopSweep(); setStatus('Sweep finished.'); }
    S.p.thetaRef = r * DEG;
    S.dirty.equilibria = true; S.dirty.portrait = true; S.dirty.readouts = true; S.dirty.eigen = true; S.dirty.controls = true;
  }

  /* ===================== Animation loop ===================== */
  function tick(ts) {
    if (S.playing) {
      var dt = S.lastTs === null ? 0 : Math.min(0.05, (ts - S.lastTs) / 1000) * S.speed;
      if (dt > 0) {
        if (S.sweep) advanceSweep(dt);
        var r = PendSim.advance(S.p, S.x, dt, S.h);
        S.x = r.x; S.h = r.h; S.t += dt;
        record();
        S.dirty.time = S.dirty.energy = S.dirty.readouts = true;
      }
      S.lastTs = ts;
      $('timeReadout').textContent = 't = ' + fmt(S.t, 2) + ' s';
    }
    drawAnim();
    drawOverlays();
    if (ts - S.lastSlow > 120) {          // plots and readouts at about 8 Hz
      S.lastSlow = ts;
      renderDirty();
    }
    if (ts - S.lastAria > 1000) {
      S.lastAria = ts;
      $('anim').setAttribute('aria-label', 'Animation of the pendulum. ' + stateText());
    }
    requestAnimationFrame(tick);
  }

  function renderDirty() {
    if (S.dirty.controls) { syncControls(); S.dirty.controls = false; }
    if (S.dirty.readouts) { updateReadouts(); S.dirty.readouts = false; }
    if (S.dirty.portrait) renderPortrait();
    if (S.dirty[S.tab]) renderTab(S.tab);
  }
  function renderAll() {
    $('timeReadout').textContent = 't = ' + fmt(S.t, 2) + ' s';
    updateReadouts(); S.dirty.readouts = false;
    renderPortrait();
    renderTab(S.tab);
    drawAnim();
    drawOverlays();
  }

  /* ===================== Canvas sizing ===================== */
  function sizeCanvas(canvas) {
    var dpr = window.devicePixelRatio || 1;
    var w = Math.max(canvas.clientWidth, 120), h = Math.max(canvas.clientHeight, 120);
    if (canvas.width !== Math.round(w * dpr) || canvas.height !== Math.round(h * dpr)) {
      canvas.width = Math.round(w * dpr); canvas.height = Math.round(h * dpr);
    }
    var ctx = canvas.getContext('2d');
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, w, h);
    return { ctx: ctx, w: w, h: h };
  }

  // Animation geometry: pivot at the center, 1.3 m from the center to the edge.
  function animGeom() {
    var c = $('anim'), w = c.clientWidth, h = c.clientHeight;
    return { cx: w / 2, cy: h / 2, s: Math.min(w, h) / 2.7 };
  }

  /* ===================== Animation drawing ===================== */
  function drawAnim() {
    var prep = sizeCanvas($('anim')), ctx = prep.ctx, g = animGeom(), p = S.p;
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

  function onPointer(e) {
    var g = animGeom(), rect = $('anim').getBoundingClientRect();
    var x = (e.clientX - rect.left - g.cx) / g.s, y = -(e.clientY - rect.top - g.cy) / g.s;
    if (Math.hypot(x, y) < 0.05) return;
    var ang = Math.atan2(x, -y);
    if (S.refMode || e.shiftKey || e.button === 2) {
      setReferenceAt(ang);
      setRefMode(false);
    } else if (e.button === 0) {
      placeBob(ang, Math.hypot(x, y));
    }
    e.preventDefault();
  }

  /* ===================== Phase portrait ===================== */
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

  function displayAngle(th, view) {
    var d = th / DEG;
    return view.wrap ? d - 360 * Math.floor((d - view.c + 180) / 360) : d;
  }

  function renderPortrait() {
    var p = S.p, view = portraitView();
    S.view = view;
    var panel = {
      xLabel: 'angle theta (deg)', yLabel: 'angular velocity omega (rad/s)',
      xLim: view.x, yLim: view.y, series: [], legend: null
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
    var levels = [];
    eq.list.forEach(function (v) {
      if (PendSim.linearize(p, v).kappa < 0) {
        var E = PendSim.energy(p, v, 0).total;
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
    eq.list.forEach(function (v) {
      var L = PendSim.linearize(p, v), tgt = L.kappa > 0 ? st : un;
      tgt.x.push(v / DEG); tgt.y.push(0);
    });
    panel.series.push({ x: st.x, y: st.y, points: true, style: 1, radius: 5.5 });
    panel.series.push({ x: un.x, y: un.y, points: true, open: true, style: 1, radius: 5.5 });
    var canvas = $('portrait');
    var res = Plot.render(canvas, { panels: [panel], panelHeight: portraitHeight(),
      alt: 'Phase portrait: angle against angular velocity, with arrows for the direction of motion, the equilibria and the trajectory of the current run.' });
    S.transforms.portrait = res.transforms[0];
    S.dirty.portrait = false;
  }
  function portraitHeight() { return Math.max(260, Math.min(380, Math.round(($('portrait').clientWidth || 360) * 0.85))); }

  function overlayCtx(base, over) {
    var dpr = window.devicePixelRatio || 1, w = base.clientWidth, h = base.clientHeight;
    over.style.height = h + 'px';
    if (over.width !== Math.round(w * dpr) || over.height !== Math.round(h * dpr)) {
      over.width = Math.round(w * dpr); over.height = Math.round(h * dpr);
    }
    var ctx = over.getContext('2d');
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, w, h);
    return ctx;
  }

  function drawOverlays() {
    drawPortraitTrail();
    if (S.tab === 'equilibria') drawEqDot();
  }

  function drawPortraitTrail() {
    var T = S.transforms.portrait, view = S.view;
    if (!T || !view) return;
    var ctx = overlayCtx($('portrait'), $('portraitDot')), H = S.hist;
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

  /* ===================== Tabs ===================== */
  var TABS = ['time', 'energy', 'eigen', 'equilibria', 'kick'];
  function selectTab(name, focus) {
    S.tab = name;
    TABS.forEach(function (t) {
      var b = $('tab-' + t), on = t === name;
      b.setAttribute('aria-selected', on ? 'true' : 'false');
      b.tabIndex = on ? 0 : -1;
      $('panel-' + t).hidden = !on;
      if (on && focus) b.focus();
    });
    S.dirty[name] = true;
    renderTab(name);
  }
  function setupTabs() {
    TABS.forEach(function (t, i) {
      var b = $('tab-' + t);
      b.addEventListener('click', function () { selectTab(t, false); });
      b.addEventListener('keydown', function (e) {
        var j = null;
        if (e.key === 'ArrowRight') j = (i + 1) % TABS.length;
        if (e.key === 'ArrowLeft') j = (i + TABS.length - 1) % TABS.length;
        if (e.key === 'Home') j = 0;
        if (e.key === 'End') j = TABS.length - 1;
        if (j !== null) { e.preventDefault(); e.stopPropagation(); selectTab(TABS[j], true); }
      });
    });
  }
  function renderTab(name) {
    if (name === 'time') renderTime();
    else if (name === 'energy') renderEnergy();
    else if (name === 'eigen') renderEigen();
    else if (name === 'equilibria') renderEquilibria();
    else if (name === 'kick') renderKick();
    S.dirty[name] = false;
  }

  // Samples of the last WINDOW seconds, thinned to at most 1500 points.
  function recent(keys) {
    var H = S.hist, t0 = Math.max(0, S.t - WINDOW), i0 = 0;
    while (i0 < H.t.length - 1 && H.t[i0] < t0) i0++;
    var step = Math.max(1, Math.ceil((H.t.length - i0) / 1500)), out = { xl: [t0, Math.max(t0 + WINDOW, 1)] };
    keys.forEach(function (k) { out[k] = []; });
    for (var i = i0; i < H.t.length; i += step) keys.forEach(function (k) { out[k].push(H[k][i]); });
    return out;
  }

  function renderTime() {
    var r = recent(['t', 'th', 'om']);
    var thDeg = r.th.map(function (v) { return v / DEG; });
    var refs = S.p.k > 0 ? [{ y: S.p.thetaRef / DEG, label: 'reference' }] : [];
    Plot.render($('timeCanvas'), {
      panelHeight: 180,
      alt: 'Angle and angular velocity against time for the last 20 seconds.',
      panels: [
        { yLabel: 'angle (deg)', xLim: r.xl, series: [{ x: r.t, y: thDeg, style: 0 }], refs: refs },
        { xLabel: 'time (s)', yLabel: 'omega (rad/s)', xLim: r.xl, series: [{ x: r.t, y: r.om, style: 1 }] }
      ]
    });
  }

  function renderEnergy() {
    var r = recent(['t', 'ke', 'vg', 'vs', 'tot', 'wd', 'wk']);
    Plot.render($('energyCanvas'), {
      panelHeight: 190,
      alt: 'Kinetic, gravitational, spring and total energy against time, and the energy removed by the damper and added by kicks.',
      panels: [
        { yLabel: 'energy (J)', xLim: r.xl, legend: 'outside', series: [
          { x: r.t, y: r.tot, label: 'total', style: 0 },
          { x: r.t, y: r.ke, label: 'kinetic', style: 1 },
          { x: r.t, y: r.vg, label: 'gravitational', style: 2 },
          { x: r.t, y: r.vs, label: 'spring', style: 3 }] },
        { xLabel: 'time (s)', yLabel: 'energy (J)', xLim: r.xl, legend: 'outside',
          yLim: [0, Math.max(0.1, 1.1 * Math.max.apply(null, r.wd.concat(r.wk)))], series: [
          { x: r.t, y: r.wd, label: 'removed by damper', style: 1 },
          { x: r.t, y: r.wk, label: 'added by kicks', style: 2 }] }
      ]
    });
    var H = S.hist, n = H.t.length - 1;
    var bal = H.tot[n] + H.wd[n] - H.wk[n] - H.tot[0];
    $('energyText').textContent = S.changedMidRun
      ? 'A setting changed during this run, which changes the energy of a given state, so the balance does not apply. Press Restart.'
      : 'Energy balance: total + removed - added - starting energy = ' + bal.toExponential(1) + ' J (zero within the accuracy of the integration).';
  }

  function renderEigen() {
    var p = S.p, ne = PendSim.nearestEquilibrium(p, S.x[0]);
    if (!ne) {
      $('eigenText').textContent = p.g === 0 && p.k === 0 ? 'With no gravity and no spring, no torque acts at rest: every angle is an equilibrium.' : 'No equilibrium found.';
      Plot.render($('eigenCanvas'), { panelHeight: 300, panels: [{ xLabel: 'Re lambda (1/s)', yLabel: 'Im lambda (1/s)', series: [] }] });
      return;
    }
    var l1 = { x: [], y: [] }, l2 = { x: [], y: [] }, q = copy(p);
    for (var i = 0; i <= 400; i++) {
      q.b = 10 * i / 400;
      var L = PendSim.linearize(q, ne.thetaStar);
      l1.x.push(L.lambda[0].re); l1.y.push(L.lambda[0].im);
      l2.x.push(L.lambda[1].re); l2.y.push(L.lambda[1].im);
    }
    var pts = { x: [ne.lambda[0].re, ne.lambda[1].re], y: [ne.lambda[0].im, ne.lambda[1].im] };
    var allX = l1.x.concat(l2.x, [0]), allY = l1.y.concat(l2.y);
    var xl = Plot.extent(allX, 0.08), ym = Math.max.apply(null, allY.map(Math.abs).concat([1])) * 1.15;
    Plot.render($('eigenCanvas'), {
      panelHeight: 300,
      alt: 'Eigenvalues of the linearization at the nearest equilibrium in the complex plane, with their path as the damping changes.',
      panels: [{
        xLabel: 'Re lambda (1/s)', yLabel: 'Im lambda (1/s)', xLim: xl, yLim: [-ym, ym],
        refs: [{ x: 0, label: 'stability boundary' }], legend: 'outside',
        series: [
          { x: l1.x, y: l1.y, style: 3, color: cssVar('--grey'), label: 'path as b goes 0 to 10' },
          { x: l2.x, y: l2.y, style: 3, color: cssVar('--grey') },
          { x: pts.x, y: pts.y, points: true, style: 1, radius: 6, label: 'eigenvalues now' }
        ]
      }]
    });
    $('eigenText').textContent = 'Linearization about the nearest equilibrium, ' + fmt(ne.thetaStar / DEG, 1) + ' deg: net stiffness kappa = ' + fmt(ne.kappa, 2) +
      ' N m/rad, eigenvalues ' + fmtC(ne.lambda[0], 2) + ' and ' + fmtC(ne.lambda[1], 2) + ' 1/s, ' + ne.cls + '.' +
      (ne.kappa > 0 ? ' Critical damping b = ' + fmt(ne.criticalDamping, 2) + ' N m s/rad; damping ratio ' + fmt(ne.zeta, 3) + '.' : '');
  }

  function renderEquilibria() {
    var p = S.p, param = S.eqParam, G = PendSim.gravityTorque(p);
    var panel = { series: [], legend: 'outside', yLabel: 'equilibrium angle (deg)' };
    var text;
    if (param === 'thetaRef' && !(p.k > 0)) {
      text = 'With k = 0 the spring exerts no torque, so the equilibria do not depend on the reference angle. Raise k to see the curve.';
      panel.xLabel = 'spring reference angle (deg)';
      panel.xLim = [-360, 360];
      panel.yLim = [-360, 360];
    } else if (param === 'k') {
      var c = 180 * Math.round(p.thetaRef / DEG / 180), win = [(c - 200) * DEG, (c + 200) * DEG];
      var segs = PendSim.branches(p, 'k', win[0], win[1], 0, 100);
      pushBranches(panel, segs);
      panel.xLabel = 'spring stiffness k (N m/rad)'; panel.xLim = [0, 100]; panel.yLim = [c - 200, c + 200];
      panel.refs = [{ x: p.k, label: 'k now' }];
      var crit = -G * Math.cos(p.thetaRef);
      text = Math.abs(Math.sin(p.thetaRef)) < 1e-9 && crit > 0
        ? 'The posture at the reference angle (' + fmt(p.thetaRef / DEG, 0) + ' deg) has the net stiffness k - ' + fmt(crit, 2) + ' N m/rad. It is stable for k > ' + fmt(crit, 2) + ' N m/rad, where the curve branches (a pitchfork).'
        : 'Each curve is the set of angles at which the spring torque balances gravity, for each stiffness.';
    } else {
      var span = Math.min(4 * Math.PI, 2 * Math.PI + G / p.k + 0.2);
      var segs2 = PendSim.branches(p, 'thetaRef', -span, span, -360 * DEG, 360 * DEG, 2400);
      segs2.forEach(function (s) { s.x = s.x.map(function (v) { return v / DEG; }); });
      pushBranches(panel, segs2);
      panel.xLabel = 'spring reference angle (deg)'; panel.xLim = [-360, 360];
      panel.refs = [{ x: p.thetaRef / DEG, label: 'reference now' }];
      var F = PendSim.folds(p);
      text = F.length === 2
        ? 'With k < m g L (' + fmt(G, 2) + ' N m/rad) the curve folds: near 180 deg the folds lie at reference angles ' + fmt(F[0].thetaRef / DEG, 1) + ' and ' + fmt(F[1].thetaRef / DEG, 1) + ' deg (and 360 deg away from them). Between them two stable equilibria coexist.'
        : 'With k above m g L (' + fmt(G, 2) + ' N m/rad) the curve has no folds: one stable equilibrium for each reference angle, and the pendulum follows the reference without jumps.';
    }
    $('eqText').textContent = text;
    var res = Plot.render($('eqCanvas'), { panels: [panel], panelHeight: 300,
      alt: 'Equilibrium angles against ' + (param === 'k' ? 'the spring stiffness' : 'the spring reference angle') + ', stable and unstable branches.' });
    S.transforms.eq = res.transforms[0];
    drawEqDot();
  }
  function pushBranches(panel, segs) {
    var shown = { s: false, u: false };
    segs.forEach(function (s) {
      var y = s.y.map(function (v) { return v / DEG; });
      var lab = s.stable ? (shown.s ? undefined : 'stable') : (shown.u ? undefined : 'unstable');
      if (s.stable) shown.s = true; else shown.u = true;
      panel.series.push({ x: s.x, y: y, style: s.stable ? 0 : 2, label: lab, color: s.stable ? undefined : cssVar('--s2') });
    });
  }
  function drawEqDot() {
    var T = S.transforms.eq;
    if (!T) return;
    var ctx = overlayCtx($('eqCanvas'), $('eqDot'));
    var xv = S.eqParam === 'k' ? S.p.k : S.p.thetaRef / DEG, yv = S.x[0] / DEG;
    if (xv < T.xLim[0] || xv > T.xLim[1] || yv < T.yLim[0] || yv > T.yLim[1]) return;
    ctx.strokeStyle = cssVar('--ink'); ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(T.sx(xv), T.sy(yv), 7, 0, 2 * Math.PI); ctx.stroke();
  }

  /* ----- Kick tolerance ----- */
  var kickTimer = null;
  function scheduleKickTolerance() {
    clearTimeout(kickTimer);
    kickTimer = setTimeout(function () { S.kickNow = null; S.dirty.kick = true; if (S.tab === 'kick') renderKick(); }, 150);
  }
  function kickSummary() {
    if (!S.kickNow) S.kickNow = PendSim.maxKick(S.p);
    return S.kickNow;
  }
  function renderKick() {
    var r = kickSummary(), p = S.p;
    $('kickText').textContent = r.start === null || r.value === 0
      ? 'No stable equilibrium lies within 90 deg of the reference angle (' + fmt(p.thetaRef / DEG, 1) + ' deg), so no kick is survived. Raise k above m g L for an upright reference.'
      : 'From rest at the equilibrium ' + fmt(r.start / DEG, 1) + ' deg, the largest counterclockwise kick that keeps the angle within 90 deg of the reference (' + fmt(p.thetaRef / DEG, 1) + ' deg) is ' + fmt(r.value, 2) + ' rad/s, ' + (r.value === Infinity ? '' : fmt(r.value / S.kick, 1) + ' times the current kick size.');
    var M = S.kickMap;
    var stale = M && (M.m !== p.m || M.L !== p.L || M.g !== p.g || M.thetaRef !== p.thetaRef);
    if (!M || stale) {
      Plot.render($('kickCanvas'), { panelHeight: 40, panels: [{ series: [] }] });
      $('kickCanvas').style.height = '0px';
      $('kickMapText').textContent = M ? 'The map was computed for other settings of m, L, g or the reference; press Compute map again.' : 'Compute map finds the largest kick over a grid of stiffness and damping, with the other settings as in the sidebar.';
      return;
    }
    Plot.render($('kickCanvas'), {
      panelHeight: 320,
      alt: 'Map of the largest kick survived against spring stiffness and damping.',
      panels: [{
        xLabel: 'spring stiffness k (N m/rad)', yLabel: 'damping b (N m s/rad)',
        heat: { x0: M.k0, x1: M.k1, y0: M.b0, y1: M.b1, nx: M.nx, ny: M.ny, values: M.values, vmin: 0, vmax: M.vmax, label: 'largest kick (rad/s)' },
        marks: (p.k >= M.k0 && p.k <= M.k1 && p.b >= M.b0 && p.b <= M.b1) ? [{ x: p.k, y: p.b }] : []
      }]
    });
    $('kickMapText').textContent = 'Each cell is the largest kick for one stiffness and damping, from ' + fmt(M.k0, 0) + ' to ' + fmt(M.k1, 0) + ' N m/rad and ' + fmt(M.b0, 0) + ' to ' + fmt(M.b1, 0) + ' N m s/rad. Blank cells have no stable posture within 90 deg of the reference. The open circle marks the current setting.';
  }
  async function computeKickMap() {
    var p = copy(S.p), nx = 20, ny = 16, k0 = 0, k1 = 60, b0 = 0, b1 = 6;
    var btn = $('kickMapBtn'), prog = $('kickProgress');
    btn.disabled = true; prog.hidden = false;
    var values = [], vmax = 0;
    for (var j = 0; j < ny; j++) {
      for (var i = 0; i < nx; i++) {
        var q = copy(p);
        q.k = k0 + (i + 0.5) * (k1 - k0) / nx;
        q.b = b0 + (j + 0.5) * (b1 - b0) / ny;
        var v = PendSim.maxKick(q).value;
        values.push(v > 0 && isFinite(v) ? v : (v === Infinity ? 64 : null));
        if (isFinite(v)) vmax = Math.max(vmax, v);
      }
      prog.value = (j + 1) / ny;
      await pause();
    }
    S.kickMap = { m: p.m, L: p.L, g: p.g, thetaRef: p.thetaRef, nx: nx, ny: ny, k0: k0, k1: k1, b0: b0, b1: b1, values: values, vmax: Math.max(vmax, 1e-6) };
    btn.disabled = false; prog.hidden = true;
    $('kickCanvas').style.height = '';
    renderKick();
  }

  /* ===================== Lessons ===================== */
  var LESSONS = [];
  function buildLessons() {
    LESSONS = PEND_LESSONS.build({ base: copy(REF.defaults.p), sim: PendSim, f: fmt });
    var list = $('lessonList');
    list.innerHTML = '';
    LESSONS.forEach(function (L, i) {
      var li = el('li'), b = el('button', { type: 'button' }, L.title);
      b.addEventListener('click', function () { applyLesson(i); });
      li.appendChild(b);
      list.appendChild(li);
    });
    $('lessonContent').innerHTML = '<p>Choose a lesson. Each one loads its settings, opens the matching analysis and ends with a discussion question.</p>';
  }

  function applyLesson(i) {
    var L = LESSONS[i];
    Array.prototype.forEach.call(document.querySelectorAll('#lessonList button'), function (b, j) {
      b.setAttribute('aria-current', j === i ? 'true' : 'false');
    });
    setPlaying(false);
    stopSweep();
    setRefMode(false);
    S.p = copy(REF.defaults.p);
    Object.keys(L.settings).forEach(function (k) { S.p[k] = k === 'thetaRef' ? L.settings[k] * DEG : L.settings[k]; });
    S.start = { theta0: L.start.theta0 * DEG, omega0: L.start.omega0 };
    S.kick = specRow('kick').value;
    S.kickMap = null; S.kickNow = null;
    if (L.eqParam) { S.eqParam = L.eqParam; $('eqParam').value = L.eqParam; }
    syncControls();
    restart();
    selectTab(L.tab || 'time', false);
    setStatus('Lesson ' + L.title + ' loaded. Press Play.');

    var c = $('lessonContent');
    c.innerHTML = '';
    c.appendChild(el('h3', null, L.title));
    c.appendChild(el('p', { 'class': 'small' }, 'Supports: ' + L.module + ' of the course.'));
    c.appendChild(el('p', { 'class': 'goal' }, 'Goal: ' + L.goal));
    L.body.filter(Boolean).forEach(function (para) { c.appendChild(el('p', null, para)); });
    c.appendChild(el('h3', null, 'Try this'));
    var ol = el('ol', { 'class': 'steps' });
    L.steps.forEach(function (s) {
      var li = el('li');
      li.appendChild(el('p', null, 'Do: ' + s.do));
      li.appendChild(el('p', null, 'Look for: ' + s.look));
      ol.appendChild(li);
    });
    c.appendChild(ol);
    c.appendChild(el('h3', null, 'Discussion question'));
    c.appendChild(el('p', null, L.question));
    var ans = el('p', { 'class': 'answer', id: 'lessonAnswer' }, L.answer);
    ans.hidden = true;
    var sb = el('button', { type: 'button', 'class': 'btn btn-quiet', 'aria-expanded': 'false', 'aria-controls': 'lessonAnswer' }, 'Show a model answer');
    sb.addEventListener('click', function () {
      ans.hidden = !ans.hidden;
      sb.setAttribute('aria-expanded', ans.hidden ? 'false' : 'true');
      sb.textContent = ans.hidden ? 'Show a model answer' : 'Hide the model answer';
    });
    c.appendChild(sb);
    c.appendChild(ans);
    var nav = el('div', { 'class': 'lesson-buttons' });
    if (i > 0) {
      var pb = el('button', { type: 'button', 'class': 'btn btn-quiet' }, 'Previous lesson');
      pb.addEventListener('click', function () { applyLesson(i - 1); });
      nav.appendChild(pb);
    }
    if (i < LESSONS.length - 1) {
      var nb = el('button', { type: 'button', 'class': 'btn' }, 'Next lesson');
      nb.addEventListener('click', function () { applyLesson(i + 1); });
      nav.appendChild(nb);
    }
    c.appendChild(nav);
  }

  function toggleLessons(open) {
    var panel = $('lessonPanel'), btn = $('lessonsToggle');
    var show = open === undefined ? panel.hidden : open;
    panel.hidden = !show;
    btn.setAttribute('aria-expanded', show ? 'true' : 'false');
    btn.textContent = show ? 'Hide lessons' : 'Lessons';
    if (show) panel.scrollIntoView({ behavior: reducedMotion ? 'auto' : 'smooth', block: 'start' });
  }

  /* ===================== Theme ===================== */
  var THEMES = ['auto', 'light', 'dark'];
  function applyTheme(t) {
    if (t === 'auto') document.documentElement.removeAttribute('data-theme');
    else document.documentElement.setAttribute('data-theme', t);
    $('themeToggle').textContent = 'Theme: ' + t;
    try { localStorage.setItem('pendlab-theme', t); } catch (e) { /* storage unavailable */ }
    markDirty();
    renderAll();
  }

  /* ===================== Keyboard ===================== */
  function onKey(e) {
    var tag = e.target && e.target.tagName;
    if (tag === 'INPUT' || tag === 'SELECT' || tag === 'TEXTAREA') return;
    if (e.ctrlKey || e.metaKey || e.altKey) return;
    if (tag === 'BUTTON' && (e.key === ' ' || e.key === 'Enter')) return;
    if (e.target && e.target.getAttribute && e.target.getAttribute('role') === 'tab' && (e.key === 'ArrowLeft' || e.key === 'ArrowRight')) return;
    var k = e.key.length === 1 ? e.key.toLowerCase() : e.key, done = true;
    if (k === 'q' || k === 'ArrowLeft') kick(-1);
    else if (k === 'p' || k === 'ArrowRight') kick(1);
    else if (k === ' ') setPlaying(!S.playing);
    else if (k === 'g') toggleGravity();
    else if (k === 'n') startAt(0, 'hanging');
    else if (k === 'h') startAt(Math.PI / 2, 'horizontal');
    else if (k === 'i') startAt(Math.PI, 'upright');
    else done = false;
    if (done) e.preventDefault();
  }

  /* ===================== Setup ===================== */
  function init() {
    buildSidebar();
    setupTabs();
    buildLessons();
    $('playBtn').addEventListener('click', function () { setPlaying(!S.playing); });
    $('restartBtn').addEventListener('click', function () { stopSweep(); restart(); setStatus('Restarted from the start angle and angular velocity.'); });
    $('speedSelect').addEventListener('change', function () { S.speed = parseFloat($('speedSelect').value); });
    $('kickCw').addEventListener('click', function () { kick(-1); });
    $('kickCcw').addEventListener('click', function () { kick(1); });
    $('gravityBtn').addEventListener('click', toggleGravity);
    $('refModeBtn').addEventListener('click', function () { setRefMode(!S.refMode); });
    $('startN').addEventListener('click', function () { startAt(0, 'hanging'); });
    $('startH').addEventListener('click', function () { startAt(Math.PI / 2, 'horizontal'); });
    $('startI').addEventListener('click', function () { startAt(Math.PI, 'upright'); });
    $('eqParam').addEventListener('change', function () { S.eqParam = $('eqParam').value; renderEquilibria(); });
    $('sweepBtn').addEventListener('click', function () { if (S.sweep) { stopSweep(); setStatus('Sweep stopped.'); } else startSweep(); });
    $('kickMapBtn').addEventListener('click', computeKickMap);
    $('lessonsToggle').addEventListener('click', function () { toggleLessons(); });
    $('themeToggle').addEventListener('click', function () {
      var cur = document.documentElement.getAttribute('data-theme') || 'auto';
      applyTheme(THEMES[(THEMES.indexOf(cur) + 1) % THEMES.length]);
    });
    var anim = $('anim');
    anim.addEventListener('pointerdown', onPointer);
    anim.addEventListener('contextmenu', function (e) { e.preventDefault(); });
    document.addEventListener('keydown', onKey);
    var resizeTimer = null;
    window.addEventListener('resize', function () {
      clearTimeout(resizeTimer);
      resizeTimer = setTimeout(function () { markDirty(); renderAll(); }, 120);
    });
    var saved;
    try { saved = localStorage.getItem('pendlab-theme') || 'auto'; } catch (e) { saved = 'auto'; }
    if (saved !== 'auto') document.documentElement.setAttribute('data-theme', saved);
    $('themeToggle').textContent = 'Theme: ' + saved;
    if (window.matchMedia) {
      window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', function () { markDirty(); renderAll(); });
    }
    restart();
    setStatus('Press Play, or choose a lesson. ' + stateText());
    requestAnimationFrame(tick);
  }

  init();
}());
