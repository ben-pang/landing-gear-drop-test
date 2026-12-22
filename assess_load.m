function [F_med, F95, decision] = assess_load(V_est, V_err, M, gp, lo, hi, F_limit, tol)
%ASSESS_LOAD Peak gear load with uncertainty, and an inspection decision.
%   V_est, V_err  sink rate estimate and its 95% half-range [m/s]
%   M             landing mass [kg]
%   gp, lo, hi    surrogate and its input ranges (from M3)
%   F_limit       design limit load [kN]
%   tol           gas pre-charge and orifice may be anywhere within 1 ± tol
N    = 2000;
Vs   = V_est + (V_err/1.96)*randn(N,1);
gas  = 1 - tol + 2*tol*rand(N,1);
hole = 1 - tol + 2*tol*rand(N,1);
X    = ([Vs, M*ones(N,1), gas, hole] - lo)./(hi - lo);
[mu, sd] = predict(gp, X);
F    = mu + sd.*randn(N,1);
F_med = median(F);
F95   = prctile(F, 95);
F_band = 0.95*F_limit;                     % start of the borderline band
if F95 > F_limit
    decision = 2;                          % inspect
elseif F95 > F_band
    decision = 1;                          % borderline: run the full model
else
    decision = 0;                          % within limits
end
end