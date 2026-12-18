function [c, ceq] = limits(x, P, sg, F0)    % every entry of c must be <= 0
P.pin = griddedInterpolant(sg, P.A_o*x(1:8), 'pchip');
R10 = drop_reference_pin(P, P.V_limit,   0.4, 5e-5);
R12 = drop_reference_pin(P, P.V_reserve, 0.4, 5e-5);
c = [ R10.Ft(1:40:end)/F0 - x(9)            % force under the ceiling
    (max(R12.s) - 0.38)/0.38                % 12 ft/s stroke limit
    (max(R12.zu) - P.dT_max)/P.dT_max];     % 12 ft/s tyre limit
ceq = [];
end