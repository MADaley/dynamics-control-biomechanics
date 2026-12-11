"""Week 4 Activity: Limit cycles and the Hopf bifurcation
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
Two matched versions exist (*_complete.py answer key, *_student.py fill-in);
identical once you complete the blanks. The two equations of motion are in the
functions vdp_eom and hopf_polar_eom near the top. Figures use daley_style.py.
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
def vdp_eom(t, x, mu):
    """van der Pol oscillator:  x'' - mu*(1 - x^2)*x' + x = 0,  state x = [x; x']."""
    # >>> FILL IN (return [x', x''])
    raise NotImplementedError("FILL IN: return [x', x'']. Replace this line with your code.")


def hopf_polar_eom(t, s, mu, omega):
    """Supercritical Hopf normal form in polar coordinates:
    r' = mu*r - r^3,  theta' = omega       (state s = [r; theta])."""
    # >>> FILL IN (return [r', theta'])
    raise NotImplementedError("FILL IN: return [r', theta']. Replace this line with your code.")


# %% Step 1: van der Pol limit cycle for three values of mu (phase portraits)
# Do: fill in vdp_eom (in the Setup cell), then run; add other values to mus and rerun.
# Look for: read the x axis of each panel. What is the amplitude in x, and does it change much with mu?
# How does the shape of the loop change as mu grows?
mus = [0.1, 1, 5]
fig, axes = plt.subplots(1, 3, num="van der Pol limit cycle", figsize=(11, 3.6))
for mu, ax in zip(mus, axes):
    s = solve_ivp(lambda t, x: vdp_eom(t, x, mu), [0, 40], [2, 0],
                  t_eval=np.linspace(0, 40, 3000), rtol=1e-7, atol=1e-9)
    ax.plot(s.y[0], s.y[1], "-", color=NAVY, lw=1.3)
    ax.set_xlabel("x")
    ax.set_ylabel("dx/dt")
    ax.set_title(r"$\mu$ = %.1f" % mu)
    ax.axis("tight")
fig.suptitle(r"van der Pol: the relaxation oscillation grows as $\mu$ increases")
fig.tight_layout()

# %% Step 2: the same oscillator as states over time (relaxation shape at large mu)
# Do: run; nothing to fill in.
# Look for: which parts of the cycle are slow and which are fast, and where does dx/dt spike?
# x drifts slowly along one branch of the cycle, then switches fast to the other,
# so x(t) is a sawtooth-like wave. The velocity dx/dt is near zero on the slow
# branches and spikes at each switch: that trace is the spiking-like rhythm.
s = solve_ivp(lambda t, x: vdp_eom(t, x, 5), [0, 40], [2, 0],
              t_eval=np.linspace(0, 40, 3000), rtol=1e-7, atol=1e-9)
fig, (ax1, ax2) = plt.subplots(2, 1, num="van der Pol state over time", figsize=(7.5, 6), sharex=True)
ax1.plot(s.t, s.y[0], "-", color=NAVY, lw=1.5)
ax1.set_ylabel("x")
ax1.set_title(r"$\mu$ = 5: x builds up slowly along each branch, then switches fast")
ax2.plot(s.t, s.y[1], "-", color=NAVY, lw=1.5)
ax2.set_xlabel("time")
ax2.set_ylabel("dx/dt")
ax2.set_title("the velocity spikes at each switch (a spiking-like rhythm)")
fig.tight_layout()

# %% Step 3: supercritical Hopf normal form, swept through the bifurcation
# Do: fill in hopf_polar_eom (in the Setup cell), then run.
# Look for: at which mu do the inside and outside starts end on the same circle, and what is its radius?
# Polar form:  r' = mu*r - r^3,  theta' = omega. For mu > 0 a limit cycle of
# radius sqrt(mu) is born. Integrate in (r,theta), then plot in x-y.
omega = 1.0
muvals = [-0.5, 0, 0.25, 1.0]
fig, axes = plt.subplots(2, 2, num="Hopf bifurcation", figsize=(8, 7))
for mu, ax in zip(muvals, axes.ravel()):
    for r0 in (0.05, 1.5):                      # start inside and outside the cycle
        s = solve_ivp(lambda t, y: hopf_polar_eom(t, y, mu, omega), [0, 40], [r0, 0],
                      t_eval=np.linspace(0, 40, 4000), rtol=1e-7, atol=1e-9)
        ax.plot(s.y[0] * np.cos(s.y[1]), s.y[0] * np.sin(s.y[1]), "-", color=NAVY, lw=1.1)
    ax.set_aspect("equal")
    ax.set_xlabel("x")
    ax.set_ylabel("y")
    ax.set_title(r"$\mu$ = %.2f" % mu)
fig.suptitle(r"Supercritical Hopf: a limit cycle of radius $\sqrt{\mu}$ is born at $\mu$ = 0")
fig.tight_layout()

# %% Step 4: the amplitude r(t) as a state over time (convergence to sqrt(mu))
# Do: run; then set mu = 0.25 and rerun.
# Look for: does r reach the dotted line sooner or later when mu is smaller?
mu = 1
fig, ax = plt.subplots(num="Hopf amplitude over time")
for r0 in (0.05, 1.5):
    s = solve_ivp(lambda t, y: hopf_polar_eom(t, y, mu, omega), [0, 12], [r0, 0],
                  t_eval=np.linspace(0, 12, 1500), rtol=1e-7, atol=1e-9)
    ax.plot(s.t, s.y[0], "-", color=NAVY, lw=1.5)
ax.axhline(np.sqrt(mu), ls=":", color=GREY, lw=1.2)   # limit-cycle radius (informative level)
ax.set_xlabel("time")
ax.set_ylabel("amplitude r")
ax.set_ylim(0, 1.6)
ax.set_title(r"Amplitude converges to $\sqrt{\mu}$ from inside and outside the cycle")

# %% Step 5: the Hopf bifurcation diagram (steady amplitude versus mu)
# Do: run; nothing to fill in. Each mu is simulated from r0 = 1.5 out to t = 200.
# Look for: do the simulated amplitudes fall on the stable branches? Why does the point at mu = 0 sit above zero?
# The steady states of r' = mu*r - r^3 are r = 0 and r = sqrt(mu). The branch r = 0 is
# stable for mu < 0 and unstable for mu > 0; the branch r = sqrt(mu) (the limit cycle)
# exists and is stable for mu > 0.
mugrid = np.arange(-10, 21) / 20       # mu from -0.5 to 1 in steps of 0.05
rss = np.zeros(len(mugrid))
for i, mu in enumerate(mugrid):
    s = solve_ivp(lambda t, y: hopf_polar_eom(t, y, mu, omega), [0, 200], [1.5, 0],
                  rtol=1e-7, atol=1e-9)
    rss[i] = abs(s.y[0, -1])           # amplitude reached at t = 200
muS = np.linspace(0, 1, 201)
fig, ax = plt.subplots(num="Hopf bifurcation diagram")
h1, = ax.plot([-0.5, 0], [0, 0], "-", color=NAVY, lw=2.4)          # r = 0, stable for mu < 0
ax.plot(muS, np.sqrt(muS), "-", color=NAVY, lw=2.4)                # r = sqrt(mu), stable for mu > 0
h2, = ax.plot([0, 1], [0, 0], ":", color=GREY, lw=1.4)             # r = 0, unstable for mu > 0
h3, = ax.plot(mugrid, rss, "o", color=MAGENTA, mfc=MAGENTA, ms=5)
ax.set_xlabel(r"$\mu$")
ax.set_ylabel("steady amplitude r")
ax.set_xlim(-0.55, 1.05)
ax.set_ylim(-0.05, 1.1)
ax.set_title(r"Hopf bifurcation diagram: the steady amplitude grows as $\sqrt{\mu}$")
ax.legend([h1, h2, h3], ["stable (theory)", "unstable (theory)", "simulation (t = 200)"], loc="upper left")
print("Steady amplitude r at t = 200 (theory: 0 for mu <= 0, sqrt(mu) for mu > 0)")
for mu in muvals:
    print("  mu = %5.2f:  r = %.4f   theory %.4f" % (mu, rss[np.abs(mugrid - mu) < 1e-12][0], np.sqrt(max(mu, 0))))

finish("w04_limit_cycles_hopf")
