% check1: Var(What_T) = T^(2H) and Var(W_T) = T, which also validates the
% rescaling of the unit grid to horizon T (rb_cov + rb_sim).

addpath(genpath('..'));
theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;
msg = {'FAIL', 'PASS'};
rng(2026);
L1 = rb_cov(theta(2), N);
fprintf('check1: variance of What_T and W_T\n');
for T = [7 / 365, 0.54]
    X1 = L1 * randn(2 * N, M / 2);
    [~, ~, ~, ~, What, W] = rb_sim(theta, T, 100, X1, randn(N, M / 2));
    vh = var(What(N, :));   eh = T^(2 * theta(2));
    vw = var(W(N, :));      ew = T;
    se = @(v) v * sqrt(2 / (M / 2 - 1));          % SE of a sample variance
    ok = abs(vh - eh) < 2 * se(vh) && abs(vw - ew) < 2 * se(vw);
    fprintf('  T = %.4f: Var(What) = %.4f (exact %.4f), Var(W) = %.4f (exact %.4f)  %s\n', ...
            T, vh, eh, vw, ew, msg{ok + 1});
end

