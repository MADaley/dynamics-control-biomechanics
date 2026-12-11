"""Week 7 Activity B: An Ijspeert amplitude-controlled phase (Hopf-type) oscillator
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
A Hopf-type oscillator written directly in phase and amplitude (not Cartesian
x-y), the form Ijspeert uses for locomotor CPGs (Ijspeert et al. 2007, Science;
Ijspeert 2008 review). The phase sets the timing of the rhythm and the amplitude is a
separately controlled state that critically damps to a set value R:

    theta' = 2*pi*nu
    r''    = a*( (a/4)*(R - r) - r' )
    output x = r*(1 + cos(theta))

Because amplitude and frequency are explicit states/inputs (R, nu), they can be
changed online and the output follows smoothly, which is why this form is used
to drive gait. The equations of motion are the functions near the top. Two
matched versions exist (*_complete.py / *_student.py).
-------------------------------------------------------------------------
"""
# %% Setup: imports, figure style, and the functions the steps use
# Run this cell first (Shift+Enter). Rerun it after you edit a function below.
import sys
import pathlib
# locate daley_style.py (the Python folder, one level up). Whole-file runs set
# __file__; VS Code cells may set __vsc_ipynb_file__; otherwise use the folder
# the kernel started in (VS Code starts it in the script's folder by default).
_here = globals().get("__file__") or globals().get("__vsc_ipynb_file__")
_p = pathlib.Path(_here).resolve().parent if _here else pathlib.Path.cwd()
for _ in range(4):
    if (_p / "daley_style.py").exists():
        sys.path.insert(0, str(_p))
        break
    _p = _p.parent
else:
    raise FileNotFoundError(
        "daley_style.py not found. The kernel started in %s. Open this week's script "
        "in VS Code and run the Setup cell, or cd to the script's folder first."
        % pathlib.Path.cwd())

import numpy as np
import matplotlib.pyplot as plt
from scipy.integrate import solve_ivp
from daley_style import apply_style, finish, NAVY, MAGENTA, GREY
apply_style()


# ===================== EQUATIONS OF MOTION =====================
def hopf_single_eom(t, s, a, Rfun, nufun):
    """Amplitude-controlled phase oscillator (Ijspeert 2007), phase-amplitude form.
    theta' = 2*pi*nu ;  r'' = a*((a/4)*(R - r) - r')     state s = [theta; r; rdot]."""
    theta, r, rdot = s
    # >>> FILL IN (return [theta', r', r''] using Rfun(t) and nufun(t))
    raise NotImplementedError("FILL IN: return [theta', r', r''] using Rfun(t) and nufun(t). Replace this line with your code.")


def hopf_pair_eom(t, s, a, R, nu, w, Delta):
    """Two amplitude-controlled phase oscillators, coupled through their phases so
    that at lock  theta2 - theta1 -> Delta:
    theta_i' = 2*pi*nu + r_j*w*sin(theta_j - theta_i -/+ Delta)
    state s = [theta1; r1; rdot1; theta2; r2; rdot2]."""
    th1, r1, rd1, th2, r2, rd2 = s
    # >>> FILL IN (the two coupled phase rates dth1, dth2)
    raise NotImplementedError('FILL IN: the two coupled phase rates dth1, dth2. Replace this line with your code.')
    drd1 = a * ((a / 4) * (R - r1) - rd1)
    drd2 = a * ((a / 4) * (R - r2) - rd2)
    return np.array([dth1, rd1, drd1, dth2, rd2, drd2])


# %% Step 1: a single oscillator -- amplitude converges to R, phase advances at the set frequency
# Do: before the meeting, run the complete version and look at the figures; the fill-ins are optional.
# Look for: r rises to R and stays there, and the phase portrait spirals out to a circle of radius R.
a, R, nu = 8, 1.0, 1.0                     # convergence rate, amplitude, frequency (Hz)
Rfun = lambda t: R
nufun = lambda t: nu
s = solve_ivp(lambda t, y: hopf_single_eom(t, y, a, Rfun, nufun), [0, 6], [0, 0.1, 0],
              t_eval=np.linspace(0, 6, 900), rtol=1e-8, atol=1e-10)
theta, r = s.y[0], s.y[1]
x = r * (1 + np.cos(theta))                # output signal
fig, (a1, a2) = plt.subplots(2, 1, num="Amplitude-phase oscillator: states over time", sharex=True)
a1.plot(s.t, r, "-", color=NAVY, lw=1.5, label="r(t)")
a1.axhline(R, ls=":", color=GREY, lw=1.2, label="setpoint R")   # amplitude setpoint (informative)
a1.set_ylabel("amplitude r")
a1.set_title(r"Amplitude is a controlled state (r $\rightarrow$ R)")
a1.legend(loc="best")
a2.plot(s.t, x, "-", color=MAGENTA, lw=1.5)
a2.set_xlabel("time (s)")
a2.set_ylabel(r"output x = r(1+cos$\theta$)")
fig.tight_layout()

# the same solution as a limit cycle in the plane (r cos theta, r sin theta)
fig, ax = plt.subplots(num="Amplitude-phase oscillator: phase portrait")
ax.plot(r * np.cos(theta), r * np.sin(theta), "-", color=NAVY, lw=1.3)
ax.set_aspect("equal")
ax.set_xlabel(r"r cos$\theta$")
ax.set_ylabel(r"r sin$\theta$")
ax.set_title("Spiralling out to a circular limit cycle of radius R")

# %% Step 2: online modulation -- step the amplitude and frequency mid-run
# Look for: at t = 6 s the amplitude and frequency change and the output follows smoothly, with no jump.
Rmod = lambda t: 0.5 + 0.5 * (t >= 6)      # amplitude 0.5 -> 1.0 at t = 6 s
numod = lambda t: 1.0 + 0.5 * (t >= 6)     # frequency 1.0 -> 1.5 Hz at t = 6 s
s = solve_ivp(lambda t, y: hopf_single_eom(t, y, a, Rmod, numod), [0, 12], [0, 0.5, 0],
              t_eval=np.linspace(0, 12, 1800), rtol=1e-8, atol=1e-10)
theta, r = s.y[0], s.y[1]
x = r * (1 + np.cos(theta))
fig, (b1, b2) = plt.subplots(2, 1, num="Amplitude-phase oscillator: online modulation", sharex=True)
b1.plot(s.t, r, "-", color=NAVY, lw=1.5, label="r(t)")
b1.plot(s.t, Rmod(s.t), ":", color=GREY, lw=1.2, label="setpoint R(t)")
b1.set_ylabel("amplitude r")
b1.set_title("Amplitude and frequency can be changed online")
b1.legend(loc="best")
b2.plot(s.t, x, "-", color=MAGENTA, lw=1.5)
b2.set_xlabel("time (s)")
b2.set_ylabel("output x")
fig.tight_layout()

# %% Step 3: two coupled oscillators lock to a set phase difference (a two-leg CPG)
# Look for: the two outputs settle half a cycle apart (Delta = pi). Try another Delta, such as pi/2.
a, R, nu, w, Delta = 8, 1.0, 1.0, 4.0, np.pi   # coupling weight w, desired phase diff Delta (antiphase)
s = solve_ivp(lambda t, y: hopf_pair_eom(t, y, a, R, nu, w, Delta), [0, 8],
              [0, 0.1, 0, 2, 0.1, 0], t_eval=np.linspace(0, 8, 1600), rtol=1e-8, atol=1e-10)
x1 = s.y[1] * (1 + np.cos(s.y[0]))
x2 = s.y[4] * (1 + np.cos(s.y[3]))
fig, ax = plt.subplots(num="Coupled amplitude-phase oscillators (two-leg CPG)")
ax.plot(s.t, x1, "-", color=NAVY, lw=1.5, label="leg 1")
ax.plot(s.t, x2, "--", color=MAGENTA, lw=1.5, label="leg 2")
ax.set_xlabel("time (s)")
ax.set_ylabel("output")
ax.set_title("Phase coupling drives the two outputs to antiphase")
ax.legend(loc="best")

finish("w07b_hopf_oscillator")
