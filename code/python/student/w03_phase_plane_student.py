"""Week 3 Activity: Phase-plane analysis of the pendulum
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
Two matched versions exist (*_complete.py answer key, *_student.py fill-in);
identical once you complete the blanks. The equation of motion is in the
function pendulum_eom near the top. Figures use daley_style.py.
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


# ===================== EQUATION OF MOTION =====================
def pendulum_eom(t, x, g, L, b):
    """Gravity pendulum with linear damping:  theta'' = -(g/L) sin(theta) - b*theta'.
    state x = [theta; omega]."""
    # >>> FILL IN (return np.array([thetadot, omegadot]), with omegadot from the equation above)
    raise NotImplementedError('FILL IN: return np.array([thetadot, omegadot]), with omegadot from the equation above. Replace this line with your code.')


# ---- helpers for printing fixed-point stability ----
def eig_str(e):
    """Eigenvalues as text, sorted by real part (positive imaginary part first), 2 decimals."""
    e = np.asarray(e, dtype=complex).ravel()
    e = e[np.lexsort((-e.imag, e.real))]
    re = np.round(e.real, 2) + 0.0     # + 0.0 prints -0.00 as 0.00
    im = np.round(e.imag, 2) + 0.0
    parts = ["%.2f" % r if i == 0 else "%.2f%+.2fi" % (r, i) for r, i in zip(re, im)]
    return "[" + ", ".join(parts) + "]"


def classify_fixed_point(e):
    """Type of a 2-D fixed point from the two eigenvalues of its Jacobian."""
    tol = 1e-9
    e = np.asarray(e, dtype=complex)
    re, im = e.real, e.imag
    if np.any(re > tol) and np.any(re < -tol):
        return "saddle"
    if np.all(np.abs(im) > tol):                 # complex pair: rotation
        if np.all(np.abs(re) <= tol):
            return "center"
        return "stable spiral" if np.all(re < 0) else "unstable spiral"
    if np.all(re < -tol):
        return "stable node"
    if np.all(re > tol):
        return "unstable node"
    return "non-hyperbolic (a zero eigenvalue)"


g, L, b = 9.81, 1.0, 0.0     # start undamped (b = 0)
f = lambda t, x: pendulum_eom(t, x, g, L, b)   # derivative function

# %% Step 1: fixed points and their stability (linearize)
# Do: fill in pendulum_eom (in the Setup cell) and the two Jacobians with their eigenvalues, then run.
# Look for: are the eigenvalues at each fixed point imaginary, complex or real, and what does that predict?
# Fixed points: (theta,omega) = (0,0) hanging, and (pi,0) inverted.
# Jacobian J = [[0, 1], [-(g/L)*cos(theta), -b]]
# >>> FILL IN (J_down = J at theta = 0 and J_up = J at theta = pi (use g, L, b); e_down and e_up = their eigenvalues (np.linalg.eigvals))
raise NotImplementedError('FILL IN: J_down = J at theta = 0 and J_up = J at theta = pi (use g, L, b); e_down and e_up = their eigenvalues (np.linalg.eigvals). Replace this line with your code.')
print("Hanging (0,0):   eig = %s   (imaginary -> center)" % eig_str(e_down))
print("Inverted (pi,0): eig = %s   (real +/- -> saddle)" % eig_str(e_up))

# %% Step 2: vector field, flow lines, and trajectories (undamped)
# Do: run; nothing to fill in.
# Look for: which trajectories stay inside the magenta separatrix (swinging) and which cross the top (rotating)?
th = np.linspace(-2 * np.pi, 2 * np.pi, 29)
om = np.linspace(-6, 6, 29)
TH, OM = np.meshgrid(th, om)
dTH = OM
dOM = -(g / L) * np.sin(TH) - b * OM              # same equations as pendulum_eom
# Separatrix: the energy level of the inverted rest state, omega = +/-2*sqrt(g/L)*cos(theta/2).
# It joins the saddles at -pi and pi and divides swinging (closed loops) from rotating motion.
thS = np.linspace(-2 * np.pi, 2 * np.pi, 801)
omS = 2 * np.sqrt(g / L) * np.abs(np.cos(thS / 2))  # abs() continues the curve past +/-pi to the next saddles
fig, ax = plt.subplots(num="Undamped pendulum phase portrait")
ax.quiver(TH, OM, dTH, dOM, color=LIGHTGREY, angles="xy", width=0.0018)
ax.streamplot(th, om, dTH, dOM, color=GREY, density=1.1, linewidth=0.7, arrowsize=0.8)
hsep, = ax.plot(thS, omS, "-", color=MAGENTA, lw=2.6)   # separatrix first, so trajectories draw on top
ax.plot(thS, -omS, "-", color=MAGENTA, lw=2.6)
for th0 in np.arange(-np.pi, np.pi + 1e-9, np.pi / 2):
    s = solve_ivp(f, [0, 10], [th0, 0.1], t_eval=np.linspace(0, 10, 1500),
                  rtol=1e-8, atol=1e-10)
    htr, = ax.plot(s.y[0], s.y[1], "-", color=NAVY, lw=1.3)
ax.set_xlabel(r"$\theta$ (rad)")
ax.set_ylabel(r"$\omega$ (rad/s)")
ax.set_xlim(-2 * np.pi, 2 * np.pi)
ax.set_ylim(-6, 6)
ax.set_title(r"Undamped pendulum: centers at 0, saddles at $\pm\pi$ (separatrix)")
ax.legend([htr, hsep], ["trajectories", "separatrix"], loc="upper right",
          frameon=True, facecolor="white", edgecolor="white", framealpha=1)

# %% Step 3: a trajectory released near the top (theta0 = 3.0 rad), as states over time
# Do: run; then set theta0 to 1.0 and to 3.1 and rerun this step.
# Look for: how does the period change as theta0 approaches pi, and does the swing still look sinusoidal?
theta0 = 3.0                                   # release angle (rad); the top is pi = 3.1416
s = solve_ivp(f, [0, 12], [theta0, 0.0], t_eval=np.linspace(0, 12, 1500),
              rtol=1e-8, atol=1e-10)
fig, (a1, a2) = plt.subplots(2, 1, num="Pendulum states over time", sharex=True)
a1.plot(s.t, s.y[0], "-", color=NAVY, lw=1.5)
a1.set_ylabel(r"$\theta$ (rad)")
a1.set_title(r"Undamped pendulum released near the top ($\theta_0$ = %.1f rad)" % theta0)
a2.plot(s.t, s.y[1], "-", color=MAGENTA, lw=1.5)
a2.set_xlabel("time (s)")
a2.set_ylabel(r"$\omega$ (rad/s)")
fig.tight_layout()

# %% Step 4: add damping and re-classify
# Do: run; then try a larger damping bD (for example 7) and rerun this step.
# Look for: how did the eigenvalues at each fixed point change from Step 1, and what type is each point now?
bD = 0.5                     # separate names, so Steps 1-3 stay undamped on a rerun
fD = lambda t, x: pendulum_eom(t, x, g, L, bD)
J_downD = np.array([[0, 1], [-(g / L) * np.cos(0), -bD]])   # the same Jacobian as Step 1, now with damping bD
J_upD = np.array([[0, 1], [-(g / L) * np.cos(np.pi), -bD]])
e_downD = np.linalg.eigvals(J_downD)
e_upD = np.linalg.eigvals(J_upD)
print("Damped, bD = %.2f" % bD)
print("Hanging (0,0):   eig = %s   -> %s" % (eig_str(e_downD), classify_fixed_point(e_downD)))
print("Inverted (pi,0): eig = %s   -> %s" % (eig_str(e_upD), classify_fixed_point(e_upD)))
dOMd = -(g / L) * np.sin(TH) - bD * OM
fig, ax = plt.subplots(num="Damped pendulum phase portrait")
ax.quiver(TH, OM, dTH, dOMd, color=LIGHTGREY, angles="xy", width=0.0018)
ax.streamplot(th, om, dTH, dOMd, color=GREY, density=1.1, linewidth=0.7, arrowsize=0.8)
for th0 in np.arange(-np.pi, np.pi + 1e-9, np.pi / 2):
    s = solve_ivp(fD, [0, 14], [th0, 0.1], t_eval=np.linspace(0, 14, 1500),
                  rtol=1e-8, atol=1e-10)
    ax.plot(s.y[0], s.y[1], "-", color=NAVY, lw=1.3)
ax.set_xlabel(r"$\theta$ (rad)")
ax.set_ylabel(r"$\omega$ (rad/s)")
ax.set_xlim(-2 * np.pi, 2 * np.pi)
ax.set_ylim(-6, 6)
ax.set_title("With damping: the hanging state becomes a " + classify_fixed_point(e_downD))

finish("w03_phase_plane")
