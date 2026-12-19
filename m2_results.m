% M2 results: fixed orifice against the chosen pin at the design sink rates
clear; close all;
P     = gear_params();
pin   = readmatrix('m2_pin_final.csv');
P.pin = griddedInterpolant(linspace(0, P.S_max, 8), P.A_o*pin, 'pchip');
fprintf('%-6s %-14s %8s %7s %8s %8s %6s %7s\n', 'ft/s', 'Orifice', ...
    'Fpk[kN]', 'lambda', 'smax[m]', 'tyre[m]', 'eta', 'E_bal');
for V = [P.V_takeoff, P.V_limit, P.V_reserve]
    show(P, V, 'fixed',      drop_reference(P, V));
    show(P, V, 'chosen pin', drop_reference_pin(P, V));
end

function show(P, V, name, R)
[smax, k] = max(R.s);
eta = trapz(R.s(1:k), R.Fs(1:k)) / (max(R.Fs(1:k))*smax);   % efficiency
% energy at the end of the run, as a fraction of the landing energy
Egas = integral(@(x) gas_force(P, x, P.n_dyn), 0, R.s(end));
E = Egas + 0.5*P.k_t*max(R.zu(end), 0)^2 ...
  + 0.5*P.M_s*R.vs(end)^2 + 0.5*P.m_u*R.vu(end)^2 ...
  + R.E_oil(end) + R.E_fric(end) + R.E_tyredamp(end) ...
  - (P.M_s*P.g*R.zs(end) + P.m_u*P.g*R.zu(end) - P.L_s*R.zs(end));
Ebal = E / (0.5*(P.M_s + P.m_u)*V^2);
fprintf('%-6.0f %-14s %8.0f %7.2f %8.3f %8.3f %6.2f %7.3f\n', V/0.3048, name, ...
    max(R.Ft)/1e3, max(R.Ft)/P.W_gear, smax, max(R.zu), eta, Ebal);
end
