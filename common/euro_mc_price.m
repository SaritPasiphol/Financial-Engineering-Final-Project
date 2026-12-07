function [P, se, sePlain, seAnti] = euro_mc_price(ST, STa, FT, D, K, isCall)
% Monte Carlo price of euro calls and puts from simulated terminal prices,
% with antithetic pair averaging and the control variate Xbar = (ST + STa)/2,
% whose mean is FT.
%
% INPUTS
% ST: terminal prices, column vector, M/2 paths.
% STa: antithetic terminal prices, column vector, M/2 paths.
% FT: forward price, E[ST]. Scalar.
% D: discount factor. Scalar.
% K: strikes, column vector.
% isCall: true = call, false = put. Scalar or column vector with same length as K.
%
% OUTPUT
% P: option prices (antithetic + control variate), column vector, same length as K.
% se: standard errors of P, column vector.
% sePlain: SE of plain MC with M independent paths (no antithetic, no CV), column vector.
% seAnti: SE with antithetic only (no CV), column vector.
%
% EXAMPLE
% [P, se, seP] = euro_mc_price(ST, STa, 100, 1, [90; 100; 110], true);
%

K = K(:);
n = numel(K);
isCall = logical(expand_to(isCall, n));
ST  = ST(:);
STa = STa(:);
m   = numel(ST);

% payoff matrices (paths x strikes).
Y  = max(ST - K', 0);
Ya = max(STa - K', 0);
if any(~isCall)
    Y(:, ~isCall)  = max(K(~isCall)' - ST, 0);
    Ya(:, ~isCall) = max(K(~isCall)' - STa, 0);
end

% plain MC: ST alone are independent draws, scaled to M = 2m paths.
sePlain = D * std(Y)' / sqrt(2 * m);

% antithetic: average each pair.
Ybar   = (Y + Ya) / 2;
seAnti = D * std(Ybar)' / sqrt(m);

% control variate on the pair averages, E[Xbar] = FT.
Xbar = (ST + STa) / 2;
dX   = Xbar - mean(Xbar);
beta = (dX' * (Ybar - mean(Ybar))) / (dX' * dX);
Ycv  = Ybar - (Xbar - FT) * beta;

P  = D * mean(Ycv)';
se = D * std(Ycv)' / sqrt(m);

end

function y = expand_to(x, n)
% return (n, 1) col vector by repeating element.
x = x(:);
if numel(x) == 1
    y = repmat(x, n, 1);
elseif numel(x) == n
    y = x;
else
    error('[euro_mc_price:error] inputs must be scalars or have the same length as K.');
end
end
