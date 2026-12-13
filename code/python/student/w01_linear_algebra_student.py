"""Week 1 Activity: Linear algebra you can see (eigenvectors and the SVD)
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
HOW TO USE THIS SCRIPT
  Work through it one cell at a time. In VS Code, Spyder, or a Jupyter kernel a
  "# %%" line starts a cell you can run on its own (Shift+Enter). Read the
  comment, run the cell, and look at the figure before moving on. You can also
  run the whole file at once:  python w01_linear_algebra.py
  Two versions of this file exist and are identical once completed:
    *_complete.py : every step filled in (answer key / reference).
    *_student.py  : the same steps with key lines left blank to write yourself.
  The student version will error until you fill in each blank.
  Figures use the lab house style via daley_style.py (kept one folder up).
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


def eig_text(lam):
    """Eigenvalues as text, sorted by real part, then by decreasing imaginary part.
    Parts smaller than 1e-12 print as zero, so rounding error does not show as -0.0000."""
    parts = []
    for z in sorted(np.asarray(lam, dtype=complex),
                    key=lambda z: (0.0 if abs(z.real) < 1e-12 else z.real, 0.0 if abs(z.imag) < 1e-12 else -z.imag)):
        re = 0.0 if abs(z.real) < 1e-12 else z.real
        im = 0.0 if abs(z.imag) < 1e-12 else z.imag
        parts.append("%.4f" % re if im == 0 else "%.4f %s %.4fi" % (re, "+" if im > 0 else "-", abs(im)))
    return ", ".join(parts)


def inertia_matrix(q2, p):
    """Joint-space inertia matrix of the two-link planar arm at elbow angle q2 (formulas in Step 2)."""
    M11 = p["I1"] + p["I2"] + p["m1"] * p["lc1"]**2 + p["m2"] * (p["l1"]**2 + p["lc2"]**2 + 2 * p["l1"] * p["lc2"] * np.cos(q2))
    M12 = p["I2"] + p["m2"] * (p["lc2"]**2 + p["l1"] * p["lc2"] * np.cos(q2))
    M22 = p["I2"] + p["m2"] * p["lc2"]**2
    return np.array([[M11, M12], [M12, M22]])


def arm_points(q, p):
    """Shoulder, elbow and hand positions (columns) of the arm at joint angles q = [q1, q2]."""
    elbow = p["l1"] * np.array([np.cos(q[0]), np.sin(q[0])])
    hand = elbow + p["l2"] * np.array([np.cos(q[0] + q[1]), np.sin(q[0] + q[1])])
    return np.column_stack([[0.0, 0.0], elbow, hand])

# %% Step 1: Eigenvectors you can see
# Do: fill in the eigendecomposition and run; then add a matrix of your own to the list and rerun.
# Look for: which directions stay on their own line in each panel, and why does the pendulum matrix have none?
# A 2x2 matrix maps the ring of unit vectors (the unit circle) to an ellipse.
# An eigenvector v keeps its direction, A @ v = lambda*v, so its line through
# the origin maps onto itself; the straight lines mark the real eigenvector
# directions. Three matrices: a shear, a symmetric matrix, and the matrix of
# the small-angle pendulum from Module 0, [[0, 1], [-g/L, 0]] with g = 9.81 m/s^2
# and L = 1 m.
g, L = 9.81, 1.0
mats = [np.array([[1.0, 1.0], [0.0, 1.0]]), np.array([[2.0, 1.0], [1.0, 2.0]]),
        np.array([[0.0, 1.0], [-g / L, 0.0]])]
names = ["shear", "symmetric", "pendulum"]
ang = np.linspace(0, 2 * np.pi, 121)
ring = np.vstack([np.cos(ang), np.sin(ang)])          # unit vectors around the circle
fig, axs = plt.subplots(1, 3, num="Step 1: eigenvectors you can see", figsize=(11, 4))
for k, A in enumerate(mats):
    # >>> FILL IN (lam, V = np.linalg.eig(A), the eigenvalues and the eigenvectors (columns of V))
    raise NotImplementedError('FILL IN: lam, V = np.linalg.eig(A), the eigenvalues and the eigenvectors (columns of V). Replace this line with your code.')
    print("%-9s eigenvalues: %s" % (names[k], eig_text(lam)))
    img = A @ ring                                    # the image of the circle
    r = 1.15 * np.max(np.abs(img))                    # axis half-width
    ax = axs[k]
    ax.plot(ring[0], ring[1], "-", color=NAVY, lw=1.4, label="unit circle")
    ax.plot(img[0], img[1], "-", color=MAGENTA, lw=2.2, label="A @ circle")
    for j in np.flatnonzero(np.abs(np.imag(lam)) < 1e-12):   # real eigenvectors only
        v = np.real(V[:, j]) / np.linalg.norm(V[:, j])
        ax.plot([-r * v[0], r * v[0]], [-r * v[1], r * v[1]], "-", color=TEAL, lw=1.0,
                label="eigenvector line" if j == 0 else None)
    ax.set_aspect("equal")
    ax.set_xlim(-r, r)
    ax.set_ylim(-r, r)
    ax.set_xlabel("x")
    ax.set_ylabel("y")
    ax.set_title(names[k])
    if k == 0:
        ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.2))
fig.tight_layout()

# %% Step 2: The eigenvectors of a two-link arm's inertia matrix, as motions
# Do: fill in the eigendecomposition of M and the joint-angle step along each eigenvector; run; then change q2 and rerun.
# Look for: which eigenvector moves mainly the forearm, and which swings the whole arm about the shoulder?
# Two-link planar arm. The joint-space inertia matrix M(q) sets the torques
# needed to accelerate the joints in a given posture, tau = M(q) @ qddot. It is
# given in the Setup cell as the function inertia_matrix:
#   M11 = I1 + I2 + m1*lc1^2 + m2*(l1^2 + lc2^2 + 2*l1*lc2*cos(q2))
#   M12 = M21 = I2 + m2*(lc2^2 + l1*lc2*cos(q2))
#   M22 = I2 + m2*lc2^2
# Link masses m1, m2; link lengths l1, l2; joint-to-center-of-mass distances
# lc1, lc2; link inertias about their centers of mass I1, I2.
p = dict(m1=2, m2=1, l1=0.4, l2=0.4, lc1=0.2, lc2=0.2, I1=0.03, I2=0.01)
q = np.array([np.pi / 6, np.pi / 3])   # posture: shoulder angle q1 and elbow angle q2 (rad); M depends on q2 only
M = inertia_matrix(q[1], p)
step = 0.3                             # length of the joint-angle step along each eigenvector (rad)
# >>> FILL IN (evals, V = np.linalg.eigh(M) (eigh: symmetric matrix, eigenvalues in ascending order); dq = step times V, so that column i of dq is the joint-angle step along eigenvector i)
raise NotImplementedError('FILL IN: evals, V = np.linalg.eigh(M) (eigh: symmetric matrix, eigenvalues in ascending order); dq = step times V, so that column i of dq is the joint-angle step along eigenvector i. Replace this line with your code.')
print("Inertia eigenvalues: %.4f, %.4f" % (evals[0], evals[1]))
print("Eigenvectors (columns) are the joint-space directions of least/most inertia:")
for row in V:
    print("  %8.4f  %8.4f" % tuple(row))       # one row of V per line
fig, axs = plt.subplots(1, 2, num="Step 2: eigenvector motions of the arm", figsize=(9, 4))
for i, ax in enumerate(axs):
    P0, Pp, Pm = arm_points(q, p), arm_points(q + dq[:, i], p), arm_points(q - dq[:, i], p)
    ax.plot(Pp[0], Pp[1], "-o", color=MAGENTA, lw=1.4, ms=4, label="q + step v")
    ax.plot(Pm[0], Pm[1], "-o", color=TEAL, lw=1.4, ms=4, label="q - step v")
    ax.plot(P0[0], P0[1], "-o", color=NAVY, lw=3.0, mfc=NAVY, label="posture q")
    ax.set_aspect("equal")
    ax.set_xlim(-0.2, 0.75)
    ax.set_ylim(-0.1, 0.75)
    ax.set_xlabel("x (m)")
    ax.set_ylabel("y (m)")
    ax.set_title("Eigenvector %d: inertia %.3f kg m$^2$" % (i + 1, evals[i]))
    if i == 0:
        ax.legend(loc="upper left")
fig.tight_layout()

# %% Step 3: The SVD finds movement primitives (muscle synergies) in data
# Do: center the data (given), fill in the SVD and the variance fractions, and run.
# Look for: how many components reach the 95 percent line? Does that match the 2 synergies we built in?
# Build a synthetic EMG data set: T time samples by M muscles, generated from
# just 2 underlying synergies plus noise. The SVD should reveal that the data
# are essentially 2-dimensional.
rng = np.random.RandomState(5489)     # Mersenne Twister in the state MATLAB's rng(0) uses: the same random stream as the MATLAB version
T, nMus = 200, 8
t = np.linspace(0, 1, T)
C = np.column_stack([np.exp(-((t - 0.30) / 0.10)**2),
                     np.exp(-((t - 0.60) / 0.15)**2)])          # T x 2 activation profiles
W = np.array([[0.9, 0.1], [0.8, 0.2], [0.6, 0.3], [0.2, 0.7],
              [0.1, 0.9], [0.3, 0.8], [0.7, 0.4], [0.5, 0.5]]).T   # 2 x 8 weights
noise = 0.03 * np.sqrt(12) * (rng.random_sample((T, nMus)) - 0.5)   # uniform noise with s.d. 0.03
Dmat = C @ W + noise                                            # T x 8 data matrix
Dc = Dmat - Dmat.mean(axis=0)          # subtract each channel's mean: the squared singular values are then variances
# >>> FILL IN (U, sv, Vt = economy SVD of the centered data Dc (full_matrices=False; sv holds the singular values); varExpl = each sv squared divided by the sum of all sv squared)
raise NotImplementedError('FILL IN: U, sv, Vt = economy SVD of the centered data Dc (full_matrices=False; sv holds the singular values); varExpl = each sv squared divided by the sum of all sv squared. Replace this line with your code.')
cumExpl = np.cumsum(varExpl)                       # cumulative fraction of variance
n95 = int(np.argmax(cumExpl >= 0.95)) + 1          # fewest components that reach 95 percent
comp = np.arange(1, len(varExpl) + 1)
fig, (ax1, ax2) = plt.subplots(1, 2, num="Step 3: SVD of movement data", figsize=(9, 4))
ax1.bar(comp, varExpl, color=NAVY, edgecolor="none")
ax1.set_xticks(comp)
ax1.set_xlabel("component")
ax1.set_ylabel("fraction of variance")
ax1.set_title("How many synergies?")
ax2.plot(comp, cumExpl, "-o", color=NAVY, lw=1.6, mfc=NAVY)
ax2.axhline(0.95, ls=":", color=GREY, lw=1.2)      # 95 percent of the variance
ax2.text(0.6, 0.95, "95%", color=GREY, ha="left", va="bottom")
ax2.set_xlim(0.5, len(varExpl) + 0.5)
ax2.set_xticks(comp)
ax2.set_ylim(0, 1.02)
ax2.set_xlabel("number of components")
ax2.set_ylabel("cumulative fraction of variance")
ax2.set_title("Two components account for most of the variance")
fig.tight_layout()
print("Variance explained, first three components: %.2f  %.2f  %.2f" % tuple(varExpl[:3]))
print("Components needed to reach 95 percent of the variance: %d (cumulative %.2f)" % (n95, cumExpl[n95 - 1]))

finish("w01_linear_algebra")
