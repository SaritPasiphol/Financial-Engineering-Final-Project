% check rb calibration recovers H, eta, rho

addpath(genpath(fileparts(fileparts(mfilename('fullpath')))));
S = load('market.mat');
market = S.mkt;

% true params
Hs = 0.1;
etas = 1.9;
rhos = -0.9;

% synthetic market iv
bank_true = make_rb_bank(50, 200000, 777);
syn_market = market;
syn_market.ivMkt = nan(size(market.T));
syn_market.ivMkt(market.isCal) = model_iv('rb', ...
    [Hs etas rhos], market, market.isCal, bank_true);

% replace NaNs
n_nan = nnz(isnan(syn_market.ivMkt) & market.isCal);
syn_market.ivMkt(isnan(syn_market.ivMkt)) = 0.2;

% calibrate
bank = make_rb_bank(50, 20000, 2026);
fit = calibrate_rb(syn_market, bank);

% compare
ok_h = abs(fit.H-Hs) <= 0.02+1e-9;
ok_eta = abs(fit.eta-etas)/etas <= 0.10;
ok_rho = abs(fit.rho-rhos)/abs(rhos) <= 0.10;
ok = ok_h && ok_eta && ok_rho;

% report
msg = {'FAIL', 'PASS'};
fprintf('\nH      RMSE\n');
fprintf('%.3f  %.5f\n', [fit.Hs; fit.rmseH]);
fprintf('NaN synthetic IVs replaced: %d\n', n_nan);
fprintf(['check8_recovery_rb: H = %.3f, eta = %.2f, ' ...
         'rho = %.2f, target 0.10/1.9/-0.9, %s\n'], ...
        fit.H, fit.eta, fit.rho, msg{ok+1});
