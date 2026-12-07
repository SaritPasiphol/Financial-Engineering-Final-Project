function fit = calibrate_rb(mkt, bank, Hgrid)
% CALIBRATE_RB  Two-stage rough Bergomi calibration (grid over H, lsqnonlin over eta,rho).
%   Inputs : mkt, bank = make_rb_bank(50,20000,2026) (no H needed),
%            Hgrid default [0.03 0.05 0.08 0.11 0.15 0.20 0.30]
%   Output : fit struct: H, eta, rho, rmse, time, Hs, rmseH, thetaH, atEdge
%   Example: fit = calibrate_rb(mkt, make_rb_bank(50,20000,2026));
if nargin < 3 || isempty(Hgrid), Hgrid = [0.03 0.05 0.08 0.11 0.15 0.20 0.30]; end
starts = {[1.5 -0.7], [2.5 -0.9], [1.0 -0.5]};
lb = [0.1 -0.999];  ub = [5 0];
tTot = 0;
Hs = [];  rm = [];  th = [];

    function runH(H)
        b = bank;  b.H = H;
        b.X1 = rb_cov(H, b.N) * b.Z;               % once per H
        [t, r, inf] = calibrate('rb', mkt, starts, lb, ub, b);
        tTot = tTot + inf.time;
        Hs(end+1) = H;  rm(end+1) = r;  th(end+1,:) = t(:).';
        fprintf('>>> H = %.3f  RMSE = %.5f  (eta=%.3f rho=%.3f)\n', H, r, t(1), t(2));
    end

for H = Hgrid, runH(H); end                     % stage 1: coarse grid

[~, ib] = min(rm);  Hb = Hs(ib);                % stage 2: refine +-0.04, step 0.01
for H = max(0.01, Hb-0.04) : 0.01 : min(0.5, Hb+0.04)
    if all(abs(Hs - H) > 1e-9), runH(H); end
end

[Hs, o] = sort(Hs);  rm = rm(o);  th = th(o,:);
[rbest, ib] = min(rm);
fit.H = Hs(ib);  fit.eta = th(ib,1);  fit.rho = th(ib,2);
fit.rmse = rbest;  fit.time = tTot;
fit.Hs = Hs;  fit.rmseH = rm;  fit.thetaH = th;
fit.atEdge = (ib == 1) || (ib == numel(Hs)) || abs(fit.rho) > 0.998;
end