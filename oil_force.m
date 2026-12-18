function F = oil_force(P, sd)
%OIL_FORCE Orifice damping force [N] at stroke speed sd [m/s].
%Compression (sd >= 0) uses the main orifice, extension the recoil orifice.
if sd >= 0
    Ao = P.A_o;
else
    Ao = P.A_o_rec;
end
F = P.rho * P.A_h^3 / (2 * (P.Cd * Ao)^2) * sd * abs(sd);
end
