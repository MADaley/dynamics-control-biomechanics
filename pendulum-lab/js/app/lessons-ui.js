/*
 * app/lessons-ui.js
 * The lesson panel: the list of lessons from js/lessons.js, and loading a
 * lesson (its settings, start state and analysis tab) with its text.
 */
(function (L) {
  'use strict';

  var S = L.S, $ = L.$, el = L.el, DEG = L.DEG;
  var reducedMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var LESSONS = [];

  function buildLessons() {
    LESSONS = PEND_LESSONS.build({ base: L.defaultParams(), sim: PendSim, f: L.fmt, fc: L.fmtC, kick: L.specRow('kick').value });
    var list = $('lessonList');
    list.innerHTML = '';
    LESSONS.forEach(function (lesson, i) {
      var li = el('li'), b = el('button', { type: 'button' }, lesson.title);
      b.addEventListener('click', function () { applyLesson(i); });
      li.appendChild(b);
      list.appendChild(li);
    });
    $('lessonContent').innerHTML = '<p>Choose a lesson. Each one loads its settings, opens the matching analysis and ends with a discussion question.</p>';
  }

  function applyLesson(i) {
    var lesson = LESSONS[i];
    Array.prototype.forEach.call(document.querySelectorAll('#lessonList button'), function (b, j) {
      b.setAttribute('aria-current', j === i ? 'true' : 'false');
    });
    L.setPlaying(false);
    L.stopSweep();
    L.setRefMode(false);
    S.p = L.defaultParams();
    Object.keys(lesson.settings).forEach(function (k) { S.p[k] = k === 'thetaRef' ? lesson.settings[k] * DEG : lesson.settings[k]; });
    S.start = { theta0: lesson.start.theta0 * DEG, omega0: lesson.start.omega0 };
    S.kick = L.specRow('kick').value;
    S.kickMap = null; S.kickNow = null;
    if (lesson.eqParam) { S.eqParam = lesson.eqParam; $('eqParam').value = lesson.eqParam; }
    L.syncControls();
    L.restart();
    L.selectTab(lesson.tab || 'time', false);
    L.setStatus('Lesson ' + lesson.title + ' loaded. Press Play.');
    showLesson(lesson, i);
  }

  // Lesson text: goal, explanation, steps, question, model answer and navigation.
  function showLesson(lesson, i) {
    var c = $('lessonContent');
    c.innerHTML = '';
    c.appendChild(el('h3', null, lesson.title));
    c.appendChild(el('p', { 'class': 'small' }, 'Supports: ' + lesson.module + ' of the course.'));
    c.appendChild(el('p', { 'class': 'goal' }, 'Goal: ' + lesson.goal));
    lesson.body.filter(Boolean).forEach(function (para) { c.appendChild(el('p', null, para)); });
    c.appendChild(el('h3', null, 'Try this'));
    var ol = el('ol', { 'class': 'steps' });
    lesson.steps.forEach(function (s) {
      var li = el('li');
      li.appendChild(el('p', null, 'Do: ' + s.do));
      li.appendChild(el('p', null, 'Look for: ' + s.look));
      ol.appendChild(li);
    });
    c.appendChild(ol);
    c.appendChild(el('h3', null, 'Discussion question'));
    c.appendChild(el('p', null, lesson.question));
    var ans = el('p', { 'class': 'answer', id: 'lessonAnswer' }, lesson.answer);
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

  // Show or hide the lesson panel; toggles when open is undefined.
  function toggleLessons(open) {
    var panel = $('lessonPanel'), btn = $('lessonsToggle');
    var show = open === undefined ? panel.hidden : open;
    panel.hidden = !show;
    btn.setAttribute('aria-expanded', show ? 'true' : 'false');
    btn.textContent = show ? 'Hide lessons' : 'Lessons';
    if (show) panel.scrollIntoView({ behavior: reducedMotion ? 'auto' : 'smooth', block: 'start' });
  }

  L.buildLessons = buildLessons; L.toggleLessons = toggleLessons;
}(PendLab));
