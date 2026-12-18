%Stage A: one rigid mass landing on a type (no strut)
clear;
close all;
P = gear_params();
M = P.M_s + P.m_u;      % total mass on this gear [kg]
dt = 2e-5;              % time stop [s]
N = round(0.25/dt);     % number of steps
z = 0;                  % tyre deflection [m]
v = P.V_limit;          % start at 10 ft/s, moving down
t = (0:N-1)'*dt;
F = zeros(N,1);

for k = 1:N
    F(k) = P.k_t*z + P.c_t*v;
    a = (M*P.g - P.L_s - F(k))/M;
    v = v + a*dt;
    z = z + v*dt;
end

plot(t, F/1e3);
grid on;
xlabel('Time [s]');
ylabel('Tyre force [kN]');
fprintf('Peak tyre force: %.0f kN\n', max(F)/1e3);