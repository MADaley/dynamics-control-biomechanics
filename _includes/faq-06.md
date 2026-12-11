<details class="faq">
<summary>In the output equation $y = Cx + Du$, what do $y$, $C$ and $D$ represent?</summary>

The output $y$ is the set of signals that the sensors report, $C$ maps the state $x$ to those signals, and $D$ gives any direct effect of the input $u$ on the sensors at the same instant. The state is the full internal description of the system (for a joint, angle $\theta$ and angular velocity $\dot{\theta}$), and usually only part of it is measured. The sensors set $C$: an angle sensor gives $y = \theta$, and one sensor that reads the sum of three segment lengths gives a single number from which the three lengths cannot be recovered. $C$ need not be square or invertible.

In most mechanical models $D = 0$, because position and velocity respond to an input only after time has passed. $D$ is nonzero for a sensor that responds to the input immediately, such as an accelerometer.

</details>

<details class="faq">
<summary>How do controllability and observability differ, and why does the controllability matrix contain powers of $A$?</summary>

Controllability concerns the actuators: given $A$ and $B$, the inputs can drive the state anywhere in state space. Observability concerns the sensors: given $A$ and $C$, the record of the output over time determines every state. Each is tested by building a matrix and checking that its rank equals the number of states, $n$.

The controllability matrix has columns $B$, $AB$, $A^2B$, up to $A^{n-1}B$ (for the two-state inverted pendulum, $B$ and $AB$). In discrete time, $x_{k+1} = Ax_k + Bu_k$, an input applied $j$ steps earlier reaches the current state through $A^jB$, so the columns are the directions that inputs reach as they propagate through the dynamics. By the Cayley-Hamilton theorem, $A^n$ and higher powers are linear combinations of the lower powers, so further columns add no new directions. The observability matrix has the rows of $C$, $CA$, up to $CA^{n-1}$.

</details>

<details class="faq">
<summary>What are poles, and what distinguishes closed-loop from open-loop control in a simulation?</summary>

Poles are the eigenvalues of the matrix that governs the dynamics, and a linear system is stable when every pole has a negative real part. For the open-loop system $\dot{x} = Ax$ the poles are the eigenvalues of $A$. The inverted pendulum linearized about upright has one pole with a positive real part, so it falls.

In closed-loop control the input is computed from the current state. This section uses the state feedback convention $u = -Kx$ throughout, as in MATLAB `lqr`. The closed-loop dynamics are then $\dot{x} = (A - BK)x$, with poles at the eigenvalues of $A - BK$. In a simulation, the derivative function (`ipend_closedloop` in the course template) evaluates this expression and `ode45` or `solve_ivp` integrates it, with $K$ computed once beforehand. In an open-loop simulation the input is zero or a prescribed function of time.

</details>

<details class="faq">
<summary>What is the gain matrix $K$, and what do $Q$ and $R$ weight in the LQR cost?</summary>

$K$ is the matrix of feedback gains that converts the state into the input, with one row per input and one column per state. For the inverted pendulum, with two states and one torque input, $K$ has one row and two columns.

The linear quadratic regulator (LQR) returns the $K$ that minimizes the time integral of $x^TQx + u^TRu$. $Q$ weights the state error and $R$ weights the input, for example motor torque or muscle activation. $R$ must be positive definite, so every input has some cost, and unequal entries make some actuators more expensive than others. Only the relative size of $Q$ and $R$ affects $K$. For the pendulum, a heavy weight on the angle gives the fastest return to upright and the largest torque, and raising $R$ lowers the gains and the torque.

</details>

<details class="faq">
<summary>Does LQR require knowledge of every state, and what does a Kalman filter add?</summary>

LQR assumes full-state feedback: the controller needs every element of $x$. When only the sensor output $y$ is available, an estimator supplies the rest. A Kalman filter combines the model ($A$, $B$, $C$), the known input $u$ and the measured $y$ into a state estimate $\hat{x}$, and the control law becomes $u = -K\hat{x}$. At each step the filter predicts the state from the model and corrects the prediction toward the measurement, weighting each by its noise covariance, so a noisy sensor receives a low weight.

The estimate exists only if the system is observable. For the course joint model, an angle sensor alone suffices; a velocity sensor alone suffices only when the joint has stiffness. Whether the nervous system estimates its state this way is a hypothesis, examined by Kuo (1995) in a model of human standing balance.

</details>

<details class="faq">
<summary>How does LQR differ from PID control?</summary>

LQR is designed from a model, and proportional-integral-derivative (PID) control acts only on the error between a desired and a measured output. A PID controller sums three terms: one proportional to the error, one to its integral, which removes a persistent offset, and one to its rate of change. The gains can be tuned by trial, so no equations of motion are needed; temperature regulation is the standard example. PID is the practical choice when a good model is hard to obtain.

LQR needs the equations of motion in state-space form. It computes gains for all states and inputs at once and trades the size of the input against speed of response systematically. A PID loop handles one input and one output and does not stabilize every system, so strongly coupled, unstable or long-delay systems often need a model-based design.

</details>

<details class="faq">
<summary>How does a feedback delay affect control, and how is a delay modeled?</summary>

A delay means the controller acts on old information, which tends to destabilize the loop. A delay $\tau$ adds a phase lag $\omega\tau$ at frequency $\omega$, so each delay sets an upper limit on the stable feedback gain. A delayed controller must therefore use low gains and respond slowly.

Standard LQR assumes instantaneous feedback, a good approximation when the control loop is fast relative to the dynamics, as in most robots. In animals, neural conduction and muscle activation delays are long relative to fast movements. In discrete time, a delay of $d$ samples is modeled by adding the $d$ most recent samples of the delayed signal to the state; standard LQR then applies. In continuous time, a Pade approximation is the standard substitute for a pure delay; a first-order lag (a slow exponential response) matches one only at low frequencies.

</details>

<details class="faq">
<summary>Why is direct feedback on acceleration or force problematic?</summary>

Acceleration responds to the input at the same instant, so feeding it back directly makes the input depend on its own current value. In a mechanical model the states are position and velocity, and acceleration is an output computed from $Ax + Bu$; an accelerometer therefore has a nonzero $D$. The circular dependence is called an algebraic loop, and a simulation that contains one can fail or become unstable. Position and velocity change only after the input has acted over time, so feedback on those states is free of the problem.

The usual remedy is a sensor filter or a one-step delay on the acceleration signal. A force sensor that reads the actuator force directly has the same dependence on the input. Force measured through a spring, as in a series elastic actuator, is a function of the state alone.

</details>

<details class="faq">
<summary>Why build a linearized, model-based controller when a neural network can be trained, and when is a linear model reasonable?</summary>

The choice depends on the goal. A trained neural network needs data and no equations of motion, which suits a complicated system with unknown dynamics when the only requirement is that the controller works. A linear model gives understanding and guarantees: controllability and observability show where actuators and sensors are needed, and stability can be proved, which matters when failure is unacceptable.

A linear model is a local approximation around an operating point. It is reasonable when a controller designed on the linear model also performs well on the full nonlinear model over the range of states and inputs of interest. Large excursions, actuator saturation and contact changes are signs that a nonlinear treatment is needed. A two-link limb is chaotic in large, lightly damped swings and close to linear for small motions about a posture that feedback maintains.

</details>

<details class="faq">
<summary>How accurate does a model need to be for a controller designed on it to work?</summary>

No general accuracy threshold exists: the model must be accurate enough that the controller designed on it still stabilizes the real system, and that is established by testing. Feedback itself corrects part of the model error, which is one of its purposes. Controllability and observability tests describe the model and give no measure of how well the model represents the real system.

A systematic check is to compare the simulated closed-loop response with the measured one. States that deviate from the prediction, or inputs much larger than predicted, indicate which part of the model is inaccurate. The comparison is limited to quantities that real sensors can measure, which are fewer than the states available in a simulation.

</details>

Readings cited in these answers:

- Kuo, A. D. (1995). An optimal control model for analyzing human postural balance. IEEE Transactions on Biomedical Engineering 42(1):87-101. <https://doi.org/10.1109/10.362914>
