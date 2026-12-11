%% Week 10 Capstone: CPG vs reflex vs combined control of a pendulum
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% Reproduces, in the simplest model, the Ryu & Kuo (2021) trade-off. All three
% controllers try to hold the same target rhythm theta_ref(t):
%   * CPG (pure feedforward): the exact inverse-dynamics torque that produces
%     theta_ref with no noise (an idealized, well-tuned CPG that receives no state information);
%   * Reflex (pure feedback): a PD correction toward theta_ref from the measured
%     (noisy) state;
%   * Combined: the feedforward plus a modest amount of feedback.
%
% Two vulnerabilities appear, and the figure is built to show WHERE each one
% shows up, which is the key point:
%   * Process noise (a disturbance torque) drifts the feedforward CPG off the
%     rhythm in the MOTION; feedback rejects it.
%   * Sensor noise corrupts the feedback controller's COMMAND; the limb's
%     inertia filters much of that out of the motion, so with a strongly
%     stabilized limb most of the cost of sensor noise appears in erratic
%     commands and less of it in theta.
% Step 3 adds a third test: the plant's mechanics change while every controller
% keeps the nominal model, an error the feedforward CPG cannot correct.
% Sensor noise is band-limited to the movement timescale (proprioceptive noise
% is low-frequency), the regime where the feedback torque follows it.
%
% The pendulum equation of motion is the local function pendulum_torque_eom.
% Figures use daleyStyle.m. Two matched versions exist (complete / student).
% The companion w10b sweeps the feedback gain to find the optimal intermediate value.
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 0: model, target rhythm, and the three controllers
% Do: fill in Tff, the feedforward torque; the three controllers below are built from it and from the
% PD error signal fb.
% Look for: Tff uses the nominal mass, length, damping and inertia. What would happen to the CPG if the
% real pendulum differed? (Step 3 tests this.)
% Lp is the distance from the pivot to the center of mass; J is the moment of inertia about the pivot.
% A rigid body needs J >= m*Lp^2 (parallel-axis theorem, J = Icm + m*Lp^2). Here m*Lp^2 = 0.0625,
% so Icm = 0.0375 kg m^2: a compact segment with its mass spread about the center of mass.
m=4; g=9.81; Lp=0.125; b=0.10; J=0.10;    % pendulum: mass (kg), Lp (m), damping (N m s/rad), J (kg m^2)
assert(J >= m*Lp^2, 'J must be at least m*Lp^2 (parallel-axis theorem).');
freq=1.0; A=0.2;                               % target rhythm: frequency (Hz), amplitude (rad)
Lr=20; Lc=6;                                % feedback gain: pure reflex (high), combined (modest)
kp0=1.0; kd0=0.2;                           % feedback shape (position, velocity)
dt=0.001; tout=(0:dt:12)';                  % time / noise grid (fixed step)
% target rhythm and its derivatives
ref  =@(t) A*sin(2*pi*freq*t);
dref =@(t) A*2*pi*freq*cos(2*pi*freq*t);
ddref=@(t) -A*(2*pi*freq)^2*sin(2*pi*freq*t);
% >>> FILL IN (Tff(t) = the torque that makes the pendulum follow ref exactly: its equation of motion evaluated on ref, dref, ddref)
error('FILL IN: Tff(t) = the torque that makes the pendulum follow ref exactly: its equation of motion evaluated on ref, dref, ddref. Replace this line with your code.');
fb =@(xm,t) kp0*(xm(1)-ref(t)) + kd0*(xm(2)-dref(t));    % PD error signal (uses measured state xm)
% three controllers, each a torque law T(t, measured-state):
cpg    =@(t,xm) Tff(t);                     % pure feedforward
reflex =@(t,xm) -Lr*fb(xm,t);               % pure feedback
comb   =@(t,xm) Tff(t) - Lc*fb(xm,t);       % feedforward + modest feedback
ctrls={cpg,reflex,comb}; names={'CPG (feedforward)','Reflex (feedback)','Combined'};
cols=[S.col.navy; S.col.magenta; S.col.teal];
x0=[0; A*2*pi*freq];                           % start on the reference
R = ref(tout);
i0=round(0.25*numel(tout));                 % RMS measures skip the first 25 percent of the run (start-up)
rms_after=@(e) sqrt(mean(e(i0+1:end).^2));  % RMS of a signal after its first i0 samples

%% Step 0b: noise (fixed realizations, reused so panels are comparable)
% Do: run. One noise realization is reused for every controller, so the panels compare like with like.
sigProc=1.5;                                % process (disturbance torque) noise std, broadband
sigSensor=0.03; tauS=0.08;                  % sensor noise std (rad, rad/s), band-limited to movement timescale
z=reshape(randn_lcg(3*numel(tout),1),[],3);  % one stream of standard normal draws (seed 1), split into 3 columns
nP=sigProc*z(:,1);
n1=lowpass1(z(:,2),dt,tauS); n1=sigSensor*n1/std(n1);
n2=lowpass1(z(:,3),dt,tauS); n2=sigSensor*n2/std(n2);

%% Step 1: nominal behaviour (no noise) -- all three hold the rhythm
% Do: fill in the simulate call for the noise-free case, then run.
% Look for: all three controllers hold the rhythm when nothing disturbs them.
figure('Name','Three controllers, nominal'); colororder(S.order);
TC0=cell(3,1);                              % noise-free commands, kept for Step 2
for i=1:3
  % >>> FILL IN (call simulate for ctrls{i} with procOn = 0 and sensOn = 0, keeping both outputs as th and Tc (the Step 2 calls show the argument list))
  error('FILL IN: call simulate for ctrls{i} with procOn = 0 and sensOn = 0, keeping both outputs as th and Tc (the Step 2 calls show the argument list). Replace this line with your code.');
  TC0{i}=Tc;
  ax=subplot(3,1,i); hold(ax,'on');
  plot(ax,tout,R,':','Color',S.col.grey,'LineWidth',1.2);
  plot(ax,tout,th,'-','Color',cols(i,:),'LineWidth',1.3);
  ylabel(ax,'\theta'); ylim(ax,[-0.5 0.5]); title(ax,names{i}); S.apply(ax);
end
xlabel('time (s)'); sgtitle('Nominal: all three hold the target rhythm (grey dotted)');

%% Step 2: process noise vs sensor noise, and where each vulnerability shows up
% Do: run.
% Look for: process noise shows in the motion (panel 1); sensor noise shows in the command (panel 3)
% more than in the motion (panel 2). Which controller is affected most by which noise? The printed table gives
% each controller's RMS tracking error under each noise and how much sensor noise changes its command.
figure('Name','Robustness: process noise vs sensor noise'); colororder(S.order);

% Panel 1 -- process noise (disturbance torque): the CPG drifts, feedback holds.
eP=zeros(1,3); eS=zeros(1,3); dTc=zeros(1,3);   % RMS: error (process), error (sensor), command change (sensor)
a1=subplot(3,1,1); hold(a1,'on'); plot(a1,tout,R,':','Color',S.col.grey,'LineWidth',1.2);
for i=1:3
  [th,~]=simulate(ctrls{i},1,0, x0,tout,m,g,Lp,b,J,nP,n1,n2);
  eP(i)=rms_after(th-R);
  plot(a1,tout,th,'Color',cols(i,:),'LineWidth',1.1);
end
ylabel(a1,'\theta'); ylim(a1,[-0.6 0.6]);
title(a1,'Process noise, motion: the feedforward CPG drifts off the rhythm; feedback holds');
legend(a1,[{'reference'} names],'Location','eastoutside','Box','off'); S.apply(a1);

% Panels 2 and 3 use the sensor-noise runs (motion and command).
TC=cell(3,1);
a2=subplot(3,1,2); hold(a2,'on'); plot(a2,tout,R,':','Color',S.col.grey,'LineWidth',1.2);
for i=1:3
  [th,Tc]=simulate(ctrls{i},0,1, x0,tout,m,g,Lp,b,J,nP,n1,n2); TC{i}=Tc;
  eS(i)=rms_after(th-R); dTc(i)=rms_after(Tc-TC0{i});   % command change = noisy minus noise-free command
  plot(a2,tout,th,'Color',cols(i,:),'LineWidth',1.1);
end
ylabel(a2,'\theta'); ylim(a2,[-0.6 0.6]);
title(a2,'Sensor noise, motion: the limb inertia filters part of it, so all three stay near the rhythm');
legend(a2,[{'reference'} names],'Location','eastoutside','Box','off'); S.apply(a2);

% Panel 3 -- the same sensor-noise runs, but the COMMANDS.
a3=subplot(3,1,3); hold(a3,'on');
for i=1:3, plot(a3,tout,TC{i},'Color',cols(i,:),'LineWidth',1.0); end
xlabel(a3,'time (s)'); ylabel(a3,'command T');
title(a3,'Sensor noise, command: the reflex command is corrupted; the CPG command stays clean');
legend(a3,names,'Location','eastoutside','Box','off'); S.apply(a3);
fprintf('Step 2: RMS tracking error (rad) and RMS command change from sensor noise (N m)\n');
fprintf('%-18s %15s %15s %15s\n','controller','error, process','error, sensor','command change');
for i=1:3, fprintf('%-18s %15.4f %15.4f %15.4f\n',names{i},eP(i),eS(i),dTc(i)); end

%% Step 3: changing mechanics (the plant changes, the controllers keep the nominal model)
% Do: run. Each row runs the three controllers with no noise on a plant with one parameter changed,
% while every controller (and Tff) keeps the nominal values. Try your own factors in cases.
% Look for: which controller tolerates changed mechanics, and why the feedforward CPG does not
% (its torque is computed from the nominal values).
% Each factor scales one coefficient of the equation of motion. The plant stays a possible rigid body
% (J >= m*Lp^2) for a mass factor up to 1.6 or a length factor up to 1.26.
cases={'nominal',[1 1 1 1]; 'mass x1.3',[1.3 1 1 1]; 'length x1.2',[1 1.2 1 1];
       'damping x3',[1 1 3 1]; 'inertia x1.5',[1 1 1 1.5]};     % factors on [m Lp b J]
fprintf('\nStep 3: RMS tracking error (rad) with changed mechanics, no noise\n');
fprintf('%-14s %9s %9s %9s\n','plant','CPG','Reflex','Combined');
for c=1:size(cases,1)
  f=cases{c,2}; e=zeros(1,3);
  for i=1:3
    th=simulate(ctrls{i},0,0, x0,tout,m*f(1),g,Lp*f(2),b*f(3),J*f(4),nP,n1,n2);   % changed plant
    e(i)=rms_after(th-R);
  end
  fprintf('%-14s %9.4f %9.4f %9.4f\n',cases{c,1},e);
end

% ===================== EQUATION OF MOTION =====================
function dx = pendulum_torque_eom(x, m,g,Lp,b,J,T)
% Actuated pendulum:  J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T
%   Lp = distance from the pivot to the center of mass; J = inertia about the pivot.
%   state x = [theta; thetadot],  T = applied torque
% >>> FILL IN (return [thetadot; thetaddot], solving J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T for theta'')
error('FILL IN: return [thetadot; thetaddot], solving J*theta'''' = -m*g*Lp*sin(theta) - b*theta'' + T for theta''''. Replace this line with your code.');
end

% ---- one run: fixed-step RK4; returns the motion and the commanded torque ----
function [th,Tcmd] = simulate(ctrl, procOn, sensOn, x0,tout,m,g,Lp,b,J,nP,n1,n2)
  dt=tout(2)-tout(1); N=numel(tout); x=x0; th=zeros(N,1); Tcmd=zeros(N,1);
  for k=1:N
    t=tout(k);
    xm = x + sensOn*[n1(k); n2(k)];        % measured (noisy) state seen by the controller
    Tc = ctrl(t,xm);                        % controller command
    Tt = Tc + procOn*nP(k);                 % plant torque (add disturbance if process noise on)
    th(k)=x(1); Tcmd(k)=Tc;                 % record the state at time t and the command, then step
    f1=pendulum_torque_eom(x,         m,g,Lp,b,J,Tt);
    f2=pendulum_torque_eom(x+dt/2*f1, m,g,Lp,b,J,Tt);
    f3=pendulum_torque_eom(x+dt/2*f2, m,g,Lp,b,J,Tt);
    f4=pendulum_torque_eom(x+dt*f3,   m,g,Lp,b,J,Tt);
    x = x + dt/6*(f1+2*f2+2*f3+f4);
  end
end

% ---- first-order low-pass filter (no toolbox needed) ----
function y = lowpass1(u,dt,tau)
% y[k] = y[k-1] + (dt/tau)*(u[k] - y[k-1])   -> smooths white noise to a low-frequency signal
  a=dt/tau; y=zeros(size(u));
  for k=2:numel(u), y(k)=y(k-1)+a*(u(k)-y(k-1)); end
end

% ---- standard normal draws: Park-Miller generator + Box-Muller transform ----
function z = randn_lcg(n, seed)
% Gives identical noise in MATLAB and Python (randn and numpy draw different streams).
% x(k+1) = 16807*x(k) mod (2^31 - 1); integers stay below 2^53, so double arithmetic is exact.
  p=2^31-1; x=seed; u=zeros(2*n,1);
  for k=1:2*n
    x=mod(16807*x,p); u(k)=x/p;            % uniform on (0,1)
  end
  z=sqrt(-2*log(u(1:2:end))).*cos(2*pi*u(2:2:end));   % Box-Muller: pairs of uniforms -> one normal
end
