function [P, se, sePlain] = rb_price(theta, FT, D, T, K, isCall, N, M)
% Rough Bergomi price of euro calls and puts for one expiry, by Monte Carlo.
% Set the random seed outside (e.g. rng(seed)) to reuse the same draws.
%
% INPUTS
% theta: [xi0, H, eta, rho]. Row vector.
% FT: forward price. Scalar.
% D: discount factor. Scalar.
% T: time to maturity. Scalar.
% K: strikes, column vector.
% isCall: true = call, false = put. Scalar or column vector with same length as K.
% N: number of time steps. Scalar.
% M: number of paths, including antithetic copies (even). Scalar.
%
% OUTPUT
% P: option prices, column vector, same length as K.
% se: standard errors of P, column vector.
% sePlain: SE of plain MC with M paths, column vector.
%

L1 = rb_cov(theta(2), N);
X1 = L1 * randn(2 * N, M / 2);
Zp = randn(N, M / 2);
[ST, STa] = rb_sim(theta, T, FT, X1, Zp);
[P, se, sePlain] = euro_mc_price(ST, STa, FT, D, K, isCall);
end
