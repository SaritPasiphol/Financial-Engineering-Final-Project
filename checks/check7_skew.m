% check ATM skew slope alpha = H - 1/2

addpath(genpath('..'));
rng(2026);

% params
theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;
F = 100;
D = 1;
Ts = [1/52, 2/52, 1/12, 2/12, 3/12, 6/12, 1];

% ATM skew per T
L1 = rb_cov(theta(2), N);
psi = zeros(numel(Ts), 1);
for j = 1:numel(Ts)
    T = Ts(j);
    k = linspace(-0.1, 0.1, 9)'*sqrt(theta(1)*T);
    K = F*exp(k);
    is_call = K >= F;
    X1 = L1*randn(2*N, M/2);
    P = rb_price(theta, F, D, T, K, is_call, X1, randn(N, M/2));
    iv = implied_vol(P, F, D, T, K, is_call);
    psi(j) = atm_skew(k, iv);
end

% log-log slope
c = polyfit(log(Ts(:)), log(abs(psi)), 1);
target = theta(2)-0.5;

% report
msg = {'FAIL', 'PASS'};
fprintf(['check7_skew: alpha = %.3f, ' ...
         'target H - 1/2 = %.2f +- 0.05, %s\n'], ...
        c(1), target, msg{(abs(c(1)-target) < 0.05)+1});
