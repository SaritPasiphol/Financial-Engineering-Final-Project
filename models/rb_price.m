function [P, se, seP] = rb_price(Theta, F, D, T, K, isCall, X1, Zperp)
% Rough Bergomi price of euro calls and puts for one expiry, by Monte Carlo.
% Wraps rb_sim and euro_mc_price. Random numbers are inputs, so the price is
% a deterministic function of Theta (needed for calibration).
%
% INPUTS
% Theta: [xi0, H, eta, rho]. Row vector.
% F: forward price. Scalar.
% D: discount factor. Scalar.
% T: time to maturity. Scalar.
% K: strikes, column vector.
% isCall: true = call, false = put. Scalar or column vector with same length as K.
% X1: L1 * Z with L1 = rb_cov(H, N) for the SAME H as Theta(2), 2N x M/2.
% Zperp: standard normals for W_perp, N x M/2.
%
% OUTPUT
% P: option prices, column vector, same length as K.
% se: standard errors of P (antithetic + control variate), column vector.
% seP: standard errors of plain MC with M paths, column vector.
%
% EXAMPLE
% rng(2026); N = 100; M = 20000;
% X1 = rb_cov(0.1, N) * randn(2 * N, M / 2);  Zperp = randn(N, M / 2);
% [P, se] = rb_price([0.04 0.1 1.9 -0.9], 100, 1, 0.5, [90; 100; 110], true, X1, Zperp)
%

[ST, STa] = rb_sim(Theta, T, F, X1, Zperp);
[P, se, seP] = euro_mc_price(ST, STa, F, D, K, isCall);
end
