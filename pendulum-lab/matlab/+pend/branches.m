function segs = branches(p, param, thWindow, pRange, n)
%BRANCHES  Curves of equilibria against the spring stiffness or reference angle.
%
%   segs = pend.branches(p, param, [a b], [pMin pMax])
%   segs = pend.branches(p, param, [a b], [pMin pMax], n)
%
%   Uses the closed forms of the equilibrium condition, over n + 1 angles
%   theta in [a, b] (default n = 1200):
%     param "k":        k(theta) = -m g L sin(theta) / (theta - thetaRef)
%     param "thetaRef": thetaRef(theta) = theta + m g L sin(theta) / k
%   segs is a struct array of polylines with fields x (parameter), y (theta)
%   and stable (net stiffness m g L cos(theta) + k > 0), split where the
%   stability changes or the parameter leaves [pMin, pMax]. For param "k"
%   with sin(thetaRef) = 0, theta = thetaRef is an equilibrium for every k
%   and is added as a constant branch.

if nargin < 5, n = 1200; end
G = p.m * p.g * p.L;
th = linspace(thWindow(1), thWindow(2), n + 1)';
if param == "k"
    d = th - p.thetaRef;
    v = -G * sin(th) ./ d;
    v(abs(d) < 1e-9) = NaN;
    kk = v;
else
    if p.k > 0, v = th + G * sin(th) / p.k; else, v = NaN(size(th)); end
    kk = p.k * ones(size(th));
end
stable = G * cos(th) + kk > 0;
ok = isfinite(v) & v >= pRange(1) & v <= pRange(2);

segs = struct('x', {}, 'y', {}, 'stable', {});
cur = [];
for i = 1:numel(th)
    if ~ok(i)
        segs = flush(segs, cur); cur = [];
        continue
    end
    if ~isempty(cur) && cur.stable ~= stable(i)
        cur.x(end+1) = v(i); cur.y(end+1) = th(i);
        segs = flush(segs, cur); cur = [];
    end
    if isempty(cur), cur = struct('x', [], 'y', [], 'stable', stable(i)); end
    cur.x(end+1) = v(i); cur.y(end+1) = th(i);
end
segs = flush(segs, cur);

% Constant branch theta = thetaRef when sin(thetaRef) = 0.
if param == "k" && abs(sin(p.thetaRef)) < 1e-12 && p.thetaRef >= thWindow(1) && p.thetaRef <= thWindow(2)
    kc = -G * cos(p.thetaRef);          % the net stiffness changes sign at k = kc
    lo = max(pRange(1), min(pRange(2), kc));
    if kc > pRange(1)
        segs(end+1) = struct('x', [pRange(1) lo], 'y', p.thetaRef*[1 1], 'stable', false);
    end
    if pRange(2) > lo
        segs(end+1) = struct('x', [lo pRange(2)], 'y', p.thetaRef*[1 1], 'stable', true);
    end
end
end

function segs = flush(segs, cur)
if ~isempty(cur) && numel(cur.x) > 1
    segs(end+1) = cur;
end
end
