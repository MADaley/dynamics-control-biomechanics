%% EX06_KICKTOLERANCE  Largest kick an upright posture survives, against stiffness and damping.
% Lesson 6 of the web lab (Module 10). A kick fails when the pendulum tilts
% more than 90 deg from the reference. Bisection finds the largest kick.
clear; close all;
here = fileparts(mfilename('fullpath'));                       % this file's folder (Run / F5)
if ~isfile(fullfile(here, '..', 'setupPendulumLab.m'))           % Run Section runs a temporary copy,
    here = fileparts(matlab.desktop.editor.getActiveFilename);   % so ask the Editor for the file
end
addpath(fullfile(here, '..'));
evalc('setupPendulumLab();');
S = daleyStyle('teaching');

%% ===== USER SETTINGS =====
kGrid = 10:5:60;            % spring stiffness values (N m/rad)
bGrid = 0:1:6;              % damping values (N m s/rad)

%% 1. Map of the largest kick
p = pend.defaults(); p.thetaRef = pi;
M = NaN(numel(bGrid), numel(kGrid));
for i = 1:numel(bGrid)
    for j = 1:numel(kGrid)
        q = p; q.b = bGrid(i); q.k = kGrid(j);
        M(i, j) = pend.maxKick(q);
    end
end
fig = figure('Name', 'ex06: kick tolerance');
ax = axes(fig);
imagesc(ax, kGrid, bGrid, M); axis(ax, 'xy');
colormap(ax, [linspace(0.93, S.col.navy(1), 64)', linspace(0.95, S.col.navy(2), 64)', linspace(0.97, S.col.navy(3), 64)']);
cb = colorbar(ax); cb.Label.String = 'largest kick (rad/s)'; cb.Box = 'off';
xlabel(ax, 'spring stiffness k (N m/rad)'); ylabel(ax, 'damping b (N m s/rad)');
S.apply(ax);

%% 2. Check against the energy bound without damping
q = p; q.k = 20; q.b = 0;
dV = q.m*q.g*q.L*(cos(pi/2) - 1) + 0.5*q.k*(pi/2)^2;
fprintf('k = 20, b = 0: bisection %.4f rad/s, energy bound %.4f rad/s\n', pend.maxKick(q), sqrt(2*dV/(q.m*q.L^2)));
