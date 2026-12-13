function dx = rhs(~, x, p)
%RHS  Equation of motion of the pendulum with a spring and a damper at the pivot.
%
%   dx = pend.rhs(t, x, p)
%
%   J thetaddot = -m g L sin(theta) - k (theta - thetaRef) - b omega,  J = m L^2
%
%   x = [theta; omega] or the augmented state [theta; omega; W], where W is the
%   energy removed by the damper (dW/dt = b omega^2). The form (t, x) suits ode45.

J = p.m * p.L^2;
alpha = (-p.m*p.g*p.L*sin(x(1)) - p.k*(x(1) - p.thetaRef) - p.b*x(2)) / J;
if numel(x) == 3
    dx = [x(2); alpha; p.b*x(2)^2];
else
    dx = [x(2); alpha];
end
end
