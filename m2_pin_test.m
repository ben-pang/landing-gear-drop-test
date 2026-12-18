% M2 step 2: check the pin code, then try a simple taper
clear; close all;
P  = gear_params();
sg = linspace(0, P.S_max, 8);            % 8 points along the stroke [m]
R0 = drop_reference(P, P.V_limit);       % M1 result

% Test 1: flat pin, must reproduce M1
P.pin = griddedInterpolant(sg, P.A_o*ones(1,8), 'pchip');
R1 = drop_reference_pin(P, P.V_limit);
fprintf('Flat pin: largest force difference %.6f kN\n', max(abs(R1.Ft - R0.Ft))/1e3);

% Test 2: your idea, 1.2x early down to 0.8x late
P.pin = griddedInterpolant(sg, P.A_o*linspace(1.2, 0.8, 8), 'pchip');
R2 = drop_reference_pin(P, P.V_limit);
fprintf('Tapered pin: peak %.0f kN\n', max(R2.Ft)/1e3);

plot(R0.t, R0.Ft/1e3, R2.t, R2.Ft/1e3); grid on;
legend('M1 fixed hole', 'Tapered pin');
xlabel('Time [s]'); ylabel('Ground reaction [kN]');