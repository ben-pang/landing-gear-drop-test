function [V_est, V_err] = estimate_sink(tr, h_rec)
%ESTIMATE_SINK Sink rate at touchdown from radio altitude before touchdown.
%   tr    times before touchdown [s] (negative)
%   h_rec recorded height [m]
%   V_est estimated sink rate, downward positive [m/s]
%   V_err half-width of its 95% range [m/s]
lm    = fitlm(tr, h_rec);
slope = lm.Coefficients.Estimate(2);
ci    = coefCI(lm);
V_est = -slope;
V_err = (ci(2,2) - ci(2,1))/2;
end