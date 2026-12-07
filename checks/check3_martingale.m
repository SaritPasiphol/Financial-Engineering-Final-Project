% check3_martingale: E[S_T] = F_T and E[V_t] = xi0 for every t.
% V_t0 = xi0 is not random, so t_1..t_(N-1) are tested; at 2 SE about 5% of
% them fall outside by chance, so at least 90% must be inside.
% Values printed: |mean(S_T) - F_T| / SE and the share of t with |z| < 2.

addpath(genpath('..'));
rng(2026);
Theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;
F = 100;
T = 0.5;

X1 = rb_cov(Theta(2), N) * randn(2 * N, M / 2);
[ST, STa, V, Va] = rb_sim(Theta, T, F, X1, randn(N, M / 2));
S  = (ST + STa) / 2;                                % pair averages are independent
zS = abs(mean(S) - F) / (std(S) / sqrt(M / 2));
Vb = (V(2:N, :) + Va(2:N, :)) / 2;
zV = (mean(Vb, 2) - Theta(1)) ./ (std(Vb, 0, 2) / sqrt(M / 2));
share = mean(abs(zV) < 2);
ok = zS < 2 && share >= 0.9;
msg = {'FAIL', 'PASS'};
fprintf('check3_martingale: |E[S_T]-F|/SE = %.2f, E[V_t] within 2 SE at %.0f%% of t, target < 2 and >= 90%%, %s\n', ...
        zS, 100 * share, msg{ok + 1});
