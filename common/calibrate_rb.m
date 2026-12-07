function fit = calibrate_rb(market, bank, H_grid)
% rough bergomi calibration, grid over H

% settings
if nargin < 3 || isempty(H_grid)
    H_grid = [0.03 0.05 0.08 0.11 0.15 0.20 0.30];
end
starts = {[1.5 -0.7], [2.5 -0.9], [1.0 -0.5]};
lb = [0.1 -0.999];
ub = [5 0];
total_time = 0;
Hs = [];
rmse_by_h = [];
theta_by_h = [];

    % fit eta, rho for one H
    function runH(H)
        bank_h = bank;
        bank_h.H = H;
        bank_h.X1 = rb_cov(H, bank_h.N)*bank_h.Z;
        [theta_hat, rmse, info] = calibrate('rb', market, starts, ...
            lb, ub, bank_h);
        total_time = total_time+info.time;
        Hs(end+1) = H;
        rmse_by_h(end+1) = rmse;
        theta_by_h(end+1, :) = theta_hat(:)';
        fmt = '>>> H = %.3f  RMSE = %.5f  (eta=%.3f rho=%.3f)\n';
        fprintf(fmt, H, rmse, theta_hat(1), theta_hat(2));
    end

% coarse grid
for H = H_grid
    runH(H);
end

% refine around best H
[~, i_best] = min(rmse_by_h);
H_best = Hs(i_best);
H_lo = max(0.01, H_best-0.04);
H_hi = min(0.5, H_best+0.04);
for H = H_lo:0.01:H_hi
    if all(abs(Hs-H) > 1e-9)
        runH(H);
    end
end

% output
[Hs, ord] = sort(Hs);
rmse_by_h = rmse_by_h(ord);
theta_by_h = theta_by_h(ord, :);
[best_rmse, i_best] = min(rmse_by_h);
fit.H = Hs(i_best);
fit.eta = theta_by_h(i_best, 1);
fit.rho = theta_by_h(i_best, 2);
fit.rmse = best_rmse;
fit.time = total_time;
fit.Hs = Hs;
fit.rmseH = rmse_by_h;
fit.thetaH = theta_by_h;
fit.atEdge = (i_best == 1) || (i_best == numel(Hs)) || abs(fit.rho) > 0.998;
end
