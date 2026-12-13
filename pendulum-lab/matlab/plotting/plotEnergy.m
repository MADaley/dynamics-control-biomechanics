function plotEnergy(fig, p, out)
%PLOTENERGY  Energy terms of a simulated run in two stacked panels.
%
%   plotEnergy(fig, p, out)
%
%   Top: kinetic, gravitational, spring and total energy. Bottom: energy
%   removed by the damper and energy added by kicks. out comes from
%   pend.simulate with the parameters p.

S = daleyStyle('teaching');
E = pend.energy(p, out.theta, out.omega);
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact');
ax1 = nexttile(tl); hold(ax1, 'on');
names = {'total', 'kinetic', 'gravitational', 'spring'};
vals = {E.total, E.kinetic, E.gravity, E.spring};
for i = 1:4
    a = S.series(i); plot(ax1, out.t, vals{i}, a{:}, 'DisplayName', names{i});
end
ylabel(ax1, 'energy (J)');
legend(ax1, 'Location', 'eastoutside', 'Box', 'off');
S.apply(ax1);
ax2 = nexttile(tl); hold(ax2, 'on');
a = S.series(2); plot(ax2, out.t, out.dissipated, a{:}, 'DisplayName', 'removed by damper');
a = S.series(3); plot(ax2, out.t, out.kickWork, a{:}, 'DisplayName', 'added by kicks');
xlabel(ax2, 'time (s)'); ylabel(ax2, 'energy (J)');
legend(ax2, 'Location', 'eastoutside', 'Box', 'off');
S.apply(ax2);
linkaxes([ax1 ax2], 'x');
end
