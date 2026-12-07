% RUN_CALIBRATION  Fit BS, Heston, rough Bergomi on the calibration set.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root));  rng(2026);
S = load(fullfile(root,'data','market.mat'));  mkt = S.mkt;
xi0 = mkt.xi0;
if ~exist(fullfile(root,'results'),'dir'), mkdir(fullfile(root,'results')); end

% ---------- Black-Scholes ----------
[s, r, inf] = calibrate('bs', mkt, {0.2}, 0.01, 1, []);
fits.bs = struct('free', s, 'full', s, 'rmseCal', r, 'time', inf.time, 'nParam', 1);

% ---------- Heston (Monte Carlo): free (kappa, theta, delta, rho), v0 = xi0 ----------
hbank = struct('M', 20000, 'N', 50, 'seed', 2026);   % same size as the rB calibration bank
x0H = {[2 xi0 0.5 -0.7], [5 0.04 1 -0.8], [1 0.06 0.3 -0.5], ...
    [10 0.03 2 -0.9], [0.5 0.05 0.8 -0.3]};
lbH = [0.1 0.001 0.05 -0.999];   ubH = [20 1 5 0.999];
[t, r, inf] = calibrate('heston', mkt, x0H, lbH, ubH, hbank);   % hbank replaces []
fits.heston = struct('free', t, 'full', [xi0 t(:).'], 'rmseCal', r, ...
    'time', inf.time, 'nParam', 4, 'feller', 2*t(1)*t(2) >= t(3)^2, ...
    'atBound', any(abs(t(:)-lbH(:))<1e-6 | abs(t(:)-ubH(:))<1e-6), ...
    'mc', hbank);

% ---------- Rough Bergomi: two-stage ----------
bank = make_rb_bank(50, 20000, 2026);
fit = calibrate_rb(mkt, bank);
fits.rb = struct('free', [fit.H fit.eta fit.rho], 'full', [xi0 fit.H fit.eta fit.rho], ...
    'rmseCal', fit.rmse, 'time', fit.time, 'nParam', 3, 'atEdge', fit.atEdge, ...
    'Hs', fit.Hs, 'rmseH', fit.rmseH);

save(fullfile(root,'results','fits.mat'), 'fits');
fprintf('\nBS %.4f | Heston %.4f | rB %.4f (in-sample, N=50, M=20k)\n', ...
    fits.bs.rmseCal, fits.heston.rmseCal, fits.rb.rmseCal);