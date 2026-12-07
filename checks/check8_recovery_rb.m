% CHECK 8 (D4): rough Bergomi recovery test
addpath(genpath(fileparts(fileparts(mfilename('fullpath')))));
S = load('market.mat'); mkt = S.mkt;
Hs = 0.1; etas = 1.9; rhos = -0.9;

bankTrue = make_rb_bank(50, 200000, 777);   % bigger, independent truth bank
mkt_syn = mkt;                               % copy ALL fields (T, K, j, F, D, isCal, xi0...)
mkt_syn.ivMkt = nan(size(mkt.T));
mkt_syn.ivMkt(mkt.isCal) = model_iv('rb', [Hs etas rhos], mkt, mkt.isCal, bankTrue);
nNaN = nnz(isnan(mkt_syn.ivMkt) & mkt.isCal);                 % count before replacing
mkt_syn.ivMkt(isnan(mkt_syn.ivMkt)) = 0.2;                     % safety for far-OTM NaNs

bank = make_rb_bank(50, 20000, 2026);
fit = calibrate_rb(mkt_syn, bank);

okH   = abs(fit.H - Hs) <= 0.02 + 1e-9;
okEta = abs(fit.eta - etas)/etas <= 0.10;
okRho = abs(fit.rho - rhos)/abs(rhos) <= 0.10;
fprintf('\nH      RMSE\n'); fprintf('%.3f  %.5f\n', [fit.Hs; fit.rmseH]);
fprintf('NaN synthetic IVs replaced: %d\n', nNaN);
fprintf('check8 recovery rB: H=%.3f eta=%.2f rho=%.2f | target 0.10/1.9/-0.9 | %s\n', ...
    fit.H, fit.eta, fit.rho, ternary(okH&&okEta&&okRho,'PASS','FAIL'));
function o = ternary(c,a,b), if c, o=a; else, o=b; end, end