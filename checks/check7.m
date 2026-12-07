% check7: ATM skew of rough Bergomi follows psi(T) ~ T^(H - 1/2).
% Price 9 strikes around the money, invert with implied_vol, get psi(T) with
% atm_skew, and fit the log-log slope alpha. Pass if alpha = H - 1/2 +- 0.05.

addpath(genpath('..'));
theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;
FT = 100;
D  = 1;
Ts = [1/52, 2/52, 1/12, 2/12, 3/12, 6/12, 1];
psi = zeros(numel(Ts), 1);
rng(2026);
for j = 1:numel(Ts)
    T = Ts(j);
    k = linspace(-0.1, 0.1, 9)' * sqrt(theta(1) * T);   % log-moneyness, +-0.5 sd
    K = FT * exp(k);
    isCall = K >= FT;
    P  = rb_price(theta, FT, D, T, K, isCall, N, M);
    iv = implied_vol(P, FT, D, T, K, isCall);
    psi(j) = atm_skew(k, iv);
end
c = polyfit(log(Ts(:)), log(abs(psi)), 1);
fprintf('check7: ATM skew term structure\n');
fprintf('  T = %6.4f: psi = %.4f\n', [Ts(:), psi]');
ok = abs(c(1) - (theta(2) - 0.5)) < 0.05;
fprintf('  alpha = %.3f (theory H - 1/2 = %.3f)  %s\n', c(1), theta(2) - 0.5, ...
        char('FAIL' * ~ok + 'PASS' * ok));
