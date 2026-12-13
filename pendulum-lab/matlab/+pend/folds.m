function F = folds(p)
%FOLDS  Reference angles at which an equilibrium disappears in a fold.
%
%   F = pend.folds(p)
%
%   For 0 < k < m g L, sweeping thetaRef moves each equilibrium until its
%   net stiffness m g L cos(theta) + k reaches zero, where it meets an
%   unstable equilibrium and both disappear (a fold, or saddle-node,
%   bifurcation). Returns a table with columns thetaRef and theta (rad) for
%   the two folds nearest thetaRef = pi, sorted by thetaRef; empty otherwise.

G = p.m * p.g * p.L;
F = table('Size', [0 2], 'VariableTypes', {'double','double'}, 'VariableNames', {'thetaRef','theta'});
if ~(p.k > 0) || p.k >= G, return; end
th = acos(-p.k / G) * [-1; 1];
ref = th + G * sin(th) / p.k;
shift = 2*pi * round((pi - ref) / (2*pi));
F = sortrows(table(ref + shift, th + shift, 'VariableNames', {'thetaRef','theta'}), 'thetaRef');
end
