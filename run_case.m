function [Fpk, smax, tyremax] = run_case(V, M, gas, hole)
%RUN_CASE Peak force [N], stroke and tyre deflection [m] for one landing.
%   V sink rate [m/s], M landing mass [kg]
%   gas, hole: gas pressure and orifice area as multiples of the design value
P = gear_params();
P.M_total = M;
P.M_s     = P.M_total*P.share - P.m_u;
P.W_gear  = P.M_total*P.share*P.g;
P.L_s     = (P.M_s + P.m_u)*P.g;
P.p0      = P.p0*gas;
P.A_o_rec = P.A_o_rec*hole;
pin       = readmatrix('m2_pin_final.csv');
P.pin     = griddedInterpolant(linspace(0, P.S_max, 8), P.A_o*hole*pin, 'pchip');
R         = drop_reference_pin(P, V);
Fpk = max(R.Ft);  smax = max(R.s);  tyremax = max(R.zu);
end