% M4 step 4: validate the assessment method over many noisy landings
clear; close all;
rng(11)
M = 65000;  F_limit = 421;
tr0 = readtable('m3_train.csv');  tr0 = tr0(tr0.bottomed == 0, :);
lo = [1.0, 50000, 0.8, 0.8];  hi = [3.7, 70000, 1.2, 1.2];
gp = fitrgp((tr0{:,{'V','M','gas','hole'}} - lo)./(hi - lo), tr0.Fpk/1e3, ...
    'KernelFunction', 'ardmatern52');

Vtrue  = (2.7:0.05:3.4)';
reps   = 40;
share  = zeros(size(Vtrue));               % fraction flagged for inspection
missed = 0;                                % overloaded gears that were cleared
n_over = 0;

for i = 1:numel(Vtrue)
    F_true = run_case(Vtrue(i), M, 1, 1)/1e3;      % the real answer [kN]
    flags  = false(reps, 1);
    for r = 1:reps
        [t, h]          = make_recording(Vtrue(i));
        [V, err]        = estimate_sink(t, h);
        [~, ~, flags(r)] = assess_load(V, err, M, gp, lo, hi, F_limit);
    end
    share(i) = mean(flags);
    if F_true > F_limit
        missed = missed + sum(~flags);             % overloaded, but not flagged
        n_over = n_over + reps;
    end
    fprintf('%.2f m/s: true load %.0f kN, flagged %3.0f%%\n', ...
        Vtrue(i), F_true, 100*share(i));
end
fprintf('Missed overloads: %d of %d\n', missed, n_over);

plot(Vtrue, 100*share, 'o-', 'LineWidth', 1.5); grid on
xline(3.05, '--', 'Limit: 10 ft/s')
xlabel('True sink rate [m/s]'); ylabel('Landings flagged for inspection [%]')

theme(gcf, 'light')
exportgraphics(gcf, 'figures/m4_validation.png', 'Resolution', 200)