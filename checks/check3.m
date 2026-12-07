% check3: martingale and mean checks, E[S_T] = F_T and E[V_t] = xi0 for every t.
% (At 2 SE about 95% of the N time points should pass by chance alone.)

addpath(genpath('..'));
theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;
msg = {'FAIL', 'PASS'};
FT = 100;
T  = 0.5;
rng(2026);
X1 = rb_cov(theta(2), N) * randn(2 * N, M / 2);
[ST, STa, V, Va] = rb_sim(theta, T, FT, X1, randn(N, M / 2));

S  = (ST + STa) / 2;                              % pair averages are independent
okS = abs(mean(S) - FT) < 2 * std(S) / sqrt(M / 2);
Vb = (V(2:N, :) + Va(2:N, :)) / 2;                % V_t0 = xi0 is not random
zV = (mean(Vb, 2) - theta(1)) ./ (std(Vb, 0, 2) / sqrt(M / 2));
okV = mean(abs(zV) < 2) >= 0.9;
fprintf('check3: E[S_T] = %.4f (F_T = %.1f, SE %.4f)  %s\n', mean(S), FT, ...
        std(S) / sqrt(M / 2), msg{okS + 1});
fprintf('        E[V_t] within 2 SE of xi0 at %d of %d time points (max |z| = %.2f)  %s\n', ...
        sum(abs(zV) < 2), N - 1, max(abs(zV)), msg{okV + 1});

