% M2 check: does the optimiser give the same answer from different starts?
clear; close all;
P  = gear_params();
sg = linspace(0, P.S_max, 8);
F0 = 444e3;
lb = [0.3*ones(1,8), 0.5];
ub = [2.0*ones(1,8), 2.0];
opts = optimoptions('fmincon', 'Algorithm', 'sqp', ...
    'Display', 'off', 'FiniteDifferenceStepSize', 1e-3);

starts = [ ones(1,8)                  % flat, M1 hole
    0.9*ones(1,8)              % flat, smaller
    linspace(1.2, 0.68, 8)     % your taper
    linspace(1.4, 0.60, 8)     % steeper taper
    linspace(0.8, 1.10, 8) ];  % tapered the wrong way

for i = 1:size(starts, 1)
    x0 = [starts(i,:), 1.2];                  % this start + a starting ceiling
    [x, fval, flag] = fmincon(@(x) x(9), x0, [],[],[],[], lb, ub, ...
        @(x) limits(x, P, sg, F0), opts);
    fprintf('Start %d: peak %.1f kN, flag %d, holes:', i, fval*F0/1e3, flag);
    fprintf(' %.2f', x(1:8));  fprintf('\n');
end