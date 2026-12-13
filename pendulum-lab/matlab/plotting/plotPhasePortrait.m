function plotPhasePortrait(ax, p, runs, thWindowDeg)
%PLOTPHASEPORTRAIT  Phase portrait of the pendulum with trajectories.
%
%   plotPhasePortrait(ax, p, runs, thWindowDeg)
%
%   Draws, in the axes ax: the direction field (grey arrows of equal length),
%   the energy level of each saddle (dotted grey; the separatrix when b = 0),
%   the equilibria (filled when stable or neutral, open when unstable) and
%   each trajectory in runs (a struct array from pend.simulate), with the
%   angle in degrees. thWindowDeg = [a b] sets the angle axis (deg).

S = daleyStyle('teaching');
hold(ax, 'on');
J = p.m * p.L^2;

% Angular velocity range from the trajectories and the stiffness scale.
wScale = 2*sqrt((p.m*p.g*p.L + p.k) / J);
wMax = max([1.2*wScale, 1, arrayfun(@(r) 1.1*max(abs(r.omega)), runs)]);

% Direction field: arrows of equal screen length. quiver draws its heads in
% data units, which this axis (degrees against rad/s) would distort, so the
% arrows are built here in pixels and converted back to data units.
xSpan = diff(thWindowDeg); ySpan = 2*wMax;
pos = getpixelposition(ax); pw = pos(3); ph = pos(4);
[TH, W] = meshgrid(linspace(thWindowDeg(1), thWindowDeg(2), 21), linspace(-wMax, wMax, 15));
xy = NaN(7, numel(TH)); yy = xy;              % per arrow: shaft, NaN, head, NaN
for i = 1:numel(TH)
    d = pend.rhs(0, [TH(i)*pi/180; W(i)], p);
    sx = d(1)*180/pi/xSpan*pw; sy = d(2)/ySpan*ph;  % velocity in pixels per second
    n = hypot(sx, sy);
    if n == 0, continue; end
    u = [sx sy]/n * 0.012*hypot(pw, ph);            % arrow vector (pixels)
    tip = u/2; tail = -u/2;
    h1 = tip - 0.35*u*[cosd(25) sind(25); -sind(25) cosd(25)];
    h2 = tip - 0.35*u*[cosd(25) -sind(25); sind(25) cosd(25)];
    px = [tail(1) tip(1) NaN h1(1) tip(1) h2(1) NaN];
    py = [tail(2) tip(2) NaN h1(2) tip(2) h2(2) NaN];
    xy(:, i) = TH(i) + px'/pw*xSpan;
    yy(:, i) = W(i) + py'/ph*ySpan;
end
plot(ax, xy(:), yy(:), 'Color', S.col.grey, 'LineWidth', 0.5);

% Equilibria and saddle energy levels
th = pend.equilibria(p, thWindowDeg*pi/180);
thGrid = linspace(thWindowDeg(1), thWindowDeg(2), 800)' * pi/180;
V0 = pend.energy(p, thGrid, 0*thGrid).total;
levels = [];
for v = th'
    L = pend.linearize(p, v);
    if L.kappa < 0
        E = pend.energy(p, v, 0).total;
        if isempty(levels) || all(abs(levels - E) > 1e-9*max(1, abs(E)))
            levels(end+1) = E; %#ok<AGROW>
            w = sqrt(max(2*(E - V0)/J, 0)); w(V0 > E) = NaN;
            plot(ax, thGrid*180/pi, w, ':', 'Color', S.col.grey, 'LineWidth', 1);
            plot(ax, thGrid*180/pi, -w, ':', 'Color', S.col.grey, 'LineWidth', 1);
        end
    end
    face = S.col.magenta; if L.kappa <= 0, face = 'w'; end
    plot(ax, v*180/pi, 0, 'o', 'MarkerSize', 8, 'MarkerEdgeColor', S.col.magenta, ...
        'MarkerFaceColor', face, 'LineWidth', 1.5);
end

% Trajectories
for i = 1:numel(runs)
    a = S.series(mod(i-1, 4) + 1);
    plot(ax, runs(i).theta*180/pi, runs(i).omega, a{:});
end
xlim(ax, thWindowDeg); ylim(ax, [-wMax wMax]);
xlabel(ax, 'angle \theta (deg)'); ylabel(ax, 'angular velocity \omega (rad/s)');
S.apply(ax);
end
