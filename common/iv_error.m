function err = iv_error(model, x, mkt, idx)
% model implied vol - market implied vol for option
% currently using lsqnonlin to calibrate until Pakpim's code is ready
% input
% model = 'bs' or 'heston'
% x = model params
% mkt = market struct from teakteak
% idx = logical vector of options to use
% output
% err = vector of implied vol errors

idx = logical(idx(:));
err = nan(length(mkt.K), 1);

for j = unique(mkt.j(idx))'
    sel = idx & (mkt.j(:) == j);
    T = mkt.expiries(j);
    F = mkt.F(j);
    D = mkt.D(j);
    K = mkt.K(sel);
    isCall = mkt.isCall(sel);

    if(strcmp(model, 'bs'))
        P = bs_price(x(1), F, D, T, K, isCall);
    else
        P = heston_mc([mkt.xi0, x(:)'], F, D, T, K, isCall);
        % P = heston_price([mkt.xi0, x(:)'], F, D, T, K, isCall);
    end
    err(sel) = implied_vol(P, F, D, T, K, isCall) - mkt.ivMkt(sel);
end

err = err(idx);
err(isnan(err)) = 0.05;
end