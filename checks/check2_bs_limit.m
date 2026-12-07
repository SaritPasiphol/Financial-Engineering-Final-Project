% check2_bs_limit: with eta = 0 the variance is constant xi0, so rough Bergomi
% prices must equal bs_price with sigma = sqrt(xi0) within 2 SE.
% Value printed: largest |P_rb - P_bs| / SE over 5 strikes.

addpath(genpath('..'));
rng(2026);
Theta = [0.04, 0.1, 0, -0.9];
N = 100;
M = 100000;
F = 100;
D = exp(-0.03 * 0.5);
T = 0.5;
K = (80:10:120)';
isCall = K >= F;

X1 = rb_cov(Theta(2), N) * randn(2 * N, M / 2);
[P, se] = rb_price(Theta, F, D, T, K, isCall, X1, randn(N, M / 2));
Pbs = bs_price(sqrt(Theta(1)), F, D, T, K, isCall);
z = max(abs(P - Pbs) ./ se);
msg = {'FAIL', 'PASS'};
fprintf('check2_bs_limit: max |P_rb - P_bs|/SE = %.2f, target < 2, %s\n', z, msg{(z < 2) + 1});
