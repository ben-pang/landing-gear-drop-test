function F = tyre_force(P, dT, dTd)
%TYRE_FORCE Vertical tyre force [N] for deflection dT [m] and rate dTd [m/s].
%Zero when the tyre is off the ground; a tyre can only push.
if dT <= 0
    F = 0;
else
    F = max(P.k_t * dT + P.c_t * dTd, 0);
end
end
