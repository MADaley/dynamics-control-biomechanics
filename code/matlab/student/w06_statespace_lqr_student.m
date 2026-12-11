%% Week 6 Activity: State-space, controllability/observability, and LQR
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% Uses the Control System Toolbox (ctrb, obsv, lqr). We also build the
% controllability matrix by hand. The (linear) equations of motion are the
% state-space matrices, defined in clearly marked blocks; the closed-loop
% derivative is in the local function ipend_closedloop. Figures use daleyStyle.m.
%   Two matched versions exist (*_complete.m answer key, *_student.m fill-in).
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 1: a 1-DOF muscle-driven joint as a state-space system (the EOM in matrix form)
% Do: fill in A, B, C and D so that xdot = A*x + B*u and y = C*x + D*u reproduce the joint equation.
% Look for: the printed open-loop poles. What do complex poles with a negative real part mean for the joint?
% J*thetadd + b*thetad + kstiff*theta = u   (u = muscle torque)
% state x = [theta; thetadot], output y = theta
J=0.05; b=0.1; kstiff=2;
% >>> FILL IN (A (2x2), B (2x1), C (1x2) and D for J*thetadd + b*thetad + kstiff*theta = u, with output y = theta)
error('FILL IN: A (2x2), B (2x1), C (1x2) and D for J*thetadd + b*thetad + kstiff*theta = u, with output y = theta. Replace this line with your code.');
fprintf('Open-loop joint poles: %s\n', eig_str(eig(A)));

%% Step 2: controllability (by hand) and observability (for different sensors)
% Do: build the controllability matrix by hand; the loop then tests observability for three sensor sets.
% Look for: rank 2 means controllable (or observable). Then set kstiff = 0 in Step 1, rerun Steps 1 and 2,
% and compare velocity-only sensing.
% >>> FILL IN (Cc = [B, A*B], then rank_ctrb = rank(Cc))
error('FILL IN: Cc = [B, A*B], then rank_ctrb = rank(Cc). Replace this line with your code.');
fprintf('Controllability rank = %d (ctrb rank = %d; need 2)\n', rank_ctrb, rank(ctrb(A,B)));
sensors={[1 0],[0 1],[1 0;0 1]}; labels={'angle only','velocity only','both'};
for i=1:3
  fprintf('  sensor = %-13s -> observable? %d\n', labels{i}, rank(obsv(A,sensors{i}))==2);
end

%% Step 3: stabilize an inverted pendulum with LQR
% Do: for each Q, compute the LQR gain and simulate the closed loop; the plots are drawn for you.
% Then set R = 10 (below, with Qset) and rerun the step.
% Look for: which Q settles fastest, which needs the most torque, and why the heavy velocity weight
% (Q = diag([1 100])) returns slowly. What does the larger R change, and why?
% Linearized equation of motion about upright:  thetadd = (g/L)*theta + u/(m*L^2)
% (open-loop unstable). As a state-space model:
g=9.81; L=1; mp=1;
Ap=[0 1; g/L 0];  Bp=[0; 1/(mp*L^2)];
fprintf('Inverted-pendulum open-loop poles: %s (one is unstable)\n', eig_str(eig(Ap)));
Qset={diag([1 1]), diag([100 1]), diag([1 100])}; R=1;
x0=[0.3;0]; tspan=[0 4]; ls={'-','--','-.'}; names=cell(1,3);
figure('Name','LQR-stabilized inverted pendulum'); colororder(S.order);
axth=subplot(2,1,1); hold(axth,'on');
axu =subplot(2,1,2); hold(axu,'on');
for i=1:3
  Q=Qset{i};
  % >>> FILL IN (K = lqr(Ap,Bp,Q,R); then [t,X] = ode45 of ipend_closedloop over tspan from x0)
  error('FILL IN: K = lqr(Ap,Bp,Q,R); then [t,X] = ode45 of ipend_closedloop over tspan from x0. Replace this line with your code.');
  u=-(K*X')';                                     % control torque along the trajectory
  names{i}=sprintf('Q=diag(%s)',mat2str(diag(Q)'));
  plot(axth,t,X(:,1),ls{i},'Color',S.order(i,:),'LineWidth',1.4);
  plot(axu, t,u,     ls{i},'Color',S.order(i,:),'LineWidth',1.4);
end
ylabel(axth,'\theta (rad)'); title(axth,'State: a heavy angle weight returns fastest; a heavy velocity weight, slowest');
legend(axth,names,'Location','best','Box','off'); S.apply(axth);
xlabel(axu,'time (s)'); ylabel(axu,'control torque u'); title(axu,'Input: the heavy angle weight requires the most torque');
S.apply(axu);

% ===================== EQUATION OF MOTION (closed loop) =====================
function dx = ipend_closedloop(~, x, Ap, Bp, K)
% Inverted pendulum with LQR state feedback u = -K*x:
%   xdot = Ap*x + Bp*u = (Ap - Bp*K)*x
  dx = (Ap - Bp*K)*x;
end

% ---- helper for printing eigenvalues (same text in MATLAB and Python) ----
function s = eig_str(e)
% Eigenvalues as text, sorted by real part (positive imaginary part first), 2 decimals.
  e = e(:);
  [~,ix] = sortrows([real(e) -imag(e)]); e = e(ix);
  re = round(real(e),2) + 0;  im = round(imag(e),2) + 0;   % + 0 prints -0.00 as 0.00
  parts = cell(1,numel(e));
  for i = 1:numel(e)
    if im(i) == 0
      parts{i} = sprintf('%.2f',re(i));
    else
      parts{i} = sprintf('%.2f%+.2fi',re(i),im(i));
    end
  end
  s = ['[' strjoin(parts,', ') ']'];
end
