function F = gas_force(P, s, n)
%GAS_FORCE Polytropic gas spring force [N] at stroke s [m], index n.
%Vectorised in s.
F = P.A_a .* (P.p0 .* (P.V0 ./ (P.V0 - P.A_a .* s)).^n - P.p_atm);
end
