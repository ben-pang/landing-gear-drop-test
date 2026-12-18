%RUN_M1_CHECKS Milestone 1 checks for the landing gear drop test model.
%Runs the MATLAB reference at three sink rates, prints the results table,
%runs the checks, plots force-time and force-stroke, and (if the Simulink
%model drop_test_m1.slx exists) compares it with the reference.
clear; clc; close all;

P = gear_params();
Vs = [P.V_takeoff, P.V_limit, P.V_reserve];
names = {'6 ft/s', '10 ft/s (limit)', '12 ft/s (reserve)'};

%% Check 1: static position (parked, isothermal, no lift)
s_static = fzero(@(s) gas_force(P, s, P.n_st) - P.M_s*P.g, [0, 0.99*P.S_max]);
fprintf('Check 1  static stroke (parked): %.3f m of %.2f m\n', s_static, P.S_max);

%% Check 2: drop height equivalent to the limit sink rate
h = P.V_limit^2 / (2*P.g);
fprintf('Check 2  free-drop height for %.2f m/s: %.3f m\n\n', P.V_limit, h);

%% Run the reference at three sink rates
fprintf('%-18s %8s %7s %8s %8s %6s %8s %8s\n', 'Case', 'Fpk[kN]', 'lambda', ...
    'smax[m]', 'tyre[m]', 'eta', 'tpk[s]', 'E_bal');
res = cell(1,3);
for i = 1:3
    R = drop_reference(P, Vs(i));
    res{i} = R;
    S = summarise(P, R);
    fprintf('%-18s %8.0f %7.2f %8.3f %8.3f %6.2f %8.3f %8.3f\n', names{i}, ...
        S.Fpk/1e3, S.lambda, S.smax, S.tyremax, S.eta, S.tpk, S.Ebal);
    % Check 3-5
    if abs(S.Ebal - 1) > 0.01
        warning('Energy balance off by more than 1%% at %s', names{i});
    end
    if i <= 2 && (S.smax >= P.S_max || S.tyremax >= P.dT_max)
        warning('Bottoming at %s: not allowed at limit conditions', names{i});
    end
end

%% Plots
figure('Name','Ground reaction vs time');
hold on; grid on;
for i = 1:3, plot(res{i}.t, res{i}.Ft/1e3, 'LineWidth', 1.5); end
xlabel('Time from first contact [s]'); ylabel('Vertical ground reaction [kN]');
legend(names, 'Location', 'northeast');
title('Drop test: ground reaction');

figure('Name','Strut force vs stroke');
hold on; grid on;
for i = 1:3, plot(res{i}.s, res{i}.Fs/1e3, 'LineWidth', 1.5); end
xlabel('Stroke [m]'); ylabel('Strut force [kN]');
legend(names, 'Location', 'northwest');
title('Force-stroke loop');

%% Compare with Simulink (if the model exists)
if exist('drop_test_m1.slx', 'file') == 4
    V = P.V_limit; %#ok<NASGU>  used by the Simulink model
    simOut = sim('drop_test_m1', 'StopTime', '0.8');
    Ft_sl = simOut.get('Ft_sl');
    s_sl  = simOut.get('s_sl');
    Rref = res{2};
    e_F = (max(Ft_sl.Data) - max(Rref.Ft)) / max(Rref.Ft);
    e_s = (max(s_sl.Data)  - max(Rref.s))  / max(Rref.s);
    fprintf('\nSimulink vs reference at 10 ft/s: peak force %+.2f%%, max stroke %+.2f%%\n', ...
        100*e_F, 100*e_s);
    if abs(e_F) < 0.01 && abs(e_s) < 0.01
        fprintf('Check 6  PASSED: Simulink matches the reference within 1%%\n');
    else
        fprintf('Check 6  NOT YET: difference above 1%%, see the pitfalls list\n');
    end
    figure('Name','Simulink vs reference'); hold on; grid on;
    plot(Rref.t, Rref.Ft/1e3, 'LineWidth', 1.5);
    plot(Ft_sl.Time, Ft_sl.Data/1e3, '--', 'LineWidth', 1.5);
    xlabel('Time [s]'); ylabel('Ground reaction [kN]');
    legend('MATLAB reference', 'Simulink'); title('Check 6: model comparison');
else
    fprintf('\nSimulink model drop_test_m1.slx not found yet: build it, then rerun.\n');
end

%% Local function
function S = summarise(P, R)
[S.Fpk, ipk] = max(R.Ft);
S.tpk = R.t(ipk);
S.lambda = S.Fpk / P.W_gear;
[S.smax, k] = max(R.s);
S.tyremax = max(R.zu);
E = trapz(R.s(1:k), R.Fs(1:k));
S.eta = E / (max(R.Fs(1:k)) * S.smax);
% energy balance at the end of the run
E0   = 0.5*(P.M_s + P.m_u)*R.V^2;
Egas = integral(@(x) gas_force(P, x, P.n_dyn), 0, max(R.s(end), 0));
Etyr = 0.5*P.k_t*max(R.zu(end), 0)^2;
KE   = 0.5*P.M_s*R.vs(end)^2 + 0.5*P.m_u*R.vu(end)^2;
PE   = -(P.M_s*P.g*R.zs(end) + P.m_u*P.g*R.zu(end) - P.L_s*R.zs(end));
S.Ebal = (Egas + Etyr + KE + R.E_oil(end) + R.E_fric(end) + R.E_tyredamp(end) + PE) / E0;
end
