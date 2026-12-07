% final repricing, comparison table, figures

root = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root));
rng(2026);

% load
S = load(fullfile(root, 'data', 'market.mat'));
market = S.mkt;
load(fullfile(root, 'results', 'fits.mat'), 'fits');
fig_dir = fullfile(root, 'results', 'figures');
if ~exist(fig_dir, 'dir')
    mkdir(fig_dir);
end

% option sets
n_options = numel(market.T);
all_opt = true(n_options, 1);
is_calib = logical(market.isCal(:));
is_test = ~is_calib;

% models
bank_final = make_rb_bank(100, 200000, 4242, fits.rb.free(1));
models = {'bs', 'heston', 'rb'};
names = {'Black-Scholes', 'Heston', 'Rough Bergomi'};
bank_of = struct('bs', [], 'heston', [], 'rb', bank_final);
theta_of = struct('bs', fits.bs.free, ...
    'heston', fits.heston.free, 'rb', fits.rb.free);

% repricing
rmse_fn = @(m, idx) sqrt(mean(iv_residuals(m, theta_of.(m), ...
    market, idx, bank_of.(m)).^2));
iv_model = struct();
for q = 1:3
    m = models{q};
    iv_model.(m) = model_iv(m, theta_of.(m), market, all_opt, bank_of.(m));
    fits.(m).rmseIn = rmse_fn(m, is_calib);
    fits.(m).rmseOut = rmse_fn(m, is_test);
    fits.(m).nanFrac = mean(isnan(iv_model.(m)));
end

% comparison table
T = table('Size', [3 7], 'VariableTypes', ...
    {'string', 'double', 'string', 'double', 'double', ...
     'double', 'double'}, ...
    'VariableNames', {'Model', 'nParams', 'Theta', 'RMSE_in', ...
     'RMSE_out', 'Time_s', 'NaNfrac'});
for q = 1:3
    m = models{q};
    T.Model(q) = names{q};
    T.nParams(q) = fits.(m).nParam;
    T.Theta(q) = mat2str(fits.(m).full, 4);
    T.RMSE_in(q) = fits.(m).rmseIn;
    T.RMSE_out(q) = fits.(m).rmseOut;
    T.Time_s(q) = fits.(m).time;
    T.NaNfrac(q) = fits.(m).nanFrac;
end
disp(T);
writetable(T, fullfile(root, 'results', 'table_comparison.csv'));
save(fullfile(root, 'results', 'fits.mat'), 'fits', 'iv_model');

% figure: smile panels
n_exp = numel(market.expiries);
fig = figure('Position', [50 50 1400 700]);
tl = tiledlayout(2, ceil(n_exp/2), 'TileSpacing', 'compact');
cols = struct('bs', [0.5 0.5 0.5], 'heston', [0 0.45 0.74], ...
    'rb', [0.85 0.33 0.1]);
for j = 1:n_exp
    nexttile; hold on;
    sel = market.j == j;
    k = log(market.K(sel)/market.F(j));
    plot(k, market.ivMkt(sel), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 4);
    for q = 1:3
        plot(k, iv_model.(models{q})(sel), '-', 'Color', ...
            cols.(models{q}), 'LineWidth', 1.5);
    end
    ttl = sprintf('T = %.3f (%d d)', market.expiries(j), ...
        round(market.expiries(j)*365));
    if ~market.isCal(find(sel, 1))
        ttl = [ttl ' - test'];
    end
    title(ttl); xlabel('k = ln(K/F)'); ylabel('implied vol');
    grid on;
    if j == 1
        legend({'Market', 'BS', 'Heston', 'rBergomi'}, 'Location', 'best');
    end
end
exportgraphics(fig, fullfile(fig_dir, 'smile_panels.png'), 'Resolution', 300);

% ATM skew
nan_col = nan(n_exp, 1);
psi = struct('mkt', nan_col, 'heston', nan_col, 'rb', nan_col);
for j = 1:n_exp
    sel = market.j == j;
    k = log(market.K(sel)/market.F(j));
    psi.mkt(j) = atm_skew(k, market.ivMkt(sel));
    for m = {'heston', 'rb'}
        v = iv_model.(m{1})(sel);
        ok = ~isnan(v);
        psi.(m{1})(j) = atm_skew(k(ok), v(ok));
    end
end

% figure: skew term structure
Tj = market.expiries(:);
alpha = struct();
fig = figure; hold on;
styles = {'mkt', 'ko-'; 'heston', 's-'; 'rb', 'd-'};
for q = 1:3
    f = styles{q, 1};
    y = abs(psi.(f));
    ok = isfinite(y) & y > 0;
    p = polyfit(log(Tj(ok)), log(y(ok)), 1);
    alpha.(f) = p(1);
    loglog(Tj(ok), y(ok), styles{q, 2}, 'LineWidth', 1.4);
end
H_hat = fits.rb.free(1);
set(gca, 'XScale', 'log', 'YScale', 'log'); grid on;
xlabel('T (years)'); ylabel('|\psi(T)|');
title('ATM skew term structure (BS: \psi = 0, omitted)');
legend({sprintf('Market \\alpha=%.2f', alpha.mkt), ...
        sprintf('Heston \\alpha=%.2f', alpha.heston), ...
        sprintf('rBergomi \\alpha=%.2f (H-1/2=%.2f)', ...
            alpha.rb, H_hat-0.5)}, 'Location', 'best');
exportgraphics(fig, fullfile(fig_dir, 'atm_skew.png'), 'Resolution', 300);
fits.alpha = alpha;
save(fullfile(root, 'results', 'fits.mat'), 'fits', 'iv_model');

% figure: RMSE vs H
fig = figure;
plot(fits.rb.Hs, fits.rb.rmseH, 'o-', 'LineWidth', 1.4); hold on;
[~, i_best] = min(fits.rb.rmseH);
plot(fits.rb.Hs(i_best), fits.rb.rmseH(i_best), 'rp', ...
    'MarkerSize', 14, 'MarkerFaceColor', 'r');
xlabel('H'); ylabel('in-sample IV RMSE'); grid on;
title('Rough Bergomi: calibration RMSE vs Hurst index');
exportgraphics(fig, fullfile(fig_dir, 'rmse_vs_H.png'), 'Resolution', 300);
