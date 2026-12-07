% RUN_ANALYSIS  Final re-pricing, comparison table, figures.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root));  rng(2026);
S = load(fullfile(root,'data','market.mat'));  mkt = S.mkt;
load(fullfile(root,'results','fits.mat'), 'fits');
figDir = fullfile(root,'results','figures');
if ~exist(figDir,'dir'), mkdir(figDir); end

nOpt = numel(mkt.T);  all = true(nOpt,1);
cal  = logical(mkt.isCal(:));  tst = ~cal;

% ---------- D6: final re-pricing ----------
% Fresh bank, N=100, M=200,000 (about 400 MB; use M=100000 if memory is tight)
bankF = make_rb_bank(100, 200000, 4242, fits.rb.free(1));
models = {'bs','heston','rb'};
names  = {'Black-Scholes','Heston','Rough Bergomi'};
hbankF = struct('M', 200000, 'N', 200, 'seed', 4242);
bankOf = struct('bs',[],'heston',hbankF,'rb',bankF);
% rB final: use the 3-parameter form with H free so X1 is rebuilt on N=100
thetaOf = struct('bs', fits.bs.free, 'heston', fits.heston.free, 'rb', fits.rb.free);

rmseF = @(m, idx) sqrt(mean(iv_residuals(m, thetaOf.(m), mkt, idx, bankOf.(m)).^2));
ivMod = struct();
for q = 1:3
    m = models{q};
    ivMod.(m) = model_iv(m, thetaOf.(m), mkt, all, bankOf.(m));
    fits.(m).rmseIn  = rmseF(m, cal);
    fits.(m).rmseOut = rmseF(m, tst);
    fits.(m).nanFrac = mean(isnan(ivMod.(m)));
end

% ---------- D7: comparison table ----------
T = table('Size',[3 7], 'VariableTypes', ...
    {'string','double','string','double','double','double','double'}, ...
    'VariableNames', {'Model','nParams','Theta','RMSE_in','RMSE_out','Time_s','NaNfrac'});
for q = 1:3
    m = models{q};
    T.Model(q) = names{q};  T.nParams(q) = fits.(m).nParam;
    T.Theta(q) = mat2str(fits.(m).full, 4);
    T.RMSE_in(q) = fits.(m).rmseIn;  T.RMSE_out(q) = fits.(m).rmseOut;
    T.Time_s(q) = fits.(m).time;     T.NaNfrac(q) = fits.(m).nanFrac;
end
disp(T);
writetable(T, fullfile(root,'results','table_comparison.csv'));
save(fullfile(root,'results','fits.mat'), 'fits', 'ivMod');

% ---------- D8(i): smile panels ----------
nE = numel(mkt.expiries);
fig = figure('Position',[50 50 1400 700]);
tl = tiledlayout(2, ceil(nE/2), 'TileSpacing','compact');
cols = struct('bs',[0.5 0.5 0.5], 'heston',[0 0.45 0.74], 'rb',[0.85 0.33 0.1]);
for j = 1:nE
    nexttile; hold on; sel = mkt.j == j;
    k = log(mkt.K(sel) / mkt.F(j));
    plot(k, mkt.ivMkt(sel), 'ko', 'MarkerFaceColor','k', 'MarkerSize',4);
    for q = 1:3
        plot(k, ivMod.(models{q})(sel), '-', 'Color', cols.(models{q}), 'LineWidth',1.5);
    end
    ttl = sprintf('T = %.3f (%d d)', mkt.expiries(j), round(mkt.expiries(j)*365));
    if ~mkt.isCal(find(sel,1)), ttl = [ttl ' - test']; end
    title(ttl); xlabel('k = ln(K/F)'); ylabel('implied vol'); grid on;
    if j == 1, legend({'Market','BS','Heston','rBergomi'},'Location','best'); end
end
exportgraphics(fig, fullfile(figDir,'smile_panels.png'), 'Resolution', 300);

% ---------- D8(ii): ATM skew term structure ----------
psi = struct('mkt',nan(nE,1), 'heston',nan(nE,1), 'rb',nan(nE,1));
for j = 1:nE
    sel = mkt.j == j;  k = log(mkt.K(sel)/mkt.F(j));
    psi.mkt(j) = atm_skew(k, mkt.ivMkt(sel));
    for m = {'heston','rb'}
        v = ivMod.(m{1})(sel);  ok = ~isnan(v);
        psi.(m{1})(j) = atm_skew(k(ok), v(ok));
    end
end
Tj = mkt.expiries(:);
alpha = struct();
fig = figure; hold on;
styl = {'mkt','ko-'; 'heston','s-'; 'rb','d-'};
for q = 1:3
    f = styl{q,1};  y = abs(psi.(f));  ok = isfinite(y) & y > 0;
    p = polyfit(log(Tj(ok)), log(y(ok)), 1);  alpha.(f) = p(1);
    loglog(Tj(ok), y(ok), styl{q,2}, 'LineWidth',1.4);
end
Hhat = fits.rb.free(1);
set(gca,'XScale','log','YScale','log'); grid on;
xlabel('T (years)'); ylabel('|\psi(T)|');
title('ATM skew term structure (BS: \psi = 0, omitted)');
legend({sprintf('Market \\alpha=%.2f', alpha.mkt), ...
        sprintf('Heston \\alpha=%.2f', alpha.heston), ...
        sprintf('rBergomi \\alpha=%.2f (H-1/2=%.2f)', alpha.rb, Hhat-0.5)}, 'Location','best');
exportgraphics(fig, fullfile(figDir,'atm_skew.png'), 'Resolution', 300);
fits.alpha = alpha;  save(fullfile(root,'results','fits.mat'), 'fits', 'ivMod');

% ---------- D8(iii): RMSE vs H ----------
fig = figure;
plot(fits.rb.Hs, fits.rb.rmseH, 'o-', 'LineWidth',1.4); hold on;
[~, ib] = min(fits.rb.rmseH);
plot(fits.rb.Hs(ib), fits.rb.rmseH(ib), 'rp', 'MarkerSize',14, 'MarkerFaceColor','r');
xlabel('H'); ylabel('in-sample IV RMSE'); grid on;
title('Rough Bergomi: calibration RMSE vs Hurst index');
exportgraphics(fig, fullfile(figDir,'rmse_vs_H.png'), 'Resolution', 300);