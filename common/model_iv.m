function iv = model_iv(model, theta, market, idx, bank)
% model iv for options in idx
% theta: bs sigma, heston 4 params, rb 2 or 3 params
% bank: heston mc settings (M, N, seed) or rb random numbers

% inputs
if ~islogical(idx)
    tmp = false(size(market.T));
    tmp(idx) = true;
    idx = tmp;
end
idx = idx(:);
out = nan(numel(market.T), 1);
theta = theta(:)';

% default heston mc settings
if strcmp(model, 'heston') && isempty(bank)
    bank = struct('M', 20000, 'N', 50, 'seed', 2026);
end

% rb params, H free or fixed
if strcmp(model, 'rb')
    if numel(theta) == 3
        H = theta(1);
        eta = theta(2);
        rho = theta(3);
        X1 = rb_cov(H, bank.N)*bank.Z;
    else
        H = bank.H;
        eta = theta(1);
        rho = theta(2);
        X1 = bank.X1;
    end
    theta_rb = [market.xi0, H, eta, rho];
end

% price and invert per expiry
for j = unique(market.j(idx))'
    sel = idx & (market.j == j);
    F = market.F(j);
    D = market.D(j);
    T = market.expiries(j);
    K = market.K(sel);
    is_call = market.isCall(sel);

    switch model
        case 'bs'
            P = bs_price(theta(1), F, D, T, K, is_call);
        case 'heston'
            % same random numbers on every call
            rng_prev = rng;
            rng(bank.seed);
            theta_h = [market.xi0, theta];
            P = heston_price(theta_h, F, D, T, K, is_call, bank.M, bank.N);
            rng(rng_prev);
        case 'rb'
            P = rb_price(theta_rb, F, D, T, K, is_call, X1, bank.Zperp);
        otherwise
            error('Unknown model: %s', model);
    end
    out(sel) = implied_vol(P(:), F, D, T, K, is_call);
end
iv = out(idx);
end
