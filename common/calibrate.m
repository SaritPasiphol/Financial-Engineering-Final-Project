function [theta_hat, rmse, info] = calibrate(model, market, x0_list, lb, ub, rb_bank)
% multi-start fit of model iv
% model = 'bs' | 'heston' | 'rb'

% inputs
if nargin < 6
    rb_bank = [];
end
if isnumeric(x0_list)
    x0_list = num2cell(x0_list, 2);
end
idx = logical(market.isCal(:));
n = nnz(idx);
opts = optimoptions('lsqnonlin', 'Display', 'iter', ...
    'FiniteDifferenceStepSize', 1e-3, 'MaxIterations', 100);

% fit each start
n_starts = numel(x0_list);
all_rmse = inf(n_starts, 1);
all_theta = cell(n_starts, 1);
flags = nan(n_starts, 1);
tic;
for s = 1:n_starts
    x0 = x0_list{s}(:);
    fun = @(x) iv_residuals(model, x, market, idx, rb_bank);
    try
        [x, resnorm, ~, flag] = lsqnonlin(fun, x0, lb(:), ub(:), opts);
        all_rmse(s) = sqrt(resnorm/n);
        all_theta{s} = x;
        flags(s) = flag;
    catch ME
        warning('Start %d failed: %s', s, ME.message);
    end
end

% best start
[rmse, best] = min(all_rmse);
theta_hat = all_theta{best};
info = struct('time', toc, 'allRmse', all_rmse, ...
    'allTheta', {all_theta}, 'exitflags', flags, ...
    'nCal', n, 'bestStart', best);
end
