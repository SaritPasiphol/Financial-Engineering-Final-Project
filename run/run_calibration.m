% calibrate bs, heston, rough bergomi

root = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root));
rng(2026);

% load
S = load(fullfile(root, 'data', 'market.mat'));
market = S.mkt;
xi0 = market.xi0;
res_dir = fullfile(root, 'results');
if ~exist(res_dir, 'dir')
    mkdir(res_dir);
end

% bs
[sigma, rmse, info] = calibrate('bs', market, {0.2}, 0.01, 1, []);
fits.bs = struct('free', sigma, 'full', sigma, 'rmseCal', rmse, ...
    'time', info.time, 'nParam', 1);

% heston mc, v0 = xi0
bank_h = struct('M', 20000, 'N', 50, 'seed', 2026);
x0_h = {[2 xi0 0.5 -0.7], [5 0.04 1 -0.8], ...
    [1 0.06 0.3 -0.5], [10 0.03 2 -0.9], [0.5 0.05 0.8 -0.3]};
lb_h = [0.1 0.001 0.05 -0.999];
ub_h = [20 1 5 0.999];
[theta_h, rmse, info] = calibrate('heston', market, x0_h, lb_h, ub_h, bank_h);

% heston checks
th = theta_h(:);
feller = 2*th(1)*th(2) >= th(3)^2;
at_bound = any(abs(th-lb_h(:)) < 1e-6 | abs(th-ub_h(:)) < 1e-6);
fits.heston = struct('free', theta_h, 'full', [xi0 th'], ...
    'rmseCal', rmse, 'time', info.time, 'nParam', 4, ...
    'feller', feller, 'atBound', at_bound, 'mc', bank_h);

% rough bergomi
bank = make_rb_bank(50, 20000, 2026);
fit = calibrate_rb(market, bank);
free_rb = [fit.H fit.eta fit.rho];
fits.rb = struct('free', free_rb, 'full', [xi0 free_rb], ...
    'rmseCal', fit.rmse, 'time', fit.time, 'nParam', 3, ...
    'atEdge', fit.atEdge, 'Hs', fit.Hs, 'rmseH', fit.rmseH);

% save and report
save(fullfile(res_dir, 'fits.mat'), 'fits');
fprintf(['\nBS %.4f | Heston %.4f | rB %.4f ' ...
         '(in-sample, N=50, M=20k)\n'], ...
    fits.bs.rmseCal, fits.heston.rmseCal, fits.rb.rmseCal);
