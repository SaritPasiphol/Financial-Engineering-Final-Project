function res = iv_residuals(model, Theta, mkt, idx, rbBank)
% IV_RESIDUALS  sigma_model - sigma_mkt for options in idx; NaN -> penalty 0.05.
%   Inputs : model 'bs'|'heston'|'rb', Theta free params (see model_iv),
%            mkt market struct, idx logical mask, rbBank (rb only, else [])
%   Output : res column vector, length nnz(idx)
%   Example: r = iv_residuals('heston', [2 0.04 0.5 -0.7], mkt, mkt.isCal, []);
    if nargin < 5, rbBank = []; end
    PENALTY = 0.05;
    if ~islogical(idx)
        tmp = false(size(mkt.T)); tmp(idx) = true; idx = tmp;
    end
    ivm = model_iv(model, Theta, mkt, idx, rbBank);
    res = ivm - mkt.ivMkt(idx(:));
    res(isnan(res)) = PENALTY;
end