%% EX02_DAMPINGANDENERGY  Energy of a damped pendulum, and the energy balance.
% Lesson 2 of the web lab (Module 2). The damper removes energy at the rate
% b omega^2; kicks add energy. The total, plus the energy removed, minus the
% energy added, equals the starting energy.
clear; close all;
here = fileparts(mfilename('fullpath'));                       % this file's folder (Run / F5)
if ~isfile(fullfile(here, '..', 'setupPendulumLab.m'))           % Run Section runs a temporary copy,
    here = fileparts(matlab.desktop.editor.getActiveFilename);   % so ask the Editor for the file
end
addpath(fullfile(here, '..'));
evalc('setupPendulumLab();');
S = daleyStyle('teaching');

%% ===== USER SETTINGS =====
b = 0.5;                          % damping (N m s/rad)
x0 = [60*pi/180; 0];              % start state (rad, rad/s)
tEnd = 10;                        % duration (s)
kicks = struct('t', {3.1, 6.2}, 'dOmega', {0.5, 0.5});   % kicks (s, rad/s)

%% 1. Simulate
p = pend.defaults(); p.b = b;
out = pend.simulate(p, x0, tEnd, struct('kicks', kicks));

%% 2. Plot the energy terms
plotEnergy(figure('Name', 'ex02: damping and energy'), p, out);

%% 3. Energy balance
E = pend.energy(p, out.theta, out.omega);
balance = E.total + out.dissipated - out.kickWork - E.total(1);
fprintf('Damping ratio about hanging: %.3f\n', pend.linearize(p, 0).zeta);
fprintf('Energy at start %.3f J, at %g s %.3f J\n', E.total(1), tEnd, E.total(end));
fprintf('Largest energy balance error: %.1e J\n', max(abs(balance)));
