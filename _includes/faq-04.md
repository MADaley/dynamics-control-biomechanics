<details class="faq">
<summary>What is a limit cycle, and does any closed loop in a plot of two variables indicate one?</summary>

A limit cycle is an isolated closed orbit in state space. Every state variable returns to its starting value once per cycle, and neighboring trajectories either approach the orbit (stable) or move away from it (unstable). State variables are the quantities that together describe the system at one instant, such as the angle and angular velocity of a pendulum. A stable limit cycle is one kind of attractor: a set of states to which nearby trajectories return.

A closed loop in a plot of two variables is weaker evidence. States absent from the plot may change from cycle to cycle: for the center of mass in walking, fore-aft velocity against vertical velocity can form a loop while height drifts. A closed orbit can also have closed neighbors: a frictionless pendulum has a continuous family of closed orbits, one for each starting amplitude, and no limit cycle.

</details>

<details class="faq">
<summary>Why does an oscillation need at least two state variables?</summary>

A system with one state variable, $\dot{x} = f(x)$, moves in one direction only, toward or away from a fixed point (a state at which the rate of change is zero), so it cannot oscillate. An oscillation would require the state to pass through the same value of $x$ once while increasing and once while decreasing, and $f(x)$ gives only one rate at each value. The linear case $\dot{x} = ax$ has the solution $x(t) = x_0 e^{at}$, which decays for $a < 0$ and grows for $a > 0$.

A second-order system such as a mass-spring-damper has two state variables, position and velocity, so the mass can return to the same position with the opposite velocity. Two state variables are necessary and not sufficient: the underdamped mass-spring-damper oscillates inside a decaying exponential envelope, and the overdamped one returns to rest as a sum of two real exponentials.

</details>

<details class="faq">
<summary>How do I establish that a system has a stable limit cycle, from equations or from an experiment?</summary>

Displace the state a small distance from the closed orbit and check whether it returns to the same orbit. With equations, list every state variable and simulate from many initial conditions: if all starts end on one closed orbit, that orbit is a stable limit cycle. Repeat across parameter values such as damping, because the same equations can give a fixed point or a limit cycle.

Stability is a local property. The set of starting states that return to the cycle is its basin of attraction, and the basin can be small, so a simulated walker that falls from an arbitrary starting state may still have a stable cycle. For a walking person the equations are unknown and the test is empirical: apply perturbations at several phases of the gait cycle and measure whether, and how quickly, the motion returns.

</details>

<details class="faq">
<summary>What does the parameter $\mu$ do in the van der Pol oscillator, and why do its oscillations look like spikes when $\mu$ is large?</summary>

In the van der Pol equation $\ddot{x} - \mu(1 - x^2)\dot{x} + x = 0$, $\mu$ sets the strength of a damping term whose sign depends on amplitude: the term adds energy when $|x| < 1$ and removes energy when $|x| > 1$, and the balance produces a stable limit cycle. $\mu$ is a parameter, a property of the system that stays constant during the analysis, like the mass in a mass-spring-damper; $x$ and $\dot{x}$ are states, which change in time.

For small $\mu$ the orbit in the $(x, \dot{x})$ plane is close to a circle and $x(t)$ is close to a sinusoid. For large $\mu$ (5 in the course script) the motion is a relaxation oscillation: $x$ drifts slowly while $\dot{x}$ is small, then switches quickly to the opposite sign. The spike-like waveform is in the velocity $\dot{x}(t)$, which makes a brief, large excursion at each switch. This slow-fast alternation is a caricature of a spiking neuron.

</details>

<details class="faq">
<summary>What is a Hopf bifurcation, and how does the bifurcation diagram relate to the spirals in the phase plane?</summary>

A Hopf bifurcation is the parameter value at which a fixed point changes stability and a limit cycle appears. The course script uses the supercritical normal form, in which the new limit cycle is stable, in polar coordinates, $\dot{r} = \mu r - r^3$ and $\dot{\theta} = \omega$, with $r$ the distance from the origin and $\theta$ the angle. For $\mu < 0$ every trajectory spirals in to the fixed point at $r = 0$. For $\mu > 0$ the fixed point is unstable, and trajectories started inside and outside spiral onto a circle of radius $\sqrt{\mu}$, the stable limit cycle. The bifurcation is at $\mu = 0$.

The bifurcation diagram plots one number per phase portrait against $\mu$: the steady amplitude that the spiral reaches after the transient. In the phase plane, read the amplitude where the trajectory crosses the $x$ axis; successive crossings grow or shrink until they settle. The diagram is flat at zero for $\mu < 0$ and follows $\sqrt{\mu}$ for $\mu > 0$.

</details>

<details class="faq">
<summary>Why study abstract oscillators, and what plays the role of the bifurcation parameter in real systems?</summary>

The van der Pol and Hopf systems are among the simplest equations that produce a limit cycle and a bifurcation. Their properties can be studied in full and then recognized in a larger model: an isolated orbit, return after a perturbation, and a qualitative change at a critical parameter value.

In a real system, the bifurcation parameter is a physical property whose gradual change produces that qualitative change. In a neuron model it can be the injected current or an ion channel conductance, with rest on one side of the critical value and repetitive firing on the other. In a mechanical system it can be stiffness or damping; with enough damping only a stable fixed point remains. One proposal is that a quiescent neural circuit switches on a locomotor rhythm in this way. For gait, treating walking speed as a bifurcation parameter is an analogy.

</details>

<details class="faq">
<summary>What is a delay-embedded (reconstructed) state space?</summary>

A delay-embedded state space is rebuilt from one measured time series by plotting the signal against delayed copies of itself: $x(t)$, $x(t+\tau)$, $x(t+2\tau)$, where $\tau$ is a chosen time lag. For a deterministic system, enough delay coordinates reproduce the geometry of the attractor. A periodic signal, such as a knee angle in steady walking, gives a closed orbit. The signal has to stay bounded, so a joint angle or a trunk acceleration is suitable and distance walked is unsuitable.

The shape of the orbit depends on $\tau$: with a lag that is too short, the axes are nearly identical and the orbit collapses toward a diagonal line. A common choice is the first minimum of the average mutual information between $x(t)$ and $x(t+\tau)$, so that each axis adds new information. Dingwell and Kang (2007) analyzed trunk accelerations and sagittal-plane leg joint angles in walking, each time series separately.

</details>

<details class="faq">
<summary>What are a Poincare section and a Floquet multiplier, and how do they measure the stability of walking?</summary>

A Poincare section is a surface in state space that the orbit crosses once per cycle, for example at each heel strike. The crossings define a map from one cycle to the next. The Floquet multipliers are the eigenvalues of that map, linearized where the periodic orbit crosses the section. Each multiplier is the factor applied to a small deviation over one cycle, so the orbit is stable when the largest magnitude is below 1, and a smaller magnitude means faster recovery. This once-per-cycle measure is called orbital stability.

For an exactly periodic orbit the multipliers are the same wherever the section is placed, so they describe decay over a full cycle and cannot show the phase at which recovery occurs. Dingwell and Kang (2007) computed maximum Floquet multipliers from the natural stride-to-stride variability of walking: all magnitudes were below 1, and variation across the gait cycle was small.

</details>

<details class="faq">
<summary>If two people show similar limit cycles and recover from a perturbation at similar rates, do they use the same control strategy?</summary>

No. Similar limit cycles and similar recovery rates describe the dynamics at one level, usually the center of mass, and the body is redundant: many combinations of joint motions and muscle activations produce the same center of mass motion. Two people, or one person in two situations, can show matching center of mass trajectories while one relies mainly on passive joint mechanics followed by reflexes and the other on anticipatory changes in muscle activation that adjust leg stiffness.

Quantities that stay similar across people often reflect the task goal, such as maintaining balance or limiting effort, which a person can still meet through compensation after an injury. Identifying the control strategy requires measurements at the lower levels, such as joint kinematics and EMG, alongside the whole-body dynamics.

</details>

Readings cited in these answers:

- Dingwell, J. B., and Kang, H. G. (2007). Differences between local and orbital dynamic stability during human walking. Journal of Biomechanical Engineering 129(4):586-593. <https://doi.org/10.1115/1.2746383>
