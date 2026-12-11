%% Week 5 Activity 1: The rimless wheel, a passive gait as a limit cycle
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% The rimless wheel is the simplest passive walker: rigid spokes, no motor.
% Between foot contacts a spoke is an inverted pendulum about the contact point;
% at each contact the collision scales the angular speed by cos(2*alpha).
% Gravity on the slope replaces the collision loss, so the step-to-step speed
% converges to a fixed point: a stable limit cycle. The equation of motion is
% in the local function rimless_eom at the bottom. Figures use daleyStyle.m.
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 0: parameters
% Do: run as is first. Then try alpha from 0.25 to 0.5 and gamma from 0.04 to 0.12,
% rerunning Steps 0 to 3 each time.
% Look for: at gamma = 0.08, for which spoke angles alpha does the wheel keep rolling, and for which does it stall? How does the slope change that?
g=9.81; L=1;                 % gravity, spoke length
alpha=0.40;                  % half-angle between spokes (rad)
gamma=0.08;                  % ramp slope (rad)
th_start=gamma-alpha;        % stance-leg angle just after a contact (from vertical)
th_end  =gamma+alpha;        % angle at the next contact
omega0=1.8;                  % initial angular speed (rad/s)
Nsteps=30;

%% Step 1: iterate  (continuous roll)  +  (collision map)
% Do: fill in rimless_eom (at the bottom) and the collision line, then run.
% Look for: the printed steady rolling speed, or the step at which the wheel stalled.
omega=omega0;                % restart from omega0 each time this cell runs
omegas=NaN(Nsteps,1);        % post-collision speed after each step (NaN = step not reached)
Tall=[]; THall=[]; OMall=[]; tOffset=0;
stallStep=0;                 % 0 means every step completed
for s=1:Nsteps
  opts=odeset('Events',@(t,x)ev_contact(t,x,th_end),'RelTol',1e-9,'AbsTol',1e-11,'MaxStep',0.01);   % same as Python
  [t,x]=ode45(@(t,x)rimless_eom(t,x,g,L),[0 10],[th_start; omega],opts);
  if x(end,1) < th_end-1e-6      % never reached contact -> stalled at the top
    stallStep=s; break;
  end
  omega_minus=x(end,2);          % angular speed just before the collision
  % >>> FILL IN (heel-strike collision: the post-collision speed omega is the pre-collision speed omega_minus scaled by cos(2*alpha))
  error('FILL IN: heel-strike collision: the post-collision speed omega is the pre-collision speed omega_minus scaled by cos(2*alpha). Replace this line with your code.');
  omegas(s)=omega;
  Tall=[Tall; tOffset+t]; THall=[THall; x(:,1)]; OMall=[OMall; x(:,2)];
  tOffset=Tall(end);
end
if stallStep==0
  fprintf('Steady rolling speed omega* = %.4f rad/s (post-collision, after %d steps)\n', omegas(end), Nsteps);
else
  fprintf('The wheel stalled at step %d: too slow to roll over the top, so there is no steady rolling speed.\n', stallStep);
end

%% Step 2: the return map, omega(n+1) against omega(n), and the gait cycle
% Do: run; nothing to fill in.
% Look for: where does the return map cross the identity line? Does the speed approach that point with each step?
% The return map samples the speed once per step, just after each collision (a Poincare
% section). A fixed point omega* satisfies omega(n+1) = omega(n): it lies on the identity line.
wPrev=[omega0; omegas(1:end-1)];       % speed entering each step (the first one is omega0)
figure('Name','Rimless wheel: convergence to steady rolling','Units','inches','Position',[1 1 13 4]);   % matplotlib figsize (13, 4)
a1=subplot(1,3,1);
plot(a1,1:Nsteps,omegas,'-o','Color',S.col.navy,'LineWidth',1.4,'MarkerFaceColor',S.col.navy);
xlabel(a1,'step number'); ylabel(a1,'post-collision \omega (rad/s)');
title(a1,'Speed converges to a fixed point'); S.apply(a1);
a2=subplot(1,3,2); hold(a2,'on');
wl=[min([omega0; omegas]) max([omega0; omegas])] + [-0.1 0.1];   % axis range covering every speed
plot(a2,wl,wl,':','Color',S.col.grey,'LineWidth',1.2);            % identity line omega(n+1) = omega(n)
plot(a2,wPrev,omegas,'-o','Color',S.col.navy,'LineWidth',1.2,'MarkerFaceColor',S.col.navy,'MarkerSize',4);
xlim(a2,wl); ylim(a2,wl); axis(a2,'square');
xlabel(a2,'\omega(n) (rad/s)'); ylabel(a2,'\omega(n+1) (rad/s)');
title(a2,'Return map and the identity line'); S.apply(a2);
a3=subplot(1,3,3);
plot(a3,THall,OMall,'-','Color',S.col.navy,'LineWidth',1.0);
xlabel(a3,'\theta (rad)'); ylabel(a3,'\omega (rad/s)');
title(a3,'Phase portrait: a limit cycle'); S.apply(a3);

%% Step 3: the states over time (stance angle and angular speed)
% Do: run; nothing to fill in.
% Look for: does each step take the same time once the speed has settled?
figure('Name','Rimless wheel states over time');
b1=subplot(2,1,1); plot(b1,Tall,THall,'-','Color',S.col.navy,'LineWidth',1.3);
ylabel(b1,'\theta (rad)'); title(b1,'Each sawtooth is one step; the collision resets \theta');
S.apply(b1);
b2=subplot(2,1,2); plot(b2,Tall,OMall,'-','Color',S.col.magenta,'LineWidth',1.3);
xlabel(b2,'time (s)'); ylabel(b2,'\omega (rad/s)'); S.apply(b2);

% ===================== EQUATION OF MOTION =====================
function dx = rimless_eom(~, x, g, L)
% Rolling phase: the stance spoke is an inverted pendulum about the contact.
%   theta'' = (g/L) sin(theta)        state x = [theta; omega]
% >>> FILL IN (return the column [theta'; theta''], with theta'' from the equation above)
error('FILL IN: return the column [theta''; theta''''], with theta'''' from the equation above. Replace this line with your code.');
end

% ---- event (defines the foot-contact switch) ----
function [v,ist,dir]=ev_contact(~,x,th_end)
  v=x(1)-th_end; ist=1; dir=+1;      % stance leg reaches the next-contact angle
end
