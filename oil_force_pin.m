function F = oil_force_pin(P, s, sd)
%OIL_FORCE_PIN Oil damping force [N] with a metering pin.
%Closing: hole area depends on stroke. Extending: recoil hole, as in M1.
if sd >= 0
    Ao = P.pin(min(max(s,0), P.S_max));   % area at this stroke [m^2]
else
    Ao = P.A_o_rec;
end
F = P.rho * P.A_h^3 / (2 * (P.Cd * Ao)^2) * sd * abs(sd);   % same oil law as before
end