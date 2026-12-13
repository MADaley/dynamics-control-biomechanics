/*
 * pendsim.js
 * Pendulum with a torsional spring and a rotational damper at the pivot:
 *
 *   J thetaddot = -m g L sin(theta) - k (theta - thetaRef) - b thetadot,   J = m L^2
 *
 * theta is measured from the hanging position, counterclockwise positive.
 * Parameters p = {m, L, g, k, b, thetaRef} in SI units and radians.
 * Mirrors the MATLAB toolkit (+pend) and is checked against reference cases
 * exported from MATLAB (tests/test_pendsim.mjs).
 *
 * Numerical method: adaptive Dormand-Prince 5(4), the method of MATLAB ode45,
 * with relative tolerance 1e-10 and absolute tolerance 1e-12. The state is
 * [theta, omega, W], where W is the energy removed by the damper.
 *
 * Works in a browser (global PendSim) and in Node (module.exports).
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) {
    module.exports = factory();
  } else {
    root.PendSim = factory();
  }
}(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  const REL_TOL = 1e-10;
  const ABS_TOL = 1e-12;
  const MAX_STEP = 0.05;      // s
  const MIN_STEP = 1e-12;     // s
  const ROOT_SAMPLE = 0.005;  // rad, sampling step for equilibrium search
  const MAX_KICK = 64;        // rad/s, largest kick tried by maxKick

  /* ===================== Model ===================== */
  function inertia(p) { return p.m * p.L * p.L; }
  function gravityTorque(p) { return p.m * p.g * p.L; }   // mgL, N m

  function accel(p, th, om) {
    return (-gravityTorque(p) * Math.sin(th) - p.k * (th - p.thetaRef) - p.b * om) / inertia(p);
  }

  // Right-hand side of the augmented state [theta, omega, W].
  function rhs(p, x) {
    return [x[1], accel(p, x[0], x[1]), p.b * x[1] * x[1]];
  }

  function energy(p, th, om) {
    const kin = 0.5 * inertia(p) * om * om;
    const grav = gravityTorque(p) * (1 - Math.cos(th));
    const spr = 0.5 * p.k * (th - p.thetaRef) * (th - p.thetaRef);
    return { kinetic: kin, gravity: grav, spring: spr, total: kin + grav + spr };
  }

  /* ===================== Dormand-Prince 5(4) ===================== */
  const A = [
    [],
    [1 / 5],
    [3 / 40, 9 / 40],
    [44 / 45, -56 / 15, 32 / 9],
    [19372 / 6561, -25360 / 2187, 64448 / 6561, -212 / 729],
    [9017 / 3168, -355 / 33, 46732 / 5247, 49 / 176, -5103 / 18656],
    [35 / 384, 0, 500 / 1113, 125 / 192, -2187 / 6784, 11 / 84]
  ];
  const B5 = [35 / 384, 0, 500 / 1113, 125 / 192, -2187 / 6784, 11 / 84, 0];
  const B4 = [5179 / 57600, 0, 7571 / 16695, 393 / 640, -92097 / 339200, 187 / 2100, 1 / 40];

  // One trial step of size h from x. Returns the fifth-order state and the
  // scaled error norm (accept when err <= 1).
  function dpStep(p, x, h) {
    const n = x.length, K = [];
    for (let s = 0; s < 7; s++) {
      const y = x.slice();
      for (let j = 0; j < s; j++) {
        const a = A[s][j];
        if (a !== 0) for (let i = 0; i < n; i++) y[i] += h * a * K[j][i];
      }
      K.push(rhs(p, y));
    }
    const y5 = x.slice();
    let err = 0;
    for (let i = 0; i < n; i++) {
      let s5 = 0, s4 = 0;
      for (let s = 0; s < 7; s++) { s5 += B5[s] * K[s][i]; s4 += B4[s] * K[s][i]; }
      y5[i] += h * s5;
      const sc = ABS_TOL + REL_TOL * Math.max(Math.abs(x[i]), Math.abs(y5[i]));
      err = Math.max(err, Math.abs(h * (s5 - s4)) / sc);
    }
    return { y: y5, err: err };
  }

  // Integrate from x over a duration T (s). onStep(xOld, xNew, tNew) is called
  // after every accepted step and may return true to stop early.
  // Returns {x, t, h, stopped}; h is a suggested next step.
  function integrate(p, x, T, hInit, onStep) {
    let t = 0, h = Math.min(hInit || 1e-3, MAX_STEP, T), y = x.slice();
    if (!(T > 0)) return { x: y, t: 0, h: h, stopped: false };
    while (t < T) {
      if (t + h > T) h = T - t;
      const st = dpStep(p, y, h);
      if (st.err <= 1 || h <= MIN_STEP) {
        const old = y;
        y = st.y;
        t += h;
        if (onStep && onStep(old, y, t)) return { x: y, t: t, h: h, stopped: true };
        if (T - t < 1e-14 * Math.max(1, T)) break;
      }
      const fac = st.err === 0 ? 5 : Math.min(5, Math.max(0.2, 0.9 * Math.pow(st.err, -0.2)));
      h = Math.max(MIN_STEP, Math.min(MAX_STEP, h * fac));
    }
    return { x: y, t: T, h: h, stopped: false };
  }

  // Advance the state x = [theta, omega, W] by dt (s). Used by the live animation.
  function advance(p, x, dt, hInit) {
    const r = integrate(p, x.length === 3 ? x : [x[0], x[1], 0], dt, hInit);
    return { x: r.x, h: r.h };
  }

  function sortedKicks(kicks) {
    return (kicks || []).slice().sort(function (a, b) { return a.t - b.t; });
  }

  // Simulate from x0 = [theta0, omega0] for tEnd seconds, sampled every dt.
  // kicks: [{t, dOmega}] change omega at time t; a sample at a kick time
  // reports the state after the kick. Returns arrays t, theta, omega,
  // dissipated (energy removed by the damper) and kickWork (energy added by kicks).
  function simulate(p, x0, tEnd, opts) {
    opts = opts || {};
    const dt = opts.dt || 0.01;
    const n = Math.round(tEnd / dt);
    const kicks = sortedKicks(opts.kicks);
    const out = { t: [], theta: [], omega: [], dissipated: [], kickWork: [] };
    let x = [x0[0], x0[1], 0], t = 0, h = 1e-3, wk = 0, ki = 0;
    for (let i = 0; i <= n; i++) {
      const ti = i * dt;
      while (ki < kicks.length && kicks[ki].t <= ti + 1e-12) {
        const r = integrate(p, x, kicks[ki].t - t, h);
        x = r.x; h = r.h; t = kicks[ki].t;
        const w1 = x[1] + kicks[ki].dOmega;
        wk += 0.5 * inertia(p) * (w1 * w1 - x[1] * x[1]);
        x[1] = w1;
        ki++;
      }
      const r = integrate(p, x, ti - t, h);
      x = r.x; h = r.h; t = ti;
      out.t.push(ti); out.theta.push(x[0]); out.omega.push(x[1]);
      out.dissipated.push(x[2]); out.kickWork.push(wk);
    }
    return out;
  }

  /* ===================== Equilibria and linearization ===================== */
  // Net torque about the pivot at rest.
  function staticTorque(p, th) { return -gravityTorque(p) * Math.sin(th) - p.k * (th - p.thetaRef); }

  // Equilibrium angles in the window [a, b] (rad), ascending.
  // Returns {list, every}; every = true when no torque acts at any angle.
  function equilibria(p, a, b) {
    const G = gravityTorque(p), k = p.k, list = [];
    if (k === 0) {
      if (G === 0) return { list: [], every: true };
      for (let n = Math.ceil(a / Math.PI - 1e-12); n * Math.PI <= b + 1e-12; n++) list.push(n * Math.PI);
      return { list: list, every: false };
    }
    if (G === 0) {
      if (p.thetaRef >= a && p.thetaRef <= b) list.push(p.thetaRef);
      return { list: list, every: false };
    }
    // Every root satisfies |theta - thetaRef| <= mgL / k.
    const lo = Math.max(a, p.thetaRef - G / k - 1e-9), hi = Math.min(b, p.thetaRef + G / k + 1e-9);
    if (lo > hi) return { list: list, every: false };
    const N = Math.max(50, Math.ceil((hi - lo) / ROOT_SAMPLE));
    const f = function (th) { return staticTorque(p, th); };
    let x0 = lo, f0 = f(lo);
    for (let i = 1; i <= N; i++) {
      const x1 = lo + (hi - lo) * i / N, f1 = f(x1);
      if (f0 === 0) list.push(x0);
      else if (f0 * f1 < 0) list.push(bisect(f, x0, x1, f0));
      x0 = x1; f0 = f1;
    }
    if (f0 === 0) list.push(x0);
    return { list: dedupe(list), every: false };
  }

  function bisect(f, a, b, fa) {
    for (let it = 0; it < 200 && b - a > 1e-15 * Math.max(1, Math.abs(a)); it++) {
      const m = 0.5 * (a + b), fm = f(m);
      if (fm === 0) return m;
      if (fa * fm < 0) b = m; else { a = m; fa = fm; }
    }
    return 0.5 * (a + b);
  }

  function dedupe(list) {
    const out = [];
    list.sort(function (u, v) { return u - v; }).forEach(function (v) {
      if (!out.length || Math.abs(v - out[out.length - 1]) > 1e-9) out.push(v);
    });
    return out;
  }

  // Linearization about an equilibrium thetaStar:
  //   J x'' + b x' + kappa x = 0,   kappa = mgL cos(thetaStar) + k.
  // Eigenvalues are ordered as in +pend/linearize.m: lambda1 = (tr + sqrt(disc)) / 2.
  function linearize(p, thStar) {
    const J = inertia(p), kappa = gravityTorque(p) * Math.cos(thStar) + p.k, b = p.b;
    const tr = -b / J, det = kappa / J, disc = tr * tr - 4 * det;
    const tol = 1e-12 * Math.max(tr * tr, 4 * Math.abs(det), 1e-300);
    let lambda;
    if (disc >= 0) {
      const s = Math.sqrt(disc);
      lambda = [{ re: (tr + s) / 2, im: 0 }, { re: (tr - s) / 2, im: 0 }];
    } else {
      const s = Math.sqrt(-disc);
      lambda = [{ re: tr / 2 || 0, im: s / 2 }, { re: tr / 2 || 0, im: -s / 2 }];   // || 0 turns -0 into 0
    }
    let cls, stable;
    if (Math.abs(kappa) <= 1e-12 * Math.max(1, Math.abs(gravityTorque(p)) + Math.abs(p.k))) {
      cls = 'degenerate (no net stiffness)'; stable = false;
    } else if (kappa < 0) {
      cls = 'saddle'; stable = false;
    } else if (b === 0) {
      cls = 'center'; stable = false;
    } else if (b > 0) {
      stable = true;
      cls = Math.abs(disc) <= tol ? 'stable node, critically damped' : (disc < 0 ? 'stable focus' : 'stable node');
    } else {
      stable = false;
      cls = disc < 0 ? 'unstable focus' : 'unstable node';
    }
    const omegaN = kappa > 0 ? Math.sqrt(kappa / J) : NaN;
    const zeta = kappa > 0 ? b / (2 * Math.sqrt(J * kappa)) : NaN;
    const omegaD = kappa > 0 && zeta < 1 ? omegaN * Math.sqrt(1 - zeta * zeta) : NaN;
    return {
      thetaStar: thStar, kappa: kappa, lambda: lambda, cls: cls, stable: stable,
      omegaN: omegaN, zeta: zeta,
      periodSmall: kappa > 0 ? 2 * Math.PI / omegaN : NaN,
      periodDamped: isFinite(omegaD) ? 2 * Math.PI / omegaD : NaN,
      criticalDamping: kappa > 0 ? 2 * Math.sqrt(J * kappa) : NaN
    };
  }

  // The equilibrium closest to the angle th, with its linearization, or null.
  // With a spring every equilibrium lies within mgL / k of thetaRef, and one
  // lies within 2 pi of each end of that interval, so the search window is
  // centered on th moved into the interval.
  function nearestEquilibrium(p, th) {
    const r = p.k > 0 ? gravityTorque(p) / p.k : Infinity;
    const c = Math.min(p.thetaRef + r, Math.max(p.thetaRef - r, th));
    const eq = equilibria(p, c - 2 * Math.PI, c + 2 * Math.PI);
    if (eq.every || !eq.list.length) return null;
    let best = eq.list[0];
    eq.list.forEach(function (v) { if (Math.abs(v - th) < Math.abs(best - th)) best = v; });
    return linearize(p, best);
  }

  // The stable equilibrium closest to the spring reference, or null.
  function postureNearReference(p) {
    const eq = equilibria(p, p.thetaRef - 2 * Math.PI, p.thetaRef + 2 * Math.PI);
    let best = null;
    eq.list.forEach(function (v) {
      const L = linearize(p, v);
      if (L.kappa > 0 && (best === null || Math.abs(v - p.thetaRef) < Math.abs(best.thetaStar - p.thetaRef))) best = L;
    });
    return best;
  }

  /* ===================== Period of oscillation ===================== */
  // Time between the first two maxima of theta (omega crossing zero downward),
  // located by bisection within the step. A start at rest with the angular
  // acceleration negative counts as the first maximum, as in +pend/period.m.
  // NaN if fewer than two maxima occur within tMax.
  function period(p, x0, opts) {
    opts = opts || {};
    const tMax = opts.tMax || 60;
    const times = x0[1] === 0 && accel(p, x0[0], 0) < 0 ? [0] : [];
    let x = [x0[0], x0[1], 0], t = 0, h = 1e-3;
    const chunk = 0.01;
    while (t < tMax && times.length < 2) {
      const r = integrate(p, x, chunk, h);
      if (x[1] > 0 && r.x[1] <= 0) times.push(t + crossTime(p, x, chunk));
      x = r.x; h = r.h; t += chunk;
    }
    return times.length === 2 ? times[1] - times[0] : NaN;
  }

  // Time within [0, T] from state x at which omega reaches zero.
  function crossTime(p, x, T) {
    let a = 0, b = T;
    for (let it = 0; it < 60; it++) {
      const m = 0.5 * (a + b);
      const om = integrate(p, x, m, Math.min(1e-3, m)).x[1];
      if (om > 0) a = m; else b = m;
    }
    return 0.5 * (a + b);
  }

  // Complete elliptic integral of the first kind K(m), m = modulus^2, by the
  // arithmetic-geometric mean.
  function ellipticK(m) {
    let a = 1, g = Math.sqrt(1 - m);
    for (let i = 0; i < 40 && Math.abs(a - g) > 1e-15; i++) { const an = 0.5 * (a + g); g = Math.sqrt(a * g); a = an; }
    return Math.PI / (2 * a);
  }

  // Exact period of the undamped pendulum without a spring at amplitude amp (rad).
  function periodExact(p, amp) {
    return 4 * Math.sqrt(p.L / p.g) * ellipticK(Math.pow(Math.sin(amp / 2), 2));
  }

  /* ===================== Kick tolerance ===================== */
  // Largest single kick dOmega (rad/s, in direction dir) from rest at the
  // stable equilibrium nearest thetaRef that keeps |theta - thetaRef| below
  // limit (rad). With b >= 0 the largest excursion on each side occurs in the
  // first swing to that side, so each trial stops after two turning points.
  // Returns {value, start}; value is 0 when no stable posture exists and
  // Infinity when no kick up to opts.maxKick (default MAX_KICK) fails.
  function maxKick(p, opts) {
    opts = opts || {};
    const limit = opts.limit === undefined ? Math.PI / 2 : opts.limit;
    const dir = opts.dir || 1, tol = opts.tol || 1e-4, horizon = opts.horizon || 10, cap = opts.maxKick || MAX_KICK;
    const post = postureNearReference(p);
    if (!post || Math.abs(post.thetaStar - p.thetaRef) >= limit) return { value: 0, start: post ? post.thetaStar : null };
    const th0 = post.thetaStar;
    const fails = function (dw) {
      let turns = 0, failed = false, tPrev = 0;
      integrate(p, [th0, dir * dw, 0], horizon, 1e-3, function (xo, xn, t) {
        const h = t - tPrev;
        tPrev = t;
        let th = xn[0];
        if (xo[1] * xn[1] <= 0 && xo[1] !== 0) {   // turning point within the step
          turns++;
          th = hermitePeak(xo[0], xo[1], xn[0], xn[1], h);
        }
        if (Math.abs(th - p.thetaRef) > limit || Math.abs(xn[0] - p.thetaRef) > limit) { failed = true; return true; }
        return turns >= 2;
      });
      return failed;
    };
    let lo = 0, hi = 1;
    while (!fails(hi)) { lo = hi; hi *= 2; if (hi > cap) return { value: Infinity, start: th0 }; }
    while (hi - lo > tol) { const m = 0.5 * (lo + hi); if (fails(m)) hi = m; else lo = m; }
    return { value: lo, start: th0 };
  }

  // Extreme angle within a step, from the cubic Hermite interpolant of theta
  // (end values th0, th1 and slopes w0, w1 over the step length h).
  function hermitePeak(th0, w0, th1, w1, h) {
    const m0 = w0 * h, m1 = w1 * h, d = th1 - th0;
    // theta(s) = th0 + m0 s + c2 s^2 + c3 s^3 on s in [0, 1]
    const c2 = 3 * d - 2 * m0 - m1, c3 = -2 * d + m0 + m1;
    const qa = 3 * c3, qb = 2 * c2, qc = m0;
    let s;
    if (Math.abs(qa) < 1e-14) s = qb !== 0 ? -qc / qb : 0;
    else {
      const disc = Math.max(0, qb * qb - 4 * qa * qc), r = Math.sqrt(disc);
      const s1 = (-qb + r) / (2 * qa), s2 = (-qb - r) / (2 * qa);
      s = (s1 >= 0 && s1 <= 1) ? s1 : s2;
    }
    s = Math.min(1, Math.max(0, s));
    return th0 + m0 * s + c2 * s * s + c3 * s * s * s;
  }

  /* ===================== Equilibrium branches ===================== */
  // Curves of equilibria against one parameter, from the closed forms
  //   param 'k':        k(theta) = -mgL sin(theta) / (theta - thetaRef)
  //   param 'thetaRef': thetaRef(theta) = theta + mgL sin(theta) / k
  // over theta in [a, b]. Returns polylines {x (parameter), y (theta), stable}
  // split where the stability changes or the curve leaves [pMin, pMax].
  function branches(p, param, a, b, pMin, pMax, n) {
    n = n || 1200;
    const G = gravityTorque(p), segs = [];
    let cur = null;
    const flush = function () { if (cur && cur.x.length > 1) segs.push(cur); cur = null; };
    for (let i = 0; i <= n; i++) {
      const th = a + (b - a) * i / n;
      let v;
      if (param === 'k') {
        const d = th - p.thetaRef;
        v = Math.abs(d) < 1e-9 ? NaN : -G * Math.sin(th) / d;
      } else {
        v = p.k > 0 ? th + G * Math.sin(th) / p.k : NaN;
      }
      if (!isFinite(v) || v < pMin || v > pMax) { flush(); continue; }
      const kk = param === 'k' ? v : p.k;
      const stable = G * Math.cos(th) + kk > 0;
      if (cur && cur.stable !== stable) { cur.x.push(v); cur.y.push(th); flush(); }
      if (!cur) cur = { x: [], y: [], stable: stable };
      cur.x.push(v); cur.y.push(th);
    }
    flush();
    // Constant branch theta = thetaRef for every k when sin(thetaRef) = 0.
    if (param === 'k' && Math.abs(Math.sin(p.thetaRef)) < 1e-12 && p.thetaRef >= a && p.thetaRef <= b) {
      const kc = -G * Math.cos(p.thetaRef);   // kappa changes sign at k = kc
      const lo = Math.max(pMin, Math.min(pMax, kc)), hi = pMax;
      if (kc > pMin) segs.push({ x: [pMin, lo], y: [p.thetaRef, p.thetaRef], stable: false });
      if (hi > lo) segs.push({ x: [lo, hi], y: [p.thetaRef, p.thetaRef], stable: true });
    }
    return segs;
  }

  // Reference angles at which an equilibrium disappears in a fold (k < mgL).
  // Returns [{thetaRef, theta}] for the two folds nearest thetaRef = pi, or [].
  function folds(p) {
    const G = gravityTorque(p);
    if (!(p.k > 0) || p.k >= G) return [];
    const th = Math.acos(-p.k / G);
    return [-th, th].map(function (t) { return { theta: t, thetaRef: t + G * Math.sin(t) / p.k }; })
      .map(function (f) {
        const s = 2 * Math.PI * Math.round((Math.PI - f.thetaRef) / (2 * Math.PI));
        return { theta: f.theta + s, thetaRef: f.thetaRef + s };
      })
      .sort(function (u, v) { return u.thetaRef - v.thetaRef; });
  }

  return {
    REL_TOL: REL_TOL, ABS_TOL: ABS_TOL, MAX_KICK: MAX_KICK,
    inertia: inertia, gravityTorque: gravityTorque, accel: accel, rhs: rhs, energy: energy,
    integrate: integrate, advance: advance, simulate: simulate,
    staticTorque: staticTorque, equilibria: equilibria, linearize: linearize,
    nearestEquilibrium: nearestEquilibrium, postureNearReference: postureNearReference,
    period: period, periodExact: periodExact, ellipticK: ellipticK,
    maxKick: maxKick, branches: branches, folds: folds
  };
}));
