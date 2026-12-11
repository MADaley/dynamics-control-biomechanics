"""Week 8 Activity: A center-of-mass feedback model of a postural response
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
Following Welch & Ting (2008): the muscle activity in a postural response is
reproduced by a delayed, weighted sum of center-of-mass (CoM) acceleration,
velocity, and position. That governing feedback law is the function com_feedback
near the top. Step 3 recovers synergies with the SVD from Week 1. Figures use
daley_style.py. Two matched versions exist (*_complete.py / *_student.py).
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
from scipy.integrate import cumulative_trapezoid
from daley_style import apply_style, finish, NAVY, MAGENTA, TEAL, ORANGE
apply_style()


# ============ GOVERNING EQUATION (feedback law) ============
def com_feedback(accD, velD, posD, ka, kv, kp):
    """CoM feedback law (Welch & Ting 2008): muscle activity is a half-wave-rectified
    weighted sum of DELAYED CoM acceleration, velocity, and position.
    EMG = max(0, ka*acc + kv*vel + kp*pos)."""
    # >>> FILL IN (return the weighted sum ka*accD + kv*velD + kp*posD, with negative values set to 0 (np.maximum))
    raise NotImplementedError('FILL IN: return the weighted sum ka*accD + kv*velD + kp*posD, with negative values set to 0 (np.maximum). Replace this line with your code.')


# %% Step 1: a support-surface perturbation and the resulting CoM kinematics
# Do: run. The perturbation and the CoM motion are prescribed, so the loop is open: muscle activity
# does not act back on the CoM here.
# Look for: the order of the peaks (acceleration, then velocity, then position).
# Prescribe a biphasic CoM acceleration transient; integrate to velocity/position.
dt = 0.001
t = np.arange(0, 1.5 + dt / 2, dt)
acc = 3 * np.exp(-((t - 0.15) / 0.05)**2) - 1.5 * np.exp(-((t - 0.35) / 0.10)**2)   # m/s^2
vel = cumulative_trapezoid(acc, t, initial=0)
pos = cumulative_trapezoid(vel, t, initial=0)

# %% Step 2: reconstruct muscle activity as delayed CoM feedback
# Do: fill in com_feedback (in the Setup cell), run, then change ka, kv, kp and delay and rerun.
# Look for: which term shapes the first burst and which the later activity. Why does the delay only
# shift the burst in this open-loop model?
ka, kv, kp, delay = 1.0, 0.5, 0.3, 0.10       # gains and sensorimotor delay (s)
nd = round(delay / dt)
shift = lambda x: np.concatenate([np.zeros(nd), x[:len(x) - nd]])   # pure sensorimotor time delay
emg = com_feedback(shift(acc), shift(vel), shift(pos), ka, kv, kp)  # governing law (top)

fig, (a1, a2) = plt.subplots(2, 1, num="CoM feedback model of a postural response", sharex=True)
a1.plot(t, acc, "-", color=NAVY, lw=1.3, label="CoM accel")
a1.plot(t, vel, "--", color=MAGENTA, lw=1.3, label="CoM vel")
a1.plot(t, pos, "-.", color=TEAL, lw=1.3, label="CoM pos")
a1.set_ylabel("CoM kinematics")
a1.set_title("A support-surface perturbation drives CoM motion")
a1.legend(loc="best")
a2.plot(t, ka * shift(acc), "--", color=NAVY, lw=1.1, label="accel term")
a2.plot(t, kv * shift(vel), "--", color=MAGENTA, lw=1.1, label="vel term")
a2.plot(t, kp * shift(pos), "--", color=TEAL, lw=1.1, label="pos term")
a2.plot(t, emg, "-", color=ORANGE, lw=1.8, label="reconstructed EMG")
a2.set_xlabel("time (s)")
a2.set_ylabel("muscle activity")
a2.set_title("A delayed weighted sum of CoM kinematics reproduces the EMG burst")
a2.legend(loc="best")
fig.tight_layout()

# %% Step 3: synergies in the multi-muscle response (SVD, from Week 1)
# Do: run. The five-muscle data set is built from two synergies plus noise.
# Look for: how many components account for the variance, and why that number is guaranteed for these data.
rng = np.random.default_rng(0)
W = np.array([[1, 0.2], [0.8, 0.3], [0.2, 1], [0.1, 0.9], [0.5, 0.5]]).T   # 2 synergies x 5 muscles
temporal = np.column_stack([emg, np.maximum(0, 0.7 * shift(emg) + 0.2 * vel)])   # two temporal drives
Emg5 = temporal @ W + 0.02 * rng.standard_normal((len(t), 5))
U, sv, Vt = np.linalg.svd(Emg5 - Emg5.mean(axis=0), full_matrices=False)
vex = sv**2 / np.sum(sv**2)
fig, ax = plt.subplots(num="Synergies in the postural response")
ax.bar(np.arange(1, len(vex) + 1), vex, color=NAVY, edgecolor="none")
ax.set_xlabel("component")
ax.set_ylabel("fraction of variance")
ax.set_title("Two synergies account for most of the multi-muscle response")
print("Variance explained, first three components: %.2f  %.2f  %.2f" % tuple(vex[:3]))

finish("w08_balance_feedback")
