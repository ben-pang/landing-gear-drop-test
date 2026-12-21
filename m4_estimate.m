% M4 step 2: estimate the sink rate from radio altitude
clear; close all;
A  = readtable('m4_radalt.csv');
lm = fitlm(A.tr, A.h_rec);                 % straight line: height against time
slope = lm.Coefficients.Estimate(2);       % [m/s]
ci    = coefCI(lm);                        % 95% range for each coefficient

V_est = -slope;                            % sink rate, downward positive
V_err = (ci(2,2) - ci(2,1))/2;             % half the width of the slope's range
fprintf('Estimated sink rate %.2f ± %.2f m/s\n', V_est, V_err);

plot(A.tr, A.h_rec, 'o', A.tr, predict(lm, A.tr), '-'); grid on
xlabel('Time before touchdown [s]'); ylabel('Radio altitude [m]')