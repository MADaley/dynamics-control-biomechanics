| Module | Topic and goal |
|---|---|
| 0 | **[Getting Started: State, Vectors and the Pendulum](modules/00-getting-started.qmd)**<br>Describe the motion of a pendulum by its state, and use vectors and matrices in code to compute and draw it. |
| 1 | **[Linear Algebra Essentials](modules/01-linear-algebra.qmd)**<br>Build physical intuition for what eigenvalues, eigenvectors, and the SVD indicate about a mechanical system and about movement data. |
| 2 | **[Differential Equations and Numerical Integration](modules/02-differential-equations.qmd)**<br>Implement and compare integrators on one simple system, and identify when a numerical solution becomes unstable. |
| 3 | **[Dynamical Systems I: Phase-Plane Analysis](modules/03-phase-plane.qmd)**<br>Plot phase portraits for a gravity-loaded pendulum and learn to interpret them. |
| 4 | **[Dynamical Systems II: Limit Cycles and the Hopf Bifurcation](modules/04-limit-cycles-hopf.qmd)**<br>Create a limit cycle from a Hopf bifurcation in your own code. |
| 5 | **[Biomechanical Templates: Passive Walking and Spring-Mass Running](modules/05-gait-templates.qmd)**<br>Simulate two reduced gait templates and analyze a stride as a limit cycle. |
| 6 | **[State-Space Representation and Feedback Control](modules/06-state-space-feedback.qmd)**<br>Convert a biomechanical ODE to state-space form, test which states are observable from different sensors, and stabilize an inverted pendulum. |
| 7 | **[Coupled Oscillators and Central Pattern Generators](modules/07-oscillators-cpgs.qmd)**<br>Build a CPG step by step and produce a two-leg rhythm. |
| 8 | **[Sensorimotor Feedback Control of Balance](modules/08-balance-feedback.qmd)**<br>Reproduce a postural muscle response with a simple feedback model, then identify synergies in the output. |
| 9 | **[Optimal Control and the Cost of Movement](modules/09-optimal-control.qmd)**<br>Solve a trajectory-optimization problem by single shooting, using the ready-made IMSI activity. |
| 10 | **[Capstone: Integrating Mechanics and Control](modules/10-capstone.qmd)**<br>Present a comparison of feedforward, feedback, and combined control on the shared pendulum model $J\ddot{\theta} = -mgL\sin\theta - b\dot{\theta} + T(t)$, varying mass, length, and damping to test robustness to changing mechanical properties. |

: The modules in order. Each module uses the material of the modules before it. {.striped .course-map}
