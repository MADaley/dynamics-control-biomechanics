function T = period(p, x0, tMax)
%PERIOD  Time between the first two maxima of theta in a simulation.
%
%   T = pend.period(p, x0)
%   T = pend.period(p, x0, tMax)
%
%   The maxima are where omega crosses zero downward, located by ode45 event
%   detection. A start at rest with the angular acceleration negative counts
%   as the first maximum, so the result is the period at the start amplitude.
%   With damping this is the damped period. Returns NaN when fewer than two
%   maxima occur within tMax (default 60 s).

if nargin < 3, tMax = 60; end
opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-12, 'Events', @omegaDown);
[~, ~, te] = ode45(@(t, x) pend.rhs(t, x, p), [0 tMax], x0(:), opts);
te = te(te > 1e-9);
dx0 = pend.rhs(0, x0(:), p);
if x0(2) == 0 && dx0(2) < 0
    te = [0; te];
end
if numel(te) >= 2
    T = te(2) - te(1);
else
    T = NaN;
end
end

function [value, isterminal, direction] = omegaDown(~, x)
value = x(2);
isterminal = 0;
direction = -1;
end
