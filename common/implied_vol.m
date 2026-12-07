function iv = implied_vol(P, F, D, T, K, is_call)
% bs implied vol, NaN if no solution

% inputs to columns
P = P(:);
n = numel(P);
K = K(:);
is_call = logical(is_call(:));
if isscalar(is_call)
    is_call = repmat(is_call, size(K));
end
if isscalar(F)
    F = repmat(F, size(P));
end
if isscalar(D)
    D = repmat(D, size(P));
end
if isscalar(T)
    T = repmat(T, size(P));
end

% bracket
vol_low = 1e-4;
vol_high = 5;
opts = optimset('TolX', 1e-8);

iv = nan(n, 1);
for i = 1:n
    if ~isfinite(P(i))
        continue
    end

    % no-arbitrage bounds
    if is_call(i)
        lb = D(i)*max(F(i)-K(i), 0);
        ub = D(i)*F(i);
    else
        lb = D(i)*max(K(i)-F(i), 0);
        ub = D(i)*K(i);
    end
    if ~(P(i) > lb && P(i) < ub)
        continue
    end

    % solve
    price_error = @(sigma) ...
        bs_price(sigma, F(i), D(i), T(i), K(i), is_call(i))-P(i);
    try
        iv(i) = fzero(price_error, [vol_low, vol_high], opts);
    catch
        iv(i) = NaN;
        warning(['[implied_vol:warning] implied_vol cant find ' ...
                 'solution for index %d'], i)
    end
end
end
