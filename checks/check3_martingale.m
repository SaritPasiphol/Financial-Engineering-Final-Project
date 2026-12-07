% check E[S_T] = F and E[V_t] = xi0

addpath(genpath('..'));
rng(2026);

% params
theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
M = 100000;
F = 100;
T = 0.5;

% simulate
X1 = rb_cov(theta(2), N)*randn(2*N, M/2);
[ST, STa, V, Va] = rb_sim(theta, T, F, X1, randn(N, M/2));

% z-scores on pair averages
S = (ST+STa)/2;
zS = abs(mean(S)-F)/(std(S)/sqrt(M/2));
Vb = (V(2:N, :)+Va(2:N, :))/2;
zV = (mean(Vb, 2)-theta(1))./(std(Vb, 0, 2)/sqrt(M/2));
share = mean(abs(zV) < 2);
ok = zS < 2 && share >= 0.9;

% report
msg = {'FAIL', 'PASS'};
fprintf(['check3_martingale: |E[S_T]-F|/SE = %.2f, ' ...
         'E[V_t] within 2 SE at %.0f%% of t, ' ...
         'target < 2 and >= 90%%, %s\n'], ...
        zS, 100*share, msg{ok+1});
