% check7_skew: ATM skew of rough Bergomi follows |psi(T)| ~ T^(H - 1/2).
% Price 9 strikes around the money, invert with implied_vol, get psi(T) with
% atm_skew, and fit the log-log slope alpha. Pass if alpha = H - 1/2 +- 0.05.

addpath(genpath('..'));
rng(2026);
Theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;
F = 100;
D = 1;
Ts = [1/52, 2/52, 1/12, 2/12, 3/12, 6/12, 1];

L1 = rb_cov(Theta(2), N);
psi = zeros(numel(Ts), 1);
for j = 1:numel(Ts)
    T = Ts(j);
    k = linspace(-0.1, 0.1, 9)' * sqrt(Theta(1) * T);   % log-moneyness, +-0.5 sd
    K = F * exp(k);
    isCall = K >= F;
    X1 = L1 * randn(2 * N, M / 2);
    P  = rb_price(Theta, F, D, T, K, isCall, X1, randn(N, M / 2));
    iv = implied_vol(P, F, D, T, K, isCall);
    psi(j) = atm_skew(k, iv);
end
c = polyfit(log(Ts(:)), log(abs(psi)), 1);
target = Theta(2) - 0.5;
msg = {'FAIL', 'PASS'};
fprintf('check7_skew: alpha = %.3f, target H - 1/2 = %.2f +- 0.05, %s\n', ...
        c(1), target, msg{(abs(c(1) - target) < 0.05) + 1});
