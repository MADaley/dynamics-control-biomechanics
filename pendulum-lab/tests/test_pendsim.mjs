// test_pendsim.mjs
// Compares the JavaScript simulator (js/pendsim.js) with reference results
// exported from the MATLAB toolkit (tools/exportWebReference.m).
// Run from the lab folder (pendulum-lab/):  node tests/test_pendsim.mjs
import { createRequire } from 'node:module';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const here = dirname(fileURLToPath(import.meta.url));
const require = createRequire(import.meta.url);
const Sim = require(join(here, '..', 'js', 'pendsim.js'));
const ref = JSON.parse(readFileSync(join(here, '..', 'data', 'reference.json'), 'utf8'));
const asArray = (v) => (v === null || v === undefined) ? [] : (Array.isArray(v) ? v : [v]);
const num = (v) => (v === null ? NaN : v);   // MATLAB writes NaN and Inf as null

let passed = 0, failed = 0;
const worst = {};
function check(label, ok, detail) {
  if (ok) passed++; else { failed++; console.log('FAIL  ' + label + (detail ? '  ' + detail : '')); }
}
function close(group, label, a, b, tol) {
  if (Number.isNaN(num(b)) && !Number.isFinite(a)) { check(label, true); return; }
  const err = Math.abs(a - b);
  worst[group] = Math.max(worst[group] || 0, err);
  check(label, err <= tol, `js ${a}  matlab ${b}  diff ${err.toExponential(2)}`);
}

// ----- Trajectories -----
for (const c of asArray(ref.trajectories)) {
  const kicks = asArray(c.kicks).map((k) => ({ t: k.t, dOmega: k.dOmega }));
  const out = Sim.simulate(c.p, c.x0, c.tEnd, { dt: c.dt, kicks });
  check(c.name + ': sample count', out.t.length === c.t.length, `${out.t.length} vs ${c.t.length}`);
  for (let i = 0; i < c.t.length; i++) {
    close('trajectory theta (rad)', `${c.name}: theta at t = ${c.t[i]}`, out.theta[i], c.theta[i], 1e-6);
    close('trajectory omega (rad/s)', `${c.name}: omega at t = ${c.t[i]}`, out.omega[i], c.omega[i], 1e-6);
    close('energy removed by damper (J)', `${c.name}: dissipated at t = ${c.t[i]}`, out.dissipated[i], c.dissipated[i], 1e-6);
    close('energy added by kicks (J)', `${c.name}: kick work at t = ${c.t[i]}`, out.kickWork[i], c.kickWork[i], 1e-9);
  }
}

// ----- Equilibria and linearizations -----
for (const c of asArray(ref.equilibria)) {
  const label = `equilibria k = ${c.p.k}, thetaRef = ${c.p.thetaRef}`;
  const th = asArray(c.theta);
  const js = Sim.equilibria(c.p, c.window[0], c.window[1]).list;
  check(label + ': count', js.length === th.length, `${js.length} vs ${th.length}`);
  th.forEach((v, i) => close('equilibrium angle (rad)', `${label}: root ${i}`, js[i], v, 1e-9));
  asArray(c.lin).forEach((L, i) => {
    const J = Sim.linearize(c.p, L.thetaStar);
    close('net stiffness (N m/rad)', `${label}: kappa ${i}`, J.kappa, L.kappa, 1e-9);
    [0, 1].forEach((j) => {
      close('eigenvalue (1/s)', `${label}: Re lambda ${j}`, J.lambda[j].re, L.lambdaRe[j], 1e-9);
      close('eigenvalue (1/s)', `${label}: Im lambda ${j}`, J.lambda[j].im, L.lambdaIm[j], 1e-9);
    });
    check(`${label}: class ${i}`, J.cls === L.cls, `${J.cls} vs ${L.cls}`);
  });
}

// ----- Periods -----
for (const c of asArray(ref.periods)) {
  const label = `period from theta0 = ${c.x0[0].toFixed(4)}, b = ${c.p.b}, k = ${c.p.k}`;
  close('period (s)', label, Sim.period(c.p, c.x0), c.T, 1e-7);
  if (c.Texact !== null) close('exact period (s)', label + ' exact', Sim.periodExact(c.p, c.x0[0]), c.Texact, 1e-12);
}

// ----- Largest kick -----
for (const c of asArray(ref.maxKick)) {
  const label = `largest kick k = ${c.p.k}, b = ${c.p.b}`;
  const r = Sim.maxKick(c.p);
  if (c.value === null) check(label, r.value === Infinity, `js ${r.value}  matlab Inf`);
  else close('largest kick (rad/s)', label, r.value, c.value, 2e-4);
}

// ----- Folds -----
const F = Sim.folds(ref.folds.p);
check('folds: count', F.length === asArray(ref.folds.thetaRef).length);
F.forEach((f, i) => {
  close('fold reference angle (rad)', `fold ${i} thetaRef`, f.thetaRef, ref.folds.thetaRef[i], 1e-12);
  close('fold reference angle (rad)', `fold ${i} theta`, f.theta, ref.folds.theta[i], 1e-12);
});

console.log('Largest JS - MATLAB difference by quantity:');
Object.keys(worst).forEach((k) => console.log('  ' + k.padEnd(32) + worst[k].toExponential(2)));
console.log(`${passed} checks passed, ${failed} failed.`);
process.exit(failed ? 1 : 0);
