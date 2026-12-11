%% Week 7 Activity B: An Ijspeert amplitude-controlled phase (Hopf-type) oscillator
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% A Hopf-type oscillator written directly in phase and amplitude (not Cartesian
% x-y), the form Ijspeert uses for locomotor CPGs (Ijspeert et al. 2007,
% Science; Ijspeert 2008 review). The phase sets the timing of the rhythm and the amplitude
% is a separately controlled state that critically damps to a set value R:
%
%     theta' = 2*pi*nu
%     r''    = a*( (a/4)*(R - r) - r' )
%     output x = r*(1 + cos(theta))
%
% Because amplitude and frequency are explicit states/inputs (R, nu), they can be
% changed online and the output follows smoothly, which is why this form is used
% to drive gait. The equations of motion are the local functions at the bottom.
% Two matched versions exist (*_complete.m answer key, *_student.m fill-in).
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 1: a single oscillator -- amplitude converges to R, phase advances at the set frequency
% Do: before the meeting, run the complete version and look at the figures; the fill-ins are optional.
% Look for: r rises to R and stays there, and the phase portrait spirals out to a circle of radius R.
a=8; R=1.0; nu=1.0;                       % convergence rate, amplitude, frequency (Hz)
Rfun=@(t) R; nufun=@(t) nu;
[t,s]=ode45(@(t,s) hopf_single_eom(t,s,a,Rfun,nufun),linspace(0,6,900),[0; 0.1; 0]);
r=s(:,2); theta=s(:,1); x=r.*(1+cos(theta));      % output signal
figure('Name','Amplitude-phase oscillator: states over time');
a1=subplot(2,1,1); hold(a1,'on');
plot(a1,t,r,'-','Color',S.col.navy,'LineWidth',1.5);
yline(a1,R,':','Color',S.col.grey,'LineWidth',1.2);        % amplitude setpoint (informative)
ylabel(a1,'amplitude r'); title(a1,'Amplitude is a controlled state (r \rightarrow R)');
legend(a1,{'r(t)','setpoint R'},'Location','best','Box','off'); S.apply(a1);
a2=subplot(2,1,2); plot(a2,t,x,'-','Color',S.col.magenta,'LineWidth',1.5);
xlabel(a2,'time (s)'); ylabel(a2,'output x = r(1+cos\theta)'); S.apply(a2);

% the same solution as a limit cycle in the plane (r cos theta, r sin theta)
figure('Name','Amplitude-phase oscillator: phase portrait');
ax=axes; plot(ax,r.*cos(theta),r.*sin(theta),'-','Color',S.col.navy,'LineWidth',1.3);
axis(ax,'equal'); xlabel(ax,'r cos\theta'); ylabel(ax,'r sin\theta');
title(ax,'Spiralling out to a circular limit cycle of radius R'); S.apply(ax);

%% Step 2: online modulation -- step the amplitude and frequency mid-run
% Look for: at t = 6 s the amplitude and frequency change and the output follows smoothly, with no jump.
Rmod =@(t) 0.5 + 0.5*(t>=6);              % amplitude 0.5 -> 1.0 at t = 6 s
numod=@(t) 1.0 + 0.5*(t>=6);              % frequency 1.0 -> 1.5 Hz at t = 6 s
[t,s]=ode45(@(t,s) hopf_single_eom(t,s,a,Rmod,numod),linspace(0,12,1800),[0; 0.5; 0]);
r=s(:,2); theta=s(:,1); x=r.*(1+cos(theta));
figure('Name','Amplitude-phase oscillator: online modulation');
b1=subplot(2,1,1); hold(b1,'on');
plot(b1,t,r,'-','Color',S.col.navy,'LineWidth',1.5);
plot(b1,t,arrayfun(Rmod,t),':','Color',S.col.grey,'LineWidth',1.2);
ylabel(b1,'amplitude r'); title(b1,'Amplitude and frequency can be changed online');
legend(b1,{'r(t)','setpoint R(t)'},'Location','best','Box','off'); S.apply(b1);
b2=subplot(2,1,2); plot(b2,t,x,'-','Color',S.col.magenta,'LineWidth',1.5);
xlabel(b2,'time (s)'); ylabel(b2,'output x'); S.apply(b2);

%% Step 3: two coupled oscillators lock to a set phase difference (a two-leg CPG)
% Look for: the two outputs settle half a cycle apart (Delta = pi). Try another Delta, such as pi/2.
a=8; R=1.0; nu=1.0; w=4.0; Delta=pi;      % coupling weight w, desired phase diff Delta (antiphase)
[t,s]=ode45(@(t,s) hopf_pair_eom(t,s,a,R,nu,w,Delta),linspace(0,8,1600),[0;0.1;0;  2;0.1;0]);
x1=s(:,2).*(1+cos(s(:,1))); x2=s(:,5).*(1+cos(s(:,4)));
figure('Name','Coupled amplitude-phase oscillators (two-leg CPG)');
ax=axes; hold(ax,'on');
plot(ax,t,x1,'-', 'Color',S.col.navy,   'LineWidth',1.5);
plot(ax,t,x2,'--','Color',S.col.magenta,'LineWidth',1.5);
xlabel(ax,'time (s)'); ylabel(ax,'output');
title(ax,'Phase coupling drives the two outputs to antiphase');
legend(ax,{'leg 1','leg 2'},'Location','best','Box','off'); S.apply(ax);

% ===================== EQUATIONS OF MOTION =====================
function ds = hopf_single_eom(t, s, a, Rfun, nufun)
% Amplitude-controlled phase oscillator (Ijspeert 2007), phase-amplitude form.
%   theta' = 2*pi*nu ;  r'' = a*((a/4)*(R - r) - r')     state s = [theta; r; rdot]
  theta=s(1); r=s(2); rdot=s(3); %#ok<NASGU>
% >>> FILL IN (return [theta'; r'; r''] using Rfun(t) and nufun(t))
error('FILL IN: return [theta''; r''; r''''] using Rfun(t) and nufun(t). Replace this line with your code.');
end

function ds = hopf_pair_eom(~, s, a, R, nu, w, Delta)
% Two amplitude-controlled phase oscillators, coupled through their phases so
% that at lock  theta2 - theta1 -> Delta:
%   theta_i' = 2*pi*nu + r_j*w*sin(theta_j - theta_i -/+ Delta)
%   state s = [theta1; r1; rdot1; theta2; r2; rdot2]
  th1=s(1); r1=s(2); rd1=s(3); th2=s(4); r2=s(5); rd2=s(6);
% >>> FILL IN (the two coupled phase rates dth1, dth2)
error('FILL IN: the two coupled phase rates dth1, dth2. Replace this line with your code.');
  drd1 = a*((a/4)*(R - r1) - rd1);
  drd2 = a*((a/4)*(R - r2) - rd2);
  ds = [ dth1; rd1; drd1;  dth2; rd2; drd2 ];
end
