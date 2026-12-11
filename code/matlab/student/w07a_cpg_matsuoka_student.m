%% Week 7 Activity A: Coupled phase oscillators and a Matsuoka CPG
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% Two matched versions exist (*_complete.m answer key, *_student.m fill-in);
% identical once you complete the blanks. The equations of motion are in the
% local functions coupled_phase_eom, matsuoka_eom and matsuoka_pair_eom at the
% bottom. Three steps, each with one blank: phase locking, a single Matsuoka
% oscillator (plus a parameter table), and a coupled pair (a two-leg rhythm).
% Figures use daleyStyle.m. (See w07b for an Ijspeert amplitude-phase oscillator.)
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 1: two coupled phase oscillators lock in phase
% Do: fill in coupled_phase_eom (at the bottom), then run.
% Look for: does the phase difference keep drifting or settle? Compare each K with the printed threshold.
% The phase difference dphi = theta2 - theta1 satisfies dphi' = (w2 - w1) - 2K sin(dphi),
% so the pair locks once 2K >= |w2 - w1|, at sin(dphi*) = (w2 - w1)/(2K).
w1=1.0; w2=1.2; Kvals=[0 0.05 0.2];
opts=odeset('RelTol',1e-7,'AbsTol',1e-9);                % same tolerances as the Python version
figure('Name','Phase locking'); colororder(S.order);
for i=1:numel(Kvals)
  K=Kvals(i);
  [t,TH]=ode45(@(t,th) coupled_phase_eom(t,th,w1,w2,K),linspace(0,100,3000),[0;1],opts);
  ax=subplot(1,3,i); plot(ax,t,sin(TH(:,2)-TH(:,1)),'-','Color',S.col.navy,'LineWidth',1.3);
  xlabel(ax,'time'); ylabel(ax,'sin(\Delta\phi)'); ylim(ax,[-1.1 1.1]);
  title(ax,sprintf('K = %.2f',K)); S.apply(ax);
end
sgtitle('Weak coupling drifts; strong enough coupling locks the phase difference');
fprintf('Locking threshold K* = |w2 - w1|/2 = %.2f. Predicted locked difference at K = 0.2: %.3f rad\n', ...
        abs(w2-w1)/2, asin((w2-w1)/(2*0.2)));

%% Step 2: a single two-neuron Matsuoka oscillator (states over time)
% Do: fill in matsuoka_eom (at the bottom), then run; the parameter table at the end of the step runs on its own.
% Look for: the two neurons alternate (a half-center rhythm); then read the table.
tau1=1; tau2=2; a=2.5; bb=2.5; c=1;   % rise, adaptation, inhibition, fatigue, tonic drive
[t,Sm]=ode45(@(t,s) matsuoka_eom(t,s,tau1,tau2,a,bb,c),linspace(0,40,3000),[0.1 0 -0.1 0],opts);
y1=max(0,Sm(:,1)); y2=max(0,Sm(:,3));
figure('Name','Matsuoka oscillator'); colororder(S.order);
a1=subplot(2,1,1); hold(a1,'on');
plot(a1,t,y1,'-', 'Color',S.col.navy,   'LineWidth',1.4);
plot(a1,t,y2,'--','Color',S.col.magenta,'LineWidth',1.4);
ylabel(a1,'neuron output'); title(a1,'Two-neuron Matsuoka half-center oscillator');
legend(a1,{'y_1','y_2'},'Location','best','Box','off'); S.apply(a1);
a2=subplot(2,1,2); plot(a2,t,y1-y2,'-','Color',S.col.teal,'LineWidth',1.5);
xlabel(a2,'time'); ylabel(a2,'motor output  y_1 - y_2'); S.apply(a2);

% What sets the rhythm? Each row changes one parameter from the baseline above.
% Read the table: which parameter sets the period, which the amplitude, and when
% does the rhythm stop?
cases={'baseline',              [tau1 tau2 a bb c];
       'tonic drive c = 2',     [tau1 tau2 a bb 2];
       'time constants halved', [tau1/2 tau2/2 a bb c];
       'inhibition a = 1.5',    [tau1 tau2 1.5 bb c];
       'inhibition a = 3.5',    [tau1 tau2 3.5 bb c]};
fprintf('\nMatsuoka parameter table (after the start-up transient)\n');
for i=1:size(cases,1)
  p=cases{i,2};
  [tp,Sp]=ode45(@(t,s) matsuoka_eom(t,s,p(1),p(2),p(3),p(4),p(5)),linspace(0,80,16001),[0.1 0 -0.1 0],opts);
  m=max(0,Sp(:,1))-max(0,Sp(:,3)); keep=tp>40;
  [per,amp]=rhythm_stats(tp(keep),m(keep));
  if isnan(per)
    fprintf('  %-22s  no oscillation (one neuron stays on)\n',cases{i,1});
  else
    fprintf('  %-22s  period %5.2f   peak-to-peak output %4.2f\n',cases{i,1},per,amp);
  end
end

%% Step 3: couple two Matsuoka units into a two-leg rhythm
% Do: fill in the two cross-inhibition lines in matsuoka_pair_eom (at the bottom), then run.
% Look for: the phase difference at each coupling weight, and why the strongest weight stops the rhythm.
% Each neuron of leg A is also inhibited by the matching neuron of leg B (weight wc),
% and the reverse (equations in matsuoka_pair_eom). Leg B starts almost in phase with A.
s0=[0.1 0 -0.1 0, 0.12 0.01 -0.1 0];
wcPlot=[0 0.5];
figure('Name','Coupled Matsuoka pair'); colororder(S.order);
for i=1:numel(wcPlot)
  wc=wcPlot(i);
  [tp,mA,mB]=run_pair(wc,tau1,tau2,a,bb,c,s0,opts);
  ax=subplot(2,1,i); hold(ax,'on');
  plot(ax,tp,mA,'-', 'Color',S.col.navy,   'LineWidth',1.4);
  plot(ax,tp,mB,'--','Color',S.col.magenta,'LineWidth',1.4);
  ylabel(ax,'motor output');
  title(ax,sprintf('w_c = %.2f: legs differ in phase by %.0f degrees',wc,phase_diff_deg(tp,mA,mB)));
  legend(ax,{'leg A','leg B'},'Location','eastoutside','Box','off'); S.apply(ax);
end
xlabel(ax,'time');
fprintf('\nCoupled pair, phase difference between the legs\n');
for wc=[0 0.25 0.5 1.0]
  [tp,mA,mB]=run_pair(wc,tau1,tau2,a,bb,c,s0,opts);
  if isnan(rhythm_stats(tp,mA))
    fprintf('  wc = %.2f: no oscillation\n',wc);
  else
    fprintf('  wc = %.2f: %5.1f degrees\n',wc,phase_diff_deg(tp,mA,mB));
  end
end

% ===================== EQUATIONS OF MOTION =====================
function dth = coupled_phase_eom(~, th, w1, w2, K)
% Two coupled phase oscillators:
%   theta_i' = omega_i + K*sin(theta_j - theta_i)     state th = [theta1; theta2]
% >>> FILL IN (return [theta1'; theta2'] from theta_i' = omega_i + K*sin(theta_j - theta_i))
error('FILL IN: return [theta1''; theta2''] from theta_i'' = omega_i + K*sin(theta_j - theta_i). Replace this line with your code.');
end

function ds = matsuoka_eom(~, s, tau1, tau2, a, b, c)
% Two-neuron Matsuoka half-center oscillator (mutual inhibition + fatigue).
%   tau1*u_i' = c - u_i - a*y_j - b*f_i,   tau2*f_i' = y_i - f_i,   y_i = max(0,u_i)
%   state s = [u1; f1; u2; f2]
  u1=s(1); f1=s(2); u2=s(3); f2=s(4);
  y1=max(0,u1); y2=max(0,u2);
% >>> FILL IN (return [u1'; f1'; u2'; f2'] from the two equations above (u rates divide by tau1, f rates by tau2))
error('FILL IN: return [u1''; f1''; u2''; f2''] from the two equations above (u rates divide by tau1, f rates by tau2). Replace this line with your code.');
end

function ds = matsuoka_pair_eom(t, s, tau1, tau2, a, b, c, wc)
% Two Matsuoka units, legs A and B, state s = [u1A f1A u2A f2A u1B f1B u2B f2B].
% Each unit follows matsuoka_eom; in addition each neuron is inhibited by the
% matching neuron of the other leg:  tau1*u_iA' gains -wc*y_iB, and the reverse.
  yA=max(0,s([1 3])); yB=max(0,s([5 7]));
  dsA=matsuoka_eom(t,s(1:4),tau1,tau2,a,b,c);
  dsB=matsuoka_eom(t,s(5:8),tau1,tau2,a,b,c);
% >>> FILL IN (from entries 1 and 3 of dsA subtract wc*yB/tau1, and from those of dsB subtract wc*yA/tau1)
error('FILL IN: from entries 1 and 3 of dsA subtract wc*yB/tau1, and from those of dsB subtract wc*yA/tau1. Replace this line with your code.');
  ds=[dsA; dsB];
end

% ---- helpers: run the coupled pair; period, amplitude and phase difference of a rhythm ----
function [tp, mA, mB] = run_pair(wc, tau1, tau2, a, bb, c, s0, opts)
% Simulate the coupled pair for 120 time units; return the last 30 (after the
% transient) and the motor output y1 - y2 of each leg.
  [tp,Sp]=ode45(@(t,s) matsuoka_pair_eom(t,s,tau1,tau2,a,bb,c,wc),linspace(0,120,24001),s0,opts);
  mA=max(0,Sp(:,1))-max(0,Sp(:,3)); mB=max(0,Sp(:,5))-max(0,Sp(:,7));
  keep=tp>=90; tp=tp(keep); mA=mA(keep); mB=mB(keep);
end

function [per, amp] = rhythm_stats(t, m)
  amp=max(m)-min(m); up=find(m(1:end-1)<0 & m(2:end)>=0);   % upward zero crossings
  if amp<1e-3 || numel(up)<2, per=NaN; return, end
  per=mean(diff(t(up)));
end

function d = phase_diff_deg(t, mA, mB)
% phase difference between two rhythms, 0 (in phase) to 180 (antiphase) degrees
  upA=t(find(mA(1:end-1)<0 & mA(2:end)>=0)); upB=t(find(mB(1:end-1)<0 & mB(2:end)>=0));
  per=mean(diff(upA)); lag=mod(upB(end)-upA(find(upA<=upB(end),1,'last')),per)/per*360;
  d=min(lag,360-lag);
end
