<details class="faq">
<summary>What is the center-of-mass feedback model of the balance response, and why do its three gains differ so much in size?</summary>

The center-of-mass (CoM) feedback model reconstructs the electromyogram (EMG) of a muscle during a balance response as a weighted sum of delayed CoM acceleration, velocity and position, with negative values set to zero. In the script `w08_balance_feedback`, the function `com_feedback` computes this sum from the gains `ka`, `kv` and `kp` and one sensorimotor `delay`. Acceleration peaks first, so its term shapes the start of the EMG burst; the velocity and position terms shape the later activity.

The gains have different units (activation per m/s$^2$, per m/s and per m), so their values cannot be compared directly. Each term contributes its gain multiplied by its signal amplitude. The perturbation lasts well under one second, so in SI units acceleration has the largest numerical amplitude and position the smallest. Equal contributions require `kp` numerically larger than `kv`, and `kv` larger than `ka`.

</details>

<details class="faq">
<summary>What is a muscle synergy, and how can a few synergies account for many muscle activation patterns?</summary>

Ting and McKay (2007) define a muscle synergy, also called a motor module, as a pattern of relative activation levels across several muscles; one neural command is presumed to scale the whole pattern. A measured muscle activation pattern is then a sum of a few synergies, each multiplied by its recruitment level. In a balance response, each muscle's EMG changes continuously with perturbation direction, which appears to require a new pattern for every direction. A few synergies reproduce the same data when only the recruitment levels change with direction, so a simple task-level command (a push direction) can be expanded into detailed muscle activation.

A synergy decomposition contains more information than pairwise correlations: a muscle in two synergies follows one partner muscle in one fixed ratio and a second in another, which one correlation coefficient per pair cannot express.

</details>

<details class="faq">
<summary>Why does non-negative matrix factorization return a different result on each run, and how are firm conclusions drawn about synergy structure?</summary>

Non-negative matrix factorization (NMF) finds synergies by an iterative search from a random initial guess, so two runs on the same EMG data can end at somewhat different synergy patterns, and the order of the synergies is arbitrary. Principal component analysis (PCA) and the singular value decomposition (SVD) give the same answer every time for a given data matrix. NMF runs disagree most for a synergy that is weakly recruited in the data set.

The usual practice is to repeat the extraction many times, match synergies across runs, and interpret only the structure that is stable across runs. Three related checks have different purposes:

- Rerunning with new starting points tests sensitivity to initialization.
- In bootstrapping, the data are resampled with replacement.
- In cross-validation, synergies are extracted from part of the data and evaluated on the remainder.

</details>

<details class="faq">
<summary>How do muscle synergies appear in the state-space form $\dot{x} = Ax + Bu$?</summary>

Synergies confine the input $u$ to a low-dimensional subspace. Suppose a limb model has 30 muscles. With independent control of every muscle, $u$ has 30 dimensions. Under synergy control, $u = Wc$, where each column of the matrix $W$ is one synergy and the vector $c$ contains the recruitment level of each synergy. With five synergies, $W$ has 30 rows and 5 columns, and the system becomes $\dot{x} = Ax + (BW)c$. The dynamics are unchanged, and a five-dimensional input $c$ drives them through the effective input matrix $BW$.

The columns of $W$ are linearly independent, so $W$ has full column rank. The restriction is that every achievable muscle activation pattern $u$ lies in the five-dimensional column space of $W$, a small part of the 30-dimensional activation space.

</details>

<details class="faq">
<summary>What is a feasible force set, and what does it show about biomechanical and neural constraints?</summary>

A feasible force set is the set of all endpoint forces (for example, at the foot) that a limb can produce over all muscle activation patterns. In a static limb model, muscle activation maps linearly to endpoint force and each activation is bounded between 0 and 1, so the set is a convex region with flat faces (a polytope). Its boundary is traced by solving a linear program for the largest force in each direction.

Two such sets can be compared to distinguish biomechanical from neural limits. In the cat hindlimb model reviewed by Ting and McKay (2007), the set reachable with the measured balance synergies is smaller than the set with independent control of every muscle, and the smaller set predicts the measured forces. Limb mechanics bound the forces, and the evidence suggests that synergy use narrows them further.

</details>

<details class="faq">
<summary>If the best muscle activation pattern differs for every task, why would the nervous system reuse one set of synergies?</summary>

One proposal is that a reusable set of synergies is a simpler neural solution. A few stored patterns, recombined with different recruitment levels, serve many postures and tasks, and the price is performance below the optimum for any single task. In the cat balance model, identical synergies applied at stance distances away from the preferred posture produce forces that rotate with the limb axis, a rotation that limb mechanics do not impose. Ting and McKay (2007) suggest that each added synergy may have a cost to the nervous system, and that this cost is weighed against the suboptimal performance of a smaller set.

The evidence is indirect: muscle activation patterns that generalize across postures and tasks are consistent with the data, and how the nervous system selects synergies is unknown. Generalization across tasks is best treated as a working hypothesis.

</details>

<details class="faq">
<summary>Do muscle synergies change with training, development or expertise?</summary>

Ting and McKay (2007) review evidence that synergy patterns are stable from day to day, while their recruitment levels change from trial to trial. Rudimentary balance responses appear as early as four to five months of age, which suggests that some synergies are partly innate, and differences between individuals suggest that experience shapes them. In stepping, the two basic activation patterns of newborns are retained through development, and two more appear in toddlers (Dominici et al., 2011).

Long-term training is associated with a larger repertoire: professional ballet dancers walking on a narrow beam recruited more synergies than novices and shared more of them with ordinary walking (Sawers et al., 2015). How much practice a new synergy requires is an open question.

</details>

<details class="faq">
<summary>Where in the nervous system are balance responses and muscle synergies organized, and how fast are the feedback loops?</summary>

A balance response develops in stages, because signals travel through neural loops of different lengths. The spinal stretch reflex reaches leg muscles first, about 30 to 50 ms after the perturbation. The multi-muscle burst that the CoM feedback model describes begins at roughly 100 ms and is attributed mainly to brainstem circuits, with later components attributed to loops through the cortex. Voluntary responses take about 200 ms or longer. Added path length alone does not explain the longer delays; extra synapses and central processing time are the usual candidates.

Synergies may be encoded at more than one level. Ting and McKay (2007) name spinal cord and brainstem circuits as possible sites for balance synergies. In humans, most synergies of reactive balance are also used in unperturbed walking (Chvatal and Ting, 2013), which is consistent with shared neural circuits, although EMG alone cannot identify the circuit.

</details>

<details class="faq">
<summary>Do sensorimotor delays scale with body size?</summary>

Yes. Conduction delay grows in proportion to the length of the nerve path, so at a given conduction velocity a longer limb has a longer sensorimotor delay. A larger body also falls more slowly: the fall time of an inverted pendulum of length $L$ scales with $\sqrt{L/g}$, where $g$ is the gravitational acceleration. Conduction delay grows with $L$ and fall time with $\sqrt{L}$, so their ratio grows as $\sqrt{L}$. A larger body has relatively more delay, and its slower fall offsets only part of the increase.

Among adult humans the differences in path length are small, so the differences in conduction delay are small relative to the total sensorimotor delay. A synergy is a spatial pattern across muscles with no time component, so a longer limb does not by itself require different synergies.

</details>

Readings cited in these answers:

- Chvatal, S. A., and Ting, L. H. (2013). Common muscle synergies for balance and walking. Frontiers in Computational Neuroscience 7:48. <https://doi.org/10.3389/fncom.2013.00048>
- Dominici, N., Ivanenko, Y. P., Cappellini, G., et al. (2011). Locomotor primitives in newborn babies and their development. Science 334(6058):997-999. <https://doi.org/10.1126/science.1210617>
- Sawers, A., Allen, J. L., and Ting, L. H. (2015). Long-term training modifies the modular structure and organization of walking balance control. Journal of Neurophysiology 114(6):3359-3373. <https://doi.org/10.1152/jn.00758.2015>
- Ting, L. H., and McKay, J. L. (2007). Neuromechanics of muscle synergies for posture and movement. Current Opinion in Neurobiology 17(6):622-628. <https://doi.org/10.1016/j.conb.2008.01.002>
