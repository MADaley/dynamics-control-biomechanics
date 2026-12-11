"""Week 9 Activity: Trajectory optimization by single shooting (stop the car)
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
Rebuilds the IMSI 2024 optimal-control activity (Hubicki). The MATLAB version
uses the Optimization Toolbox (fmincon); here we use scipy.optimize.minimize with
the SLSQP method, which handles bounds and equality constraints the same way.
Step 1 is the constrained-optimization warm-up; Step 2 is single-shooting
trajectory optimization. The point-mass equation of motion is the function
car_eom near the top. Figures use daley_style.py. Two matched versions exist.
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
from scipy.optimize import minimize
from daley_style import apply_style, finish, NAVY, MAGENTA, TEAL, GREY
apply_style()


# ===================== EQUATION OF MOTION + helpers =====================
def car_eom(t, x, force):
    """Point mass (m = 1) driven by a time-varying force:  x'' = force(t).
    state x = [position; velocity]."""
    return np.array([x[1], force(t)])


def sim_car(fn, Tf):
    """Integrate the point mass under a piecewise-linear force schedule fn."""
    tn = np.linspace(0, Tf, len(fn))
    force = lambda tq: np.interp(tq, tn, fn)   # linear interpolation between force nodes
    # a small max_step keeps steps short across the kinks in the force, so the optimizer's
    # finite-difference gradients stay accurate (same settings as the MATLAB twin)
    return solve_ivp(lambda t, x: car_eom(t, x, force), [0, Tf], [0, 0],
                     dense_output=True, rtol=1e-9, atol=1e-11, max_step=0.002)


def car_constraints(fn, Tf, target):
    """Final-state equality constraints: final pos = target, final vel = 0."""
    xf = sim_car(fn, Tf).y[:, -1]
    return np.array([xf[0] - target, xf[1]])


# %% Step 1: warm-up -- constrained optimization (the "fence" problem)
# Do: fill in the solver call, then run.
# Look for: the printed w and h. Why is a square optimal?
# Maximize the area w*h of a rectangle with fixed perimeter P (minimize -w*h).
P = 20
obj1 = lambda z: -z[0] * z[1]                        # z = [w, h]
con1 = {"type": "eq", "fun": lambda z: 2 * (z[0] + z[1]) - P}   # perimeter = P
# >>> FILL IN (res1 = minimize(obj1, [1, 1], method='SLSQP', bounds (0, None) for w and h, constraints=[con1]); zsol = res1.x)
raise NotImplementedError("FILL IN: res1 = minimize(obj1, [1, 1], method='SLSQP', bounds (0, None) for w and h, constraints=[con1]); zsol = res1.x. Replace this line with your code.")
print("Fence: w=%.3f, h=%.3f (a square is optimal), area=%.3f"
      % (zsol[0], zsol[1], zsol[0] * zsol[1]))

# %% Step 2: the dynamic problem -- choose forces so a point mass stops at a target
# Do: fill in the solver call that chooses the N force nodes, then run.
# Look for: the force profile (push, then brake) and the printed final position, final speed,
# control effort and force nodes.
# Why are the first and last nodes smaller than their neighbors?
# Point mass (m=1), state [pos; vel]. The force is set at N nodes and interpolated.
# Minimize control effort subject to pos(Tf)=target, vel(Tf)=0.
N, Tf, target, Fmax = 8, 3, 1, 5
objE = lambda fn: np.sum(fn**2)                      # control effort
nonl = {"type": "eq", "fun": lambda fn: car_constraints(fn, Tf, target)}
bounds = [(-Fmax, Fmax)] * N
# >>> FILL IN (resC = minimize(objE, np.zeros(N), method='SLSQP', bounds=bounds, constraints=[nonl]); fopt = resC.x)
raise NotImplementedError("FILL IN: resC = minimize(objE, np.zeros(N), method='SLSQP', bounds=bounds, constraints=[nonl]); fopt = resC.x. Replace this line with your code.")
sol = sim_car(fopt, Tf)
tt = np.linspace(0, Tf, 400)
X = sol.sol(tt).T
fig, (a1, a2, a3) = plt.subplots(3, 1, num="Stop-the-car trajectory optimization", sharex=True)
a1.plot(tt, X[:, 0], "-", color=NAVY, lw=1.5)
a1.axhline(target, ls=":", color=GREY, lw=1.2)       # target position (informative)
a1.set_ylabel("position")
a1.set_title("Optimized trajectory: reach the target and stop")
a2.plot(tt, X[:, 1], "-", color=MAGENTA, lw=1.5)
a2.axhline(0, ls=":", color=GREY, lw=1.2)            # rest (informative)
a2.set_ylabel("velocity")
# force as sim_car applies it: nodes joined by straight lines
a3.plot(np.linspace(0, Tf, N), fopt, "-o", color=TEAL, lw=1.5, mfc=TEAL, ms=5)
a3.set_ylim(np.array([-1, 1]) * 1.25 * np.max(np.abs(fopt)))   # margin so the largest nodes clear the axis
a3.set_xlabel("time (s)")
a3.set_ylabel("force (nodes)")
fig.tight_layout()
print("Final position=%.4f (target %.2f), final speed=%.4f"
      % (X[-1, 0], target, abs(X[-1, 1])))
print("Control effort (sum of squared force nodes)=%.4f" % objE(fopt))
print("Force nodes: %s" % "".join("%.3f " % f for f in fopt))

finish("w09_optimal_control")
