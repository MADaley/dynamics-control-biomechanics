<details class="faq">
<summary>What does &quot;dynamics&quot; mean, and what is a state variable?</summary>

Dynamics is the way the condition of a system changes over time. A differential equation is the rule for that change: given the condition now, it gives the rate of change, and therefore the condition a moment later. The state variables are the smallest set of quantities needed at one instant to predict the next.

A mechanical system needs a position and a velocity for each degree of freedom (each independent way it can move), because Newton's law $F = ma$ sets the acceleration, and position alone is the same for a body at rest and a body passing through. A pendulum has two states, angle $\theta$ and angular velocity $\dot{\theta}$, and a rigid body moving in a plane has six. Parameters such as mass or pendulum length are constants of the model, and the states change during the simulation.

</details>

<details class="faq">
<summary>How do I read a first-order rate equation, such as exponential decay?</summary>

A first-order rate equation gives the rate of change of one quantity as a function of its current value, and each term on the right-hand side is one process that adds to or removes from that quantity. In exponential decay, $\dot{N} = -rN$, the amount $N$ (a drug in plasma, for example) is lost at a rate proportional to the amount present. The minus sign means that $N$ declines, the decline slows as $N$ shrinks, and the solution is $N(t) = N_0 e^{-rt}$, where $N_0$ is the starting amount and $1/r$ is the time constant.

Longer equations are read the same way. For a cell population with a division term and a death term, the population grows when $\dot{N}$ is positive, declines when $\dot{N}$ is negative, and is at equilibrium when $\dot{N} = 0$.

</details>

<details class="faq">
<summary>How does a second-order equation of motion become the first-order form $\dot{x} = Ax$?</summary>

Collect the position and the velocity in a state vector and write one first-order equation for each entry. For a damped pendulum, $\ddot{\theta} = -(g/L)\sin\theta - b\dot{\theta}$, with gravitational acceleration $g$, length $L$ and damping coefficient $b$, the state vector is $x = [\theta, \dot{\theta}]$ and its derivative is $\dot{x} = [\dot{\theta}, \ddot{\theta}]$. The first equation is a definition (the rate of change of the angle is the angular velocity) and the second is the physics. Numerical integrators work on this first-order form.

The matrix form requires a linear system. With the small-angle approximation $\sin\theta \approx \theta$, the derivative equals a matrix $A$ times the state, where $A$ has first row $[0, 1]$ and second row $[-g/L, -b]$. $A$ maps the current state to its rate of change, so $Ax$ is the arrow at the point $x$ in a plot of $\dot{\theta}$ against $\theta$.

</details>

<details class="faq">
<summary>What are the limits of the small-angle approximation?</summary>

The small-angle approximation replaces $\sin\theta$ with $\theta$ (in radians), and its error grows smoothly with the angle, so the limit depends on the accuracy you need. The relative error is about 0.5 percent at 10 degrees and about 2 percent at 20 degrees; the companion approximation $\cos\theta \approx 1$ has an error of about 1.5 percent at 10 degrees. Beyond the range you can accept, integrate the full nonlinear equation numerically.

The approximation is needed because the equations of a linear system contain only terms proportional to the states and inputs. Sines, cosines, products and powers of the states make an equation nonlinear. Geometrically, a pendulum bob near the bottom of its arc moves almost entirely sideways, and the approximation treats that short arc as a straight line.

</details>

<details class="faq">
<summary>How do I choose between forward Euler and a Runge-Kutta method such as RK4?</summary>

A Runge-Kutta method such as RK4 reaches a given accuracy with less computation than forward Euler, so it is the usual choice; forward Euler is adequate only when the step size $h$ is small relative to the fastest change in the system. Forward Euler advances the state with the single slope at the start of the step, which treats the solution as a straight line across the step, and its global error is proportional to $h$. Classical RK4 combines four slope estimates from the start, the middle and the end of the step, which accounts for curvature. Its global error is proportional to $h^4$, so halving $h$ reduces the error by a factor of 16.

For an undamped oscillator, forward Euler adds energy at every step at any step size, so the simulated amplitude increases steadily.

</details>

<details class="faq">
<summary>How do I choose the step size, and how can I tell that a simulation is wrong?</summary>

Halve the step size $h$ and rerun: when the exact answer is unknown, the step is small enough once the two solutions agree to the accuracy you need.

Two warning signs come earlier. The first is a response that contradicts the physics: a damped spring-mass-damper must decay, so a simulated response that grows is a numerical artifact. For forward Euler on a linear system $\dot{x} = Ax$, the simulated response decays only when $h < h_{max}$, the smallest value of $-2\,\mathrm{Re}(\lambda)/|\lambda|^2$ over the eigenvalues $\lambda$ of $A$. In the course script `w02_integrators`, with damping ratio $\zeta = 0.2$, $h_{max}$ is 0.040 s. The second sign is a jagged curve from a system with smooth dynamics, usually clearest in the velocity trace. A decaying response is numerically stable, which is a weaker condition than accurate, so finish with the halving check.

</details>

<details class="faq">
<summary>What does an adaptive ODE solver such as `ode45` do, and where do the equations of motion go?</summary>

An adaptive solver sets each step size from an estimate of the local error: small steps where the solution curves sharply, large steps where it is smooth. MATLAB `ode45` computes each step with a fourth-order and a fifth-order Runge-Kutta formula, and the difference between the two results is the error estimate that sets whether the step is accepted and how large the next one is. `ode23` pairs second-order and third-order formulas, and Python `solve_ivp` uses a fourth-order and fifth-order pair by default.

The equations of motion go in a function that returns the state derivative $\dot{x} = f(t, x)$ in first-order form, such as `smd_eom` in `w02_integrators`. The solver receives that function, the time span and the initial state, and calls the function repeatedly as it steps. Real-time control loops use fixed-step methods, because each update must finish within one fixed sample period.

</details>

<details class="faq">
<summary>What is a stiff system, and how are abrupt events handled?</summary>

A stiff system has widely separated time scales: some components decay rapidly and others change slowly. An explicit method such as forward Euler must keep its step size below a stability limit set by the fastest component, even after that component has decayed and the solution is changing slowly. For forward Euler with real negative eigenvalues the limit is $h < 2/|\lambda_{max}|$, where $\lambda_{max}$ is the eigenvalue of largest magnitude, and a larger step makes the numerical solution grow. Stiff solvers such as MATLAB `ode15s`, or Python `solve_ivp` with `method='BDF'`, use implicit methods, which remain stable at large steps.

An abrupt event such as foot contact is handled with event detection: the solver locates the time at which a stated condition is met (for example, foot height reaching zero) and stops, and the simulation restarts with the equations for the next phase.

</details>

<details class="faq">
<summary>Why does a trajectory obtained by integrating measured force or acceleration drift?</summary>

Integration accumulates every small error in the measurement and in the starting values, so the trajectory error grows with time. For the body center of mass, acceleration is ground reaction force divided by body mass, minus gravitational acceleration in the vertical direction, and integrating twice gives position. An error in the initial velocity produces a position error that grows linearly with time $t$. A constant offset $\Delta a$ in acceleration, from an error in body weight or in the force plate zero, produces a position error $\Delta a\,t^2/2$.

In steady periodic movement the velocity returns to the same value after each cycle, so the mean acceleration over a whole number of cycles is zero, and subtracting the measured mean removes the offset. Setting the measured force to exactly zero during flight phases removes sensor offset and noise from those intervals.

</details>

<details class="faq">
<summary>How can a linear model $\dot{x} = Ax$ be estimated from data?</summary>

Measure the state variables at regular intervals and fit, by least-squares regression, the matrix that maps each measured state to the next one. The fitted model is the discrete-time form $x_{k+1} = A_d x_k$, where $k$ counts samples, and the interval can be a sampling period, one stride or one trial. The regression is one backslash operation in MATLAB and one call to `numpy.linalg.lstsq` in Python. For a short sampling interval $\Delta t$, $A_d \approx I + A\,\Delta t$, where $I$ is the identity matrix.

The discrete-time model is stable when every eigenvalue of $A_d$ has magnitude below 1, and the continuous-time model is stable when every eigenvalue of $A$ has a negative real part. To test whether the system has memory beyond one step, add earlier states as predictors and compare the prediction error on data held out from the fit.

</details>
