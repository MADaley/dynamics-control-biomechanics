<details class="faq">
<summary>How do the course topics fit together?</summary>

The course starts by describing how a mechanical system moves and ends by asking how that movement is controlled. Most examples use two simple systems, a mass on a spring and a pendulum. The first topics (linear algebra, differential equations, numerical integration, phase-plane analysis and limit cycles) are the tools for writing the mechanics of such a system and predicting its motion over time.

The later topics are three separate approaches to control, and each can be studied independently of the other two. Classical state-space control writes an explicit control law, such as a joint torque proportional to the deviation from a target angle. Oscillator models represent central pattern generators, the neural circuits that produce rhythmic output. Optimal control specifies an objective for the movement, and the muscle activation pattern is an output of the optimization.

</details>

<details class="faq">
<summary>Do I need to derive equations of motion by hand before studying control?</summary>

No. Control methods require the equations of motion, which are the differential equations that relate forces and torques to accelerations. Software generates these equations once you define the segments, joints and forces of the system. Hand derivation becomes long quickly, and the equations of a two-link arm already fill pages.

The useful preparation is intuition for which terms appear and why. A single pendulum has an inertial term and a gravity term. A second link adds terms that couple the two joints, including forces that depend on the velocity of the other link. The motion also becomes more varied: a double pendulum swings regularly at small amplitudes about the hanging position, as a sum of two simple oscillation patterns called normal modes, and is chaotic at large amplitudes, where tiny differences in the starting position grow into large differences in the motion.

</details>

<details class="faq">
<summary>How simple should a model be, and how do I know when it is detailed enough?</summary>

A model should contain the mechanism that the scientific question is about, in a biologically plausible form, and as little else as possible. Include a muscle if the question concerns the muscle. Many informative models of balance and walking have no muscles, knees or hips. Two practical limits favor simplicity: every variable has to be interpreted, and the number of simulations needed to explore a model grows combinatorially with the number of parameters.

No general rule determines when a model is detailed enough. Start simple, find where the predictions stop being reasonable, and let that failure indicate what to add. Simulations of reaching can look realistic with rigid tendons. A jump uses elastic energy stored in the Achilles tendon, so a jump model with rigid tendons tends to jump lower or to need an unrealistic muscle activation pattern.

</details>

<details class="faq">
<summary>How are data-driven analysis and model-based analysis connected?</summary>

Data-driven analysis describes structure in measurements, such as the patterns of variance in joint moments or EMG. Model-based analysis writes equations for a hypothesized mechanism and compares their predictions with measurements. The two connect when a hypothesis determines the form of a model and the parameters are fitted to data.

Take foot placement in walking. One hypothesis is that each step is placed to stabilize the center of mass. For a point-mass approximation of the body, it gives a specific form: the next foot position is a linear function of the center-of-mass position and velocity, evaluated once per step. Linear regression on measured steps gives the two coefficients, called gains. The hypothesis predicts the sign of each gain, so the data can contradict it. The model predicts where the foot lands and omits the path of the foot through swing.

</details>

<details class="faq">
<summary>How is a muscle represented in a simple model, and what are its states?</summary>

The usual simple representation is a Hill-type model. Muscle force equals the maximum isometric force $F_{max}$ multiplied by three factors: the activation $a$ (between 0 and 1), a force-length factor set by fiber length, and a force-velocity factor set by fiber velocity. The complete model places this contractile element in parallel with a passive spring, and both in series with a tendon spring.

The states of a model are the numbers needed at one instant to predict its future. If the tendon is rigid, fiber length and velocity follow from the joint angle $\theta$ and angular velocity $\dot{\theta}$, and the muscle adds one state, the activation, with its own differential equation. An elastic tendon adds fiber length as a second state. Cross-bridge models add further states because their force depends on the history of length and velocity.

</details>
