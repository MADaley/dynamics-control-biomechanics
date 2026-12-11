"""Week 6 Activity: State-space, controllability/observability, and LQR
Course: Mathematical & Computational Foundations for Dynamical Systems,
        Control & Biomechanics.
-------------------------------------------------------------------------
The MATLAB version uses the Control System Toolbox (ctrb, obsv, lqr). Python has
no such toolbox by default, so small stand-ins are provided near the top: ctrb
and obsv are one-liners, and lqr solves the continuous algebraic Riccati equation
with scipy (K = R^-1 B' P). We also build the controllability matrix by hand. The
closed-loop derivative is in the function ipend_closedloop. Figures use
daley_style.py. Two matched versions exist (*_complete.py / *_student.py).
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
from scipy.linalg import solve_continuous_are
from daley_style import apply_style, finish, SERIES_COLORS
apply_style()


# ---- helper for printing eigenvalues (same text in MATLAB and Python) ----
def eig_str(e):
    """Eigenvalues as text, sorted by real part (positive imaginary part first), 2 decimals."""
    e = np.asarray(e, dtype=complex).ravel()
    e = e[np.lexsort((-e.imag, e.real))]
    re = np.round(e.real, 2) + 0.0     # + 0.0 prints -0.00 as 0.00
    im = np.round(e.imag, 2) + 0.0
    parts = ["%.2f" % r if i == 0 else "%.2f%+.2fi" % (r, i) for r, i in zip(re, im)]
    return "[" + ", ".join(parts) + "]"


# ---- stand-ins for the Control System Toolbox (ctrb, obsv, lqr) ----
def ctrb(A, B):
    """Controllability matrix [B, A B, A^2 B, ...]."""
    A, B = np.atleast_2d(A), np.atleast_2d(B)
    cols = [B]
    for _ in range(1, A.shape[0]):
        cols.append(A @ cols[-1])
    return np.hstack(cols)


def obsv(A, C):
    """Observability matrix [C; C A; C A^2; ...]."""
    A, C = np.atleast_2d(A), np.atleast_2d(C)
    rows = [C]
    for _ in range(1, A.shape[0]):
        rows.append(rows[-1] @ A)
    return np.vstack(rows)


def lqr(A, B, Q, R):
    """Continuous-time LQR gain: solve the ARE, then K = R^-1 B' P."""
    A, B, Q, R = np.atleast_2d(A), np.atleast_2d(B), np.atleast_2d(Q), np.atleast_2d(R)
    P = solve_continuous_are(A, B, Q, R)
    return np.linalg.solve(R, B.T @ P)


# ===================== EQUATION OF MOTION (closed loop) =====================
def ipend_closedloop(t, x, Ap, Bp, K):
    """Inverted pendulum with LQR state feedback u = -K x:
    xdot = Ap x + Bp u = (Ap - Bp K) x."""
    return (Ap - Bp @ K) @ x


# %% Step 1: a 1-DOF muscle-driven joint as a state-space system (the EOM in matrix form)
# Do: fill in A, B, C and D so that xdot = A*x + B*u and y = C*x + D*u reproduce the joint equation.
# Look for: the printed open-loop poles. What do complex poles with a negative real part mean for the joint?
# J*thetadd + b*thetad + kstiff*theta = u   (u = muscle torque)
# state x = [theta; thetadot], output y = theta
J, b, kstiff = 0.05, 0.1, 2.0
# >>> FILL IN (A (2x2), B (2x1), C (1x2) and D for J*thetadd + b*thetad + kstiff*theta = u, with output y = theta)
raise NotImplementedError('FILL IN: A (2x2), B (2x1), C (1x2) and D for J*thetadd + b*thetad + kstiff*theta = u, with output y = theta. Replace this line with your code.')
print("Open-loop joint poles: %s" % eig_str(np.linalg.eigvals(A)))

# %% Step 2: controllability (by hand) and observability (for different sensors)
# Do: build the controllability matrix by hand; the loop then tests observability for three sensor sets.
# Look for: rank 2 means controllable (or observable). Then set kstiff = 0 in Step 1, rerun Steps 1 and 2,
# and compare velocity-only sensing.
# >>> FILL IN (Cc = [B, A@B] (np.hstack), then rank_ctrb = np.linalg.matrix_rank(Cc))
raise NotImplementedError('FILL IN: Cc = [B, A@B] (np.hstack), then rank_ctrb = np.linalg.matrix_rank(Cc). Replace this line with your code.')
print("Controllability rank = %d (ctrb rank = %d; need 2)"
      % (rank_ctrb, np.linalg.matrix_rank(ctrb(A, B))))
sensors = [np.array([[1, 0]]), np.array([[0, 1]]), np.eye(2)]
labels = ["angle only", "velocity only", "both"]
for Cs, lab in zip(sensors, labels):
    observable = np.linalg.matrix_rank(obsv(A, Cs)) == 2
    print("  sensor = %-13s -> observable? %d" % (lab, observable))

# %% Step 3: stabilize an inverted pendulum with LQR
# Do: for each Q, compute the LQR gain and simulate the closed loop; the plots are drawn for you.
# Then set R to 10 (R = np.array([[10.0]]), below Qset) and rerun the step.
# Look for: which Q settles fastest, which needs the most torque, and why the heavy velocity weight
# (Q = diag([1 100])) returns slowly. What does the larger R change, and why?
# Linearized equation of motion about upright:  thetadd = (g/L)*theta + u/(m*L^2)
# (open-loop unstable). As a state-space model:
g, L, mp = 9.81, 1.0, 1.0
Ap = np.array([[0, 1], [g / L, 0]])
Bp = np.array([[0], [1 / (mp * L**2)]])
print("Inverted-pendulum open-loop poles: %s (one is unstable)" % eig_str(np.linalg.eigvals(Ap)))
Qset = [np.diag([1, 1]), np.diag([100, 1]), np.diag([1, 100])]
R = np.array([[1.0]])
x0 = np.array([0.3, 0.0])
tspan = [0, 4]
teval = np.linspace(0, 4, 400)
ls = ["-", "--", "-."]
names = []
fig, (axth, axu) = plt.subplots(2, 1, num="LQR-stabilized inverted pendulum", sharex=True)
for i, Q in enumerate(Qset):
    # >>> FILL IN (K = lqr(Ap, Bp, Q, R); then s = solve_ivp of ipend_closedloop over tspan from x0, t_eval=teval)
    raise NotImplementedError('FILL IN: K = lqr(Ap, Bp, Q, R); then s = solve_ivp of ipend_closedloop over tspan from x0, t_eval=teval. Replace this line with your code.')
    X = s.y.T
    u = -(K @ X.T).ravel()                         # control torque along the trajectory
    names.append("Q=diag(%s)" % np.array2string(np.diag(Q), separator=" "))
    axth.plot(s.t, X[:, 0], ls[i], color=SERIES_COLORS[i], lw=1.4)
    axu.plot(s.t, u, ls[i], color=SERIES_COLORS[i], lw=1.4)
axth.set_ylabel(r"$\theta$ (rad)")
axth.set_title("State: a heavy angle weight returns fastest; a heavy velocity weight, slowest")
axth.legend(names, loc="best")
axu.set_xlabel("time (s)")
axu.set_ylabel("control torque u")
axu.set_title("Input: the heavy angle weight requires the most torque")
fig.tight_layout()

finish("w06_statespace_lqr")
