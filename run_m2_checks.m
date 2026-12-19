% RUN_M2_CHECKS  Simulink pin model against the MATLAB pin model
clear; close all;
Q     = gear_params();                        % not called P: the model resets P
pin   = readmatrix('m2_pin_final.csv');
Q.pin = griddedInterpolant(linspace(0, Q.S_max, 8), Q.A_o*pin, 'pchip');
speeds = [Q.V_takeoff, Q.V_limit, Q.V_reserve];

for i = 1:3
    V   = speeds(i);                          % the Simulink model reads V
    R   = drop_reference_pin(Q, V);
    out = sim('drop_test_m2');
    eF  = (max(out.Ft_sl.Data) - max(R.Ft))/max(R.Ft);                                % peak force difference, as a fraction
    eS  = (max(out.s_sl.Data) - max(R.s))/max(R.s);                                % max stroke difference, as a fraction
    if abs(eF) < 0.01 && abs(eS) < 0.01, res = 'PASSED'; else, res = 'NOT YET'; end
    fprintf('%.2f m/s: Simulink %.1f kN, MATLAB %.1f kN, force %+.2f%%, stroke %+.2f%%  %s\n', ...
        V, max(out.Ft_sl.Data)/1e3, max(R.Ft)/1e3, 100*eF, 100*eS, res);
end
clear V                                       % back to the 10 ft/s default