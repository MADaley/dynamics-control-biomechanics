<details class="faq">
<summary>What does it mean to decompose a matrix, and what do linear dependence, rank and a zero determinant mean for data?</summary>

Decomposing a data matrix means rewriting it as a product of simpler matrices that show how many independent patterns the data contain. A column is linearly dependent when it equals a weighted sum of other columns. If an exoskeleton forces the ankle angle to be a fixed multiple of the knee angle, the ankle column adds no information to the knee column. The rank of a matrix is its number of linearly independent columns.

A determinant exists only for a square matrix, and a zero determinant means that the columns are linearly dependent. A data matrix is usually rectangular, and its rank equals the number of nonzero singular values returned by the singular value decomposition. With measurement noise, the singular values of redundant directions are small and nonzero.

</details>

<details class="faq">
<summary>What is the singular value decomposition (SVD), and how does it relate to principal component analysis (PCA)?</summary>

The SVD factors any matrix $X$ as $X = U S V^T$. PCA is the SVD of a data matrix with observations in rows, variables in columns and the mean of each column subtracted (a centered matrix). The columns of $V$ are the principal components, each a pattern across the variables. The columns of $US$ are the scores, which state how strongly each component is expressed in each observation. The singular values $s_i$ on the diagonal of $S$ are ordered from largest to smallest, and the variance along component $i$ is $s_i^2/(n-1)$ for $n$ observations.

A second route, which returns the same components, computes the eigenvectors and eigenvalues of the covariance matrix of the centered data, $X^T X/(n-1)$, a square matrix with one row and one column per variable. Forming $X^T X$ loses numerical precision, and the SVD of $X$ is the default algorithm of MATLAB `pca`.

</details>

<details class="faq">
<summary>How should the data matrix be arranged for PCA, and what kinds of variables can go in?</summary>

Put each observation in a row and each variable in a column, the layout that MATLAB `pca` requires. An observation can be a time sample, a stride, a trial, an individual or a species, and a variable can be a joint angle, an EMG channel, a morphometric trait or a clinical score. In the course template, the rows are time samples and the columns are eight EMG channels. The layout matters because PCA subtracts the mean of each column: a transposed matrix is centered along the other dimension and returns a different decomposition.

Pool all individuals, trials and conditions in one matrix so that every observation is expressed in the same components. Labels such as individual and speed stay outside the matrix and are used afterward to compare the scores. PCA assumes continuous variables; multiple correspondence analysis is the counterpart for categorical variables.

</details>

<details class="faq">
<summary>Why are data centered and scaled before PCA?</summary>

PCA orders patterns by variance, so a variable with large numerical values contributes most of the total variance and the first components align with it. Centering subtracts the mean of each variable, so that the components describe variation about the mean. Scaling then gives the variables comparable ranges. The most common choice is the z-score, which divides each centered variable by its standard deviation, so that a value of 1 equals one standard deviation. EMG is often divided by its maximum, which expresses each channel as a fraction of its peak activity.

Scaling matters most when variables differ in units or range, such as joint angles combined with EMG. MATLAB `pca` centers by default and standardizes only on request. A z-score also raises a flat, faulty channel to the same variance as the others, so inspect each channel first.

</details>

<details class="faq">
<summary>What do the eigenvectors and eigenvalues of a PCA of movement data represent?</summary>

Each eigenvector of the covariance matrix is a principal component: a unit-length vector with one element, called a loading, per measured variable, that describes a pattern in which the variables change together. For ankle, knee and hip angles in standing balance, one component may have a large ankle loading and another may combine hip and ankle motion. Each eigenvalue is the variance along its component, and an eigenvalue divided by the sum of all eigenvalues is the fraction of variance that the component explains. Daffertshofer et al. (2004) work through kinematic and EMG examples from walking.

The components are mutually orthogonal and ordered from largest to smallest eigenvalue. They belong to one data set, so the order depends on the movements recorded. The overall sign of a component is arbitrary: reversing the signs of its loadings and its scores describes the same axis.

</details>

<details class="faq">
<summary>How are the data reconstructed from a few components, and what are loadings, scores and weights?</summary>

Each observation is rebuilt as the mean plus a sum of components, each multiplied by its score: $x(t) \approx \bar{x} + c_1(t) w_1 + \dots + c_k(t) w_k$. Here $\bar{x}$ is the mean removed before the analysis, $w_i$ is component $i$, and the score $c_i(t)$ is the projection of the centered observation onto $w_i$. All components together reproduce the data exactly. The first $k$ components give the closest approximation, in the least-squares sense, that any $k$ patterns can give, and the remainder is the error.

The names vary. The elements of $w_i$ are called loadings, or coefficients in MATLAB `pca`. In muscle synergy analysis the word weights is applied to the elements of $w_i$ by some authors and to the $c_i(t)$ by others, so check which is meant. ICA and NMF use a sum of the same form, with different rules for choosing the patterns.

</details>

<details class="faq">
<summary>How many components should be kept?</summary>

No single threshold is accepted. One common rule plots the eigenvalues in order (a scree plot) and keeps the components that come before the curve flattens. Another keeps the fewest components that reach a chosen cumulative fraction of variance. In the course template, a synthetic eight-channel EMG matrix is built from two synergies plus noise, and two components reach the 95 percent level. Raising the noise level moves a larger share of the variance into the trailing components.

Each kept component should have a physiological interpretation, such as co-activation of the stance-phase muscles. The reconstruction should also reproduce known features of the data in each channel, because a high total fraction of variance can coexist with a poorly reconstructed low-amplitude muscle. A component with small variance can still be of biological origin; recording a task that is expected to recruit it is the test.

</details>

<details class="faq">
<summary>Does a component that explains much of the variance correspond to a control strategy?</summary>

On its own, no. Two components that explain 95 percent of the variance establish that the sampled data lie close to a two-dimensional plane. Any rotated pair of axes in that plane explains the same total variance, and PCA returns the pair defined by its rules of maximum variance and orthogonality. Reading a component as a neural control strategy is a hypothesis, for example that a group of interneurons drives a fixed muscle pattern. Support comes from evidence outside the decomposition, such as the same component recurring across standing balance, walking and running.

The components also depend on the experimental design. If every trial is the same task, one component accounts for nearly all the variance and the others describe small trial-to-trial differences. Any feature of a component should also be visible in the raw data.

</details>

<details class="faq">
<summary>How do PCA, ICA and non-negative matrix factorization (NMF) differ?</summary>

All three methods approximate each observation as a weighted sum of a few fixed components, and they differ in the constraint that selects those components. In PCA the components are mutually orthogonal, the scores are uncorrelated, and the components are ordered by variance explained. Independent component analysis (ICA) makes the scores as statistically independent as possible, a stronger condition than uncorrelated, and its components can be non-orthogonal. NMF allows only zero or positive values in components and scores. ICA and NMF components are unordered.

Picture two muscles driven by two neural commands, each activating both muscles in a fixed ratio and recruited only positively. With one muscle on each axis, the observations fill a wedge. PCA returns the direction of greatest variance through the wedge and the perpendicular direction. NMF returns the two edges of the wedge, provided some observations lie near them.

</details>

<details class="faq">
<summary>Why is NMF used for muscle activity (EMG) data, and what are its limits?</summary>

An EMG envelope, the rectified and smoothed electrical signal recorded from a muscle, is never negative, and NMF imposes the same constraint on the model. Each component has one loading per muscle, and because the loadings and the scores are all zero or positive, a component can only add activity. Its loadings can then be interpreted as a muscle synergy, a group of muscles hypothesized to be recruited together by one neural command. PCA components are orthogonal and in general mix positive and negative loadings, so each is a blend of the underlying synergies.

Inhibition appears in EMG only as a drop in the activity of an already active muscle, so NMF represents it poorly. NMF solutions are also not unique in general: the iterative fit can depend on its starting values, so the fit is usually repeated from several random starts.

</details>

<details class="faq">
<summary>When do shear, sequences of transformations and changes of coordinate system come up in biomechanics?</summary>

Soft tissue deforms in shear, a rotation about any point other than the origin requires a sequence of transformations, and every multi-segment model uses several coordinate systems. A shear matrix maps the unit square to a parallelogram: layers slide parallel to one another and right angles change. A rigid body cannot shear, while skin and the fascicles of pennate muscle (muscle whose fibers attach at an angle to the tendon) shear during movement.

A rotation matrix rotates about the origin, so rotating a segment about a joint located elsewhere takes three steps: translate the joint to the origin, rotate, and translate back. In rigid-body models each segment has its own coordinate system that moves with it, and rotation matrices convert vectors between the segment and laboratory systems.

</details>

<details class="faq">
<summary>What is the inertia matrix of a rigid body, and what does its eigendecomposition give?</summary>

The rigid-body inertia matrix is a 3 by 3 symmetric matrix that describes how the mass distribution of a body resists rotational acceleration about any axis through its center of mass. The diagonal entries $I_{xx}$, $I_{yy}$ and $I_{zz}$ are the moments of inertia about the coordinate axes. The off-diagonal entries, called products of inertia, couple the axes: a torque about one axis also produces angular acceleration about another.

Every rigid body has three perpendicular principal axes, and the inertia matrix written in those axes is diagonal. The eigenvectors of the matrix are the principal axes and the eigenvalues are the principal moments of inertia. An elongated limb segment has one small eigenvalue, for rotation about its long axis, and two larger ones. Products of inertia appear whenever the coordinate axes, such as those of a CT scanner, differ from the principal axes.

</details>

<details class="faq">
<summary>How are the center of mass and the moment of inertia of a body measured?</summary>

The center of mass is located from a balance of moments, and the moment of inertia from the period of the body swinging as a pendulum. For a person lying on a board hinged at one end and resting on a force sensor at the other, the moments about the hinge sum to zero at rest, so the sensor force determines the position of the center of mass along the board.

For the moment of inertia, hang the body of mass $m$ from a pivot at distance $d$ from its center of mass and time the period $T$ of small swings: $I_{pivot} = m g d T^2/(4\pi^2)$. The parallel axis theorem, $I_{pivot} = I_{COM} + m d^2$, converts this to the value about the center of mass. The radius of gyration $k$, defined by $I = m k^2$, is the distance from the axis at which a point mass $m$ has the same moment of inertia.

</details>

<details class="faq">
<summary>What is the joint-space inertia matrix (mass matrix) of a two-link arm, and what are interaction torques?</summary>

The joint-space inertia matrix $M(q)$, also called the mass matrix, is the 2 by 2 matrix that relates the joint torques of a two-link arm to the angular accelerations of its shoulder ($q_1$) and elbow ($q_2$). It is a different object from the 3 by 3 rigid-body inertia matrix. In the equation of motion, $M(q)\ddot{q}$ plus velocity-dependent and gravity terms equals the joint torques. The entries of $M$ depend on the segment masses, lengths and moments of inertia and on $\cos q_2$, so $M$ changes with elbow posture.

The off-diagonal entry couples the joints: a torque at the shoulder alone also accelerates the elbow. The torque that motion of one segment produces at the other joint is called an interaction torque. Each eigenvector of $M$ is a combination of shoulder and elbow acceleration, and its eigenvalue is the effective inertia for that combination: a torque of given magnitude produces the largest acceleration along the eigenvector with the smaller eigenvalue.

</details>

Readings cited in these answers:

- Daffertshofer, A., Lamoth, C. J. C., Meijer, O. G., and Beek, P. J. (2004). PCA in studying coordination and variability: a tutorial. Clinical Biomechanics 19(4):415-428. <https://doi.org/10.1016/j.clinbiomech.2004.01.005>
