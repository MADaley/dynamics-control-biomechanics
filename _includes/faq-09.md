<details class="faq">
<summary>How is a task goal built into a model, and why do most studies use the same few cost functions?</summary>

A task goal enters a model through a cost function, also called an objective function: one number, computed from model states and controls, that is lower for a better movement. Each term scores one priority, such as muscle effort or upright posture, and the weights set the trade-off between terms. An optimizer adjusts the decision variables, such as the eight force nodes in the stop-the-car exercise of `w09_optimal_control`, until the cost function is as low as the constraints allow.

Most studies use metabolic energy or a squared measure of effort, such as the sum of squared muscle activations. A squared term is smooth and convex in the controls, so solvers handle it reliably. The whole problem is convex, with one minimum, only when the dynamics and constraints are linear. With nonlinear musculoskeletal dynamics, the solution can depend on the initial guess.

</details>

<details class="faq">
<summary>What is the difference between a cost function and a constraint, and can an experiment separate them?</summary>

A constraint is a condition that a solution must satisfy, and the cost function ranks the solutions that do. In the stop-the-car exercise, the constraints are the point-mass dynamics and a stop at the target at the end of 3 s; the cost function is the control effort. An end constraint shapes the whole trajectory: the force ramps from push to brake because the car must stop, and a task that only required passing the target would have a different force schedule throughout.

Experiments rarely change one and leave the other fixed. Compared with a line of the same width on the floor, a raised beam has the same foot-placement constraint and probably adds fall risk to the cost function. A short beam has an end condition, so gait is worth analyzing along the beam as well as on average.

</details>

<details class="faq">
<summary>LQR and trajectory optimization both minimize a cost function. What is the difference?</summary>

The two methods return different things. Trajectory optimization returns one motion and its control signals as functions of time, either fitted to measured data or predicted from a cost function and constraints alone. In the stop-the-car exercise, the result is a force schedule for one start and one target. That schedule is open loop (feedforward): it does not respond if the car is pushed off course.

A linear quadratic regulator (LQR) returns a feedback rule, $u = -K(x - x_{ref})$, which converts any deviation of the state $x$ from its reference $x_{ref}$ into a corrective control $u$. LQR requires linear dynamics and a quadratic cost function, and the gain $K$ comes from solving a Riccati equation. It assumes that the full state is measured. With noisy or partial measurements, a Kalman filter supplies the state estimate, and the combination is called LQG.

</details>

<details class="faq">
<summary>In a predictive simulation of gait, what does the optimizer solve for, and how are the cost terms weighted?</summary>

In a predictive simulation, the optimizer solves for the whole gait with no measured motion as a target: the joint motions, the muscle controls, and the step duration and step length. In Falisse et al. (2019), the inputs are a musculoskeletal model, a prescribed average gait speed and the requirement that the gait repeat periodically.

The cost function is a weighted sum of squared terms: metabolic energy rate, muscle activity, joint accelerations, passive joint torques and arm excitations. The weights are fixed inputs, tuned by hand until one set produced walking that resembled measured kinematics, ground reaction forces and muscle activity. With the cost function held fixed, a change in the predicted gait comes from the change to the model or the speed: the same cost function also predicted the walk-to-run transition and the gait changes caused by muscle weakness and by a prosthesis.

</details>

<details class="faq">
<summary>How can we tell whether a cost function represents what people do?</summary>

Reproducing an observed movement is weak evidence, because different cost functions can make the same behavior optimal. Working backward from behavior to a cost function (inverse optimal control) therefore yields a hypothesis. The hypothesis gains support when the same cost function predicts behavior in conditions that were not used to fit it.

A cost function can also describe what a movement achieves and leave open how neurons produce it. Minimum-effort solutions tend to resemble human movement, partly because many alternatives are implausible, such as rapid switching between synergist muscles. That resemblance is consistent with effort being one priority among several, and it does not establish that the nervous system minimizes effort in real time. One proposal is that movement patterns are learned slowly and then reused.

</details>

<details class="faq">
<summary>Why does a minimum-effort model produce little or no muscle co-contraction, and what does co-contraction accomplish?</summary>

Co-contraction is simultaneous activation of antagonists, muscles that produce opposing moments at a joint. At one joint with one antagonist pair, these moments cancel, so co-contraction adds effort and no net joint torque, and a deterministic minimum-effort solution excludes it. With biarticular muscles, a minimum-effort solution can include antagonist activity, because a muscle needed at one joint also produces a moment at its other joint that another muscle must cancel.

Co-contraction raises joint stiffness and damping through muscle properties that act with no neural delay, so the joint resists a perturbation before a feedback response arrives. A model shows that benefit only when it includes muscles and uncertainty, such as sensor noise. One interpretation of a novice skater's stiff posture is the same trade-off: with unreliable sensing in a new task, resistance to perturbations is worth the extra muscle effort.

</details>

<details class="faq">
<summary>Do people continuously optimize their gait, and do they walk at the speed that minimizes cost of transport?</summary>

People can adapt their gait toward a lower energetic cost within minutes. When robotic exoskeletons shifted the step frequency at which energetic cost was lowest, people adjusted their step frequency toward the new optimum, in response to savings of less than 5 percent (Selinger et al., 2015).

Preferred walking speed is close to the speed that minimizes cost of transport, the metabolic energy used per unit distance, and the comparison depends on the definition. Gross cost of transport (total metabolic rate divided by speed) includes the resting rate and has its minimum at a higher speed than net cost of transport (metabolic rate above rest divided by speed). Stability and comfort can also shift the preferred speed.

</details>

Readings cited in these answers:

- Falisse, A., Serrancoli, G., Dembia, C. L., Gillis, J., Jonkers, I., and De Groote, F. (2019). Rapid predictive simulations with complex musculoskeletal models suggest that diverse healthy and pathological human gaits can emerge from similar control strategies. Journal of the Royal Society Interface 16(157):20190402. <https://doi.org/10.1098/rsif.2019.0402>
- Selinger, J. C., O'Connor, S. M., Wong, J. D., and Donelan, J. M. (2015). Humans can continuously optimize energetic cost during walking. Current Biology 25(18):2452-2456. <https://doi.org/10.1016/j.cub.2015.08.016>
