function [dwMax, th0] = maxKick(p, opts)
%MAXKICK  Largest kick that keeps the pendulum within a limit of its reference.
%
%   [dwMax, th0] = pend.maxKick(p)
%   [dwMax, th0] = pend.maxKick(p, opts)
%
%   The pendulum starts at rest at th0, the stable equilibrium nearest
%   thetaRef, and receives one kick dOmega in direction opts.dir. The kick
%   fails if |theta - thetaRef| exceeds opts.limit within opts.horizon.
%   Bisection to opts.tol gives the largest kick that does not fail.
%   dwMax = 0 when no stable equilibrium lies within the limit, Inf when no
%   kick up to opts.maxKick fails.
%   opts fields (defaults): limit (pi/2 rad), dir (+1), tol (1e-4 rad/s),
%   horizon (10 s), maxKick (64 rad/s).

if nargin < 2, opts = struct(); end
limit = getOpt(opts, 'limit', pi/2);
dir = getOpt(opts, 'dir', 1);
tol = getOpt(opts, 'tol', 1e-4);
horizon = getOpt(opts, 'horizon', 10);
cap = getOpt(opts, 'maxKick', 64);

% Stable equilibrium nearest the reference.
eq = pend.equilibria(p, p.thetaRef + [-2*pi, 2*pi]);
th0 = NaN; best = Inf;
for v = eq'
    Lin = pend.linearize(p, v);
    if Lin.kappa > 0 && abs(v - p.thetaRef) < best
        th0 = v; best = abs(v - p.thetaRef);
    end
end
if isnan(th0) || best >= limit
    dwMax = 0;
    return
end

odeOpts = odeset('RelTol', 1e-10, 'AbsTol', 1e-12, ...
    'Events', @(t, x) leaves(t, x, p.thetaRef, limit));
fails = @(dw) failsAfterKick(p, th0, dir*dw, horizon, odeOpts);
lo = 0; hi = 1;
while ~fails(hi)
    lo = hi; hi = 2*hi;
    if hi > cap, dwMax = Inf; return; end
end
while hi - lo > tol
    m = 0.5*(lo + hi);
    if fails(m), hi = m; else, lo = m; end
end
dwMax = lo;
end

function tf = failsAfterKick(p, th0, w0, horizon, odeOpts)
[~, ~, te] = ode45(@(t, x) pend.rhs(t, x, p), [0 horizon], [th0; w0], odeOpts);
tf = ~isempty(te);
end

function [value, isterminal, direction] = leaves(~, x, thRef, limit)
value = limit - abs(x(1) - thRef);
isterminal = 1;
direction = -1;
end

function v = getOpt(s, name, default)
if isfield(s, name) && ~isempty(s.(name)), v = s.(name); else, v = default; end
end
