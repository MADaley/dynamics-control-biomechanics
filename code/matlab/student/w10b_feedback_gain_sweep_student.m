%% Week 10 Capstone (variant B): the optimal feedback gain
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% Companion to w10_capstone_cpg_reflex. Here the feedback gain L is an explicit
% swept parameter, so we can reproduce the central Ryu & Kuo (2021) result in the
% simplest possible model: pure feedforward (L = 0) is vulnerable to process
% noise, high feedback gain amplifies sensor noise, and an ENERGETIC-style cost
% (tracking error plus control effort) is minimized at an INTERMEDIATE gain.
%
% The task is to track a desired rhythm theta_ref(t). The controller blends:
%   * a feedforward "internal model": the exact inverse dynamics that would
%     produce theta_ref with no noise (the CPG analogue, which receives no information about disturbances);
%   * sensory feedback of gain L: a PD correction toward theta_ref computed from
%     the NOISY measured state (so it follows sensor noise, which costs effort).
%
% Two modeling choices make the trade-off appear at realistic gains, matching the
% physics: process noise is a broadband disturbance torque (feedback rejects its
% low-frequency part), and sensor noise is band-limited to the movement timescale
% (so higher gain lets more of it into the commands). The cost weights control
% effort, the analogue of the energetic cost Ryu & Kuo minimize.
%
% The pendulum equation of motion is the local function pendulum_torque_eom.
% Figures use daleyStyle.m. Two matched versions exist (complete / student).
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 0: model, task, and noise
% Do: run. This sets the model, the task and one noise realization reused for every gain.
% Lp is the distance from the pivot to the center of mass; J is the moment of inertia about the pivot.
% A rigid body needs J >= m*Lp^2 (parallel-axis theorem, J = Icm + m*Lp^2). Here m*Lp^2 = 0.0625,
% so Icm = 0.0375 kg m^2: a compact segment with its mass spread about the center of mass.
m=4; g=9.81; Lp=0.125; b=0.05; J=0.10;    % pendulum: mass (kg), Lp (m), damping (N m s/rad), J (kg m^2)
assert(J >= m*Lp^2, 'J must be at least m*Lp^2 (parallel-axis theorem).');
freq=1.0; A=0.2;                               % desired rhythm: frequency (Hz), amplitude (rad)
kp0=1.0; kd0=0.2;                           % feedback shape (position, velocity), scaled by L
Ttot=15; dt=0.001; tvec=(0:dt:Ttot)';      % long run for stable error statistics
sigProc=2.0;                                % process (disturbance torque) noise std, broadband
sigSensor=0.03;                             % sensor noise std (rad and rad/s)
tauS=0.06;                                  % sensor-noise correlation time (s): low-frequency,
                                            % on the movement timescale, where feedback gain trades off
rho=2e-3;                                   % weight on control effort in the cost (energetic analogue)
% one fixed noise realization, reused for every gain so the curves are smooth
z=reshape(randn_lcg(3*numel(tvec),1),[],3);                      % one stream of standard normal draws (seed 1), 3 columns
nP=sigProc*z(:,1);                                               % process: broadband disturbance torque
n1=lowpass1(z(:,2),dt,tauS); n1=sigSensor*n1/std(n1);            % sensor: band-limited to movement timescale
n2=lowpass1(z(:,3),dt,tauS); n2=sigSensor*n2/std(n2);

%% Step 1: sweep the feedback gain under process-only, sensor-only, and both
% Do: fill in the PD feedback torque in run_trial (at the bottom), then run the sweep.
% Look for: the printed optimal gain, then the total, process-only and sensor-only costs at L = 0,
% at the optimal L and at the largest L.
% Cost = sqrt( mean(tracking error^2) + rho*mean(feedback effort^2) ).
gains=linspace(0,25,26);
costProc=zeros(size(gains)); costSens=costProc; costBoth=costProc;
for i=1:numel(gains)
  L=gains(i);
  [ep,fp]=run_trial(L,1,0, m,g,Lp,b,J,freq,A,kp0,kd0,dt,tvec,nP,n1,n2); costProc(i)=hypot(ep,sqrt(rho)*fp);
  [es,fs]=run_trial(L,0,1, m,g,Lp,b,J,freq,A,kp0,kd0,dt,tvec,nP,n1,n2); costSens(i)=hypot(es,sqrt(rho)*fs);
  [eb,fb]=run_trial(L,1,1, m,g,Lp,b,J,freq,A,kp0,kd0,dt,tvec,nP,n1,n2); costBoth(i)=hypot(eb,sqrt(rho)*fb);
end
[cmin,imin]=min(costBoth); Lopt=gains(imin);
fprintf('Optimal feedback gain (minimizes total cost): L = %.1f\n', Lopt);
for j=[1 imin numel(gains)]                 % no feedback, the optimum, the largest gain
  fprintf('L = %4.1f: total cost %.4f (process only %.4f, sensor only %.4f)\n', ...
          gains(j), costBoth(j), costProc(j), costSens(j));
end

%% Step 2: the performance curve (the Ryu & Kuo optimality result)
% Do: run.
% Look for: which curve rises with gain, which falls, and where the total cost is lowest.
figure('Name','Optimal feedback gain'); colororder(S.order);
ax=axes; hold(ax,'on');
plot(ax,gains,costProc,'-o', 'Color',S.col.navy,   'LineWidth',1.5,'MarkerFaceColor',S.col.navy,'MarkerSize',3);
plot(ax,gains,costSens,'--s','Color',S.col.magenta,'LineWidth',1.5,'MarkerSize',3);
plot(ax,gains,costBoth,'-.^','Color',S.col.teal,   'LineWidth',1.8,'MarkerSize',3);
plot(ax,Lopt,cmin,'p','Color',S.col.orange,'MarkerFaceColor',S.col.orange,'MarkerSize',13);
xlabel(ax,'feedback gain L'); ylabel(ax,'cost (tracking error + control effort)');
title(ax,'Process noise raises the cost at low gain; sensor noise raises it at high gain');
legend(ax,{'process noise only','sensor noise only','both (total cost)','optimal L'},'Location','north','Box','off');
S.apply(ax);

%% Step 3: what the two extremes cost (drift at low gain, effort at high gain)
% Do: run.
% Look for: the low-gain failure in the motion (drift) and the high-gain failure in the command (jitter).
Lhi=gains(end);
[~,~,th0]    =run_trial(0,   1,1, m,g,Lp,b,J,freq,A,kp0,kd0,dt,tvec,nP,n1,n2);
[~,~,thO,tO] =run_trial(Lopt,1,1, m,g,Lp,b,J,freq,A,kp0,kd0,dt,tvec,nP,n1,n2);
[~,~,~,  tH] =run_trial(Lhi, 1,1, m,g,Lp,b,J,freq,A,kp0,kd0,dt,tvec,nP,n1,n2);
ref=A*sin(2*pi*freq*tvec);
figure('Name','What the extremes cost'); colororder(S.order);
a1=subplot(2,1,1); hold(a1,'on');
plot(a1,tvec,ref,':','Color',S.col.grey,   'LineWidth',1.2);
plot(a1,tvec,th0,'-','Color',S.col.navy,   'LineWidth',1.1);
plot(a1,tvec,thO,'--','Color',S.col.teal,  'LineWidth',1.1);
ylabel(a1,'\theta (rad)'); ylim(a1,[-0.6 0.6]);
title(a1,'Motion: pure feedforward (L=0) drifts under process noise; L_{opt} tracks the reference');
legend(a1,{'reference','L = 0','L = L_{opt}'},'Location','eastoutside','Box','off'); S.apply(a1);
a2=subplot(2,1,2); hold(a2,'on');
plot(a2,tvec,tH,'-','Color',S.col.magenta,'LineWidth',1.0);   % large gain first, so L_opt draws on top
plot(a2,tvec,tO,'-','Color',S.col.teal,   'LineWidth',1.0);
xlabel(a2,'time (s)'); ylabel(a2,'feedback torque');
title(a2,'Command: at high gain the feedback torque follows sensor noise (large, jittery effort)');
legend(a2,{'L large','L = L_{opt}'},'Location','eastoutside','Box','off'); S.apply(a2);

% ===================== EQUATION OF MOTION =====================
function dx = pendulum_torque_eom(x, m,g,Lp,b,J,T)
% Actuated pendulum:  J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T
%   Lp = distance from the pivot to the center of mass; J = inertia about the pivot.
%   state x = [theta; thetadot],  T = applied torque
% >>> FILL IN (return [thetadot; thetaddot], solving J*theta'' = -m*g*Lp*sin(theta) - b*theta' + T for theta'')
error('FILL IN: return [thetadot; thetaddot], solving J*theta'''' = -m*g*Lp*sin(theta) - b*theta'' + T for theta''''. Replace this line with your code.');
end

% ---- one trial: fixed-step RK4; returns RMS tracking error, RMS feedback effort, trace ----
function [err,eff,th,tfb] = run_trial(L,procOn,sensOn, m,g,Lp,b,J,freq,A,kp0,kd0,dt,tvec,nP,n1,n2)
  w=2*pi*freq; N=numel(tvec);
  x=[0; A*w];                        % start on the reference (theta_ref(0)=0, dref(0)=A*w)
  th=zeros(N,1); tfb=zeros(N,1);
  for k=1:N
    t=tvec(k);
    r=A*sin(w*t); dr=A*w*cos(w*t); ddr=-A*w^2*sin(w*t);
    % feedforward = exact inverse dynamics of the reference (the CPG's internal model)
    Tff = J*ddr + b*dr + m*g*Lp*sin(r);
    % feedback toward the reference using the NOISY measured state, gain L
    xm = x + sensOn*[n1(k); n2(k)];
    % >>> FILL IN (Tfb = -L*(kp0*(position error) + kd0*(velocity error)), errors of the measured state xm from r and dr)
    error('FILL IN: Tfb = -L*(kp0*(position error) + kd0*(velocity error)), errors of the measured state xm from r and dr. Replace this line with your code.');
    Tt = Tff + Tfb + procOn*nP(k);   % plant torque (add disturbance if process noise on)
    th(k)=x(1); tfb(k)=Tfb;          % record the state at time t and the feedback torque, then step
    % fixed-step RK4 with control/noise held over the step (zero-order hold)
    f1=pendulum_torque_eom(x,         m,g,Lp,b,J,Tt);
    f2=pendulum_torque_eom(x+dt/2*f1, m,g,Lp,b,J,Tt);
    f3=pendulum_torque_eom(x+dt/2*f2, m,g,Lp,b,J,Tt);
    f4=pendulum_torque_eom(x+dt*f3,   m,g,Lp,b,J,Tt);
    x = x + dt/6*(f1+2*f2+2*f3+f4);
  end
  i0=round(0.25*N);                  % drop the first i0 samples (the initial transient)
  err=sqrt(mean((th(i0+1:end)-A*sin(w*tvec(i0+1:end))).^2));
  eff=sqrt(mean(tfb(i0+1:end).^2));
end

% ---- first-order low-pass filter (no toolbox needed) ----
function y = lowpass1(u,dt,tau)
% y[k] = y[k-1] + (dt/tau)*(u[k] - y[k-1])   -> smooths white noise to a low-frequency signal
% y starts at 0, so the first raw sample does not enter unfiltered (no start-up spike)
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
