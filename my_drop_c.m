%Stage C: two masses joined by the strut (with lock)
clear;
close all;
P = gear_params();
dt = 2e-5;                          % time stop [s]
N = round(0.8/dt);                  % number of steps
t = (0:N-1)'*dt;

zs = 0; zu = 0;                     % positions [m]
vs = P.V_limit; vu = P.V_limit;     % both masses start at 10 ft/s
Ft = zeros(N,1); Fs = Ft; S = Ft;

M      = P.M_s + P.m_u;
Fpre   = P.A_a*(P.p0 - P.p_atm);    % gas preload [N]
locked = true;                      % strut starts fully extended

for k = 1:N
    s  = zs - zu;                   % strut stroke
    sd = vs - vu;                   % stroke speed

    if zu > 0                       % tyre only pushes when on the ground
        Ft(k) = max(P.k_t*zu + P.c_t*vu, 0);        % Stage A tyre law, using zu and vu
    end

    if sd >= 0, Ao = P.A_o; else, Ao = P.A_o_rec; end   % main or recoil orifice
    
    % Gas
    Vgas  = P.V0 - P.A_a * max(s,0);        % gas volume left [m^3]
    ratio = P.V0 / Vgas;                    % how much it's been squeezed [-]
    pgas  = P.p0 * ratio^P.n_dyn;           % gas pressure now [Pa]
    Fgas  = P.A_a * (pgas - P.p_atm);       % force on the piston [N]
    
    % Oil
    vjet = (P.A_h * sd) / (P.Cd * Ao);      % oil speed through the hole [m/s]
    dp   = 0.5 * P.rho * vjet * abs(vjet);  % pressure needed [Pa]
    Foil = dp * P.A_h;                      % force on the piston [N]

    Ffric = P.F_c*tanh(sd/P.v_eps);         % seal friction, smoothed
    Fs(k) = Fgas + Foil + Ffric;

    if locked
        a = (M*P.g - P.L_s - Ft(k))/M;
        Freq = P.M_s*P.g - P.L_s - P.M_s*a;
        if Freq > Fpre
            locked = false;          % overcome the preload: start closing
        end
    end

    if locked
        as = a;  au = a;  Fs(k) = Freq;
    else
        as = (P.M_s*P.g - P.L_s - Fs(k)) / P.M_s;   % sprung mass
        au = (P.m_u*P.g + Fs(k) - Ft(k)) / P.m_u;   % unsprung mass
    end

    vs = vs + as*dt;   vu = vu + au*dt;
    zs = zs + vs*dt;   zu = zu + vu*dt;
    S(k) = zs - zu;
end

fprintf('Peak ground force: %.0f kN\n', max(Ft)/1e3);
fprintf('Max stroke: %.3f m,  min stroke: %.4f m\n', max(S), min(S));
plot(t, Ft/1e3); grid on;
xlabel('Time [s]'); ylabel('Ground force [kN]');

R = drop_reference(P, P.V_limit);
hold on; plot(R.t, R.Ft/1e3, '--');
legend('My model', 'Reference');
fprintf('Largest force difference: %.4f kN\n', max(abs(Ft - R.Ft))/1e3);
fprintf('Largest stroke difference: %.6f m\n', max(abs(S - R.s)));