%% Week 5 Activity 2: A 1-D spring-mass (SLIP) hopper as a hybrid system
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% The spring-loaded inverted pendulum reduced to one vertical dimension: a
% point mass on a massless linear-spring leg. The motion switches between two
% sets of dynamics (a hybrid system): FLIGHT (ballistic) and STANCE (on the
% spring). We integrate each phase with ode45 and switch at the events
% (touchdown, liftoff). With no energy loss the hopper repeats the same apex.
% The two equations of motion are in the local functions flight_eom and
% stance_eom at the bottom. Figures use daleyStyle.m.
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 0: parameters and initial state
% Do: run as is first. In Step 4 you will come back here to change the drop height z0.
% Look for: z0 > L0, so the hopper starts in flight, at rest at the top of a hop.
g=9.81; m=1; k=2000; L0=1.0;    % gravity, mass, leg stiffness, leg rest length
z0=1.20; zd0=0;                 % start at rest above the ground (apex)
nHops=6;                        % number of hops to simulate

%% Step 1: run the hybrid simulation (flight <-> stance)
% Do: fill in flight_eom and stance_eom (at the bottom), then run.
% Look for: tStance lists the start and end time of each stance phase. How long is one stance?
T=[]; Z=[]; ZD=[]; tStance=zeros(0,2);
t0=0; state=[z0; zd0]; phase="flight";
for seg=1:2*nHops
  if phase=="flight"
    opts=odeset('Events',@(t,x)ev_touchdown(t,x,L0),'RelTol',1e-9,'AbsTol',1e-9,'MaxStep',0.005);   % same as Python
    [t,x]=ode45(@(t,x)flight_eom(t,x,g),[t0 t0+5],state,opts);
    phase="stance";
  else
    opts=odeset('Events',@(t,x)ev_liftoff(t,x,L0),'RelTol',1e-9,'AbsTol',1e-9,'MaxStep',0.005);
    [t,x]=ode45(@(t,x)stance_eom(t,x,g,k,m,L0),[t0 t0+5],state,opts);
    tStance(end+1,:)=[t(1) t(end)];      % touchdown and liftoff times
    phase="flight";
  end
  T=[T;t]; Z=[Z;x(:,1)]; ZD=[ZD;x(:,2)];
  state=x(end,:)'; t0=t(end);
end
fprintf('Stance lasts %.4f s; one hop (touchdown to touchdown) lasts %.4f s\n', ...
        tStance(1,2)-tStance(1,1), tStance(2,1)-tStance(1,1));

%% Step 2: the two states over time (height and vertical velocity)
% Do: run; nothing to fill in.
% Look for: in the shaded stance phases (z < L0), how does the velocity change?
figure('Name','SLIP hopper states over time');
a1=subplot(2,1,1); hold(a1,'on');
yl=[min(Z) max(Z)] + [-1 1]*0.05*(max(Z)-min(Z));    % height axis limits, 5 percent margins
for i=1:size(tStance,1)                               % shade each stance phase (foot on the ground, z < L0)
  hp=patch(a1,tStance(i,[1 2 2 1]),yl([1 1 2 2]),S.col.lightgrey,'EdgeColor','none');
end
hz=plot(a1,T,Z,'-','Color',S.col.navy,'LineWidth',1.4);
hL=yline(a1,L0,':','Color',S.col.grey,'LineWidth',1.2);   % contact threshold (informative)
ylim(a1,yl);
ylabel(a1,'height z (m)');
legend(a1,[hz hL hp],{'z(t)','leg length L_0','stance (z < L_0)'},'Location','northoutside','Orientation','horizontal','Box','off'); S.apply(a1);
a2=subplot(2,1,2); plot(a2,T,ZD,'-','Color',S.col.magenta,'LineWidth',1.4);
xlabel(a2,'time (s)'); ylabel(a2,'velocity dz/dt (m/s)'); S.apply(a2);
sgtitle('1-D SLIP hopper: a repeating (periodic) hop');

%% Step 3: the phase portrait (the closed loop is a periodic orbit)
% Do: run; nothing to fill in.
% Look for: do the six hops trace one loop or six different loops?
% With no energy loss, each apex height is its own periodic orbit: start higher and
% the hopper repeats the higher apex. A small push moves it to a neighboring orbit,
% where it stays. The rimless wheel (Activity 1) differs: its collisions remove energy
% and the slope adds it back, so nearby starts converge to one attracting limit cycle.
figure('Name','SLIP hopper phase portrait');
ax=axes; hold(ax,'on');
plot(ax,Z,ZD,'-','Color',S.col.navy,'LineWidth',1.1);
xline(ax,L0,':','Color',S.col.grey,'LineWidth',1.2);
xlabel(ax,'height z (m)'); ylabel(ax,'dz/dt (m/s)');
title(ax,'Phase portrait: the closed loop is a periodic orbit'); S.apply(ax);

%% Step 4: check periodicity (apex heights should repeat)
% Do: change the drop height z0 in Step 0 (for example 1.05 or 1.50), rerun Steps 0 to 4,
% and confirm from the printed apex heights that each height repeats.
% Look for: does the hopper repeat the new apex height, or does the apex height return toward 1.20 m?
% Each apex is the last sample before dz/dt turns negative. In flight z + zd^2/(2g) is
% constant, so it gives the exact top of the hop from that sample.
iA=find(ZD(1:end-1)>=0 & ZD(2:end)<0);      % velocity crosses zero going down
apex=Z(iA) + ZD(iA).^2/(2*g);
fprintf('Apex heights (m): '); fprintf('%.4f ',apex); fprintf('\n');
fprintf('Conservative hopper -> apex repeats. Add energy at the bottom to control it.\n');

% ===================== EQUATIONS OF MOTION =====================
function dx = flight_eom(~, x, g)
% FLIGHT phase (ballistic): the mass is in the air, only gravity acts.
%   z'' = -g          state x = [z; z']
% >>> FILL IN (return [z'; z''])
error('FILL IN: return [z''; z'''']. Replace this line with your code.');
end

function dx = stance_eom(~, x, g, k, m, L0)
% STANCE phase (on the spring leg, foot fixed at the ground):
%   m*z'' = k*(L0 - z) - m*g      state x = [z; z']
% >>> FILL IN (return [z'; z''])
error('FILL IN: return [z''; z'''']. Replace this line with your code.');
end

% ---- event functions (define the hybrid switches) ----
function [v,ist,dir]=ev_touchdown(~,x,L0)
  v=x(1)-L0; ist=1; dir=-1;               % z crosses L0 moving down
end
function [v,ist,dir]=ev_liftoff(~,x,L0)
  v=x(1)-L0; ist=1; dir=+1;               % leg back to rest length, moving up
end
