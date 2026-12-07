% check2: with eta = 0 the variance is constant xi0, so rough Bergomi prices
% must equal bs_price with sigma = sqrt(xi0) within 2 SE.

addpath(genpath('..'));
theta = [0.04, 0.1, 0, -0.9];
N = 100;
M = 100000;
FT = 100;
D  = exp(-0.03 * 0.5);
T  = 0.5;
K  = (80:10:120)';
isCall = K >= FT;
rng(2026);
[P, se] = rb_price(theta, FT, D, T, K, isCall, N, M);
Pbs = bs_price(sqrt(theta(1)), FT, D, T, K, isCall);
ok = abs(P - Pbs) < 2 * se;
fprintf('check2: eta = 0 vs Black-Scholes\n');
fprintf('  %6s %10s %10s %8s\n', 'K', 'MC', 'BS', 'SE');
fprintf('  %6.0f %10.4f %10.4f %8.4f\n', [K, P, Pbs, se]');
if all(ok), s = 'PASS'; else, s = 'FAIL'; end
fprintf('  %d of %d within 2 SE  %s\n', sum(ok), numel(ok), s);
