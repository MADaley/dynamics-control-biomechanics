<details class="faq">
<summary>What is a template model, and what are hybrid dynamics?</summary>

A template model is the simplest mechanical model that reproduces the center-of-mass motion of a gait, such as an inverted pendulum for walking or a point mass on a spring leg for running. Gait templates have hybrid dynamics: a continuous equation of motion applies between discrete events, and at each event the equation or the state changes abruptly. A hopper switches between a flight equation (gravity alone) and a stance equation (spring force plus gravity) at touchdown and liftoff. A walker keeps the same equation, and each foot collision reduces its angular speed.

An event function defines the switching condition, and the solver (MATLAB `ode45`, Python `solve_ivp`) stops when that condition is met. The code applies the new equation or the collision rule and restarts the integration. Phase-plane analysis and limit cycles still apply to hybrid models.

</details>

<details class="faq">
<summary>What is the rimless wheel, and what do the slope and the number of spokes control?</summary>

The rimless wheel, the simplest passive walker, is a hub with rigid spokes and no rim that rolls down a ramp. Each spoke acts as a stance leg, pivoting as an inverted pendulum until the next spoke lands. The slope $\gamma$ sets how much energy gravity supplies. The number of spokes $n$ sets the half-angle between adjacent spokes, $\alpha = \pi/n$, and therefore the step length, $2L\sin\alpha$ for spoke length $L$, so more spokes give shorter steps.

A wheel that keeps rolling converges to one steady rolling speed, a limit cycle at which the energy gained from gravity per step equals the mechanical energy lost at the foot collision (the collision loss). A steeper slope or more spokes raises that speed. On a shallow slope with long steps, the wheel leaves a collision too slowly to pass over the next spoke and stops.

</details>

<details class="faq">
<summary>Why is less energy lost at each collision when the steps are shorter?</summary>

A shorter step turns the center-of-mass velocity through a smaller angle at foot contact. The velocity is perpendicular to the pivoting stance leg, so at contact it must turn through the angle between the legs, $2\alpha$. In the rimless wheel only the component along the new direction remains: $\omega^+ = \omega^- \cos(2\alpha)$, so the collision loss is a fraction $\sin^2(2\alpha)$ of the kinetic energy, complete at 90 degrees between the legs.

In the simplest walking model of Kuo (2002), the collision loss per step scales as $v^2\alpha^2$ for small angles and walking speed $v$. At a fixed speed, the loss per step rises with the square of step length and the loss per distance rises in proportion to step length. With a passive swing leg, speed rises with step length, and the loss per step then rises with the fourth power of step length.

</details>

<details class="faq">
<summary>Why is energy loss the central quantity in the walking model, and is the redirection at heel strike instantaneous in real walking?</summary>

At steady speed on level ground the mechanical energy of the body is the same at the start of every step, so the positive mechanical work by the legs in each step equals the mechanical energy lost in that step. In the model the loss has one source: at heel strike, the contact of the leading foot, the center-of-mass velocity is redirected from the downward end of one pendulum arc to the upward start of the next.

In the model the redirection is an instantaneous, perfectly inelastic collision. In human walking it takes a finite time around double support, when both feet are on the ground: the leading leg does negative work on the center of mass while the trailing leg does positive work (Donelan et al., 2002), so no rigid impact is needed.

</details>

<details class="faq">
<summary>If pendulum-like energy exchange is passive, why does a walker need powered joints?</summary>

A walker on level ground needs a net energy input on every step, because the collision at each heel strike dissipates mechanical energy. Within one stance phase an ideal inverted pendulum exchanges kinetic and gravitational potential energy with no loss, and in real legs that exchange is incomplete. A fully passive walker sustains a gait only on a downhill slope, where gravity supplies the missing energy, as it does for the rimless wheel on its ramp.

Powered joints also set the gait. In the simplest walking model of Kuo (2002), a larger push from the trailing leg raises speed and step length together, and a spring-like hip torque on the swing leg raises step frequency. Together the two make a range of speeds and step lengths available.

</details>

<details class="faq">
<summary>What is push-off work, why does its timing matter, and how does it compare with hip torque?</summary>

Push-off work is the positive mechanical work by the trailing leg at the end of stance. In the simplest walking model of Kuo (2002) it comes from an impulse along that leg (the toe-off impulse), which approximates extension of the ankle and knee. Applied immediately before heel strike, push-off starts to redirect the center-of-mass velocity upward, so the collision that follows is smaller. A push applied earlier in the step gives no such reduction.

The model can also be powered by a hip torque on the stance leg. That torque increases the collision loss: to sustain the same gait, push-off needs one quarter of the mechanical work that the stance-leg hip torque needs. A second, spring-like hip torque on the swing leg adds no propulsive energy. It speeds the swing, which shortens the step and lowers the collision loss indirectly.

</details>

<details class="faq">
<summary>Does the walking model imply that people should take the shortest possible steps?</summary>

No. The collision loss is the only cost in the model, and for that cost alone shorter steps at a given speed are always better: the gait approaches a rolling wheel. Shorter steps at the same speed also require a higher step frequency, and the metabolic cost of swinging the legs that quickly is absent from the model. Kuo (2002) describes the spring-like hip torque that speeds the swing leg as a conceptual simplification and expects swing-leg actuation to have a metabolic cost in humans. One proposal is that the step length people prefer at each speed balances the collision loss against the cost of moving the legs.

</details>

<details class="faq">
<summary>What is the spring-mass running model, and what can be learned about control from a passive model?</summary>

The spring-mass model, or spring-loaded inverted pendulum (SLIP), is a point mass $m$ on a massless spring leg of stiffness $k$ and rest length $L_0$. In stance the spring force and gravity act; in flight gravity acts alone. With fixed stiffness and a fixed rule for the leg angle at touchdown, the model conserves mechanical energy. The hopper in `w05a_slip_hopper` repeats any starting apex height (the top of its flight), and a perturbation that does net work shifts the model to a different energy level, where it stays.

The model is therefore a mechanical baseline for studies of control: its response to a perturbation comes from the leg spring and the fixed touchdown rule alone. Where a human runner recovers differently, the difference indicates a contribution from outside the model, possibly active neural control, work by muscles, or other leg properties.

</details>

Readings cited in these answers:

- Donelan, J. M., Kram, R., and Kuo, A. D. (2002). Simultaneous positive and negative external mechanical work in human walking. Journal of Biomechanics 35(1):117-124. <https://doi.org/10.1016/S0021-9290(01)00169-5>
- Kuo, A. D. (2002). Energetics of actively powered locomotion using the simplest walking model. Journal of Biomechanical Engineering 124(1):113-120. <https://doi.org/10.1115/1.1427703>
