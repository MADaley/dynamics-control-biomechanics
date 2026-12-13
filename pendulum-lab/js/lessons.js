/*
 * lessons.js
 * Guided lessons for the Pendulum Lab.
 *
 * PEND_LESSONS.build(R) returns the lesson list. Every number in the text is
 * computed at load time with the simulator (js/pendsim.js), so the text
 * quotes the same values the page shows:
 *   R.base     default parameters {m, L, g, k, b, thetaRef} (from MATLAB)
 *   R.sim      the PendSim module
 *   R.f(v, d)  number formatted with d decimals
 *   R.fc(z, d) complex number {re, im} formatted as a + bi
 *   R.kick     kick size (rad/s), from the settings table
 *
 * Each lesson: id, module (course module it supports), title, settings
 * (parameter changes; angles in degrees), start {theta0 (deg), omega0},
 * tab, eqParam, goal, body (paragraphs), steps [{do, look}], question,
 * answer.
 */
var PEND_LESSONS = {
  build: function (R) {
    'use strict';
    var P = R.sim, f = R.f, DEG = Math.PI / 180;
    var with_ = function (changes) {
      var p = {};
      Object.keys(R.base).forEach(function (k) { p[k] = R.base[k]; });
      Object.keys(changes || {}).forEach(function (k) { p[k] = changes[k]; });
      return p;
    };
    var deg = function (rad, d) { return f(rad / DEG, d === undefined ? 1 : d); };
    var p0 = with_({});
    var G = P.gravityTorque(p0), J = P.inertia(p0);

    /* ----- Lesson 1: period against amplitude, mass and length ----- */
    var Tsmall = 2 * Math.PI * Math.sqrt(p0.L / p0.g);
    var T30 = P.period(p0, [30 * DEG, 0]), T90 = P.period(p0, [90 * DEG, 0]), T170 = P.period(p0, [170 * DEG, 0]);
    var Tshort = P.period(with_({ L: 0.25 }), [30 * DEG, 0]);
    var Theavy = P.period(with_({ m: 4 }), [30 * DEG, 0]);

    /* ----- Lesson 2: damping and energy ----- */
    var p2 = with_({ b: 0.5 });
    var run2 = P.simulate(p2, [60 * DEG, 0], 10, { dt: 0.01 });
    var n2 = run2.t.length - 1;
    var E0 = P.energy(p2, 60 * DEG, 0).total;
    var E10 = P.energy(p2, run2.theta[n2], run2.omega[n2]).total;
    var zeta2 = P.linearize(p2, 0).zeta;

    /* ----- Lesson 3: phase portrait ----- */
    var wSep = 2 * Math.sqrt(p0.g / p0.L);
    var kicksOver = Math.floor(wSep / R.kick) + 1;
    // Time to fall from a small tilt to 90 deg from upright, without damping.
    var fallTime = function (tiltDeg) {
      var x = [Math.PI - tiltDeg * DEG, 0, 0], t = 0;
      while (t < 60 && Math.abs(x[0] - Math.PI) < Math.PI / 2) { x = P.advance(p0, x, 0.01).x; t += 0.01; }
      return t;
    };
    var tFall1 = fallTime(1), tFall001 = fallTime(0.01);
    var tGrow = 1 / Math.sqrt(p0.g / p0.L);

    /* ----- Lesson 4: spring that holds the pendulum up ----- */
    var p4 = with_({ thetaRef: Math.PI, k: 20, b: 1 });
    var L4 = P.linearize(p4, Math.PI);
    var p4w = with_({ thetaRef: Math.PI, k: 5, b: 1 });
    var side = P.equilibria(p4w, 0, 2 * Math.PI).list.filter(function (v) { return Math.abs(v - Math.PI) > 1e-6; });
    var L4w = P.linearize(p4w, Math.PI);
    var lam = function (L, i) { return R.fc(L.lambda[i], 2); };

    /* ----- Lesson 5: damping as derivative feedback ----- */
    var p5 = with_({ thetaRef: Math.PI, k: 20, b: 1 });
    var L5 = P.linearize(p5, Math.PI);
    var bc = L5.criticalDamping;

    /* ----- Lesson 6: kick tolerance ----- */
    var kick = function (k, b) { return P.maxKick(with_({ thetaRef: Math.PI, k: k, b: b })).value; };
    var K6 = kick(20, 2), K6free = kick(20, 0), K6stiff = kick(40, 2), K6damp = kick(20, 6);

    /* ----- Lesson 7: folds and hysteresis ----- */
    var p7 = with_({ k: 5, b: 1 });
    var F7 = P.folds(p7);
    var up = F7.length === 2 ? F7[1] : null, down = F7.length === 2 ? F7[0] : null;
    var landing = function (fold) {
      // The stable equilibrium left just past a fold, farthest from the fold angle.
      var q = with_({ k: 5, b: 1, thetaRef: fold.thetaRef + (fold === up ? 1e-3 : -1e-3) });
      var st = P.equilibria(q, fold.theta - 2 * Math.PI, fold.theta + 2 * Math.PI).list
        .filter(function (v) { return P.linearize(q, v).kappa > 0; });
      st.sort(function (a, b) { return Math.abs(b - fold.theta) - Math.abs(a - fold.theta); });
      return st.length ? st[0] : NaN;
    };

    return [
      {
        id: 'meet',
        module: 'Week 0 and Module 2',
        title: '1. Meet the pendulum',
        settings: {},
        start: { theta0: 30, omega0: 0 },
        tab: 'time',
        goal: 'Describe the state of a pendulum with two numbers, and find what sets its period.',
        body: [
          'The state of the pendulum is two numbers: the angle theta, measured from the hanging position and positive counterclockwise, and the angular velocity omega. The animation shows the angle. The phase portrait plots each state as a point (theta, omega), and while the pendulum swings the point travels around a closed curve.',
          'For small swings the period is close to 2 pi sqrt(L / g) = ' + f(Tsmall, 3) + ' s for L = 1 m. Larger swings take longer: the simulated period is ' + f(T30, 3) + ' s from 30 deg, ' + f(T90, 3) + ' s from 90 deg and ' + f(T170, 3) + ' s from 170 deg. With L = 0.25 m the period from 30 deg is ' + f(Tshort, 3) + ' s, and with m = 4 kg it stays ' + f(Theavy, 3) + ' s.'
        ],
        steps: [
          { do: 'Press Play and watch the angle and the angular velocity for a few swings.', look: 'When the angle is at its largest, what is the angular velocity?' },
          { do: 'Read the time between two peaks of the angle. Then set the start angle to 90 deg and to 170 deg, pressing Restart each time.', look: 'Does the period stay the same as the swing grows?' },
          { do: 'Set the mass to 4 kg, then the length to 0.25 m, and restart after each change.', look: 'Which of the two changes the period, and by what factor?' }
        ],
        question: 'Why does the period not depend on the mass?',
        answer: 'The gravitational torque m g L sin(theta) and the moment of inertia m L^2 both scale with the mass, so the mass cancels in the angular acceleration -(g / L) sin(theta). The length does not cancel, so the period scales with sqrt(L / g).'
      },
      {
        id: 'damping',
        module: 'Module 2',
        title: '2. Damping and where the energy goes',
        settings: { b: 0.5 },
        start: { theta0: 60, omega0: 0 },
        tab: 'energy',
        goal: 'Follow the energy of a damped pendulum and find when the damper removes it.',
        body: [
          'The damper at the pivot exerts the torque -b omega, opposite to the motion. It removes energy at the rate b omega^2, which is largest when the pendulum swings fastest, at the bottom, and zero at the turning points.',
          'With b = 0.5 N m s/rad the pendulum starts with ' + f(E0, 3) + ' J at 60 deg, and ' + f(E10, 3) + ' J (' + f(100 * E10 / E0, 0) + ' percent) remain after 10 s. The damping ratio of small swings about the hanging position is zeta = ' + f(zeta2, 3) + '; the swings decay over many periods because zeta is much smaller than 1.',
          'The Energy tab plots the kinetic, gravitational and spring energy and their total, and below them the energy removed by the damper and the energy added by kicks. The total, plus the energy removed, minus the energy added, stays equal to the starting energy (the energy balance below the plot).'
        ],
        steps: [
          { do: 'Press Play and open the Energy tab.', look: 'Does the total energy fall at a steady rate or in steps?' },
          { do: 'Set b to 0, then to 2 N m s/rad, pressing Restart each time.', look: 'How many swings does it take for the amplitude to halve in each case?' },
          { do: 'Give a few kicks with Q or P while the pendulum swings.', look: 'In which part of the swing does a kick add the most energy?' }
        ],
        question: 'Why does the total energy fall in steps rather than at a steady rate?',
        answer: 'The damper removes energy at the rate b omega^2. The angular velocity is largest as the pendulum passes the bottom and zero at the turning points, so the energy falls fastest near the bottom and hardly at all near the turning points.'
      },
      {
        id: 'portrait',
        module: 'Module 3',
        title: '3. The phase portrait: hanging and upright',
        settings: {},
        start: { theta0: 90, omega0: 0 },
        tab: 'time',
        goal: 'Read equilibria, closed orbits and the boundary between swinging and rotating from the phase portrait.',
        body: [
          'Each point of the phase portrait is a state (theta, omega), and the arrows show the direction in which the state moves. The next state depends only on the current one, so a trajectory never crosses itself or another trajectory.',
          'The pendulum has two kinds of equilibrium: hanging, at 0 deg (filled circle), and upright, at 180 deg (open circle). Near the hanging position the trajectories are closed curves around the equilibrium, a center. Near the upright position they approach along one direction and leave along another, a saddle.',
          'The dotted curve is the energy level of the upright position, 2 m g L = ' + f(2 * G, 2) + ' J. Inside it the pendulum swings back and forth; outside it the pendulum rotates over the top. From rest at the bottom it needs an angular velocity above 2 sqrt(g / L) = ' + f(wSep, 2) + ' rad/s to go over the top: ' + kicksOver + ' kicks of ' + f(R.kick, 1) + ' rad/s in quick succession.',
          'Started exactly upright, the simulated pendulum stays there, because nothing tilts it. Started 1 deg from upright it falls to horizontal in ' + f(tFall1, 2) + ' s, and started 0.01 deg from upright in ' + f(tFall001, 2) + ' s: a tilt 100 times smaller adds only ' + f(tFall001 - tFall1, 2) + ' s, because near upright a tilt grows by a factor e every 1 / sqrt(g / L) = ' + f(tGrow, 2) + ' s.'
        ],
        steps: [
          { do: 'Press Play from 90 deg.', look: 'What shape does the trajectory trace in the phase portrait?' },
          { do: 'Press Hanging (N), then Play, then press P once on each swing until the pendulum goes over the top.', look: 'Where does the trajectory cross the dotted curve?' },
          { do: 'Set the start angle to 179 deg and press Play; then try 179.9 deg.', look: 'How much longer does the smaller tilt stay near upright, and along which direction does the state leave the saddle?' }
        ],
        question: 'One trajectory starts just inside the dotted curve and another just outside it. How do the two motions differ?',
        answer: 'The pendulum inside the curve does not have the energy to pass the upright position, so it swings back and forth with a long period. The one outside passes the upright position and keeps rotating in one direction. The dotted curve separates the two kinds of motion.'
      },
      {
        id: 'spring',
        module: 'Modules 4 and 6',
        title: '4. A spring that holds the pendulum up',
        settings: { thetaRef: 180, k: 20, b: 1 },
        start: { theta0: 170, omega0: 0 },
        tab: 'equilibria',
        eqParam: 'k',
        goal: 'Find the spring stiffness that holds the pendulum upright, and what happens below it.',
        body: [
          'With the reference angle at 180 deg, the spring pushes the pendulum toward the upright position with the torque -k (theta - 180 deg). For a tilt phi from upright, gravity pushes the pendulum further over with the torque m g L sin(phi), about m g L phi for small tilts. The net stiffness about the upright posture is kappa = k - m g L.',
          'The upright posture is stable when the spring outweighs gravity, k > m g L = ' + f(G, 2) + ' N m/rad for m = 1 kg and L = 1 m. At k = 20 N m/rad the eigenvalues are ' + lam(L4, 0) + ' and ' + lam(L4, 1) + ' 1/s (' + L4.cls + ').',
          'Below m g L the upright posture becomes a saddle, and two equilibria appear on either side of it, where the spring torque balances gravity: at k = 5 N m/rad they lie at ' + side.map(function (v) { return deg(v); }).join(' and ') + ' deg, and the upright eigenvalues are ' + lam(L4w, 0) + ' and ' + lam(L4w, 1) + ' 1/s. The Equilibria tab plots the equilibrium angles against k: one curve splits into three at k = m g L, a pitchfork bifurcation (Module 4).',
          'In the terms of Module 6, the spring is proportional feedback of the angle with gain k, and the reference angle is the target.'
        ],
        steps: [
          { do: 'Press Play, then give kicks with Q and P.', look: 'Does the pendulum return to upright after each kick?' },
          { do: 'While it plays, lower k slowly with the slider through ' + f(G, 2) + ' N m/rad.', look: 'At what k does the pendulum leave the upright posture, and where does it settle?' },
          { do: 'Open the Eigenvalues tab and move k above and below ' + f(G, 2) + ' N m/rad.', look: 'Which eigenvalue crosses the stability boundary, and at what point?' }
        ],
        question: 'Why must the spring stiffness exceed m g L to hold the pendulum upright?',
        answer: 'For a small tilt phi, gravity adds the torque m g L phi that tips the pendulum further, and the spring opposes it with k phi. The net restoring stiffness is k - m g L, which must be positive. A heavier or longer pendulum has a larger gravitational torque for the same tilt, so it needs a stiffer spring.'
      },
      {
        id: 'derivative',
        module: 'Module 6 (and Module 2)',
        title: '5. Damping as derivative feedback',
        settings: { thetaRef: 180, k: 20, b: 1 },
        start: { theta0: 160, omega0: 0 },
        tab: 'eigen',
        goal: 'Relate the damping to the eigenvalues and to overshoot.',
        body: [
          'The damper torque -b omega is proportional to the angular velocity, so in Module 6 terms it is derivative feedback. About the upright posture with k = 20 N m/rad, small motions follow J x\'\' + b x\' + (k - m g L) x = 0.',
          'The Eigenvalues tab plots the two eigenvalues in the complex plane, with the path they follow as b runs from 0 to 10 N m s/rad. At b = 0 they lie on the imaginary axis at +/- ' + f(L5.omegaN, 2) + 'i. As b grows they move left on a circle of radius omega_n = ' + f(L5.omegaN, 2) + ' rad/s and meet on the real axis at the critical damping 2 sqrt(J (k - m g L)) = ' + f(bc, 2) + ' N m s/rad. Beyond it they split along the real axis, one toward large negative values and one toward zero.',
          'Below critical damping the pendulum overshoots the upright posture and oscillates about it (a stable focus); above it the pendulum returns without overshoot (a stable node). At b = 1 N m s/rad the damping ratio is zeta = ' + f(L5.zeta, 3) + '.'
        ],
        steps: [
          { do: 'Press Play with b = 1 N m s/rad.', look: 'How many times does the angle pass 180 deg before it settles?' },
          { do: 'Set b to ' + f(bc, 2) + ' N m s/rad, then to ' + f(2 * bc, 2) + ', pressing Restart after each change.', look: 'Which setting returns to upright fastest?' },
          { do: 'Watch the eigenvalues as you move the b slider.', look: 'At what value of b do the two eigenvalues meet, and where?' }
        ],
        question: 'Why does a damping larger than the critical value slow the return to upright?',
        answer: 'Above critical damping both eigenvalues are real and negative, and the return is set by the one closer to zero. Their product stays (k - m g L) / J, so as b grows the slow eigenvalue moves toward zero and the slow part of the return takes longer. The damper resists the motion back toward upright as well as the motion away from it.'
      },
      {
        id: 'kicks',
        module: 'Module 10',
        title: '6. Kicks and the limits of a posture',
        settings: { thetaRef: 180, k: 20, b: 2 },
        start: { theta0: 180, omega0: 0 },
        tab: 'kick',
        goal: 'Measure the largest kick an upright posture survives, and how stiffness and damping change it.',
        body: [
          'A posture fails when a disturbance carries the body too far. Here a kick changes the angular velocity at once, and the posture fails if the pendulum then tilts more than 90 deg from the reference, below the horizontal line through the pivot.',
          'The Kick tolerance tab finds the largest kick the posture survives by bisection: ' + f(K6, 2) + ' rad/s at k = 20 N m/rad and b = 2 N m s/rad. Without damping it is ' + f(K6free, 2) + ' rad/s, the kick whose kinetic energy equals the rise in potential energy from upright to 90 deg. A stiffer spring (k = 40 N m/rad) raises it to ' + f(K6stiff, 2) + ' rad/s, and more damping (b = 6 N m s/rad) to ' + f(K6damp, 2) + ' rad/s.',
          'The map shows the tolerance over a grid of k and b. In Module 10 the same pendulum carries a feedback torque from a proportional-derivative (PD) law, and its two gains act as k and b do here.'
        ],
        steps: [
          { do: 'Press Play and give one kick at a time with P, letting the pendulum settle between kicks.', look: 'Does the largest tilt grow in proportion to the kick?' },
          { do: 'Set the kick size just below and then just above the tolerance in the Kick tolerance tab, and kick once from rest each time.', look: 'What happens just above the tolerance?' },
          { do: 'Press Compute map.', look: 'Near the current setting, which raises the tolerance more: more stiffness or more damping?' }
        ],
        question: 'Why does damping raise the kick tolerance even though it does not change the equilibrium?',
        answer: 'The damper removes energy while the pendulum moves away from upright, so less of the kinetic energy of the kick remains to carry it against the net restoring torque. The equilibrium and its stiffness are unchanged, but the excursion after a kick is smaller.'
      },
      {
        id: 'hysteresis',
        module: 'Module 4',
        title: '7. Sweeping the reference: jumps and hysteresis',
        settings: { thetaRef: 0, k: 5, b: 1 },
        start: { theta0: 0, omega0: 0 },
        tab: 'equilibria',
        eqParam: 'thetaRef',
        goal: 'See a fold bifurcation as a jump, and hysteresis as a jump that depends on the direction of change.',
        body: [
          'With a weak spring, k = 5 N m/rad, below m g L = ' + f(G, 2) + ' N m/rad, the spring cannot hold the pendulum upright. Turn the reference angle slowly, and the pendulum follows it only part of the way.',
          'The Equilibria tab plots the equilibrium angle against the reference angle. For k < m g L the curve folds back on itself, so some reference angles have two stable equilibria with an unstable one between them. At a fold a stable and an unstable equilibrium meet and disappear (a fold, or saddle-node, bifurcation), and the pendulum jumps to the remaining stable equilibrium.',
          up && down ? 'Raising the reference from 0 deg, the pendulum jumps at ' + deg(up.thetaRef) + ' deg, from ' + deg(up.theta) + ' deg to about ' + deg(landing(up), 0) + ' deg. Lowering the reference again, it jumps back at ' + deg(down.thetaRef) + ' deg. Between ' + deg(down.thetaRef) + ' and ' + deg(up.thetaRef) + ' deg the angle depends on the direction of the sweep: hysteresis.' : ''
        ],
        steps: [
          { do: 'Press Sweep the reference up and down in the Equilibria tab, and watch the animation and the open circle on the curve.', look: 'At what reference angle does the pendulum jump?' },
          { do: 'Let the sweep continue down to 0 deg.', look: 'Does the pendulum jump back at the same reference angle?' },
          { do: 'Raise k above ' + f(G, 2) + ' N m/rad and sweep again.', look: 'What happens to the folds and the jumps?' }
        ],
        question: 'Why does the pendulum jump back at a different reference angle than the one at which it jumped forward?',
        answer: 'Between the two fold angles there are two stable equilibria. The pendulum stays on the branch it is on until that branch ends at a fold. Sweeping up, its branch ends at ' + (up ? deg(up.thetaRef) : 'one fold') + ' deg; sweeping down, the other branch ends at ' + (down ? deg(down.thetaRef) : 'the other fold') + ' deg.'
      }
    ];
  }
};
