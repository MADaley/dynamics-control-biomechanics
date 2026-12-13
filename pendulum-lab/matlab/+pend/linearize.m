function L = linearize(p, thStar)
%LINEARIZE  Linearization of the pendulum about an equilibrium angle.
%
%   L = pend.linearize(p, thStar)
%
%   Small motions x = theta - thStar follow J x'' + b x' + kappa x = 0, with
%   J = m L^2 and the net stiffness kappa = m g L cos(thStar) + k. In state
%   form, A = [0 1; -kappa/J -b/J], with eigenvalues
%     lambda = (-b +/- sqrt(b^2 - 4 J kappa)) / (2 J),
%   ordered lambda(1) = (tr + sqrt(disc))/2 as in js/pendsim.js.
%   Fields: thetaStar, J, kappa, A, lambda (2x1 complex), cls (class name),
%   stable, omegaN (rad/s), zeta, periodSmall (2 pi / omegaN, s),
%   periodDamped (s), criticalDamping (b at zeta = 1, N m s/rad).

J = p.m * p.L^2;
G = p.m * p.g * p.L;
kappa = G * cos(thStar) + p.k;
tr = -p.b / J;
dt = kappa / J;
disc = tr^2 - 4*dt;
lambda = [(tr + sqrt(complex(disc))) / 2; (tr - sqrt(complex(disc))) / 2];
if disc >= 0, lambda = real(lambda); end

tolDisc = 1e-12 * max([tr^2, 4*abs(dt), realmin]);
if abs(kappa) <= 1e-12 * max(1, abs(G) + abs(p.k))
    cls = "degenerate (no net stiffness)"; stable = false;
elseif kappa < 0
    cls = "saddle"; stable = false;
elseif p.b == 0
    cls = "center"; stable = false;
elseif p.b > 0
    stable = true;
    if abs(disc) <= tolDisc
        cls = "stable node, critically damped";
    elseif disc < 0
        cls = "stable focus";
    else
        cls = "stable node";
    end
else
    stable = false;
    if disc < 0, cls = "unstable focus"; else, cls = "unstable node"; end
end

L.thetaStar = thStar;
L.J = J;
L.kappa = kappa;
L.A = [0 1; -kappa/J -p.b/J];
L.lambda = lambda;
L.cls = cls;
L.stable = stable;
if kappa > 0
    L.omegaN = sqrt(kappa / J);
    L.zeta = p.b / (2*sqrt(J*kappa));
    L.periodSmall = 2*pi / L.omegaN;
    L.criticalDamping = 2*sqrt(J*kappa);
    if L.zeta < 1
        L.periodDamped = 2*pi / (L.omegaN*sqrt(1 - L.zeta^2));
    else
        L.periodDamped = NaN;
    end
else
    [L.omegaN, L.zeta, L.periodSmall, L.periodDamped, L.criticalDamping] = deal(NaN);
end
end
