function res = iv_residuals(model, theta, market, idx, rb_bank)
% model iv - market iv, NaN -> 0.05

% inputs
if nargin < 5
    rb_bank = [];
end
penalty = 0.05;
if ~islogical(idx)
    tmp = false(size(market.T));
    tmp(idx) = true;
    idx = tmp;
end

% residuals
iv_model = model_iv(model, theta, market, idx, rb_bank);
res = iv_model-market.ivMkt(idx(:));
res(isnan(res)) = penalty;
end
