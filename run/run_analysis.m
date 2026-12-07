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

% models
models = {'bs', 'heston', 'rb'};
names = {'BS', 'Heston', 'rBergomi'};
bank_rb = make_rb_bank(100, 200000, 4242, fits.rb.free(1));
bank_h = struct('M', 200000, 'N', 200, 'seed', 4242);
banks = struct('bs', [], 'heston', bank_h, 'rb', bank_rb);
is_cal = market.isCal(:);
all_opt = true(size(is_cal));

% repricing, NaN -> 0.05
iv_model = struct();
for q = 1:3
    m = models{q};
    iv_model.(m) = model_iv(m, fits.(m).free, market, all_opt, banks.(m));
    res = iv_model.(m)-market.ivMkt;
    res(isnan(res)) = 0.05;
    fits.(m).rmseIn = sqrt(mean(res(is_cal).^2));
    fits.(m).rmseOut = sqrt(mean(res(~is_cal).^2));
    fits.(m).nanFrac = mean(isnan(iv_model.(m)));
end

% comparison table
col = @(fld) cellfun(@(m) fits.(m).(fld), models)';
theta = cellfun(@(m) string(mat2str(fits.(m).full, 4)), models)';
T = table(string(names)', col('nParam'), theta, col('rmseIn'), ...
    col('rmseOut'), col('time'), col('nanFrac'), 'VariableNames', ...
    {'Model', 'nParams', 'Theta', 'RMSE_in', 'RMSE_out', 'Time_s', ...
    'NaNfrac'});
disp(T);
writetable(T, fullfile(root, 'results', 'table_comparison.csv'));

% smile panels, model iv and ATM skew per expiry
n_exp = numel(market.expiries);
psi = nan(n_exp, 3);
fig = figure('Position', [50 50 1400 700]);
theme(fig, 'light');
tiledlayout(2, ceil(n_exp/2), 'TileSpacing', 'compact');
for j = 1:n_exp
    sel = market.j == j;
    k = market.k(sel);
    nexttile; hold on; grid on;
    plot(k, market.ivMkt(sel), 'ko', 'MarkerSize', 4);
    for q = 1:3
        plot(k, iv_model.(models{q})(sel), '-', 'LineWidth', 1.5);
    end
    title(sprintf('%d d', round(market.expiries(j)*365)));
    psi(j, 1) = atm_skew(k, market.ivMkt(sel));
    psi(j, 2) = atm_skew(k, iv_model.heston(sel));
    psi(j, 3) = atm_skew(k, iv_model.rb(sel));
end
legend(['market', names], 'Location', 'best');
exportgraphics(fig, fullfile(fig_dir, 'smile_panels.png'), ...
    'Resolution', 300);

% skew term structure, |psi| ~ T^alpha
Te = market.expiries(:);
alpha = zeros(1, 3);
fig = figure;
theme(fig, 'light');
for q = 1:3
    y = abs(psi(:, q));
    ok = isfinite(y) & y > 0;
    p = polyfit(log(Te(ok)), log(y(ok)), 1);
    alpha(q) = p(1);
    loglog(Te(ok), y(ok), 'o-');
    hold on;
end
grid on; xlabel('T'); ylabel('|\psi|'); title('ATM skew');
legend(compose('%s %.2f', ["market"; "Heston"; "rBergomi"], alpha'));
exportgraphics(fig, fullfile(fig_dir, 'atm_skew.png'), 'Resolution', 300);
fits.alpha = struct('mkt', alpha(1), 'heston', alpha(2), 'rb', alpha(3));
save(fullfile(root, 'results', 'fits.mat'), 'fits', 'iv_model');

% rmse vs H
fig = figure;
theme(fig, 'light');
[~, i_best] = min(fits.rb.rmseH);
plot(fits.rb.Hs, fits.rb.rmseH, 'o-'); hold on; grid on;
plot(fits.rb.Hs(i_best), fits.rb.rmseH(i_best), 'rp', 'MarkerSize', 14);
xlabel('H'); ylabel('RMSE'); title('rBergomi RMSE vs H');
exportgraphics(fig, fullfile(fig_dir, 'rmse_vs_H.png'), 'Resolution', 300);
