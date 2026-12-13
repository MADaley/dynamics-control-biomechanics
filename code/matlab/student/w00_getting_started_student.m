%% Week 0 Activity: Getting started (vectors, matrices and the state of a pendulum)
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

%% Step 1: Vectors and a 2x2 matrix in code
% Do: define A and run; then try a matrix of your own (a rotation, a shear, a reflection).
% Look for: which edge of the square keeps its direction, and how much is it stretched?
% A column vector is a list of numbers, here a point in the plane. A 2x2
% matrix maps every such vector to another one, and the columns of the matrix
% are where the two basis vectors e1 and e2 land. Predict what this matrix
% does to the unit square, then check.
e1 = [1; 0];  e2 = [0; 1];             % the two basis vectors
% >>> FILL IN (define a 2x2 matrix A (try [2 1; 0 1], or invent your own))
error('FILL IN: define a 2x2 matrix A (try [2 1; 0 1], or invent your own). Replace this line with your code.');
fprintf('A*e1 = (%g, %g) and A*e2 = (%g, %g): the columns of A\n', A*e1, A*e2);
unitsq = [0 1 1 0 0; 0 0 1 1 0];      % unit-square corners as a closed loop, one point per column
mapped = A*unitsq;                     % one matrix product maps every corner at once
figure('Name','Step 1: a matrix is a transformation');
ax = axes; hold(ax,'on');
plot(ax, unitsq(1,:),unitsq(2,:),'-o','Color',S.col.navy,   'LineWidth',1.6);
plot(ax, mapped(1,:),mapped(2,:),'--s','Color',S.col.magenta,'LineWidth',1.6);
axis(ax,'equal'); xlabel(ax,'x'); ylabel(ax,'y');
title(ax,'A 2x2 matrix maps the unit square to a parallelogram');
legend(ax,{'unit square','A * square'},'Location','best','Box','off');
S.apply(ax);

%% Step 2: A rotation matrix places the pendulum
% Do: write the rotation matrix and the bob position; run; then change L and rerun.
% Look for: where is the bob at 30 degrees, and on what curve do all the bob positions lie?
% The pendulum hangs from a pivot at the origin. Hanging straight down, the
% bob is at [0; -L]. The angle theta is measured from the hanging position,
% counterclockwise positive, and rotating [0; -L] by theta gives the bob:
%   p = R(theta)*[0; -L],   R(theta) = [cos(theta) -sin(theta); sin(theta) cos(theta)].
L = 1;                                 % rod length (m)
angDeg = [-60 -30 0 30 60];            % angles to draw (deg)
bob = zeros(2, numel(angDeg));         % one bob position per column
for i = 1:numel(angDeg)
  th = angDeg(i)*pi/180;               % degrees to radians
  % >>> FILL IN (R = the rotation matrix for the angle th (formula above); bob(:,i) = R times the hanging position [0; -L])
  error('FILL IN: R = the rotation matrix for the angle th (formula above); bob(:,i) = R times the hanging position [0; -L]. Replace this line with your code.');
end
fprintf('Bob at theta = 30 deg: x = %.3f m, y = %.3f m\n', bob(:, angDeg == 30));
figure('Name','Step 2: a rotation places the pendulum');
ax = axes; hold(ax,'on');
for i = 1:numel(angDeg)
  plot(ax, [0 bob(1,i)], [0 bob(2,i)], '-', 'Color',S.col.navy, 'LineWidth',1.6);   % the rod
  text(ax, 1.15*bob(1,i), 1.15*bob(2,i), sprintf('%d deg', angDeg(i)), 'Color',S.col.grey, ...
       'HorizontalAlignment','center');
end
plot(ax, bob(1,:), bob(2,:), 'o', 'Color',S.col.navy, 'MarkerFaceColor',S.col.orange, 'MarkerSize',10);
plot(ax, 0, 0, 'o', 'Color',S.col.navy, 'MarkerFaceColor',S.col.navy, 'MarkerSize',5);   % the pivot
axis(ax,'equal'); xlim(ax,[-1.3 1.3]*L); ylim(ax,[-1.3 0.2]*L);
xlabel(ax,'x (m)'); ylabel(ax,'y (m)');
title(ax,'The bob is at R(\theta) [0; -L]');
S.apply(ax);

%% Step 3: The arrow at every state of the small-angle pendulum
% Do: write the matrix A of the small-angle pendulum and the arrows at all the grid states; run.
% Look for: in which direction do the arrows circulate, and does the closed-form swing follow them?
% The state of the pendulum is x = [theta; omega]: the angle (rad) and the
% angular velocity (rad/s). For small angles sin(theta) is close to theta, and
%   theta' = omega,   omega' = -(g/L)*theta,   that is   x' = A*x,   A = [0 1; -g/L 0].
% Each state has one arrow x' = A*x: the direction and the speed of the motion there.
g = 9.81;                              % gravitational acceleration (m/s^2)
[TH,OM] = meshgrid(linspace(-0.6,0.6,13), linspace(-2,2,13));   % a grid of states
X = [TH(:)'; OM(:)'];                  % one state per column
% >>> FILL IN (A = the matrix of the small-angle pendulum (formula above); dX = A times all the states in X at once (one product))
error('FILL IN: A = the matrix of the small-angle pendulum (formula above); dX = A times all the states in X at once (one product). Replace this line with your code.');
x0 = [0.2; 0];                         % one state: tilted 0.2 rad, at rest
fprintf('Arrow at theta = %.1f rad, omega = %.1f rad/s: (%.3f, %.3f)\n', x0, A*x0);
w = sqrt(g/L);                         % small-angle frequency (rad/s)
fprintf('Small-angle frequency sqrt(g/L) = %.3f rad/s, period 2*pi/sqrt(g/L) = %.3f s\n', w, 2*pi/w);
% The swing released from rest at theta0 has a closed form (no integrator needed):
%   theta(t) = theta0*cos(w*t),   omega(t) = -theta0*w*sin(w*t).
theta0 = 0.4;  t = linspace(0, 4, 401);
thT = theta0*cos(w*t);  omT = -theta0*w*sin(w*t);
figure('Name','Step 3: the arrow at every state','Units','inches','Position',[1 1 9 4]);   % matplotlib figsize (9, 4)
ax = subplot(2,2,[1 3]); hold(ax,'on');
quiver(ax, TH, OM, reshape(dX(1,:),size(TH)), reshape(dX(2,:),size(TH)), 'Color',S.col.grey);
plot(ax, thT, omT, '-', 'Color',S.col.navy, 'LineWidth',1.8);
plot(ax, theta0, 0, 'o', 'Color',S.col.navy, 'MarkerFaceColor',S.col.orange, 'MarkerSize',8);   % release state
xlim(ax,[-0.7 0.7]); ylim(ax,[-2.3 2.3]);
xlabel(ax,'\theta (rad)'); ylabel(ax,'\omega (rad/s)'); title(ax,'Arrows A x and the swing from rest');
S.apply(ax);
a1 = subplot(2,2,2); plot(a1, t, thT, '-', 'Color',S.col.navy, 'LineWidth',1.5);
ylabel(a1,'\theta (rad)'); title(a1,'States over time'); S.apply(a1);
a2 = subplot(2,2,4); plot(a2, t, omT, '-', 'Color',S.col.magenta, 'LineWidth',1.5);
xlabel(a2,'time (s)'); ylabel(a2,'\omega (rad/s)'); S.apply(a2);
