"""Week 7 Activity A: Coupled phase oscillators and a Matsuoka CPG
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
Two matched versions exist (*_complete.py answer key, *_student.py fill-in);
identical once you complete the blanks. The equations of motion are in the
functions coupled_phase_eom, matsuoka_eom and matsuoka_pair_eom near the top.
Three steps, each with one blank: phase locking, a single Matsuoka oscillator
(plus a parameter table), and a coupled pair (a two-leg rhythm). Figures use
daley_style.py. (See w07b for an Ijspeert amplitude-phase oscillator.)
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
from daley_style import apply_style, finish, NAVY, MAGENTA, TEAL
apply_style()


# ===================== EQUATIONS OF MOTION =====================
def coupled_phase_eom(t, th, w1, w2, K):
    """Two coupled phase oscillators:
    theta_i' = omega_i + K*sin(theta_j - theta_i),  state th = [theta1; theta2]."""
    # >>> FILL IN (return np.array([theta1', theta2']) from theta_i' = omega_i + K*sin(theta_j - theta_i))
    raise NotImplementedError("FILL IN: return np.array([theta1', theta2']) from theta_i' = omega_i + K*sin(theta_j - theta_i). Replace this line with your code.")


def matsuoka_eom(t, s, tau1, tau2, a, b, c):
    """Two-neuron Matsuoka half-center oscillator (mutual inhibition + fatigue).
    tau1*u_i' = c - u_i - a*y_j - b*f_i,  tau2*f_i' = y_i - f_i,  y_i = max(0,u_i)
    state s = [u1; f1; u2; f2]."""
    u1, f1, u2, f2 = s
    y1, y2 = max(0.0, u1), max(0.0, u2)
    # >>> FILL IN (return np.array([u1', f1', u2', f2']) from the two equations above (u rates divide by tau1, f rates by tau2))
    raise NotImplementedError("FILL IN: return np.array([u1', f1', u2', f2']) from the two equations above (u rates divide by tau1, f rates by tau2). Replace this line with your code.")


def matsuoka_pair_eom(t, s, tau1, tau2, a, b, c, wc):
    """Two Matsuoka units, legs A and B, state s = [u1A f1A u2A f2A u1B f1B u2B f2B].
    Each unit follows matsuoka_eom; in addition each neuron is inhibited by the
    matching neuron of the other leg:  tau1*u_iA' gains -wc*y_iB, and the reverse."""
    yA = np.maximum(0.0, s[[0, 2]])
    yB = np.maximum(0.0, s[[4, 6]])
    dsA = matsuoka_eom(t, s[:4], tau1, tau2, a, b, c)
    dsB = matsuoka_eom(t, s[4:], tau1, tau2, a, b, c)
    # >>> FILL IN (from entries 0 and 2 of dsA subtract wc*yB/tau1, and from those of dsB subtract wc*yA/tau1)
    raise NotImplementedError('FILL IN: from entries 0 and 2 of dsA subtract wc*yB/tau1, and from those of dsB subtract wc*yA/tau1. Replace this line with your code.')
    return np.concatenate([dsA, dsB])


# ---- helpers: period, amplitude and phase difference of a rhythm ----
def rhythm_stats(t, m):
    amp = m.max() - m.min()
    up = np.where((m[:-1] < 0) & (m[1:] >= 0))[0]          # upward zero crossings
    if amp < 1e-3 or len(up) < 2:
        return np.nan, amp
    return np.mean(np.diff(t[up])), amp


def phase_diff_deg(t, mA, mB):
    """Phase difference between two rhythms, 0 (in phase) to 180 (antiphase) degrees."""
    upA = t[np.where((mA[:-1] < 0) & (mA[1:] >= 0))[0]]
    upB = t[np.where((mB[:-1] < 0) & (mB[1:] >= 0))[0]]
    per = np.mean(np.diff(upA))
    lag = np.mod(upB[-1] - upA[upA <= upB[-1]][-1], per) / per * 360
    return min(lag, 360 - lag)


# %% Step 1: two coupled phase oscillators lock in phase
# Do: fill in coupled_phase_eom (in the Setup cell), then run.
# Look for: does the phase difference keep drifting or settle? Compare each K with the printed threshold.
# The phase difference dphi = theta2 - theta1 satisfies dphi' = (w2 - w1) - 2K sin(dphi),
# so the pair locks once 2K >= |w2 - w1|, at sin(dphi*) = (w2 - w1)/(2K).
w1, w2 = 1.0, 1.2
Kvals = [0, 0.05, 0.2]
fig, axes = plt.subplots(1, 3, num="Phase locking", figsize=(11, 3.6))
for K, ax in zip(Kvals, axes):
    s = solve_ivp(lambda t, th: coupled_phase_eom(t, th, w1, w2, K), [0, 100], [0, 1],
                  t_eval=np.linspace(0, 100, 3000), rtol=1e-7, atol=1e-9)
    ax.plot(s.t, np.sin(s.y[1] - s.y[0]), "-", color=NAVY, lw=1.3)
    ax.set_xlabel("time")
    ax.set_ylabel(r"sin($\Delta\phi$)")
    ax.set_ylim(-1.1, 1.1)
    ax.set_title("K = %.2f" % K)
fig.suptitle("Weak coupling drifts; strong enough coupling locks the phase difference")
fig.tight_layout()
print("Locking threshold K* = |w2 - w1|/2 = %.2f. Predicted locked difference at K = 0.2: %.3f rad"
      % (abs(w2 - w1) / 2, np.arcsin((w2 - w1) / (2 * 0.2))))

# %% Step 2: a single two-neuron Matsuoka oscillator (states over time)
# Do: fill in matsuoka_eom (in the Setup cell), then run; the parameter table at the end of the step runs on its own.
# Look for: the two neurons alternate (a half-center rhythm); then read the table.
tau1, tau2, a, bb, c = 1, 2, 2.5, 2.5, 1   # rise, adaptation, inhibition, fatigue, tonic drive
s = solve_ivp(lambda t, y: matsuoka_eom(t, y, tau1, tau2, a, bb, c), [0, 40],
              [0.1, 0, -0.1, 0], t_eval=np.linspace(0, 40, 3000), rtol=1e-7, atol=1e-9)
y1 = np.maximum(0, s.y[0])
y2 = np.maximum(0, s.y[2])
fig, (a1, a2) = plt.subplots(2, 1, num="Matsuoka oscillator", sharex=True)
a1.plot(s.t, y1, "-", color=NAVY, lw=1.4, label="$y_1$")
a1.plot(s.t, y2, "--", color=MAGENTA, lw=1.4, label="$y_2$")
a1.set_ylabel("neuron output")
a1.set_title("Two-neuron Matsuoka half-center oscillator")
a1.legend(loc="best")
a2.plot(s.t, y1 - y2, "-", color=TEAL, lw=1.5)
a2.set_xlabel("time")
a2.set_ylabel("motor output  $y_1 - y_2$")
fig.tight_layout()

# What sets the rhythm? Each row changes one parameter from the baseline above.
# Read the table: which parameter sets the period, which the amplitude, and when
# does the rhythm stop?
cases = [("baseline",              (tau1, tau2, a, bb, c)),
         ("tonic drive c = 2",     (tau1, tau2, a, bb, 2)),
         ("time constants halved", (tau1 / 2, tau2 / 2, a, bb, c)),
         ("inhibition a = 1.5",    (tau1, tau2, 1.5, bb, c)),
         ("inhibition a = 3.5",    (tau1, tau2, 3.5, bb, c))]
print("\nMatsuoka parameter table (after the start-up transient)")
for name, p in cases:
    sp = solve_ivp(lambda t, y: matsuoka_eom(t, y, *p), [0, 80], [0.1, 0, -0.1, 0],
                   t_eval=np.linspace(0, 80, 16001), rtol=1e-7, atol=1e-9)
    m = np.maximum(0, sp.y[0]) - np.maximum(0, sp.y[2])
    keep = sp.t > 40
    per, amp = rhythm_stats(sp.t[keep], m[keep])
    if np.isnan(per):
        print("  %-22s  no oscillation (one neuron stays on)" % name)
    else:
        print("  %-22s  period %5.2f   peak-to-peak output %4.2f" % (name, per, amp))

# %% Step 3: couple two Matsuoka units into a two-leg rhythm
# Do: fill in the two cross-inhibition lines in matsuoka_pair_eom (in the Setup cell), then run.
# Look for: the phase difference at each coupling weight, and why the strongest weight stops the rhythm.
# Each neuron of leg A is also inhibited by the matching neuron of leg B (weight wc),
# and the reverse (equations in matsuoka_pair_eom). Leg B starts almost in phase with A.
s0 = [0.1, 0, -0.1, 0, 0.12, 0.01, -0.1, 0]


def run_pair(wc):
    """Simulate the coupled pair for 120 time units; return the last 30 (after the
    transient) and the motor output y1 - y2 of each leg."""
    sp = solve_ivp(lambda t, y: matsuoka_pair_eom(t, y, tau1, tau2, a, bb, c, wc), [0, 120], s0,
                   t_eval=np.linspace(0, 120, 24001), rtol=1e-7, atol=1e-9)
    keep = sp.t >= 90
    mA = np.maximum(0, sp.y[0]) - np.maximum(0, sp.y[2])
    mB = np.maximum(0, sp.y[4]) - np.maximum(0, sp.y[6])
    return sp.t[keep], mA[keep], mB[keep]


fig, axes = plt.subplots(2, 1, num="Coupled Matsuoka pair", sharex=True, figsize=(8, 5))
for wc, ax in zip([0, 0.5], axes):
    tp, mA, mB = run_pair(wc)
    ax.plot(tp, mA, "-", color=NAVY, lw=1.4, label="leg A")
    ax.plot(tp, mB, "--", color=MAGENTA, lw=1.4, label="leg B")
    ax.set_ylabel("motor output")
    ax.set_title("$w_c$ = %.2f: legs differ in phase by %.0f degrees" % (wc, phase_diff_deg(tp, mA, mB)))
    ax.legend(loc="upper left", bbox_to_anchor=(1.01, 1))
axes[-1].set_xlabel("time")
fig.tight_layout()
print("\nCoupled pair, phase difference between the legs")
for wc in [0, 0.25, 0.5, 1.0]:
    tp, mA, mB = run_pair(wc)
    if np.isnan(rhythm_stats(tp, mA)[0]):
        print("  wc = %.2f: no oscillation" % wc)
    else:
        print("  wc = %.2f: %5.1f degrees" % (wc, phase_diff_deg(tp, mA, mB)))

finish("w07a_cpg_matsuoka")
