% calibrate heston to market iv

addpath(genpath('..'));
rng(2026);
S = load('../data/market.mat');
market = S.mkt;
xi0 = market.xi0;

% solver options
options = optimset('lsqnonlin');
options.TolFun = 1e-10;
options.TolX = 1e-10;
options.MaxIter = 100;
options.FinDiffRelStep = 1e-3;
options.Display = 'off';

% bounds and starts
lb = [0.1 0.001 0.05 -0.999];
ub = [20 1 5 0.999];
x0_list = [2 xi0 0.5 -0.7;
    5 0.04 1 -0.8;
    1 0.06 0.3 -0.5;
    10 0.03 2 -0.9;
    0.5 0.05 0.8 -0.3];

% fit
tic;
best_rmse = Inf;
for s = 1:size(x0_list, 1)
    fun = @(x) iv_error('heston', x, market, market.isCal);
    [x, resnorm] = lsqnonlin(fun, x0_list(s, :), lb, ub, options);
    x = x(:)';
    rmse = sqrt(resnorm/sum(market.isCal));
    fprintf('start %d: RMSE = %.4f\n', s, rmse);
    if rmse < best_rmse
        best_rmse = rmse;
        x_best = x;
    end
end
time = toc;

% RMSE, feller
theta = [xi0 x_best];
rmse_in = best_rmse;
err_out = iv_error('heston', x_best, market, ~market.isCal);
rmse_out = sqrt(mean(err_out.^2));
feller = 2*theta(2)*theta(3) >= theta(4)^2;

% report and save
fprintf(['Heston: v0 = %.4f (fixed), kappa = %.4f, ' ...
         'theta = %.4f, delta = %.4f, rho = %.4f\n'], theta);
fprintf(['in-sample RMSE = %.4f, out-of-sample RMSE = %.4f, ' ...
         'time = %.1f s\n'], rmse_in, rmse_out, time);
fprintf('Feller 2*kappa*theta >= delta^2: %d (1 = yes, 0 = no)\n', feller);
save('../results/fit_heston.mat', 'theta', 'rmse_in', 'rmse_out', ...
    'time', 'feller');
