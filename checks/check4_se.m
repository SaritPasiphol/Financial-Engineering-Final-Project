% check4_se: SE falls like M^(-1/2) (slope on log-log axes), and the variance
% reduction table (plain vs antithetic vs antithetic + CV) at M = 1e5,
% saved to results/variance_reduction.csv.

addpath(genpath('..'));
rng(2026);
Theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
F = 100;
D = exp(-0.03 * 0.5);
T = 0.5;
K = [90; 100; 110];
isCall = K >= F;
Ms = [1e3, 1e4, 1e5];

L1 = rb_cov(Theta(2), N);
seAtm = zeros(numel(Ms), 1);
for i = 1:numel(Ms)
    M = Ms(i);
    [ST, STa] = rb_sim(Theta, T, F, L1 * randn(2 * N, M / 2), randn(N, M / 2));
    [P, se, seP, seA] = euro_mc_price(ST, STa, F, D, K, isCall);
    seAtm(i) = se(2);
end
c = polyfit(log(Ms(:)), log(seAtm), 1);

fid = fopen(fullfile('..', 'results', 'variance_reduction.csv'), 'w');
fprintf(fid, 'K,price,se_plain,se_antithetic,se_antithetic_cv,gain\n');
fprintf(fid, '%g,%.4f,%.5f,%.5f,%.5f,%.2f\n', [K, P, seP, seA, se, seP ./ se]');
fclose(fid);
msg = {'FAIL', 'PASS'};
fprintf('check4_se: log-log slope of SE vs M = %.3f, target -0.5 +- 0.1, %s\n', ...
        c(1), msg{(abs(c(1) + 0.5) < 0.1) + 1});
