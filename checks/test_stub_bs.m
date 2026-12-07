% test calibrate on flat sigma = 0.2 market

rng(2026);

% fake market
market.expiries = [0.1; 0.3];
market.F = [4000; 4010];
market.D = [0.999; 0.995];
K1 = linspace(3700, 4100, 9)';
K2 = linspace(3600, 4200, 9)';
market.T = [repmat(0.1, 9, 1); repmat(0.3, 9, 1)];
market.K = [K1; K2];
market.j = [ones(9, 1); 2*ones(9, 1)];
market.isCall = market.K >= market.F(market.j);
market.ivMkt = 0.2*ones(18, 1);
market.isCal = true(18, 1);
market.xi0 = 0.04;

% calibrate
[sigma, rmse] = calibrate('bs', market, {0.3}, 0.01, 1, []);
ok = abs(sigma-0.2) < 1e-5;

% report
msg = {'FAIL', 'PASS'};
fprintf('test_stub_bs: sigma = %.6f, rmse = %.2e, %s\n', ...
        sigma, rmse, msg{ok+1});
