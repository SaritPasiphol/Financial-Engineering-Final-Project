% check SE ~ M^(-1/2)

addpath(genpath('..'));
rng(2026);

% params
theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
F = 100;
D = exp(-0.03*0.5);
T = 0.5;
K = [90; 100; 110];
is_call = K >= F;
Ms = [1e3, 1e4, 1e5];

% ATM SE vs M
L1 = rb_cov(theta(2), N);
se_atm = zeros(numel(Ms), 1);
for i = 1:numel(Ms)
    M = Ms(i);
    X1 = L1*randn(2*N, M/2);
    [ST, STa] = rb_sim(theta, T, F, X1, randn(N, M/2));
    [P, se, se_p, se_a] = euro_mc_price(ST, STa, F, D, K, is_call);
    se_atm(i) = se(2);
end
c = polyfit(log(Ms(:)), log(se_atm), 1);

% save variance reduction table
fid = fopen(fullfile('..', 'results', 'variance_reduction.csv'), 'w');
fprintf(fid, 'K,price,se_plain,se_antithetic,se_antithetic_cv,gain\n');
fprintf(fid, '%g,%.4f,%.5f,%.5f,%.5f,%.2f\n', ...
    [K, P, se_p, se_a, se, se_p./se]');
fclose(fid);

% report
msg = {'FAIL', 'PASS'};
fprintf(['check4_se: log-log slope of SE vs M = %.3f, ' ...
         'target -0.5 +- 0.1, %s\n'], ...
        c(1), msg{(abs(c(1)+0.5) < 0.1)+1});
