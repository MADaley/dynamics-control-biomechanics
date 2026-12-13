function [th, every] = equilibria(p, window)
%EQUILIBRIA  Equilibrium angles of the pendulum within a window.
%
%   [th, every] = pend.equilibria(p, [a b])
%
%   Solves -m g L sin(theta) - k (theta - thetaRef) = 0 for theta in [a, b]
%   (rad). th is a sorted column. every = true when no torque acts at any
%   angle (g = 0 and k = 0); th is then empty.
%   With k > 0 every root satisfies |theta - thetaRef| <= m g L / k, so the
%   search covers that interval only: sign changes on a 0.005 rad grid,
%   refined with fzero. With k = 0 the roots are the multiples of pi.

G = p.m * p.g * p.L;
a = window(1); b = window(2);
every = false;
if p.k == 0
    if G == 0, th = zeros(0, 1); every = true; return; end
    n = ceil(a/pi - 1e-12):floor(b/pi + 1e-12);
    th = n(:) * pi;
    return
end
if G == 0
    th = p.thetaRef(p.thetaRef >= a & p.thetaRef <= b);
    th = th(:);
    return
end
lo = max(a, p.thetaRef - G/p.k - 1e-9);
hi = min(b, p.thetaRef + G/p.k + 1e-9);
th = zeros(0, 1);
if lo > hi, return; end
f = @(x) -G*sin(x) - p.k*(x - p.thetaRef);
N = max(50, ceil((hi - lo) / 0.005));
xs = lo + (hi - lo) * (0:N)' / N;
fs = f(xs);
zeroOpts = optimset('TolX', 1e-15);
for i = 1:N
    if fs(i) == 0
        th(end+1, 1) = xs(i); %#ok<AGROW>
    elseif fs(i) * fs(i+1) < 0
        th(end+1, 1) = fzero(f, [xs(i) xs(i+1)], zeroOpts); %#ok<AGROW>
    end
end
if fs(end) == 0, th(end+1, 1) = xs(end); end
th = uniquetol(sort(th), 1e-9, 'DataScale', 1);
end
