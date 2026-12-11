"""Week 10 Capstone: CPG vs reflex vs combined control of a pendulum
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
Reproduces, in the simplest model, the Ryu & Kuo (2021) trade-off. All three
controllers try to hold the same target rhythm theta_ref(t):
  * CPG (pure feedforward): the exact inverse-dynamics torque that produces
    theta_ref with no noise (an idealized, well-tuned CPG that receives no state information);
  * Reflex (pure feedback): a PD correction toward theta_ref from the measured
    (noisy) state;
  * Combined: the feedforward plus a modest amount of feedback.

Two vulnerabilities appear, and the figure is built to show WHERE each one shows
up, which is the key point:
  * Process noise (a disturbance torque) drifts the feedforward CPG off the
    rhythm in the MOTION; feedback rejects it.
  * Sensor noise corrupts the feedback controller's COMMAND; the limb's
    inertia filters much of that out of the motion, so with a strongly
    stabilized limb most of the cost of sensor noise appears in erratic
    commands and less of it in theta.
Step 3 adds a third test: the plant's mechanics change while every controller
keeps the nominal model, an error the feedforward CPG cannot correct.
Sensor noise is band-limited to the movement timescale (proprioceptive noise is
low-frequency), the regime where the feedback torque follows it.

The pendulum equation of motion is the function pendulum_torque_eom. Figures use
daley_style.py. Two matched versions exist (complete / student). The companion
w10b sweeps the feedback gain to find the optimal intermediate value.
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
from daley_style import apply_style, finish, NAVY, MAGENTA, TEAL, GREY
apply_style()


# ===================== EQUATION OF MOTION =====================
def pendulum_torque_eom(x, m, g, Lp, b, J, T):
    """Actuated pendulum:  J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T
    state x = [theta; thetadot],  T = applied torque.
    Lp = distance from the pivot to the center of mass; J = inertia about the pivot."""
    # >>> FILL IN (return np.array([thetadot, thetaddot]), solving J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T for theta'')
    raise NotImplementedError("FILL IN: return np.array([thetadot, thetaddot]), solving J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T for theta''. Replace this line with your code.")


# ---- one run: fixed-step RK4; returns the motion and the commanded torque ----
def simulate(ctrl, procOn, sensOn, x0, tout, m, g, Lp, b, J, nP, n1, n2):
    dt = tout[1] - tout[0]
    N = len(tout)
    x = np.array(x0, dtype=float)
    th = np.zeros(N)
    Tcmd = np.zeros(N)
    for k in range(N):
        t = tout[k]
        xm = x + sensOn * np.array([n1[k], n2[k]])   # measured (noisy) state seen by the controller
        Tc = ctrl(t, xm)                              # controller command
        Tt = Tc + procOn * nP[k]                      # plant torque (add disturbance if process noise on)
        th[k] = x[0]                                  # record the state at time t and the command, then step
        Tcmd[k] = Tc
        f1 = pendulum_torque_eom(x, m, g, Lp, b, J, Tt)
        f2 = pendulum_torque_eom(x + dt / 2 * f1, m, g, Lp, b, J, Tt)
        f3 = pendulum_torque_eom(x + dt / 2 * f2, m, g, Lp, b, J, Tt)
        f4 = pendulum_torque_eom(x + dt * f3, m, g, Lp, b, J, Tt)
        x = x + dt / 6 * (f1 + 2 * f2 + 2 * f3 + f4)
    return th, Tcmd


# ---- first-order low-pass filter (smooths white noise to a low-frequency signal) ----
def lowpass1(u, dt, tau):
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


# %% Step 0: model, target rhythm, and the three controllers
# Do: fill in Tff, the feedforward torque; the three controllers below are built from it and from the
# PD error signal fb.
# Look for: Tff uses the nominal mass, length, damping and inertia. What would happen to the CPG if the
# real pendulum differed? (Step 3 tests this.)
# Lp is the distance from the pivot to the center of mass; J is the moment of inertia about the pivot.
# A rigid body needs J >= m*Lp^2 (parallel-axis theorem, J = Icm + m*Lp^2). Here m*Lp^2 = 0.0625,
# so Icm = 0.0375 kg m^2: a compact segment with its mass spread about the center of mass.
m, g, Lp, b, J = 4, 9.81, 0.125, 0.10, 0.10   # pendulum: mass (kg), Lp (m), damping (N m s/rad), J (kg m^2)
assert J >= m * Lp**2, "J must be at least m*Lp^2 (parallel-axis theorem)."
freq, A = 1.0, 0.2                           # target rhythm: frequency (Hz), amplitude (rad)
Lr, Lc = 20, 6                               # feedback gain: pure reflex (high), combined (modest)
kp0, kd0 = 1.0, 0.2                          # feedback shape (position, velocity)
dt = 0.001
tout = np.arange(0, 12 + dt / 2, dt)         # time / noise grid (fixed step)
# target rhythm and its derivatives
ref = lambda t: A * np.sin(2 * np.pi * freq * t)
dref = lambda t: A * 2 * np.pi * freq * np.cos(2 * np.pi * freq * t)
ddref = lambda t: -A * (2 * np.pi * freq)**2 * np.sin(2 * np.pi * freq * t)
# >>> FILL IN (Tff(t) = the torque that makes the pendulum follow ref exactly: its equation of motion evaluated on ref, dref, ddref; give the lambda default arguments m=m, Lp=Lp, b=b, J=J so it keeps the nominal model (as a MATLAB anonymous function does))
raise NotImplementedError('FILL IN: Tff(t) = the torque that makes the pendulum follow ref exactly: its equation of motion evaluated on ref, dref, ddref; give the lambda default arguments m=m, Lp=Lp, b=b, J=J so it keeps the nominal model (as a MATLAB anonymous function does). Replace this line with your code.')
fb = lambda xm, t: kp0 * (xm[0] - ref(t)) + kd0 * (xm[1] - dref(t))   # PD error signal
# three controllers, each a torque law T(t, measured-state):
cpg = lambda t, xm: Tff(t)                   # pure feedforward
reflex = lambda t, xm: -Lr * fb(xm, t)       # pure feedback
comb = lambda t, xm: Tff(t) - Lc * fb(xm, t)  # feedforward + modest feedback
ctrls = [cpg, reflex, comb]
names = ["CPG (feedforward)", "Reflex (feedback)", "Combined"]
cols = [NAVY, MAGENTA, TEAL]
x0 = np.array([0.0, A * 2 * np.pi * freq])    # start on the reference
R = ref(tout)
i0 = round(0.25 * len(tout))                  # RMS measures skip the first 25 percent of the run (start-up)
rms_after = lambda e: np.sqrt(np.mean(e[i0:]**2))   # RMS of a signal after its first i0 samples

# %% Step 0b: noise (fixed realizations, reused so panels are comparable)
# Do: run. One noise realization is reused for every controller, so the panels compare like with like.
sigProc = 1.5                                 # process (disturbance torque) noise std, broadband
sigSensor, tauS = 0.03, 0.08                  # sensor noise std (rad, rad/s), band-limited to movement timescale
z = randn_lcg(3 * len(tout), 1).reshape(3, -1)   # one stream of standard normal draws (seed 1), split into 3 rows
nP = sigProc * z[0]
n1 = lowpass1(z[1], dt, tauS); n1 = sigSensor * n1 / np.std(n1, ddof=1)   # ddof=1 matches MATLAB's std
n2 = lowpass1(z[2], dt, tauS); n2 = sigSensor * n2 / np.std(n2, ddof=1)

# %% Step 1: nominal behaviour (no noise) -- all three hold the rhythm
# Do: fill in the simulate call for the noise-free case, then run.
# Look for: all three controllers hold the rhythm when nothing disturbs them.
fig, axes = plt.subplots(3, 1, num="Three controllers, nominal", sharex=True, figsize=(7.5, 6))
TC0 = [None, None, None]                      # noise-free commands, kept for Step 2
for i, ax in enumerate(axes):
    # >>> FILL IN (call simulate for ctrls[i] with procOn = 0 and sensOn = 0, keeping both outputs as th and Tc (the Step 2 calls show the argument list))
    raise NotImplementedError('FILL IN: call simulate for ctrls[i] with procOn = 0 and sensOn = 0, keeping both outputs as th and Tc (the Step 2 calls show the argument list). Replace this line with your code.')
    TC0[i] = Tc
    ax.plot(tout, R, ":", color=GREY, lw=1.2)
    ax.plot(tout, th, "-", color=cols[i], lw=1.3)
    ax.set_ylabel(r"$\theta$")
    ax.set_ylim(-0.5, 0.5)
    ax.set_title(names[i])
axes[-1].set_xlabel("time (s)")
fig.suptitle("Nominal: all three hold the target rhythm (grey dotted)")
fig.tight_layout()

# %% Step 2: process noise vs sensor noise, and where each vulnerability shows up
# Do: run.
# Look for: process noise shows in the motion (panel 1); sensor noise shows in the command (panel 3)
# more than in the motion (panel 2). Which controller is affected most by which noise? The printed table gives
# each controller's RMS tracking error under each noise and how much sensor noise changes its command.
fig, (a1, a2, a3) = plt.subplots(3, 1, num="Robustness: process noise vs sensor noise",
                                 sharex=True, figsize=(10, 7))

# Panel 1 -- process noise (disturbance torque): the CPG drifts, feedback holds.
eP, eS, dTc = np.zeros(3), np.zeros(3), np.zeros(3)   # RMS: error (process), error (sensor), command change (sensor)
a1.plot(tout, R, ":", color=GREY, lw=1.2)
for i in range(3):
    th, _ = simulate(ctrls[i], 1, 0, x0, tout, m, g, Lp, b, J, nP, n1, n2)
    eP[i] = rms_after(th - R)
    a1.plot(tout, th, color=cols[i], lw=1.1)
a1.set_ylabel(r"$\theta$")
a1.set_ylim(-0.6, 0.6)
a1.set_title("Process noise, motion: the feedforward CPG drifts off the rhythm; feedback holds")
a1.legend(["reference"] + names, loc="center left", bbox_to_anchor=(1.01, 0.5))

# Panels 2 and 3 use the sensor-noise runs (motion and command).
TC = [None, None, None]
a2.plot(tout, R, ":", color=GREY, lw=1.2)
for i in range(3):
    th, Tc = simulate(ctrls[i], 0, 1, x0, tout, m, g, Lp, b, J, nP, n1, n2)
    TC[i] = Tc
    eS[i] = rms_after(th - R)
    dTc[i] = rms_after(Tc - TC0[i])                 # command change = noisy minus noise-free command
    a2.plot(tout, th, color=cols[i], lw=1.1)
a2.set_ylabel(r"$\theta$")
a2.set_ylim(-0.6, 0.6)
a2.set_title("Sensor noise, motion: the limb inertia filters part of it, so all three stay near the rhythm")
a2.legend(["reference"] + names, loc="center left", bbox_to_anchor=(1.01, 0.5))

# Panel 3 -- the same sensor-noise runs, but the COMMANDS.
for i in range(3):
    a3.plot(tout, TC[i], color=cols[i], lw=1.0)
a3.set_xlabel("time (s)")
a3.set_ylabel("command T")
a3.set_title("Sensor noise, command: the reflex command is corrupted; the CPG command stays clean")
a3.legend(names, loc="center left", bbox_to_anchor=(1.01, 0.5))
fig.tight_layout()
print("Step 2: RMS tracking error (rad) and RMS command change from sensor noise (N m)")
print("%-18s %15s %15s %15s" % ("controller", "error, process", "error, sensor", "command change"))
for i in range(3):
    print("%-18s %15.4f %15.4f %15.4f" % (names[i], eP[i], eS[i], dTc[i]))

# %% Step 3: changing mechanics (the plant changes, the controllers keep the nominal model)
# Do: run. Each row runs the three controllers with no noise on a plant with one parameter changed,
# while every controller (and Tff) keeps the nominal values. Try your own factors in cases.
# Look for: which controller tolerates changed mechanics, and why the feedforward CPG does not
# (its torque is computed from the nominal values).
# Each factor scales one coefficient of the equation of motion. The plant stays a possible rigid body
# (J >= m*Lp^2) for a mass factor up to 1.6 or a length factor up to 1.26.
cases = [("nominal", [1, 1, 1, 1]), ("mass x1.3", [1.3, 1, 1, 1]), ("length x1.2", [1, 1.2, 1, 1]),
         ("damping x3", [1, 1, 3, 1]), ("inertia x1.5", [1, 1, 1, 1.5])]   # factors on [m, Lp, b, J]
print("\nStep 3: RMS tracking error (rad) with changed mechanics, no noise")
print("%-14s %9s %9s %9s" % ("plant", "CPG", "Reflex", "Combined"))
for label, f in cases:
    e = np.zeros(3)
    for i in range(3):
        th, _ = simulate(ctrls[i], 0, 0, x0, tout, m * f[0], g, Lp * f[1], b * f[2], J * f[3], nP, n1, n2)  # changed plant
        e[i] = rms_after(th - R)
    print("%-14s %9.4f %9.4f %9.4f" % (label, e[0], e[1], e[2]))

finish("w10_capstone_cpg_reflex")
