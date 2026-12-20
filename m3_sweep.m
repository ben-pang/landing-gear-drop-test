% M3 step 2: run the landings that train and test the surrogate
clear; close all;
rng(1)                                    % same "random" landings every time
lo = [1.0, 50000, 0.8, 0.8];              % speed, mass, gas, hole
hi = [3.7, 70000, 1.2, 1.2];
sets  = {'train', 'test'};
count = [300, 50];

for k = 1:2
    U = lhsdesign(count(k), 4);           % numbers from 0 to 1
    X = U.*(hi-lo) + lo;                  % stretch to the real ranges
    Y = zeros(count(k), 3);
    for i = 1:count(k)
        [Y(i,1), Y(i,2), Y(i,3)] = run_case(X(i,1), X(i,2), X(i,3), X(i,4));
    end
    bottomed = Y(:,2) >= 0.40 | Y(:,3) >= 0.15;     % outside valid travel
    T = array2table([X, Y, bottomed], 'VariableNames', ...
        {'V','M','gas','hole','Fpk','smax','tyremax','bottomed'});
    writetable(T, ['m3_' sets{k} '.csv'])
    fprintf('%s: %d landings, peak %.0f to %.0f kN, %d bottomed\n', sets{k}, ...
        count(k), min(Y(:,1))/1e3, max(Y(:,1))/1e3, sum(bottomed));
end