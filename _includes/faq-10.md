<details class="faq">
<summary>How does the mass distribution of a limb enter a pendulum model?</summary>

Mass distribution enters through two separate quantities: the distance $L$ from the pivot to the center of mass, and the moment of inertia $J$ about the pivot. In the pendulum equation $J\ddot{\theta} = -mgL\sin\theta - b\dot{\theta} + T(t)$, with mass $m$, damping $b$ and applied torque $T(t)$, $L$ sets the gravity torque and $J$ sets the resistance to angular acceleration. For a rigid segment, $J = I_{cm} + mL^2$, where $I_{cm}$ is the moment of inertia about the center of mass.

A point mass at the center of mass gives the correct gravity torque and too little inertia, because it omits $I_{cm}$: a uniform rod of length $\ell$ has $J = m\ell^2/3$, and the point mass gives $m\ell^2/4$. A point mass at the radius of gyration $k$, defined by $J = mk^2$, matches the inertia and overstates the gravity torque, because $k$ is larger than $L$.

</details>

<details class="faq">
<summary>Which controller tracks a rhythm best under noise: feedforward, feedback, or a combination?</summary>

Each pure controller is best under one kind of noise, and a combination is best when both kinds are present. A feedforward controller, such as an idealized central pattern generator (CPG, a neural circuit that generates a rhythmic command), applies a torque computed in advance from the target rhythm. A feedback controller, such as a reflex, computes its torque from the measured tracking error, the difference between the limb's motion and the target rhythm.

Process noise, an unpredicted disturbance torque, drives the feedforward-controlled limb off the rhythm, and feedback corrects it. Sensor noise, error in the measured angle and angular velocity, makes the feedback torque erratic and has no effect on the feedforward controller. A cost that adds tracking error and feedback effort is therefore lowest at an intermediate feedback gain, which depends on the ratio of the two noise levels, as shown by Kuo (2002) and Ryu and Kuo (2021).

</details>

<details class="faq">
<summary>Which controller best tolerates a change in body mechanics?</summary>

Feedback tolerates changed mechanics best, because the feedforward torque is computed from nominal values of mass, length, damping and inertia. When the actual limb differs from those values, for example after its mass increases, the feedforward torque no longer matches the limb and the motion departs from the target rhythm. The feedback term responds to the resulting tracking error and supplies the missing torque. A higher feedback gain leaves a smaller tracking error, so a combined controller tolerates changed mechanics to the extent that its feedback gain is high.

Growth, fatigue and injury all change the mechanics of the body. A plausible implication is that the nervous system needs sensory feedback to correct errors as they occur, and practice to update the feedforward command to the new body.

</details>

<details class="faq">
<summary>Does a controller have to correct every deviation from the target rhythm?</summary>

No. The passive mechanics of the limb remove part of a deviation with no action from the controller. A hanging pendulum with damping is passively stable: under feedforward control alone, a small deviation $e$ from the target rhythm approximately satisfies $J\ddot{e} + b\dot{e} + mgLe = 0$, the equation of a damped oscillator. For light damping, the deviation decays with time constant $2J/b$, so gravity and damping return the limb toward the rhythm after a brief disturbance.

Feedback becomes necessary when this passive decay is too slow for the task, or when the mechanics are passively unstable. An inverted pendulum, the usual simple model of standing balance, is the standard example: gravity makes a small deviation from upright grow.

</details>

<details class="faq">
<summary>How can balance strategies such as stiffening the ankle or widening the stance be represented in a simple model?</summary>

In the simplest balance model, an inverted pendulum that pivots at the ankle, each strategy becomes a term added at the pivot. Ankle stiffening is a rotational spring of stiffness $K$. The upright posture is passively stable only when $K > mgL$, where $m$ is body mass and $L$ is the height of the center of mass above the ankle. Below that threshold the spring offsets part of the gravity torque, and active feedback must supply the remainder. A wider stance can be approximated in the same single pendulum as a higher effective stiffness $K$.

For side-to-side balance during walking, the evidence suggests that foot placement is the main strategy; in a pendulum model it sets the position of the pivot at each step. Ankle torque, push-off force and trunk rotation are thought to add smaller corrections.

</details>

<details class="faq">
<summary>What can a physical robot show about control that a simulation cannot, and the reverse?</summary>

A physical robot subjects a control scheme to real physics, and a simulation makes it practical to test the scheme across many designs. A robot that swims or walks interacts with real water, ground contact and friction, including effects that a simulation would have to model and may model incorrectly. In a simulation, a sweep over body and control parameters is cheap, for example every combination of mass, damping and feedback gain in the pendulum model, and it identifies the parameters that matter most. The same sweep in hardware takes far more time and resources.

As evidence about animals, the two approaches share one limitation. A robot or model that reproduces a behavior shows that the proposed mechanism is sufficient to produce that behavior. Whether the animal uses the mechanism is a separate question that requires biological measurements.

</details>

Readings cited in these answers:

- Kuo, A. D. (2002). The relative roles of feedforward and feedback in the control of rhythmic movements. Motor Control 6(2):129-145. <https://doi.org/10.1123/mcj.6.2.129>
- Ryu, H. X., and Kuo, A. D. (2021). An optimality principle for locomotor central pattern generators. Scientific Reports 11(1):13140. <https://doi.org/10.1038/s41598-021-91714-1>
