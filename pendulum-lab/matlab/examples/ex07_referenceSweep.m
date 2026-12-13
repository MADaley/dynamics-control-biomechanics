%% EX07_REFERENCESWEEP  Sweeping the spring reference: fold bifurcations and hysteresis.
% Lesson 7 of the web lab (Module 4). With k < m g L the equilibrium curve
% against the reference angle folds. A slow sweep up and back down makes the
% pendulum jump at the folds, at different reference angles in each direction.
clear; close all;
here = fileparts(mfilename('fullpath'));                       % this file's folder (Run / F5)
if ~isfile(fullfile(here, '..', 'setupPendulumLab.m'))           % Run Section runs a temporary copy,
    here = fileparts(matlab.desktop.editor.getActiveFilename);   % so ask the Editor for the file
end
addpath(fullfile(here, '..'));
evalc('setupPendulumLab();');
S = daleyStyle('teaching');

%% ===== USER SETTINGS =====
k = 5;                       % spring stiffness, below m g L (N m/rad)
b = 1;                       % damping (N m s/rad)
rateDeg = 20;                % sweep rate of the reference (deg/s)

%% 1. Equilibrium curve against the reference angle, and its folds
p = pend.defaults(); p.k = k; p.b = b;
G = p.m*p.g*p.L;
segs = pend.branches(p, "thetaRef", [-2*pi - G/k, 2*pi + G/k], [-2*pi 2*pi], 2400);
F = pend.folds(p);
disp(table(F.thetaRef*180/pi, F.theta*180/pi, 'VariableNames', {'thetaRef_deg', 'theta_deg'}));

%% 2. Slow sweep from 0 to 360 deg and back
T = 360 / rateDeg;                                        % duration of each half (s)
ref = @(t) (rateDeg*pi/180) * (t .* (t <= T) + (2*T - t) .* (t > T));
opts = odeset('RelTol', 1e-8, 'AbsTol', 1e-10, 'MaxStep', 0.02);
[t, X] = ode45(@(t, x) sweepRhs(t, x, p, ref), [0 2*T], [0; 0], opts);

fig = figure('Name', 'ex07: reference sweep');
ax = axes(fig); hold(ax, 'on');
for s = segs
    if s.stable, a = S.series(1); else, a = S.series(4); a{2} = S.col.magenta; end
    plot(ax, s.x*180/pi, s.y*180/pi, a{:});
end
up = t <= T;
a = S.series(3); plot(ax, ref(t(up))*180/pi, X(up, 1)*180/pi, a{:}, 'DisplayName', 'sweep up');
a = S.series(5); plot(ax, ref(t(~up))*180/pi, X(~up, 1)*180/pi, a{:}, 'DisplayName', 'sweep down');
xlim(ax, [-10 370]);
legend(ax, findobj(ax, '-regexp', 'DisplayName', 'sweep'), 'Location', 'southeast', 'Box', 'off');
xlabel(ax, 'spring reference angle (deg)'); ylabel(ax, 'angle (deg)');
S.apply(ax);

function dx = sweepRhs(t, x, p, ref)
p.thetaRef = ref(t);
dx = pend.rhs(t, x, p);
end
