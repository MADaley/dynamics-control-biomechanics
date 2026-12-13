%% EXPORTWEBREFERENCE  Export settings and reference results for the web lab.
% Purpose : write the settings table, the defaults and a set of reference
%           cases from the MATLAB toolkit, so the web lab uses the same
%           settings and its tests can check its simulator against MATLAB.
% Outputs : data/reference.json (settings and reference cases, read by
%                                tests/test_pendsim.mjs)
%           js/defaults.js      (defaults and settings table only, loaded by
%                                the page)
%           Both are in the lab folder, one level above matlab/.
% Run     : after any change to +pend.

clear; close all;
root = fullfile(fileparts(mfilename('fullpath')), '..');
addpath(root);
setupPendulumLab();

%% ===== USER SETTINGS: reference cases =====
tEnd = 6;          % duration of each trajectory case (s)
dtOut = 0.05;      % output step of each trajectory case (s)

%% 1. Settings and defaults
[p0, x00, spec] = pend.defaults();
ref.generatedBy = "tools/exportWebReference.m";
ref.matlabVersion = string(version);
ref.defaults = struct('p', p0, 'x0', x00');
ref.spec = table2struct(spec);

%% 2. Trajectory cases: name, parameter changes, start state, kicks
noKick = struct('t', {}, 'dOmega', {});
kicks = struct('t', {0.73, 1.51, 2.25}, 'dOmega', {0.5, 0.5, -1.0});
trajDefs = {
  "hanging, 30 deg",                 struct(),                                       [pi/6; 0],        noKick
  "large amplitude, 170 deg",        struct(),                                       [170*pi/180; 0],  noKick
  "damped, b = 0.5",                 struct('b', 0.5),                               [pi/3; 0],        noKick
  "upright, k = 20 > mgL",           struct('thetaRef', pi, 'k', 20, 'b', 1),        [pi - 0.3; 0],    noKick
  "upright, k = 5 < mgL",            struct('thetaRef', pi, 'k', 5, 'b', 1),         [pi - 0.05; 0],   noKick
  "kicks, b = 0.2",                  struct('b', 0.2),                               [0; 0],           kicks
  "gravity off",                     struct('g', 0, 'k', 10, 'thetaRef', 1, 'b', 0.3), [-1; 2],        noKick
  "spinning, omega0 = 7",            struct(),                                       [0; 7],           noKick
  "heavy and short",                 struct('m', 2.5, 'L', 0.4, 'k', 3, 'b', 0.4, 'thetaRef', 0.5), [2.5; -1], noKick
};
traj = cell(size(trajDefs, 1), 1);
for i = 1:size(trajDefs, 1)
    p = withChanges(p0, trajDefs{i, 2});
    out = pend.simulate(p, trajDefs{i, 3}, tEnd, struct('dt', dtOut, 'kicks', trajDefs{i, 4}));
    traj{i} = struct('name', trajDefs{i, 1}, 'p', p, 'x0', trajDefs{i, 3}', 'tEnd', tEnd, ...
        'dt', dtOut, 'kicks', trajDefs{i, 4}, 't', out.t', 'theta', out.theta', ...
        'omega', out.omega', 'dissipated', out.dissipated', 'kickWork', out.kickWork');
end
ref.trajectories = traj;

%% 3. Equilibria and linearizations
eqDefs = {
  struct(),                                  [-4 4]
  struct('thetaRef', pi, 'k', 5),            [-1 8]
  struct('thetaRef', pi, 'k', 20),           [-1 8]
  struct('thetaRef', 2.0, 'k', 3, 'b', 0.5), [-7 7]
  struct('thetaRef', 0.4, 'k', 2, 'm', 2),   [-10 10]
  struct('g', 0, 'k', 4, 'thetaRef', -0.7),  [-4 4]
};
eqc = cell(size(eqDefs, 1), 1);
for i = 1:size(eqDefs, 1)
    p = withChanges(p0, eqDefs{i, 1});
    th = pend.equilibria(p, eqDefs{i, 2});
    lin = cell(numel(th), 1);
    for j = 1:numel(th)
        Lj = pend.linearize(p, th(j));
        lin{j} = struct('thetaStar', th(j), 'kappa', Lj.kappa, 'lambdaRe', real(Lj.lambda)', ...
            'lambdaIm', imag(Lj.lambda)', 'cls', Lj.cls, 'omegaN', Lj.omegaN, 'zeta', Lj.zeta);
    end
    eqc{i} = struct('p', p, 'window', eqDefs{i, 2}, 'theta', th', 'lin', {lin});
end
ref.equilibria = eqc;

%% 4. Periods: simulated (ode45 events) and exact (elliptic integral)
amps = [5 30 90 150 170] * pi/180;
per = cell(numel(amps) + 2, 1);
for i = 1:numel(amps)
    per{i} = struct('p', p0, 'x0', [amps(i) 0], 'T', pend.period(p0, [amps(i); 0]), ...
        'Texact', pend.periodExact(p0, amps(i)));
end
pd = withChanges(p0, struct('b', 0.3));
per{end-1} = struct('p', pd, 'x0', [1 0], 'T', pend.period(pd, [1; 0]), 'Texact', NaN);
ps = withChanges(p0, struct('thetaRef', pi, 'k', 20, 'b', 0.5));
per{end} = struct('p', ps, 'x0', [pi - 0.4 0], 'T', pend.period(ps, [pi - 0.4; 0]), 'Texact', NaN);
ref.periods = per;

%% 5. Largest kick that keeps the pendulum within 90 deg of the reference
kickDefs = {
  struct('thetaRef', pi, 'k', 20, 'b', 0)
  struct('thetaRef', pi, 'k', 20, 'b', 2)
  struct('thetaRef', pi, 'k', 40, 'b', 1)
  struct('thetaRef', pi, 'k', 5, 'b', 1)
  struct('thetaRef', 0, 'k', 0, 'b', 0.5)
};
mk = cell(numel(kickDefs), 1);
for i = 1:numel(kickDefs)
    p = withChanges(p0, kickDefs{i});
    [v, th0] = pend.maxKick(p);
    mk{i} = struct('p', p, 'value', v, 'start', th0);
end
ref.maxKick = mk;

%% 6. Folds of the equilibrium curve against the reference angle
pf = withChanges(p0, struct('k', 5, 'b', 1));
F = pend.folds(pf);
ref.folds = struct('p', pf, 'thetaRef', F.thetaRef', 'theta', F.theta');

%% 7. Write the files
webDir = fullfile(root, '..');           % the lab folder: index.html, js/, data/
dataDir = fullfile(webDir, 'data');
if ~isfolder(dataDir), mkdir(dataDir); end
writeText(fullfile(dataDir, 'reference.json'), jsonencode(ref, 'PrettyPrint', true));
page.generatedBy = ref.generatedBy;      % the page needs the defaults and the settings table only
page.defaults = ref.defaults;
page.spec = ref.spec;
writeText(fullfile(webDir, 'js', 'defaults.js'), ...
    "/* Generated by tools/exportWebReference.m; do not edit. */" + newline + ...
    "var PEND_DEFAULTS = " + jsonencode(page, 'PrettyPrint', true) + ";" + newline);
fprintf('Wrote %d trajectory cases, %d equilibrium cases, %d periods and %d kick cases.\n', ...
    numel(traj), numel(eqc), numel(per), numel(mk));

%% Local functions
function p = withChanges(p, changes)
for f = string(fieldnames(changes))'
    p.(f) = changes.(f);
end
end

function writeText(file, txt)
fid = fopen(file, 'w');
cleaner = onCleanup(@() fclose(fid));
fwrite(fid, txt, 'char');
end
