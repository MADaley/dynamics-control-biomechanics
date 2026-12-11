%% Week 8 Activity: A center-of-mass feedback model of a postural response
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% Following Welch & Ting (2008): the muscle activity in a postural response is
% reproduced by a delayed, weighted sum of center-of-mass (CoM) acceleration,
% velocity, and position. That governing feedback law is the local function
% com_feedback at the bottom. Step 3 recovers synergies with the SVD from
% Week 1. Figures use daleyStyle.m.
%   Two matched versions exist (*_complete.m answer key, *_student.m fill-in).
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 1: a support-surface perturbation and the resulting CoM kinematics
% Do: run. The perturbation and the CoM motion are prescribed, so the loop is open: muscle activity
% does not act back on the CoM here.
% Look for: the order of the peaks (acceleration, then velocity, then position).
% Prescribe a biphasic CoM acceleration transient; integrate to velocity/position.
dt=0.001; t=(0:dt:1.5)';
acc = 3*exp(-((t-0.15)/0.05).^2) - 1.5*exp(-((t-0.35)/0.10).^2);   % m/s^2
vel = cumtrapz(t,acc);
pos = cumtrapz(t,vel);

%% Step 2: reconstruct muscle activity as delayed CoM feedback
% Do: fill in com_feedback (at the bottom), run, then change ka, kv, kp and delay and rerun.
% Look for: which term shapes the first burst and which the later activity. Why does the delay only
% shift the burst in this open-loop model?
ka=1.0; kv=0.5; kp=0.3; delay=0.10;          % gains and sensorimotor delay (s)
nd=round(delay/dt);
shift=@(x) [zeros(nd,1); x(1:end-nd)];       % pure sensorimotor time delay
emg = com_feedback(shift(acc),shift(vel),shift(pos),ka,kv,kp);   % governing law (bottom)

figure('Name','CoM feedback model of a postural response'); colororder(S.order);
a1=subplot(2,1,1); hold(a1,'on');
plot(a1,t,acc,'-', 'Color',S.col.navy,   'LineWidth',1.3);
plot(a1,t,vel,'--','Color',S.col.magenta,'LineWidth',1.3);
plot(a1,t,pos,'-.','Color',S.col.teal,   'LineWidth',1.3);
ylabel(a1,'CoM kinematics'); title(a1,'A support-surface perturbation drives CoM motion');
legend(a1,{'CoM accel','CoM vel','CoM pos'},'Location','best','Box','off'); S.apply(a1);
a2=subplot(2,1,2); hold(a2,'on');
plot(a2,t,ka*shift(acc),'--','Color',S.col.navy,   'LineWidth',1.1);
plot(a2,t,kv*shift(vel),'--','Color',S.col.magenta,'LineWidth',1.1);
plot(a2,t,kp*shift(pos),'--','Color',S.col.teal,   'LineWidth',1.1);
plot(a2,t,emg,'-','Color',S.col.orange,'LineWidth',1.8);
xlabel(a2,'time (s)'); ylabel(a2,'muscle activity');
title(a2,'A delayed weighted sum of CoM kinematics reproduces the EMG burst');
legend(a2,{'accel term','vel term','pos term','reconstructed EMG'},'Location','best','Box','off');
S.apply(a2);

%% Step 3: synergies in the multi-muscle response (SVD, from Week 1)
% Do: run. The five-muscle data set is built from two synergies plus noise.
% Look for: how many components account for the variance, and why that number is guaranteed for these data.
rng(0);
W=[1 0.2; 0.8 0.3; 0.2 1; 0.1 0.9; 0.5 0.5]';          % 2 synergies x 5 muscles
temporal=[emg, max(0, 0.7*shift(emg) + 0.2*vel)];      % two temporal drives
Emg5 = temporal*W + 0.02*randn(numel(t),5);
[U,Sig,V]=svd(Emg5-mean(Emg5),'econ');
vex=diag(Sig).^2/sum(diag(Sig).^2);
figure('Name','Synergies in the postural response');
ax=axes; bar(ax,vex,'FaceColor',S.col.navy,'EdgeColor','none');
xlabel(ax,'component'); ylabel(ax,'fraction of variance');
title(ax,'Two synergies account for most of the multi-muscle response'); S.apply(ax);
fprintf('Variance explained, first three components: %.2f  %.2f  %.2f\n', vex(1:3));

% ===================== GOVERNING EQUATION (feedback law) =====================
function emg = com_feedback(accD, velD, posD, ka, kv, kp)
% CoM feedback law (Welch & Ting 2008): muscle activity is a half-wave-rectified
% weighted sum of DELAYED CoM acceleration, velocity, and position.
%   EMG = max(0, ka*acc + kv*vel + kp*pos)
% >>> FILL IN (emg = weighted sum ka*accD + kv*velD + kp*posD, with negative values set to 0 (max with 0))
error('FILL IN: emg = weighted sum ka*accD + kv*velD + kp*posD, with negative values set to 0 (max with 0). Replace this line with your code.');
end
