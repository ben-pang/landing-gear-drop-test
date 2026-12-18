% M2 step 3: optimise the metering pin
clear; close all;
P  = gear_params();
sg = linspace(0, P.S_max, 8);
F0 = 444e3;                                 % M1 peak, for scaling [N]

x0 = [linspace(1.2, 0.68, 8), 1];           % your taper + starting ceiling
lb = [0.3*ones(1,8), 0.5];                  % smallest allowed
ub = [2.0*ones(1,8), 2.0];                  % largest allowed
opts = optimoptions('fmincon', 'Algorithm', 'sqp', ...
    'Display', 'iter', 'FiniteDifferenceStepSize', 1e-3);

x = fmincon(@(x) x(9), x0, [],[],[],[], lb, ub, ...
    @(x) limits(x, P, sg, F0), opts);

disp('Hole size at each point:'); disp(round(x(1:8), 2))
writematrix(x(1:8), 'm2_pin.csv')
P.pin = griddedInterpolant(sg, P.A_o*x(1:8), 'pchip');
for V = [P.V_takeoff, P.V_limit, P.V_reserve]
    R = drop_reference_pin(P, V);           % recheck with the fine time step
    fprintf('%.2f m/s: peak %.0f kN, stroke %.3f m, tyre %.3f m\n', ...
        V, max(R.Ft)/1e3, max(R.s), max(R.zu));
end

function [c, ceq] = limits(x, P, sg, F0)    % every entry of c must be <= 0
P.pin = griddedInterpolant(sg, P.A_o*x(1:8), 'pchip');
R10 = drop_reference_pin(P, P.V_limit,   0.4, 5e-5);
R12 = drop_reference_pin(P, P.V_reserve, 0.4, 5e-5);
c = [ R10.Ft(1:40:end)/F0 - x(9)            % force under the ceiling
    (max(R12.s) - 0.38)/0.38                % 12 ft/s stroke limit
    (max(R12.zu) - P.dT_max)/P.dT_max];     % 12 ft/s tyre limit
ceq = [];
end