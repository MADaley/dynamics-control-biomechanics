%% Week 9 Activity: Trajectory optimization by single shooting (stop the car)
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% Rebuilds the IMSI 2024 optimal-control activity (Hubicki). Uses the
% Optimization Toolbox (fmincon). Step 1 is the constrained-optimization
% warm-up; Step 2 is single-shooting trajectory optimization. The point-mass
% equation of motion is the local function car_eom at the bottom.
% Figures use daleyStyle.m.
%   Two matched versions exist (*_complete.m answer key, *_student.m fill-in).
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 1: warm-up -- constrained optimization (the "fence" problem)
% Do: fill in the solver call, then run.
% Look for: the printed w and h. Why is a square optimal?
% Maximize the area w*h of a rectangle with fixed perimeter P (minimize -w*h).
P=20;
obj1=@(z) -z(1)*z(2);                        % z = [w; h]
con1=@(z) deal([], 2*(z(1)+z(2)) - P);       % equality constraint: perimeter = P
% >>> FILL IN (zsol = fmincon with objective obj1, start [1;1], no linear constraints, lower bounds [0;0], nonlinear constraint con1 (opts: Display off))
error('FILL IN: zsol = fmincon with objective obj1, start [1;1], no linear constraints, lower bounds [0;0], nonlinear constraint con1 (opts: Display off). Replace this line with your code.');
fprintf('Fence: w=%.3f, h=%.3f (a square is optimal), area=%.3f\n', zsol(1), zsol(2), zsol(1)*zsol(2));

%% Step 2: the dynamic problem -- choose forces so a point mass stops at a target
% Do: fill in the solver call that chooses the N force nodes, then run.
% Look for: the force profile (push, then brake) and the printed final position, final speed,
% control effort and force nodes.
% Why are the first and last nodes smaller than their neighbors?
% Point mass (m=1), state [pos; vel]. The force is set at N nodes and
% interpolated. Minimize control effort subject to pos(Tf)=target, vel(Tf)=0.
N=8; Tf=3; target=1; Fmax=5;
objE=@(fn) sum(fn.^2);                       % control effort
nonl=@(fn) car_constraints(fn,Tf,target);     % final-state constraints
% >>> FILL IN (fopt = fmincon with objective objE, start zeros(N,1), bounds -Fmax to Fmax for each node, constraint nonl (Algorithm 'sqp'))
error('FILL IN: fopt = fmincon with objective objE, start zeros(N,1), bounds -Fmax to Fmax for each node, constraint nonl (Algorithm ''sqp''). Replace this line with your code.');
[tt,X]=sim_car(fopt,Tf);
figure('Name','Stop-the-car trajectory optimization');
a1=subplot(3,1,1); hold(a1,'on');
plot(a1,tt,X(:,1),'-','Color',S.col.navy,'LineWidth',1.5);
yline(a1,target,':','Color',S.col.grey,'LineWidth',1.2);      % target position (informative)
ylabel(a1,'position'); title(a1,'Optimized trajectory: reach the target and stop'); S.apply(a1);
a2=subplot(3,1,2); hold(a2,'on');
plot(a2,tt,X(:,2),'-','Color',S.col.magenta,'LineWidth',1.5);
yline(a2,0,':','Color',S.col.grey,'LineWidth',1.2);           % rest (informative)
ylabel(a2,'velocity'); S.apply(a2);
a3=subplot(3,1,3);                            % force as sim_car applies it: nodes joined by straight lines
plot(a3,linspace(0,Tf,N),fopt,'-o','Color',S.col.teal,'LineWidth',1.5,'MarkerFaceColor',S.col.teal,'MarkerSize',5);
ylim(a3,[-1 1]*1.25*max(abs(fopt)));          % margin so the largest nodes clear the axis
xlabel(a3,'time (s)'); ylabel(a3,'force (nodes)'); S.apply(a3);
fprintf('Final position=%.4f (target %.2f), final speed=%.4f\n', X(end,1), target, abs(X(end,2)));
fprintf('Control effort (sum of squared force nodes)=%.4f\n', objE(fopt));
fprintf('Force nodes: %s\n', sprintf('%.3f ', fopt));

% ===================== EQUATION OF MOTION + helpers =====================
function dx = car_eom(t, x, force)
% Point mass (m = 1) driven by a time-varying force:  x'' = force(t)
%   state x = [position; velocity]
  dx = [ x(2); force(t) ];
end
function [t,X]=sim_car(fn,Tf)
  N=numel(fn); tn=linspace(0,Tf,N);
  force=@(tq) interp1(tn,fn,tq,'linear','extrap');
  % a small MaxStep keeps steps short across the kinks in the force, so the optimizer's
  % finite-difference gradients stay accurate (same settings as the Python twin)
  opts=odeset('RelTol',1e-9,'AbsTol',1e-11,'MaxStep',0.002);
  [t,X]=ode45(@(t,x) car_eom(t,x,force),[0 Tf],[0;0],opts);
end
function [c,ceq]=car_constraints(fn,Tf,target)
  [~,X]=sim_car(fn,Tf);
  c=[];
  ceq=[X(end,1)-target; X(end,2)];             % final pos = target, final vel = 0
end
