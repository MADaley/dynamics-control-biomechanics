function [p, x0, spec] = defaults()
%DEFAULTS  Default parameters, start state and the settings table of the lab.
%
%   [p, x0, spec] = pend.defaults()
%
%   p     parameters: m (kg), L (m), g (m/s^2), k (N m/rad), b (N m s/rad),
%         thetaRef (rad). The defaults match pendulumQWOP.m by Hansol X. Ryu.
%   x0    start state [theta0; omega0] (rad, rad/s); theta = 0 hangs down.
%   spec  table of the settings shown in the web lab sidebar: name, label,
%         units, min, max, step, scale (shown value = stored value * scale),
%         value (shown units) and description. exportWebReference writes it
%         to the web page, so both use the same ranges.

p = struct('m', 1, 'L', 1, 'g', 9.81, 'k', 0, 'b', 0, 'thetaRef', 0);
x0 = [pi/6; 0];
kick = 0.5;   % change in angular velocity per kick (rad/s), as the Q and P keys of the original

d = 180/pi;
rows = {
 % name          label                     units        min   max   step  scale  value          description
  'm',           'Mass',                   'kg',        0.1,  5,    0.1,  1,     p.m,           'Point mass at the end of the rod.'
  'L',           'Length',                 'm',         0.1,  1,    0.01, 1,     p.L,           'Distance from the pivot to the mass. A click in the animation also sets it.'
  'k',           'Spring stiffness k',     'N m/rad',   0,    100,  0.5,  1,     p.k,           'Torsional spring at the pivot. Its torque is -k (theta - thetaRef).'
  'b',           'Damping b',              'N m s/rad', 0,    10,   0.05, 1,     p.b,           'Rotational damper at the pivot. Its torque is -b omega.'
  'thetaRef',    'Spring reference angle', 'deg',       -360, 360,  1,    d,     p.thetaRef*d,  'Angle at which the spring exerts no torque: 0 hangs down, 180 points up.'
  'theta0',      'Start angle',            'deg',       -360, 360,  1,    d,     x0(1)*d,       'Angle at the start of a run, from the hanging position, counterclockwise positive.'
  'omega0',      'Start angular velocity', 'rad/s',     -10,  10,   0.1,  1,     x0(2),         'Angular velocity at the start of a run.'
  'kick',        'Kick size',              'rad/s',     0.1,  3,    0.1,  1,     kick,          'Change in angular velocity from one kick.'
};
spec = cell2table(rows, 'VariableNames', ...
    {'name','label','units','min','max','step','scale','value','description'});
spec.name = string(spec.name);
spec.label = string(spec.label);
spec.units = string(spec.units);
spec.description = string(spec.description);
end
