function app = pendulumPlayground(varargin)
%PENDULUMPLAYGROUND  Interactive pendulum with a spring and a damper at the pivot.
%
%   pendulumPlayground()
%   app = pendulumPlayground('Visible', 'off', 'Autostart', false)
%
%   Based on pendulumQWOP.m by Hansol X. Ryu, shared by Lena Ting. The model
%   is the one of the +pend toolkit:
%     m L^2 thetaddot = -m g L sin(theta) - k (theta - thetaRef) - b thetadot
%
%   Mouse
%     left click in the white area   place the pendulum (angle and length)
%     right click in the white area  set the spring reference angle
%     click on the m, k or b bar     set the mass, stiffness or damping
%   Keys
%     Q or left arrow    kick clockwise (omega changes by -0.5 rad/s)
%     P or right arrow   kick counterclockwise (omega changes by +0.5 rad/s)
%     space              pause or play
%     G                  gravity on or off
%     I, N, H            start upright, hanging or horizontal (at rest)
%     S                  playback speed: 1x, 0.5x, 0.25x
%
%   Playback runs in real time at the chosen speed: each frame integrates
%   the model with ode45 over the wall-clock time since the last frame.
%
%   The returned struct allows use without a display (for the tests):
%     app.press(key)  app.step(dt)  app.state()  app.params()  app.close()

ip = inputParser;
ip.addParameter('Visible', 'on');
ip.addParameter('Autostart', true);
ip.parse(varargin{:});

%% ===== Settings =====
[p, x0, spec] = pend.defaults();  % kick size and ranges from the settings table, as in the web lab
gOn = p.g;                        % gravity when switched on (m/s^2)
kick = spec.value(spec.name == "kick");                    % change in omega per kick (rad/s)
Lrange = [spec.min(spec.name == "L"), spec.max(spec.name == "L")];   % length set by a click (m)
bars = struct('name', {'m', 'k', 'b'}, 'x', {1.50, 1.70, 1.90}, 'lo', 0, 'hi', 0);   % clickable parameter bars
for i = 1:numel(bars)
    bars(i).lo = spec.min(spec.name == bars(i).name);
    bars(i).hi = spec.max(spec.name == bars(i).name);
end
speeds = [1 0.5 0.25];
frame = 0.02;                     % timer period (s)
odeOpts = odeset('RelTol', 1e-8, 'AbsTol', 1e-10);

x = x0(:);                        % state [theta; omega]
speedIdx = 1;
lastTic = [];
S = daleyStyle('teaching');

%% ===== Figure and static drawing =====
fig = figure('Name', 'Pendulum playground', 'NumberTitle', 'off', 'Color', 'w', ...
    'Position', [100 100 640 620], 'Visible', ip.Results.Visible, ...
    'KeyPressFcn', @(~, e) onKey(e.Key));
ax = axes(fig, 'Position', [0.02 0.02 0.96 0.9], 'Color', 'none');
hold(ax, 'on'); axis(ax, 'equal'); axis(ax, 'off');
axis(ax, [-1.25 2.1 -1.55 1.35]);
fill(ax, [-1.2 1.2 1.2 -1.2], [-1.2 -1.2 1.2 1.2], 'w', 'EdgeColor', S.col.lightgrey, ...
    'ButtonDownFcn', @onClick);
plot(ax, [-1.2 1.2], [0 0], 'Color', S.col.lightgrey, 'LineWidth', 3, 'PickableParts', 'none');
text(ax, 0.3, 1.28, ['$m L^2 \ddot\theta = -m g L \sin\theta - k(\theta - \theta_{ref}) - b\dot\theta$'], ...
    'Interpreter', 'latex', 'FontSize', 13, 'HorizontalAlignment', 'center', 'PickableParts', 'none');
text(ax, 0, -1.3, sprintf(['left click: place the pendulum   right click: set the reference\n' ...
    'Q / P: kick   space: pause   G: gravity   I, N, H: upright, hanging, horizontal   S: speed']), ...
    'FontSize', 9, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'PickableParts', 'none');
for i = 1:numel(bars)
    plot(ax, bars(i).x*[1 1], [0 1], 'Color', S.col.navy, 'LineWidth', 1.2, 'ButtonDownFcn', @onClick);
    patch(ax, bars(i).x + 0.06*[-1 1 1 -1], [0 0 1 1], 'w', 'FaceAlpha', 0.01, 'EdgeColor', 'none', ...
        'ButtonDownFcn', @onClick);   % wider invisible target for clicks
    text(ax, bars(i).x, -0.08, bars(i).name, 'FontSize', 13, 'FontAngle', 'italic', ...
        'HorizontalAlignment', 'center', 'PickableParts', 'none');
end
text(ax, 1.70, 1.12, 'click to set', 'FontSize', 9, 'HorizontalAlignment', 'center', 'PickableParts', 'none');

%% ===== Moving parts =====
h.refLine = plot(ax, [0 0], [0 -1], '--', 'Color', S.col.grey, 'LineWidth', 1, 'PickableParts', 'none');
h.spring = plot(ax, nan, nan, '-', 'Color', S.col.magenta, 'PickableParts', 'none');
h.rod = plot(ax, [0 0], [0 -1], '-', 'Color', S.col.navy, 'LineWidth', 2.5, 'PickableParts', 'none');
h.bob = plot(ax, 0, -1, 'o', 'MarkerFaceColor', S.col.orange, 'MarkerEdgeColor', S.col.navy, ...
    'PickableParts', 'none');
plot(ax, 0, 0, 'o', 'MarkerFaceColor', S.col.navy, 'MarkerEdgeColor', S.col.navy, 'MarkerSize', 6, ...
    'PickableParts', 'none');
h.gArrow = quiver(ax, -1.05, 1.05, 0, -0.25, 0, 'Color', S.col.navy, 'LineWidth', 1.5, ...
    'MaxHeadSize', 0.8, 'PickableParts', 'none');
h.gText = text(ax, -0.97, 0.95, 'g', 'FontSize', 13, 'FontAngle', 'italic', 'PickableParts', 'none');
h.status = text(ax, 1.15, 1.12, '', 'FontSize', 10, 'HorizontalAlignment', 'right', 'PickableParts', 'none');
h.values = text(ax, 1.70, -0.25, '', 'FontSize', 9, 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'top', 'PickableParts', 'none');
for i = 1:numel(bars)
    h.knob(i) = plot(ax, bars(i).x, 0, 'o', 'MarkerSize', 9, 'MarkerFaceColor', S.col.magenta, ...
        'MarkerEdgeColor', 'none', 'PickableParts', 'none');
end

%% ===== Timer =====
tmr = timer('Period', frame, 'ExecutionMode', 'fixedSpacing', 'BusyMode', 'drop', ...
    'TimerFcn', @(~, ~) onTick(), 'Name', 'pendulumPlayground');
fig.CloseRequestFcn = @(~, ~) closeApp();
draw();
if ip.Results.Autostart, play(true); end

app = struct('press', @onKey, 'step', @step, 'state', @getState, 'params', @getParams, ...
    'close', @closeApp, 'figure', fig);

%% ===== Nested functions =====
    function onTick()
        if ~isvalid(fig), return; end
        dtWall = toc(lastTic); lastTic = tic;
        step(min(dtWall, 0.1) * speeds(speedIdx));
    end

    function step(dt)
        % Integrate the model over dt seconds and redraw.
        if dt > 0
            [~, X] = ode45(@(t, s) pend.rhs(t, s, p), [0 dt], x, odeOpts);
            x = X(end, :)';
        end
        draw();
    end

    function play(on)
        if on && strcmp(tmr.Running, 'off')
            lastTic = tic; start(tmr);
        elseif ~on && strcmp(tmr.Running, 'on')
            stop(tmr);
        end
        draw();
    end

    function onKey(key)
        switch lower(key)
            case {'q', 'leftarrow'},  x(2) = x(2) - kick;
            case {'p', 'rightarrow'}, x(2) = x(2) + kick;
            case 'space', play(strcmp(tmr.Running, 'off'));
            case 'g', if p.g > 0, p.g = 0; else, p.g = gOn; end
            case 'i', placeAt(pi);
            case 'n', placeAt(0);
            case 'h', placeAt(pi/2);
            case 's', speedIdx = mod(speedIdx, numel(speeds)) + 1;
        end
        draw();
    end

    function placeAt(th)
        % Start at rest at th + 2 pi n, the copy nearest the spring reference
        % (half a turn away rounds up, as in the web lab).
        play(false);
        x = [th + 2*pi*floor((p.thetaRef - th)/(2*pi) + 0.5); 0];
    end

    function onClick(~, e)
        c = e.IntersectionPoint;
        if c(1) < 1.2
            ang = atan2(c(1), -c(2));
            if e.Button == 1
                play(false);
                p.L = min(Lrange(2), max(Lrange(1), hypot(c(1), c(2))));
                x = [ang; 0];
                p.thetaRef = nearestCopy(p.thetaRef, x(1));   % keep the spring unwound
            elseif e.Button == 3
                p.thetaRef = nearestCopy(ang, x(1));
            end
        else
            [~, i] = min(abs([bars.x] - c(1)));
            frac = min(1, max(0, c(2)));
            p.(bars(i).name) = bars(i).lo + frac*(bars(i).hi - bars(i).lo);
        end
        draw();
    end

    function a = nearestCopy(a, th)
        % a + 2 pi n within pi of th, so the spring torque stays small.
        a = a + 2*pi*round((th - a)/(2*pi));
    end

    function draw()
        if ~isvalid(fig), return; end
        th = x(1);
        bx = p.L*sin(th); by = -p.L*cos(th);
        set(h.rod, 'XData', [0 bx], 'YData', [0 by]);
        set(h.bob, 'XData', bx, 'YData', by, 'MarkerSize', 10 + 8*nthroot(p.m, 3));
        set(h.refLine, 'XData', [0 sin(p.thetaRef)], 'YData', [0 -cos(p.thetaRef)]);
        if p.k > 0
            arc = linspace(p.thetaRef, th, max(2, ceil(abs(th - p.thetaRef)/0.02)));
            set(h.spring, 'XData', 0.3*sin(arc), 'YData', -0.3*cos(arc), ...
                'LineWidth', 0.5 + 7*p.k/100, 'Visible', 'on');
        else
            set(h.spring, 'Visible', 'off');
        end
        if p.g > 0
            set(h.gArrow, 'Visible', 'on'); set(h.gText, 'String', 'g');
        else
            set(h.gArrow, 'Visible', 'off'); set(h.gText, 'String', 'g = 0');
        end
        for k = 1:numel(bars)
            set(h.knob(k), 'YData', (p.(bars(k).name) - bars(k).lo)/(bars(k).hi - bars(k).lo));
        end
        set(h.values, 'String', sprintf('m = %.2f kg\nk = %.1f N m/rad\nb = %.2f N m s/rad', p.m, p.k, p.b));
        if strcmp(tmr.Running, 'on'), word = 'playing'; else, word = 'paused'; end
        set(h.status, 'String', sprintf('%s, %gx', word, speeds(speedIdx)));
        if strcmp(ip.Results.Visible, 'on'), drawnow limitrate; end
    end

    function v = getState(), v = x'; end
    function v = getParams(), v = p; end

    function closeApp()
        if isvalid(tmr), stop(tmr); delete(tmr); end
        if isvalid(fig), delete(fig); end
    end
end
