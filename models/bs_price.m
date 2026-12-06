function P = bs_price(sigma, F, D, T, K, isCall)
% BS price of euro calls and puts, in forward form.
%
% INPUTS
% sigma: volatility. Scalar or column vector with same length as K
% F: forward price. Scalar.
% D: discount factor. Scalar.
% T: time to maturity. Scalar.
% K: strikes, column vector.
% isCall: true = call, false = put.
%
% OUTPUT
% P: option prices, column vector, same length as K.
%

K = K(:);
n = numel(K);
sigma  = expand_to(sigma, n);
F      = expand_to(F, n);
D      = expand_to(D, n);
T      = expand_to(T, n);
isCall = logical(expand_to(isCall, n));

sigmaT = sigma .* sqrt(T);
d1 = (log(F ./ K) + 0.5 * sigmaT.^2) ./ sigmaT;
d2 = d1 - sigmaT;

callPrice = D .* (F .* normcdf(d1) - K .* normcdf(d2));
putPrice  = D .* (K .* normcdf(-d2) - F .* normcdf(-d1));

P = putPrice;
P(isCall) = callPrice(isCall);
end

function y = expand_to(x, n)
% return (n, 1) col vector by repeating element.
x = x(:);
if numel(x) == 1
    y = repmat(x, n, 1);
elseif numel(x) == n
    y = x;
else
    error('[bs_price:error] inputs must be scalars or have the same length as K.');
end
end