%% Week 3 Activity: Phase-plane analysis of the pendulum
% Course: Mathematical & Computational Foundations for Dynamical Systems,
%         Control & Biomechanics.
% -------------------------------------------------------------------------
% Two matched versions exist (*_complete.m answer key, *_student.m fill-in);
% identical once you complete the blanks. The equation of motion is in the
% local function pendulum_eom at the bottom. Figures use daleyStyle.m.
% -------------------------------------------------------------------------
clear; close all; clc;
here = fileparts(mfilename('fullpath'));                 % this file's folder (Run / F5)
if ~isfile(fullfile(fileparts(here),'daleyStyle.m'))      % Run Section runs a temporary copy,
  here = fileparts(matlab.desktop.editor.getActiveFilename);  % so ask the Editor for the file
end
addpath(fileparts(here));                                % daleyStyle.m is one folder up
S = daleyStyle();
g=9.81; L=1; b=0;      % start undamped (b = 0)
f = @(t,x) pendulum_eom(t,x,g,L,b);     % derivative function (EOM at bottom)
opts = odeset('RelTol',1e-8,'AbsTol',1e-10);   % same tolerances as the Python version (solve_ivp rtol, atol)

%% Step 1: fixed points and their stability (linearize)
% Do: fill in pendulum_eom (at the bottom) and the two Jacobians with their eigenvalues, then run.
% Look for: are the eigenvalues at each fixed point imaginary, complex or real, and what does that predict?
% Fixed points: (theta,omega) = (0,0) hanging, and (pi,0) inverted.
% Jacobian J = [0 1; -(g/L)*cos(theta), -b]
% >>> FILL IN (J_down = J at theta = 0 and J_up = J at theta = pi (use g, L, b); e_down and e_up = their eigenvalues (eig))
error('FILL IN: J_down = J at theta = 0 and J_up = J at theta = pi (use g, L, b); e_down and e_up = their eigenvalues (eig). Replace this line with your code.');
fprintf('Hanging (0,0):   eig = %s   (imaginary -> center)\n', eig_str(e_down));
fprintf('Inverted (pi,0): eig = %s   (real +/- -> saddle)\n', eig_str(e_up));

%% Step 2: vector field, flow lines, and trajectories (undamped)
% Do: run; nothing to fill in.
% Look for: which trajectories stay inside the magenta separatrix (swinging) and which cross the top (rotating)?
[TH,OM]=meshgrid(linspace(-2*pi,2*pi,29),linspace(-6,6,29));
dTH=OM; dOM=-(g/L)*sin(TH)-b*OM;              % same equations as pendulum_eom
% Separatrix: the energy level of the inverted rest state, omega = +/-2*sqrt(g/L)*cos(theta/2).
% It joins the saddles at -pi and pi and divides swinging (closed loops) from rotating motion.
thS = linspace(-2*pi,2*pi,801);
omS = 2*sqrt(g/L)*abs(cos(thS/2));            % abs() continues the curve past +/-pi to the next saddles
figure('Name','Undamped pendulum phase portrait');
ax=axes; hold(ax,'on');
hq=quiver(ax,TH,OM,dTH,dOM); set(hq,'Color',S.col.lightgrey);
hs=streamslice(ax,TH,OM,dTH,dOM); set(hs,'Color',S.col.grey);
hsep=plot(ax,thS,omS,'-','Color',S.col.magenta,'LineWidth',2.6);   % separatrix first, so trajectories draw on top
plot(ax,thS,-omS,'-','Color',S.col.magenta,'LineWidth',2.6);
for th0=-pi:pi/2:pi
  [~,X]=ode45(f,linspace(0,10,1500),[th0; 0.1],opts);
  htr=plot(ax,X(:,1),X(:,2),'-','Color',S.col.navy,'LineWidth',1.3);
end
xlabel(ax,'\theta (rad)'); ylabel(ax,'\omega (rad/s)'); xlim(ax,[-2*pi 2*pi]); ylim(ax,[-6 6]);
title(ax,'Undamped pendulum: centers at 0, saddles at \pm\pi (separatrix)');
lg=legend(ax,[htr hsep],{'trajectories','separatrix'},'Location','northeast');
S.apply(ax);
set(lg,'Box','on','Color','w','EdgeColor','w');   % white legend background over the flow lines

%% Step 3: a trajectory released near the top (theta0 = 3.0 rad), as states over time
% Do: run; then set theta0 to 1.0 and to 3.1 and rerun this step.
% Look for: how does the period change as theta0 approaches pi, and does the swing still look sinusoidal?
theta0 = 3.0;                                  % release angle (rad); the top is pi = 3.1416
[tt,X]=ode45(f,linspace(0,12,1500),[theta0; 0],opts);
figure('Name','Pendulum states over time');
a1=subplot(2,1,1); plot(a1,tt,X(:,1),'-','Color',S.col.navy,'LineWidth',1.5);
ylabel(a1,'\theta (rad)'); title(a1,sprintf('Undamped pendulum released near the top (\\theta_0 = %.1f rad)',theta0)); S.apply(a1);
a2=subplot(2,1,2); plot(a2,tt,X(:,2),'-','Color',S.col.magenta,'LineWidth',1.5);
xlabel(a2,'time (s)'); ylabel(a2,'\omega (rad/s)'); S.apply(a2);

%% Step 4: add damping and re-classify
% Do: run; then try a larger damping bD (for example 7) and rerun this step.
% Look for: how did the eigenvalues at each fixed point change from Step 1, and what type is each point now?
bD=0.5;                                 % separate names, so Steps 1-3 stay undamped on a re-run
fD=@(t,x) pendulum_eom(t,x,g,L,bD);
J_downD = [0 1; -(g/L)*cos(0),  -bD];   % the same Jacobian as Step 1, now with damping bD
J_upD   = [0 1; -(g/L)*cos(pi), -bD];
e_downD = eig(J_downD);
e_upD   = eig(J_upD);
fprintf('Damped, bD = %.2f\n', bD);
fprintf('Hanging (0,0):   eig = %s   -> %s\n', eig_str(e_downD), classify_fixed_point(e_downD));
fprintf('Inverted (pi,0): eig = %s   -> %s\n', eig_str(e_upD),   classify_fixed_point(e_upD));
dOMd=-(g/L)*sin(TH)-bD*OM;
figure('Name','Damped pendulum phase portrait');
ax=axes; hold(ax,'on');
hq=quiver(ax,TH,OM,dTH,dOMd); set(hq,'Color',S.col.lightgrey);
hs=streamslice(ax,TH,OM,dTH,dOMd); set(hs,'Color',S.col.grey);
for th0=-pi:pi/2:pi
  [~,X]=ode45(fD,linspace(0,14,1500),[th0; 0.1],opts); plot(ax,X(:,1),X(:,2),'-','Color',S.col.navy,'LineWidth',1.3);
end
xlabel(ax,'\theta (rad)'); ylabel(ax,'\omega (rad/s)'); xlim(ax,[-2*pi 2*pi]); ylim(ax,[-6 6]);
title(ax,['With damping: the hanging state becomes a ' classify_fixed_point(e_downD)]);
S.apply(ax);

% ===================== EQUATION OF MOTION =====================
function dx = pendulum_eom(~, x, g, L, b)
% Gravity pendulum with linear damping:  theta'' = -(g/L) sin(theta) - b*theta'
%   state x = [theta; omega]
% >>> FILL IN (return the column [thetadot; omegadot], with omegadot from the equation above)
error('FILL IN: return the column [thetadot; omegadot], with omegadot from the equation above. Replace this line with your code.');
end

% ---- helpers for printing fixed-point stability ----
function s = eig_str(e)
% Eigenvalues as text, sorted by real part (positive imaginary part first), 2 decimals.
  e = e(:);
  [~,ix] = sortrows([real(e) -imag(e)]); e = e(ix);
  re = round(real(e),2) + 0;  im = round(imag(e),2) + 0;   % + 0 prints -0.00 as 0.00
  parts = cell(1,numel(e));
  for i = 1:numel(e)
    if im(i) == 0
      parts{i} = sprintf('%.2f',re(i));
    else
      parts{i} = sprintf('%.2f%+.2fi',re(i),im(i));
    end
  end
  s = ['[' strjoin(parts,', ') ']'];
end

function label = classify_fixed_point(e)
% Type of a 2-D fixed point from the two eigenvalues of its Jacobian.
  tol = 1e-9; re = real(e); im = imag(e);
  if any(re > tol) && any(re < -tol)
    label = 'saddle';
  elseif all(abs(im) > tol)                     % complex pair: rotation
    if all(abs(re) <= tol)
      label = 'center';
    elseif all(re < 0)
      label = 'stable spiral';
    else
      label = 'unstable spiral';
    end
  elseif all(re < -tol)
    label = 'stable node';
  elseif all(re > tol)
    label = 'unstable node';
  else
    label = 'non-hyperbolic (a zero eigenvalue)';
  end
end
