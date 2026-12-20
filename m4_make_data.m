% M4 step 1: synthetic flight-recorder data for one landing
clear; close all;
rng(7)                                     % same noise every run
V_true = 3.3;  M = 65000;                  % the answer the estimator won't see
P = gear_params();
pin = readmatrix('m2_pin_final.csv');
P.pin = griddedInterpolant(linspace(0, P.S_max, 8), P.A_o*pin, 'pchip');
R = drop_reference_pin(P, V_true);

nz = 1 + R.Ft*2 / (M*P.g);                 % load factor at the CG, in g

% Accelerometer: 16 readings a second, random start, small noise
ta     = (0:1/16:0.8)' + rand/16;
nz_rec = interp1(R.t, nz, ta) + 0.02*randn(size(ta));

% Radio altitude: 8 readings a second for 2 s before touchdown, height in m
tr    = (-2:1/8:0)' - rand/8;
h_rec = -V_true*tr + 0.05*randn(size(tr));

writetable(table(ta, nz_rec), 'm4_accel.csv')
writetable(table(tr, h_rec),  'm4_radalt.csv')
fprintf('True peak %.3f g, recorded peak %.3f g\n', max(nz), max(nz_rec));
plot(R.t, nz, '-', ta, nz_rec, 'o'); grid on
xlabel('Time from touchdown [s]'); ylabel('Load factor [g]')
legend('True', 'Recorded')