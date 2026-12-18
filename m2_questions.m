% M2 questions: supporting numbers for docs/m2_metering_pin.md
%  A. How many pin points are worth having?
%  B. Is the 6 ft/s peak caused by the oil or the gas?
% Part A runs many optimisations, so it takes several minutes.
clear; close all;
P  = gear_params();
F0 = 444e3;                                  % M1 peak at 10 ft/s, for scaling [N]
Vs = [0.91, P.V_takeoff, P.V_limit, P.V_reserve];   % 3, 6, 10, 12 ft/s [m/s]

%% A. Number of points
opts = optimoptions('fmincon', 'Algorithm', 'sqp', 'Display', 'off', ...
    'FiniteDifferenceStepSize', 1e-3, 'ConstraintTolerance', 1e-4);
fprintf('%-8s %8s %8s %8s %8s\n', 'Points', '3 ft/s', '6 ft/s', '10 ft/s', '12 ft/s');
for n = [2 4 6 8 16]
    starts = [ones(1,n); 0.9*ones(1,n); linspace(1.2, 0.68, n)];
    best = Inf;
    for i = 1:3                              % keep the best of three starts
        [x, f, flag] = fmincon(@(x) x(n+1), [starts(i,:), 1.2], [],[],[],[], ...
            [0.3*ones(1,n), 0.5], 2*ones(1,n+1), @(x) limits_n(x, P, F0), opts);
        if flag > 0 && f < best, best = f; xb = x; end
    end
    if isinf(best), fprintf('%-8d no valid result\n', n); continue; end
    P.pin = make_pin(P, xb(1:n));
    pk = zeros(1,4);
    for j = 1:4, R = drop_reference_pin(P, Vs(j)); pk(j) = max(R.Ft); end
    fprintf('%-8d %8.0f %8.0f %8.0f %8.0f\n', n, pk/1e3);
end

%% B. Oil and gas force at the moment of peak ground force
pin = readmatrix('m2_pin.csv');              % pin optimised for 10 ft/s only
P.pin = make_pin(P, pin);
fprintf('\n%-10s %6s %10s %8s %10s %9s %9s\n', 'Pin', 'ft/s', ...
    'peak[kN]', 't[s]', 'stroke[m]', 'gas[kN]', 'oil[kN]');
for V = [P.V_takeoff, P.V_limit]
    R = drop_reference(P, V);      [F, k] = max(R.Ft);
    fprintf('%-10s %6.0f %10.0f %8.3f %10.3f %9.0f %9.0f\n', 'M1', V/0.3048, ...
        F/1e3, R.t(k), R.s(k), gas_force(P, R.s(k), P.n_dyn)/1e3, oil_force(P, R.sd(k))/1e3);
    R = drop_reference_pin(P, V);  [F, k] = max(R.Ft);
    fprintf('%-10s %6.0f %10.0f %8.3f %10.3f %9.0f %9.0f\n', 'optimised', V/0.3048, ...
        F/1e3, R.t(k), R.s(k), gas_force(P, R.s(k), P.n_dyn)/1e3, ...
        oil_force_pin(P, R.s(k), R.sd(k))/1e3);
end

function pin = make_pin(P, a)                % hole area against stroke
if numel(a) < 4, method = 'linear'; else, method = 'pchip'; end
pin = griddedInterpolant(linspace(0, P.S_max, numel(a)), P.A_o*a, method);
end

function [c, ceq] = limits_n(x, P, F0)       % limits.m for any number of points
n = numel(x) - 1;
P.pin = make_pin(P, x(1:n));
R10 = drop_reference_pin(P, P.V_limit,   0.4, 5e-5);
R12 = drop_reference_pin(P, P.V_reserve, 0.4, 5e-5);
c = [ R10.Ft(1:40:end)/F0 - x(n+1)
      (max(R12.s)  - 0.38)/0.38
      (max(R12.zu) - P.dT_max)/P.dT_max ];
ceq = [];
end
