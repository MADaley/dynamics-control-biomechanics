"""Week 10 Capstone (variant B): the optimal feedback gain
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
Companion to w10_capstone_cpg_reflex. Here the feedback gain L is an explicit
swept parameter, so we can reproduce the central Ryu & Kuo (2021) result in the
simplest possible model: pure feedforward (L = 0) is vulnerable to process noise,
high feedback gain amplifies sensor noise, and an ENERGETIC-style cost (tracking
error plus control effort) is minimized at an INTERMEDIATE gain.

The task is to track a desired rhythm theta_ref(t). The controller blends:
  * a feedforward "internal model": the exact inverse dynamics that would produce
    theta_ref with no noise (the CPG analogue, which receives no information about disturbances);
  * sensory feedback of gain L: a PD correction toward theta_ref computed from the
    NOISY measured state (so it follows sensor noise, which costs effort).

Two modeling choices make the trade-off appear at realistic gains: process noise
is a broadband disturbance torque (feedback rejects its low-frequency part), and
sensor noise is band-limited to the movement timescale (so higher gain lets more
of it into the commands). The cost weights control effort, the analogue of the
energetic cost Ryu & Kuo minimize.

The pendulum equation of motion is the function pendulum_torque_eom. Figures use
daley_style.py. Two matched versions exist (complete / student).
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
from daley_style import apply_style, finish, NAVY, MAGENTA, TEAL, ORANGE, GREY
apply_style()


# ===================== EQUATION OF MOTION =====================
def pendulum_torque_eom(x, m, g, Lp, b, J, T):
    """Actuated pendulum:  J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T
    state x = [theta; thetadot],  T = applied torque.
    Lp = distance from the pivot to the center of mass; J = inertia about the pivot."""
    # >>> FILL IN (return np.array([thetadot, thetaddot]), solving J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T for theta'')
    raise NotImplementedError("FILL IN: return np.array([thetadot, thetaddot]), solving J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T for theta''. Replace this line with your code.")


# ---- one trial: fixed-step RK4; returns RMS tracking error, RMS effort, and traces ----
def run_trial(L, procOn, sensOn, m, g, Lp, b, J, freq, A, kp0, kd0, dt, tvec, nP, n1, n2):
    w = 2 * np.pi * freq
    N = len(tvec)
    x = np.array([0.0, A * w])                # start on the reference
    th = np.zeros(N)
    tfb = np.zeros(N)
    for k in range(N):
        t = tvec[k]
        r = A * np.sin(w * t)
        dr = A * w * np.cos(w * t)
        ddr = -A * w**2 * np.sin(w * t)
        # feedforward = exact inverse dynamics of the reference (the CPG's internal model)
        Tff = J * ddr + b * dr + m * g * Lp * np.sin(r)
        xm = x + sensOn * np.array([n1[k], n2[k]])   # noisy measured state
        # >>> FILL IN (Tfb = -L*(kp0*(position error) + kd0*(velocity error)), errors of the measured state xm from r and dr)
        raise NotImplementedError('FILL IN: Tfb = -L*(kp0*(position error) + kd0*(velocity error)), errors of the measured state xm from r and dr. Replace this line with your code.')
        Tt = Tff + Tfb + procOn * nP[k]              # plant torque (disturbance if process noise on)
        th[k] = x[0]                                 # record the state at time t and the feedback torque, then step
        tfb[k] = Tfb
        f1 = pendulum_torque_eom(x, m, g, Lp, b, J, Tt)
        f2 = pendulum_torque_eom(x + dt / 2 * f1, m, g, Lp, b, J, Tt)
        f3 = pendulum_torque_eom(x + dt / 2 * f2, m, g, Lp, b, J, Tt)
        f4 = pendulum_torque_eom(x + dt * f3, m, g, Lp, b, J, Tt)
        x = x + dt / 6 * (f1 + 2 * f2 + 2 * f3 + f4)
    i0 = round(0.25 * N)                        # drop the first i0 samples (the initial transient)
    err = np.sqrt(np.mean((th[i0:] - A * np.sin(w * tvec[i0:]))**2))
    eff = np.sqrt(np.mean(tfb[i0:]**2))
    return err, eff, th, tfb


# ---- first-order low-pass filter (smooths white noise to a low-frequency signal) ----
def lowpass1(u, dt, tau):
    # y starts at 0, so the first raw sample does not enter unfiltered (no start-up spike)
    a = dt / tau
    y = np.zeros_like(u)
    for k in range(1, len(u)):
        y[k] = y[k - 1] + a * (u[k] - y[k - 1])
    return y


# ---- standard normal draws: Park-Miller generator + Box-Muller transform ----
def randn_lcg(n, seed):
    """Gives identical noise in MATLAB and Python (randn and numpy draw different streams).
    x(k+1) = 16807*x(k) mod (2^31 - 1); Python integers are exact, as are MATLAB doubles here."""
    p = 2**31 - 1
    x = seed
    u = np.zeros(2 * n)
    for k in range(2 * n):
        x = (16807 * x) % p
        u[k] = x / p                                  # uniform on (0,1)
    return np.sqrt(-2 * np.log(u[0::2])) * np.cos(2 * np.pi * u[1::2])   # Box-Muller: pairs of uniforms -> one normal


# %% Step 0: model, task, and noise
# Do: run. This sets the model, the task and one noise realization reused for every gain.
# Lp is the distance from the pivot to the center of mass; J is the moment of inertia about the pivot.
# A rigid body needs J >= m*Lp^2 (parallel-axis theorem, J = Icm + m*Lp^2). Here m*Lp^2 = 0.0625,
# so Icm = 0.0375 kg m^2: a compact segment with its mass spread about the center of mass.
m, g, Lp, b, J = 4, 9.81, 0.125, 0.05, 0.10   # pendulum: mass (kg), Lp (m), damping (N m s/rad), J (kg m^2)
assert J >= m * Lp**2, "J must be at least m*Lp^2 (parallel-axis theorem)."
freq, A = 1.0, 0.2                           # desired rhythm: frequency (Hz), amplitude (rad)
kp0, kd0 = 1.0, 0.2                          # feedback shape (position, velocity), scaled by L
Ttot, dt = 15, 0.001
tvec = np.arange(0, Ttot + dt / 2, dt)       # long run for stable error statistics
sigProc = 2.0                                # process (disturbance torque) noise std, broadband
sigSensor = 0.03                             # sensor noise std (rad and rad/s)
tauS = 0.06                                  # sensor-noise correlation time (s): low-frequency
rho = 2e-3                                   # weight on control effort in the cost (energetic analogue)
# one fixed noise realization, reused for every gain so the curves are smooth
z = randn_lcg(3 * len(tvec), 1).reshape(3, -1)                      # one stream of standard normal draws (seed 1), 3 rows
nP = sigProc * z[0]                                                 # process: broadband disturbance torque
n1 = lowpass1(z[1], dt, tauS); n1 = sigSensor * n1 / np.std(n1, ddof=1)   # sensor: band-limited; ddof=1 matches MATLAB's std
n2 = lowpass1(z[2], dt, tauS); n2 = sigSensor * n2 / np.std(n2, ddof=1)

# %% Step 1: sweep the feedback gain under process-only, sensor-only, and both
# Do: fill in the PD feedback torque in run_trial (in the Setup cell), then run the sweep.
# Look for: the printed optimal gain, then the total, process-only and sensor-only costs at L = 0,
# at the optimal L and at the largest L.
# Cost = sqrt( mean(tracking error^2) + rho*mean(feedback effort^2) ).
gains = np.linspace(0, 25, 26)
costProc = np.zeros_like(gains)
costSens = np.zeros_like(gains)
costBoth = np.zeros_like(gains)
for i, L in enumerate(gains):
    ep, fp, _, _ = run_trial(L, 1, 0, m, g, Lp, b, J, freq, A, kp0, kd0, dt, tvec, nP, n1, n2)
    costProc[i] = np.hypot(ep, np.sqrt(rho) * fp)
    es, fs, _, _ = run_trial(L, 0, 1, m, g, Lp, b, J, freq, A, kp0, kd0, dt, tvec, nP, n1, n2)
    costSens[i] = np.hypot(es, np.sqrt(rho) * fs)
    eb, fb, _, _ = run_trial(L, 1, 1, m, g, Lp, b, J, freq, A, kp0, kd0, dt, tvec, nP, n1, n2)
    costBoth[i] = np.hypot(eb, np.sqrt(rho) * fb)
imin = int(np.argmin(costBoth))
cmin, Lopt = costBoth[imin], gains[imin]
print("Optimal feedback gain (minimizes total cost): L = %.1f" % Lopt)
for j in [0, imin, len(gains) - 1]:         # no feedback, the optimum, the largest gain
    print("L = %4.1f: total cost %.4f (process only %.4f, sensor only %.4f)"
          % (gains[j], costBoth[j], costProc[j], costSens[j]))

# %% Step 2: the performance curve (the Ryu & Kuo optimality result)
# Do: run.
# Look for: which curve rises with gain, which falls, and where the total cost is lowest.
fig, ax = plt.subplots(num="Optimal feedback gain")
ax.plot(gains, costProc, "-o", color=NAVY, lw=1.5, mfc=NAVY, ms=3, label="process noise only")
ax.plot(gains, costSens, "--s", color=MAGENTA, lw=1.5, ms=3, label="sensor noise only")
ax.plot(gains, costBoth, "-.^", color=TEAL, lw=1.8, ms=3, label="both (total cost)")
ax.plot(Lopt, cmin, "*", color=ORANGE, mfc=ORANGE, ms=16, label="optimal L")
ax.set_xlabel("feedback gain L")
ax.set_ylabel("cost (tracking error + control effort)")
ax.set_title("Process noise raises the cost at low gain; sensor noise raises it at high gain")
ax.legend(loc="upper center")

# %% Step 3: what the two extremes cost (drift at low gain, effort at high gain)
# Do: run.
# Look for: the low-gain failure in the motion (drift) and the high-gain failure in the command (jitter).
Lhi = gains[-1]
_, _, th0, _ = run_trial(0, 1, 1, m, g, Lp, b, J, freq, A, kp0, kd0, dt, tvec, nP, n1, n2)
_, _, thO, tO = run_trial(Lopt, 1, 1, m, g, Lp, b, J, freq, A, kp0, kd0, dt, tvec, nP, n1, n2)
_, _, _, tH = run_trial(Lhi, 1, 1, m, g, Lp, b, J, freq, A, kp0, kd0, dt, tvec, nP, n1, n2)
ref = A * np.sin(2 * np.pi * freq * tvec)
fig, (a1, a2) = plt.subplots(2, 1, num="What the extremes cost", sharex=True, figsize=(10, 5.5))
a1.plot(tvec, ref, ":", color=GREY, lw=1.2, label="reference")
a1.plot(tvec, th0, "-", color=NAVY, lw=1.1, label="L = 0")
a1.plot(tvec, thO, "--", color=TEAL, lw=1.1, label="L = $L_{opt}$")
a1.set_ylabel(r"$\theta$ (rad)")
a1.set_ylim(-0.6, 0.6)
a1.set_title("Motion: pure feedforward (L=0) drifts under process noise; $L_{opt}$ tracks the reference")
a1.legend(loc="center left", bbox_to_anchor=(1.01, 0.5))
a2.plot(tvec, tH, "-", color=MAGENTA, lw=1.0, label="L large")   # large gain first, so L_opt draws on top
a2.plot(tvec, tO, "-", color=TEAL, lw=1.0, label="L = $L_{opt}$")
a2.set_xlabel("time (s)")
a2.set_ylabel("feedback torque")
a2.set_title("Command: at high gain the feedback torque follows sensor noise (large, jittery effort)")
a2.legend(loc="center left", bbox_to_anchor=(1.01, 0.5))
fig.tight_layout()

finish("w10b_feedback_gain_sweep")
