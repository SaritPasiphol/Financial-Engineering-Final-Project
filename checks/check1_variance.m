% check var(What_T) = T^(2H) and var(W_T) = T

addpath(genpath('..'));
rng(2026);

% params
theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;

% sample var vs exact
L1 = rb_cov(theta(2), N);
err = [];
ok = true;
for T = [7/365, 0.54]
    X1 = L1*randn(2*N, M/2);
    Zp = randn(N, M/2);
    [~, ~, ~, ~, What, W] = rb_sim(theta, T, 100, X1, Zp);
    v = [var(What(N, :)), var(W(N, :))];
    e = [T^(2*theta(2)), T];
    se_var = v*sqrt(2/(M/2-1));
    ok = ok && all(abs(v-e) < 2*se_var);
    err = [err, abs(v./e-1)];
end

% report
msg = {'FAIL', 'PASS'};
fprintf(['check1_variance: max |var/exact - 1| = %.4f, ' ...
         'target within 2 SE (%.4f), %s\n'], ...
        max(err), 2*sqrt(2/(M/2-1)), msg{ok+1});
