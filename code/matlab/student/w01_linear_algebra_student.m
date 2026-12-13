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

%% Step 1: Eigenvectors you can see
% Do: fill in the eigendecomposition and run; then add a matrix of your own to the list and rerun.
% Look for: which directions stay on their own line in each panel, and why does the pendulum matrix have none?
% A 2x2 matrix maps the ring of unit vectors (the unit circle) to an ellipse.
% An eigenvector v keeps its direction, A*v = lambda*v, so its line through
% the origin maps onto itself; the straight lines mark the real eigenvector
% directions. Three matrices: a shear, a symmetric matrix, and the matrix of
% the small-angle pendulum from Module 0, [0 1; -g/L 0] with g = 9.81 m/s^2
% and L = 1 m.
g = 9.81; L = 1;
mats  = {[1 1; 0 1], [2 1; 1 2], [0 1; -g/L 0]};
names = {'shear','symmetric','pendulum'};
ring  = [cos(linspace(0,2*pi,121)); sin(linspace(0,2*pi,121))];   % unit vectors around the circle
figure('Name','Step 1: eigenvectors you can see','Units','inches','Position',[1 1 11 4]);   % matplotlib figsize (11, 4)
for k = 1:numel(mats)
  A = mats{k};
  % >>> FILL IN ([V,D] = eig(A), the eigenvectors (columns of V) and eigenvalues (diagonal of D); lam = the eigenvalues as a column)
  error('FILL IN: [V,D] = eig(A), the eigenvectors (columns of V) and eigenvalues (diagonal of D); lam = the eigenvalues as a column. Replace this line with your code.');
  fprintf('%-9s eigenvalues: %s\n', names{k}, eig_text(lam));
  img = A*ring;                                        % the image of the circle
  r = 1.15*max(abs(img(:)));                           % axis half-width
  ax = subplot(1,3,k); hold(ax,'on');
  plot(ax, ring(1,:), ring(2,:), '-', 'Color',S.col.navy, 'LineWidth',1.4);
  plot(ax, img(1,:),  img(2,:),  '-', 'Color',S.col.magenta, 'LineWidth',2.2);
  for j = find(abs(imag(lam)) < 1e-12)'                % real eigenvectors only
    v = real(V(:,j))/norm(V(:,j));
    plot(ax, [-r r]*v(1), [-r r]*v(2), '-', 'Color',S.col.teal, 'LineWidth',1.0);
  end
  axis(ax,'equal'); xlim(ax,[-r r]); ylim(ax,[-r r]);
  xlabel(ax,'x'); ylabel(ax,'y'); title(ax, names{k});
  if k == 1, legend(ax,{'unit circle','A * circle','eigenvector line'},'Location','southoutside','Box','off'); end
  S.apply(ax);
end

%% Step 2: The eigenvectors of a two-link arm's inertia matrix, as motions
% Do: fill in the eigendecomposition of M and the joint-angle step along each eigenvector; run; then change q2 and rerun.
% Look for: which eigenvector moves mainly the forearm, and which swings the whole arm about the shoulder?
% Two-link planar arm. The joint-space inertia matrix M(q) sets the torques
% needed to accelerate the joints in a given posture, tau = M(q)*qddot. It is
% given below as the function inertia_matrix:
%   M11 = I1 + I2 + m1*lc1^2 + m2*(l1^2 + lc2^2 + 2*l1*lc2*cos(q2))
%   M12 = M21 = I2 + m2*(lc2^2 + l1*lc2*cos(q2))
%   M22 = I2 + m2*lc2^2
% Link masses m1, m2; link lengths l1, l2; joint-to-center-of-mass distances
% lc1, lc2; link inertias about their centers of mass I1, I2.
p = struct('m1',2, 'm2',1, 'l1',0.4, 'l2',0.4, 'lc1',0.2, 'lc2',0.2, 'I1',0.03, 'I2',0.01);
q = [pi/6; pi/3];        % posture: shoulder angle q1 and elbow angle q2 (rad); M depends on q2 only
M = inertia_matrix(q(2), p);
step = 0.3;              % length of the joint-angle step along each eigenvector (rad)
% >>> FILL IN ([V,D] = eig(M); dq = step times V, so that column i of dq is the joint-angle step along eigenvector i)
error('FILL IN: [V,D] = eig(M); dq = step times V, so that column i of dq is the joint-angle step along eigenvector i. Replace this line with your code.');
fprintf('Inertia eigenvalues: %.4f, %.4f\n', D(1,1), D(2,2));
disp('Eigenvectors (columns) are the joint-space directions of least/most inertia:');
fprintf('  %8.4f  %8.4f\n', V.');       % one row of V per line
figure('Name','Step 2: eigenvector motions of the arm','Units','inches','Position',[1 1 9 4]);   % matplotlib figsize (9, 4)
for i = 1:2
  ax = subplot(1,2,i); hold(ax,'on');
  P0 = arm_points(q, p);  Pp = arm_points(q + dq(:,i), p);  Pm = arm_points(q - dq(:,i), p);
  plot(ax, Pp(1,:), Pp(2,:), '-o', 'Color',S.col.magenta, 'LineWidth',1.4, 'MarkerSize',4);
  plot(ax, Pm(1,:), Pm(2,:), '-o', 'Color',S.col.teal,    'LineWidth',1.4, 'MarkerSize',4);
  plot(ax, P0(1,:), P0(2,:), '-o', 'Color',S.col.navy,    'LineWidth',3.0, 'MarkerFaceColor',S.col.navy);
  axis(ax,'equal'); xlim(ax,[-0.2 0.75]); ylim(ax,[-0.1 0.75]);
  xlabel(ax,'x (m)'); ylabel(ax,'y (m)');
  title(ax, sprintf('Eigenvector %d: inertia %.3f kg m^2', i, D(i,i)));
  if i == 1, legend(ax,{'q + step v','q - step v','posture q'},'Location','northwest','Box','off'); end
  S.apply(ax);
end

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

%% Local functions (MATLAB requires them at the end of a script)
function s = eig_text(lam)
% Eigenvalues as text, sorted by real part, then by decreasing imaginary part.
% Parts smaller than 1e-12 print as zero, so rounding error does not show as -0.0000.
re = real(lam); im = imag(lam);
re(abs(re) < 1e-12) = 0;  im(abs(im) < 1e-12) = 0;
[~, ix] = sortrows([re -im]);
parts = cell(1, numel(ix));
for j = 1:numel(ix)
  r = re(ix(j)); m = im(ix(j));
  if m == 0
    parts{j} = sprintf('%.4f', r);
  else
    sgn = '+'; if m < 0, sgn = '-'; end
    parts{j} = sprintf('%.4f %s %.4fi', r, sgn, abs(m));
  end
end
s = strjoin(parts, ', ');
end

function M = inertia_matrix(q2, p)
% Joint-space inertia matrix of the two-link planar arm at elbow angle q2 (formulas in Step 2).
M11 = p.I1 + p.I2 + p.m1*p.lc1^2 + p.m2*(p.l1^2 + p.lc2^2 + 2*p.l1*p.lc2*cos(q2));
M12 = p.I2 + p.m2*(p.lc2^2 + p.l1*p.lc2*cos(q2));
M22 = p.I2 + p.m2*p.lc2^2;
M = [M11 M12; M12 M22];
end

function P = arm_points(q, p)
% Shoulder, elbow and hand positions (columns) of the arm at joint angles q = [q1; q2].
elbow = p.l1*[cos(q(1)); sin(q(1))];
hand  = elbow + p.l2*[cos(q(1)+q(2)); sin(q(1)+q(2))];
P = [[0; 0], elbow, hand];
end
