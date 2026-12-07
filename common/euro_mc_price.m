function [P, se, se_plain, se_anti] = euro_mc_price(ST, STa, FT, D, K, is_call)
% mc price with antithetic + control variate

% inputs to columns
K = K(:);
is_call = logical(is_call(:));
if isscalar(is_call)
    is_call = repmat(is_call, size(K));
end
ST = ST(:);
STa = STa(:);
m = numel(ST);

% payoffs (paths x strikes)
Y = max(ST-K', 0);
Ya = max(STa-K', 0);
if any(~is_call)
    Y(:, ~is_call) = max(K(~is_call)'-ST, 0);
    Ya(:, ~is_call) = max(K(~is_call)'-STa, 0);
end

% plain mc
se_plain = D*std(Y)'/sqrt(2*m);

% antithetic
Y_bar = (Y+Ya)/2;
se_anti = D*std(Y_bar)'/sqrt(m);

% control variate, E[X_bar] = FT
X_bar = (ST+STa)/2;
dX = X_bar-mean(X_bar);
beta = (dX'*(Y_bar-mean(Y_bar)))/(dX'*dX);
Y_cv = Y_bar-(X_bar-FT)*beta;

% price and SE
P = D*mean(Y_cv)';
se = D*std(Y_cv)'/sqrt(m);
end
