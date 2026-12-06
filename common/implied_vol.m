function iv = implied_vol(P, F, D, T, K, isCall)
% BS implied volatility of European option prices.
%
% INPUTS
% P: option prices, column vector.
% F: forward price. Scalar, or vector like P.
% D: discount factor. Scalar, or vector like P.
% T: time to maturity. Scalar, or vector like P.
% K: strikes, column vector like P.
% isCall: true = call, false = put.
%
% OUTPUT
% iv: implied vol, column vector like P. NaN where the price is outside the no-arbitrage bounds or no root exists in the search bracket [1e-4, 5].

P = P(:);
n = numel(P);
K = K(:);
isCall = logical(isCall(:));
if isscalar(isCall)
    isCall = repmat(isCall, size(K));
end

if isscalar(F), F = repmat(F, size(P)); end
if isscalar(D), D = repmat(D, size(P)); end
if isscalar(T), T = repmat(T, size(P)); end

volLow  = 1e-4;
volHigh = 5;
opts = optimset('TolX', 1e-8);

iv = nan(n, 1);
for i = 1:n
    if ~isfinite(P(i))
        continue
    end
    % no-arbitrage from 3.1
    if isCall(i)
        lb = D(i) * max(F(i) - K(i), 0);
        ub = D(i) * F(i);
    else
        lb = D(i) * max(K(i) - F(i), 0);
        ub = D(i) * K(i);
    end
    if ~(P(i) > lb && P(i) < ub)
        continue
    end

    priceError = @(sigma) bs_price(sigma, F(i), D(i), T(i), K(i), isCall(i)) - P(i);

    try
        iv(i) = fzero(priceError, [volLow, volHigh], opts);
    catch
        iv(i) = NaN;
        warning('[implied_vol:warning] implied_vol cant find solution for index %d', i)
    end
end
end
