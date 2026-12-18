% M2 trade-off: how much does protecting the 6 ft/s landing cost at 10 ft/s?
% Optimises the pin at 10 ft/s with an extra limit: the 6 ft/s peak may be
% at most "allow" times the M1 value. Reuses limits.m for the other limits.
clear; close all;
P  = gear_params();
sg = linspace(0, P.S_max, 8);
F0 = 444e3;                                  % M1 peak at 10 ft/s, for scaling [N]
Vs = [0.91, P.V_takeoff, P.V_limit, P.V_reserve];   % 3, 6, 10, 12 ft/s [m/s]

M1 = zeros(1,4);                             % M1 peaks to compare with [N]
for j = 1:4
    R = drop_reference(P, Vs(j));  M1(j) = max(R.Ft);
end

allow = [1.00 1.05 1.10 Inf];                % allowed 6 ft/s peak / M1 peak
lb = [0.3*ones(1,8), 0.5];
ub = [2.0*ones(1,8), 2.0];
x0 = [ones(1,8), 1.2];                       % flat pin + starting ceiling
opts = optimoptions('fmincon', 'Algorithm', 'sqp', ...
    'Display', 'off', 'FiniteDifferenceStepSize', 1e-3, ...
    'ConstraintTolerance', 1e-4);            % limits met to within 0.01%

fprintf('%-12s %8s %8s %8s %8s %6s\n', '6 ft/s limit', ...
    '3 ft/s', '6 ft/s', '10 ft/s', '12 ft/s', 'flag');
fprintf('%-12s %8.0f %8.0f %8.0f %8.0f\n', 'M1', M1/1e3);
pins = zeros(numel(allow), 8);  peak = zeros(numel(allow), 4);
for i = 1:numel(allow)
    [x, ~, flag] = fmincon(@(x) x(9), x0, [],[],[],[], lb, ub, ...
        @(x) limits_6(x, P, sg, F0, allow(i)*M1(2)), opts);
    pins(i,:) = x(1:8);
    P.pin = griddedInterpolant(sg, P.A_o*x(1:8), 'pchip');
    for j = 1:4                              % recheck with the fine time step
        R = drop_reference_pin(P, Vs(j));  peak(i,j) = max(R.Ft);
    end
    if isinf(allow(i)), name = 'none'; else, name = sprintf('+%.0f%%', 100*(allow(i)-1)); end
    fprintf('%-12s %8.0f %8.0f %8.0f %8.0f %6d\n', name, peak(i,:)/1e3, flag);
end
writematrix([allow' pins], 'm2_tradeoff_pins.csv')   % column 1: allowed ratio

figure; plot(peak(:,2)/1e3, peak(:,3)/1e3, 'o-', 'LineWidth', 1.5); hold on; grid on;
plot(M1(2)/1e3, M1(3)/1e3, 'ks', 'MarkerFaceColor', 'k');
xlabel('Peak ground force at 6 ft/s [kN]'); ylabel('Peak ground force at 10 ft/s [kN]');
legend('Optimised pins', 'M1 fixed hole'); title('Pin trade-off');
theme(gcf, 'light')
exportgraphics(gcf, 'figures/m2_tradeoff.png', 'Resolution', 200)

function [c, ceq] = limits_6(x, P, sg, F0, F6max)
[c, ceq] = limits(x, P, sg, F0);             % ceiling, stroke and tyre limits
if isfinite(F6max)
    P.pin = griddedInterpolant(sg, P.A_o*x(1:8), 'pchip');
    R6 = drop_reference_pin(P, P.V_takeoff, 0.4, 5e-5);
    c = [c; (max(R6.Ft) - F6max)/F6max];     % 6 ft/s limit
end
end
