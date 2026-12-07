% market smile, ATM skew, summary tables

clear;
clc;
close all;
root = fileparts(fileparts(mfilename('fullpath')));
cd(root);
addpath(genpath(root));

% load
S = load(fullfile('data', 'market.mat'));
market = S.mkt;
fig_dir = fullfile('results', 'figures');
if ~exist(fig_dir, 'dir')
    mkdir(fig_dir);
end
n_exp = numel(market.expiries);
Te = market.expiries;
is_test = Te < market.cfg.tSplit;
labels = string(datestr(market.expiryDates, 'dd-mmm-yyyy'));

% ATM skew, |psi| = c T^alpha
psi = zeros(n_exp, 1);
for j = 1:n_exp
    in = market.j == j;
    psi(j) = atm_skew(market.k(in), market.ivMkt(in));
end
p = polyfit(log(Te), log(abs(psi)), 1);
alpha = p(1);
c = exp(p(2));
fprintf('alpha = %.4f, c = %.4f, H = %.3f\n', alpha, c, alpha+0.5);

% smile figure, test expiries dashed
fig = figure('Position', [100 100 800 520]);
theme(fig, 'light');
hold on; grid on;
cols = parula(n_exp+1);
ls = {'-', '--'};
for j = 1:n_exp
    in = market.j == j;
    plot(market.k(in), 100*market.ivMkt(in), ls{is_test(j)+1}, ...
        'Color', cols(j, :), 'Marker', '.', 'DisplayName', labels(j));
end
xlabel('k = ln(K/F)'); ylabel('iv (%)'); title('SPX smile');
legend;
exportgraphics(fig, fullfile(fig_dir, 'market_smile.png'), ...
    'Resolution', 300);

% skew figure
fig = figure;
theme(fig, 'light');
loglog(Te(~is_test), abs(psi(~is_test)), 'o', ...
    Te(is_test), abs(psi(is_test)), 's');
hold on; grid on;
Tg = logspace(log10(min(Te)), log10(max(Te)), 100);
loglog(Tg, c*Tg.^alpha, 'k-');
xlabel('T'); ylabel('|\psi|');
title(sprintf('ATM skew, \\alpha = %.3f', alpha));
legend('cal', 'test', 'fit');
exportgraphics(fig, fullfile(fig_dir, 'market_atm_skew.png'), ...
    'Resolution', 300);

% summary table
n_days = round(Te*365);
n_opt = accumarray(market.j(:), 1);
set_name = repmat("cal", n_exp, 1);
set_name(is_test) = "test";
summary = table(labels, n_days, Te, market.F, market.D, ...
    market.sigATM, psi, n_opt, set_name, 'VariableNames', ...
    {'Expiry', 'Days', 'T', 'F', 'D', 'sigmaATM', 'psiATM', ...
    'nOptions', 'Set'});
disp(summary);
writetable(summary, fullfile('results', 'market_summary.csv'));

% cleaning counts
cnt = market.cnt;
step = ["start"; "spread"; "otm"; "range"; "thin"; "iv"];
left = [cnt.start; cnt.quote; cnt.otm; cnt.range; cnt.thin; cnt.final];
counts_table = table(step, left, [0; -diff(left)], ...
    'VariableNames', {'Step', 'OptionsLeft', 'Removed'});
disp(counts_table);
writetable(counts_table, ...
    fullfile('results', 'data_cleaning_counts.csv'));
