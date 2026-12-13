%% EX03_PHASEPORTRAIT  Phase portrait of the pendulum: center, saddle and separatrix.
% Lesson 3 of the web lab (Module 3). Trajectories inside the dotted energy
% level of the upright position swing; trajectories outside it rotate.
clear; close all;
here = fileparts(mfilename('fullpath'));                       % this file's folder (Run / F5)
if ~isfile(fullfile(here, '..', 'setupPendulumLab.m'))           % Run Section runs a temporary copy,
    here = fileparts(matlab.desktop.editor.getActiveFilename);   % so ask the Editor for the file
end
addpath(fullfile(here, '..'));
evalc('setupPendulumLab();');
S = daleyStyle('teaching');

%% ===== USER SETTINGS =====
starts = [30 0; 90 0; 170 0; 0 6.5];   % start states (deg, rad/s); the last one rotates
tEnd = 6;                              % duration of each run (s)
bDamped = 0.3;                         % damping for the second panel (N m s/rad)

%% 1. Undamped and damped portraits
p = pend.defaults();
fig = figure('Name', 'ex03: phase portrait', 'Position', [100 100 1000 420]);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact');
for panel = 1:2
    q = p; if panel == 2, q.b = bDamped; end
    runs = arrayfun(@(i) pend.simulate(q, [starts(i,1)*pi/180; starts(i,2)], tEnd), 1:size(starts, 1));
    ax = nexttile(tl);
    plotPhasePortrait(ax, q, runs, [-210 400]);
    title(ax, sprintf('b = %.1f N m s/rad', q.b));
end

%% 2. Growth of a small tilt from upright
for tilt = [1 0.01]
    opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-12, 'Events', @reachesHorizontal);
    [~, ~, te] = ode45(@(t, x) pend.rhs(t, x, p), [0 60], [pi - tilt*pi/180; 0], opts);
    fprintf('Tilt %.2f deg from upright: falls to horizontal in %.2f s\n', tilt, te);
end
fprintf('A tilt grows by a factor e every 1/sqrt(g/L) = %.2f s\n', 1/sqrt(p.g/p.L));

function [value, isterminal, direction] = reachesHorizontal(~, x)
% Event: the pendulum has tilted 90 deg from upright.
value = abs(x(1) - pi) - pi/2;
isterminal = 1;
direction = 1;
end
