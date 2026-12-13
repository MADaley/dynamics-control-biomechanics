function T = periodExact(p, amp)
%PERIODEXACT  Exact period of the undamped pendulum without a spring.
%
%   T = pend.periodExact(p, amp)
%
%   T = 4 sqrt(L/g) K(sin^2(amp/2)), with K the complete elliptic integral of
%   the first kind (ellipke) and amp the amplitude (rad). For small amp,
%   T approaches the small-angle period 2 pi sqrt(L/g).

T = 4 * sqrt(p.L / p.g) * ellipke(sin(amp/2).^2);
end
