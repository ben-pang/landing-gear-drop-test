% M3: look at the training data before modelling it
clear; close all;
T = readtable('m3_train.csv');
names  = {'V', 'M', 'gas', 'hole'};
labels = {'Landing speed [m/s]', 'Mass [kg]', 'Gas pressure / design', 'Hole size / design'};
figure
for j = 1:4
    subplot(2, 2, j)
    plot(T.(names{j}), T.Fpk/1e3, '.'); grid on
    xlabel(labels{j}); ylabel('Peak force [kN]')
end