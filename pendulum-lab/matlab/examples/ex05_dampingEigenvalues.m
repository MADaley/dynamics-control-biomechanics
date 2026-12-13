%% EX05_DAMPINGEIGENVALUES  Damping as derivative feedback: eigenvalues and overshoot.
% Lesson 5 of the web lab (Module 6, also Module 2). About the upright
% posture with k = 20 N m/rad, the eigenvalues move on a circle as b grows,
% meet at critical damping and then split along the real axis.
clear; close all;
here = fileparts(mfilename('fullpath'));                       % this file's folder (Run / F5)
if ~isfile(fullfile(here, '..', 'setupPendulumLab.m'))           % Run Section runs a temporary copy,
    here = fileparts(matlab.desktop.editor.getActiveFilename);   % so ask the Editor for the file
end
addpath(fullfile(here, '..'));
evalc('setupPendulumLab();');
S = daleyStyle('teaching');

%% ===== USER SETTINGS =====
k = 20;                      % spring stiffness (N m/rad)
bPath = linspace(0, 10, 400);% damping values for the eigenvalue path (N m s/rad)
x0 = [160*pi/180; 0];        % start state (rad, rad/s)
tEnd = 6;                    % duration (s)

%% 1. Eigenvalue path against damping
p = pend.defaults(); p.thetaRef = pi; p.k = k;
lam = zeros(2, numel(bPath));
for i = 1:numel(bPath)
    q = p; q.b = bPath(i);
    L = pend.linearize(q, pi);
    lam(:, i) = L.lambda;
end
bc = pend.linearize(p, pi).criticalDamping;
fig = figure('Name', 'ex05: damping and eigenvalues', 'Position', [100 100 1000 420]);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact');
ax = nexttile(tl); hold(ax, 'on');
plot(ax, real(lam'), imag(lam'), 'Color', S.col.grey, 'LineWidth', 0.8);
xline(ax, 0, ':', 'stability boundary', 'Color', S.col.grey, 'LineWidth', 1);
xlabel(ax, 'Re \lambda (1/s)'); ylabel(ax, 'Im \lambda (1/s)');
S.apply(ax);

%% 2. Responses below, at and above critical damping
ax2 = nexttile(tl); hold(ax2, 'on');
bShow = [0.25 1 1.5] * bc;           % under, at and over critical damping, all within bPath
for i = 1:numel(bShow)
    q = p; q.b = bShow(i);
    out = pend.simulate(q, x0, tEnd);
    a = S.series(i);
    plot(ax2, out.t, out.theta*180/pi, a{:}, 'DisplayName', sprintf('b = %.2f N m s/rad', q.b));
    Lq = pend.linearize(q, pi);
    plot(ax, real(Lq.lambda), imag(Lq.lambda), 'o', 'MarkerFaceColor', S.order(i,:), 'MarkerEdgeColor', 'none');
end
yline(ax2, 180, ':', 'Color', S.col.grey, 'LineWidth', 1, 'HandleVisibility', 'off');
xlabel(ax2, 'time (s)'); ylabel(ax2, 'angle (deg)');
legend(ax2, 'Location', 'southeast', 'Box', 'off');
S.apply(ax2);
fprintf('Critical damping 2 sqrt(J (k - m g L)) = %.3f N m s/rad\n', bc);
