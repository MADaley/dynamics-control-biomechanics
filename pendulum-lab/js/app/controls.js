/*
 * app/controls.js
 * Settings sidebar (built from the MATLAB settings table), readouts, status
 * line, and the actions behind the buttons and keys: play, kick, gravity,
 * start positions, placing the pendulum, the spring reference and its sweep.
 */
(function (L) {
  'use strict';

  var S = L.S, $ = L.$, fmt = L.fmt, DEG = L.DEG;

  /* ===================== Settings sidebar ===================== */
  var controlInputs = {};
  function getValue(name) {
    var r = L.specRow(name);
    if (name === 'theta0') return S.start.theta0 * r.scale;
    if (name === 'omega0') return S.start.omega0 * r.scale;
    if (name === 'kick') return S.kick;
    return S.p[name] * r.scale;
  }
  function setValue(name, v) {
    var r = L.specRow(name);
    if (name === 'theta0') S.start.theta0 = v / r.scale;
    else if (name === 'omega0') S.start.omega0 = v / r.scale;
    else if (name === 'kick') S.kick = v;
    else S.p[name] = v / r.scale;
  }
  // v with one decimal more than the slider step, without trailing zeros.
  function cleanNumber(v, step) {
    var d = Math.max(0, Math.min(6, Math.ceil(-Math.log10(step)) + 1));
    var t = Number(v).toFixed(d);
    return t.indexOf('.') >= 0 ? t.replace(/0+$/, '').replace(/\.$/, '') : t;
  }
  // A labeled number box and slider for one row of the settings table.
  function makeControl(row) {
    var id = 'ctl-' + row.name;
    var wrap = L.el('div', { 'class': 'control' });
    var head = L.el('div', { 'class': 'control-head' });
    head.appendChild(L.el('label', { 'for': id + '-num' }, row.label + ' (' + row.units + ')'));
    var num = L.el('input', { type: 'number', id: id + '-num', step: 'any', min: row.min, max: row.max, 'aria-describedby': id + '-desc' });
    head.appendChild(num);
    var rng = L.el('input', { type: 'range', id: id, min: row.min, max: row.max, step: row.step,
      'aria-label': row.label + ' slider', 'aria-describedby': id + '-desc' });
    wrap.appendChild(head);
    wrap.appendChild(rng);
    wrap.appendChild(L.el('p', { 'class': 'desc', id: id + '-desc' }, row.description));
    rng.addEventListener('input', function () {
      var x = parseFloat(rng.value);
      num.value = cleanNumber(x, row.step);
      setValue(row.name, x);
      settingChanged(row.name);
    });
    num.addEventListener('change', function () {
      var x = parseFloat(num.value);
      if (!isFinite(x)) { num.value = cleanNumber(getValue(row.name), row.step); return; }
      x = L.clamp(x, row.min, row.max);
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
      var fs = L.el('fieldset');
      fs.appendChild(L.el('legend', null, g.legend));
      g.names.forEach(function (n) { fs.appendChild(makeControl(L.specRow(n))); });
      box.appendChild(fs);
    });
    syncControls();
  }
  // Show the current settings in the sidebar and on the gravity button.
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
    if (name === 'theta0' || name === 'omega0') { L.restart(); return; }
    if (name === 'k' && S.p.k === 0) S.kickMap = null;
    paramsChanged();
  }
  // After any change of a model parameter.
  function paramsChanged() {
    if (S.t > 0) S.changedMidRun = true;
    L.markDirty();
    L.scheduleKickTolerance();
    if (!S.playing) L.renderAll();
  }

  /* ===================== Readouts and status ===================== */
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
      rows.push(['Eigenvalues', L.fmtC(ne.lambda[0], 2) + ', ' + L.fmtC(ne.lambda[1], 2) + ' 1/s']);
      rows.push(['Natural frequency', fmt(ne.omegaN, 2) + ' rad/s']);
      rows.push(['Damping ratio', fmt(ne.zeta, 3)]);
      rows.push(['Small-swing period', fmt(ne.periodSmall, 3) + ' s']);
      rows.push(['Type', ne.cls]);
    }
    var dl = $('readouts');
    dl.innerHTML = '';
    rows.forEach(function (r) { dl.appendChild(L.el('dt', null, r[0])); dl.appendChild(L.el('dd', null, r[1])); });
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
    if (!on) L.renderAll();
  }

  // Change the angular velocity by one kick, counterclockwise for dir = 1.
  function kick(dir) {
    var J = PendSim.inertia(S.p), w0 = S.x[1], w1 = w0 + dir * S.kick;
    S.kickWork += 0.5 * J * (w1 * w1 - w0 * w0);
    S.x[1] = w1;
    L.record();
    S.flash = { dir: dir, until: performance.now() + 400 };
    setStatus('Kick: angular velocity changed by ' + (dir > 0 ? '+' : '-') + fmt(S.kick, 2) + ' rad/s' + (dir > 0 ? ' (counterclockwise).' : ' (clockwise).') + (S.playing ? '' : ' Press Play to see the motion.'));
    S.dirty.readouts = true;
    if (!S.playing) L.renderAll();
  }

  function toggleGravity() {
    S.p.g = S.p.g > 0 ? 0 : L.G_ON;
    syncControls();
    setStatus(S.p.g > 0 ? 'Gravity on.' : 'Gravity off: only the spring and the damper act.');
    paramsChanged();
  }

  // Start at rest at th + 2 pi n, the copy nearest the spring reference.
  function startAt(th, name) {
    setPlaying(false);
    stopSweep();
    S.start.theta0 = L.nearestCopy(th, S.p.thetaRef);
    S.start.omega0 = 0;
    syncControls();
    L.restart();
    setStatus('Start ' + name + ', at rest. Press Play.');
  }

  // Start at rest at angle th with length len (a click in the animation).
  function placeBob(th, len) {
    setPlaying(false);
    stopSweep();
    S.p.L = L.clamp(len, L.specRow('L').min, L.specRow('L').max);
    S.start.theta0 = th;
    S.start.omega0 = 0;
    S.p.thetaRef = L.nearestCopy(S.p.thetaRef, th);   // keep the spring unwound
    syncControls();
    L.restart();
    L.scheduleKickTolerance();                         // the length changed
    setStatus('Pendulum placed at ' + fmt(th / DEG, 1) + ' deg with length ' + fmt(S.p.L, 2) + ' m. Press Play.');
  }

  function setReferenceAt(phi) {
    S.p.thetaRef = L.nearestCopy(phi, S.x[0]);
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

  /* ----- Reference sweep (lesson 7): up by 360 deg and back, while playing ----- */
  function startSweep() {
    var lo = S.p.thetaRef / DEG;
    S.sweep = { lo: lo, hi: lo + 360, dir: 1 };
    $('sweepBtn').textContent = 'Stop the sweep';
    $('sweepBtn').setAttribute('aria-pressed', 'true');
    if (!S.playing) setPlaying(true);
    setStatus('Sweeping the reference up from ' + fmt(lo, 0) + ' to ' + fmt(lo + 360, 0) + ' deg and back, at ' + L.SWEEP_RATE + ' deg/s.');
  }
  function stopSweep() {
    S.sweep = null;
    $('sweepBtn').textContent = 'Sweep the reference up and down';
    $('sweepBtn').setAttribute('aria-pressed', 'false');
  }
  // Move the reference by dt seconds of the sweep (called by the animation loop).
  function advanceSweep(dt) {
    var sw = S.sweep, r = S.p.thetaRef / DEG + sw.dir * L.SWEEP_RATE * dt;
    if (sw.dir > 0 && r >= sw.hi) { r = sw.hi; sw.dir = -1; setStatus('Sweeping the reference back down.'); }
    if (sw.dir < 0 && r <= sw.lo) { r = sw.lo; stopSweep(); setStatus('Sweep finished.'); }
    S.p.thetaRef = r * DEG;
    paramsChanged();          // as any setting change: no energy balance, new kick tolerance
    S.dirty.controls = true;
  }

  L.buildSidebar = buildSidebar; L.syncControls = syncControls;
  L.updateReadouts = updateReadouts; L.setStatus = setStatus; L.stateText = stateText;
  L.setPlaying = setPlaying; L.kick = kick; L.toggleGravity = toggleGravity;
  L.startAt = startAt; L.placeBob = placeBob; L.setReferenceAt = setReferenceAt; L.setRefMode = setRefMode;
  L.startSweep = startSweep; L.stopSweep = stopSweep; L.advanceSweep = advanceSweep;
}(PendLab));
