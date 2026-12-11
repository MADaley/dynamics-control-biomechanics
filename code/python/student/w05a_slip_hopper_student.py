"""Week 5 Activity 2: A 1-D spring-mass (SLIP) hopper as a hybrid system
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
The spring-loaded inverted pendulum reduced to one vertical dimension: a
point mass on a massless linear-spring leg. The motion switches between two
sets of dynamics (a hybrid system): FLIGHT (ballistic) and STANCE (on the
spring). We integrate each phase with solve_ivp and switch at the events
(touchdown, liftoff). With no energy loss the hopper repeats the same apex.
The two equations of motion are in the functions flight_eom and stance_eom near
the top. Figures use daley_style.py.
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
from daley_style import apply_style, finish, NAVY, MAGENTA, GREY, LIGHTGREY
apply_style()


# ===================== EQUATIONS OF MOTION =====================
def flight_eom(t, x, g):
    """FLIGHT phase (ballistic): only gravity acts.  z'' = -g,  state x = [z; z']."""
    # >>> FILL IN (return [z', z''])
    raise NotImplementedError("FILL IN: return [z', z'']. Replace this line with your code.")


def stance_eom(t, x, g, k, m, L0):
    """STANCE phase (on the spring leg, foot fixed at the ground):
    m*z'' = k*(L0 - z) - m*g,  state x = [z; z']."""
    # >>> FILL IN (return [z', z''])
    raise NotImplementedError("FILL IN: return [z', z'']. Replace this line with your code.")


# ---- event functions (define the hybrid switches) ----
# A factory returns an event callable with the .terminal and .direction
# attributes solve_ivp needs. Touchdown is z crossing L0 downward (direction -1);
# liftoff is z crossing L0 upward (direction +1). Both stop the current segment.
def make_hop_event(L0, direction):
    def ev(t, x):
        return x[0] - L0
    ev.terminal = True
    ev.direction = direction
    return ev


# %% Step 0: parameters and initial state
# Do: run as is first. In Step 4 you will come back here to change the drop height z0.
# Look for: z0 > L0, so the hopper starts in flight, at rest at the top of a hop.
g, m, k, L0 = 9.81, 1.0, 2000.0, 1.0     # gravity, mass, leg stiffness, leg rest length
z0, zd0 = 1.20, 0.0                       # start at rest above the ground (apex)
nHops = 6                                 # number of hops to simulate

# %% Step 1: run the hybrid simulation (flight <-> stance)
# Do: fill in flight_eom and stance_eom (in the Setup cell), then run.
# Look for: tStance lists the start and end time of each stance phase. How long is one stance?
ev_touchdown = make_hop_event(L0, -1)     # z crosses L0 moving down
ev_liftoff = make_hop_event(L0, +1)       # leg back to rest length, moving up
T, Z, ZD = [], [], []
tStance = []                              # [touchdown, liftoff] time of each stance phase
t0 = 0.0
state = np.array([z0, zd0])
phase = "flight"
for seg in range(2 * nHops):
    if phase == "flight":
        s = solve_ivp(lambda t, x: flight_eom(t, x, g), [t0, t0 + 5], state,
                      events=ev_touchdown, max_step=0.005, rtol=1e-9, atol=1e-9)
        phase = "stance"
    else:
        s = solve_ivp(lambda t, x: stance_eom(t, x, g, k, m, L0), [t0, t0 + 5], state,
                      events=ev_liftoff, max_step=0.005, rtol=1e-9, atol=1e-9)
        tStance.append([s.t[0], s.t[-1]])     # touchdown and liftoff times
        phase = "flight"
    T.append(s.t)
    Z.append(s.y[0])
    ZD.append(s.y[1])
    state = s.y[:, -1].copy()
    t0 = s.t[-1]
T = np.concatenate(T)
Z = np.concatenate(Z)
ZD = np.concatenate(ZD)
tStance = np.array(tStance)
print("Stance lasts %.4f s; one hop (touchdown to touchdown) lasts %.4f s"
      % (tStance[0, 1] - tStance[0, 0], tStance[1, 0] - tStance[0, 0]))

# %% Step 2: the two states over time (height and vertical velocity)
# Do: run; nothing to fill in.
# Look for: in the shaded stance phases (z < L0), how does the velocity change?
fig, (a1, a2) = plt.subplots(2, 1, num="SLIP hopper states over time", sharex=True)
yl = np.array([Z.min(), Z.max()]) + np.array([-1, 1]) * 0.05 * (Z.max() - Z.min())   # height axis limits, 5 percent margins
for t_td, t_lo in tStance:                # shade each stance phase (foot on the ground, z < L0)
    hp = a1.axvspan(t_td, t_lo, color=LIGHTGREY, lw=0)
hz, = a1.plot(T, Z, "-", color=NAVY, lw=1.4)
hL = a1.axhline(L0, ls=":", color=GREY, lw=1.2)   # contact threshold (informative)
a1.set_ylim(yl)
a1.set_ylabel("height z (m)")
a1.legend([hz, hL, hp], ["z(t)", "leg length $L_0$", "stance (z < $L_0$)"],
          loc="lower center", bbox_to_anchor=(0.5, 1.0), ncol=3)
a2.plot(T, ZD, "-", color=MAGENTA, lw=1.4)
a2.set_xlabel("time (s)")
a2.set_ylabel("velocity dz/dt (m/s)")
fig.suptitle("1-D SLIP hopper: a repeating (periodic) hop")
fig.tight_layout()

# %% Step 3: the phase portrait (the closed loop is a periodic orbit)
# Do: run; nothing to fill in.
# Look for: do the six hops trace one loop or six different loops?
# With no energy loss, each apex height is its own periodic orbit: start higher and
# the hopper repeats the higher apex. A small push moves it to a neighboring orbit,
# where it stays. The rimless wheel (Activity 1) differs: its collisions remove energy
# and the slope adds it back, so nearby starts converge to one attracting limit cycle.
fig, ax = plt.subplots(num="SLIP hopper phase portrait")
ax.plot(Z, ZD, "-", color=NAVY, lw=1.1)
ax.axvline(L0, ls=":", color=GREY, lw=1.2)
ax.set_xlabel("height z (m)")
ax.set_ylabel("dz/dt (m/s)")
ax.set_title("Phase portrait: the closed loop is a periodic orbit")

# %% Step 4: check periodicity (apex heights should repeat)
# Do: change the drop height z0 in Step 0 (for example 1.05 or 1.50), rerun Steps 0 to 4,
# and confirm from the printed apex heights that each height repeats.
# Look for: does the hopper repeat the new apex height, or does the apex height return toward 1.20 m?
# Each apex is the last sample before dz/dt turns negative. In flight z + zd^2/(2g) is
# constant, so it gives the exact top of the hop from that sample.
iA = np.nonzero((ZD[:-1] >= 0) & (ZD[1:] < 0))[0]      # velocity crosses zero going down
apex = Z[iA] + ZD[iA]**2 / (2 * g)
print("Apex heights (m):", " ".join("%.4f" % a for a in apex))
print("Conservative hopper -> apex repeats. Add energy at the bottom to control it.")

finish("w05a_slip_hopper")
