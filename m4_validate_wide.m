% M4: validation with gears in worse condition (± 15%) than the method assumes (± 10%)
clear; close all;
rng(12)
M = 65000;  F_limit = 421;
tr0 = readtable('m3_train.csv');  tr0 = tr0(tr0.bottomed == 0, :);
lo = [1.0, 50000, 0.8, 0.8];  hi = [3.7, 70000, 1.2, 1.2];
gp = fitrgp((tr0{:,{'V','M','gas','hole'}} - lo)./(hi - lo), tr0.Fpk/1e3, ...
    'KernelFunction', 'ardmatern52');

Vtrue  = (2.7:0.05:3.4)';
reps   = 40;
share  = zeros(size(Vtrue));                % fraction flagged for inspection
border = zeros(size(Vtrue));                
tol      = 0.1;                             % what the method assumes
tol_true = 0.15;                            % what the gears really are
missed = 0;                                 % overloaded gears that were cleared
rescued = 0;
n_over = 0;

for i = 1:numel(Vtrue)
    dec = zeros(reps, 1);
    for r = 1:reps
        g = 1 - tol_true + 2*tol_true*rand;             % this gear's gas pre-charge
        o = 1 - tol_true + 2*tol_true*rand;             % this gear's orifice
        F_true = run_case(Vtrue(i), M, g, o)/1e3;       % its true load [kN]

        [t, h]       = make_recording(Vtrue(i));
        [V, err]     = estimate_sink(t, h);
        [~, ~, dec(r)] = assess_load(V, err, M, gp, lo, hi, F_limit, tol);

        if F_true > F_limit                     % this landing really was overloaded
            n_over  = n_over + 1;               % count it
            missed  = missed + (dec(r) == 0);   % cleared: the dangerous mistake
            rescued = rescued + (dec(r) ~= 2);  % not flagged for inspection
            if dec(r) == 0, fprintf('  MISSED: V %.2f, gas %.3f, orifice %.3f, true %.0f kN\n', Vtrue(i), g, o, F_true); end
        end
    end
    share(i)  = mean(dec == 2);                 % inspect
    border(i) = mean(dec == 1);                 % borderline
    fprintf('%.2f m/s: inspect %3.0f%%, borderline %3.0f%%\n', Vtrue(i), 100*share(i), 100*border(i));
end
fprintf('Missed overloads: %d of %d\n', missed, n_over);
fprintf('Not flagged for inspection: %d of %d\n', rescued, n_over);

plot(Vtrue, 100*share, 'o-', Vtrue, 100*border, 's-', 'LineWidth', 1.5); grid on
xline(3.05, '--', 'Limit: 10 ft/s')
xlabel('True sink rate [m/s]'); ylabel('Landings [%]')

legend('Inspect', 'Borderline', 'Location', 'west')
theme(gcf, 'light')
exportgraphics(gcf, 'figures/m4_validation_wide.png', 'Resolution', 200)