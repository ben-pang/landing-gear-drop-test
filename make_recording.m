function [tr, h_rec] = make_recording(V_true)
%MAKE_RECORDING Synthetic radio altitude for 2 s before touchdown.
%   Constant sink rate V_true [m/s], 8 readings a second, random start,
%   0.05 m noise. Plays the part of the aircraft and recorder.
tr    = (-2:1/8:0)' - rand/8;
h_rec = -V_true*tr + 0.05*randn(size(tr));
end