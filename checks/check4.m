% check4: SE falls like M^(-1/2), and the variance reduction table at M = 1e5.

addpath(genpath('..'));
theta = [0.04, 0.1, 1.9, -0.9];
N = 100;
FT = 100;
D  = exp(-0.03 * 0.5);
T  = 0.5;
K  = [90; 100; 110];
isCall = K >= FT;
Ms = [1e3, 1e4, 1e5];
seAtm = zeros(numel(Ms), 1);
rng(2026);
L1 = rb_cov(theta(2), N);
for i = 1:numel(Ms)
    M = Ms(i);
    [ST, STa] = rb_sim(theta, T, FT, L1 * randn(2 * N, M / 2), randn(N, M / 2));
    [P, se, sePlain, seAnti] = euro_mc_price(ST, STa, FT, D, K, isCall);
    seAtm(i) = se(2);
end
c = polyfit(log(Ms(:)), log(seAtm), 1);
fprintf('check4: SE of the ATM call vs M\n');
fprintf('  M = %6d: SE = %.5f\n', [Ms(:), seAtm]');
if abs(c(1) + 0.5) < 0.1, s = 'PASS'; else, s = 'FAIL'; end
fprintf('  log-log slope = %.3f (theory -0.5)  %s\n', c(1), s);

fprintf('\nVariance reduction at M = %d paths\n', Ms(end));
fprintf('  %6s %10s %12s %12s %15s %10s\n', 'K', 'price', 'SE plain', 'SE anti', 'SE anti + CV', 'gain');
fprintf('  %6.0f %10.4f %12.5f %12.5f %15.5f %9.1fx\n', ...
        [K, P, sePlain, seAnti, se, sePlain ./ se]');
