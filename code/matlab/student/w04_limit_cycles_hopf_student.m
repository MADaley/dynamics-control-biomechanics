%% Week 4 Activity: Limit cycles and the Hopf bifurcation
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% Two matched versions exist (*_complete.m answer key, *_student.m fill-in);
% identical once you complete the blanks. The two equations of motion are in
% the local functions vdp_eom and hopf_polar_eom at the bottom.
% Figures use daleyStyle.m.
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();
opts = odeset('RelTol',1e-7,'AbsTol',1e-9);   % same tolerances as the Python version (solve_ivp rtol, atol)

%% Step 1: van der Pol limit cycle for three values of mu (phase portraits)
% Do: fill in vdp_eom (at the bottom), then run; add other values to mus and rerun.
% Look for: read the x axis of each panel. What is the amplitude in x, and does it change much with mu?
% How does the shape of the loop change as mu grows?
mus=[0.1 1 5];
figure('Name','van der Pol limit cycle','Units','inches','Position',[1 1 11 3.6]);   % matplotlib figsize (11, 3.6)
for i=1:numel(mus)
  mu=mus(i);
  [~,X]=ode45(@(t,x) vdp_eom(t,x,mu),linspace(0,40,3000),[2;0],opts);
  ax=subplot(1,3,i); plot(ax,X(:,1),X(:,2),'-','Color',S.col.navy,'LineWidth',1.3);
  xlabel(ax,'x'); ylabel(ax,'dx/dt'); title(ax,sprintf('\\mu = %.1f',mu));
  axis(ax,'tight'); S.apply(ax);
end
sgtitle('van der Pol: the relaxation oscillation grows as \mu increases');

%% Step 2: the same oscillator as states over time (relaxation shape at large mu)
% Do: run; nothing to fill in.
% Look for: which parts of the cycle are slow and which are fast, and where does dx/dt spike?
% x drifts slowly along one branch of the cycle, then switches fast to the other,
% so x(t) is a sawtooth-like wave. The velocity dx/dt is near zero on the slow
% branches and spikes at each switch: that trace is the spiking-like rhythm.
[tt,X]=ode45(@(t,x) vdp_eom(t,x,5),linspace(0,40,3000),[2;0],opts);
figure('Name','van der Pol state over time','Units','inches','Position',[1 1 7.5 6]);   % matplotlib figsize (7.5, 6)
ax1=subplot(2,1,1); plot(ax1,tt,X(:,1),'-','Color',S.col.navy,'LineWidth',1.5);
ylabel(ax1,'x'); title(ax1,'\mu = 5: x builds up slowly along each branch, then switches fast'); S.apply(ax1);
ax2=subplot(2,1,2); plot(ax2,tt,X(:,2),'-','Color',S.col.navy,'LineWidth',1.5);
xlabel(ax2,'time'); ylabel(ax2,'dx/dt'); title(ax2,'the velocity spikes at each switch (a spiking-like rhythm)'); S.apply(ax2);

%% Step 3: supercritical Hopf normal form, swept through the bifurcation
% Do: fill in hopf_polar_eom (at the bottom), then run.
% Look for: at which mu do the inside and outside starts end on the same circle, and what is its radius?
% Polar form:  r' = mu*r - r^3,  theta' = omega. For mu > 0 a limit cycle of
% radius sqrt(mu) is born. Integrate in (r,theta), then plot in x-y.
omega=1;
muvals=[-0.5 0 0.25 1.0];
figure('Name','Hopf bifurcation','Units','inches','Position',[1 1 8 7]);   % matplotlib figsize (8, 7)
for i=1:numel(muvals)
  mu=muvals(i);
  ax=subplot(2,2,i); hold(ax,'on');
  for r0=[0.05 1.5]                      % start inside and outside the cycle
    [~,Sr]=ode45(@(t,s) hopf_polar_eom(t,s,mu,omega),linspace(0,40,4000),[r0;0],opts);
    plot(ax, Sr(:,1).*cos(Sr(:,2)), Sr(:,1).*sin(Sr(:,2)),'-','Color',S.col.navy,'LineWidth',1.1);
  end
  axis(ax,'image');                      % equal data units with the box fitted to the data, as matplotlib's set_aspect('equal')
  xl=xlim(ax); yl=ylim(ax); xlim(ax,xl+[-1 1]*0.05*diff(xl)); ylim(ax,yl+[-1 1]*0.05*diff(yl));   % matplotlib's 5 percent margins
  xlabel(ax,'x'); ylabel(ax,'y');
  title(ax,sprintf('\\mu = %.2f',mu)); S.apply(ax);
end
sgtitle('Supercritical Hopf: a limit cycle of radius \surd\mu is born at \mu = 0');

%% Step 4: the amplitude r(t) as a state over time (convergence to sqrt(mu))
% Do: run; then set mu = 0.25 and rerun.
% Look for: does r reach the dotted line sooner or later when mu is smaller?
mu=1;
figure('Name','Hopf amplitude over time','Units','inches','Position',[1 1 7.5 5]);   % matplotlib default figsize (7.5, 5)
ax=axes; hold(ax,'on');
for r0=[0.05 1.5]
  [tt,Sr]=ode45(@(t,s) hopf_polar_eom(t,s,mu,omega),linspace(0,12,1500),[r0;0],opts);
  plot(ax,tt,Sr(:,1),'-','Color',S.col.navy,'LineWidth',1.5);
end
yline(ax,sqrt(mu),':','Color',S.col.grey,'LineWidth',1.2);   % limit-cycle radius (informative level)
xlabel(ax,'time'); ylabel(ax,'amplitude r'); ylim(ax,[0 1.6]);
title(ax,'Amplitude converges to \surd\mu from inside and outside the cycle');
S.apply(ax);

%% Step 5: the Hopf bifurcation diagram (steady amplitude versus mu)
% Do: run; nothing to fill in. Each mu is simulated from r0 = 1.5 out to t = 200.
% Look for: do the simulated amplitudes fall on the stable branches? Why does the point at mu = 0 sit above zero?
% The steady states of r' = mu*r - r^3 are r = 0 and r = sqrt(mu). The branch r = 0 is
% stable for mu < 0 and unstable for mu > 0; the branch r = sqrt(mu) (the limit cycle)
% exists and is stable for mu > 0.
mugrid = (-10:20)/20;                  % mu from -0.5 to 1 in steps of 0.05
rss = zeros(size(mugrid));
for i=1:numel(mugrid)
  [~,Sr]=ode45(@(t,s) hopf_polar_eom(t,s,mugrid(i),omega),[0 200],[1.5;0],opts);
  rss(i)=abs(Sr(end,1));               % amplitude reached at t = 200
end
muS = linspace(0,1,201);
figure('Name','Hopf bifurcation diagram','Units','inches','Position',[1 1 7.5 5]);   % matplotlib default figsize (7.5, 5)
ax=axes; hold(ax,'on');
h1=plot(ax,[-0.5 0],[0 0],'-','Color',S.col.navy,'LineWidth',2.4);       % r = 0, stable for mu < 0
plot(ax,muS,sqrt(muS),'-','Color',S.col.navy,'LineWidth',2.4);            % r = sqrt(mu), stable for mu > 0
h2=plot(ax,[0 1],[0 0],':','Color',S.col.grey,'LineWidth',1.4);         % r = 0, unstable for mu > 0
h3=plot(ax,mugrid,rss,'o','Color',S.col.magenta,'MarkerFaceColor',S.col.magenta,'MarkerSize',5);
xlabel(ax,'\mu'); ylabel(ax,'steady amplitude r'); xlim(ax,[-0.55 1.05]); ylim(ax,[-0.05 1.1]);
title(ax,'Hopf bifurcation diagram: the steady amplitude grows as \surd\mu');
legend(ax,[h1 h2 h3],{'stable (theory)','unstable (theory)','simulation (t = 200)'},'Location','northwest','Box','off');
S.apply(ax);
fprintf('Steady amplitude r at t = 200 (theory: 0 for mu <= 0, sqrt(mu) for mu > 0)\n');
for mu=muvals
  fprintf('  mu = %5.2f:  r = %.4f   theory %.4f\n', mu, rss(abs(mugrid-mu)<1e-12), sqrt(max(mu,0)));
end

% ===================== EQUATIONS OF MOTION =====================
function dx = vdp_eom(~, x, mu)
% van der Pol oscillator:  x'' - mu*(1 - x^2)*x' + x = 0
%   state x = [x; x']
% >>> FILL IN (return [x'; x''])
error('FILL IN: return [x''; x'''']. Replace this line with your code.');
end

function ds = hopf_polar_eom(~, s, mu, omega)
% Supercritical Hopf normal form in polar coordinates
%   r' = mu*r - r^3,   theta' = omega       (state s = [r; theta])
% >>> FILL IN (return [r'; theta'])
error('FILL IN: return [r''; theta'']. Replace this line with your code.');
end
