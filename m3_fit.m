% M3 step 4: train two surrogates and test them on unseen landings
clear; close all;
tr = readtable('m3_train.csv');  te = readtable('m3_test.csv');
tr = tr(tr.bottomed == 0, :);                     % leave out invalid landings
lo = [1.0, 50000, 0.8, 0.8];  hi = [3.7, 70000, 1.2, 1.2];
cols = {'V', 'M', 'gas', 'hole'};
Xtr = (tr{:,cols} - lo)./(hi - lo);   ytr = tr.Fpk/1e3;     % back to 0 to 1, kN
Xte = (te{:,cols} - lo)./(hi - lo);   yte = te.Fpk/1e3;

quad = fitlm(Xtr, ytr, 'quadratic');              % simple curve fit
gp   = fitrgp(Xtr, ytr, 'KernelFunction', 'ardmatern52');   % Gaussian process
p1 = predict(quad, Xte);
[p2, ~, ci] = predict(gp, Xte);                   % ci: 95% range

models = {'Quadratic', 'Gaussian process'};  P = [p1, p2];
for k = 1:2
    err  = P(:,k) - yte;                          % prediction minus truth
    rmse = sqrt(mean(err.^2));                    % typical error
    worst = max(abs(err));                        % largest error, either way
    fprintf('%-17s typical error %.1f kN, worst %.1f kN\n', models{k}, rmse, worst);
end
fprintf('Truth inside the 95%% range: %.0f%%\n', 100*mean(yte >= ci(:,1) & yte <= ci(:,2)));

plot(yte, p1, 'o', yte, p2, '.', [100 650], [100 650], 'k--', 'MarkerSize', 10)
grid on; xlabel('Simulated peak force [kN]'); ylabel('Predicted peak force [kN]')
legend('Quadratic', 'Gaussian process', 'Perfect', 'Location', 'northwest')

% Outside the training range: speeds up to 4.3 m/s (trained up to 3.7)
Vs  = (1.0:0.3:4.3)';
sim = zeros(size(Vs));
for i = 1:numel(Vs)
    sim(i) = run_case(Vs(i), 65000, 1, 1)/1e3;
end
Xn = ([Vs, 65000*ones(size(Vs)), ones(size(Vs)), ones(size(Vs))] - lo)./(hi - lo);
[pr, ~, band] = predict(gp, Xn);

figure; hold on; grid on
fill([Vs; flipud(Vs)], [band(:,1); flipud(band(:,2))], [0.8 0.9 1], 'EdgeColor', 'none')
plot(Vs, sim, 'ko', Vs, pr, 'b-', 'LineWidth', 1.5)
xline(3.7, '--', 'Edge of training range')
xlabel('Landing speed [m/s]'); ylabel('Peak force [kN]')
legend('95% range', 'Simulation', 'Gaussian process', 'Location', 'northwest')

names = {'m3_predicted_vs_simulated', 'm3_outside_range'};
for i = 1:2
    theme(figure(i), 'light')
    exportgraphics(figure(i), ['figures/' names{i} '.png'], 'Resolution', 200)
end