% market skew, smile figures and summary tables

clear;
clc;
close all;
root = fileparts(fileparts(mfilename('fullpath')));
cd(root);
addpath(genpath(root));

% load
S = load(fullfile('data', 'market.mat'));
market = S.mkt;
out_dir = fullfile('results', 'figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

% expiries
n_exp = numel(market.expiries);
is_test_exp = market.expiries < market.cfg.tSplit;
labels = string(datestr(market.expiryDates, 'dd-mmm-yyyy'));

% ATM skew
psi = zeros(n_exp, 1);
for j = 1:n_exp
    in = market.j == j;
    psi(j) = atm_skew(market.k(in), market.ivMkt(in));
end
power_fit = polyfit(log(market.expiries), log(abs(psi)), 1);
alpha = power_fit(1);
c = exp(power_fit(2));
H_implied = alpha+0.5;

fprintf('Expiry          T       psi\n');
for j = 1:n_exp
    fprintf('%s  %.4f  %+.4f\n', labels(j), market.expiries(j), psi(j));
end
fprintf(['\nPower-law fit |psi(T)| = c T^alpha:  ' ...
         'alpha = %.4f, c = %.4f\n'], alpha, c);
fprintf('Implied roughness H = alpha + 1/2 = %.3f\n', H_implied);

% smile figure
fig1 = figure('Color', 'w', 'Position', [100 100 800 520]);
hold on; box on; grid on;
cols = parula(n_exp+1);
for j = 1:n_exp
    in = market.j == j;
    if is_test_exp(j)
        ls = '--';
        set_lbl = 'test';
    else
        ls = '-';
        set_lbl = 'cal';
    end
    name = sprintf('%s (T=%.3f, %s)', labels(j), market.expiries(j), set_lbl);
    plot(market.k(in), 100*market.ivMkt(in), ls, ...
        'Color', cols(j, :), 'LineWidth', 1.6, ...
        'Marker', '.', 'MarkerSize', 12, 'DisplayName', name);
end
xline(0, ':k', 'HandleVisibility', 'off');
xlabel('log-moneyness  k = ln(K/F)');
ylabel('implied volatility (%)');
title(sprintf('SPX market implied volatility smile, %s', ...
    datestr(market.valDate, 'dd-mmm-yyyy')));
legend('Location', 'northeast');
exportgraphics(fig1, fullfile(out_dir, 'market_smile.png'), 'Resolution', 300);

% skew figure
fig2 = figure('Color', 'w', 'Position', [150 150 700 500]);
blue = [0 0.45 0.74];
orange = [0.85 0.33 0.10];
cal = ~is_test_exp;
loglog(market.expiries(cal), abs(psi(cal)), 'o', ...
    'MarkerSize', 8, 'MarkerFaceColor', blue, 'Color', blue, ...
    'DisplayName', 'calibration expiries');
hold on; grid on; box on;
loglog(market.expiries(~cal), abs(psi(~cal)), 's', ...
    'MarkerSize', 8, 'MarkerFaceColor', orange, 'Color', orange, ...
    'DisplayName', 'test expiries');
Tg = logspace(log10(min(market.expiries)*0.8), ...
    log10(max(market.expiries)*1.2), 100);
loglog(Tg, c*Tg.^alpha, 'k-', 'LineWidth', 1.4, 'DisplayName', ...
    sprintf('fit: |\\psi| = %.3f T^{%.3f}', c, alpha));
xlabel('time to expiry T (years)');
ylabel('|ATM skew|  |\psi(T)|');
title(sprintf(['SPX ATM skew term structure ' ...
               '(\\alpha = %.3f, H \\approx %.2f)'], ...
              alpha, H_implied));
legend('Location', 'northeast');
exportgraphics(fig2, fullfile(out_dir, 'market_atm_skew.png'), ...
    'Resolution', 300);

% summary table
n_options = accumarray(market.j(:), 1, [n_exp 1]);
set_name = repmat("calibration", n_exp, 1);
set_name(is_test_exp) = "test";
n_days = round(days(market.expiryDates-market.valDate));
summary = table(labels, n_days, market.expiries, market.F, ...
    market.D, market.sigATM, psi, n_options, set_name, ...
    'VariableNames', {'Expiry', 'Days', 'T', 'F', 'D', 'sigmaATM', ...
    'psiATM', 'nOptions', 'Set'});
disp(summary);
writetable(summary, fullfile('results', 'market_summary.csv'));

% cleaning counts
counts = market.cnt;
steps = ["SPXW quotes in the 7 expiries (calls + puts)"; ...
         "Rule 1: bid > 0 and spread/mid <= 30%"; ...
         "Rule 2: out-of-the-money only"; ...
         "Rule 3: -2.5 <= z <= 1.5 and 0.8 <= K/S0 <= 1.1"; ...
         "Rule 4: thin to 15 strikes per expiry"; ...
         "Rule 5: implied vol solved"];
left = [counts.start; counts.quote; counts.otm; ...
    counts.range; counts.thin; counts.final];
removed = [0; -diff(left)];
counts_table = table(steps, left, removed, 'VariableNames', ...
    {'Step', 'OptionsLeft', 'Removed'});
disp(counts_table);
writetable(counts_table, fullfile('results', 'data_cleaning_counts.csv'));

% set sizes
fprintf(['Calibration set: %d options in %d expiries;  ' ...
         'test set: %d options in %d expiries\n'], ...
    sum(market.isCal), sum(~is_test_exp), ...
    sum(~market.isCal), sum(is_test_exp));
fprintf('xi0 = v0 = %.5f (30-day ATM vol %.4f)\n', market.xi0, ...
    sqrt(market.xi0));

% save
skew = struct('T', market.expiries, 'psi', psi, 'alpha', alpha, ...
    'c', c, 'H', H_implied);
save(fullfile('results', 'market_skew.mat'), 'skew');
fprintf('Saved figures, CSV tables and results/market_skew.mat\n');
