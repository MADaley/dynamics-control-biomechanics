function plotBranches(ax, segs, xScale)
%PLOTBRANCHES  Equilibrium branches from pend.branches, styled as in the web lab.
%
%   plotBranches(ax, segs)
%   plotBranches(ax, segs, xScale)
%
%   Stable branches thick, unstable branches thin in magenta, with the
%   equilibrium angle in degrees. xScale multiplies the parameter values
%   (default 1; use 180/pi to show a reference angle in degrees).

if nargin < 3, xScale = 1; end
S = daleyStyle('teaching');
hold(ax, 'on');
for s = segs
    if s.stable, a = S.series(1); else, a = S.series(4); a{2} = S.col.magenta; end
    plot(ax, s.x*xScale, s.y*180/pi, a{:});
end
end
