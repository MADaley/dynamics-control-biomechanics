%% Week 2 Activity: Three integrators for one spring-mass-damper
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% HOW TO USE THIS SCRIPT
%   Run one %% cell at a time and look at each figure. Two matched versions
%   exist (*_complete.m answer key, *_student.m fill-in); identical once you
%   complete the blanks. The equation of motion is in the local function
%   smd_eom at the bottom. Figures use the lab house style (daleyStyle.m).
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 0: parameters of  m*xdd + c*xd + k*x = 0
% Do: run as is (zeta = 0.2, under-damped). Later set zeta = 1 (critically damped) or
% zeta = 2 (over-damped) and rerun Steps 0 to 5.
% Look for: are the printed eigenvalues a complex pair or two real numbers, and how does that change with zeta?
m=1; k=100;                 % mass and stiffness
zeta=0.2;                   % damping ratio: 0.2 under-damped (default), 1 critically damped, 2 over-damped
c = zeta*2*sqrt(k*m);       % damping coefficient from the damping ratio
x0=[1;0];                   % initial state [position; velocity]
Tend=2;
f = @(t,x) smd_eom(t,x,m,c,k);      % derivative function (see EOM at bottom)

% The same physics as a linear system xdot = A*x. Its eigenvalues set stability.
A = [0 1; -k/m, -c/m];
fprintf('System eigenvalues: %s\n', eig_str(eig(A)));

%% Step 1: Forward Euler (hand-coded)
% Do: fill in smd_eom (at the bottom) and the Forward Euler update, then run.
% Look for: nothing is plotted yet; XE now holds the Euler solution, one row per time step.
h = 0.005; N = round(Tend/h); tE=(0:N)'*h; XE=zeros(N+1,2); XE(1,:)=x0';
for n=1:N
  % >>> FILL IN (one Forward-Euler step  x_{n+1} = x_n + h*f(t_n,x_n), stored as row n+1 of XE (f returns a column, so transpose it))
  error('FILL IN: one Forward-Euler step  x_{n+1} = x_n + h*f(t_n,x_n), stored as row n+1 of XE (f returns a column, so transpose it). Replace this line with your code.');
end

%% Step 2: Classical fourth-order Runge-Kutta (hand-coded)
% Do: fill in the four slopes s1 to s4 and the weighted update, then run.
% Look for: nothing is plotted yet; XR now holds the RK4 solution on the same time grid as XE.
% RK4 samples the slope f four times per step of size h:
%   s1 = f(t_n,       x_n)
%   s2 = f(t_n + h/2, x_n + (h/2)*s1)
%   s3 = f(t_n + h/2, x_n + (h/2)*s2)
%   s4 = f(t_n + h,   x_n + h*s3)
%   x_{n+1} = x_n + (h/6)*(s1 + 2*s2 + 2*s3 + s4)
XR=zeros(N+1,2); XR(1,:)=x0';
for n=1:N
  xn=XR(n,:)'; tn=tE(n);
  % >>> FILL IN (the slopes s1, s2, s3, s4 from the four equations above (xn, tn and h are set), then the weighted update stored as row n+1 of XR)
  error('FILL IN: the slopes s1, s2, s3, s4 from the four equations above (xn, tn and h are set), then the weighted update stored as row n+1 of XR. Replace this line with your code.');
end

%% Step 3: MATLAB's adaptive ode45
% Do: run; then tighten RelTol (for example to 1e-6) and rerun to see how the step count changes.
% Look for: how many steps did ode45 take, compared with the N fixed steps of Euler and RK4?
% 'Refine',1 returns only the solver's own steps (no interpolated points between them).
opts45 = odeset('RelTol',1e-3,'AbsTol',1e-6,'Refine',1);   % default tolerances, same as the Python version
[t45,X45]=ode45(f,[0 Tend],x0,opts45);
dt45 = diff(t45);                      % the step sizes ode45 chose
fprintf('ode45: %d adaptive steps (smallest %.1e s, largest %.4f s); Euler and RK4: %d steps of h = %.3f s\n', ...
        numel(dt45), min(dt45), max(dt45), N, h);

%% Step 4: compare the states over time (position and velocity)
% Do: run; nothing to fill in.
% Look for: do the three methods agree at h = 0.005 s? Which one decays more slowly than the other two?
figure('Name','Integrator comparison'); colororder(S.order);
axp = subplot(2,1,1); hold(axp,'on');
plot(axp, tE, XE(:,1),'--','Color',S.col.navy,   'LineWidth',1.3);
plot(axp, tE, XR(:,1),'-', 'Color',S.col.magenta,'LineWidth',1.3);
plot(axp, t45,X45(:,1),':o','Color',S.col.teal,  'LineWidth',1.8,'MarkerSize',3,'MarkerFaceColor',S.col.teal);
ylabel(axp,'position x (m)');
title(axp,sprintf('Spring-mass-damper, damping ratio \\zeta = %.2f',zeta));
legend(axp,{'Forward Euler','RK4','ode45 (one marker per step)'},'Location','best','Box','off'); S.apply(axp);
axv = subplot(2,1,2); hold(axv,'on');
plot(axv, tE, XE(:,2),'--','Color',S.col.navy,   'LineWidth',1.3);
plot(axv, tE, XR(:,2),'-', 'Color',S.col.magenta,'LineWidth',1.3);
plot(axv, t45,X45(:,2),':o','Color',S.col.teal,  'LineWidth',1.8,'MarkerSize',3,'MarkerFaceColor',S.col.teal);
xlabel(axv,'time (s)'); ylabel(axv,'velocity dx/dt (m/s)'); S.apply(axv);

%% Step 5: where Forward Euler becomes unstable (stability depends on step size)
% Do: run; then change zeta in Step 0, rerun Steps 0 to 5, and compare the new h_max with the four panels.
% Look for: which panel's h equals the stability limit h_max, and what happens to the amplitude of its trace?
% Each Euler step multiplies a mode with eigenvalue lambda by (1 + h*lambda). The mode
% decays only if |1 + h*lambda| < 1, that is h < -2*Re(lambda)/|lambda|^2 for every lambda.
lam = eig(A);
h_max = min(-2*real(lam)./abs(lam).^2);
fprintf('Forward Euler stability limit for zeta = %.2f: h_max = %.4f s\n', zeta, h_max);
hs=[0.005 0.02 0.04 0.10];
figure('Name','Euler stability vs step size','Units','inches','Position',[1 1 9 6]);   % matplotlib figsize (9, 6)
for i=1:numel(hs)
  hh=hs(i); NN=round(Tend/hh); tt=(0:NN)'*hh; XX=zeros(NN+1,2); XX(1,:)=x0';
  for n=1:NN, XX(n+1,:)=XX(n,:)+hh*f(tt(n),XX(n,:)')'; end
  ax=subplot(2,2,i); plot(ax, tt,XX(:,1),'-','Color',S.col.navy,'LineWidth',1.3);
  title(ax,sprintf('h = %.3f s',hh)); xlabel(ax,'time (s)'); ylabel(ax,'position (m)');
  S.apply(ax);
end
sgtitle(sprintf('Forward Euler: stable only for h < h_{max} = %.3f s',h_max));

% ===================== EQUATION OF MOTION =====================
function dx = smd_eom(~, x, m, c, k)
% Spring-mass-damper:  m*x'' + c*x' + k*x = 0
%   state x = [position; velocity]
% >>> FILL IN (return the column [velocity; acceleration], with acceleration = (-c*velocity - k*position)/m)
error('FILL IN: return the column [velocity; acceleration], with acceleration = (-c*velocity - k*position)/m. Replace this line with your code.');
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
