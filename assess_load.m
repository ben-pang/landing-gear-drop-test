function [F_med, F95, inspect] = assess_load(V_est, V_err, M, gp, lo, hi, F_limit)
%ASSESS_LOAD Peak gear load with uncertainty, and an inspection decision.
%   V_est, V_err  sink rate estimate and its 95% half-range [m/s]
%   M             landing mass [kg]
%   gp, lo, hi    surrogate and its input ranges (from M3)
%   F_limit       design limit load [kN]
N  = 2000;                                     % samples per assessment
Vs = V_est + (V_err/1.96)*randn(N,1);
X  = ([Vs, M*ones(N,1), ones(N,1), ones(N,1)] - lo)./(hi - lo);
[mu, sd] = predict(gp, X);
F  = mu + sd.*randn(N,1);
F_med   = median(F);
F95     = prctile(F, 95);
inspect = F95 > F_limit;
end