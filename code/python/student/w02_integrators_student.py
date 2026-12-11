"""Week 2 Activity: Three integrators for one spring-mass-damper
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
HOW TO USE THIS SCRIPT
  Run one "# %%" cell at a time and look at each figure, or run the whole file.
  Two matched versions exist (*_complete.py answer key, *_student.py fill-in);
  identical once you complete the blanks. The equation of motion is in the
  function smd_eom near the top (Python needs it defined before it is used, so it
  sits in the Setup cell above the steps). Figures use daley_style.py.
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


# ===================== EQUATION OF MOTION =====================
def smd_eom(t, x, m, c, k):
    """Spring-mass-damper:  m*x'' + c*x' + k*x = 0,  state x = [position; velocity]."""
    # >>> FILL IN (return np.array([velocity, acceleration]), with acceleration = (-c*velocity - k*position)/m)
    raise NotImplementedError('FILL IN: return np.array([velocity, acceleration]), with acceleration = (-c*velocity - k*position)/m. Replace this line with your code.')


# ---- helper for printing eigenvalues (same text in MATLAB and Python) ----
def eig_str(e):
    """Eigenvalues as text, sorted by real part (positive imaginary part first), 2 decimals."""
    e = np.asarray(e, dtype=complex).ravel()
    e = e[np.lexsort((-e.imag, e.real))]
    re = np.round(e.real, 2) + 0.0     # + 0.0 prints -0.00 as 0.00
    im = np.round(e.imag, 2) + 0.0
    parts = ["%.2f" % r if i == 0 else "%.2f%+.2fi" % (r, i) for r, i in zip(re, im)]
    return "[" + ", ".join(parts) + "]"


# %% Step 0: parameters of  m*xdd + c*xd + k*x = 0
# Do: run as is (zeta = 0.2, under-damped). Later set zeta = 1 (critically damped) or
# zeta = 2 (over-damped) and rerun Steps 0 to 5.
# Look for: are the printed eigenvalues a complex pair or two real numbers, and how does that change with zeta?
m, k = 1, 100                    # mass and stiffness
zeta = 0.2                       # damping ratio: 0.2 under-damped (default), 1 critically damped, 2 over-damped
c = zeta * 2 * np.sqrt(k * m)    # damping coefficient from the damping ratio
x0 = np.array([1.0, 0.0])        # initial state [position; velocity]
Tend = 2.0
f = lambda t, x: smd_eom(t, x, m, c, k)   # derivative function (see EOM above)

# The same physics as a linear system xdot = A*x. Its eigenvalues set stability.
A = np.array([[0, 1], [-k / m, -c / m]])
print("System eigenvalues: %s" % eig_str(np.linalg.eigvals(A)))

# %% Step 1: Forward Euler (hand-coded)
# Do: fill in smd_eom (in the Setup cell) and the Forward Euler update, then run.
# Look for: nothing is plotted yet; XE now holds the Euler solution, one row per time step.
h = 0.005
N = round(Tend / h)
tE = np.arange(N + 1) * h
XE = np.zeros((N + 1, 2))
XE[0] = x0
for n in range(N):
    # >>> FILL IN (one Forward-Euler step  x_{n+1} = x_n + h*f(t_n, x_n), stored as row n+1 of XE)
    raise NotImplementedError('FILL IN: one Forward-Euler step  x_{n+1} = x_n + h*f(t_n, x_n), stored as row n+1 of XE. Replace this line with your code.')

# %% Step 2: Classical fourth-order Runge-Kutta (hand-coded)
# Do: fill in the four slopes s1 to s4 and the weighted update, then run.
# Look for: nothing is plotted yet; XR now holds the RK4 solution on the same time grid as XE.
# RK4 samples the slope f four times per step of size h:
#   s1 = f(t_n,       x_n)
#   s2 = f(t_n + h/2, x_n + (h/2)*s1)
#   s3 = f(t_n + h/2, x_n + (h/2)*s2)
#   s4 = f(t_n + h,   x_n + h*s3)
#   x_{n+1} = x_n + (h/6)*(s1 + 2*s2 + 2*s3 + s4)
XR = np.zeros((N + 1, 2))
XR[0] = x0
for n in range(N):
    xn, tn = XR[n], tE[n]
    # >>> FILL IN (the slopes s1, s2, s3, s4 from the four equations above (xn, tn and h are set), then the weighted update stored as row n+1 of XR)
    raise NotImplementedError('FILL IN: the slopes s1, s2, s3, s4 from the four equations above (xn, tn and h are set), then the weighted update stored as row n+1 of XR. Replace this line with your code.')

# %% Step 3: an adaptive solver (scipy solve_ivp, RK45, the ode45 equivalent)
# Do: run; then tighten rtol (for example to 1e-6) and rerun to see how the step count changes.
# Look for: how many steps did RK45 take, compared with the N fixed steps of Euler and RK4?
# sol.t holds only the solver's own steps (no t_eval, so no interpolated points between them).
sol = solve_ivp(f, [0, Tend], x0, method="RK45", rtol=1e-3, atol=1e-6)   # default tolerances, same as MATLAB
t45 = sol.t
X45 = sol.y.T
dt45 = np.diff(t45)                    # the step sizes RK45 chose
print("RK45: %d adaptive steps (smallest %.1e s, largest %.4f s); Euler and RK4: %d steps of h = %.3f s"
      % (len(dt45), dt45.min(), dt45.max(), N, h))

# %% Step 4: compare the states over time (position and velocity)
# Do: run; nothing to fill in.
# Look for: do the three methods agree at h = 0.005 s? Which one decays more slowly than the other two?
fig, (axp, axv) = plt.subplots(2, 1, num="Integrator comparison", sharex=True)
axp.plot(tE, XE[:, 0], "--", color=NAVY, lw=1.3, label="Forward Euler")
axp.plot(tE, XR[:, 0], "-", color=MAGENTA, lw=1.3, label="RK4")
axp.plot(t45, X45[:, 0], ":o", color=TEAL, lw=1.8, ms=3, label="solve_ivp RK45 (one marker per step)")
axp.set_ylabel("position x (m)")
axp.set_title(r"Spring-mass-damper, damping ratio $\zeta$ = %.2f" % zeta)
axp.legend(loc="best")
axv.plot(tE, XE[:, 1], "--", color=NAVY, lw=1.3)
axv.plot(tE, XR[:, 1], "-", color=MAGENTA, lw=1.3)
axv.plot(t45, X45[:, 1], ":o", color=TEAL, lw=1.8, ms=3)
axv.set_xlabel("time (s)")
axv.set_ylabel("velocity dx/dt (m/s)")
fig.tight_layout()

# %% Step 5: where Forward Euler becomes unstable (stability depends on step size)
# Do: run; then change zeta in Step 0, rerun Steps 0 to 5, and compare the new h_max with the four panels.
# Look for: which panel's h equals the stability limit h_max, and what happens to the amplitude of its trace?
# Each Euler step multiplies a mode with eigenvalue lambda by (1 + h*lambda). The mode
# decays only if |1 + h*lambda| < 1, that is h < -2*Re(lambda)/|lambda|^2 for every lambda.
lam = np.linalg.eigvals(A)
h_max = np.min(-2 * lam.real / np.abs(lam)**2)
print("Forward Euler stability limit for zeta = %.2f: h_max = %.4f s" % (zeta, h_max))
hs = [0.005, 0.02, 0.04, 0.10]
fig, axes = plt.subplots(2, 2, num="Euler stability vs step size", figsize=(9, 6))
for hh, ax in zip(hs, axes.ravel()):
    NN = round(Tend / hh)
    tt = np.arange(NN + 1) * hh
    XX = np.zeros((NN + 1, 2))
    XX[0] = x0
    for n in range(NN):
        XX[n + 1] = XX[n] + hh * f(tt[n], XX[n])
    ax.plot(tt, XX[:, 0], "-", color=NAVY, lw=1.3)
    ax.set_title("h = %.3f s" % hh)
    ax.set_xlabel("time (s)")
    ax.set_ylabel("position (m)")
fig.suptitle(r"Forward Euler: stable only for h < $h_{max}$ = %.3f s" % h_max)
fig.tight_layout()

finish("w02_integrators")
