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
from daley_style import apply_style, finish, NAVY, MAGENTA, GREY
apply_style()

# %% Step 1: What does a 2x2 matrix do to space?
# Do: define A and run; then try a matrix of your own (a rotation, a shear, a reflection).
# Look for: which edge of the square keeps its direction, and how much is it stretched?
# A matrix is a linear transformation. Predict what this matrix does to the
# unit square, then check.
# >>> FILL IN (define a 2x2 matrix A (try [[2,1],[0,1]], or invent your own))
raise NotImplementedError('FILL IN: define a 2x2 matrix A (try [[2,1],[0,1]], or invent your own). Replace this line with your code.')
unitsq = np.array([[0, 1, 1, 0, 0], [0, 0, 1, 1, 0]], float)   # unit-square corners, closed loop
mapped = A @ unitsq
fig, ax = plt.subplots(num="Step 1: a matrix is a transformation")
ax.plot(unitsq[0], unitsq[1], "-o", color=NAVY, lw=1.6, label="unit square")
ax.plot(mapped[0], mapped[1], "--s", color=MAGENTA, lw=1.6, label="A @ square")
ax.set_aspect("equal")
ax.set_xlabel("x")
ax.set_ylabel("y")
ax.set_title("A 2x2 matrix maps the unit square to a parallelogram")
ax.legend(loc="best")

# %% Step 2: Eigen-decomposition of a joint-space inertia matrix
# Do: write M11, M12 and M22 from the formulas below and assemble M; run; then change q2 and rerun.
# Look for: how many times larger is the larger eigenvalue? Which joint dominates the direction of least inertia?
# Two-link planar arm. The configuration-space inertia (mass) matrix M(q)
# says how hard it is to accelerate each joint in a given posture.
# Link masses m1, m2; upper-arm length l1; joint-to-center-of-mass distances
# lc1, lc2; link inertias about their centers of mass I1, I2; elbow angle q2:
#   M11 = I1 + I2 + m1*lc1^2 + m2*(l1^2 + lc2^2 + 2*l1*lc2*cos(q2))
#   M12 = M21 = I2 + m2*(lc2^2 + l1*lc2*cos(q2))
#   M22 = I2 + m2*lc2^2
m1, m2, l1, lc1, lc2, I1, I2 = 2, 1, 0.4, 0.2, 0.2, 0.03, 0.01
q2 = np.pi / 3    # elbow angle sets the posture
# >>> FILL IN (write M11, M12 and M22 from the three formulas above, then the symmetric 2x2 matrix M (M12 on both off-diagonals))
raise NotImplementedError('FILL IN: write M11, M12 and M22 from the three formulas above, then the symmetric 2x2 matrix M (M12 on both off-diagonals). Replace this line with your code.')
evals, V = np.linalg.eigh(M)   # eigh: symmetric matrix, eigenvalues in ascending order
print("Inertia eigenvalues: %.4f, %.4f" % (evals[0], evals[1]))
print("Eigenvectors (columns) are the joint-space directions of least/most inertia:")
for row in V:
    print("  %8.4f  %8.4f" % tuple(row))       # one row of V per line
# The eigenvector with the smaller eigenvalue is the direction of least inertia.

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
