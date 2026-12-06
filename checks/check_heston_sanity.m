% sanity check for heston_price.m

addpath(genpath('..'));
rng(2026);

F = 6800;
D = 0.99;

Theta = [0.04 2 0.02 1e-3 0];
K = F*[0.9; 1; 1.05];
isCall = K >= F;
max_dif = 0;
for T = [0.1 0.5]
    vbar = Theta(3) + (Theta(1) - Theta(3)) * (1 - exp(-Theta(2)*T))/(Theta(2)*T);
    Ph = heston_price(Theta, F, D, T, K, isCall);
    Pb = bs_price(sqrt(vbar), F, D, T, K, isCall);
    max_dif = max(max_dif, max(abs(Ph -Pb))/F);
end
assert(max_dif < 1e-7, '[check_heston_sanity: error] max_dif exceed 1e-7')
fprintf('max |Heston - BS|/F = %.2e, target < 1e-7, PASS\n', max_dif)

Theta = [0.04 2 0.04 0.5 -0.7];
K = linspace(0.7*F, 1.3*F, 31)';
C = heston_price(Theta, F, D, 0.25, K, true);
P = heston_price(Theta, F, D, 0.25, K, false);
ok = all([C; P] >= 0) && all(diff(C) < 0) && all(diff(P) > 0);
assert(ok, '[check_heston_sanity: error] not ok somehow')
fprintf('B4c prices >= 0 and monotone in K: PASS\n');