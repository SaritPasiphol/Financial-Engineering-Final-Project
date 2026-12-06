function [P, se] = rbergomi_price(xi0, H, eta, rho, F, D, T, K, isCall, N, M)
% Rough Bergomi price of euro calls and puts, in forward form, by Monte Carlo.
%
% INPUTS
% xi0: forward variance level. Scalar.
% H: Hurst exponent, between 0 and 0.5. Scalar.
% eta: vol-of-vol. Scalar.
% rho: correlation between vol and price Brownian motions. Scalar.
% F: forward price. Scalar.
% D: discount factor. Scalar.
% T: time to maturity. Scalar.
% K: strikes, column vector.
% isCall: true = call, false = put. Scalar or column vector with same length as K.
% N: number of time steps. Scalar.
% M: number of simulation runs, 2*M paths with antithetic sampling. Scalar.
%
% OUTPUT
% P: option prices, column vector, same length as K.
% se: standard errors of P, column vector, same length as K.
%

K = K(:);
n = numel(K);
isCall = logical(expand_to(isCall, n));

% covariance of [What(t_1..t_N); W(t_1..t_N)], t_i = i*T/N.
a  = H + 0.5;
t  = (1:N)' * T / N;
[S, U] = ndgrid(t, t);
lo = min(S, U);
hi = max(S, U);

% Cov(What_s, What_t) = 2H int_0^s (s-u)^(H-1/2) (t-u)^(H-1/2) du, s <= t.
% substitute v = (s-u)^a to remove the singularity, then rescale to [0, 1].
g   = @(x) (hi - lo + (hi == lo) + (x * lo.^a).^(1 / a)).^(H - 0.5);
C11 = 2 * H / a * lo.^a .* integral(g, 0, 1, 'ArrayValued', true);
C11(1:N + 1:end) = t.^(2 * H);

% Cov(What_t, W_s) and Cov(W_s, W_t).
C12 = sqrt(2 * H) / a * (S.^a - (S - lo).^a);
C22 = lo;
L = chol([C11, C12; C12', C22], 'lower');

% exact samples of (What, W) on the grid, with antithetic pairs.
Z  = randn(2 * N, M);
Zp = randn(N, M);
Z  = [Z, -Z];
Zp = [Zp, -Zp];
X  = L * Z;
What = [zeros(1, 2 * M); X(1:N - 1, :)];
dW   = diff([zeros(1, 2 * M); X(N + 1:end, :)]);

% variance at left points, then log forward by Euler steps.
dt = T / N;
tL = (0:N - 1)' * dt;
V  = xi0 * exp(eta * What - 0.5 * eta^2 * tL.^(2 * H));
dB = rho * dW + sqrt(1 - rho^2) * sqrt(dt) * Zp;
FT = F * exp(sum(-0.5 * V * dt + sqrt(V) .* dB, 1));

callPay = max(FT - K, 0);
putPay  = max(K - FT, 0);
pay = putPay;
pay(isCall, :) = callPay(isCall, :);

% average antithetic pairs, then discount.
Y  = D * (pay(:, 1:M) + pay(:, M + 1:end)) / 2;
P  = mean(Y, 2);
se = std(Y, 0, 2) / sqrt(M);
end

function y = expand_to(x, n)
% return (n, 1) col vector by repeating element.
x = x(:);
if numel(x) == 1
    y = repmat(x, n, 1);
elseif numel(x) == n
    y = x;
else
    error('[rbergomi_price:error] inputs must be scalars or have the same length as K.');
end
end