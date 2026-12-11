%% Week 1 Activity: Linear algebra you can see (eigenvectors and the SVD)
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% HOW TO USE THIS SCRIPT
%   Work through it one cell at a time (Ctrl+Enter, or Cmd+Enter on a Mac,
%   runs a %% cell). Read the comment, run the cell, and look at the figure
%   before moving on. Run the cells in order: later cells use variables
%   that earlier cells create.
%   Two versions of this file exist and are identical once completed:
%     *_complete.m : every step filled in (answer key / reference).
%     *_student.m  : the same steps with key lines left blank to write yourself.
%   The student version will error until you fill in each blank.
%   Figures use the lab house style via daleyStyle.m (kept one folder up).
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();

%% Step 1: What does a 2x2 matrix do to space?
% Do: define A and run; then try a matrix of your own (a rotation, a shear, a reflection).
% Look for: which edge of the square keeps its direction, and how much is it stretched?
% A matrix is a linear transformation. Predict what this matrix does to the
% unit square, then check.
% >>> FILL IN (define a 2x2 matrix A (try [2 1; 0 1], or invent your own))
error('FILL IN: define a 2x2 matrix A (try [2 1; 0 1], or invent your own). Replace this line with your code.');
unitsq = [0 1 1 0 0; 0 0 1 1 0];      % unit-square corners as a closed loop
mapped = A*unitsq;
figure('Name','Step 1: a matrix is a transformation');
ax = axes; hold(ax,'on');
plot(ax, unitsq(1,:),unitsq(2,:),'-o','Color',S.col.navy,   'LineWidth',1.6);
plot(ax, mapped(1,:),mapped(2,:),'--s','Color',S.col.magenta,'LineWidth',1.6);
axis(ax,'equal'); xlabel(ax,'x'); ylabel(ax,'y');
title(ax,'A 2x2 matrix maps the unit square to a parallelogram');
legend(ax,{'unit square','A * square'},'Location','best','Box','off');
S.apply(ax);

%% Step 2: Eigen-decomposition of a joint-space inertia matrix
% Do: write M11, M12 and M22 from the formulas below and assemble M; run; then change q2 and rerun.
% Look for: how many times larger is the larger eigenvalue? Which joint dominates the direction of least inertia?
% Two-link planar arm. The configuration-space inertia (mass) matrix M(q)
% says how hard it is to accelerate each joint in a given posture.
% Link masses m1, m2; upper-arm length l1; joint-to-center-of-mass distances
% lc1, lc2; link inertias about their centers of mass I1, I2; elbow angle q2:
%   M11 = I1 + I2 + m1*lc1^2 + m2*(l1^2 + lc2^2 + 2*l1*lc2*cos(q2))
%   M12 = M21 = I2 + m2*(lc2^2 + l1*lc2*cos(q2))
%   M22 = I2 + m2*lc2^2
m1=2; m2=1; l1=0.4; lc1=0.2; lc2=0.2; I1=0.03; I2=0.01;
q2 = pi/3;    % elbow angle sets the posture
% >>> FILL IN (write M11, M12 and M22 from the three formulas above, then the symmetric 2x2 matrix M (M12 on both off-diagonals))
error('FILL IN: write M11, M12 and M22 from the three formulas above, then the symmetric 2x2 matrix M (M12 on both off-diagonals). Replace this line with your code.');
[V,D] = eig(M);
fprintf('Inertia eigenvalues: %.4f, %.4f\n', D(1,1), D(2,2));
disp('Eigenvectors (columns) are the joint-space directions of least/most inertia:');
fprintf('  %8.4f  %8.4f\n', V.');       % one row of V per line
% The eigenvector with the smaller eigenvalue is the direction of least inertia.

%% Step 3: The SVD finds movement primitives (muscle synergies) in data
% Do: center the data (given), fill in the SVD and the variance fractions, and run.
% Look for: how many components reach the 95 percent line? Does that match the 2 synergies we built in?
% Build a synthetic EMG data set: T time samples by M muscles, generated from
% just 2 underlying synergies plus noise. The SVD should reveal that the data
% are essentially 2-dimensional.
rng(0,'twister');                      % Mersenne Twister, seed 0: the same random stream as the Python version
T=200; nMus=8; t=linspace(0,1,T)';
C = [exp(-((t-0.30)/0.10).^2), exp(-((t-0.60)/0.15).^2)];   % T x 2 activation profiles
W = [0.9 0.1; 0.8 0.2; 0.6 0.3; 0.2 0.7; 0.1 0.9; 0.3 0.8; 0.7 0.4; 0.5 0.5]';  % 2 x 8 weights
noise = 0.03*sqrt(12)*(rand(nMus,T)' - 0.5);   % uniform noise with s.d. 0.03 (drawn nMus x T, then transposed, to match Python value for value)
Dmat = C*W + noise;                    % T x 8 data matrix
Dc = Dmat - mean(Dmat,1);              % subtract each channel's mean: the squared singular values are then variances
% >>> FILL IN ([U,Sig,Vsv] = economy SVD of the centered data Dc; sv = the singular values (diagonal of Sig) as a column; varExpl = each sv squared divided by the sum of all sv squared)
error('FILL IN: [U,Sig,Vsv] = economy SVD of the centered data Dc; sv = the singular values (diagonal of Sig) as a column; varExpl = each sv squared divided by the sum of all sv squared. Replace this line with your code.');
cumExpl = cumsum(varExpl);             % cumulative fraction of variance
n95 = find(cumExpl >= 0.95, 1);        % fewest components that reach 95 percent
figure('Name','Step 3: SVD of movement data','Units','inches','Position',[1 1 9 4]);   % matplotlib figsize (9, 4)
ax1 = subplot(1,2,1);
bar(ax1, varExpl, 'FaceColor',S.col.navy, 'EdgeColor','none');
xlabel(ax1,'component'); ylabel(ax1,'fraction of variance');
title(ax1,'How many synergies?'); S.apply(ax1);
ax2 = subplot(1,2,2); hold(ax2,'on');
plot(ax2, cumExpl,'-o','Color',S.col.navy,'LineWidth',1.6,'MarkerFaceColor',S.col.navy);
yline(ax2, 0.95, ':','Color',S.col.grey,'LineWidth',1.2);   % 95 percent of the variance
text(ax2, 0.6, 0.95, '95%', 'Color',S.col.grey, ...
     'HorizontalAlignment','left','VerticalAlignment','bottom');
xlim(ax2,[0.5 numel(varExpl)+0.5]); ylim(ax2,[0 1.02]); xticks(ax2,1:numel(varExpl));
xlabel(ax2,'number of components'); ylabel(ax2,'cumulative fraction of variance');
title(ax2,'Two components account for most of the variance'); S.apply(ax2);
fprintf('Variance explained, first three components: %.2f  %.2f  %.2f\n', varExpl(1:3));
fprintf('Components needed to reach 95 percent of the variance: %d (cumulative %.2f)\n', n95, cumExpl(n95));
