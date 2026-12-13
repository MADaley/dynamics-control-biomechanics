/*
 * app/input.js
 * Keyboard and pointer input, the color theme, and start-up of the page:
 * builds the sidebar, tabs and lessons, connects the buttons and starts the
 * animation loop. Loaded last.
 */
(function (L) {
  'use strict';

  var S = L.S, $ = L.$;

  /* ===================== Keyboard ===================== */
  function onKey(e) {
    var tag = e.target && e.target.tagName;
    if (tag === 'INPUT' || tag === 'SELECT' || tag === 'TEXTAREA') return;
    if (e.ctrlKey || e.metaKey || e.altKey) return;
    if (tag === 'BUTTON' && (e.key === ' ' || e.key === 'Enter')) return;
    var k = e.key.length === 1 ? e.key.toLowerCase() : e.key, done = true;
    if (k === 'q' || k === 'ArrowLeft') L.kick(-1);
    else if (k === 'p' || k === 'ArrowRight') L.kick(1);
    else if (k === ' ') L.setPlaying(!S.playing);
    else if (k === 'g') L.toggleGravity();
    else if (k === 'n') L.startAt(0, 'hanging');
    else if (k === 'h') L.startAt(Math.PI / 2, 'horizontal');
    else if (k === 'i') L.startAt(Math.PI, 'upright');
    else done = false;
    if (done) e.preventDefault();
  }

  /* ===================== Pointer in the animation ===================== */
  // Click or tap places the pendulum; shift-click, right-click or reference
  // mode sets the spring reference.
  function onPointer(e) {
    var g = L.animGeom(), rect = $('anim').getBoundingClientRect();
    var x = (e.clientX - rect.left - g.cx) / g.s, y = -(e.clientY - rect.top - g.cy) / g.s;
    if (Math.hypot(x, y) < 0.05) return;
    var ang = Math.atan2(x, -y);
    if (S.refMode || e.shiftKey || e.button === 2) {
      L.setReferenceAt(ang);
      L.setRefMode(false);
    } else if (e.button === 0) {
      L.placeBob(ang, Math.hypot(x, y));
    }
    e.preventDefault();
  }

  /* ===================== Theme ===================== */
  var THEMES = ['auto', 'light', 'dark'];
  // 'auto' follows the system setting.
  function setTheme(t) {
    if (t === 'auto') document.documentElement.removeAttribute('data-theme');
    else document.documentElement.setAttribute('data-theme', t);
    $('themeToggle').textContent = 'Theme: ' + t;
  }
  function nextTheme() {
    var t = THEMES[(THEMES.indexOf(document.documentElement.getAttribute('data-theme') || 'auto') + 1) % THEMES.length];
    setTheme(t);
    try { localStorage.setItem('pendlab-theme', t); } catch (e) { /* storage unavailable */ }
    redraw();
  }
  function redraw() { L.markDirty(); L.renderAll(); }

  /* ===================== Start-up ===================== */
  function init() {
    L.buildSidebar();
    L.setupTabs();
    L.buildLessons();
    $('playBtn').addEventListener('click', function () { L.setPlaying(!S.playing); });
    $('restartBtn').addEventListener('click', function () { L.stopSweep(); L.restart(); L.setStatus('Restarted from the start angle and angular velocity.'); });
    $('speedSelect').addEventListener('change', function () { S.speed = parseFloat($('speedSelect').value); });
    $('kickCw').addEventListener('click', function () { L.kick(-1); });
    $('kickCcw').addEventListener('click', function () { L.kick(1); });
    $('gravityBtn').addEventListener('click', L.toggleGravity);
    $('refModeBtn').addEventListener('click', function () { L.setRefMode(!S.refMode); });
    $('startN').addEventListener('click', function () { L.startAt(0, 'hanging'); });
    $('startH').addEventListener('click', function () { L.startAt(Math.PI / 2, 'horizontal'); });
    $('startI').addEventListener('click', function () { L.startAt(Math.PI, 'upright'); });
    $('eqParam').addEventListener('change', function () { S.eqParam = $('eqParam').value; L.renderEquilibria(); });
    $('sweepBtn').addEventListener('click', function () { if (S.sweep) { L.stopSweep(); L.setStatus('Sweep stopped.'); } else L.startSweep(); });
    $('kickMapBtn').addEventListener('click', L.computeKickMap);
    $('lessonsToggle').addEventListener('click', function () { L.toggleLessons(); });
    $('themeToggle').addEventListener('click', nextTheme);
    var anim = $('anim');
    anim.addEventListener('pointerdown', onPointer);
    anim.addEventListener('contextmenu', function (e) { e.preventDefault(); });
    document.addEventListener('keydown', onKey);
    var resizeTimer = null;
    window.addEventListener('resize', function () {
      clearTimeout(resizeTimer);
      resizeTimer = setTimeout(redraw, 120);
    });
    var saved;
    try { saved = localStorage.getItem('pendlab-theme') || 'auto'; } catch (e) { saved = 'auto'; }
    setTheme(saved);
    if (window.matchMedia) window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', redraw);
    L.restart();
    L.setStatus('Press Play, or choose a lesson. ' + L.stateText());
    requestAnimationFrame(L.tick);
  }

  init();
}(PendLab));
