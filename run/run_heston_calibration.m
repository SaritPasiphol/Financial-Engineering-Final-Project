% calibrate heston to the market implied vol
% again, using lsqnonlin first

addpath(genpath('..'));
rng(2026);
load('../data/market.mat');
xi0 = mkt.xi0;

options = optimset('lsqnonlin');
options.TolFun = 1e-10;
options.TolX = 1e-10;
options.MaxIter = 100;
options.FinDiffRelStep = 1e-3;
options.Display = 'off';

lb = [0.1 0.001 0.05 -0.999];
ub = [20 1 5 0.999];
x0list = [2 xi0 0.5 -0.7;
    5 0.04 1 -0.8;
    1 0.06 0.3 -0.5;
    10 0.03 2 -0.9;
    0.5 0.05 0.8 -0.3];

tic;
bestRMSE = Inf;
for s = 1:size(x0list, 1)
    [x, resnorm] = lsqnonlin(@(x) iv_error('heston', x, mkt, mkt.isCal), ...
        x0list(s, :), lb, ub, options);
    x = x(:)';
    rmse = sqrt(resnorm / sum(mkt.isCal));
    fprintf('start %d: RMSE = %.4f\n', s, rmse);
    if rmse < bestRMSE
        bestRMSE = rmse;
        xbest = x;
    end
end
time = toc;

Theta = [xi0 xbest];
rmseIn = bestRMSE;
errOut = iv_error('heston', xbest, mkt, ~mkt.isCal);
rmseOut = sqrt(mean(errOut.^2));
feller = 2*Theta(2)*Theta(3) >= Theta(4)^2;

fprintf('Heston: v0 = %.4f (fixed), kappa = %.4f, theta = %.4f, delta = %.4f, rho = %.4f\n', Theta);
fprintf('in-sample RMSE = %.4f, out-of-sample RMSE = %.4f, time = %.1f s\n', rmseIn, rmseOut, time);
fprintf('Feller 2*kappa*theta >= delta^2: %d (1 = yes, 0 = no)\n', feller);

save('../results/fit_heston.mat', 'Theta', 'rmseIn', 'rmseOut', 'time', 'feller');