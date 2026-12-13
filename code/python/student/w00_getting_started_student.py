"""Week 0 Activity: Getting started (vectors, matrices and the state of a pendulum)
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
HOW TO USE THIS SCRIPT
  Work through it one cell at a time. In VS Code, Spyder, or a Jupyter kernel a
  "# %%" line starts a cell you can run on its own (Shift+Enter). Read the
  comment, run the cell, and look at the figure before moving on. You can also
  run the whole file at once:  python w00_getting_started.py
  Two versions of this file exist and are identical once completed:
    *_complete.py : every step filled in (answer key / reference).
    *_student.py  : the same steps with key lines left blank to write yourself.
  The student version will error until you fill in each blank.
  Figures use the lab house style via daley_style.py (kept one folder up).
-------------------------------------------------------------------------
"""
# %% Setup: imports and figure style
# Run this cell first (Shift+Enter).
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
from daley_style import apply_style, finish, NAVY, MAGENTA, ORANGE, GREY
apply_style()

# %% Step 1: Vectors and a 2x2 matrix in code
# Do: define A and run; then try a matrix of your own (a rotation, a shear, a reflection).
# Look for: which edge of the square keeps its direction, and how much is it stretched?
# A column vector is a list of numbers, here a point in the plane. A 2x2
# matrix maps every such vector to another one, and the columns of the matrix
# are where the two basis vectors e1 and e2 land. Predict what this matrix
# does to the unit square, then check.
e1 = np.array([1.0, 0.0])
e2 = np.array([0.0, 1.0])               # the two basis vectors
# >>> FILL IN (define a 2x2 matrix A (try [[2,1],[0,1]], or invent your own))
raise NotImplementedError('FILL IN: define a 2x2 matrix A (try [[2,1],[0,1]], or invent your own). Replace this line with your code.')
print("A*e1 = (%g, %g) and A*e2 = (%g, %g): the columns of A" % (*(A @ e1), *(A @ e2)))
unitsq = np.array([[0, 1, 1, 0, 0], [0, 0, 1, 1, 0]], float)   # unit-square corners, closed loop, one point per column
mapped = A @ unitsq                    # one matrix product maps every corner at once
fig, ax = plt.subplots(num="Step 1: a matrix is a transformation")
ax.plot(unitsq[0], unitsq[1], "-o", color=NAVY, lw=1.6, label="unit square")
ax.plot(mapped[0], mapped[1], "--s", color=MAGENTA, lw=1.6, label="A @ square")
ax.set_aspect("equal")
ax.set_xlabel("x")
ax.set_ylabel("y")
ax.set_title("A 2x2 matrix maps the unit square to a parallelogram")
ax.legend(loc="best")

# %% Step 2: A rotation matrix places the pendulum
# Do: write the rotation matrix and the bob position; run; then change L and rerun.
# Look for: where is the bob at 30 degrees, and on what curve do all the bob positions lie?
# The pendulum hangs from a pivot at the origin. Hanging straight down, the
# bob is at [0, -L]. The angle theta is measured from the hanging position,
# counterclockwise positive, and rotating [0, -L] by theta gives the bob:
#   p = R(theta) @ [0, -L],   R(theta) = [[cos(theta), -sin(theta)], [sin(theta), cos(theta)]].
L = 1.0                                 # rod length (m)
angDeg = np.array([-60, -30, 0, 30, 60])   # angles to draw (deg)
bob = np.zeros((2, len(angDeg)))        # one bob position per column
for i in range(len(angDeg)):
    th = angDeg[i] * np.pi / 180        # degrees to radians
    # >>> FILL IN (R = the rotation matrix for the angle th (formula above); bob[:, i] = R times the hanging position [0, -L])
    raise NotImplementedError('FILL IN: R = the rotation matrix for the angle th (formula above); bob[:, i] = R times the hanging position [0, -L]. Replace this line with your code.')
print("Bob at theta = 30 deg: x = %.3f m, y = %.3f m" % tuple(bob[:, angDeg == 30].ravel()))
fig, ax = plt.subplots(num="Step 2: a rotation places the pendulum")
for i in range(len(angDeg)):
    ax.plot([0, bob[0, i]], [0, bob[1, i]], "-", color=NAVY, lw=1.6)   # the rod
    ax.text(1.15 * bob[0, i], 1.15 * bob[1, i], "%d deg" % angDeg[i], color=GREY, ha="center")
ax.plot(bob[0], bob[1], "o", color=NAVY, mfc=ORANGE, ms=10)
ax.plot(0, 0, "o", color=NAVY, mfc=NAVY, ms=5)                         # the pivot
ax.set_aspect("equal")
ax.set_xlim(-1.3 * L, 1.3 * L)
ax.set_ylim(-1.3 * L, 0.2 * L)
ax.set_xlabel("x (m)")
ax.set_ylabel("y (m)")
ax.set_title(r"The bob is at R($\theta$) [0; -L]")

# %% Step 3: The arrow at every state of the small-angle pendulum
# Do: write the matrix A of the small-angle pendulum and the arrows at all the grid states; run.
# Look for: in which direction do the arrows circulate, and does the closed-form swing follow them?
# The state of the pendulum is x = [theta, omega]: the angle (rad) and the
# angular velocity (rad/s). For small angles sin(theta) is close to theta, and
#   theta' = omega,   omega' = -(g/L)*theta,   that is   x' = A @ x,   A = [[0, 1], [-g/L, 0]].
# Each state has one arrow x' = A @ x: the direction and the speed of the motion there.
g = 9.81                                # gravitational acceleration (m/s^2)
TH, OM = np.meshgrid(np.linspace(-0.6, 0.6, 13), np.linspace(-2, 2, 13))   # a grid of states
X = np.vstack([TH.ravel(), OM.ravel()])   # one state per column
# >>> FILL IN (A = the matrix of the small-angle pendulum (formula above); dX = A times all the states in X at once (one product))
raise NotImplementedError('FILL IN: A = the matrix of the small-angle pendulum (formula above); dX = A times all the states in X at once (one product). Replace this line with your code.')
x0 = np.array([0.2, 0.0])               # one state: tilted 0.2 rad, at rest
print("Arrow at theta = %.1f rad, omega = %.1f rad/s: (%.3f, %.3f)" % (*x0, *(A @ x0)))
w = np.sqrt(g / L)                      # small-angle frequency (rad/s)
print("Small-angle frequency sqrt(g/L) = %.3f rad/s, period 2*pi/sqrt(g/L) = %.3f s" % (w, 2 * np.pi / w))
# The swing released from rest at theta0 has a closed form (no integrator needed):
#   theta(t) = theta0*cos(w*t),   omega(t) = -theta0*w*sin(w*t).
theta0 = 0.4
t = np.linspace(0, 4, 401)
thT = theta0 * np.cos(w * t)
omT = -theta0 * w * np.sin(w * t)
fig = plt.figure(num="Step 3: the arrow at every state", figsize=(9, 4))
gs = fig.add_gridspec(2, 2)
ax = fig.add_subplot(gs[:, 0])
ax.quiver(TH, OM, dX[0].reshape(TH.shape), dX[1].reshape(TH.shape), color=GREY, angles="xy")
ax.plot(thT, omT, "-", color=NAVY, lw=1.8)
ax.plot(theta0, 0, "o", color=NAVY, mfc=ORANGE, ms=8)                 # release state
ax.set_xlim(-0.7, 0.7)
ax.set_ylim(-2.3, 2.3)
ax.set_xlabel(r"$\theta$ (rad)")
ax.set_ylabel(r"$\omega$ (rad/s)")
ax.set_title("Arrows A x and the swing from rest")
a1 = fig.add_subplot(gs[0, 1])
a1.plot(t, thT, "-", color=NAVY, lw=1.5)
a1.set_ylabel(r"$\theta$ (rad)")
a1.set_title("States over time")
a2 = fig.add_subplot(gs[1, 1], sharex=a1)
a2.plot(t, omT, "-", color=MAGENTA, lw=1.5)
a2.set_xlabel("time (s)")
a2.set_ylabel(r"$\omega$ (rad/s)")
fig.tight_layout()

finish("w00_getting_started")
