function E = energy(p, theta, omega)
%ENERGY  Kinetic, gravitational and spring energy (J) of the pendulum.
%
%   E = pend.energy(p, theta, omega)
%
%   Vectorized over theta and omega. The gravitational energy is zero in the
%   hanging position and the spring energy is zero at thetaRef.
%   Fields: kinetic, gravity, spring, total.

E.kinetic = 0.5 * p.m * p.L^2 * omega.^2;
E.gravity = p.m * p.g * p.L * (1 - cos(theta));
E.spring  = 0.5 * p.k * (theta - p.thetaRef).^2;
E.total   = E.kinetic + E.gravity + E.spring;
end
