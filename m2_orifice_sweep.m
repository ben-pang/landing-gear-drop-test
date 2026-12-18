% M2 step 1: effect of a fixed orifice size at 10 ft/s
clear;
close all;
scale = [0.8 0.9 1.0 1.1 1.2];      % hole area compared with M1
figure; hold on; grid on;
for i = 1:numel(scale)
    P = gear_params();              % start from the M1 values
    P.A_o = P.A_o*scale(i);                    % resize the main hole
    R = drop_reference(P, P.V_limit);
    plot(R.t, R.Ft/1e3);
    fprintf('%.1f x area: peak %.0f kN, stroke %.3f m\n', ...
        scale(i), max(R.Ft)/1e3, max(R.s));
end
legend(compose('%.1f x area', scale));
xlabel('Time [s]'); ylabel('Ground reaction [kN]');