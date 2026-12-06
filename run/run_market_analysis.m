% RUN_MARKET_ANALYSIS  Member A market analytics (tasks A9-A11).
%   Needs data/market.mat (run run/make_market.m first).
%   Produces:
%     results/figures/market_smile.png      market IV smile, one line per expiry
%     results/figures/market_atm_skew.png   |psi(T)| on log-log axes + fitted slope
%     results/market_summary.csv            per-expiry data summary table
%     results/data_cleaning_counts.csv      how many quotes each cleaning rule removed
%     results/market_skew.mat               psi, alpha, c (for Members C and D)
clear; clc; close all;
root = fileparts(fileparts(mfilename('fullpath')));
cd(root); addpath(genpath(root));
load(fullfile('data','market.mat'), 'mkt');
outDir = fullfile('results','figures');
if ~exist(outDir, 'dir'), mkdir(outDir); end

nE      = numel(mkt.expiries);
isTestE = mkt.expiries < mkt.cfg.tSplit;      % test expiries (short end)
labels  = string(datestr(mkt.expiryDates, 'dd-mmm-yyyy'));

%% 1. Market ATM skew per expiry and power-law fit  ln|psi| = ln c + alpha ln T
psi = zeros(nE,1);
for j = 1:nE
    in = mkt.j == j;
    psi(j) = atm_skew(mkt.k(in), mkt.ivMkt(in));
end
pfit  = polyfit(log(mkt.expiries), log(abs(psi)), 1);
alpha = pfit(1);
c     = exp(pfit(2));
Himp  = alpha + 0.5;                          % rough Bergomi: alpha = H - 1/2

fprintf('Expiry          T       psi\n');
for j = 1:nE
    fprintf('%s  %.4f  %+.4f\n', labels(j), mkt.expiries(j), psi(j));
end
fprintf('\nPower-law fit |psi(T)| = c T^alpha:  alpha = %.4f, c = %.4f\n', alpha, c);
fprintf('Implied roughness H = alpha + 1/2 = %.3f\n', Himp);

%% 2. Figure (i): market smile, IV vs k, one line per expiry, test expiries dashed
fig1 = figure('Color','w','Position',[100 100 800 520]);
hold on; box on; grid on;
cols = parula(nE+1);
for j = 1:nE
    in = mkt.j == j;
    if isTestE(j), ls = '--'; else, ls = '-'; end
    plot(mkt.k(in), 100*mkt.ivMkt(in), ls, 'Color', cols(j,:), 'LineWidth', 1.6, ...
        'Marker', '.', 'MarkerSize', 12, ...
        'DisplayName', sprintf('%s (T=%.3f, %s)', labels(j), mkt.expiries(j), ...
                               ternary(isTestE(j), 'test', 'cal')));
end
xline(0, ':k', 'HandleVisibility', 'off');
xlabel('log-moneyness  k = ln(K/F)');
ylabel('implied volatility (%)');
title(sprintf('SPX market implied volatility smile, %s', datestr(mkt.valDate, 'dd-mmm-yyyy')));
legend('Location','northeast');
exportgraphics(fig1, fullfile(outDir,'market_smile.png'), 'Resolution', 300);

%% 3. Figure (ii): |psi(T)| on log-log axes with fitted power law
fig2 = figure('Color','w','Position',[150 150 700 500]);
loglog(mkt.expiries(~isTestE), abs(psi(~isTestE)), 'o', 'MarkerSize', 8, ...
       'MarkerFaceColor', [0 0.45 0.74], 'Color', [0 0.45 0.74], 'DisplayName', 'calibration expiries');
hold on; grid on; box on;
loglog(mkt.expiries(isTestE), abs(psi(isTestE)), 's', 'MarkerSize', 8, ...
       'MarkerFaceColor', [0.85 0.33 0.10], 'Color', [0.85 0.33 0.10], 'DisplayName', 'test expiries');
Tg = logspace(log10(min(mkt.expiries)*0.8), log10(max(mkt.expiries)*1.2), 100);
loglog(Tg, c*Tg.^alpha, 'k-', 'LineWidth', 1.4, ...
       'DisplayName', sprintf('fit: |\\psi| = %.3f T^{%.3f}', c, alpha));
xlabel('time to expiry T (years)');
ylabel('|ATM skew|  |\psi(T)|');
title(sprintf('SPX ATM skew term structure (\\alpha = %.3f, H \\approx %.2f)', alpha, Himp));
legend('Location','northeast');
exportgraphics(fig2, fullfile(outDir,'market_atm_skew.png'), 'Resolution', 300);

%% 4. Data summary table (one row per expiry)
nOpt = accumarray(mkt.j(:), 1, [nE 1]);
Set  = repmat("calibration", nE, 1);  Set(isTestE) = "test";
summary = table(labels, round(days(mkt.expiryDates - mkt.valDate)), mkt.expiries, ...
                mkt.F, mkt.D, mkt.sigATM, psi, nOpt, Set, ...
    'VariableNames', {'Expiry','Days','T','F','D','sigmaATM','psiATM','nOptions','Set'});
disp(summary);
writetable(summary, fullfile('results','market_summary.csv'));

%% 5. Cleaning counts (for the report's Data section)
cnt   = mkt.cnt;
steps = ["SPXW quotes in the 7 expiries (calls + puts)"; ...
         "Rule 1: bid > 0 and spread/mid <= 30%"; ...
         "Rule 2: out-of-the-money only"; ...
         "Rule 3: -2.5 <= z <= 1.5 and 0.8 <= K/S0 <= 1.1"; ...
         "Rule 4: thin to 15 strikes per expiry"; ...
         "Rule 5: implied vol solved"];
left  = [cnt.start; cnt.quote; cnt.otm; cnt.range; cnt.thin; cnt.final];
removed = [0; -diff(left)];
counts = table(steps, left, removed, 'VariableNames', {'Step','OptionsLeft','Removed'});
disp(counts);
writetable(counts, fullfile('results','data_cleaning_counts.csv'));

fprintf('Calibration set: %d options in %d expiries;  test set: %d options in %d expiries\n', ...
    sum(mkt.isCal), sum(~isTestE), sum(~mkt.isCal), sum(isTestE));
fprintf('xi0 = v0 = %.5f (30-day ATM vol %.4f)\n', mkt.xi0, sqrt(mkt.xi0));

%% 6. Save for Members C and D
skew = struct('T', mkt.expiries, 'psi', psi, 'alpha', alpha, 'c', c, 'H', Himp);
save(fullfile('results','market_skew.mat'), 'skew');
fprintf('Saved figures, CSV tables and results/market_skew.mat\n');

function out = ternary(cond, a, b)
% Small helper: returns a if cond is true, otherwise b.
if cond, out = a; else, out = b; end
end
