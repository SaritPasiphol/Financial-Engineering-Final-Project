% check eta = 0 gives bs price with sigma = sqrt(xi0)

addpath(genpath('..'));
rng(2026);

% params
theta = [0.04, 0.1, 0, -0.9];
N = 100;
M = 100000;
F = 100;
D = exp(-0.03*0.5);
T = 0.5;
K = (80:10:120)';
is_call = K >= F;

% rb price vs bs price
X1 = rb_cov(theta(2), N)*randn(2*N, M/2);
[P, se] = rb_price(theta, F, D, T, K, is_call, X1, randn(N, M/2));
P_bs = bs_price(sqrt(theta(1)), F, D, T, K, is_call);
z = max(abs(P-P_bs)./se);

% report
msg = {'FAIL', 'PASS'};
fprintf(['check2_bs_limit: max |P_rb - P_bs|/SE = %.2f, ' ...
         'target < 2, %s\n'], z, msg{(z < 2)+1});
