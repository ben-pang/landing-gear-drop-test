% M2 figures: fixed orifice against the chosen pin at 10 ft/s
clear; close all;
P     = gear_params();
s8    = linspace(0, P.S_max, 8);
pin   = readmatrix('m2_pin_final.csv');
P.pin = griddedInterpolant(s8, P.A_o*pin, 'pchip');
R1 = drop_reference(P, P.V_limit);         % M1 model at 10 ft/s
R2 = drop_reference_pin(P, P.V_limit);     % pin model at 10 ft/s

figure;                                    % 1. force against stroke
plot(R1.s, R1.Fs/1e3, R2.s, R2.Fs/1e3, 'LineWidth', 1.5); grid on
xlabel('Stroke [m]'); ylabel('Strut force [kN]')
legend('Fixed orifice', 'Chosen pin', 'Location', 'south')
title('Force-stroke loop at 10 ft/s')

figure;                                    % 2. pin shape
sf = linspace(0, P.S_max, 401);
plot(sf, P.pin(sf)*1e6, 'LineWidth', 1.5); hold on; grid on
plot(s8, P.A_o*pin*1e6, 'ko')
yline(P.A_o*1e6, '--', 'Fixed orifice')
xlabel('Stroke [m]'); ylabel('Orifice area [mm^2]')
title('Chosen pin')

names = {'m2_force_stroke', 'm2_pin_shape'};
for i = 1:2
    theme(figure(i), 'light')
    exportgraphics(figure(i), ['figures/' names{i} '.png'], 'Resolution', 200)
end