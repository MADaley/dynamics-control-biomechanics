"""Week 5 Activity 1: The rimless wheel, a passive gait as a limit cycle
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
The rimless wheel is the simplest passive walker: rigid spokes, no motor.
Between foot contacts a spoke is an inverted pendulum about the contact point;
at each contact the collision scales the angular speed by cos(2*alpha).
Gravity on the slope replaces the collision loss, so the step-to-step speed
converges to a fixed point: a stable limit cycle. The equation of motion is in
the function rimless_eom near the top. Figures use daley_style.py.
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


# ===================== EQUATION OF MOTION =====================
def rimless_eom(t, x, g, L):
    """Rolling phase: the stance spoke is an inverted pendulum about the contact.
    theta'' = (g/L) sin(theta),  state x = [theta; omega]."""
    # >>> FILL IN (return np.array([theta', theta'']), with theta'' from the equation above)
    raise NotImplementedError("FILL IN: return np.array([theta', theta'']), with theta'' from the equation above. Replace this line with your code.")


# ---- event (defines the foot-contact switch) ----
def make_contact_event(th_end):
    def ev(t, x):
        return x[0] - th_end             # stance leg reaches the next-contact angle
    ev.terminal = True
    ev.direction = +1
    return ev


# %% Step 0: parameters
# Do: run as is first. Then try alpha from 0.25 to 0.5 and gamma from 0.04 to 0.12,
# rerunning Steps 0 to 3 each time.
# Look for: at gamma = 0.08, for which spoke angles alpha does the wheel keep rolling, and for which does it stall? How does the slope change that?
g, L = 9.81, 1.0             # gravity, spoke length
alpha = 0.40                 # half-angle between spokes (rad)
gamma = 0.08                 # ramp slope (rad)
th_start = gamma - alpha     # stance-leg angle just after a contact (from vertical)
th_end = gamma + alpha       # angle at the next contact
omega0 = 1.8                 # initial angular speed (rad/s)
Nsteps = 30

# %% Step 1: iterate  (continuous roll)  +  (collision map)
# Do: fill in rimless_eom (in the Setup cell) and the collision line, then run.
# Look for: the printed steady rolling speed, or the step at which the wheel stalled.
omega = omega0               # restart from omega0 each time this cell runs
omegas = np.full(Nsteps, np.nan)   # post-collision speed after each step (NaN = step not reached)
Tall, THall, OMall = [], [], []
tOffset = 0.0
stallStep = 0                # 0 means every step completed
ev_contact = make_contact_event(th_end)
for step in range(Nsteps):
    s = solve_ivp(lambda t, x: rimless_eom(t, x, g, L), [0, 10], [th_start, omega],
                  events=ev_contact, max_step=0.01, rtol=1e-9, atol=1e-11)
    if s.y[0, -1] < th_end - 1e-6:       # never reached contact -> stalled at the top
        stallStep = step + 1
        break
    omega_minus = s.y[1, -1]             # angular speed just before the collision
    # >>> FILL IN (heel-strike collision: the post-collision speed omega is the pre-collision speed omega_minus scaled by cos(2*alpha))
    raise NotImplementedError('FILL IN: heel-strike collision: the post-collision speed omega is the pre-collision speed omega_minus scaled by cos(2*alpha). Replace this line with your code.')
    omegas[step] = omega
    Tall.append(tOffset + s.t)
    THall.append(s.y[0])
    OMall.append(s.y[1])
    tOffset = Tall[-1][-1]
# join the steps into single arrays (empty if the wheel stalled on the first step)
Tall = np.concatenate(Tall) if Tall else np.array([])
THall = np.concatenate(THall) if THall else np.array([])
OMall = np.concatenate(OMall) if OMall else np.array([])
if stallStep == 0:
    print("Steady rolling speed omega* = %.4f rad/s (post-collision, after %d steps)" % (omegas[-1], Nsteps))
else:
    print("The wheel stalled at step %d: too slow to roll over the top, so there is no steady rolling speed." % stallStep)

# %% Step 2: the return map, omega(n+1) against omega(n), and the gait cycle
# Do: run; nothing to fill in.
# Look for: where does the return map cross the identity line? Does the speed approach that point with each step?
# The return map samples the speed once per step, just after each collision (a Poincare
# section). A fixed point omega* satisfies omega(n+1) = omega(n): it lies on the identity line.
wPrev = np.concatenate([[omega0], omegas[:-1]])   # speed entering each step (the first one is omega0)
fig, (a1, a2, a3) = plt.subplots(1, 3, num="Rimless wheel: convergence to steady rolling", figsize=(13, 4))
a1.plot(np.arange(1, Nsteps + 1), omegas, "-o", color=NAVY, lw=1.4, mfc=NAVY)
a1.set_xlabel("step number")
a1.set_ylabel(r"post-collision $\omega$ (rad/s)")
a1.set_title("Speed converges to a fixed point")
wAll = np.concatenate([[omega0], omegas])
wl = np.array([np.nanmin(wAll), np.nanmax(wAll)]) + np.array([-0.1, 0.1])   # axis range covering every speed
a2.plot(wl, wl, ":", color=GREY, lw=1.2)          # identity line omega(n+1) = omega(n)
a2.plot(wPrev, omegas, "-o", color=NAVY, lw=1.2, mfc=NAVY, ms=4)
a2.set_xlim(wl)
a2.set_ylim(wl)
a2.set_aspect("equal")
a2.set_xlabel(r"$\omega$(n) (rad/s)")
a2.set_ylabel(r"$\omega$(n+1) (rad/s)")
a2.set_title("Return map and the identity line")
a3.plot(THall, OMall, "-", color=NAVY, lw=1.0)
a3.set_xlabel(r"$\theta$ (rad)")
a3.set_ylabel(r"$\omega$ (rad/s)")
a3.set_title("Phase portrait: a limit cycle")
fig.tight_layout()

# %% Step 3: the states over time (stance angle and angular speed)
# Do: run; nothing to fill in.
# Look for: does each step take the same time once the speed has settled?
fig, (b1, b2) = plt.subplots(2, 1, num="Rimless wheel states over time", sharex=True)
b1.plot(Tall, THall, "-", color=NAVY, lw=1.3)
b1.set_ylabel(r"$\theta$ (rad)")
b1.set_title(r"Each sawtooth is one step; the collision resets $\theta$")
b2.plot(Tall, OMall, "-", color=MAGENTA, lw=1.3)
b2.set_xlabel("time (s)")
b2.set_ylabel(r"$\omega$ (rad/s)")
fig.tight_layout()

finish("w05b_rimless_wheel")
