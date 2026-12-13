# Pendulum Lab

An interactive web lab and a MATLAB toolkit for a single pendulum with a torsional spring and a damper at the pivot. The lab is a folder of the course site Dynamics and Control for Biomechanics (https://madaley.github.io/dynamics-control-biomechanics/). Students use it to explore equilibrium, stability, energy, damping, bifurcations and the limits of a posture, and to read the spring and damper as proportional and derivative feedback.

<!-- Authorship line: draft, pending Hansol X. Ryu's approval (see Open items). -->
Original simulation: pendulumQWOP.m by Hansol X. Ryu, shared by Lena Ting. Adapted for the course Dynamics and Control for Biomechanics as an interactive lab and MATLAB toolkit.

- Interactive lab: `index.html` in this folder (runs in any browser; nothing to install). Served with the course site at `pendulum-lab/` once published; see Open items.
- MATLAB toolkit: `matlab/` (no toolboxes required; tested with MATLAB R2025b).

## Quick start

Web lab, from this folder:

```
python3 -m http.server 8000
```

then open http://localhost:8000 in a browser. The page also opens directly from the file system.

MATLAB, from the `matlab` folder:

```matlab
run('setupPendulumLab.m')                  % once per session; finds its own folder
pendulumPlayground                         % the interactive figure (keys Q and P kick)
run('examples/ex04_springHoldsUpright.m')  % one example, one idea
results = runAllTests();                   % from the tests folder; about 20 s
```

Every example begins with a USER SETTINGS block, followed by numbered sections. Paths are built from each file's own location, so the toolkit runs from any folder.

## Model

The angle $\theta$ is measured from the hanging position, counterclockwise positive. A point mass $m$ sits at distance $L$ from the pivot, and a torsional spring (stiffness $k$, reference angle $\theta_{ref}$) and a rotational damper (damping $b$) act at the pivot:

$$
J\ddot\theta = -mgL\sin\theta - k(\theta - \theta_{ref}) - b\dot\theta, \qquad J = mL^2 .
$$

The defaults are $m = 1$ kg, $L = 1$ m, $g = 9.81$ m/s$^2$, $k = 0$, $b = 0$ and $\theta_{ref} = 0$. A kick changes the angular velocity by a set amount (0.5 rad/s by default) and leaves the angle unchanged.

Equilibria satisfy $mgL\sin\theta^* + k(\theta^* - \theta_{ref}) = 0$. About an equilibrium the net stiffness is $\kappa = mgL\cos\theta^* + k$, and the eigenvalues of the linearized model are

$$
\lambda = \frac{-b \pm \sqrt{b^2 - 4J\kappa}}{2J} .
$$

The equilibrium is a saddle when $\kappa < 0$. With $\theta_{ref} = 180$ deg the upright posture is stable when $k > mgL$, and the critical damping is $b_c = 2\sqrt{J\kappa}$.

## Folder map

| Folder or file | Contents |
|---|---|
| `index.html`, `css/`, `js/` | The web lab: page, simulator (`js/pendsim.js`), lesson text (`js/lessons.js`), plots (`js/plot.js`), and the defaults and settings table exported from MATLAB (`js/defaults.js`) |
| `js/app/` | The page code, sharing one namespace: `core.js` (state and history), `controls.js` (sidebar, readouts and actions), `animation.js` (animation loop and phase portrait), `tabs.js` (the five analysis tabs), `lessons-ui.js` (lesson panel) and `input.js` (keyboard, pointer, theme and start-up) |
| `data/reference.json`, `tests/test_pendsim.mjs` | Reference results exported from MATLAB (read by the test only) and the test that compares the web simulator with MATLAB |
| `matlab/setupPendulumLab.m` | Adds the toolkit folders to the MATLAB path |
| `matlab/+pend/` | Toolkit: `defaults`, `rhs`, `energy`, `simulate` (ode45, kicks, energy removed by the damper), `equilibria`, `linearize`, `period`, `periodExact` (elliptic integral), `maxKick`, `branches`, `folds`; `private/getOpt` reads options |
| `matlab/apps/` | `pendulumPlayground.m`: the original interactive figure, refactored onto the toolkit |
| `matlab/plotting/` | `daleyStyle.m` (lab teaching style), `plotPhasePortrait.m`, `plotEnergy.m`, `plotBranches.m`, `animatePendulum.m` |
| `matlab/examples/` | `ex01` to `ex07`: one script per web lesson |
| `matlab/tests/` | `runAllTests.m` and the MATLAB test suite |
| `matlab/tools/` | `exportWebReference.m`: exports the reference results for the web simulator tests (`data/reference.json`) and the defaults and settings table of the page (`js/defaults.js`) |

## Lessons

Each web lesson sets the parameters, gives a goal, an explanation, steps to try, a discussion question and a model answer. The numbers in the lesson text are computed by the simulator when the page loads.

| Lesson | Topic | Course modules | MATLAB example |
|---|---|---|---|
| 1 | Meet the pendulum: period against amplitude, length and mass | 0, 2 | `ex01_periodAndAmplitude.m` |
| 2 | Damping and where the energy goes: the energy balance | 2 | `ex02_dampingAndEnergy.m` |
| 3 | The phase portrait: center, saddle, separatrix, swinging and rotating | 3 | `ex03_phasePortrait.m` |
| 4 | A spring that holds the pendulum up: $k > mgL$, the pitchfork | 4, 6 | `ex04_springHoldsUpright.m` |
| 5 | Damping as derivative feedback: eigenvalues, critical damping | 6, 2 | `ex05_dampingEigenvalues.m` |
| 6 | Kicks and the limits of a posture: the largest kick against $k$ and $b$ | 10 | `ex06_kickTolerance.m` |
| 7 | Sweeping the reference: fold bifurcations and hysteresis | 4 | `ex07_referenceSweep.m` |

The web page also has five plot tabs: angle and velocity, energy, eigenvalues (with the path of the eigenvalues as $b$ runs from 0 to 10 N m s/rad), equilibria (against $k$ or $\theta_{ref}$, with a sweep of the reference) and kick tolerance (with a map over $k$ and $b$).

## Validation

- MATLAB tests (`matlab/tests/runAllTests.m`, 13 tests): energy conservation without damping; the energy balance with damping and kicks; equilibria at multiples of $\pi$ without a spring; torque balance and symmetry with a spring; eigenvalues against a finite-difference Jacobian; stability of the upright posture only above $k = mgL$; critical damping as the boundary between focus and node; the simulated period against the elliptic integral; the largest kick against the energy bound without damping; folds where $\kappa = 0$; the playground without a display; every example; and a scan for hardcoded paths.
- Web simulator (`node tests/test_pendsim.mjs`, from this folder): trajectories with kicks, energy removed and kick work, equilibria, eigenvalues, periods, the largest kick and the folds, checked against reference results exported from MATLAB by `matlab/tools/exportWebReference.m`.

## Numerical notes

- The web simulator integrates with an adaptive Dormand-Prince 5(4) method (the method of ode45) at relative tolerance 1e-10 and absolute tolerance 1e-12. The energy removed by the damper is integrated as a third state, $\dot W = b\dot\theta^2$.
- A kick applied at time $t$ is reported in the sample at $t$, so the sample shows the state after the kick.
- The period is the time between the first two maxima of the angle. A run that starts at rest with negative angular acceleration counts its start as the first maximum.
- The largest kick is found by bisection (tolerance 1e-4 rad/s) on a kick from rest at the stable equilibrium nearest the reference; a kick fails when the angle moves more than 90 deg from the reference.

## Changes from pendulumQWOP.m

- The on-figure label of the original reads $ml^2\ddot\theta = mgl\sin\theta - k(\theta - \theta_{ref}) - c\dot\theta$; the gravity term needs a minus sign. The equation of motion in the code has the correct sign.
- The original samples the solution every 0.01 s and draws one sample per 0.02 s timer tick, so it plays at 0.5x real time. The playground and the web lab measure elapsed time and play at 1x by default, with 0.5x and 0.25x available.
- The original divides the spring and damper torques by $l^2$ only, which equals the model here with $m = 1$ kg. Here $J = mL^2$ throughout, and the mass can be changed.
- The damping is named $b$ and the length $L$, as in the course.

## Decided

- Hosting (PI, 2026-12-13): a folder of the course site, `pendulum-lab/`, deployed with the site.

## Open items (before publication)

- Hansol X. Ryu's permission to adapt and publish pendulumQWOP.m, and the license terms for the derived code.
- The authorship line (draft above and in the About section of `index.html`), for Ryu's approval.
- Copyright holders in `LICENSE` (marked TODO), including whether Ryu is listed.
- Name of the lab ("Pendulum Lab" is a working name).
- Which course pages link to the lab. Proposed: Modules 0, 2, 3, 4, 6 and 10, following the lesson table.
- MATLAB live scripts for the lessons are not written; the examples cover the same content.
- The lab has no central pattern generator or sensor noise; lesson 6 prepares students for the Module 10 capstone.

## License

MIT; see `LICENSE`.
