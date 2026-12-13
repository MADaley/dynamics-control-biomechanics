%% EX01_PERIODANDAMPLITUDE  Period of the pendulum against amplitude, mass and length.
% Lesson 1 of the web lab (Week 0 and Module 2). The simulated period is
% compared with the exact period from the elliptic integral and with the
% small-angle period 2 pi sqrt(L/g).
clear; close all;
here = fileparts(mfilename('fullpath'));                       % this file's folder (Run / F5)
if ~isfile(fullfile(here, '..', 'setupPendulumLab.m'))           % Run Section runs a temporary copy,
    here = fileparts(matlab.desktop.editor.getActiveFilename);   % so ask the Editor for the file
end
addpath(fullfile(here, '..'));
evalc('setupPendulumLab();');
S = daleyStyle('teaching');

%% ===== USER SETTINGS =====
ampsDeg = 5:5:175;          % start angles, at rest (deg)
lengths = [0.25 0.5 1];     % pendulum lengths to compare (m)
masses = [1 4];             % masses to compare (kg)

%% 1. Period against amplitude for each length
p = pend.defaults();
fig = figure('Name', 'ex01: period and amplitude');
ax = axes(fig); hold(ax, 'on');
for i = 1:numel(lengths)
    q = p; q.L = lengths(i);
    T = arrayfun(@(a) pend.period(q, [a*pi/180; 0]), ampsDeg);
    a = S.series(i);
    plot(ax, ampsDeg, T, a{:}, 'DisplayName', sprintf('L = %.2f m', q.L));
end
xlabel(ax, 'amplitude (deg)'); ylabel(ax, 'period (s)');
legend(ax, 'Location', 'northwest', 'Box', 'off');
S.apply(ax);

%% 2. Simulated, exact and small-angle periods for L = 1 m
fprintf('Small-angle period 2 pi sqrt(L/g) = %.4f s\n', 2*pi*sqrt(p.L/p.g));
fprintf('%10s %12s %12s\n', 'amplitude', 'simulated', 'exact');
for a = [10 30 90 170]
    fprintf('%8d deg %10.4f s %10.4f s\n', a, pend.period(p, [a*pi/180; 0]), pend.periodExact(p, a*pi/180));
end

%% 3. The mass cancels
for m = masses
    q = p; q.m = m;
    fprintf('m = %g kg: period from 30 deg = %.4f s\n', m, pend.period(q, [pi/6; 0]));
end
