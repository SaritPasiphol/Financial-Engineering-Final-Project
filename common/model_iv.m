function iv = model_iv(model, Theta, mkt, idx, bank)
% MODEL_IV  Model implied vols for the options selected by idx.
%   Inputs : model 'bs' | 'heston' | 'rb'
%            Theta free parameters:
%               bs     : sigma
%               heston : [kappa theta delta rho]      (v0 = mkt.xi0 inserted here)
%               rb     : [eta rho]  (uses bank.H, bank.X1)  or  [H eta rho]
%            mkt   market struct; idx logical mask (or indices) of options
%            bank  rough Bergomi random-number bank (only for 'rb')
%   Output : iv    vector, length nnz(idx), NaN where inversion fails
%   Example: iv = model_iv('bs', 0.2, mkt, mkt.isCal, []);
    if ~islogical(idx)
        tmp = false(size(mkt.T)); tmp(idx) = true; idx = tmp;
    end
    idx = idx(:);
    out = nan(numel(mkt.T), 1);
    Theta = Theta(:).';

    if strcmp(model,'heston') && isempty(bank)
        bank = struct('M', 20000, 'N', 50, 'seed', 2026);   % default calibration settings
    end
    
    for jj = unique(mkt.j(idx)).'
        sel = idx & (mkt.j == jj);
        F = mkt.F(jj);  D = mkt.D(jj);  T = mkt.expiries(jj);
        K = mkt.K(sel); c = mkt.isCall(sel);
    
        switch model
            case 'bs'
                P = bs_price(Theta(1), F, D, T, K, c);
            case 'heston'
                sPrev = rng;                    % save the global RNG state
                rng(bank.seed);                 % same random numbers on every call
                P = heston_mc([mkt.xi0, Theta], F, D, T, K, c, bank.M, bank.N);
                rng(sPrev);                     % restore, so other code is unaffected
            case 'rb'
                if numel(Theta) == 3          % H free: build X1 here
                    H = Theta(1); eta = Theta(2); rho = Theta(3);
                    X1 = rb_cov(H, bank.N) * bank.Z;
                else                           % H fixed: reuse precomputed X1
                    H = bank.H;   eta = Theta(1); rho = Theta(2);
                    X1 = bank.X1;
                end
                P = rb_price([mkt.xi0, H, eta, rho], F, D, T, K, c, X1, bank.Zperp);
            otherwise
                error('Unknown model: %s', model);
        end
        out(sel) = implied_vol(P(:), F, D, T, K, c);
    end
    iv = out(idx);
end