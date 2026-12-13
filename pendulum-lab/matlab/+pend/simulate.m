function out = simulate(p, x0, tEnd, opts)
%SIMULATE  Simulate the pendulum with ode45, with optional kicks.
%
%   out = pend.simulate(p, x0, tEnd)
%   out = pend.simulate(p, x0, tEnd, opts)
%
%   x0     start state [theta0; omega0] (rad, rad/s)
%   tEnd   duration (s)
%   opts   struct with optional fields
%            dt     output step (s), default 0.01
%            kicks  struct array with fields t (s) and dOmega (rad/s); each
%                   kick changes omega at time t, and a sample at a kick time
%                   reports the state after the kick (as in js/pendsim.js)
%            relTol, absTol  ode45 tolerances, default 1e-10 and 1e-12
%   out    struct of columns: t, theta, omega, dissipated (energy removed by
%          the damper, J) and kickWork (energy added by kicks, J)

if nargin < 4, opts = struct(); end
dt = getOpt(opts, 'dt', 0.01);
kicks = getOpt(opts, 'kicks', struct('t', {}, 'dOmega', {}));
odeOpts = odeset('RelTol', getOpt(opts, 'relTol', 1e-10), 'AbsTol', getOpt(opts, 'absTol', 1e-12));

if ~isempty(kicks)
    [~, order] = sort([kicks.t]);
    kicks = kicks(order);
end
n = round(tEnd / dt);
tGrid = (0:n)' * dt;
X = zeros(n + 1, 3);
kickWork = zeros(n + 1, 1);
J = p.m * p.L^2;

x = [x0(:); 0];   % augmented state [theta; omega; W]
t = 0; wk = 0; ki = 1; i = 1;
while i <= n + 1
    % Segment end: the next kick within the run, or the end of the run.
    if ki <= numel(kicks) && kicks(ki).t <= tEnd + 1e-12
        tb = kicks(ki).t; last = false;
    else
        tb = tEnd; last = true;
    end
    % Samples of this segment: t <= sample < tb (the last segment includes tEnd).
    in = i:n + 1;
    if last
        sel = in(tGrid(in) <= tb + 1e-12);
    else
        sel = in(tGrid(in) < tb - 1e-12);
    end
    if tb > t
        sol = ode45(@(tt, xx) pend.rhs(tt, xx, p), [t tb], x, odeOpts);
        if ~isempty(sel)
            X(sel, :) = deval(sol, tGrid(sel))';
            % deval at the segment start returns x itself
        end
        x = sol.y(:, end);
    elseif ~isempty(sel)
        X(sel, :) = repmat(x', numel(sel), 1);
    end
    kickWork(sel) = wk;
    if ~isempty(sel), i = sel(end) + 1; end
    t = tb;
    if last, break; end
    % Apply the kick.
    w1 = x(2) + kicks(ki).dOmega;
    wk = wk + 0.5 * J * (w1^2 - x(2)^2);
    x(2) = w1;
    ki = ki + 1;
end
out = struct('t', tGrid, 'theta', X(:, 1), 'omega', X(:, 2), ...
    'dissipated', X(:, 3), 'kickWork', kickWork);
end

function v = getOpt(s, name, default)
if isfield(s, name) && ~isempty(s.(name)), v = s.(name); else, v = default; end
end
