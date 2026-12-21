% M4 step 3: from estimated sink rate to a load estimate and a decision
clear; close all;
rng(3)
V_est = 3.31;  V_err = 0.05;          % from m4_estimate (type in your numbers)
M = 65000;                            % from the load sheet
F_limit = 421;                        % design limit: 10 ft/s, 65 t, chosen pin [kN]

% Refit the surrogate from the M3 training data
tr = readtable('m3_train.csv');  tr = tr(tr.bottomed == 0, :);
lo = [1.0, 50000, 0.8, 0.8];  hi = [3.7, 70000, 1.2, 1.2];
gp = fitrgp((tr{:,{'V','M','gas','hole'}} - lo)./(hi - lo), tr.Fpk/1e3, ...
    'KernelFunction', 'ardmatern52');

% Monte Carlo: many plausible sink rates
N  = 10000;
Vs = V_est + (V_err/1.96)*randn(N,1);           % spread to match the 95% range
X  = ([Vs, M*ones(N,1), ones(N,1), ones(N,1)] - lo)./(hi - lo);
[mu, sd] = predict(gp, X);
F  = mu + sd.*randn(N,1);                       % add the surrogate's own error

F95 = prctile(F, 95);                           % 95% sure the load is below this
fprintf('Peak gear load: %.0f kN (95%% upper bound %.0f kN), limit %.0f kN\n', ...
    median(F), F95, F_limit);
if F95 > F_limit
    disp('Recommendation: INSPECT the gear')
else
    disp('Recommendation: within limits')
end
histogram(F); xline(F_limit, 'r--', 'Limit'); grid on
xlabel('Peak gear load [kN]'); ylabel('Number of samples')