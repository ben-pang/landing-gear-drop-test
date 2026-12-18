function P = gear_params()
%GEAR_PARAMS Illustrative parameters for one main landing gear of a
%generic 65 t narrowbody, two-point landing. NOT data for any real
%aircraft: textbook-style values chosen to give realistic behaviour.
%All units SI.

% --- Aircraft share ----------------------------------------------------
P.g       = 9.81;                 % gravity [m/s^2]
P.M_total = 65000;                % design landing mass [kg]
P.share   = 0.5;                  % share on this main gear (two-point landing)
P.m_u     = 500;                  % unsprung mass: wheels, brakes, axle, piston [kg]
P.M_s     = P.M_total*P.share - P.m_u;   % sprung mass [kg]
P.W_gear  = P.M_total*P.share*P.g;       % static load on this gear [N]
P.L_s     = (P.M_s + P.m_u)*P.g;         % lift on sprung mass = gear's weight share [N]

% --- Shock strut geometry and gas spring -------------------------------
P.S_max = 0.40;                   % maximum stroke [m]
P.d_p   = 0.20;                   % piston diameter [m]
P.A_a   = pi*P.d_p^2/4;           % pneumatic area [m^2]
P.A_h   = P.A_a;                  % hydraulic area (simplified: = pneumatic area) [m^2]
P.p_atm = 101325;                 % atmospheric pressure [Pa]
P.p0    = 2.5e6;                  % gas pressure, fully extended (absolute) [Pa]
P.CR    = 8;                      % gas volume ratio, extended : fully compressed [-]
P.V0    = P.CR*P.A_a*P.S_max/(P.CR - 1);  % gas volume, fully extended [m^3]
P.n_dyn = 1.35;                   % polytropic index, landing stroke [-]
P.n_st  = 1.0;                    % polytropic index, static (isothermal) [-]

% --- Oil damping --------------------------------------------------------
P.rho     = 850;                  % hydraulic oil density [kg/m^3]
P.Cd      = 0.7;                  % orifice discharge coefficient [-]
P.d_o     = 0.028;                % main orifice diameter [m]
P.A_o     = pi*P.d_o^2/4;         % main orifice area, compression [m^2]
P.A_o_rec = 0.3*P.A_o;            % recoil orifice area, extension [m^2]

% --- Friction -----------------------------------------------------------
P.F_c   = 5000;                   % Coulomb seal friction [N]
P.v_eps = 0.01;                   % tanh smoothing speed [m/s]

% --- Tyres (two tyres on this gear, lumped) -----------------------------
P.k_t     = 4.0e6;                % tyre stiffness [N/m]
P.c_t     = 2000;                 % tyre damping [N.s/m]
P.dT_max  = 0.15;                 % tyre deflection limit (bottoming) [m]

% --- Design sink rates (CS 25.473 / 25.723) -----------------------------
P.V_limit   = 3.05;               % 10 ft/s
P.V_takeoff = 1.83;               % 6 ft/s
P.V_reserve = 3.66;               % 12 ft/s
end
