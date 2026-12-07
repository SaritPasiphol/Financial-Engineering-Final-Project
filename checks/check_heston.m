% test heston_price

addpath(genpath('..'));
rng(2026);

% params
theta = [0.04 2 0.04 0.5 -0.7];
F = 100;
D = 1;
k = [-0.1; 0; 0.05];
K = F*exp(k);
is_call = k >= 0;
M = 1e5;
N = 200;

% formula vs mc
passed = true;
for T = [0.1 0.5]
    Pf = heston_price(theta, F, D, T, K, is_call);
    [Pmc, se] = heston_mc(theta, F, D, T, K, is_call, M, N);
    z = abs(Pmc-Pf)./se;
    for i = 1:length(K)
        passed = passed && (z(i) < 2);
        fprintf(['T = %.1f, k = %+.2f: formula = %.4f, ' ...
                 'MC = %.4f, |diff|/SE = %.2f\n'], ...
            T, k(i), Pf(i), Pmc(i), z(i));
    end
end

% report
assert(passed, '[check_heston: error] heston formula not match mc');
fprintf('[check_heston: test] formula vs mc within 2 SE: PASS\n');
