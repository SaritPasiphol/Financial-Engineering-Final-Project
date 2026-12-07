% calibrate bs to market iv

addpath(genpath('..'));
rng(2026);
S = load('../data/market.mat');
market = S.mkt;

% solver options
options = optimset('lsqnonlin');
options.TolFun = 1e-10;
options.TolX = 1e-10;
options.MaxIter = 100;
options.FinDiffRelStep = 1e-3;
options.Display = 'off';

% fit
tic;
fun = @(x) iv_error('bs', x, market, market.isCal);
[sigma, resnorm] = lsqnonlin(fun, 0.2, 0.01, 1, options);
time = toc;

% RMSE
rmse_in = sqrt(resnorm/sum(market.isCal));
err_out = iv_error('bs', sigma, market, ~market.isCal);
rmse_out = sqrt(mean(err_out.^2));

% report and save
fprintf('BS: sigma = %.4f\n', sigma);
fprintf(['in-sample RMSE = %.4f, out-of-sample RMSE = %.4f, ' ...
         'time = %.1f s\n'], rmse_in, rmse_out, time);
save('../results/fit_bs.mat', 'sigma', 'rmse_in', 'rmse_out', 'time');
