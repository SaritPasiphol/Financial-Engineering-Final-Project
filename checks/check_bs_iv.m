% test bs_price & implied_vol

addpath(genpath('..'));
rng(2026);

% params
F = 6800;
D = 0.99;
T = 0.25;
K = (5000:100:8500);

% put-call parity
C = bs_price(0.2, F, D, T, K, true(size(K)));
P = bs_price(0.2, F, D, T, K, false(size(K)));
err = max(abs(C-P-D*(F-K(:))));
assert(err < 1e-10, '[bs_price: test] parity test failed: err = %.2e', err);
fprintf('[bs_price: test] max error = %.2e, target < 1e-10: PASS\n', err);

% round trip on random options
max_err = 0;
n_zero = 0;
for i = 1:200
    sigma = 0.05+0.75*rand;
    T = 0.02+0.98*rand;
    k = -0.3+0.5*rand;
    Dt = exp(-0.04*T);
    Ki = F*exp(k);
    is_c = k >= 0;
    p = bs_price(sigma, F, Dt, T, Ki, is_c);

    % no implied vol
    if p == 0
        n_zero = n_zero+1;
        continue
    end

    e = abs(implied_vol(p, F, Dt, T, Ki, is_c)-sigma);
    if isnan(e)
        e = Inf;
    end
    max_err = max(max_err, e);
end

% report
assert(max_err < 1e-6, '[implied_vol: test] failed: err = %.2e', max_err);
fprintf(['[implied_vol: test] (200 options, %d zero): ' ...
         'max error = %.2e, target < 1e-6, PASS\n'], ...
        n_zero, max_err);
