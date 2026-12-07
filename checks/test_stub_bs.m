% Stub: fake market generated with sigma = 0.2 flat; calibrate must return 0.2
rng(2026);
mkt.expiries = [0.1; 0.3];  mkt.F = [4000; 4010]; mkt.D = [0.999; 0.995];
K1 = linspace(3700,4100,9)'; K2 = linspace(3600,4200,9)';
mkt.T = [repmat(0.1,9,1); repmat(0.3,9,1)];
mkt.K = [K1; K2];  mkt.j = [ones(9,1); 2*ones(9,1)];
mkt.isCall = mkt.K >= mkt.F(mkt.j);
mkt.ivMkt = 0.2*ones(18,1);  mkt.isCal = true(18,1);  mkt.xi0 = 0.04;
[s, r] = calibrate('bs', mkt, {0.3}, 0.01, 1, []);
fprintf('stub BS: sigma=%.6f rmse=%.2e  %s\n', s, r, ternary(abs(s-0.2)<1e-5,'PASS','FAIL'));
function o = ternary(c,a,b), if c, o=a; else, o=b; end, end