function err = iv_error(model, x, market, idx)
% model iv - market iv

idx = logical(idx(:));
err = nan(length(market.K), 1);

% per expiry
for j = unique(market.j(idx))'
    sel = idx & (market.j(:) == j);
    T = market.expiries(j);
    F = market.F(j);
    D = market.D(j);
    K = market.K(sel);
    is_call = market.isCall(sel);

    if strcmp(model, 'bs')
        P = bs_price(x(1), F, D, T, K, is_call);
    else
        P = heston_price([market.xi0, x(:)'], F, D, T, K, is_call);
    end
    err(sel) = implied_vol(P, F, D, T, K, is_call)-market.ivMkt(sel);
end

% NaN -> penalty
err = err(idx);
err(isnan(err)) = 0.05;
end
