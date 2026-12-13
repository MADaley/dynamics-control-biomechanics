function animatePendulum(p, out, speed)
%ANIMATEPENDULUM  Play a simulated run in a figure at a chosen speed.
%
%   animatePendulum(p, out)
%   animatePendulum(p, out, speed)
%
%   out comes from pend.simulate. speed is the playback speed relative to
%   real time (default 1). Skipped without a display.

if nargin < 3, speed = 1; end
if ~usejava('desktop') || ~feature('ShowFigureWindows'), return; end
S = daleyStyle('teaching');
f = figure('Name', 'Pendulum animation', 'Color', 'w');
ax = axes(f); hold(ax, 'on'); axis(ax, 'equal', 'off');
axis(ax, 1.2*max(p.L, 0.5)*[-1 1 -1 1]);
plot(ax, 1.2*[-1 1], [0 0], 'Color', S.col.lightgrey, 'LineWidth', 3);
rod = plot(ax, [0 0], [0 -p.L], 'Color', S.col.navy, 'LineWidth', 2.5);
bob = plot(ax, 0, -p.L, 'o', 'MarkerSize', 14, 'MarkerFaceColor', S.col.orange, 'MarkerEdgeColor', S.col.navy);
txt = title(ax, '');
t0 = tic;
while isvalid(f)
    t = toc(t0) * speed;
    if t > out.t(end), break; end
    th = interp1(out.t, out.theta, t);
    set(rod, 'XData', [0 p.L*sin(th)], 'YData', [0 -p.L*cos(th)]);
    set(bob, 'XData', p.L*sin(th), 'YData', -p.L*cos(th));
    set(txt, 'String', sprintf('t = %.2f s', t));
    drawnow limitrate;
end
end
