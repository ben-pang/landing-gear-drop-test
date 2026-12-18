function R = drop_reference_pin(P, V, T, dt)
%DROP_REFERENCE Two-mass drop test, plain MATLAB time-stepping.
%Reference answer that the Simulink model is verified against.
%   P  - parameters from gear_params()
%   V  - sink rate at first tyre contact [m/s]
%   T  - simulated time [s] (default 0.8)
%   dt - time step [s] (default 2e-5)
%Downward is positive. Lift on the sprung mass = gear's weight share.
%The strut stays locked (both masses move together) until the force it
%must transmit exceeds the gas preload at full extension.
%This version has a metering pin

if nargin < 3, T = 0.8; end
if nargin < 4, dt = 2e-5; end
N = round(T/dt);

R.t = zeros(N,1); R.zs = R.t; R.vs = R.t; R.zu = R.t; R.vu = R.t;
R.s = R.t; R.sd = R.t; R.Ft = R.t; R.Fs = R.t;
R.E_oil = R.t; R.E_fric = R.t; R.E_tyredamp = R.t;

zs = 0; zu = 0; vs = V; vu = V;
Fpre = gas_force(P, 0, P.n_dyn);
E_oil = 0; E_fr = 0; E_td = 0;
locked = true;
Mtot = P.M_s + P.m_u;

for k = 1:N
    s  = zs - zu;
    sd = vs - vu;
    Ft = tyre_force(P, zu, vu);

    if locked
        a    = (Mtot*P.g - P.L_s - Ft) / Mtot;
        Freq = P.M_s*P.g - P.L_s - P.M_s*a;   % force the strut must carry
        if Freq > Fpre
            locked = false;
        end
    end

    if locked
        as = a; au = a; Fs = Freq; fo = 0; ff = 0;
    else
        fg = gas_force(P, max(s,0), P.n_dyn);
        fo = oil_force_pin(P, s, sd);
        ff = P.F_c * tanh(sd / P.v_eps);
        Fs = fg + fo + ff;
        as = (P.M_s*P.g - P.L_s - Fs) / P.M_s;
        au = (P.m_u*P.g + Fs - Ft) / P.m_u;
    end

    % semi-implicit Euler
    vs = vs + as*dt;  vu = vu + au*dt;
    zs = zs + vs*dt;  zu = zu + vu*dt;

    E_oil = E_oil + fo*sd*dt;
    E_fr  = E_fr  + ff*sd*dt;
    if zu > 0, E_td = E_td + P.c_t*vu^2*dt; end

    R.t(k) = (k-1)*dt; R.zs(k) = zs; R.vs(k) = vs; R.zu(k) = zu; R.vu(k) = vu;
    R.s(k) = zs - zu; R.sd(k) = vs - vu; R.Ft(k) = Ft; R.Fs(k) = Fs;
    R.E_oil(k) = E_oil; R.E_fric(k) = E_fr; R.E_tyredamp(k) = E_td;
end
R.V = V;
end
