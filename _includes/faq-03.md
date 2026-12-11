<details class="faq">
<summary>Why is the phase plane drawn as position against velocity, and how do I read the vector field?</summary>

The axes of the phase plane are the state variables, the quantities that together fix the future motion of the system. For a pendulum these are the angle $\theta$ and the angular velocity $\omega$, so each point in the plane is one combination of position and velocity. The arrow at a point is the rate of change of the state there: its horizontal component is $\dot{\theta} = \omega$ and its vertical component is the angular acceleration $\dot{\omega}$. Acceleration is therefore already in the plot and needs no axis of its own.

To read the vector field, pick a starting point (an initial condition) and follow the arrows. The path traced is a trajectory, and the set of trajectories is the phase portrait. For a damped pendulum, trajectories spiral into the hanging state as energy is lost.

</details>

<details class="faq">
<summary>What is a fixed point, and why is the hanging pendulum a center and the inverted pendulum a saddle?</summary>

A fixed point is a state at which the rate of change of every state variable is zero, so a system placed exactly there stays there. For the pendulum, $\dot{\theta} = \omega$ and $\dot{\omega} = -(g/L)\sin\theta - b\,\omega$ are both zero when $\omega = 0$ and $\theta = 0$ (the hanging state) or $\theta = \pi$ (the inverted state).

Around the hanging state of the undamped pendulum ($b = 0$), trajectories are closed orbits that circle the point and never spiral in, which defines a center. Near the inverted state, trajectories approach along one direction and leave along another, which defines a saddle. The trajectories that connect to the saddle form the separatrix, the boundary between swinging and rotating over the top. With damping, the hanging state becomes a stable spiral (a stable node when damping is heavy) and the inverted state remains a saddle.

</details>

<details class="faq">
<summary>What is a Jacobian, and how are its entries computed and interpreted?</summary>

A Jacobian is the matrix of partial derivatives of a function with several inputs and several outputs. A partial derivative is the rate of change of one output with respect to one input while the other inputs are held constant. Each entry is therefore a sensitivity: the entry in row $i$ and column $j$ is $\partial f_i/\partial x_j$, the change in output $i$ per unit change in input $j$.

Take a point on a circle, $x = r\cos\theta$ and $y = r\sin\theta$, with inputs $r$ and $\theta$. The first row of the Jacobian is $[\cos\theta, -r\sin\theta]$ and the second row is $[\sin\theta, r\cos\theta]$. The entries depend on $r$ and $\theta$, so the matrix has to be evaluated at a chosen point: at $\theta = 0$ a change in radius changes only $x$, and at $\theta = \pi/2$ it changes only $y$.

</details>

<details class="faq">
<summary>How do I get from the equation of motion to the Jacobian at each fixed point, and why compute it if a computer can draw the whole vector field?</summary>

Write the equation of motion as first-order equations, $\dot{\theta} = \omega$ and $\dot{\omega} = -(g/L)\sin\theta - b\,\omega$, and differentiate each right-hand side with respect to each state variable. The result is one symbolic Jacobian with first row $[0, 1]$ and second row $[-(g/L)\cos\theta, -b]$. The fixed points come from a separate step, setting both right-hand sides to zero. Substituting $\theta = 0$ gives the lower-left entry $-g/L$ at the hanging state, and $\theta = \pi$ gives $+g/L$ at the inverted state (`J_down` and `J_up` in the course script `w03_phase_plane`).

A computer needs only the equations of motion to draw the vector field. The Jacobian is a local description of that field: near a fixed point a small deviation $\delta x$ evolves as $\delta\dot{x} \approx J\,\delta x$, and the eigenvalues of $J$ determine whether the fixed point is stable and how fast deviations grow, decay or oscillate.

</details>

<details class="faq">
<summary>What do the real and imaginary parts of an eigenvalue indicate about a fixed point?</summary>

Near a fixed point, small deviations evolve as sums of terms $e^{\lambda t}$, where each $\lambda = \alpha \pm i\beta$ is an eigenvalue of the Jacobian at that point. The real part $\alpha$ sets growth or decay: a deviation shrinks when $\alpha$ is negative and grows when $\alpha$ is positive. The imaginary part $\beta$ is the angular frequency of oscillation, since $e^{i\beta t} = \cos\beta t + i\sin\beta t$. A fixed point is stable when every eigenvalue (every pole, in control engineering terms) has a negative real part.

For the undamped pendulum the eigenvalues are $\pm i\sqrt{g/L}$ at the hanging state (steady oscillation, a center) and $\pm\sqrt{g/L}$ at the inverted state (one growing and one decaying direction, a saddle). A zero real part is a borderline case in which the stability of a nonlinear system depends on higher-order terms; the undamped pendulum is a true center because it conserves energy.

</details>

<details class="faq">
<summary>What is an autonomous system, and how are systems with more than two states visualized?</summary>

An autonomous system is one whose rate of change depends only on the current state, $\dot{x} = f(x)$, with no explicit dependence on time. Its vector field is fixed, so one phase portrait describes all of its motions. A non-autonomous system has $\dot{x} = f(x, t)$, for example a pendulum driven by a torque prescribed as a function of time; its vector field changes with time and can be pictured as a stack of phase planes, one for each instant. The related control-engineering term is time-invariant: a time-invariant system with no input, or with an input set by state feedback, is autonomous.

Fixed points, Jacobians and eigenvalues apply in any number of dimensions, but a plot displays only two or three variables. Systems with more states are viewed as several two-variable plots, such as angle against angular velocity for each joint, or after dimensionality reduction to a few variables.

</details>

<details class="faq">
<summary>How does the Jacobian used in robotics differ from the Jacobian used to linearize equations of motion?</summary>

Both are matrices of partial derivatives, and they differ in the function that is differentiated. The robotics (or limb) Jacobian is the derivative of the forward kinematics, the map from joint angles $q$ to endpoint position. It converts joint velocities to endpoint velocity, $v = J(q)\,\dot{q}$, and its transpose converts an endpoint force $F$ to the joint torques that balance it, $\tau = J^T F$. It is purely geometric and contains no masses or inertias, so it cannot predict accelerations.

The Jacobian used for the pendulum is the derivative of the right-hand side of the equations of motion with respect to the state, which includes both angle and angular velocity. Mass, gravity and damping enter through those equations. This Jacobian maps a small deviation of the state from a fixed point to the rate of change of that deviation, $\delta\dot{x} \approx J\,\delta x$.

</details>

<details class="faq">
<summary>Can a Jacobian be obtained for a model too complex to differentiate by hand?</summary>

Yes. A model that can be simulated can be differentiated numerically: change one input or state by a small step $h$, rerun the model, and divide the change in every output by $h$. Each perturbation fills one column of the Jacobian, so the number of simulations grows with the number of inputs and states. This is finite differencing, and its accuracy depends on $h$: a large step mixes in nonlinearity and a tiny step amplifies round-off error. Automatic differentiation obtains the same derivatives by applying the chain rule through the computation, with no step size to choose.

The result is valid only at the state where it was computed, and the state includes velocities as well as positions. For a musculoskeletal model of walking in OpenSim, the sensitivity of the ground reaction force to one muscle therefore has to be recomputed at each phase of the gait cycle.

</details>

<details class="faq">
<summary>How do fixed points and stability apply to real movement, and why would an animal operate near an unstable state?</summary>

A fixed point describes a steady posture, such as quiet standing. Stability is the question of what follows a perturbation: after a small push a standing person returns to the original posture, and a large push forces a step. The steady state of a rhythmic behavior such as walking or swimming is a closed orbit, called a limit cycle, which is stable when a perturbed trajectory returns to it.

Near an unstable state a small input produces a large change in motion, which is useful for changing state quickly, as in a turn or an escape. In the inverted pendulum model of walking, the body vaults over the stance leg and falls into the next step, so gravity drives much of the motion and the mechanical work by the legs is small. One proposal is that animals use stable regions for steadiness and unstable regions for maneuverability.

</details>

<details class="faq">
<summary>What is the center of pressure, and how does it relate to the center of mass and the base of support?</summary>

The center of pressure, computed from force plate measurements, is the point on the ground where the whole ground reaction force can be placed to give the same net moment as the pressure distributed under the feet. It lies inside the base of support, the area enclosed by the outer boundary of all contact regions, which includes the floor between the feet in two-legged stance.

In the inverted pendulum model of standing, the horizontal acceleration of the center of mass is proportional to its distance from the center of pressure and directed away from it. The center of pressure therefore has to move beyond the center of mass to send it back, and in quiet standing it travels farther than the center of mass. For a moving body, Hof et al. (2005) proposed a stability condition: the center of mass position plus its velocity times $\sqrt{l/g}$, with $l$ the leg length, should lie within the base of support.

</details>

<details class="faq">
<summary>How can walking be drawn as a phase portrait, and how is recovery from a perturbation read from it?</summary>

A phase portrait of gait needs variables that repeat from step to step. Forward position increases steadily as the walker travels, so a plot of forward position against forward velocity drifts along the position axis. Plotting two quantities that fluctuate within every step against each other, such as the fore-aft and vertical velocities of the center of mass, gives a closed orbit in steady gait.

A perturbation displaces the state from that orbit. Recovery is read from the steps that follow: the trajectory returns to the original orbit (stable), moves farther from it (unstable), or settles on a different orbit, such as a faster or slower gait. The number of steps taken to return is a simple measure of recovery. Steady steps vary, so a perturbed step is best compared against a band that covers the range of unperturbed steps in the same condition.

</details>

Readings cited in these answers:

- Hof, A. L., Gazendam, M. G. J., and Sinke, W. E. (2005). The condition for dynamic stability. Journal of Biomechanics 38(1):1-8. <https://doi.org/10.1016/j.jbiomech.2004.03.025>
