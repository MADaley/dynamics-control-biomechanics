/*
 * app/tabs.js
 * The five analysis tabs: angle and velocity, energy, eigenvalues,
 * equilibria (with the open circle at the current state on an overlay), and
 * kick tolerance with its map over stiffness and damping.
 */
(function (L) {
  'use strict';

  var S = L.S, $ = L.$, fmt = L.fmt, DEG = L.DEG;

  /* ===================== Tab switching ===================== */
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
  // Click, and the arrow, Home and End keys of the ARIA tab pattern.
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

  /* ===================== Angle, velocity and energy against time ===================== */
  // Samples of the last WINDOW seconds, thinned to at most 1500 points.
  function recent(keys) {
    var H = S.hist, t0 = Math.max(0, S.t - L.WINDOW), i0 = 0;
    while (i0 < H.t.length - 1 && H.t[i0] < t0) i0++;
    var step = Math.max(1, Math.ceil((H.t.length - i0) / 1500)), out = { xl: [t0, t0 + L.WINDOW] };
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
    var bal = H.tot[n] + H.wd[n] - H.wk[n] - S.energy0;
    $('energyText').textContent = S.changedMidRun
      ? 'A setting changed during this run, which changes the energy of a given state, so the balance does not apply. Press Restart.'
      : 'Energy balance: total + removed - added - starting energy = ' + bal.toExponential(1) + ' J (zero within the accuracy of the integration).';
  }

  /* ===================== Eigenvalues ===================== */
  function renderEigen() {
    var p = S.p, ne = PendSim.nearestEquilibrium(p, S.x[0]);
    if (!ne) {
      $('eigenText').textContent = p.g === 0 && p.k === 0 ? 'With no gravity and no spring, no torque acts at rest: every angle is an equilibrium.' : 'No equilibrium found.';
      Plot.render($('eigenCanvas'), { panelHeight: 300, panels: [{ xLabel: 'Re lambda (1/s)', yLabel: 'Im lambda (1/s)', series: [] }] });
      return;
    }
    // Path of the two eigenvalues as b runs from 0 to 10 N m s/rad
    var l1 = { x: [], y: [] }, l2 = { x: [], y: [] }, q = L.copy(p);
    for (var i = 0; i <= 400; i++) {
      q.b = 10 * i / 400;
      var lz = PendSim.linearize(q, ne.thetaStar);
      l1.x.push(lz.lambda[0].re); l1.y.push(lz.lambda[0].im);
      l2.x.push(lz.lambda[1].re); l2.y.push(lz.lambda[1].im);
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
          { x: l1.x, y: l1.y, style: 3, color: L.cssVar('--grey'), label: 'path as b goes 0 to 10' },
          { x: l2.x, y: l2.y, style: 3, color: L.cssVar('--grey') },
          { x: pts.x, y: pts.y, points: true, style: 1, radius: 6, label: 'eigenvalues now' }
        ]
      }]
    });
    $('eigenText').textContent = 'Linearization about the nearest equilibrium, ' + fmt(ne.thetaStar / DEG, 1) + ' deg: net stiffness kappa = ' + fmt(ne.kappa, 2) +
      ' N m/rad, eigenvalues ' + L.fmtC(ne.lambda[0], 2) + ' and ' + L.fmtC(ne.lambda[1], 2) + ' 1/s, ' + ne.cls + '.' +
      (ne.kappa > 0 ? ' Critical damping b = ' + fmt(ne.criticalDamping, 2) + ' N m s/rad; damping ratio ' + fmt(ne.zeta, 3) + '.' : '');
  }

  /* ===================== Equilibria ===================== */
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
      pushBranches(panel, PendSim.branches(p, 'k', win[0], win[1], 0, 100));
      panel.xLabel = 'spring stiffness k (N m/rad)'; panel.xLim = [0, 100]; panel.yLim = [c - 200, c + 200];
      panel.refs = [{ x: p.k, label: 'k now' }];
      var crit = -G * Math.cos(p.thetaRef);
      text = Math.abs(Math.sin(p.thetaRef)) < 1e-9 && crit > 0
        ? 'The posture at the reference angle (' + fmt(p.thetaRef / DEG, 0) + ' deg) has the net stiffness k - ' + fmt(crit, 2) + ' N m/rad. It is stable for k > ' + fmt(crit, 2) + ' N m/rad, where the curve branches (a pitchfork).'
        : 'Each curve is the set of angles at which the spring torque balances gravity, for each stiffness.';
    } else {
      var span = Math.min(4 * Math.PI, 2 * Math.PI + G / p.k + 0.2);
      var segs = PendSim.branches(p, 'thetaRef', -span, span, -360 * DEG, 360 * DEG, 2400);
      segs.forEach(function (s) { s.x = s.x.map(function (v) { return v / DEG; }); });
      pushBranches(panel, segs);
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
  // Branches as series: stable thick, unstable thin in magenta, one legend entry each.
  function pushBranches(panel, segs) {
    var shown = { s: false, u: false };
    segs.forEach(function (s) {
      var y = s.y.map(function (v) { return v / DEG; });
      var lab = s.stable ? (shown.s ? undefined : 'stable') : (shown.u ? undefined : 'unstable');
      if (s.stable) shown.s = true; else shown.u = true;
      panel.series.push({ x: s.x, y: y, style: s.stable ? 0 : 2, label: lab, color: s.stable ? undefined : L.cssVar('--s2') });
    });
  }
  // Open circle at the current setting and angle, on the overlay canvas.
  function drawEqDot() {
    var T = S.transforms.eq;
    if (!T) return;
    var ctx = L.overlayCtx($('eqCanvas'), $('eqDot'));
    var xv = S.eqParam === 'k' ? S.p.k : S.p.thetaRef / DEG, yv = S.x[0] / DEG;
    if (xv < T.xLim[0] || xv > T.xLim[1] || yv < T.yLim[0] || yv > T.yLim[1]) return;
    ctx.strokeStyle = L.cssVar('--ink'); ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(T.sx(xv), T.sy(yv), 7, 0, 2 * Math.PI); ctx.stroke();
  }

  /* ===================== Kick tolerance ===================== */
  // The largest kick is recomputed 150 ms after the settings stop changing,
  // and the text quotes the reference angle it was computed for.
  var kickTimer = null;
  function scheduleKickTolerance() {
    clearTimeout(kickTimer);
    kickTimer = setTimeout(function () { S.kickNow = null; S.dirty.kick = true; if (S.tab === 'kick') renderKick(); }, 150);
  }
  function kickSummary() {
    if (!S.kickNow) S.kickNow = { r: PendSim.maxKick(S.p), thetaRef: S.p.thetaRef };
    return S.kickNow;
  }
  function renderKick() {
    var K = kickSummary(), r = K.r, p = S.p, ref = fmt(K.thetaRef / DEG, 1);
    $('kickText').textContent = r.start === null || r.value === 0
      ? 'No stable equilibrium lies within 90 deg of the reference angle (' + ref + ' deg), so no kick is survived. Raise k above m g L for an upright reference.'
      : 'From rest at the equilibrium ' + fmt(r.start / DEG, 1) + ' deg, the largest counterclockwise kick that keeps the angle within 90 deg of the reference (' + ref + ' deg) is ' +
        (r.value === Infinity
          ? 'above ' + PendSim.MAX_KICK + ' rad/s, the largest kick tried.'
          : fmt(r.value, 2) + ' rad/s, ' + fmt(r.value / S.kick, 1) + ' times the current kick size.');
    var M = S.kickMap, canvas = $('kickCanvas');
    var current = M && M.m === p.m && M.L === p.L && M.g === p.g && M.thetaRef === p.thetaRef;
    canvas.hidden = !current;
    if (!current) {
      $('kickMapText').textContent = M ? 'The map was computed for other settings of m, L, g or the reference; press Compute map again.' : 'Compute map finds the largest kick over a grid of stiffness and damping, with the other settings as in the sidebar.';
      return;
    }
    Plot.render(canvas, {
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
  // Largest kick over a grid of k and b, one row per frame so the page stays responsive.
  async function computeKickMap() {
    var p = L.copy(S.p), nx = 20, ny = 16, k0 = 0, k1 = 60, b0 = 0, b1 = 6;
    var btn = $('kickMapBtn'), prog = $('kickProgress');
    btn.disabled = true; prog.hidden = false;
    var values = [], vmax = 0;
    for (var j = 0; j < ny; j++) {
      for (var i = 0; i < nx; i++) {
        var q = L.copy(p);
        q.k = k0 + (i + 0.5) * (k1 - k0) / nx;
        q.b = b0 + (j + 0.5) * (b1 - b0) / ny;
        var v = PendSim.maxKick(q).value;
        values.push(v > 0 && isFinite(v) ? v : (v === Infinity ? PendSim.MAX_KICK : null));
        if (isFinite(v)) vmax = Math.max(vmax, v);
      }
      prog.value = (j + 1) / ny;
      await new Promise(function (res) { setTimeout(res, 0); });
    }
    S.kickMap = { m: p.m, L: p.L, g: p.g, thetaRef: p.thetaRef, nx: nx, ny: ny, k0: k0, k1: k1, b0: b0, b1: b1, values: values, vmax: Math.max(vmax, 1e-6) };
    btn.disabled = false; prog.hidden = true;
    renderKick();
  }

  L.selectTab = selectTab; L.setupTabs = setupTabs; L.renderTab = renderTab;
  L.renderEquilibria = renderEquilibria; L.drawEqDot = drawEqDot;
  L.scheduleKickTolerance = scheduleKickTolerance; L.computeKickMap = computeKickMap;
}(PendLab));
