% calibrate BS to the maret implied vols

addpath(genpath('..'));
rng(2026);
load('../data/market.mat');

options = optimset('lsqnonlin');
options.TolFun = 1e-10;
options.TolX = 1e-10;
options.MaxIter = 100;
options.FinDiffRelStep = 1e-3;
options.Display = 'off';

tic;
[sigma, resnorm] = lsqnonlin(@(x) iv_error('bs', x, mkt, mkt.isCal), 0.2, 0.01, 1, options);
time = toc;

rmseIn = sqrt(resnorm / sum(mkt.isCal));
errOut = iv_error('bs', sigma, mkt, ~mkt.isCal);
rmseOut = sqrt(mean(errOut.^2));

fprintf('BS: sigma = %.4f\n', sigma);
fprintf('in-sample RMSE = %.4f, out-of-sample RMSE = %.4f, time = %.1f s\n', rmseIn, rmseOut, time);

save('../results/fit_bs.mat', 'sigma', 'rmseIn', 'rmseOut', 'time');
