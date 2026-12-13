classdef test_pendulum < matlab.unittest.TestCase
%TEST_PENDULUM  Checks of the +pend toolkit against analytic results.
%   Run all tests with runAllTests (this folder).

    properties
        p   % default parameters
    end

    methods (TestClassSetup)
        function addToolkit(tc)
            root = fullfile(fileparts(mfilename('fullpath')), '..');
            addpath(root);
            evalc('setupPendulumLab();');
            tc.p = pend.defaults();
        end
    end

    methods (Test)
        function energyConservedWithoutDamping(tc)
            q = tc.p; q.k = 5; q.thetaRef = 0.3;
            out = pend.simulate(q, [2; 0], 10);
            E = pend.energy(q, out.theta, out.omega);
            tc.verifyLessThan(max(abs(E.total - E.total(1))), 1e-7);
        end

        function energyBalanceWithDampingAndKicks(tc)
            q = tc.p; q.b = 0.5; q.k = 3;
            kicks = struct('t', {1.234, 2.5}, 'dOmega', {0.5, -1});
            out = pend.simulate(q, [1; 0], 5, struct('kicks', kicks));
            E = pend.energy(q, out.theta, out.omega);
            balance = E.total + out.dissipated - out.kickWork - E.total(1);
            tc.verifyLessThan(max(abs(balance)), 1e-7);
            tc.verifyGreaterThan(out.dissipated(end), 0);
        end

        function equilibriaWithoutSpringAreMultiplesOfPi(tc)
            th = pend.equilibria(tc.p, [-4 7]);
            tc.verifyEqual(th, (-1:2)' * pi, 'AbsTol', 1e-12);
        end

        function equilibriaSolveTheTorqueBalance(tc)
            q = tc.p; q.thetaRef = pi; q.k = 5;
            th = pend.equilibria(q, [-1 8]);
            tc.verifyNumElements(th, 3);
            G = q.m*q.g*q.L;
            tc.verifyLessThan(max(abs(-G*sin(th) - q.k*(th - q.thetaRef))), 1e-10);
            tc.verifyEqual(th(1) + th(3), 2*pi, 'AbsTol', 1e-10);   % symmetric about the upright posture
        end

        function eigenvaluesMatchEigOfTheJacobian(tc)
            q = tc.p; q.thetaRef = 2; q.k = 3; q.b = 0.5;
            for v = pend.equilibria(q, [-7 7])'
                L = pend.linearize(q, v);
                % Jacobian of the equation of motion by central differences
                h = 1e-6; Jn = zeros(2);
                for j = 1:2
                    e = zeros(2, 1); e(j) = h;
                    Jn(:, j) = (pend.rhs(0, [v; 0] + e, q) - pend.rhs(0, [v; 0] - e, q)) / (2*h);
                end
                tc.verifyEqual(L.A, Jn, 'AbsTol', 1e-6);
                tc.verifyEqual(sortEig(L.lambda), sortEig(eig(L.A)), 'AbsTol', 1e-10);
            end
        end

        function uprightStableOnlyAboveCriticalStiffness(tc)
            q = tc.p; q.thetaRef = pi; q.b = 1;
            kc = q.m*q.g*q.L;
            q.k = kc + 0.01; tc.verifyTrue(pend.linearize(q, pi).stable);
            q.k = kc - 0.01; tc.verifyEqual(pend.linearize(q, pi).cls, "saddle");
            % The side branches of the pitchfork meet the upright posture at k = mgL.
            segs = pend.branches(q, "k", [pi - 0.2, pi + 0.2], [0 100]);
            side = segs(arrayfun(@(s) any(s.y ~= pi), segs));
            kNear = arrayfun(@(s) max(s.x), side);
            tc.verifyEqual(max(kNear), kc, 'RelTol', 1e-3);
        end

        function criticalDampingSeparatesFocusAndNode(tc)
            q = tc.p; q.thetaRef = pi; q.k = 20;
            bc = pend.linearize(q, pi).criticalDamping;
            tc.verifyEqual(bc, 2*sqrt(q.m*q.L^2*(q.k - q.m*q.g*q.L)), 'RelTol', 1e-12);
            q.b = 0.9*bc; tc.verifyEqual(pend.linearize(q, pi).cls, "stable focus");
            q.b = 1.1*bc; tc.verifyEqual(pend.linearize(q, pi).cls, "stable node");
        end

        function periodMatchesEllipticIntegral(tc)
            for a = [10 90 170] * pi/180
                tc.verifyEqual(pend.period(tc.p, [a; 0]), pend.periodExact(tc.p, a), 'RelTol', 1e-7);
            end
        end

        function maxKickMatchesEnergyBoundWithoutDamping(tc)
            q = tc.p; q.thetaRef = pi; q.k = 20; q.b = 0;
            G = q.m*q.g*q.L;
            dV = G*(cos(pi/2) - 1) + 0.5*q.k*(pi/2)^2;   % potential rise from upright to 90 deg
            tc.verifyEqual(pend.maxKick(q), sqrt(2*dV/(q.m*q.L^2)), 'AbsTol', 2e-4);
        end

        function foldsLieWhereNetStiffnessVanishes(tc)
            q = tc.p; q.k = 5;
            F = pend.folds(q);
            tc.verifyEqual(height(F), 2);
            G = q.m*q.g*q.L;
            tc.verifyEqual(G*cos(F.theta) + q.k, [0; 0], 'AbsTol', 1e-12);
            tc.verifyEqual(F.thetaRef(1) + F.thetaRef(2), 2*pi, 'AbsTol', 1e-12);
        end

        function playgroundRunsWithoutDisplay(tc)
            app = pendulumPlayground('Visible', 'off', 'Autostart', false);
            cleaner = onCleanup(@() app.close());
            x1 = app.state();
            app.press('p');            % counterclockwise kick
            tc.verifyEqual(app.state() - x1, [0 0.5], 'AbsTol', 1e-12);
            app.step(0.5);             % half a second of motion
            tc.verifyNotEqual(app.state(), x1);
            app.press('g');            % gravity off
            tc.verifyEqual(app.params().g, 0);
        end

        function everyExampleRuns(tc)
            visible = get(groot, 'DefaultFigureVisible');
            set(groot, 'DefaultFigureVisible', 'off');
            restore = onCleanup(@() set(groot, 'DefaultFigureVisible', visible));
            files = dir(fullfile(fileparts(mfilename('fullpath')), '..', 'examples', 'ex*.m'));
            tc.verifyNotEmpty(files);
            for i = 1:numel(files)
                file = fullfile(files(i).folder, files(i).name);
                tc.verifyWarningFree(@() runIsolated(file), files(i).name);
            end
            close all force;
        end

        function noHardcodedPaths(tc)
            root = fullfile(fileparts(mfilename('fullpath')), '..', '..');   % the lab folder: matlab/ and the web lab
            files = [dir(fullfile(root, '**', '*.m')); dir(fullfile(root, '**', '*.js')); ...
                     dir(fullfile(root, '**', '*.mjs')); dir(fullfile(root, '**', '*.html'))];
            % Absolute path starts, assembled so that this file does not match itself.
            patterns = {['/' 'Users/'], ['/' 'home/'], ['C:' '\'], ['/' 'private/']};
            for i = 1:numel(files)
                text = fileread(fullfile(files(i).folder, files(i).name));
                for j = 1:numel(patterns)
                    tc.verifyFalse(contains(text, patterns{j}), ...
                        sprintf('%s contains %s', files(i).name, patterns{j}));
                end
            end
        end
    end
end

function runIsolated(file)
% Run a script in its own workspace, so that its clear command stays local.
evalc('run(file)');
end

function v = sortEig(v)
v = sortrows([real(v(:)) imag(v(:))]);
end
