%% EX04_SPRINGHOLDSUPRIGHT  A spring at the pivot holds the pendulum upright when k > m g L.
% Lesson 4 of the web lab (Modules 4 and 6). With the reference at 180 deg,
% the upright posture has net stiffness k - m g L. Below m g L it becomes a
% saddle and two tilted equilibria appear: a pitchfork bifurcation.
clear; close all;
here = fileparts(mfilename('fullpath'));                       % this file's folder (Run / F5)
if ~isfile(fullfile(here, '..', 'setupPendulumLab.m'))           % Run Section runs a temporary copy,
    here = fileparts(matlab.desktop.editor.getActiveFilename);   % so ask the Editor for the file
end
addpath(fullfile(here, '..'));
evalc('setupPendulumLab();');
S = daleyStyle('teaching');

%% ===== USER SETTINGS =====
kValues = [20 5];           % spring stiffness of the two runs (N m/rad)
b = 1;                      % damping (N m s/rad)
x0 = [170*pi/180; 0];       % start state (rad, rad/s)
tEnd = 8;                   % duration (s)

%% 1. Equilibrium branches against k (pitchfork)
p = pend.defaults(); p.thetaRef = pi; p.b = b;
segs = pend.branches(p, "k", [-20 380]*pi/180, [0 40]);
fig = figure('Name', 'ex04: spring holds the pendulum upright', 'Position', [100 100 1000 420]);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact');
ax = nexttile(tl); hold(ax, 'on');
for s = segs
    if s.stable, a = S.series(1); else, a = S.series(4); a{2} = S.col.magenta; end
    plot(ax, s.x, s.y*180/pi, a{:});
end
xline(ax, p.m*p.g*p.L, ':', 'k = m g L', 'Color', S.col.grey, 'LineWidth', 1);
xlabel(ax, 'spring stiffness k (N m/rad)'); ylabel(ax, 'equilibrium angle (deg)');
title(ax, 'thick: stable, thin: unstable');
S.apply(ax);

%% 2. Runs above and below the critical stiffness
ax = nexttile(tl); hold(ax, 'on');
for i = 1:numel(kValues)
    q = p; q.k = kValues(i);
    out = pend.simulate(q, x0, tEnd);
    a = S.series(i);
    plot(ax, out.t, out.theta*180/pi, a{:}, 'DisplayName', sprintf('k = %g N m/rad', q.k));
    L = pend.linearize(q, pi);
    fprintf('k = %g: upright eigenvalues %s and %s (%s)\n', q.k, num2str(L.lambda(1), 3), num2str(L.lambda(2), 3), L.cls);
end
xlabel(ax, 'time (s)'); ylabel(ax, 'angle (deg)');
legend(ax, 'Location', 'best', 'Box', 'off');
S.apply(ax);
q = p; q.k = 5;
fprintf('Equilibria at k = 5 (upright and the two tilted ones): %s deg\n', mat2str(round(pend.equilibria(q, [0 2*pi])'*180/pi, 1)));
