% check1_variance: Var(What_T) = T^(2H) and Var(W_T) = T at T = 7/365 and
% T = 0.54. Also validates the rescaling of the unit grid (rb_cov + rb_sim).
% Value printed: largest |sample var / exact var - 1| over the four cases.

addpath(genpath('..'));
rng(2026);
Theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;

L1 = rb_cov(Theta(2), N);
err = [];
ok  = true;
for T = [7 / 365, 0.54]
    X1 = L1 * randn(2 * N, M / 2);
    [~, ~, ~, ~, What, W] = rb_sim(Theta, T, 100, X1, randn(N, M / 2));
    v = [var(What(N, :)), var(W(N, :))];
    e = [T^(2 * Theta(2)), T];
    seVar = v * sqrt(2 / (M / 2 - 1));                 % SE of a sample variance
    ok  = ok && all(abs(v - e) < 2 * seVar);
    err = [err, abs(v ./ e - 1)];
end
msg = {'FAIL', 'PASS'};
fprintf('check1_variance: max |var/exact - 1| = %.4f, target within 2 SE (%.4f), %s\n', ...
        max(err), 2 * sqrt(2 / (M / 2 - 1)), msg{ok + 1});
