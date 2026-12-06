% Just a test file for bs_price & implied_vol created by JJ kub
% including testcase from coding_plan 

addpath(genpath('..'));
rng(2026);

% bs_price: put-call pariy C-P = D(F-K) holds to 1e-10
F = 6800;
D = 0.99;
T = 0.25;
K = (5000:100:8500);
C = bs_price(0.2, F, D, T, K, true);
P = bs_price(0.2, F, D, T, K, false);

err = max(abs(C - P - D*(F - K(:))));
assert(err < 1e-10, '[bs_price: test] parity test failed: err = %.2e', err);
fprintf('[bs_price: test] max error = %.2e, target < 1e-10: PASS\n', err);

% implied_vol: round trip test random σ ∈ [0.05, 0.8], T ∈ [0.02, 1], k ∈ [−0.3, 0.2]; price, invert, recover σ to 10−6.
mx_er = 0;
cnt = 0;
for i = 1:200
    sigma = 0.05 + 0.75 * rand;
    T = 0.02 + 0.98 * rand;
    k = -0.3 + 0.5 * rand;
    Dt = exp(-0.04 * T);
    Ki = F*exp(k);
    isC = (k>=0);
    p = bs_price(sigma, F, Dt, T, Ki, isC);
    if p == 0 % no implied case
        cnt = cnt+1;
        continue;
    end
    e = abs(implied_vol(p, F, Dt, T, Ki, isC) - sigma);
    if isnan(e)
        e = Inf;
    end
    mx_er = max(mx_er, e);
end
assert(mx_er < 1e-6, '[implied_vol: test]] failed: err = %.2e', err);
fprintf('[implied_vol: test] (200 options, %d zero): max error = %.2e, target < 1e-6, PASS\n', ...
    cnt, mx_er);