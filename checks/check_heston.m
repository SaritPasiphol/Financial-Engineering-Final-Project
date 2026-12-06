addpath(genpath('..'))
rng(2026);

Theta = [0.04 2 0.04 0.5 -0.7];
F = 100;
D = 1;
k = [-0.1; 0; 0.05];
K = F*exp(k);
isCall = k>=0;
M = 1e5;
N = 200;

chk = true;
for T = [0.1 0.5]
    Pf = heston_price(Theta, F, D, T, K, isCall);
    [Pmc, se] = heston_mc(Theta, F, D, T, K, isCall, M, N);
    z = abs(Pmc - Pf)./se;
    for i = 1:length(K)
        chk = chk && (z(i) < 2);
        fprintf('T = %.1f, k = %+.2f: formula = %.4f, MC = %.4f, |diff|/SE = %.2f', ...
            T, k(i), Pformula(i), Pmc(i), z(i));
    end
end

assert(chk, '[check_heston: error] heston formula not match mc')
fprintf('Overall : PASS')