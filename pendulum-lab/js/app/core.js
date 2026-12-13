/*
 * app/core.js
 * Pendulum Lab page: the shared namespace PendLab, with helpers, the settings
 * table, the state of the run and its history. The other files in js/app add
 * their functions to PendLab, and input.js starts the page.
 *   controls.js    settings sidebar, readouts, status and actions
 *   animation.js   animation loop, pendulum drawing and phase portrait
 *   tabs.js        the five analysis tabs
 *   lessons-ui.js  the guided lessons (text in js/lessons.js)
 *   input.js       keyboard, pointer, theme and start-up
 * The model and all computations are in js/pendsim.js; the defaults and the
 * settings table come from MATLAB through js/defaults.js.
 */
var PendLab = (function () {
  'use strict';

  var D = PEND_DEFAULTS;
  var L = {
    DEG: Math.PI / 180,
    G_ON: D.defaults.p.g,       // gravity when switched on (m/s^2)
    HIST_MAX: 8000,             // samples kept for the plots
    WINDOW: 20,                 // time shown in the time plots (s)
    SWEEP_RATE: 20              // reference sweep rate (deg per simulated second)
  };

  /* ===================== Helpers ===================== */
  function asArray(v) { return v === null || v === undefined ? [] : (Array.isArray(v) ? v : [v]); }
  function $(id) { return document.getElementById(id); }
  // Number with d decimals (default 2), without a minus sign on zero.
  function fmt(v, d) {
    if (v === Infinity) return 'no limit';
    if (v === null || v === undefined || !isFinite(v)) return 'not defined';
    var t = Number(v).toFixed(d === undefined ? 2 : d);
    return /^-0\.?0*$/.test(t) ? t.slice(1) : t;
  }
  // Complex number {re, im} as "a + bi".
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
  // a + 2 pi n, the copy of angle a nearest th
  function nearestCopy(a, th) { return a + 2 * Math.PI * Math.round((th - a) / (2 * Math.PI)); }
  // Clears the overlay canvas over and sizes it to the plot canvas base; returns its context.
  function overlayCtx(base, over) {
    over.style.height = base.clientHeight + 'px';
    return Plot.prepare(over, base.clientWidth, base.clientHeight).ctx;
  }

  /* ===================== Settings table and state ===================== */
  var SPEC = asArray(D.spec);
  function specRow(name) { return SPEC.filter(function (r) { return r.name === name; })[0]; }
  function defaultParams() { return copy(D.defaults.p); }

  var S = {
    p: defaultParams(),
    start: { theta0: D.defaults.x0[0], omega0: D.defaults.x0[1] },
    kick: specRow('kick').value,
    x: [0, 0, 0], t: 0, h: 1e-3, kickWork: 0, energy0: 0,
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
    if (H.t.length > L.HIST_MAX) Object.keys(H).forEach(function (k) { H[k].splice(0, 1000); });
  }

  // Back to the start state, with a new history.
  function restart() {
    S.x = [S.start.theta0, S.start.omega0, 0];
    S.t = 0; S.h = 1e-3; S.kickWork = 0; S.changedMidRun = false;
    S.hist = newHist();
    record();
    S.energy0 = S.hist.tot[0];   // for the energy balance, which outlives the trimmed history
    S.view = null;
    markDirty();
    L.renderAll();
  }

  L.S = S;
  L.$ = $; L.fmt = fmt; L.fmtC = fmtC; L.clamp = clamp; L.copy = copy; L.el = el;
  L.cssVar = Plot.cssVar; L.nearestCopy = nearestCopy; L.overlayCtx = overlayCtx;
  L.specRow = specRow; L.defaultParams = defaultParams;
  L.markDirty = markDirty; L.record = record; L.restart = restart;
  return L;
}());
